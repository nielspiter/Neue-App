import Foundation

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der Sprache aus dem Profil.
func T(_ key: String) -> String {
    LanguageSettings.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LanguageSettings.locale, arguments: args)
}

/// Sprache der App: „Wie das iPhone“ oder eine der acht Sprachen. Wirkt sofort für alle Texte der App
/// (über `T()`); Texte des Kerns und die Sprache für die Foto-Auswertung folgen beim nächsten Start
/// (über `AppleLanguages`, wie es iOS für die Sprache je App vorsieht).
enum LanguageSettings {
    static let storageKey = "app.language"
    /// Codes in der Reihenfolge der Auswahl im Profil. Leer = wie das iPhone.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Name jeder Sprache in der Sprache selbst.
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

    /// Gewählter Code oder "" für „Wie das iPhone“.
    static var choice: String {
        UserDefaults.standard.string(forKey: storageKey) ?? ""
    }

    /// Sprache wählen ("" = wie das iPhone).
    static func select(_ code: String) {
        let defaults = UserDefaults.standard
        if code.isEmpty {
            defaults.removeObject(forKey: storageKey)
            defaults.removeObject(forKey: "AppleLanguages")
        } else {
            defaults.set(code, forKey: storageKey)
            defaults.set([code], forKey: "AppleLanguages")
        }
        cachedCode = nil
    }

    /// Tatsächlich benutzte Sprache (gewählt oder die erste passende des iPhones).
    static var effectiveCode: String {
        let chosen = choice
        if !chosen.isEmpty, codes.contains(chosen) { return chosen }
        let available = Bundle.main.localizations
        let preferred = Bundle.preferredLocalizations(from: available.isEmpty ? codes : available, forPreferences: Locale.preferredLanguages)
        if let first = preferred.first.map({ String($0.prefix(2)) }), codes.contains(first) { return first }
        return "de"
    }

    static var locale: Locale {
        Locale(identifier: effectiveCode)
    }

    private static var cachedCode: String?
    private static var cachedBundle: Bundle = .main

    /// Bündel mit den Texten der gewählten Sprache.
    static var bundle: Bundle {
        let code = effectiveCode
        if cachedCode == code { return cachedBundle }
        let resolved = Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
        cachedCode = code
        cachedBundle = resolved
        return resolved
    }
}
