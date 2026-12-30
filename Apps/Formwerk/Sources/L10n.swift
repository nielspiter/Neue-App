import Foundation
import SwiftUI
import PhotoCore

/// Sprachwahl in der App: „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, nur auf dem iPhone gespeichert.
enum FormLanguage {
    static let key = "formwerk.language"
    static let options: [(id: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski")
    ]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var selected: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Sprache, die tatsächlich gezeigt wird.
    static var effective: String {
        let chosen = selected
        if options.contains(where: { $0.id == chosen }) { return chosen }
        let available = Set(options.map(\.id))
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if available.contains(code) { return code }
        }
        return "en"
    }

    static var locale: Locale { Locale(identifier: effective) }

    /// Setzt zusätzlich die bevorzugte Sprache der App, damit auch Fragen von iOS (Kamera, Face ID) dazu passen.
    static func choose(_ code: String) {
        if code.isEmpty {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.set([code], forKey: "AppleLanguages")
        }
    }

    /// Texte des Kerns (Bezahlseite, Zustimmung, Hilfe) und die Antworten der KI in der gewählten Sprache.
    /// Vor dem Zeichnen aufrufen, beim Start und nach jedem Wechsel.
    static func applyToCore() {
        CoreText.apply(language: effective, overrides: AppRecipe.coreTexts)
    }

    static var bundle: Bundle { LanguageBundles.shared.bundle(for: effective) }
}

/// Merkt sich die geladenen Sprach-Bundles (T() wird sehr oft aufgerufen).
final class LanguageBundles: @unchecked Sendable {
    static let shared = LanguageBundles()
    private let lock = NSLock()
    private var bundles: [String: Bundle] = [:]

    func bundle(for code: String) -> Bundle {
        lock.lock()
        defer { lock.unlock() }
        if let found = bundles[code] { return found }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap { Bundle(path: $0) } ?? Bundle.main
        bundles[code] = found
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    FormLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: FormLanguage.locale, arguments: args)
}

extension String {
    /// Für ein Wort, das mitten im Satz steht.
    var lowercasedFirst: String { prefix(1).lowercased(with: FormLanguage.locale) + dropFirst() }
}

extension Double {
    /// Ganze Zahl in der gewählten Sprache.
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(FormLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(FormLanguage.locale)) }
    /// Eine Nachkommastelle mit Punkt, unabhängig von der Sprache (für die KI und die Tabelle).
    var oneDecimalPlain: String { String(format: "%.1f", self) }
}

extension Date {
    /// Grundlage aller Datumsanzeigen: gewählte Sprache, immer gregorianisch (ohne Angabe stünde in Saudi-Arabien ein islamisches Datum da).
    static var dayStyle: Date.FormatStyle { Date.FormatStyle(locale: FormLanguage.locale, calendar: TextLanguage.calendar) }

    /// „8. Jan.“ in der gewählten Sprache.
    var shortDay: String { formatted(Date.dayStyle.day().month(.abbreviated)) }
    /// „8. Januar“
    var longDay: String { formatted(Date.dayStyle.day().month(.wide)) }
    /// „8. Januar“; liegt der Tag fast ein Jahr zurück, steht das Jahr dabei.
    func dayWithYearIfOld(now: Date = .now) -> String { now.timeIntervalSince(self) > 300 * 86_400 ? fullDay : longDay }
    /// „Freitag, 8. Januar“
    var weekdayDay: String { formatted(Date.dayStyle.weekday(.wide).day().month(.wide)) }
    /// „8. Januar 2027“
    var fullDay: String { formatted(Date.dayStyle.day().month(.wide).year()) }
}

/// Zeile „Sprache“ im Profil.
struct LanguagePicker: View {
    @AppStorage(FormLanguage.key) private var language = ""

    var body: some View {
        Picker(T("profile.language"), selection: Binding(get: { language }, set: { code in
            FormLanguage.choose(code)
            language = code
        })) {
            Text(T("profile.language.system")).tag("")
            ForEach(FormLanguage.options, id: \.id) { option in
                Text(option.name).tag(option.id)
            }
        }
    }
}

/// Zahlen von Hand eingeben: Komma oder Punkt, in jeder Sprache.
enum NumberInput {
    static let weight: ClosedRange<Double> = 30...250
    static let waist: ClosedRange<Double> = 40...200

    /// `nil`, wenn keine Zahl dasteht oder sie außerhalb des Bereichs liegt. Auf eine Nachkommastelle gerundet.
    static func value(_ text: String, in range: ClosedRange<Double>) -> Double? {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: ".")
        guard let number = Double(clean), number.isFinite else { return nil }
        let rounded = (number * 10).rounded() / 10
        return range.contains(rounded) ? rounded : nil
    }

    static func isEmpty(_ text: String) -> Bool { text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}
