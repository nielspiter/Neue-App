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
    static var current: String { resolve(choice: choice, preferred: Locale.preferredLanguages) }

    /// Reine Regel hinter `current` (testbar).
    static func resolve(choice: String, preferred: [String]) -> String {
        if codes.contains(choice) { return choice }
        for pref in preferred {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum (z. B. „Samstag“ / „samedi“).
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

/// Datumsangaben in der gewählten Sprache. Uhrzeiten immer 24-Stunden („15:00“), wie im Programmheft.
enum Dates {
    static func formatter(_ template: String, fixed: Bool = false) -> DateFormatter {
        let f = DateFormatter()
        f.locale = AppLang.locale
        if fixed { f.dateFormat = template } else { f.setLocalizedDateFormatFromTemplate(template) }
        return f
    }
}

extension Date {
    /// „15:00“
    var timeText: String { Dates.formatter("HH:mm", fixed: true).string(from: self) }
    /// „Sa“ (kurzer Wochentag für die Randspalte).
    var weekdayShort: String {
        let s = Dates.formatter("EEEEEE", fixed: true).string(from: self)
        return s.prefix(1).uppercased() + s.dropFirst()
    }
    /// „19.“ bzw. „19“ je nach Sprache.
    var dayNumber: String { Dates.formatter("d").string(from: self) }
    /// „Samstag, 19. Dezember“
    var longDay: String { Dates.formatter("EEEEdMMMM").string(from: self) }
    /// „Sa., 19. Dez.“
    var shortDay: String { Dates.formatter("EEEdMMM").string(from: self) }
    /// „Sa., 19. Dez., 15:00“
    var shortDayTime: String { "\(shortDay), \(timeText)" }
    /// „14.12.2026“
    var numericDay: String { Dates.formatter("ddMMyyyy").string(from: self) }
    /// „Samstag“
    var weekdayLong: String { Dates.formatter("EEEE").string(from: self) }
    /// „19. Dez.“
    var dayMonth: String { Dates.formatter("dMMM").string(from: self) }
}
