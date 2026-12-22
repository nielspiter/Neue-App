import Foundation
#if canImport(ActivityKit)
import ActivityKit

/// Sperrbildschirm-Anzeige (Live-Aktivität) des laufenden Trainings mit Pausen-Uhr. Gehört zu App und Widget.
/// Die App setzt alle Texte selbst in der in Setfolio gewählten Sprache; das Widget zeigt sie nur an und braucht darum
/// keine eigenen Übersetzungen. Kein Netz, keine Push-Aktualisierung.
struct WorkoutActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// Beginn des Trainings (Uhr läuft auf dem Sperrbildschirm von selbst weiter).
        var workoutStart: Date
        /// Laufende Pause, sonst `nil`.
        var restStart: Date?
        var restEnd: Date?
        /// „Pause“ und, sobald sie abgelaufen ist, „Pause vorbei“.
        var restTitle: String
        var overTitle: String
        /// Nächster Satz: „Kniebeuge · Satz 2 von 3“, leer nach dem letzten.
        var next: String

        /// Ob zu diesem Zeitpunkt noch eine Pause läuft.
        func isResting(at date: Date) -> Bool {
            guard let restEnd else { return false }
            return restEnd > date
        }
    }

    /// Name des Trainings („Ganzkörper A“).
    var title: String
}
#endif
