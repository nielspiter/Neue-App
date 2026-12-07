import Foundation

/// GP-0128 (D290): Die eine Stelle für „Speichern schlägt fehl“ in Stufe 2. Ein Speicher-Abschluss wird ausgeführt; wirft er
/// (z. B. `context.save()` in SwiftData), ist das Ergebnis `.failed`, die Ansicht zeigt die ehrliche Karte „Konnte nicht
/// gespeichert werden“ mit „Nochmal“, und die Eingaben bleiben stehen. „Nochmal“ ruft denselben Abschluss erneut auf.
/// Ohne SwiftUI, damit Tests es festhalten. Stufe 1 und die alte Oberfläche nutzen es nicht (dort bleibt `try?`).
enum Z2SaveState: Equatable {
    /// Noch nichts versucht.
    case idle
    /// Gespeichert.
    case saved
    /// Speichern hat nicht geklappt; Eingaben sind noch da.
    case failed
}

enum Z2SaveGuard {
    /// Führt `save` aus. Wirft es, läuft `cleanUp` (z. B. Ablage zurücksetzen, damit „Nochmal“ sauber neu anfängt) und das
    /// Ergebnis ist `.failed`; sonst `.saved`.
    static func attempt(_ save: () throws -> Void, cleanUp: () -> Void = {}) -> Z2SaveState {
        do {
            try save()
            return .saved
        } catch {
            cleanUp()
            return .failed
        }
    }

    /// „Nochmal“: derselbe Abschluss noch einmal.
    static func retry(_ save: () throws -> Void, cleanUp: () -> Void = {}) -> Z2SaveState {
        attempt(save, cleanUp: cleanUp)
    }

    /// Schlüssel der Karte (DE/EN in `Localizable.strings`).
    static let titleKey = "z2.save.failed.title"
    static let bodyKey = "z2.save.failed.body"
    static let retryKey = "z2.save.failed.retry"
}
