import UserNotifications

/// Lokale Erinnerungen (laufen nur auf dem iPhone, kein Server).
public enum Reminders {
    @discardableResult
    public static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    public static func isAuthorized() async -> Bool {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional
    }

    /// Täglich zur gleichen Uhrzeit.
    public static func scheduleDaily(id: String, hour: Int, minute: Int, title: String, body: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    /// Wöchentlich an einem Wochentag (1 = Sonntag).
    public static func scheduleWeekly(id: String, weekday: Int, hour: Int, title: String, body: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        var components = DateComponents()
        components.weekday = weekday
        components.hour = hour
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    public static func cancel(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    /// Erinnerung einen Tag vor Ende des Gratis-Tests (so wie auf der Bezahlseite versprochen).
    static func scheduleTrialReminder(trialDays: Int, appName: String) async {
        guard trialDays > 1, await requestPermission() else { return }
        let content = UNMutableNotificationContent()
        content.title = appName
        content.body = L("trial.notification")
        let seconds = TimeInterval(trialDays - 1) * 86_400
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "core.trial", content: content, trigger: trigger))
    }
}
