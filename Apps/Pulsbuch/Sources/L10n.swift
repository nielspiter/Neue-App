import Foundation
import SwiftUI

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
    /// Datum/Uhrzeit in der gewählten App-Sprache (nicht nur der des iPhones).
    func shown(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        formatted(Date.FormatStyle(date: date, time: time, locale: LanguageChoice.locale))
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// „Mo. 14. Dez.“
    var weekdayDay: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(LanguageChoice.locale))
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Kurzer Wochentag ohne Punkt: „Mo“, „lun“.
    var weekdayShort: String {
        formatted(.dateTime.weekday(.short).locale(LanguageChoice.locale)).replacingOccurrences(of: ".", with: "")
    }

    /// „Okt“
    var monthShort: String {
        formatted(.dateTime.month(.abbreviated).locale(LanguageChoice.locale)).replacingOccurrences(of: ".", with: "")
    }

    /// „9.12.“, bei einem anderen Jahr mit Jahreszahl.
    func dayMonth(now: Date = AppClock.now, calendar: Calendar = .current) -> String {
        let isThisYear = calendar.component(.year, from: self) == calendar.component(.year, from: now)
        let style = Date.FormatStyle.dateTime.day().month(.defaultDigits).locale(LanguageChoice.locale)
        return isThisYear ? formatted(style) : formatted(style.year(.twoDigits))
    }

    /// „Mittwoch“
    var weekdayLong: String { formatted(.dateTime.weekday(.wide).locale(LanguageChoice.locale)) }

    /// „Mittwoch, 9. Dezember“
    var longDay: String {
        formatted(.dateTime.weekday(.wide).day().month(.wide).locale(LanguageChoice.locale))
    }

    /// „17. Dezember“, zusammengehalten.
    var dayMonthLong: String {
        formatted(.dateTime.day().month(.wide).locale(LanguageChoice.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }
}
