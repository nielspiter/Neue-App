import Foundation
import UserNotifications
import PhotoCore

/// Tägliche Erinnerung an die Etappe. „Aktiv“ heißt hier immer: iOS hat sie wirklich vorgemerkt.
enum StageReminder {
    static let id = "vorfahrt.daily"

    enum Status: Equatable { case off, active, blocked }

    static func status(wanted: Int?, authorized: Bool, scheduled: Bool) -> Status {
        guard wanted != nil else { return .off }
        return authorized && scheduled ? .active : .blocked
    }

    static func current(wanted: Int?) async -> Status {
        let authorized = await Reminders.isAuthorized()
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        return status(wanted: wanted, authorized: authorized, scheduled: pending.contains { $0.identifier == id })
    }

    /// Einschalten oder Uhrzeit ändern: fragt um Erlaubnis und merkt die Erinnerung vor.
    static func enable(minutes: Int) async -> Status {
        guard await Reminders.requestPermission() else { return .blocked }
        await schedule(minutes: minutes)
        return await current(wanted: minutes)
    }

    /// Beim Öffnen der App und nach einem Sprachwechsel: neu vormerken, falls gewünscht und erlaubt.
    static func refresh(minutes: Int?) async {
        guard let minutes, await Reminders.isAuthorized() else { return }
        await schedule(minutes: minutes)
    }

    static func disable() { Reminders.cancel([id]) }

    private static func schedule(minutes: Int) async {
        await Reminders.scheduleDaily(id: id, hour: minutes / 60, minute: minutes % 60,
                                      title: T("remind.push.title"), body: T("remind.push.body"))
    }
}
