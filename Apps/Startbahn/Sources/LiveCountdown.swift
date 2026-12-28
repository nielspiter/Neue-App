import Foundation
import ActivityKit

/// Startet, ändert und beendet die Live-Aktivität am Flugtag. iOS erlaubt den Start nur, während die App offen ist: Wer sie in den acht Stunden
/// vor dem Abflug einmal öffnet, sieht den Zähler danach auf dem Sperrbildschirm.
enum LiveCountdown {
    /// Für welchen Abflug sie zuletzt gestartet wurde. Wer sie wegwischt, bekommt sie für denselben Abflug nicht noch einmal.
    static let shownKey = "flug.liveShown"

    struct Plan: Equatable {
        let flight: UUID
        let state: FlightActivityAttributes.ContentState
        var key: String { "\(flight.uuidString)|\(Int(state.departure.timeIntervalSince1970))" }
    }

    /// Der nächste eigene Flug, der in höchstens acht Stunden abfliegt und in dem man sitzen wird (dieselbe Regel wie bei den Erinnerungen).
    static func plan(flights: [Flight], now: Date = .now) -> Plan? {
        let journey = Journey(flights)
        let next = journey.taken
            .filter { !$0.isSample && !$0.isGrounded && !$0.isMissed && journey.tooLate[$0.uuid] == nil && $0.departure > now }
            .min { $0.departure < $1.departure }
        guard let f = next, f.departure.timeIntervalSince(now) <= FlightActivityAttributes.window else { return nil }
        let zone = f.originAirport?.timeZone
        // Nur ein Boarding, das zu diesem Abflug passt.
        let boarding = TravelDay(f).stops.first { $0.kind == .boarding }?.at
        return Plan(flight: f.uuid, state: .init(
            number: f.displayNumber, route: "\(f.origin) → \(f.destination)", departure: f.departure, boarding: boarding,
            departureText: T("detail.departure") + " " + f.departure.clock(in: zone),
            boardingText: boarding.map { T("runway.boarding") + " " + $0.clock(in: zone) } ?? "",
            gateText: f.gate.isEmpty ? "" : T("detail.gate") + " " + f.gate, note: T("live.note"), overText: T("live.over")))
    }

    @MainActor
    static func refresh(flights: [Flight], now: Date = .now, defaults: UserDefaults = .standard) async {
        let want = plan(flights: flights, now: now)
        for activity in Activity<FlightActivityAttributes>.activities {
            if let want, activity.attributes.flight == want.flight {
                if activity.content.state != want.state { await activity.update(content(want)) }
            } else {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
        guard let want, ActivityAuthorizationInfo().areActivitiesEnabled, defaults.string(forKey: shownKey) != want.key,
              !Activity<FlightActivityAttributes>.activities.contains(where: { $0.attributes.flight == want.flight }) else { return }
        guard (try? Activity.request(attributes: FlightActivityAttributes(flight: want.flight), content: content(want), pushType: nil)) != nil else { return }
        defaults.set(want.key, forKey: shownKey)
    }

    /// Ab dem Abflug gilt der Inhalt als veraltet: Dann zeichnet iOS neu, ohne Zähler (`ContentState.lines`).
    static func content(_ plan: Plan) -> ActivityContent<FlightActivityAttributes.ContentState> {
        ActivityContent(state: plan.state, staleDate: plan.state.departure)
    }
}
