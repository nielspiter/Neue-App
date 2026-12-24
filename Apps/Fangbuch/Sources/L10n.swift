import Foundation
import PhotoCore

/// Sprache der App (Inhaber 14.12.2026: Auswahl im Profil, „Wie das iPhone“ + 8 Sprachen, sofort wirksam).
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum FangLanguage {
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

    /// Merker: Die Systemsprache dieser App haben wir gesetzt (und dürfen sie wieder entfernen).
    static let systemKey = "app.language.system"

    /// Gewählte Sprache auch an iOS melden, damit Bezahlseite und Kern-Seiten ab dem nächsten Öffnen folgen.
    static func syncSystem(_ defaults: UserDefaults = .standard) {
        let chosen = defaults.string(forKey: key) ?? ""
        if codes.contains(chosen) {
            defaults.set([chosen], forKey: "AppleLanguages")
            defaults.set(true, forKey: systemKey)
        } else if defaults.bool(forKey: systemKey) {
            defaults.removeObject(forKey: "AppleLanguages")
            defaults.removeObject(forKey: systemKey)
        }
    }

    /// Sprache auch für die Seiten des Kerns (Bezahlseite, Zustimmung, Einstellungen), sofort und ohne Neustart.
    /// Vor dem Zeichnen aufrufen.
    static func syncCore() {
        CoreText.apply(language: codes.contains(choice) ? choice : nil, overrides: AppRecipe.coreTexts)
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
    FangLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: FangLanguage.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(FangLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(FangLanguage.locale)) }
}
