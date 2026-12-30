import Foundation
import PhotoCore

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

    /// Datum in der Sprache der Texte, Region wie im iPhone.
    static var locale: Locale { TextLanguage.dates(language: answerCode, device: .current) }

    /// Komma, Punkt und Währungszeichen in Zahlen und Beträgen folgen der Sprache der Texte.
    static var numbers: Locale { TextLanguage.numbers(language: answerCode, device: .current) }

    /// Bei „Wie das iPhone“ die Sprache, in der iOS die App wirklich zeigt: Sie kann von der ersten iPhone-Sprache abweichen
    /// (iPhone auf Dänisch, dann Deutsch: Die App ist deutsch, also antwortet auch die Auswertung deutsch).
    static func shownCode(_ localization: String?) -> String {
        let code = String((localization ?? "en").prefix(2)).lowercased()
        return codes.contains(code) && !code.isEmpty ? code : "en"
    }

    /// Sprachcode für die Auswertung (Antwort der KI in der gezeigten Sprache).
    static var answerCode: String {
        current.isEmpty ? shownCode(Bundle.main.preferredLocalizations.first) : current
    }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    LupeLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LupeLanguage.numbers, arguments: args)
}

/// Zahlen, Geld und Entfernungen in der gewählten Sprache.
enum Fmt {
    /// Ganze Zahl mit Tausenderpunkt („118.400“).
    static func int(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)).locale(LupeLanguage.numbers))
    }

    /// Euro-Betrag ohne Nachkommastellen („12.900 €“).
    static func euro(_ value: Double) -> String {
        value.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(LupeLanguage.numbers))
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

    /// Entfernung in der gewählten Einheit („118.400 km“ oder „73.570 mi“).
    static func distance(km: Double) -> String {
        int(Units.fromKm(km)) + (Units.current == .miles ? " mi" : " km")
    }

    /// „3 Funde“, „1 Fund“, „ohne Fund“.
    static func findings(_ count: Int) -> String {
        switch count {
        case 0: return T("state.clear")
        case 1: return T("findings.one")
        default: return T("findings.many", count)
        }
    }

    static func cars(_ count: Int) -> String { count == 1 ? T("count.car") : T("count.cars", count) }
    static func reports(_ count: Int) -> String { count == 1 ? T("count.report") : T("count.reports", count) }
    static func photos(_ count: Int) -> String { count == 1 ? T("count.photo") : T("count.photos", count) }

    /// „10 Stellen ohne Fund“, „1 Stelle ohne Fund“.
    static func clear(_ count: Int) -> String { count == 1 ? T("clear.one") : T("clear.many", count) }

    /// „3 Fragen an den Verkäufer“; ohne eigene Fragen nur „Fragen an den Verkäufer“.
    static func questions(_ count: Int) -> String {
        switch count {
        case 0: return T("report.negotiation")
        case 1: return T("report.ask.one")
        default: return T("report.ask.many", count)
        }
    }

    static func date(_ date: Date, device: Calendar = .current) -> String {
        text(date, Date.FormatStyle.dateTime.day().month(.twoDigits).year(), device: device)
    }

    /// Datum in der Sprache der Texte, immer gregorianisch: Sonst stünde auf einem iPhone mit islamischem oder buddhistischem
    /// Kalender ein anderes Jahr im Bericht und auf der Bezahlseite.
    static func text(_ date: Date, _ style: Date.FormatStyle, device: Calendar = .current) -> String {
        var own = style.locale(LupeLanguage.locale)
        own.calendar = TextLanguage.calendar(device: device)
        return date.formatted(own)
    }

    /// „12. Dezember“ für die Kopfzeile des Berichts.
    static func dayMonthName(_ date: Date) -> String {
        text(date, Date.FormatStyle.dateTime.day().month(.wide))
    }

    static func dayMonth(_ date: Date) -> String {
        text(date, Date.FormatStyle.dateTime.day().month(.twoDigits))
    }
}

/// Einheit für Entfernungen (Profil: km | Meilen). Gespeichert wird immer in Kilometern.
enum Units: String {
    case km
    case miles

    static let key = "al.units"
    static let kmPerMile = 1.609344

    /// Eingabe in der gewählten Einheit → Kilometer.
    static func toKm(_ value: Double?) -> Double? { value.map { current == .miles ? $0 * kmPerMile : $0 } }

    /// Kilometer → Zahl in der gewählten Einheit.
    static func fromKm(_ km: Double) -> Double { current == .miles ? km / kmPerMile : km }

    static var current: Units { Units(rawValue: UserDefaults.standard.string(forKey: key) ?? "") ?? .km }
}
