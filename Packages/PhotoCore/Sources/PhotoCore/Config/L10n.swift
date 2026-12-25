import Foundation

/// Eigene Wortlaute der App für Texte des Kerns. So klingt jede App anders, auch wenn die Aussage gleich bleibt
/// (Apple-Regel 4.3). Gesetzt über `AppConfig(texts:)`; Schlüssel wie in `Localizable.strings` des Kerns,
/// z. B. `"consent.title"`. Platzhalter (%@, %d) müssen dem Kern-Text entsprechen.
public enum CoreText {
    static var overrides: [String: String] = [:]

    /// Text des Kerns, wie ihn die App gerade zeigt (eigener Wortlaut oder Standard).
    public static func current(_ key: String) -> String { template(key) }

    static var bundle: Bundle { .module }

    /// Eigene Sprachwahl der App (z. B. "fr"). `nil` = Sprache des iPhones (Standard, wie bisher).
    private(set) static var language: String?
    private static var languageBundle: Bundle?

    /// Für Apps mit eigener Sprachwahl: Texte, Datum und Überschriften des Kerns folgen dieser Sprache.
    /// Vor dem Zeichnen aufrufen; `overrides` ersetzt die eigenen Wortlaute der App (`nil` = unverändert).
    public static func apply(language: String?, overrides: [String: String]? = nil) {
        self.language = language
        languageBundle = language.flatMap { Bundle.module.path(forResource: $0, ofType: "lproj") }.flatMap { Bundle(path: $0) }
        if let overrides { self.overrides = overrides }
    }

    /// Schreibweise von Datum und Zahlen in Kern-Texten.
    static var locale: Locale { language.map { Locale(identifier: $0) } ?? .current }

    /// „31. Dezember 2026“ in der Sprache der Kern-Texte.
    static func longDate(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .long, time: .omitted).locale(locale))
    }

    /// „30. Dezember“ in der Sprache der Kern-Texte.
    static func dayAndMonth(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(locale: locale).day().month(.wide))
    }

    static func template(_ key: String) -> String {
        if let own = overrides[key], !own.isEmpty { return own }
        if let languageBundle { return languageBundle.localizedString(forKey: key, value: nil, table: nil) }
        return NSLocalizedString(key, bundle: .module, comment: "")
    }
}

/// Übersetzter Text aus dem Kern (Resources/<sprache>.lproj/Localizable.strings), sofern die App keinen eigenen setzt.
func L(_ key: String) -> String {
    CoreText.template(key)
}

/// Übersetzter Text mit Platzhaltern (%@, %d, ...).
func L(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.template(key), locale: CoreText.locale, arguments: args)
}

public enum AppLanguage {
    /// Sprachcode für die KI, z. B. "de" oder "en".
    /// Hat die App eine eigene Sprachwahl (`CoreText.apply`), gilt diese.
    public static var current: String {
        CoreText.language ?? Locale.preferredLanguages.first.map { String($0.prefix(2)) } ?? "en"
    }

    /// Land des Nutzers, z. B. "DE" (für Preise, Marktplätze, Hilfe-Adressen).
    public static var region: String {
        Locale.current.region?.identifier ?? "DE"
    }
}
