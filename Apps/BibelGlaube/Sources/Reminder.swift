import Foundation
import UserNotifications
import PhotoCore

/// Mitteilungen von iOS hinter einer schmalen Schnittstelle, damit Zusagen („geplant“, „abgelehnt“) testbar sind.
protocol ReminderCenter: Sendable {
    func isAllowed() async -> Bool
    func ask() async -> Bool
    func scheduleDaily(id: String, hour: Int, minute: Int, title: String, body: String) async
    func cancel(_ id: String) async
    /// Uhrzeit der wirklich geplanten Mitteilung (`nil` = nichts geplant).
    func planned(_ id: String) async -> (hour: Int, minute: Int)?
}

struct SystemReminderCenter: ReminderCenter {
    func isAllowed() async -> Bool { await Reminders.isAuthorized() }
    func ask() async -> Bool { await Reminders.requestPermission() }
    func scheduleDaily(id: String, hour: Int, minute: Int, title: String, body: String) async {
        await Reminders.scheduleDaily(id: id, hour: hour, minute: minute, title: title, body: body)
    }
    func cancel(_ id: String) async { Reminders.cancel([id]) }
    func planned(_ id: String) async -> (hour: Int, minute: Int)? {
        let requests = await UNUserNotificationCenter.current().pendingNotificationRequests()
        guard let trigger = requests.first(where: { $0.identifier == id })?.trigger as? UNCalendarNotificationTrigger,
              let hour = trigger.dateComponents.hour, let minute = trigger.dateComponents.minute else { return nil }
        return (hour, minute)
    }
}

/// Tägliche Erinnerung zum Lesen (nur lokal auf dem iPhone). Der Schalter ist nur dann an, wenn iOS die Mitteilung
/// wirklich geplant hat; ist sie verboten, geht er aus und die App nennt den Weg in die iPhone-Einstellungen.
@MainActor
enum ReminderPlanner {
    static let id = "bibel.daily"

    enum Outcome: Equatable { case off, planned, blocked }

    @discardableResult
    static func refresh(center: ReminderCenter = SystemReminderCenter(), defaults: UserDefaults = .standard) async -> Outcome {
        let wanted = defaults.bool(forKey: Prefs.reminderOnKey)
        let blocked = defaults.bool(forKey: Prefs.reminderBlockedKey)
        guard wanted || blocked else {
            await center.cancel(id)
            return .off
        }
        var allowed = await center.isAllowed()
        // Nur fragen, wenn der Nutzer die Erinnerung gerade will; nach einem Nein nicht wieder von selbst.
        if !allowed && wanted { allowed = await center.ask() }
        guard allowed else {
            await center.cancel(id)
            defaults.set(false, forKey: Prefs.reminderOnKey)
            defaults.set(true, forKey: Prefs.reminderBlockedKey)
            return .blocked
        }
        let hour = defaults.object(forKey: Prefs.reminderHourKey) as? Int ?? 7
        let minute = defaults.object(forKey: Prefs.reminderMinuteKey) as? Int ?? 0
        await center.scheduleDaily(id: id, hour: hour, minute: minute, title: T("reminder.title"), body: T("reminder.body"))
        let isPlanned = await center.planned(id) != nil
        defaults.set(isPlanned, forKey: Prefs.reminderOnKey)
        defaults.set(false, forKey: Prefs.reminderBlockedKey)
        return isPlanned ? .planned : .off
    }

    /// Schalter in der App: aus heißt auch „nicht mehr gewünscht“.
    nonisolated static func set(_ on: Bool, defaults: UserDefaults = .standard) {
        defaults.set(on, forKey: Prefs.reminderOnKey)
        defaults.set(false, forKey: Prefs.reminderBlockedKey)
    }
}
