import Foundation
import PhotoCore

/// Sprache der App: Auswahl im Profil („Wie das iPhone“ + 8 Sprachen), sofort wirksam.
/// Gespeichert nur lokal (UserDefaults). Leer = Sprache des iPhones.
enum LichtLanguage {
    static let key = "app.language"
    /// Reihenfolge wie in der Auswahl.
    static let codes = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Gewählte Sprache ("" = wie das iPhone).
    static var choice: String { UserDefaults.standard.string(forKey: key) ?? "" }

    /// Wirksame Sprache: Wahl des Nutzers, sonst die erste passende iPhone-Sprache, sonst Englisch.
    static var current: String {
        let chosen = choice
        if codes.contains(chosen) { return chosen }
        for pref in Locale.preferredLanguages {
            let code = String(pref.prefix(2)).lowercased()
            if codes.contains(code) { return code }
        }
        return "en"
    }

    /// Für Zahlen und Datum. Kann die App die Sprache des iPhones nicht, gehören zu englischen Texten auch englische Monatsnamen.
    static var locale: Locale {
        choice.isEmpty ? TextLanguage.dates(language: current, device: .current) : Locale(identifier: current)
    }

    /// Sagt dem Kern die Sprache der App. Sonst schreibt er Preise weiter in der Sprache des iPhones, „€19.99“ neben „1,67 €“.
    static func tellCore() { TextLanguage.chosen = codes.contains(choice) ? choice : nil }

    /// Name der Sprache in ihrer eigenen Sprache, z. B. „Français“.
    static func nativeName(_ code: String) -> String {
        let name = Locale(identifier: code).localizedString(forLanguageCode: code) ?? code
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    static var bundle: Bundle {
        if let path = Bundle.main.path(forResource: current, ofType: "lproj"), let b = Bundle(path: path) { return b }
        return .main
    }
}

/// Texte des Kerns (Fragebogen-Rahmen, Bezahlseite, „Ich“) in der Sprache der App. Der Kern richtet sich sonst nach dem iPhone;
/// ohne das ergäbe App-Sprache Französisch auf einem deutschen iPhone ein Gemisch (Nachprüfung 22.12.2026, Fehler 16).
enum CoreStrings {
    /// Alle Kern-Texte einer Sprache aus dem mitgelieferten Ressourcen-Paket des Kerns.
    static func table(_ language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"), let core = Bundle(url: url),
              let file = core.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language),
              let entries = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return entries
    }

    /// App-Sprache und iPhone-Sprache sind verschieden. Datumsangaben, die der Kern selbst einsetzt, wären dann in der iPhone-Sprache.
    static var isMixed: Bool { Locale.current.language.languageCode?.identifier != LichtLanguage.current }
}

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings) in der gewählten Sprache.
func T(_ key: String) -> String {
    LichtLanguage.bundle.localizedString(forKey: key, value: nil, table: nil)
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: T(key), locale: LichtLanguage.locale, arguments: args)
}
