import Foundation
import SwiftUI
import PhotoCore

/// Sprachen der App (SOLL-Nachtrag 04:40): „Wie das iPhone“ und acht Sprachen, sofort umschaltbar unter Ich → Sprache.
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
        let choice = current
        if choice != .system { return choice.rawValue }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2))
            if supported.contains(code) { return code }
        }
        return "en"
    }

    /// Locale für Zahlen und Datum in der gewählten Sprache (Region des iPhones bleibt erhalten).
    static var locale: Locale { locale(code: resolvedCode, isSystem: current == .system, device: .current) }

    /// Datum und Satz immer in derselben Sprache: Kennt die App die Sprache des iPhones nicht, sind ihre Texte englisch;
    /// das Datum richtet sich dann ebenfalls danach und nicht nach dem iPhone.
    static func locale(code: String, isSystem: Bool, device: Locale) -> Locale {
        if isSystem, device.language.languageCode?.identifier == code { return device }
        return Locale(identifier: device.region.map { "\(code)_\($0.identifier)" } ?? code)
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
/// Trennpunkte „ · “ bekommen davor ein geschütztes Leerzeichen (`NoBreak.dots`, Blindtest v21): der Punkt steht nie
/// am Zeilenende.
func T(_ key: String) -> String {
    NoBreak.dots(LocalizedBundle.current.localizedString(forKey: key, value: nil, table: nil))
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguageChoice.locale, arguments: args)
}

extension String {
    /// Erster Buchstabe groß, für Wörter am Anfang einer Zeile („fringales“ → „Fringales“).
    var sentenceStart: String { prefix(1).uppercased(with: AppLanguageChoice.locale) + dropFirst() }
}

extension Double {
    /// Eine Nachkommastelle, z. B. "28,7".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguageChoice.locale)) }
    /// Zwei Nachkommastellen, z. B. "36,45".
    var twoDecimals: String { formatted(.number.precision(.fractionLength(2)).locale(AppLanguageChoice.locale)) }
}

extension Date {
    /// Datum in der gewählten Sprache, immer gregorianisch wie das Raster: Sonst hieße der 30. Dezember auf einem iPhone mit
    /// anderem Kalender „10. Radschab“. `device` nur für Tests.
    func appText(_ style: Date.FormatStyle, device: Calendar = .current) -> String {
        var style = style.locale(AppLanguageChoice.locale)
        style.calendar = TextLanguage.calendar(device: device)
        return formatted(style)
    }

    /// "Sa, 19. Dez." in der gewählten Sprache.
    var shortDay: String { FrenchDate.first(appText(Date.FormatStyle().weekday(.abbreviated).day().month(.abbreviated))) }
    /// "19. Dez."
    var dayMonth: String { FrenchDate.first(appText(Date.FormatStyle().day().month(.abbreviated))) }
    /// "19. Dezember"
    var dayMonthLong: String { FrenchDate.first(appText(Date.FormatStyle().day().month(.wide))) }
    /// "19.12." für die Beschriftung unter den Stielen.
    var dayMonthNumbers: String { appText(Date.FormatStyle().day().month(.defaultDigits)) }
    /// "4. Jul", "29. Sep", "25. Nov": Monat immer gleich gekürzt, für Spalten untereinander (Verlauf). Blindtest v13: Die
    /// übliche Kurzform mischt „Okt.“/„Sept.“ mit „Juli“; die Einzelform des Monats (`LLL`, deutsch „Jul“, „Sep“, „Okt“)
    /// ist einheitlich drei Buchstaben ohne Punkt. Reihenfolge und Trennzeichen kommen aus der Sprache (Vorlage „dMMM“).
    var dayMonthColumn: String {
        let locale = AppLanguageChoice.locale
        let f = DateFormatter()
        f.locale = locale
        f.calendar = CycleMath.calendar
        f.timeZone = CycleMath.calendar.timeZone
        let pattern = DateFormatter.dateFormat(fromTemplate: "dMMM", options: 0, locale: locale) ?? "d MMM"
        f.dateFormat = pattern.replacingOccurrences(of: "MMM", with: "LLL")
        return FrenchDate.first(f.string(from: self))
    }
    /// "Montag, 14. Dezember"
    var longDay: String { FrenchDate.first(appText(Date.FormatStyle().weekday(.wide).day().month(.wide))) }
    /// "Dezember 2026"
    var monthYear: String { appText(Date.FormatStyle().month(.wide).year()) }
}

/// Französisch schreibt den Monatsersten als „1er janvier“; das System liefert „1 janvier“. Andere Sprachen bleiben, wie sie
/// sind. Nur für Texte mit Monatsnamen, nicht für Zahlen wie „01/12“.
enum FrenchDate {
    static func first(_ text: String, language: String? = AppLanguageChoice.locale.language.languageCode?.identifier) -> String {
        guard language == "fr" else { return text }
        return text.replacingOccurrences(of: "(?<![0-9])1(?=[ \\u00A0\\u2009\\u202F\\u2013-])", with: "1er", options: .regularExpression)
    }
}

/// Zeitspanne in der Schreibweise der gewählten Sprache: „18.–20. Dez.“, „30. Dez. – 4. Jan.“; ein Tag: „18. Dez.“
enum DayRange {
    static func text(_ r: ClosedRange<Date>) -> String {
        let a = CycleMath.day(r.lowerBound), b = CycleMath.day(r.upperBound)
        if a == b { return a.dayMonth }
        // Über den Jahreswechsel schriebe das System beide Jahreszahlen dazu; das ist hier nur Ballast und zu breit.
        if CycleMath.calendar.component(.year, from: a) != CycleMath.calendar.component(.year, from: b) {
            return a.dayMonth + " – " + b.dayMonth
        }
        let f = DateIntervalFormatter()
        f.locale = AppLanguageChoice.locale
        f.calendar = CycleMath.calendar
        f.timeZone = CycleMath.calendar.timeZone
        f.dateTemplate = "dMMM"
        return FrenchDate.first(f.string(from: a, to: b))
    }
}

/// Die Frage auf „Heute“, ob die Periode noch andauerte: „Hattest du am 27. und 28. Dez. noch deine Periode?“
enum OpenQuestion {
    static func text(_ days: [Date], today: Date) -> String {
        guard let first = days.first, let last = days.last else { return "" }
        if days == [CycleMath.day(today)] { return T("today.ask.today") }
        let end = NoBreak.all(last.dayMonth)
        if days.count == 1 { return T("today.ask.one", end) }
        return T(days.count == 2 ? "today.ask.two" : "today.ask.days", NoBreak.all(short(first, before: last)), end)
    }

    /// Erster Tag ohne Monat, wenn der zweite ihn nennt: „27.“, „27“, „1er“. Englisch nennt den Monat zuerst und behält ihn.
    static func short(_ day: Date, before last: Date) -> String {
        let language = AppLanguageChoice.locale.language.languageCode?.identifier
        guard language != "en", CycleMath.calendar.isDate(day, equalTo: last, toGranularity: .month) else { return day.dayMonth }
        let number = CycleMath.calendar.component(.day, from: day)
        if language == "fr", number == 1 { return "1er" }
        return language == "de" ? "\(number)." : "\(number)"
    }
}

/// Geschützte Leerzeichen (U+00A0) für Wortgruppen, die nie getrennt werden sollen (Blindtest v19, Niederländisch:
/// „Menstruatie over 6 dagen · ca. / 25 dec“ und „Duur gemiddeld 5 / dagen“). Gilt in allen Sprachen, beim
/// Zusammensetzen der Texte, damit die Übersetzungen selbst normale Leerzeichen behalten.
enum NoBreak {
    static let space = "\u{00A0}"
    /// Trennpunkt zwischen zwei Teilen einer Zeile: geschütztes Leerzeichen VOR dem „·“, normales danach. So bricht die
    /// Zeile nur nach dem Punkt um, nie davor (Blindtest v21, NL: „Menstruatie over 6 dagen ·“ / „ca. 25 dec“).
    static let dot = "\u{00A0}· "

    /// Jeder Trennpunkt „ · “ im Text wird zu `dot`. Gilt für alle Texte aus `T()` und für zusammengesetzte Zeilen.
    static func dots(_ s: String) -> String {
        s.replacingOccurrences(of: " · ", with: dot)
    }

    /// Alle Leerzeichen geschützt: kurze Gruppen wie „ca. 25. Dez.“, „25 dec“, „in 6 Tagen“, „18.–20. Dez.“.
    static func all(_ s: String) -> String {
        s.replacingOccurrences(of: " ", with: space)
    }

    /// Nur Zahl und folgendes Wort („5 Tage“, „5 dagen“) sowie „Ø“ und Zahl („Ø 5“) zusammen; sonst darf die Zeile
    /// an jedem Leerzeichen umbrechen.
    static func numbers(_ s: String) -> String {
        s.replacingOccurrences(of: "([0-9]) ", with: "$1" + space, options: .regularExpression)
            .replacingOccurrences(of: "Ø ", with: "Ø" + space)
    }
}
