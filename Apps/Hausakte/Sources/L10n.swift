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
        choice.isEmpty ? .autoupdatingCurrent : Locale(identifier: current)
    }

    /// Daten zählen immer gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen Kalender führt: Sonst stünde bei
    /// einer Frist „1448“. Zeitzone und erster Wochentag bleiben die des iPhones.
    static func calendar(device: Calendar = .current) -> Calendar {
        var result = TextLanguage.calendar(device: device)
        result.locale = locale
        return result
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

/// Text mit Einzahl und Mehrzahl: `key.one`, `key.few` (Polnisch 2 bis 4) und `key` für alle übrigen Zahlen.
/// Ohne weitere Angaben steht die Zahl selbst im Text.
func T(_ key: String, count: Int, _ args: CVarArg...) -> String {
    let form = key + Plural.suffix(count, language: AppLang.current)
    let found = T(form)
    let values: [CVarArg] = args.isEmpty ? [count] : args
    return String(format: found == form ? T(key) : found, locale: AppLang.locale, arguments: values)
}

enum Plural {
    static func suffix(_ n: Int, language: String) -> String {
        let count = abs(n)
        switch language {
        case "fr": return count < 2 ? ".one" : ""
        case "pl":
            if count == 1 { return ".one" }
            let isTeen = (12...14).contains(count % 100)
            return (2...4).contains(count % 10) && !isTeen ? ".few" : ""
        default: return count == 1 ? ".one" : ""
        }
    }
}

extension Date {
    /// Jede Datumsanzeige läuft hierüber: gewählte Sprache, gregorianischer Kalender.
    func text(_ style: Date.FormatStyle, device: Calendar = .current) -> String {
        var own = style
        own.locale = AppLang.locale
        own.calendar = AppLang.calendar(device: device)
        return formatted(own)
    }

    /// Datum kurz in Ziffern, z. B. „30.09.2027“ (Reihenfolge je nach Sprache).
    var numeric: String {
        text(.dateTime.day(.twoDigits).month(.twoDigits).year())
    }

    /// Tag und Monat für die großen Zahlen, z. B. „15. Feb“ (ohne Abkürzungspunkt, bricht nicht um).
    var shortDay: String {
        Self.tidy(text(.dateTime.day().month(.abbreviated)))
    }

    /// Dasselbe mit Jahr, z. B. „31. Dez 2027“.
    var shortDate: String {
        Self.tidy(text(.dateTime.day().month(.abbreviated).year()))
    }

    /// Tag und Monat ausgeschrieben, z. B. „15. Februar“.
    var longDay: String {
        Self.tidy(text(.dateTime.day().month(.wide)))
    }

    /// Dasselbe mit Jahr, z. B. „31. Dezember 2027“.
    var longDate: String {
        Self.tidy(text(.dateTime.day().month(.wide).year()))
    }

    /// Ausgeschrieben, das Jahr nur, wenn es sonst unklar wäre („15. Februar“ im Dezember davor braucht keins).
    func plainDay(from now: Date = AppClock.now) -> String { needsYear(from: now) ? longDate : longDay }

    /// Dasselbe kurz.
    func plainShortDay(from now: Date = AppClock.now) -> String { needsYear(from: now) ? shortDate : shortDay }

    private func needsYear(from now: Date) -> Bool {
        if AppLang.calendar().isDate(self, equalTo: now, toGranularity: .year) { return false }
        return !(0..<300).contains(daysUntil(self, from: now))
    }

    static func tidy(_ text: String) -> String {
        text.replacingOccurrences(of: "(?<=\\p{L})\\.", with: "", options: .regularExpression)
            .replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Monat und Jahr, z. B. „Februar 2027“.
    var monthYear: String {
        text(.dateTime.month(.wide).year())
    }

    var yearString: String {
        text(.dateTime.year())
    }
}

extension Double {
    /// Betrag in Euro, z. B. „9,99 €“ (nur für den Beispielpreis, echte Preise kommen von Apple).
    func money(_ currency: String = "EUR") -> String {
        formatted(.currency(code: currency).locale(AppLang.locale))
    }
}
