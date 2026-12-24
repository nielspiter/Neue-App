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

    /// Wie sicher eine Erinnerung zugesagt werden kann.
    public enum Promise: Sendable {
        /// Mitteilungen sind erlaubt: Die Erinnerung kommt.
        case sure
        /// Noch nicht gefragt: Die Erinnerung kommt nur, wenn der Nutzer Mitteilungen erlaubt.
        case ifAllowed
        /// Mitteilungen sind abgelehnt: nichts zusagen.
        case none
    }

    public static func promise() async -> Promise {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .authorized, .provisional, .ephemeral: return .sure
        case .notDetermined: return .ifAllowed
        default: return .none
        }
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

    /// Einmalig zu einem bestimmten Zeitpunkt. Liegt er in der Vergangenheit, passiert nichts.
    public static func scheduleOnce(id: String, at date: Date, title: String, body: String) async {
        guard date > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let trigger = UNCalendarNotificationTrigger(dateMatching: onceComponents(date), repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    /// Mit Sekunden: Ohne sie rutscht „in 2 Sekunden“ auf den Anfang der laufenden Minute, also in die Vergangenheit,
    /// und die Mitteilung kommt nie.
    static func onceComponents(_ date: Date, calendar: Calendar = .current) -> DateComponents {
        calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
    }

    /// Einmalig in einigen Tagen zur angegebenen Stunde (z. B. Kontrollfoto in 3 Tagen um 18 Uhr).
    public static func scheduleOnce(id: String, afterDays days: Int, hour: Int = 18, title: String, body: String) async {
        let calendar = Calendar.current
        guard let day = calendar.date(byAdding: .day, value: max(days, 0), to: Date()),
              let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) else { return }
        await scheduleOnce(id: id, at: date, title: title, body: body)
    }

    public static func cancel(_ ids: [String]) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    /// An welchem Tag des Gratis-Tests die Erinnerung kommt: zwei Tage vor dem Ende. Apple verlangt die Kündigung
    /// spätestens 24 Stunden vorher; einen Tag vorher wäre die Mitteilung zu spät gekommen. Bei zwei Tagen Test bleibt Tag 1.
    public static func trialReminderDay(trialDays: Int) -> Int { max(trialDays - 2, 1) }

    /// Erinnerung vor Ende des Gratis-Tests (an dem Tag, den die Bezahlseite nennt).
    static func scheduleTrialReminder(trialDays: Int, appName: String) async {
        guard trialDays > 1, await requestPermission() else { return }
        let content = UNMutableNotificationContent()
        content.title = appName
        content.body = L("trial.notification")
        let seconds = TimeInterval(trialReminderDay(trialDays: trialDays)) * 86_400
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: "core.trial", content: content, trigger: trigger))
    }
}
