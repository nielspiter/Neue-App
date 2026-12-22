import Foundation

/// GP-0370: Hat jemand in der App eine andere Sprache als die des iPhones gewählt, sprechen auch die Texte des gemeinsamen
/// Kerns (Bezahlseite, Kamera, Zustimmung, Schutzhinweise) diese Sprache. Der Kern liest sonst immer die iPhone-Sprache.
/// Die Texte gehen als eigene Wortlaute (`AppConfig.texts`) an den Kern; er nimmt sie nur beim Start der App, darum gilt ein
/// Wechsel dort ab dem nächsten Öffnen (so steht es auch im Hinweis an der Sprachwahl).
enum CoreLanguage {
    /// Alle Texte des Kerns in dieser Sprache; leer, wenn es sie nicht gibt.
    static func table(for code: String, main: Bundle = .main) -> [String: String] {
        guard let bundleURL = main.url(forResource: "PhotoCore_PhotoCore", withExtension: "bundle"),
              let bundle = Bundle(url: bundleURL),
              let file = bundle.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code),
              let found = NSDictionary(contentsOf: file) as? [String: String] else { return [:] }
        return found
    }

    /// Eigene Wortlaute der App gehen vor; der Rest kommt aus der gewählten Sprache. Ohne eigene Wahl bleibt alles, wie es ist.
    static func texts(own: [String: String], chosen: String? = AppLanguage.chosen(),
                      table: (String) -> [String: String] = { CoreLanguage.table(for: $0) }) -> [String: String] {
        guard let chosen else { return own }
        return table(chosen).merging(own) { _, app in app }
    }
}
