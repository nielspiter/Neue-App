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
        /// Steht nach dem Abflug statt des Zählers: „Die eingetragene Abflugzeit ist vorbei“.
        var overText: String

        /// Eine Zeile auf dem Sperrbildschirm; `until` nur, solange noch etwas zu zählen ist.
        struct Line: Hashable {
            let text: String
            let until: Date?
        }

        /// Nach dem Abflug. iOS zeichnet zum Zeitpunkt `staleDate` neu, auch wenn die App nie wieder geöffnet wird.
        func isOver(isStale: Bool, now: Date = .now) -> Bool { isStale || now >= departure }

        /// Vorbei heißt: kein Zähler und kein Boarding mehr, nie ein „0:00“ nach dem Abflug.
        func lines(isStale: Bool, now: Date = .now) -> [Line] {
            if isOver(isStale: isStale, now: now) { return [Line(text: departureText, until: nil)] }
            return [Line(text: departureText, until: departure)] + (boarding.map { [Line(text: boardingText, until: $0)] } ?? [])
        }

        func footer(isStale: Bool, now: Date = .now) -> String { isOver(isStale: isStale, now: now) ? overText : note }

        /// Ab hier zählt der Zähler; fest, damit sich der Inhalt nur mit den Angaben ändert.
        var start: Date { departure.addingTimeInterval(-FlightActivityAttributes.window) }
    }

    /// So lange vor dem Abflug beginnt sie: Länger als acht Stunden lässt iOS keine laufen.
    static let window: TimeInterval = 8 * 3600

    let flight: UUID
}
