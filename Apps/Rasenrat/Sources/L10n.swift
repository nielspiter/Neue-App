import Foundation

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, comment: ""), locale: AppLocale.current, arguments: args)
}

/// Schreibweise von Datum, Zahl und Preis: immer die der App-Sprache, auch wenn das iPhone auf eine andere Region steht
/// (englische App in Deutschland: „18 September 2027“ und „€29.99“, nicht „18. September 2027“ und „29,99 €“).
enum AppLocale {
    static let current = make(language: Bundle.main.preferredLocalizations.first ?? "de", region: Locale.current.region?.identifier)

    /// Regionen, in denen die Sprache zu Hause ist; sonst gilt die erste.
    private static let homes: [String: [String]] = [
        "de": ["DE", "AT", "CH", "LI", "LU", "BE"],
        "en": ["GB", "US", "IE", "CA", "AU", "NZ", "ZA"],
        "fr": ["FR", "BE", "CH", "LU", "CA"],
        "es": ["ES", "MX", "AR", "CL", "UY", "PE", "CO"],
        "it": ["IT", "CH"],
        "pt": ["PT", "BR"],
        "nl": ["NL", "BE"],
        "pl": ["PL"]
    ]

    static func make(language: String, region: String?) -> Locale {
        let code = String(language.prefix(2)).lowercased()
        guard let known = homes[code] else { return Locale(identifier: code) }
        let home = region.flatMap { known.contains($0) ? $0 : nil } ?? known[0]
        return Locale(identifier: "\(code)_\(home)")
    }
}

extension Date {
    /// „11. Sept. 2027“ in der Schreibweise der App-Sprache.
    var shortDay: String { formatted(Date.FormatStyle(date: .abbreviated, time: .omitted).inAppCalendar.locale(AppLocale.current)) }
}
