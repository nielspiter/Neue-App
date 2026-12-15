import Foundation

/// Sprachauswahl in der App (Inhaber 14.12.2026): „Wie das iPhone“ oder eine der 8 Sprachen, sofort wirksam, lokal gespeichert.
enum AppSprache {
    /// Schlüssel in UserDefaults; leer = Sprache des iPhones.
    static let key = "app.language"
    static let supported = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in ihrer eigenen Sprache (wird nicht übersetzt).
    static func nativeName(_ code: String) -> String {
        switch code {
        case "de": return "Deutsch"
        case "en": return "English"
        case "fr": return "Français"
        case "es": return "Español"
        case "it": return "Italiano"
        case "pt": return "Português"
        case "nl": return "Nederlands"
        case "pl": return "Polski"
        default: return code
        }
    }

    /// Gewählte Sprache oder leer.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return supported.contains(value) ? value : ""
    }

    /// Tatsächlich angezeigte Sprache.
    static var code: String {
        if !chosen.isEmpty { return chosen }
        return Bundle.preferredLocalizations(from: supported, forPreferences: Locale.preferredLanguages).first ?? "en"
    }

    /// Für Datum und Zahlen: bei „Wie das iPhone“ die Einstellungen des iPhones, sonst die gewählte Sprache.
    static var locale: Locale {
        chosen.isEmpty ? Locale.autoupdatingCurrent : Locale(identifier: chosen)
    }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AppSprache.bundle.localizedString(forKey: key, value: nil, table: nil), locale: AppSprache.locale, arguments: args)
}

/// Erklärsprache (Muttersprache): in ihr kommen Übersetzungen, Beispielsätze und Erklärungen der KI und des Startpakets.
/// Getrennt von der Sprache der Bedienung (Astra P0 Nr. 3); Standard für beide: die Sprache des iPhones.
enum Erklaersprache {
    /// Schlüssel in UserDefaults; leer = Sprache des iPhones.
    static let key = "native.language"

    /// Gewählte Sprache oder leer.
    static var chosen: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return AppSprache.supported.contains(value) ? value : ""
    }

    /// Tatsächlich benutzte Erklärsprache.
    static var code: String { aufloesen(gewaehlt: chosen, bevorzugt: Locale.preferredLanguages) }

    /// Gewählte Sprache, sonst die erste passende Sprache des iPhones, sonst Englisch. Hängt nicht von der App-Sprache ab.
    static func aufloesen(gewaehlt: String, bevorzugt: [String]) -> String {
        if AppSprache.supported.contains(gewaehlt) { return gewaehlt }
        return Bundle.preferredLocalizations(from: AppSprache.supported, forPreferences: bevorzugt).first ?? "en"
    }
}

/// Lernsprache (Zielsprache): eine der 8 Sprachen, lokal gespeichert. Standard Italienisch (erstes vollständiges Startpaket).
enum Lernsprache {
    static let key = "learn.language"
    static let standard = "it"

    static var code: String {
        let value = UserDefaults.standard.string(forKey: key) ?? ""
        return AppSprache.supported.contains(value) ? value : standard
    }

    /// Name der Sprache in der Sprache der App (z. B. „Italienisch“).
    static func name(_ code: String) -> String {
        AppSprache.supported.contains(code) ? T("lang.\(code)") : code
    }

    /// Stimme der iOS-Aussprache für eine Sprache.
    static func voiceCode(_ code: String) -> String {
        switch code {
        case "de": return "de-DE"
        case "en": return "en-GB"
        case "fr": return "fr-FR"
        case "es": return "es-ES"
        case "it": return "it-IT"
        case "pt": return "pt-PT"
        case "nl": return "nl-NL"
        case "pl": return "pl-PL"
        default: return "en-GB"
        }
    }
}

extension Date {
    /// Datum in der gewählten Sprache, z. B. `date.local(.dateTime.weekday(.wide))`.
    func local(_ style: Date.FormatStyle) -> String {
        formatted(style.locale(AppSprache.locale))
    }

    /// Wie `formatted(date:time:)`, aber in der gewählten Sprache.
    func local(date: Date.FormatStyle.DateStyle, time: Date.FormatStyle.TimeStyle) -> String {
        formatted(Date.FormatStyle(date: date, time: time).locale(AppSprache.locale))
    }
}
