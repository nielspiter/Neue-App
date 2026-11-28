import Foundation
import PhotoCore

/// Erinnerungen an Beginn und Ende der Schonzeit der eigenen Zielfische (aus der Regel-Tabelle, auf dem Gerät).
enum SeasonReminders {
    static let enabledKey = "fangbuch.seasonReminders"
    private static let idsKey = "fangbuch.seasonReminderIDs"

    /// Plant die nächsten Termine neu. Gibt `false` zurück, wenn Mitteilungen nicht erlaubt sind.
    @discardableResult
    static func reschedule(profile: AnglerProfile, now: Date = .now) async -> Bool {
        cancelAll()
        guard UserDefaults.standard.bool(forKey: enabledKey) else { return true }
        guard await Reminders.requestPermission() else { return false }
        let events = RuleCheck.upcomingSeasonEvents(targets: profile.targets, region: profile.region, after: now)
            .prefix(30)
        for event in events {
            let title = event.starts ? T("reminder.start.title", event.species.title) : T("reminder.end.title", event.species.title)
            let body = event.starts ? T("reminder.start.body", profile.region.title) : T("reminder.end.body", profile.region.title)
            await Reminders.scheduleOnce(id: event.id, at: event.date, title: title, body: body)
        }
        UserDefaults.standard.set(events.map { $0.id }, forKey: idsKey)
        return true
    }

    static func cancelAll() {
        let ids = UserDefaults.standard.stringArray(forKey: idsKey) ?? []
        Reminders.cancel(ids)
        UserDefaults.standard.removeObject(forKey: idsKey)
    }
}
