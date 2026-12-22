import ActivityKit
import Foundation

/// Startet, aktualisiert und beendet die Startbahn auf dem Sperrbildschirm. Nur in den letzten vier Stunden vor einem eigenen Flug,
/// nur wenn die Erinnerungen in „Ich“ an sind; iOS lässt den Start nur zu, solange die App offen ist.
enum FlightLive {
    static let window: TimeInterval = 4 * 3600

    /// Welcher Flug gerade auf den Sperrbildschirm gehört (ohne Seiteneffekte, testbar).
    static func current(_ flights: [Flight], now: Date = .now) -> Flight? {
        flights.filter { !$0.isSample && $0.status != .cancelled && $0.departure > now && $0.departure.timeIntervalSince(now) <= window }
            .min { $0.departure < $1.departure }
    }

    static func state(_ f: Flight) -> FlightActivityAttributes.ContentState {
        .init(from: f.departure.addingTimeInterval(-window), departure: f.departure, clock: f.departure.clock(in: f.originAirport?.timeZone),
              gate: f.gate.isEmpty ? "" : T("live.gate", f.gate), route: f.origin + " → " + f.destination)
    }

    @MainActor
    static func sync(_ flights: [Flight], now: Date = .now) {
        let on = UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true
        // Bildschirmfotos zeigen nur die App.
        let wanted = on && UserDefaults.standard.object(forKey: "shotStage") == nil ? current(flights, now: now) : nil
        let running = Activity<FlightActivityAttributes>.activities
        for a in running where a.attributes.flightID != wanted?.uuid {
            Task { await a.end(nil, dismissalPolicy: .immediate) }
        }
        guard let f = wanted else { return }
        let content = ActivityContent(state: state(f), staleDate: f.departure)
        if let a = running.first(where: { $0.attributes.flightID == f.uuid }) {
            Task { await a.update(content) }
        } else if ActivityAuthorizationInfo().areActivitiesEnabled {
            _ = try? Activity.request(attributes: FlightActivityAttributes(number: f.displayNumber, flightID: f.uuid), content: content, pushType: nil)
        }
    }
}
