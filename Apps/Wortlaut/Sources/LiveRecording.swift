import ActivityKit
import Foundation

/// Zeigt den Stand der Aufnahme außerhalb der App. In Tests durch einen Nachbau ersetzt.
@MainActor
protocol RecordingDisplay: AnyObject {
    func show(_ status: RecordingAttributes.ContentState.Status, elapsed: Double)
    func end()
}

/// Live-Anzeige auf Sperrbildschirm und Dynamic Island. Rein örtlich, ohne Push. Hat jemand Live-Aktivitäten in den
/// iPhone-Einstellungen abgeschaltet, passiert hier nichts; die Aufnahme läuft trotzdem.
@MainActor
final class LiveRecording: RecordingDisplay {
    typealias State = RecordingAttributes.ContentState

    /// So lange gilt „Nimmt auf“ ohne neue Meldung. Danach sagt die Anzeige „Fonotinta öffnen“ (App beendet oder abgestürzt).
    static let trust: TimeInterval = 180

    private var activity: Activity<RecordingAttributes>?
    private var didStart = false
    private var last: (state: State, sent: Date)?
    /// Meldungen der Reihe nach, damit keine ältere eine neuere überholt.
    private var queue: Task<Void, Never>?

    func show(_ status: State.Status, elapsed: Double) {
        let now = Date.now
        guard Self.isWorthSending(status, elapsed: elapsed, last: last, now: now) else { return }
        let state = State(status: status, elapsed: elapsed, clockStart: now.addingTimeInterval(-elapsed))
        last = (state, now)
        let content = ActivityContent(state: state, staleDate: status == .running ? now.addingTimeInterval(Self.trust) : nil)
        if let activity {
            enqueue { await activity.update(content) }
        } else if !didStart {
            // Starten lässt iOS nur, solange die App vorn ist; darum nur einmal, zu Beginn.
            didStart = true
            guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
            activity = try? Activity.request(attributes: RecordingAttributes(labels: Self.labels), content: content, pushType: nil)
        }
    }

    func end() {
        guard let activity else { return }
        self.activity = nil
        enqueue { await activity.end(nil, dismissalPolicy: .immediate) }
    }

    /// Nur melden, was sich sichtbar ändert: neuer Zustand, die Uhr geht falsch (kurz kein Ton) oder die Zusage läuft bald ab.
    static func isWorthSending(_ status: State.Status, elapsed: Double, last: (state: State, sent: Date)?, now: Date) -> Bool {
        guard let last, last.state.status == status else { return true }
        guard status == .running else { return abs(last.state.elapsed - elapsed) > 1 }
        return abs(now.timeIntervalSince(last.state.clockStart) - elapsed) > 2 || now.timeIntervalSince(last.sent) >= trust / 3
    }

    /// Nach einem Absturz bliebe die Anzeige stehen: beim nächsten Start wegräumen.
    static func endLeftovers() {
        for activity in Activity<RecordingAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }

    private static var labels: RecordingAttributes.Labels {
        RecordingAttributes.Labels(running: T("rec.state.running"), paused: T("rec.state.paused"), interrupted: T("rec.state.interrupted"),
                                   stop: T("rec.stop"), stale: T("live.stale"))
    }

    private func enqueue(_ work: @escaping () async -> Void) {
        let before = queue
        queue = Task {
            await before?.value
            await work()
        }
    }
}
