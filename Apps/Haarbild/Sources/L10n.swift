import Foundation
import PhotoCore

/// Sprache der App: Auswahl unter „Ich“, „Wie das iPhone“ und acht Sprachen, sofort wirksam.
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
        // „English“ in der App ist britisches Englisch, also auch das Datum: 31/01 statt 01/31.
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current == "en" ? "en_GB" : current)
    }

    /// Name der Sprache in ihrer eigenen Sprache, z. B. „Français“.
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    /// Neue Wahl speichern und sofort an den Kern geben, bevor neu gezeichnet wird.
    static func choose(_ code: String) {
        UserDefaults.standard.set(code, forKey: key)
        applyToCore()
    }

    /// Texte des Kerns (Fragebogen, Zustimmung, Bezahlseite) und Antworten der KI folgen derselben Wahl.
    static func applyToCore() {
        CoreText.apply(language: codes.contains(choice) ? choice : nil)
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

/// Ist die erste Zahl eine 1 und gibt es den Text auch in der Einzahl („<schlüssel>.one“), wird dieser genommen.
func T(_ key: String, _ args: CVarArg...) -> String {
    var format = T(key)
    if args.lazy.compactMap({ $0 as? Int }).first == 1 {
        let one = T(key + ".one")
        if one != key + ".one" { format = one }
    }
    return String(format: format, locale: AppLang.locale, arguments: args)
}

/// Datum in der gewählten Sprache.
extension AppLang {
    /// Immer gregorianisch: Ohne Kalenderangabe zeigt ein iPhone mit Region Saudi-Arabien islamische Daten.
    static func dates(_ style: Date.FormatStyle, locale: Locale = AppLang.locale,
                      calendar: Calendar = TextLanguage.calendar) -> Date.FormatStyle {
        var result = style.locale(locale)
        result.calendar = calendar
        return result
    }
}

extension Date {
    /// „22. Dez.“
    var shortDay: String { formatted(AppLang.dates(.dateTime.day().month(.abbreviated))) }
    /// „22. Dezember“
    var dayMonth: String { formatted(AppLang.dates(.dateTime.day().month(.wide))) }
    /// „Dienstag, 22. Dezember“
    var longDay: String { formatted(AppLang.dates(.dateTime.weekday(.wide).day().month(.wide))) }
    /// „22. Dezember 2026“
    var fullDay: String { formatted(AppLang.dates(.dateTime.day().month(.wide).year())) }
    /// „22. Dez. 2026“
    var mediumDay: String { formatted(AppLang.dates(.dateTime.day().month(.abbreviated).year())) }
    var monthYear: String { formatted(AppLang.dates(.dateTime.month(.wide).year())) }
}
