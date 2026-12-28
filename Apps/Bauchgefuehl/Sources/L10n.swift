import Foundation
import SwiftUI
import PhotoCore

/// Sprache der App (Inhaber 14.12.2026, SOLL.md Nachtrag 04:40): Profil → „Sprache“.
/// „Wie das iPhone“ ist Standard; die Wahl wird nur auf dem Gerät gespeichert und wirkt sofort.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system, de, en, fr, es, it, pt, nl, pl

    static let storageKey = "app.language"
    static let supported: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    var id: String { rawValue }

    /// Name der Sprache in der Sprache selbst (wie in den iPhone-Einstellungen).
    var nativeName: String {
        switch self {
        case .system: return T("lang.system")
        case .de: return "Deutsch"
        case .en: return "English"
        case .fr: return "Français"
        case .es: return "Español"
        case .it: return "Italiano"
        case .pt: return "Português"
        case .nl: return "Nederlands"
        case .pl: return "Polski"
        }
    }

    static var selected: AppLanguage {
        AppLanguage(rawValue: UserDefaults.standard.string(forKey: storageKey) ?? "") ?? .system
    }

    /// Sprachkürzel, das wirklich angezeigt wird (bei „Wie das iPhone“ die passende iPhone-Sprache, sonst Englisch).
    static var code: String {
        let choice = selected
        if choice != .system { return choice.rawValue }
        for preferred in Locale.preferredLanguages {
            let short = String(preferred.prefix(2)).lowercased()
            if supported.contains(short) { return short }
        }
        return "en"
    }

    static var locale: Locale { locale(code: code, region: Locale.current.region?.identifier) }

    /// Komma, Punkt und Währungszeichen in Zahlen und Beträgen folgen der Sprache der Texte.
    static var numbers: Locale { TextLanguage.numbers(language: code, device: .current) }

    /// Sprache der App mit dem Land des iPhones: So stehen Datum und Uhrzeit, wie sie dort üblich sind
    /// (nicht „12/24“ und „3 PM“ für eine Frau in Wien mit englischer App).
    static func locale(code: String, region: String?) -> Locale {
        let standard = ["en": "GB", "pt": "PT"][code] ?? ""
        let land = region.flatMap { $0.isEmpty ? nil : $0 } ?? standard
        return Locale(identifier: land.isEmpty ? code : "\(code)_\(land)")
    }

    private static var cache: (code: String, bundle: Bundle)?

    static var bundle: Bundle {
        let current = code
        if let cache, cache.code == current { return cache.bundle }
        let found = Bundle.main.path(forResource: current, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (current, found)
        return found
    }
}

/// Texte des Kerns in einer bestimmten Sprache. Der Kern richtet sich sonst nach der Sprache des iPhones; stellt man die App
/// im Profil um, blieben Bezahlseite, Zustimmung und Einstellungen in der alten Sprache stehen.
enum CoreStrings {
    /// Leer bei „Wie das iPhone“ oder wenn das Paket nicht gefunden wird: Dann gilt der Kern selbst.
    static func table(language: String) -> [String: String] {
        guard !language.isEmpty,
              let core = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle").flatMap(Bundle.init(url:)),
              let file = core.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let table = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return table
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppLanguage.numbers, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.numbers)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.numbers)) }
}
