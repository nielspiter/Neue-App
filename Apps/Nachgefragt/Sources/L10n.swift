import Foundation
import SwiftUI
import PhotoCore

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
    static var locale: Locale { locale(for: current) }

    static func locale(for choice: AppLanguageChoice) -> Locale {
        let region = Locale.current.region?.identifier
        let code = resolve(choice: choice, preferred: Locale.preferredLanguages)
        return Locale(identifier: region.map { "\(code)_\($0)" } ?? code)
    }

    /// Nach einer Auswahl aufrufen. Alle Texte der App und des Kerns (Bezahlseite, Profil) wechseln sofort.
    /// `AppleLanguages` gilt nur für diese App und sorgt dafür, dass auch Apples Fragen nach Kamera und Mikrofon
    /// ab dem nächsten Start in dieser Sprache kommen.
    static func apply(_ choice: AppLanguageChoice, defaults: UserDefaults = .standard) {
        defaults.set(choice.rawValue, forKey: storageKey)
        if choice == .system {
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set([choice.rawValue], forKey: "AppleLanguages")
        }
        syncCore()
    }

    /// Texte des Kerns und Antwortsprache der KI an die App-Sprache angleichen. Beim Start und nach jedem Wechsel.
    static func syncCore() {
        CoreText.apply(language: resolvedCode, overrides: AppRecipe.coreTexts)
    }

    /// „Alle Daten löschen“: wieder wie das iPhone.
    static func reset(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: storageKey)
        defaults.removeObject(forKey: "AppleLanguages")
        syncCore()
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

/// Text des Kerns in der gewählten Sprache (mit den eigenen Wortlauten aus `AppRecipe.coreTexts`).
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLanguageChoice.locale, arguments: args)
}

extension Date {
    /// Grundform jeder Datumsanzeige: gewählte Sprache, immer gregorianisch. Ohne Kalenderangabe stünde auf einem iPhone mit
    /// Region Saudi-Arabien das islamische Datum da.
    static func shownStyle(locale: Locale = AppLanguageChoice.locale) -> Date.FormatStyle {
        Date.FormatStyle(locale: locale, calendar: TextLanguage.calendar)
    }

    /// „Mo., 14. Dez., 18:30“ in der gewählten Sprache.
    var noteStamp: String {
        formatted(Date.shownStyle().weekday(.abbreviated).day().month(.abbreviated).hour().minute())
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
