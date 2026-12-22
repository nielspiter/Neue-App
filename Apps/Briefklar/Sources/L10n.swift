import Foundation
import SwiftUI

/// Sprache der App: „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, nur lokal gespeichert.
enum AppLang {
    static let key = "briefklar.language"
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
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if options.contains(where: { $0.id == code }) { return code }
        }
        return "en"
    }

    /// Sprache der App mit dem Land des iPhones (für Datum und Beträge).
    static var locale: Locale { locale(for: effective) }

    static func locale(for code: String) -> Locale {
        guard let region = Locale.current.region?.identifier else { return Locale(identifier: code) }
        return Locale(identifier: "\(code)_\(region)")
    }

    /// Name der Sprache für die Auswertung. Er wird immer mitgeschickt, damit die Erklärung in jeder der 8 Sprachen kommt.
    static func englishName(_ code: String) -> String {
        switch code {
        case "de": return "German"
        case "fr": return "French"
        case "es": return "Spanish"
        case "it": return "Italian"
        case "pt": return "Portuguese"
        case "nl": return "Dutch"
        case "pl": return "Polish"
        default: return "English"
        }
    }

    /// Wahl anwenden. Die bevorzugte Sprache dieser App gilt ab dem nächsten Start auch für die allgemeinen Seiten.
    static func choose(_ code: String) {
        let defaults = UserDefaults.standard
        if code.isEmpty {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([code], forKey: "AppleLanguages")
        }
    }

    static var bundle: Bundle { BundleCache.shared.bundle(for: effective) }
}

/// Merkt sich die geladenen Sprach-Bundles (T() wird sehr oft aufgerufen).
final class BundleCache: @unchecked Sendable {
    static let shared = BundleCache()
    private let lock = NSLock()
    private var bundles: [String: Bundle] = [:]

    func bundle(for code: String) -> Bundle {
        lock.lock()
        defer { lock.unlock() }
        if let found = bundles[code] { return found }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap { Bundle(path: $0) } ?? .main
        bundles[code] = found
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
    // Fehlt ein Schlüssel, lieber Englisch zeigen als den Schlüssel.
    if text == key { return BundleCache.shared.bundle(for: "en").localizedString(forKey: key, value: nil, table: nil) }
    return text
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}

extension Date {
    /// „28. Dezember“
    var dayMonth: String { formatted(Date.FormatStyle(locale: AppLang.locale).day().month(.wide)) }
    /// „28. Dez.“
    var dayMonthShort: String { formatted(Date.FormatStyle(locale: AppLang.locale).day().month(.abbreviated)) }
    /// „28. Dez. 2026“
    var dayMonthYear: String { formatted(Date.FormatStyle(locale: AppLang.locale).day().month(.abbreviated).year()) }
    /// „28. Dez., 09:00“
    var dayAndTime: String { formatted(Date.FormatStyle(locale: AppLang.locale).day().month(.abbreviated).hour().minute()) }
}

extension String {
    /// Erster Buchstabe groß („noch 4 Tage“ → „Noch 4 Tage“).
    var sentenceStart: String { String(self.prefix(1)).uppercased(with: AppLang.locale) + String(self.dropFirst()) }

    /// Arabisch, Persisch, Hebräisch: Text läuft von rechts nach links.
    var isRightToLeft: Bool {
        let letters = unicodeScalars.filter { $0.properties.isAlphabetic }.prefix(40)
        guard !letters.isEmpty else { return false }
        let rtl = letters.filter { (0x0590...0x08FF).contains(Int($0.value)) || (0xFB1D...0xFEFC).contains(Int($0.value)) }
        return rtl.count * 2 > letters.count
    }
}

/// Zeile „Sprache“ im Profil.
struct LanguagePicker: View {
    @AppStorage(AppLang.key) private var language = ""
    /// Sprache beim Start: Die allgemeinen Seiten (Bezahlseite, Zustimmung) wechseln erst nach einem Neustart.
    private static let atLaunch = UserDefaults.standard.string(forKey: AppLang.key) ?? ""

    var body: some View {
        Picker(T("profile.applanguage"), selection: Binding(get: { language }, set: { AppLang.choose($0); language = $0 })) {
            Text(T("profile.applanguage.system")).tag("")
            ForEach(AppLang.options, id: \.id) { option in
                Text(option.name).tag(option.id)
            }
        }
        if language != Self.atLaunch {
            Text(T("profile.applanguage.restart"))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
