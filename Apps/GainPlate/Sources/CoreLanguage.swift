import Foundation
import PhotoCore

/// GP-0370: Hat jemand in der App eine andere Sprache als die des iPhones gewählt, sprechen auch die Texte des gemeinsamen
/// Kerns (Bezahlseite, Kamera, Zustimmung, Schutzhinweise) diese Sprache.
/// GP-0372: Der Kern kennt die Sprachwahl jetzt selbst (`CoreText.apply`); ein Wechsel gilt sofort, nicht erst beim nächsten
/// Öffnen. Aufgerufen beim Start und vor jedem Neuzeichnen nach einem Wechsel (`AppLanguageRoot`).
enum CoreLanguage {
    static func apply(chosen: String? = AppLanguage.chosen()) {
        CoreText.apply(language: chosen, overrides: Recipe.coreTexts)
    }

    /// Alle Texte des Kerns in dieser Sprache; leer, wenn es sie nicht gibt.
    static func table(for code: String, main: Bundle = .main) -> [String: String] {
        guard let bundleURL = main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let bundle = Bundle(url: bundleURL),
              let file = bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code),
              let found = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return found
    }
}
