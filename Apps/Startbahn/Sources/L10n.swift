import Foundation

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

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(AppLang.locale)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(AppLang.locale)) }
}

extension Double {
    /// Betrag in Euro (oder der Währung des Falls), z. B. „84,90 €“; ganze Beträge ohne Nachkommastellen („600 €“, wie in der Verordnung).
    func money(_ currency: String = "EUR") -> String {
        let digits = self == rounded() ? 0 : 2
        return formatted(.currency(code: currency).precision(.fractionLength(digits)).locale(AppLang.locale))
    }
}

extension Date {
    /// Kurzes Datum in der gewählten Sprache, z. B. „Mo., 14. Dez.“, am Ort des Flughafens (nicht am Ort des iPhones):
    /// Abflug New York 14.12. 18:40 bleibt der 14.12., auch wenn es in Wien schon der 15. ist.
    func shortDay(in tz: TimeZone?) -> String { day(.dateTime.weekday(.abbreviated).day().month(.abbreviated), in: tz) }

    /// Mit Jahr, für das Schreiben an die Airline.
    func fullDay(in tz: TimeZone?) -> String { day(.dateTime.day().month(.wide).year(), in: tz) }

    func day(_ style: Date.FormatStyle, in tz: TimeZone?) -> String {
        var s = style.locale(AppLang.locale)
        s.timeZone = tz ?? .current
        return formatted(s)
    }

    /// Ganze Kalendertage bis zu diesem Zeitpunkt, gezählt in der Zeitzone des Flughafens.
    func daysAhead(of now: Date, in tz: TimeZone?) -> Int {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = tz ?? .current
        return cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: self)).day ?? 0
    }

    var dayAndTime: String {
        formatted(.dateTime.day().month(.abbreviated).hour().minute().locale(AppLang.locale))
    }
}

extension Int {
    /// Minuten als „1 h 25 min“.
    var hoursMinutes: String { Eu261.hm(self) }
}

extension Date {
    /// „Morgen ab Wien“, „Mi. 23. Dez. ab Wien“: der Tag gilt am Abflugort.
    func departureTitle(from now: Date, city: String, in tz: TimeZone?) -> String {
        switch daysAhead(of: now, in: tz) {
        case ...0: return T("hero.today", city)
        case 1: return T("hero.tomorrow", city)
        default: return T("hero.day", shortDay(in: tz), city)
        }
    }

    /// Restzeit bis zum Abflug: unter 12 Stunden „noch 3 h 09 min“, unter 24 „noch 21 h“, sonst „morgen“ oder „in 3 Tagen“.
    func countdown(from now: Date, in tz: TimeZone?) -> String {
        let minutes = Int((timeIntervalSince(now) / 60).rounded(.up))
        // Mehr als zwölf Stunden vorher sind Minuten nur Ballast.
        if minutes > 12 * 60, minutes <= 24 * 60 { return T("time.hours", Int((Double(minutes) / 60).rounded())) }
        // Volle Stunden ohne „00 min“.
        if minutes <= 12 * 60, minutes >= 60, minutes % 60 == 0 { return T("time.hours", minutes / 60) }
        if minutes <= 12 * 60 { return T("time.left", max(0, minutes).hoursMinutes) }
        let days = daysAhead(of: now, in: tz)
        return days <= 1 ? T("day.tomorrow.low") : T("time.inDays", days)
    }
}
