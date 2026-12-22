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
    /// Kurzes Datum in der gewählten Sprache, z. B. „Mo., 14. Dez.“.
    var shortDay: String {
        formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(AppLang.locale))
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
    /// Restzeit, z. B. „in 21 Std.“ / „in 21 hr.“.
    func until(from now: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.locale = AppLang.locale
        f.unitsStyle = .short
        // Bis zwei Tage vorher in Stunden: „in 27 Std.“ sagt mehr als „in 1 Tag“.
        let hours = Int(timeIntervalSince(now) / 3600)
        if (1..<48).contains(hours) { return f.localizedString(from: DateComponents(hour: hours)) }
        return f.localizedString(for: self, relativeTo: now)
    }
}
