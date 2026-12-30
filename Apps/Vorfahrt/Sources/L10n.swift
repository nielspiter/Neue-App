import Foundation
import PhotoCore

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
        // „English“ in der App ist britisches Englisch, also auch das Datum: 31/01 statt 01/31.
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current == "en" ? "en_GB" : current)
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

/// Sprache der Übungsfragen und Schilder-Texte (vorhanden: Deutsch, Englisch). Leer = passend zur App-Sprache.
enum ContentLang {
    static let key = "content.language"
    static let codes = ["de", "en"]

    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    static var current: String { resolve(choice: choice, app: AppLang.current) }

    /// Englisch nur, wenn gewählt oder App auf Englisch; sonst Deutsch (Sprache der Prüfung).
    static func resolve(choice: String, app: String) -> String {
        if codes.contains(choice) { return choice }
        return app == "en" ? "en" : "de"
    }
}

/// Texte des Kerns in der gewählten App-Sprache. Der Kern selbst folgt nur der iPhone-Sprache; ohne diese Übergabe
/// wären Bezahlseite und Fehlermeldungen in einer anderen Sprache als der Rest der App.
enum KernTexts {
    static func all(language: String = AppLang.current) -> [String: String] {
        var out = base(language: language)
        for (key, value) in own(language: language) { out[key] = value }
        return out
    }

    /// Vorhandene Übersetzungen des Kerns.
    static func base(language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let core = Bundle(url: url),
              let file = core.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language)
        else { return [:] }
        return table(file)
    }

    /// Eigene Wortlaute der App (Schlüssel „kern.…“): Einmalkauf statt Abo, Anrede wie in der App.
    static func own(language: String) -> [String: String] {
        guard let file = Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language)
        else { return [:] }
        var out: [String: String] = [:]
        for (key, value) in table(file) where key.hasPrefix("kern.") { out[String(key.dropFirst(5))] = value }
        return out
    }

    private static func table(_ url: URL) -> [String: String] {
        guard let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) else { return [:] }
        return plist as? [String: String] ?? [:]
    }
}

extension Date.FormatStyle {
    /// Datum und Uhrzeit in der gewählten Sprache, immer gregorianisch: Mit der Region Saudi-Arabien stünde sonst ein anderer Monat da.
    static var app: Date.FormatStyle { Date.FormatStyle(locale: AppLang.locale, calendar: TextLanguage.calendar) }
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

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLang.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLang.locale)) }
}

/// Weiche Trennstellen für lange Wörter bei sehr großer Schrift. Ohne sie bricht iOS „entgegenkommt“ vor dem letzten Buchstaben um.
enum Hyphens {
    static func soft(_ text: String, language: String) -> String {
        let locale = Locale(identifier: language) as CFLocale
        guard CFStringIsHyphenationAvailableForLocale(locale) else { return text }
        return text.components(separatedBy: " ").map { word($0, locale) }.joined(separator: " ")
    }

    private static func word(_ w: String, _ locale: CFLocale) -> String {
        let length = (w as NSString).length
        guard length >= 10 else { return w }
        let out = NSMutableString(string: w)
        var end = length - 2
        // Von hinten nach vorn: So bleiben die Stellen davor gültig.
        while end > 3 {
            let at = CFStringGetHyphenationLocationBeforeIndex(w as CFString, end, CFRange(location: 0, length: length), 0, locale, nil)
            guard at >= 3, at < end else { break }
            out.insert("\u{00AD}", at: at)
            end = at
        }
        return out as String
    }
}
