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
}

extension Double {
    /// Betrag in Euro (oder der Währung des Falls), z. B. „84,90 €“; ganze Beträge ohne Nachkommastellen („600 €“, wie in der Verordnung).
    func money(_ currency: String = "EUR") -> String {
        let digits = self == rounded() ? 0 : 2
        return formatted(.currency(code: currency).precision(.fractionLength(digits)).locale(AppLang.locale))
    }
}

/// Jedes Datum zählt gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien oder Thailand) einen anderen Kalender führt: Sonst würde
/// aus dem Flugtag 2026 beim Speichern das Jahr 1448, und die Bezahlseite nennte die erste Abbuchung im „Radschab“.
extension Calendar {
    static var app: Calendar { TextLanguage.calendar }
}

extension Date.FormatStyle {
    var inAppCalendar: Date.FormatStyle {
        var style = self
        style.calendar = .app
        return style
    }
}

extension Date {
    /// Kurzes Datum in der gewählten Sprache, z. B. „Mo., 14. Dez.“, am Ort des Flughafens (nicht am Ort des iPhones):
    /// Abflug New York 14.12. 18:40 bleibt der 14.12., auch wenn es in Wien schon der 15. ist.
    func shortDay(in tz: TimeZone?) -> String { day(.dateTime.weekday(.abbreviated).day().month(.abbreviated), in: tz) }

    /// „14. Dez.“, für gefordert und Antwortdatum; mit Jahr „31. Dez. 2029“ für Frist und Abbuchung.
    func dayMonth(in tz: TimeZone? = nil) -> String { day(.dateTime.day().month(.abbreviated), in: tz) }
    func dayMonthYear(in tz: TimeZone? = nil) -> String { day(.dateTime.day().month(.abbreviated).year(), in: tz) }

    /// Uhrzeit mit Wochentag davor („Fr. 22:25“), wenn sie auf einen anderen Kalendertag fällt als `day`.
    func clock(in tz: TimeZone?, unless day: Date) -> String { daysAhead(of: day, in: tz) == 0 ? clock(in: tz) : weekdayClock(in: tz) }

    /// Deutsch mit Punkt („Fr.“) wie in den Daten daneben; allein schreibt iOS ihn nicht.
    func weekdayClock(in tz: TimeZone?) -> String {
        let name = day(.dateTime.weekday(.abbreviated), in: tz)
        return name + (AppLang.current == "de" && !name.hasSuffix(".") ? "." : "") + "\u{00A0}" + clock(in: tz)
    }

    /// Mit Jahr, für das Schreiben an die Airline.
    func fullDay(in tz: TimeZone?) -> String { day(.dateTime.day().month(.wide).year(), in: tz) }

    func day(_ style: Date.FormatStyle, in tz: TimeZone?) -> String {
        var s = style.locale(AppLang.locale).inAppCalendar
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
        formatted(.dateTime.day().month(.abbreviated).hour().minute(.twoDigits).locale(AppLang.locale).inAppCalendar)
    }
}

extension Int {
    /// Minuten als „1 h 25 min“.
    var hoursMinutes: String { Eu261.hm(self) }
}

extension Date {
    /// „Morgen ab Wien“, sonst „Ab New York“: der Tag gilt am Abflugort.
    func departureTitle(from now: Date, city: String, in tz: TimeZone?) -> String {
        switch daysAhead(of: now, in: tz) {
        case ...0: return T("hero.today", city)
        case 1: return T("hero.tomorrow", city)
        default: return T("hero.from", city)
        }
    }

    /// Dieselbe Zeile, immer mit Datum: „Morgen ab Wien · Do. 24. Dez.“.
    func departureLine(from now: Date, city: String, in tz: TimeZone?) -> String {
        departureTitle(from: now, city: city, in: tz) + "\u{00A0}· " + shortDay(in: tz)
    }

    /// Zeit bis zu diesem Moment: unter 12 Stunden „3 h 9 min“, darüber nur Stunden, ab zwei Kalendertagen „4 Tagen“.
    func span(from now: Date, in tz: TimeZone?) -> String {
        let minutes = max(0, Int((timeIntervalSince(now) / 60 - 1e-6).rounded(.up)))
        let days = daysAhead(of: now, in: tz)
        if minutes > 24 * 60, days >= 2 { return T("time.days", days) }
        // Mehr als zwölf Stunden vorher sind Minuten nur Ballast.
        return (minutes > 12 * 60 ? Int((Double(minutes) / 60).rounded()) * 60 : minutes).hoursMinutes
    }
}

extension TravelDay.Next {
    /// Der Satz zur größten Zahl: „Los in 30 min“, „Boarding jetzt“, „Abflug in 4 Tagen“. Auf dem Start und im Flug derselbe.
    func title(from now: Date, in tz: TimeZone?) -> String {
        let key = (isNow ? "next.now." : "next.in.") + kind.rawValue
        return isNow ? T(key) : T(key, at.span(from: now, in: tz))
    }
}
