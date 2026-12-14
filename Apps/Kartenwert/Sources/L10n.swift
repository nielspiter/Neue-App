import Foundation

/// Sprachauswahl in der App (SOLL.md Nachtrag 14.12.2026 04:40): Profil → „Sprache“ mit „Wie das iPhone“ und acht Sprachen.
/// Die Wahl liegt nur lokal (UserDefaults). Leer = Sprache des iPhones. `T()` liest die Texte aus dem passenden `<sprache>.lproj`,
/// die App zeichnet sich beim Wechsel sofort neu (`.id` an der Wurzel). Eigener Name statt `AppLanguage`, damit der gleichnamige
/// Typ des Kerns (Sprache für die Auswertung) nicht verdeckt wird.
enum AppLang {
    static let key = "kartenwert.language"
    /// Reihenfolge wie in der Auswahl; jede Sprache in ihrem eigenen Namen.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    static let names: [String: String] = [
        "de": "Deutsch", "en": "English", "fr": "Français", "es": "Español",
        "it": "Italiano", "pt": "Português", "nl": "Nederlands", "pl": "Polski",
    ]

    /// Gewählte Sprache oder `nil` (= wie das iPhone); unbekannte Werte zählen als `nil`.
    static func choice(_ defaults: UserDefaults = .standard) -> String? {
        guard let code = defaults.string(forKey: key), codes.contains(code) else { return nil }
        return code
    }

    /// Sprache, in der die App ihre Texte zeigt.
    static func current(_ defaults: UserDefaults = .standard) -> String {
        if let code = choice(defaults) { return code }
        let first = Bundle.main.preferredLocalizations.first ?? "de"
        return codes.contains(first) ? first : "en"
    }

    /// Speichert die Wahl. Zusätzlich bekommt iOS die Sprache als bevorzugte Sprache dieser App (`AppleLanguages`):
    /// Texte des Kerns und die Sprache der Auswertung folgen damit ab dem nächsten Start; die eigenen Texte sofort.
    static func set(_ code: String?, _ defaults: UserDefaults = .standard) {
        if let code, codes.contains(code) {
            defaults.set(code, forKey: key)
            defaults.set([code], forKey: "AppleLanguages")
        } else {
            defaults.removeObject(forKey: key)
            defaults.removeObject(forKey: "AppleLanguages")
        }
    }

    /// Alle Sprachpakete einmal geladen (T() läuft sehr oft).
    private static let bundles: [String: Bundle] = {
        var result: [String: Bundle] = [:]
        for code in codes {
            if let path = Bundle.main.path(forResource: code, ofType: "lproj"), let bundle = Bundle(path: path) {
                result[code] = bundle
            }
        }
        return result
    }()

    /// Sprachpaket der gewählten Sprache; ohne Wahl das normale Paket (iOS wählt dann selbst).
    static var bundle: Bundle {
        guard let code = choice(), let bundle = bundles[code] else { return .main }
        return bundle
    }

    /// Für Zahlen, Beträge und Datum: gewählte Sprache mit der Region des iPhones (Währung bleibt die des Landes).
    static var locale: Locale {
        guard let code = choice() else { return .current }
        if let region = Locale.current.region?.identifier { return Locale(identifier: "\(code)_\(region)") }
        return Locale(identifier: code)
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppLang.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppLang.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLang.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLang.locale)) }
}
