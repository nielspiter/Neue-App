import Foundation

/// Sprachauswahl in der App (Inhaber 14.12.2026, SOLL.md Nachtrag 04:40): „Wie das iPhone“ oder eine der 8 Sprachen.
/// Die Wahl liegt lokal in UserDefaults; `T()` liest bei jedem Aufruf die gewählte Sprache, die Wurzel-Ansicht
/// wird beim Wechsel über `.id(...)` neu gezeichnet, darum wirkt der Wechsel sofort.
enum AppLanguage {
    static let storageKey = "app.language"
    /// Sprach-Kürzel und Name in der eigenen Sprache (nicht übersetzt, damit jeder seine Sprache findet).
    static let all: [(code: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski"),
    ]

    /// Gewählte Sprache; leer = wie das iPhone.
    static var chosen: String {
        get { UserDefaults.standard.string(forKey: storageKey) ?? "" }
        set {
            UserDefaults.standard.set(newValue, forKey: storageKey)
            // Bezahlseite und allgemeine Bildschirme des Kerns lesen die Sprache von iOS. Mit diesem Eintrag laufen sie ab dem
            // nächsten Start in derselben Sprache; „wie das iPhone“ nimmt ihn wieder weg.
            if !all.contains(where: { $0.code == newValue }) {
                UserDefaults.standard.removeObject(forKey: "AppleLanguages")
            } else {
                UserDefaults.standard.set([newValue], forKey: "AppleLanguages")
            }
        }
    }

    /// Sprache, in der die App tatsächlich läuft (gewählt oder die beste Übereinstimmung mit dem iPhone).
    static var effective: String {
        let pick = chosen
        if !pick.isEmpty, all.contains(where: { $0.code == pick }) { return pick }
        return Bundle.main.preferredLocalizations.first.map { String($0.prefix(2)) } ?? "en"
    }

    private static var cache: [String: Bundle] = [:]
    private static let lock = NSLock()

    /// Bundle mit den Texten der laufenden Sprache.
    static var bundle: Bundle {
        let code = effective
        lock.lock(); defer { lock.unlock() }
        if let cached = cache[code] { return cached }
        let found = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cache[code] = found
        return found
    }

    /// Für Zahlen und Datum: gewählte Sprache, sonst die Einstellung des iPhones.
    static var locale: Locale {
        chosen.isEmpty ? .current : Locale(identifier: chosen)
    }

    /// Kalender mit Wochentagen in der App-Sprache; der erste Wochentag bleibt der des iPhones.
    static var calendar: Calendar {
        var calendar = Calendar.current
        let first = calendar.firstWeekday
        calendar.locale = locale
        calendar.firstWeekday = first
        return calendar
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguage.locale, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLanguage.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.locale)) }
}

extension Double {
    /// Eine Nachkommastelle mit Punkt, unabhängig von der Sprache (für die KI).
    var oneDecimalPlain: String { String(format: "%.1f", self) }
}

extension Date {
    /// Datum in der App-Sprache (`formatted(date:time:)` nähme immer die des iPhones).
    func text(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        formatted(Date.FormatStyle(date: date, time: time, locale: AppLanguage.locale))
    }

    /// Abstand zu heute in Worten („gestern“, „letzte Woche“, „vor 3 Tagen“) in der App-Sprache, nicht der des iPhones.
    var relativeNamed: String {
        formatted(Date.RelativeFormatStyle(presentation: .named, locale: AppLanguage.locale))
    }
}
