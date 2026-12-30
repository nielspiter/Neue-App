import Foundation
import PhotoCore
import SwiftUI

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
enum PlantLanguage {
    static let key = "pflanzen.language"
    /// Kennung, eigener Name. Leere Kennung = wie das iPhone.
    static let options: [(id: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski")
    ]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var selected: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Sprache, die tatsächlich gezeigt wird.
    static var effective: String {
        let chosen = selected
        if !chosen.isEmpty { return chosen }
        let available = Set(options.map(\.id))
        for preferred in Locale.preferredLanguages {
            let code = String(preferred.prefix(2))
            if available.contains(code) { return code }
        }
        return "en"
    }

    static var locale: Locale { Locale(identifier: effective) }

    /// „Hund, Katze und Kinder“ in der gewählten Sprache.
    static func list(_ items: [String]) -> String {
        let formatter = ListFormatter()
        formatter.locale = locale
        return formatter.string(from: items) ?? items.joined(separator: ", ")
    }

    /// Endung des Textschlüssels zur Zahl: Einzahl „.one“, polnisch 2–4 „.few“, sonst keine.
    static func pluralSuffix(_ count: Int, language: String = effective) -> String {
        if count == 1 || (language == "fr" && count == 0) { return ".one" }
        if language == "pl", (2...4).contains(count % 10), !(12...14).contains(count % 100) { return ".few" }
        return ""
    }

    /// Wahl speichern. Zusätzlich die bevorzugte Sprache dieser App setzen: Dann sprechen auch Fenster von iOS selbst
    /// (Kamera-Frage, Teilen) diese Sprache, spätestens ab dem nächsten Start. Kern-Seiten und Antworten der KI folgen sofort
    /// (`BlattkundeApp.services()`).
    static func choose(_ code: String) {
        let defaults = UserDefaults.standard
        if code.isEmpty {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([code], forKey: "AppleLanguages")
        }
    }

    /// Bundle der gezeigten Sprache; fehlt es, das Haupt-Bundle.
    static var bundle: Bundle { BundleCache.shared.bundle(for: effective) }
}

/// Merkt sich die geladenen Sprach-Bundles (T() wird sehr oft aufgerufen).
final class BundleCache: @unchecked Sendable {
    static let shared = BundleCache()
    private let lock = NSLock()
    private var bundles: [String: Bundle] = [:]

    func bundle(for code: String) -> Bundle {
        lock.lock(); defer { lock.unlock() }
        if let found = bundles[code] { return found }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        bundles[code] = found
        return found
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = PlantLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text == key, PlantLanguage.bundle != .main {
        // Fehlt ein Schlüssel in der gewählten Sprache, lieber Englisch zeigen als den Schlüssel.
        return BundleCache.shared.bundle(for: "en").localizedString(forKey: key, value: nil, table: nil)
    }
    return text
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: PlantLanguage.locale, arguments: args)
}

/// Text mit Zahl in der richtigen Form („1 Merkmal“, „3 Merkmale“). „.few“ gibt es nur, wo Polnisch eine eigene Form braucht.
func TN(_ key: String, _ count: Int, _ args: CVarArg...) -> String {
    let wanted = key + PlantLanguage.pluralSuffix(count)
    let found = T(wanted)
    return String(format: found == wanted ? T(key) : found, locale: PlantLanguage.locale, arguments: args)
}

extension Date.FormatStyle {
    /// Datum in der gewählten Sprache und immer gregorianisch: Sonst stünde auf einem iPhone mit Region Saudi-Arabien ein islamisches Datum.
    static func plant(device: Calendar = .current) -> Date.FormatStyle {
        Date.FormatStyle(locale: PlantLanguage.locale, calendar: TextLanguage.calendar(device: device))
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(PlantLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(PlantLanguage.locale)) }
}

/// Zeile „Sprache“ im Profil.
struct LanguagePicker: View {
    @AppStorage(PlantLanguage.key) private var language = ""

    var body: some View {
        Picker(T("profile.language"), selection: Binding(get: { language }, set: { PlantLanguage.choose($0); language = $0 })) {
            Text(T("profile.language.system")).tag("")
            ForEach(PlantLanguage.options, id: \.id) { option in
                Text(option.name).tag(option.id)
            }
        }
    }
}
