import Foundation
import ActivityKit

/// Live-Aktivität am Flugtag: Rückwärtszähler bis Boarding und Abflug, nur aus den Zeiten, die der Nutzer eingetragen hat.
/// Kein Netz und keine Mitteilung vom Server: Das iPhone zählt selbst, auch im Flugmodus.
struct FlightActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// „OS 123“ und „VIE → FRA“.
        var number: String
        var route: String
        var departure: Date
        /// Nur, wenn eingetragen.
        var boarding: Date?
        /// Fertige Zeilen in der Sprache der App: „Abflug 06:50“, „Boarding 06:10“ in der Ortszeit des Flughafens, „Gate F 27“ oder leer.
        var departureText: String
        var boardingText: String
        var gateText: String
        /// Sagt immer, woher die Zeit kommt: „Eingetragene Zeit, keine Live-Daten“.
        var note: String

        /// Ab hier zählt der Zähler; fest, damit sich der Inhalt nur mit den Angaben ändert.
        var start: Date { departure.addingTimeInterval(-FlightActivityAttributes.window) }
    }

    /// So lange vor dem Abflug beginnt sie: Länger als acht Stunden lässt iOS keine laufen.
    static let window: TimeInterval = 8 * 3600

    let flight: UUID
}
