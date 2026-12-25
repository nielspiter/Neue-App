import Foundation

/// GP-0209 (Neubewertung 8.12., Top 3; Pflicht-Belegfoto 3 „ganzes Ergebnis bis zum Ende“): Nur für Bildschirmfotos.
/// `-shotScrollTo items|end` rollt das Foto-Ergebnis nach dem Erscheinen zu den Posten bzw. ans Ende (Hinweis „keine
/// medizinische Beratung“). So zeigen drei Fotos zusammen das ganze Ergebnis. Wirkt nur zusammen mit `-shotStage`.
enum Z2ResultScrollShot {
    static let defaultsKey = "shotScrollTo"
    static let itemsID = "z2.result.items"
    static let endID = "z2.result.end"

    /// Ziel des Rollens oder nil (kein Fotolauf, kein oder unbekannter Wert).
    static func target(defaults: UserDefaults = .standard) -> String? {
        guard defaults.string(forKey: "shotStage") != nil else { return nil }
        switch defaults.string(forKey: defaultsKey) {
        case "items": return itemsID
        case "end": return endID
        default: return nil
        }
    }
}
