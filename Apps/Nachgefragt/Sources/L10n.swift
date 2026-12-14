import Foundation
import SwiftUI

/// Sprachen der App (SOLL.md Abschnitt 5): „Wie das iPhone“ und acht Sprachen, sofort umschaltbar im Profil.
/// Die Antwort-Sprache der KI folgt der App-Sprache (siehe `apply()`).
enum AppLanguageChoice: String, CaseIterable, Identifiable, Sendable {
    case system, de, en, fr, es, it, pt, nl, pl

    static let storageKey = "appLanguage"
    static let supported: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    var id: String { rawValue }

    /// Name der Sprache in ihrer eigenen Sprache (wie im iPhone).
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

    static var current: AppLanguageChoice {
        AppLanguageChoice(rawValue: UserDefaults.standard.string(forKey: storageKey) ?? "") ?? .system
    }

    /// Tatsächlich benutzter Sprachcode: gewählte Sprache oder die erste unterstützte Sprache des iPhones (sonst Englisch).
    static var resolvedCode: String {
        resolve(choice: current, preferred: Locale.preferredLanguages)
    }

    /// Reine Regel (testbar): gewählte Sprache, sonst erste unterstützte bevorzugte Sprache, sonst Englisch.
    static func resolve(choice: AppLanguageChoice, preferred: [String]) -> String {
        if choice != .system { return choice.rawValue }
        for pref in preferred {
            let code = String(pref.prefix(2)).lowercased()
            if supported.contains(code) { return code }
        }
        return "en"
    }

    /// Locale für Zahlen und Datum in der gewählten Sprache (Region des iPhones bleibt erhalten).
    static var locale: Locale {
        if current == .system { return .current }
        let region = Locale.current.region?.identifier
        return Locale(identifier: region.map { "\(resolvedCode)_\($0)" } ?? resolvedCode)
    }

    /// Nach einer Auswahl aufrufen. Der Kern schickt die Sprache aus `Locale.preferredLanguages` an die KI;
    /// darum setzt die App die bevorzugte Sprache dieser App (nur diese App, nicht das iPhone).
    /// Texte der App wechseln sofort; Texte des Kerns (Bezahlseite, Zustimmung) beim nächsten Start.
    static func apply(_ choice: AppLanguageChoice, defaults: UserDefaults = .standard) {
        defaults.set(choice.rawValue, forKey: storageKey)
        if choice == .system {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([choice.rawValue], forKey: "AppleLanguages")
        }
    }
}

/// Bündel der gewählten Sprache (zwischengespeichert, beim Umschalten neu geladen).
enum LocalizedBundle {
    private static var cache: (code: String, bundle: Bundle)?

    static var current: Bundle {
        let code = AppLanguageChoice.resolvedCode
        if let cache, cache.code == code { return cache.bundle }
        let bundle = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (code, bundle)
        return bundle
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    LocalizedBundle.current.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguageChoice.locale, arguments: args)
}

extension Date {
    /// „Mo., 14. Dez., 18:30“ in der gewählten Sprache.
    var noteStamp: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute().locale(AppLanguageChoice.locale))
    }

    /// „2026-12-14“ für die KI.
    var isoDay: String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
}
