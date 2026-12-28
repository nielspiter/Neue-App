import ActivityKit
import AppIntents
import Foundation

/// Live-Anzeige einer laufenden Aufnahme (Sperrbildschirm, Dynamic Island). Gehört zu App und Erweiterung.
/// Sie enthält nur Zustand und Zeit, nie Titel oder Text des Gesprächs: Den Sperrbildschirm kann jeder lesen.
struct RecordingAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        enum Status: String, Codable, Hashable { case running, paused, interrupted }
        var status: Status
        /// Aufgenommene Sekunden beim Stand dieser Meldung.
        var elapsed: Double
        /// Davon zählt die laufende Uhr: der Zeitpunkt der Meldung minus `elapsed`.
        var clockStart: Date
    }

    /// Die Wörter kommen von der App, weil sie eine eigene Sprache haben kann, die die Erweiterung nicht kennt.
    struct Labels: Codable, Hashable {
        var running: String
        var paused: String
        var interrupted: String
        var stop: String
        /// Steht statt der Uhr, wenn die App sich nicht mehr meldet.
        var stale: String
    }

    var labels: Labels
}

/// Verbindung vom Knopf auf dem Sperrbildschirm zur Aufnahme. Nur die App setzt sie, solange die Aufnahme-Seite offen ist.
@MainActor
enum RecordingRemote {
    static var stop: (@MainActor () async -> Void)?
}

/// „Stopp“ in der Live-Anzeige. iOS führt ihn in der App aus, auch bei gesperrtem iPhone; er sichert wie der Stopp-Knopf in der App.
struct StopRecordingIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "intent.stop.title"
    static var isDiscoverable: Bool = false

    init() {}

    @MainActor
    func perform() async throws -> some IntentResult {
        await RecordingRemote.stop?()
        return .result()
    }
}

/// Tipp auf das Widget. Das Schema ist bewusst nirgends angemeldet: Nur das eigene Widget kann die App so öffnen, keine Webseite.
enum RecordLink {
    static let url = URL(string: "fonotinta-widget://record")!
    static func matches(_ other: URL) -> Bool { other.scheme == url.scheme && other.host == url.host }
}
