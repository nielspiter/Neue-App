import Foundation
import SwiftUI

/// Sprache der App (Inhaber 14.12.2026: Auswahl im Profil, sofort wirksam). Leer = wie das iPhone.
enum AppLanguage {
    static let storageKey = "wohnidee.language"
    /// Die acht Sprachen der ersten Fassung, jeweils im eigenen Namen.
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
        return Bundle.preferredLocalizations(from: codes, forPreferences: Locale.preferredLanguages).first ?? "en"
    }

    static var bundle: Bundle {
        guard let path = Bundle.main.path(forResource: current, ofType: "lproj"), let bundle = Bundle(path: path) else { return .main }
        return bundle
    }

    static var locale: Locale { Locale(identifier: current) }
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
