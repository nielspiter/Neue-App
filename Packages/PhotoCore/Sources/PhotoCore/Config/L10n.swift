import Foundation

/// Übersetzter Text aus dem Kern (Resources/<sprache>.lproj/Localizable.strings).
func L(_ key: String) -> String {
    NSLocalizedString(key, bundle: .module, comment: "")
}

/// Übersetzter Text mit Platzhaltern (%@, %d, ...).
func L(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, bundle: .module, comment: ""), locale: Locale.current, arguments: args)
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
