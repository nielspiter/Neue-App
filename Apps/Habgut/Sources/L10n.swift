import Foundation
import PhotoCore

/// Sprache der App: „wie das iPhone“ oder eine von acht Sprachen, sofort wirksam. Gespeichert nur auf dem iPhone.
enum AppLang {
    static let key = "app.language"
    /// Reihenfolge wie in der Auswahl.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String { resolve(choice: choice, preferred: Locale.preferredLanguages) }

    static func resolve(choice: String, preferred: [String]) -> String {
        if codes.contains(choice) { return choice }
        for language in preferred {
            let code = String(language.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum. „English“ in der App ist britisches Englisch (Tag vor Monat).
    static var locale: Locale {
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current == "en" ? "en_GB" : current)
    }

    /// Name der Sprache in ihrer eigenen Sprache, z. B. „Français“.
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    static var bundle: Bundle { bundle(for: current) }

    static func bundle(for code: String) -> Bundle {
        if let path = Bundle.main.path(forResource: code, ofType: "lproj"), let found = Bundle(path: path) { return found }
        return .main
    }

    /// Endung für Einzahl und kleine Mehrzahl: ".one" bei 1, im Polnischen ".few" bei 2 bis 4 (nicht 12 bis 14).
    static func pluralSuffix(_ number: Int, language: String) -> String? {
        if number == 1 { return ".one" }
        guard language == "pl" else { return nil }
        let last = number % 10
        let lastTwo = number % 100
        return (2...4).contains(last) && !(12...14).contains(lastTwo) ? ".few" : nil
    }
}

/// Eigene Wortlaute dieser App für Texte des Kerns (Schlüssel „kern.…“ in den Sprachdateien).
enum KernTexts {
    static func own(language: String = AppLang.current) -> [String: String] {
        guard let file = Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let data = try? Data(contentsOf: file),
              let table = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: String] else { return [:] }
        var out: [String: String] = [:]
        for (key, value) in table where key.hasPrefix("kern.") { out[String(key.dropFirst(5))] = value }
        return out
    }
}

/// Übersetzter Text dieser App in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLang.bundle.localizedString(forKey: key, value: nil, table: nil)
}

/// Ist das erste Argument eine Zahl (Int), wird die passende Einzahl oder Mehrzahl genommen, falls es sie gibt.
func T(_ key: String, _ args: CVarArg...) -> String {
    var format = T(key)
    if let number = args.first as? Int, let suffix = AppLang.pluralSuffix(number, language: AppLang.current) {
        let special = T(key + suffix)
        if special != key + suffix { format = special }
    }
    return String(format: format, locale: AppLang.locale, arguments: args)
}

extension Date.FormatStyle {
    /// Datum in der Sprache der App, immer gregorianisch: Auf Geräten mit Region Saudi-Arabien stünden sonst islamische Daten in Liste und PDF.
    static func app(_ date: Date.FormatStyle.DateStyle? = nil, device: Calendar = .current) -> Date.FormatStyle {
        Date.FormatStyle(date: date, time: .omitted, locale: AppLang.locale, calendar: TextLanguage.calendar(device: device))
    }
}

extension Date {
    /// "24. Dezember 2026" in der Sprache der App.
    var longText: String { formatted(Date.FormatStyle.app(.long)) }
    /// "24. Dez. 2026".
    var shortText: String { formatted(Date.FormatStyle.app(.abbreviated)) }
    /// "24. Dezember", das Jahr nur, wenn es nicht das laufende ist.
    var dayText: String {
        guard TextLanguage.calendar.isDate(self, equalTo: .now, toGranularity: .year) else { return longText }
        return formatted(Date.FormatStyle.app().day().month(.wide))
    }
    /// "24.12.2026".
    var numericText: String { formatted(Date.FormatStyle.app(.numeric)) }
}
