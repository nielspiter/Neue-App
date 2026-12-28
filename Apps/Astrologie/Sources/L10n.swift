import Foundation
import SwiftUI
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
enum AspektaLanguage {
    static let key = "aspekta.language"
    /// Kennung, eigener Name. Leere Kennung = wie das iPhone.
    static let options: [(id: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski")
    ]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var selected: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Eigener Name der gewählten Sprache, sonst „Wie das iPhone“.
    static func name(of id: String) -> String { options.first { $0.id == id }?.name ?? T("profile.language.system") }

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

    /// Sprache der App mit den Gewohnheiten des iPhones: Land (Schreibweise des Datums) und 12- oder 24-Stunden-Uhr.
    static var locale: Locale { locale(language: effective, device: .current) }

    static func locale(language: String, device: Locale) -> Locale {
        if device.language.languageCode?.identifier == language { return device }
        var parts = Locale.Components(languageCode: Locale.LanguageCode(language), languageRegion: device.region)
        parts.hourCycle = device.hourCycle
        return Locale(components: parts)
    }

    /// Schreibweise von Zahlen und Preisen: immer die der Texte („34,99 €“ im deutschen Satz, auch wenn im iPhone die USA eingestellt sind;
    /// iOS nimmt sonst Komma und Punkt der Region). Das Land zählt nur, wenn man die Sprache dort spricht, etwa Deutsch in der Schweiz.
    static var numbers: Locale { numbers(language: effective, device: .current) }

    static func numbers(language: String, device: Locale) -> Locale {
        guard let region = device.region?.identifier, homes[language]?.contains(region) == true else { return Locale(identifier: language) }
        return locale(language: language, device: device)
    }

    private static let homes: [String: Set<String>] = [
        "de": ["DE", "AT", "CH", "LI", "LU", "BE", "IT"],
        "en": ["US", "GB", "IE", "CA", "AU", "NZ", "IN", "SG", "HK", "ZA", "MT", "PH", "NG", "KE"],
        "fr": ["FR", "BE", "CH", "LU", "CA", "MC"],
        "es": ["ES", "MX", "AR", "CO", "CL", "PE", "UY", "PY", "BO", "EC", "VE", "CR", "PA", "GT", "HN", "NI", "SV", "DO", "CU", "PR", "US"],
        "it": ["IT", "CH", "SM", "VA"],
        "pt": ["BR", "PT", "AO", "MZ"],
        "nl": ["NL", "BE", "SR"],
        "pl": ["PL"]
    ]

    /// Wahl merken: Bezahlseite und allgemeine Seiten wechseln sofort (`CoreText`). Die bevorzugte Sprache dieser App gilt spätestens ab dem
    /// nächsten Start auch für die Rückfragen von iOS und die Antworten der KI (Kern sendet `Locale.preferredLanguages`).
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
    let text = AspektaLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text == key, AspektaLanguage.bundle != .main {
        // Fehlt ein Schlüssel in der gewählten Sprache, lieber Englisch zeigen als den Schlüssel.
        return BundleCache.shared.bundle(for: "en").localizedString(forKey: key, value: nil, table: nil)
    }
    return text
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AspektaLanguage.locale, arguments: args)
}

extension String {
    /// Erster Buchstabe groß, etwa am Zeilenanfang: „Square · 90°“.
    var firstUpper: String { prefix(1).uppercased(with: AspektaLanguage.locale) + dropFirst() }
}

extension String {
    /// Zahl und Währung bleiben in einer Zeile.
    var glued: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
    /// **Fett** aus dem Text übernehmen.
    var markdown: AttributedString { (try? AttributedString(markdown: self)) ?? AttributedString(replacingOccurrences(of: "*", with: "")) }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AspektaLanguage.numbers)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AspektaLanguage.numbers)) }
}

extension Double {
    /// Anteil 0…1 als ganze Prozentzahl in der Schreibweise der Sprache, z. B. „97 %“.
    var percent: String { formatted(.percent.precision(.fractionLength(0)).locale(AspektaLanguage.numbers)) }
}

/// Zeile „Sprache“ im Profil.
struct LanguagePicker: View {
    @AppStorage(AspektaLanguage.key) private var language = ""

    var body: some View {
        Picker(T("profile.language"), selection: Binding(get: { language }, set: { AspektaLanguage.choose($0); language = $0 })) {
            Text(T("profile.language.system")).tag("")
            ForEach(AspektaLanguage.options, id: \.id) { option in
                Text(option.name).tag(option.id)
            }
        }
    }
}
