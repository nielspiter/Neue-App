import Foundation
import SwiftUI
import PhotoCore

/// Sprachauswahl in der App (Inhaber 14.12.2026, SOLL-Nachtrag 04:40): „Wie das iPhone“ oder eine der 8 Sprachen.
/// Die Wahl liegt nur lokal (UserDefaults) und wirkt sofort: `T()` liest aus dem passenden `<sprache>.lproj`,
/// die Wurzel der App wird über `.id(code)` neu gezeichnet.
enum LanguageChoice {
    static let storageKey = "pb.language"
    /// Leer = wie das iPhone.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in ihr selbst (Deutsch, English, Français …).
    static func ownName(_ code: String) -> String {
        Locale(identifier: code).localizedString(forLanguageCode: code)?.capitalized(with: Locale(identifier: code)) ?? code
    }

    /// Gewählter Code oder leer.
    static var stored: String { UserDefaults.standard.string(forKey: storageKey) ?? "" }

    /// Tatsächlich verwendete Sprache: Wahl, sonst die erste unterstützte Sprache des iPhones, sonst Englisch.
    static var effective: String {
        let s = stored
        if codes.contains(s) { return s }
        for pref in Locale.preferredLanguages {
            let c = String(pref.prefix(2))
            if codes.contains(c) { return c }
        }
        return "en"
    }

    /// Für Datum und Zahlen: Sprache wie angezeigt, Land und 12- oder 24-Stunden-Uhr wie im iPhone eingestellt.
    static var locale: Locale { locale(code: effective, device: .current) }

    static func locale(code: String, device: Locale) -> Locale {
        if device.language.languageCode?.identifier == code { return device }
        var parts = Locale.Components(languageCode: Locale.LanguageCode(code), languageRegion: device.region)
        parts.hourCycle = device.hourCycle
        return Locale(components: parts)
    }

    /// Nur für Anzeigen: Tag, Monat und Jahr stehen immer im gregorianischen Kalender, auch wenn das iPhone (z. B. Region Saudi-Arabien)
    /// einen anderen führt. Sonst stünde beim Abbuchungstag „8 Rajab“. Zeitzone und erster Wochentag bleiben die des iPhones.
    /// Tage und Zeiträume rechnet die App weiter mit `Calendar.current`.
    static func calendar(device: Calendar = .current) -> Calendar {
        guard device.identifier != .gregorian else { return device }
        var result = Calendar(identifier: .gregorian)
        result.locale = locale
        result.timeZone = device.timeZone
        result.firstWeekday = device.firstWeekday
        return result
    }

    private static var cache: (code: String, bundle: Bundle)?
    /// `T()` ist an keinen Strang gebunden. Ohne Schloss könnten zwei gleichzeitig in `cache` schreiben, und die App bräche ab.
    private static let lock = NSLock()
    static var bundle: Bundle {
        let code = effective
        lock.lock()
        defer { lock.unlock() }
        if let c = cache, c.code == code { return c.bundle }
        let b = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache = (code, b)
        return b
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    let text = LanguageChoice.bundle.localizedString(forKey: key, value: nil, table: nil)
    if text != key { return text }
    return Bundle.main.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LanguageChoice.locale, arguments: args)
}

/// Zählwort in der richtigen Form: „1 Messung“, „2 Messungen“, polnisch „2 pomiary“, „5 pomiarów“.
enum Plural: String {
    case one, few, other

    init(_ n: Int, language: String = LanguageChoice.effective) {
        switch language {
        case "fr": self = n < 2 ? .one : .other
        case "pl":
            if n == 1 { self = .one } else {
                let small = (2...4).contains(n % 10) && !(12...14).contains(n % 100)
                self = small ? .few : .other
            }
        default: self = n == 1 ? .one : .other
        }
    }
}

/// „12 Messungen“. Schlüssel: `<key>.one`, `<key>.few`, `<key>.other`.
func TN(_ key: String, _ n: Int) -> String {
    T("\(key).\(Plural(n).rawValue)", n)
}

extension String {
    /// Hält die letzten beiden Wörter zusammen, damit kein Wort allein in der letzten Zeile steht.
    var withoutWidow: String {
        guard let space = lastIndex(of: " ") else { return self }
        return replacingCharacters(in: space...space, with: "\u{00A0}")
    }
}

extension Double {
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(LanguageChoice.locale)) }
}

extension Date {
    /// Jede Datumsanzeige der App läuft hierüber: in der gewählten Sprache und im gregorianischen Kalender.
    func text(_ style: Date.FormatStyle, locale: Locale = LanguageChoice.locale, device: Calendar = .current) -> String {
        var own = style
        own.locale = locale
        own.calendar = LanguageChoice.calendar(device: device)
        return formatted(own)
    }

    /// Datum/Uhrzeit in der gewählten App-Sprache (nicht nur der des iPhones).
    func shown(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        text(Date.FormatStyle(date: date, time: time))
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// „Mo. 14. Dez.“
    var weekdayDay: String {
        text(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Kurzer Wochentag ohne Punkt: „Mo“, „lun“.
    var weekdayShort: String {
        text(.dateTime.weekday(.short)).replacingOccurrences(of: ".", with: "")
    }

    /// „Okt“
    var monthShort: String {
        text(.dateTime.month(.abbreviated)).replacingOccurrences(of: ".", with: "")
    }

    /// „9.12.“, bei einem anderen Jahr mit Jahreszahl.
    func dayMonth(now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> String {
        // Das Jahr, das auch dasteht: das gregorianische.
        let own = LanguageChoice.calendar(device: calendar)
        let isThisYear = own.component(.year, from: self) == own.component(.year, from: now)
        let style = Date.FormatStyle.dateTime.day().month(.defaultDigits)
        return isThisYear ? text(style) : text(style.year(.twoDigits))
    }

    /// „Mittwoch“
    var weekdayLong: String { text(.dateTime.weekday(.wide)) }

    /// „Mittwoch, 9. Dezember“
    var longDay: String {
        text(.dateTime.weekday(.wide).day().month(.wide))
    }

    /// „17. Dezember“, zusammengehalten.
    var dayMonthLong: String {
        text(.dateTime.day().month(.wide)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// „17. Dez.“
    var dayMonthShort: String { text(.dateTime.day().month(.abbreviated)) }
}
