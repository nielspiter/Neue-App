import Foundation
import PhotoCore

/// Sprache der App (Auswahl im Profil, „Wie das iPhone“ + 8 Sprachen, sofort wirksam).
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
        locale(isChosen: !choice.isEmpty, language: current, device: .autoupdatingCurrent)
    }

    /// Spricht das iPhone eine Sprache, die die App nicht hat, folgen Zahlen und Datum den Texten und nicht dem iPhone.
    static func locale(isChosen: Bool, language: String, device: Locale) -> Locale {
        if !isChosen, device.language.languageCode?.identifier == language { return device }
        return Locale(identifier: language == "en" ? "en_GB" : language)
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

/// Eigene Wortlaute für Texte des Kerns (Schlüssel „kern.…“) in der gewählten Sprache.
enum KernTexts {
    static func own(language: String = AppLang.current) -> [String: String] {
        guard let file = Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let data = try? Data(contentsOf: file),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil),
              let table = plist as? [String: String] else { return [:] }
        var out: [String: String] = [:]
        for (key, value) in table where key.hasPrefix("kern.") { out[String(key.dropFirst(5))] = value }
        return out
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

extension String {
    /// Für die Anzeige: „Tierarzt“ bleibt am Zeilenende ganz, statt als „Tier-arzt“ zu brechen.
    var keepingVetWhole: String { replacingOccurrences(of: "Tierarzt", with: "Tier\u{2060}arzt") }
}

/// Datum und Abstände in der Sprache der App.
enum Dates {
    static func short(_ date: Date) -> String { date.formatted(.appDateTime.day().month(.abbreviated).locale(AppLang.locale)) }
    static func medium(_ date: Date) -> String { date.formatted(.appDateTime.day().month(.abbreviated).year().locale(AppLang.locale)) }
    static func weekday(_ date: Date) -> String { date.formatted(.appDateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)) }
    /// „12. April“
    static func day(_ date: Date) -> String {
        let text = date.formatted(.appDateTime.day().month(.wide).locale(AppLang.locale))
        // Französisch schreibt den Monatsersten „1er janvier“.
        return AppLang.locale.language.languageCode == .french && text.hasPrefix("1 ") ? "1er" + text.dropFirst() : text
    }
    /// „Dezember“
    static func monthName(_ date: Date) -> String { date.formatted(.appDateTime.month(.wide).locale(AppLang.locale)) }
    static func month(_ date: Date) -> String { date.formatted(.appDateTime.month(.wide).year().locale(AppLang.locale)) }

    /// Kalendertage zwischen zwei Zeitpunkten: gestern Abend ist vor einem Tag, auch wenn erst zehn Stunden vergangen sind.
    static func days(from start: Date, to end: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let a = calendar.startOfDay(for: start), b = calendar.startOfDay(for: end)
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }

    /// „heute“, „vor 1 Tag“, „vor 4 Tagen“, danach das Datum.
    static func ago(_ date: Date, now: Date = .now) -> String {
        let count = days(from: date, to: now)
        if count <= 0 { return T("date.today") }
        return count <= 14 ? T("date.ago", count) : medium(date)
    }
}
