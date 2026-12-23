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
    /// Betrag in Euro (oder der Währung des Falls), z. B. „84,90 €“.
    func money(_ currency: String = "EUR") -> String {
        formatted(.currency(code: currency).locale(AppLang.locale))
    }

    /// Glatte Beträge ohne Nachkommastellen, z. B. „279 €“, sonst wie `money`.
    func shortMoney(_ currency: String) -> String {
        abs(self - rounded()) < 0.005 ? formatted(.currency(code: currency).precision(.fractionLength(0)).locale(AppLang.locale)) : money(currency)
    }
}

extension Double {
    /// Betrag zum Bearbeiten, ohne Währung und Tausenderpunkt, in der Schreibweise des Nutzers, z. B. „279,00“.
    var editable: String { formatted(.number.precision(.fractionLength(2)).grouping(.never).locale(AppLang.locale)) }
}

extension Date {
    /// Kurzes Datum in der gewählten Sprache, z. B. „Mo., 14. Dez.“.
    var shortDay: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale))
    }

    /// Zeitpunkt einer Messung, z. B. „21.12., 08:10“. Ältere als elf Monate mit Jahr.
    func markTime(_ now: Date) -> String {
        let style = Date.FormatStyle.dateTime.day(.twoDigits).month(.twoDigits).hour(.twoDigits(amPM: .abbreviated)).minute(.twoDigits).locale(AppLang.locale)
        return formatted(now.timeIntervalSince(self) > 330 * 86_400 ? style.year(.twoDigits) : style)
    }

    /// Dasselbe zum Vorlesen, z. B. „21. Dezember, 8:10“.
    var spokenTime: String { formatted(.dateTime.day().month(.wide).hour().minute(.twoDigits).locale(AppLang.locale)) }
    /// „Donnerstag, 31. Dezember“.
    var spokenDay: String { formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)) }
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
        f.unitsStyle = .short
        return f.localizedString(for: min(self, now), relativeTo: now)
    }

    /// Ganze Tage zurück, z. B. „vor 3 Tagen“, „gestern“, „heute“.
    func daysAgo(_ now: Date = Date()) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = AppLang.locale
        f.dateTimeStyle = .named
        f.unitsStyle = .full
        return f.localizedString(from: DateComponents(day: -PriceRules.daysSince(self, now: now)))
    }
}

extension Double {
    /// Anteil als Prozent ohne Nachkommastelle, z. B. 0,12 → „12 %“.
    var percent: String { formatted(.percent.precision(.fractionLength(0)).locale(AppLang.locale)) }
}
