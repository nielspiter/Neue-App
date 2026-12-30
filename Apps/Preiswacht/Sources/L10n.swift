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

/// Jedes Datum zählt gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen Kalender führt: Sonst hieße der
/// 30. Dezember als Fristende „10. Radschab“.
extension FormatStyle where Self == Date.FormatStyle {
    static var appDateTime: Date.FormatStyle {
        var style = Date.FormatStyle.dateTime
        style.calendar = TextLanguage.calendar
        return style
    }
}

extension Double {
    private var glatt: Bool { abs(self - rounded()) < 0.005 }

    /// Betrag in einer Währung, überall in derselben Schreibweise: glatt ohne Nachkommastellen („279 €“), sonst mit zweien („84,90 €“).
    func money(_ currency: String) -> String {
        let style = FloatingPointFormatStyle<Double>.Currency(code: currency).locale(AppLang.locale)
        return formatted(glatt ? style.precision(.fractionLength(0)) : style)
    }

    /// Betrag zum Bearbeiten, ohne Währung und Tausenderpunkt, in der Schreibweise des Nutzers, z. B. „284“ oder „84,90“.
    var editable: String { formatted(.number.precision(.fractionLength(glatt ? 0 : 2)).grouping(.never).locale(AppLang.locale)) }
}

extension Date {
    /// Tag und abgekürzter Monat, z. B. „22. Dez.“.
    var tag: String { formatted(.appDateTime.day().month(.abbreviated).locale(AppLang.locale)) }

    /// Mit Jahr, z. B. „31. Dez. 2026“.
    var tagMitJahr: String { formatted(.appDateTime.day().month(.abbreviated).year().locale(AppLang.locale)) }

    /// Frist mit Wochentag, z. B. „Fr. 1. Jan.“.
    var shortDay: String {
        formatted(.appDateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale)).replacingOccurrences(of: ",", with: "")
    }

    private var uhrzeit: String { formatted(.appDateTime.hour(.twoDigits(amPM: .abbreviated)).minute(.twoDigits).locale(AppLang.locale)) }

    /// Zeitpunkt einer Messung, z. B. „22. Dez., 08:10“. Ältere als elf Monate mit Jahr.
    func markTime(_ now: Date) -> String { (now.timeIntervalSince(self) > 330 * 86_400 ? tagMitJahr : tag) + ", " + uhrzeit }

    /// Zeit der letzten Prüfung: heute die Uhrzeit („9:41“), sonst der Tag („22. Dez.“).
    func stempel(_ now: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        guard calendar.isDate(self, inSameDayAs: now) else { return tag }
        let zeit = uhrzeit
        return zeit.hasPrefix("0") && zeit.dropFirst().first?.isNumber == true ? String(zeit.dropFirst()) : zeit
    }

    /// Dasselbe zum Vorlesen, z. B. „21. Dezember, 8:10“.
    var spokenTime: String { formatted(.appDateTime.day().month(.wide).hour().minute(.twoDigits).locale(AppLang.locale)) }
    /// „18. November“.
    var spokenDate: String { formatted(.appDateTime.day().month(.wide).locale(AppLang.locale)) }
    /// „Donnerstag, 31. Dezember“.
    var spokenDay: String { formatted(.appDateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)) }
}

extension Date {
    /// Abstand zu jetzt in der gewählten Sprache, z. B. „vor 5 Min.“ / „5 min. ago“.
    /// „Gerade geprüft“, danach „Geprüft vor 5 Min.“. Nie Sekunden, nie Zukunft.
    func checkedText(_ now: Date = Date()) -> String {
        now.timeIntervalSince(self) < 60 ? T("status.checkedNow") : T("status.checked", ago(now))
    }

    func ago(_ now: Date = Date()) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = AppLang.locale
        f.calendar = TextLanguage.calendar
        f.unitsStyle = .short
        return f.localizedString(for: min(self, now), relativeTo: now)
    }
}
