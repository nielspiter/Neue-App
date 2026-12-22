import ActivityKit
import Foundation

/// Live-Aktivität „Die Startbahn“ (Sperrbildschirm, Dynamic Island). Gehört zu App und Widget. Kein Netz und kein Push:
/// Restzeit und Bahn laufen auf dem iPhone selbst weiter. Alle Texte kommen fertig übersetzt aus der App.
struct FlightActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// Beginn der Bahn (vier Stunden vor dem Abflug).
        var from: Date
        var departure: Date
        /// Abflugzeit in Ortszeit, z. B. „06:50“.
        var clock: String
        /// „Gate F 27“, leer ohne Angabe.
        var gate: String
        /// „VIE → FRA“.
        var route: String
    }

    /// „OS 111“.
    var number: String
    var flightID: UUID
}
