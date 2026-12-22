import Foundation

/// Sprachen der ersten Fassung (Inhaber 14.12.2026: DE, EN, FR, ES, IT, PT, NL, PL).
/// Gewählt im Profil, sofort wirksam (ohne Neustart). Leer = wie das iPhone.
enum LupeLanguage {
    static let key = "al.language"
    static let codes = ["", "de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static var current: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Anzeigename einer Sprache in ihrer eigenen Sprache („Deutsch“, „Français“ …).
    static func name(_ code: String) -> String {
        guard !code.isEmpty else { return T("lang.system") }
        let locale = Locale(identifier: code)
        return (locale.localizedString(forLanguageCode: code) ?? code).capitalized(with: locale)
    }

    /// Bundle der gewählten Sprache.
    static var bundle: Bundle {
        let code = current
        guard !code.isEmpty, let path = Bundle.main.path(forResource: code, ofType: "lproj"),
              let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    static var locale: Locale {
        current.isEmpty ? .current : Locale(identifier: current)
    }

    /// Sprachcode für die Auswertung (Antwort der KI in der gewählten Sprache).
    static var answerCode: String {
        if !current.isEmpty { return current }
        let first = Locale.preferredLanguages.first.map { String($0.prefix(2)) } ?? "de"
        return codes.contains(first) ? first : "en"
    }
}

/// Texte des Kerns in einer bestimmten Sprache. Der Kern richtet sich sonst nach der Sprache des iPhones; stellt man die App
/// im Profil um, blieben Bezahlseite und Zustimmung in der alten Sprache stehen.
enum CoreStrings {
    /// Leeres Ergebnis bei „Wie das iPhone“ oder wenn das Paket nicht gefunden wird: Dann gilt der Kern selbst.
    static func table(language: String) -> [String: String] {
        guard !language.isEmpty,
              let core = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle").flatMap(Bundle.init(url:)),
              let file = core.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let table = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return table
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    LupeLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LupeLanguage.locale, arguments: args)
}

/// Zahlen, Geld und Entfernungen in der gewählten Sprache.
enum Fmt {
    /// Ganze Zahl mit Tausenderpunkt („118.400“).
    static func int(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)).locale(LupeLanguage.locale))
    }

    /// Euro-Betrag ohne Nachkommastellen („12.900 €“).
    static func euro(_ value: Double) -> String {
        value.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(LupeLanguage.locale))
    }

    /// Spanne „400–700 €“ (Einheit nur einmal).
    static func euroRange(_ low: Double, _ high: Double) -> String {
        guard high > low else { return euro(high) }
        let upper = euro(high)
        let lowerDigits = int(low)
        if upper.hasSuffix("€") || upper.hasPrefix("€") {
            return upper.hasPrefix("€") ? "€" + lowerDigits + "–" + upper.dropFirst().trimmingCharacters(in: .whitespaces)
                : lowerDigits + "–" + upper
        }
        return euro(low) + "–" + upper
    }

    /// Millimeter mit einer Nachkommastelle („3,0 mm“).
    static func mm(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)).locale(LupeLanguage.locale)) + " mm"
    }

    /// Entfernung in der gewählten Einheit („118.400 km“ oder „73.570 mi“).
    static func distance(km: Double) -> String {
        Units.current == .miles ? int(km / Units.kmPerMile) + " mi" : int(km) + " km"
    }

    /// „3 Befunde“, „1 Befund“, „ohne Befund“.
    static func findings(_ count: Int) -> String {
        switch count {
        case 0: return T("state.clear")
        case 1: return T("findings.one")
        default: return T("findings.many", count)
        }
    }

    static func date(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.twoDigits).year().locale(LupeLanguage.locale))
    }

    static func dayMonth(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.twoDigits).locale(LupeLanguage.locale))
    }

    static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour().minute().locale(LupeLanguage.locale))
    }
}

/// Einheit für Entfernungen (Profil: km | Meilen). Gespeichert wird immer in Kilometern.
enum Units: String {
    case km
    case miles

    static let key = "al.units"
    static let kmPerMile = 1.609344

    static var current: Units { Units(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .km }
}
