import Foundation
import UserNotifications
import PhotoCore

/// Tägliche Erinnerung an die Etappe: einzelne Mitteilungen für die nächsten Tage. So kommt keine an einem Tag, dessen
/// Etappe schon geschafft ist, und keine nach der Prüfung. „Aktiv“ heißt immer: iOS hat sie wirklich vorgemerkt.
@MainActor
enum StageReminder {
    /// Frühere Fassungen merkten eine einzige tägliche Mitteilung unter dieser Kennung vor.
    nonisolated static let id = "vorfahrt.daily"
    /// So viele Tage im Voraus; jedes Öffnen der App füllt wieder auf (iOS erlaubt 64 vorgemerkte Mitteilungen).
    nonisolated static let daysAhead = 30
    nonisolated static let ids = [id] + (0..<daysAhead).map { "\(id).\($0)" }

    /// `paused` = gewünscht, aber der eingetragene Prüfungstag ist vorbei; mit einem neuen Termin geht es von selbst weiter.
    enum Status: Equatable { case off, active, blocked, paused }

    nonisolated static func status(wanted: Int?, authorized: Bool, scheduled: Bool) -> Status {
        guard wanted != nil else { return .off }
        return authorized && scheduled ? .active : .blocked
    }

    /// Zeitpunkte der nächsten Erinnerungen: nicht in der Vergangenheit, nicht nach geschaffter Etappe, nur vor dem Prüfungstag.
    nonisolated static func dates(minutes: Int, examDate: Date?, doneToday: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let today = calendar.startOfDay(for: now)
        return (0..<daysAhead).compactMap { n in
            guard let day = calendar.date(byAdding: .day, value: n, to: today),
                  let time = calendar.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day),
                  time > now, !(n == 0 && doneToday) else { return nil }
            if let examDate, examDate >= today, day >= calendar.startOfDay(for: examDate) { return nil }
            return time
        }
    }

    /// Nach dem eingetragenen Prüfungstag ruht die Erinnerung, die gewünschte Uhrzeit bleibt gespeichert. Ein nur ungefährer Termin
    /// aus dem Fragebogen beendet nichts: Wer danach noch übt, hat die Prüfung vermutlich noch vor sich.
    static func isPaused(_ store: LearningStore, now: Date = .now) -> Bool {
        store.data.reminderMinutes != nil && store.examDay(now: now) == .past && store.data.examDateIsRough != true
    }

    static func dates(_ store: LearningStore, now: Date = .now) -> [Date] {
        guard let minutes = store.data.reminderMinutes, !isPaused(store, now: now) else { return [] }
        return dates(minutes: minutes, examDate: store.data.examDate, doneToday: store.isLegDone(now: now), now: now)
    }

    static func current(_ store: LearningStore) async -> Status {
        if isPaused(store) { return .paused }
        let authorized = await Reminders.isAuthorized()
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier)
        // Kurz vor der Prüfung gibt es nichts mehr vorzumerken; das ist kein Fehler.
        let scheduled = dates(store).isEmpty || pending.contains { ids.contains($0) }
        return status(wanted: store.data.reminderMinutes, authorized: authorized, scheduled: scheduled)
    }

    /// Einschalten oder Uhrzeit ändern: fragt um Erlaubnis und merkt die Erinnerungen vor.
    static func enable(_ store: LearningStore) async -> Status {
        guard await Reminders.requestPermission() else { return .blocked }
        await refresh(store)
        return await current(store)
    }

    /// Beim Öffnen der App, nach geschaffter Etappe, neuem Termin und Sprachwechsel: neu vormerken, falls gewünscht und erlaubt.
    static func refresh(_ store: LearningStore) async {
        guard store.data.reminderMinutes != nil, await Reminders.isAuthorized() else { return }
        // Erst nach dem Warten rechnen, damit immer der jüngste Stand gilt.
        let times = dates(store)
        Reminders.cancel(ids)
        for (n, time) in times.enumerated() {
            await Reminders.scheduleOnce(id: "\(id).\(n)", at: time, title: T("remind.push.title"), body: T("remind.push.body"))
        }
    }

    static func disable() { Reminders.cancel(ids) }
}
