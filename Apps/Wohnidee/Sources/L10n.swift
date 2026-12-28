import Foundation
import SwiftUI
import PhotoCore

/// Sprache der App (Auswahl im Profil, sofort wirksam). Leer = wie das iPhone.
/// Gilt für die Texte der App, für die Texte des Kerns und für die Antworten der KI (beides über `CoreText.apply`).
enum AppLanguage {
    static let storageKey = "wohnidee.language"
    /// Die acht Sprachen, jeweils im eigenen Namen.
    static let all: [(code: String, name: String)] = [
        ("de", "Deutsch"), ("en", "English"), ("fr", "Français"), ("es", "Español"),
        ("it", "Italiano"), ("pt", "Português"), ("nl", "Nederlands"), ("pl", "Polski")
    ]

    /// Gewählte Sprache oder nil (wie das iPhone).
    static var chosen: String? {
        let value = UserDefaults.standard.string(forKey: storageKey) ?? ""
        return all.contains { $0.code == value } ? value : nil
    }

    /// Sprache, in der die App gerade spricht (gewählt, sonst die erste passende des iPhones, sonst Englisch).
    static var current: String {
        if let chosen { return chosen }
        let codes = all.map(\.code)
        let match = Bundle.preferredLocalizations(from: codes, forPreferences: Locale.preferredLanguages).first
        return match ?? "en"
    }

    /// Sprache wählen ("" = wie das iPhone). `AppleLanguages` sorgt dafür, dass Blätter von iOS beim nächsten Start folgen.
    static func select(_ code: String) {
        let defaults = UserDefaults.standard
        if code.isEmpty {
            defaults.removeObject(forKey: "AppleLanguages")
            defaults.removeObject(forKey: storageKey)
        } else {
            defaults.set([code], forKey: "AppleLanguages")
            defaults.set(code, forKey: storageKey)
        }
        applyToCore()
    }

    /// Texte des Kerns und Antworten der KI in derselben Sprache wie die App.
    static func applyToCore() {
        CoreText.apply(language: current, overrides: CoreWording.texts(for: current))
    }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: current, ofType: "lproj"), let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    /// Zahlen, Preise und Datum wie im Kern: Sprache der Texte, Land nur, wo man sie spricht.
    static var locale: Locale { TextLanguage.numbers(language: current, device: .current) }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    AppLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: AppLanguage.locale, arguments: args)
}

extension Int {
    /// Euro-Betrag ohne Nachkommastellen in der Schreibweise der gewählten Sprache, z. B. "1.200 €".
    var euro: String { formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(AppLanguage.locale)) }
}

extension Double {
    /// Zahl mit höchstens einer Nachkommastelle in der Schreibweise der gewählten Sprache, z. B. "2,5".
    var short: String { formatted(.number.precision(.fractionLength(0...1)).locale(AppLanguage.locale)) }
}
