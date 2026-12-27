import Foundation
import UserNotifications

/// Lauf 12 (Y1): Antippen der Erinnerung „Produkt erneut prüfen“ öffnet den Reiter „Produkte“ (vorher öffnete die
/// App „Prüfen“, und dort stand nichts von fälligen Produkten). Gehört zur App, nicht zum Kern.
///
/// Ablauf: iOS ruft `userNotificationCenter(_:didReceive:withCompletionHandler:)`, auch wenn die App erst durch das
/// Antippen startet. Der Wunsch wird gemerkt (`pendingKey`) und zusätzlich gemeldet (`openShelf`); `RootView` liest
/// ihn beim Erscheinen, bei jeder Rückkehr in die App und bei der Meldung und wechselt dann auf „Produkte“.
final class ReminderTapRouter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderTapRouter()
    /// Gemerkter Wunsch „Produkte öffnen“ (überlebt den Kaltstart, bis `RootView` ihn abholt).
    static let pendingKey = "spurenfrei.reminder.openShelf"
    static let openShelf = Notification.Name("spurenfrei.reminder.openShelf")
    /// Reiter, den das Antippen öffnet.
    static let targetTab = "shelf"

    /// Beim Start der App (vor der ersten Mitteilung) einhängen. iOS hält den Delegaten nur schwach, darum `shared`.
    static func install() {
        UNUserNotificationCenter.current().delegate = shared
    }

    /// Gehört die Mitteilung zu „erneut prüfen“?
    static func isReminder(_ identifier: String) -> Bool {
        identifier.hasPrefix(RecheckReminder.idPrefix)
    }

    /// Merkt den Wunsch und meldet ihn (getestet ohne iOS-Mitteilung).
    static func handleTap(identifier: String, defaults: UserDefaults = .standard) {
        guard isReminder(identifier) else { return }
        defaults.set(true, forKey: pendingKey)
        NotificationCenter.default.post(name: openShelf, object: nil)
    }

    /// Holt den Wunsch ab (einmal): `true` = jetzt „Produkte“ zeigen.
    static func consumePending(defaults: UserDefaults = .standard) -> Bool {
        guard defaults.bool(forKey: pendingKey) else { return false }
        defaults.removeObject(forKey: pendingKey)
        return true
    }

    // MARK: UNUserNotificationCenterDelegate

    /// Antippen einer Mitteilung (auch beim Kaltstart).
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let identifier = response.notification.request.identifier
        DispatchQueue.main.async {
            ReminderTapRouter.handleTap(identifier: identifier)
            completionHandler()
        }
    }

    /// Kommt die Erinnerung, während die App offen ist: trotzdem als Banner zeigen (sonst ginge sie unter).
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
