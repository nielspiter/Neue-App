import Foundation
import ActivityKit

/// Wann die Sperrbildschirm-Anzeige neu gesetzt wird (ohne ActivityKit, prüfbar).
/// Die Uhr läuft auf dem Sperrbildschirm von selbst; neu gesetzt wird nur bei Pause/Weiter, neuer Runde,
/// alle 50 m Strecke oder wenn sich der Abstand zum Bestzeit-Ich um mindestens 3 Sekunden ändert.
struct LiveRunStep: Equatable {
    var paused: Bool
    var autoPaused: Bool
    var meters: Double
    var gap: TimeInterval?
    var routeID: UUID?

    func needsUpdate(since last: LiveRunStep?) -> Bool {
        guard let last else { return true }
        if paused != last.paused || autoPaused != last.autoPaused || routeID != last.routeID { return true }
        if abs(meters - last.meters) >= 50 { return true }
        switch (gap, last.gap) {
        case (nil, nil): return false
        case let (a?, b?): return abs(a - b) >= 3
        default: return true
        }
    }
}

/// Sperrbildschirm-Anzeige und Dynamic Island während einer Aufzeichnung (Zeit, Strecke, Abstand zum Bestzeit-Ich).
/// Ab Werk an, im Profil abschaltbar. Startet nur, wenn die Person in Lapio auf Start tippt (Vordergrund),
/// aktualisiert auch bei gesperrtem Bildschirm (die Aufzeichnung läuft dort weiter) und endet mit der Einheit.
@MainActor
enum LiveRun {
    static let defaultsKey = "hr.liveActivity"

    /// Eigene Wahl im Profil (ab Werk an).
    static var isOn: Bool { UserDefaults.standard.object(forKey: defaultsKey) as? Bool ?? true }

    /// iOS lässt Live-Aktivitäten für Lapio zu (Einstellung in iOS).
    static var systemAllows: Bool { ActivityAuthorizationInfo().areActivitiesEnabled }

    private static var last: LiveRunStep?

    /// Setzt die Anzeige auf den Stand der Aufzeichnung (startet sie beim ersten Mal).
    static func sync(_ rec: Recorder) {
        guard isOn, rec.isActive, !rec.isDemo else { end(); return }
        let gap = rec.liveShowsGap ? rec.gap : nil
        let step = LiveRunStep(paused: rec.phase == .paused, autoPaused: rec.phase == .autoPaused,
                               meters: rec.distance, gap: gap, routeID: rec.target?.id)
        let running = ActivityKit.Activity<RunActivityAttributes>.activities
        guard step.needsUpdate(since: last) || running.isEmpty else { return }
        last = step
        let content = ActivityContent(state: state(rec, gap: gap), staleDate: nil)
        if let first = running.first {
            Task { await first.update(content) }
            for extra in running.dropFirst() { Task { await extra.end(nil, dismissalPolicy: .immediate) } }
        } else if systemAllows {
            let attributes = RunActivityAttributes(sportSymbol: rec.sport.symbol, sportTitle: rec.sport.title)
            _ = try? ActivityKit.Activity<RunActivityAttributes>.request(attributes: attributes, content: content, pushType: nil)
        }
    }

    /// Beendet alle Anzeigen sofort (Einheit gespeichert oder verworfen, Schalter aus, App neu gestartet).
    static func end() {
        last = nil
        for activity in ActivityKit.Activity<RunActivityAttributes>.activities {
            Task { await activity.end(nil, dismissalPolicy: .immediate) }
        }
    }

    /// Inhalt in der in Lapio gewählten Sprache und Einheit.
    static func state(_ rec: Recorder, gap: TimeInterval?) -> RunActivityAttributes.ContentState {
        let moving = rec.moving
        let status: String? = switch rec.phase {
        case .paused: T("live.paused")
        case .autoPaused: T("live.autoPaused")
        default: nil
        }
        return RunActivityAttributes.ContentState(
            timerStart: rec.phase == .running ? Date().addingTimeInterval(-moving) : nil,
            clock: RouteMath.durationText(moving),
            distance: Units.distanceLive(rec.distance),
            unit: Units.distanceUnit,
            gap: gap.map(Units.gap),
            gapAhead: (gap ?? 0) <= 0,
            gapLabel: gap.map { T($0 > 0 ? "live.behind" : "live.ahead") },
            status: status,
            routeName: rec.target?.name)
    }
}
