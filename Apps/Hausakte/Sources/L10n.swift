import Foundation

/// Sprache der App (Inhaber 14.12.2026: Auswahl im Profil, „Wie das iPhone“ + 8 Sprachen, sofort wirksam).
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum AppLang {
    static let key = "app.language"
    /// Reihenfolge wie in der Auswahl.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String {
        let chosen = choice
        if codes.contains(chosen) { return chosen }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum (z. B. „Montag“ / „lundi“).
    static var locale: Locale {
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current)
    }

    /// Name der Sprache in ihrer eigenen Sprache, z. B. „Français“.
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    static var bundle: Bundle {
        if let path = Bundle.main.path(forResource: current, ofType: "lproj"), let b = Bundle(path: path) { return b }
        return .main
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLang.locale, arguments: args)
}


extension Date {
    /// Datum kurz in Ziffern, z. B. „30.09.2027“ (Reihenfolge je nach Sprache).
    var numeric: String {
        formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(AppLang.locale))
    }

    /// Tag und Monat, z. B. „30.09.“ bzw. „30/09“.
    var dayMonth: String {
        formatted(.dateTime.day(.twoDigits).month(.twoDigits).locale(AppLang.locale))
    }

    /// Monat ausgeschrieben kurz, z. B. „Feb“.
    var monthShort: String {
        formatted(.dateTime.month(.abbreviated).locale(AppLang.locale))
    }

    /// Monat und Jahr, z. B. „Februar 2027“.
    var monthYear: String {
        formatted(.dateTime.month(.wide).year().locale(AppLang.locale))
    }

    var yearString: String {
        formatted(.dateTime.year().locale(AppLang.locale))
    }
}

extension Double {
    /// Betrag in Euro, z. B. „9,99 €“ (nur für den Beispielpreis, echte Preise kommen von Apple).
    func money(_ currency: String = "EUR") -> String {
        formatted(.currency(code: currency).locale(AppLang.locale))
    }
}
