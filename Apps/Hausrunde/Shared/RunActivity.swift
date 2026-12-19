import Foundation
#if canImport(ActivityKit)
import ActivityKit

/// Sperrbildschirm-Anzeige (Live-Aktivität) während eines Laufs oder einer Fahrt. Gehört zu App und Widget.
/// Die App setzt alle Texte selbst (in der in Lapio gewählten Sprache), das Widget zeigt sie nur an:
/// so braucht das Widget keine eigenen Übersetzungen. Kein Netz, keine Push-Aktualisierung, keine Ortsangaben.
struct RunActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        /// Läuft die Zeit: Startpunkt für die selbst weiterlaufende Uhr (jetzt − Bewegungszeit). Pause: `nil`.
        var timerStart: Date?
        /// Stehende Zeit für die Pause („24:31“).
        var clock: String
        /// Strecke („4,62“) und Einheit („km“).
        var distance: String
        var unit: String
        /// Abstand zum Bestzeit-Ich („+12 s“), nur auf einer Hausrunde mit Plus.
        var gap: String?
        var gapAhead: Bool
        /// „vor Bestzeit-Ich“ / „hinter Bestzeit-Ich“.
        var gapLabel: String?
        /// „Pausiert“ / „Auto-Pause“, sonst `nil`.
        var status: String?
        /// Name der Hausrunde, falls bekannt.
        var routeName: String?
    }

    /// SF-Symbol der Sportart und ihr Name („Lauf“).
    var sportSymbol: String
    var sportTitle: String
}
#endif
