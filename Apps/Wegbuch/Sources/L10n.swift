import Foundation

/// Sprachen der ersten Fassung (Inhaber 14.12.2026: DE, EN, FR, ES, IT, PT, NL, PL).
enum WegLanguage {
    static let key = "wb.language"
    /// Leer = wie das iPhone.
    static let codes = ["", "de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static var current: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Anzeigename einer Sprache in ihrer eigenen Schrift („Deutsch“, „Français“ …).
    static func name(_ code: String) -> String {
        guard !code.isEmpty else { return T("lang.system") }
        let locale = Locale(identifier: code)
        return (locale.localizedString(forLanguageCode: code) ?? code).capitalized(with: locale)
    }

    /// Bundle der gewählten Sprache (sofort wirksam, ohne Neustart).
    static var bundle: Bundle {
        let code = current
        guard !code.isEmpty, let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    static var locale: Locale {
        current.isEmpty ? .current : Locale(identifier: current)
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    WegLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: WegLanguage.locale, arguments: args)
}

extension Double {
    /// Kilometer mit einer Nachkommastelle, z. B. "23,4".
    var km: String { formatted(.number.precision(.fractionLength(1)).locale(WegLanguage.locale)) }
    /// Ganzer Tachostand mit Tausenderpunkt, z. B. "84.512".
    var odo: String { formatted(.number.precision(.fractionLength(0)).locale(WegLanguage.locale)) }
    /// Kilometer knapp: ganze Zahl, Nachkommastelle nur wenn nötig, z. B. "62" oder "23,4".
    var kmShort: String { formatted(.number.precision(.fractionLength(0...1)).locale(WegLanguage.locale)) }
}

extension Date {
    var dayShort: String { formatted(.dateTime.weekday(.abbreviated).day().month(.twoDigits).locale(WegLanguage.locale)) }
    var timeShort: String { formatted(.dateTime.hour().minute().locale(WegLanguage.locale)) }
    var monthYear: String { formatted(.dateTime.month(.wide).year().locale(WegLanguage.locale)) }
    /// Monatsname allein („Dezember“).
    var monthName: String { formatted(.dateTime.month(.wide).locale(WegLanguage.locale)) }
    /// Kurzer Monatsname für Reiter („Dez“).
    var monthShort: String { formatted(.dateTime.month(.abbreviated).locale(WegLanguage.locale)) }
    /// Tag und Monat ohne Wochentag („12.12.“).
    var dayMonth: String { formatted(.dateTime.day().month(.twoDigits).locale(WegLanguage.locale)) }
}
