import Foundation
import PhotoCore

/// Tägliche Erinnerung ans Üben. Der Schalter zeigt nur „an“, wenn die Mitteilung auch kommen kann.
enum PracticeReminder {
    static let onKey = "reminder.on"
    static let hourKey = "reminder.hour"
    static let minuteKey = "reminder.minute"
    static let id = "notenpult.daily"

    /// Was nach dem Umlegen des Schalters gilt.
    enum Outcome: Equatable {
        case off, on
        /// Mitteilungen sind abgelehnt: Schalter bleibt aus, der Weg in die Einstellungen steht darunter.
        case denied
    }

    static func outcome(wanted: Bool, allowed: Bool) -> Outcome {
        guard wanted else { return .off }
        return allowed ? .on : .denied
    }

    /// Schalter umlegen: fragt bei Bedarf und plant oder löscht.
    static func set(_ wanted: Bool, defaults: UserDefaults = .standard) async -> Outcome {
        var allowed = false
        if wanted { allowed = await Reminders.requestPermission() }
        let result = outcome(wanted: wanted, allowed: allowed)
        defaults.set(result == .on, forKey: onKey)
        await refresh(defaults: defaults)
        return result
    }

    /// Plant neu, zum Beispiel nach anderer Uhrzeit oder Sprache.
    static func refresh(defaults: UserDefaults = .standard) async {
        Reminders.cancel([id])
        guard defaults.bool(forKey: onKey) else { return }
        let hour = defaults.object(forKey: hourKey) as? Int ?? 18
        let minute = defaults.object(forKey: minuteKey) as? Int ?? 0
        await Reminders.scheduleDaily(id: id, hour: hour, minute: minute, title: T("reminder.title"), body: T("reminder.body"))
    }
}
