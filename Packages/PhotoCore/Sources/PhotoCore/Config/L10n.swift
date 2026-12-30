import Foundation

/// Eigene Wortlaute der App für Texte des Kerns. So klingt jede App anders, auch wenn die Aussage gleich bleibt
/// (Apple-Regel 4.3). Gesetzt über `AppConfig(texts:)`; Schlüssel wie in `Localizable.strings` des Kerns,
/// z. B. `"consent.title"`. Platzhalter (%@, %d) müssen dem Kern-Text entsprechen.
public enum CoreText {
    static var overrides: [String: String] = [:]

    /// Text des Kerns, wie ihn die App gerade zeigt (eigener Wortlaut oder Standard).
    public static func current(_ key: String) -> String { template(key) }

    static var bundle: Bundle { .module }

    static func template(_ key: String) -> String {
        if let own = overrides[key], !own.isEmpty { return own }
        return NSLocalizedString(key, bundle: .module, comment: "")
    }
}

/// Übersetzter Text aus dem Kern (Resources/<sprache>.lproj/Localizable.strings), sofern die App keinen eigenen setzt.
func L(_ key: String) -> String {
    CoreText.template(key)
}

/// Übersetzter Text mit Platzhaltern (%@, %d, ...).
func L(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.template(key), locale: TextLanguage.numbers, arguments: args)
}

public enum AppLanguage {
    /// Sprachcode für die KI, z. B. "de" oder "en".
    public static var current: String {
        Locale.preferredLanguages.first.map { String($0.prefix(2)) } ?? "en"
    }

    /// Land des Nutzers, z. B. "DE" (für Preise, Marktplätze, Hilfe-Adressen).
    public static var region: String {
        Locale.current.region?.identifier ?? "DE"
    }
}
