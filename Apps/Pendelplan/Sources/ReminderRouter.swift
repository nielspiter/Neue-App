import SwiftUI
import UserNotifications
import PhotoCore

/// Antippen einer Erinnerung öffnet den Tag, um den es geht, mit Übergabe und Terminen.
@MainActor
@Observable
final class ReminderRouter {
    static let shared = ReminderRouter()
    /// Noch nicht geöffneter Tag aus einer angetippten Erinnerung.
    var day: CivilDay?

    /// Die Erinnerung kommt am Abend davor, gemeint ist also der Tag nach ihrem Zeitpunkt. Andere Mitteilungen ergeben nil.
    nonisolated static func target(id: String, trigger: DateComponents?, calendar: Calendar = TextLanguage.calendar) -> CivilDay? {
        guard id.hasPrefix("pendelplan.handover.") || id.hasPrefix("pendelplan.event."),
              let trigger, let fired = calendar.date(from: trigger) else { return nil }
        return CivilDay(fired).adding(days: 1)
    }
}

/// Nimmt das Antippen entgegen; wird beim Start gesetzt, damit es auch bei geschlossener App ankommt.
final class ReminderTap: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderTap()

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let request = response.notification.request
        let components = (request.trigger as? UNCalendarNotificationTrigger)?.dateComponents
        if let day = ReminderRouter.target(id: request.identifier, trigger: components) {
            Task { @MainActor in ReminderRouter.shared.day = day }
        }
        completionHandler()
    }
}
