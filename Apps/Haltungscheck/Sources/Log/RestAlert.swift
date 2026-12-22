import Foundation
import ActivityKit
import UserNotifications

/// Mitteilung am Ende der Pause. Eigene Schnittstelle, damit Prüfungen sehen, was wann geplant wird.
protocol RestAlerting {
    func isAllowed() async -> Bool
    func add(_ request: UNNotificationRequest)
    func cancel(id: String)
}

/// Mitteilungen über iOS (nur auf diesem iPhone, ohne Server).
struct SystemRestAlerts: RestAlerting {
    func isAllowed() async -> Bool {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        return status == .authorized || status == .provisional
    }

    func add(_ request: UNNotificationRequest) {
        UNUserNotificationCenter.current().add(request)
    }

    func cancel(id: String) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [id])
        // Die Meldung der letzten Pause soll nicht liegen bleiben, wenn schon die nächste läuft.
        center.removeDeliveredNotifications(withIdentifiers: [id])
    }
}

enum RestAlert {
    static let id = "satzbuch.rest"

    /// Mitteilung genau zum Ende der Pause; `nil`, wenn das Ende praktisch erreicht ist.
    static func request(end: Date, next: String, now: Date = .now) -> UNNotificationRequest? {
        let interval = end.timeIntervalSince(now)
        guard interval > 1 else { return nil }
        let content = UNMutableNotificationContent()
        content.title = T("rest.done.title")
        content.body = next.isEmpty ? T("rest.done.body") : next
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }

    /// Stand der Erlaubnis für die Anzeige im Training und in den Einstellungen.
    enum Permission: Equatable { case unknown, notAsked, allowed, denied }

    static func permission() async -> Permission {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .notDetermined: return .notAsked
        case .denied: return .denied
        case .authorized, .provisional, .ephemeral: return .allowed
        @unknown default: return .unknown
        }
    }

    static func ask() async -> Permission {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        return await permission()
    }
}

/// Anzeige auf dem Sperrbildschirm und in der Dynamic Island, solange ein Training läuft. Sie startet nur, wenn die
/// Person in Setfolio etwas antippt (App vorn), und endet mit dem Training.
enum WorkoutLive {
    /// Stand für den Sperrbildschirm (ohne ActivityKit prüfbar).
    static func state(start: Date, restEnd: Date?, restTotal: Int, next: String) -> WorkoutActivityAttributes.ContentState {
        WorkoutActivityAttributes.ContentState(
            workoutStart: start,
            restStart: restEnd.map { $0.addingTimeInterval(-Double(max(restTotal, 1))) },
            restEnd: restEnd,
            restTitle: T("rest.title"),
            overTitle: T("rest.done.title"),
            next: next
        )
    }

    private static var chain: Task<Void, Never>?

    /// Änderungen laufen nacheinander, damit ein schnelles „Pause an, Pause aus“ nicht in falscher Reihenfolge ankommt.
    private static func enqueue(_ work: @escaping () async -> Void) {
        let before = chain
        chain = Task {
            await before?.value
            await work()
        }
    }

    static func show(title: String, state: WorkoutActivityAttributes.ContentState) {
        // Bildschirmfotos laufen ohne Sperrbildschirm-Anzeige.
        guard !UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let content = ActivityContent(state: state, staleDate: state.restEnd)
        enqueue {
            let running = ActivityKit.Activity<WorkoutActivityAttributes>.activities
            if let first = running.first(where: { $0.attributes.title == title }) {
                await first.update(content)
                for extra in running where extra.id != first.id { await extra.end(nil, dismissalPolicy: .immediate) }
                return
            }
            for old in running { await old.end(nil, dismissalPolicy: .immediate) }
            guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
            _ = try? ActivityKit.Activity<WorkoutActivityAttributes>.request(
                attributes: WorkoutActivityAttributes(title: title), content: content, pushType: nil)
        }
    }

    static func end() {
        enqueue {
            for activity in ActivityKit.Activity<WorkoutActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}
