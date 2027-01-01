import UserNotifications

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge sie verloren,
/// etwa die versprochene Erinnerung vor dem Ende der Probezeit. Ohne Ton: Wer die App offen hat, sieht sie.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    static func start() { UNUserNotificationCenter.current().delegate = shared }

    static func options(id: String) -> UNNotificationPresentationOptions { [.banner, .list] }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler(Self.options(id: notification.request.identifier))
    }
}
