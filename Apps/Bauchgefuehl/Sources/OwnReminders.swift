import Foundation
import UserNotifications
import PhotoCore

/// Nur die eigenen Mitteilungen dieser App. Die zugesagte Erinnerung an das Ende des Gratis-Tests (`core.trial`) bleibt unberührt.
enum OwnReminders {
    static func isOwn(_ id: String) -> Bool { id == SupplementLog.reminderID || id.hasPrefix(AppointmentReminder.prefix) }

    /// Alle geplanten und schon angezeigten Mitteilungen zu Terminen, Folsäure und Jod entfernen.
    static func cancelAll() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter(isOwn)
        center.removePendingNotificationRequests(withIdentifiers: pending + [SupplementLog.reminderID])
        let shown = await center.deliveredNotifications().map(\.request.identifier).filter(isOwn)
        center.removeDeliveredNotifications(withIdentifiers: shown)
    }

    /// Kennungen, zu denen wirklich eine Mitteilung kommt. Leer, wenn Mitteilungen im iPhone ausgeschaltet sind.
    static func scheduledIDs() async -> Set<String> {
        guard await Reminders.isAuthorized() else { return [] }
        return Set(await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier))
    }

    static func isScheduled(_ id: String) async -> Bool {
        guard await Reminders.isAuthorized() else { return false }
        return await UNUserNotificationCenter.current().pendingNotificationRequests().contains { $0.identifier == id }
    }
}

/// Was auf dem Sperrbildschirm steht. Ab Werk verrät keine Mitteilung die Schwangerschaft; den genauen Text gibt es nur auf Wunsch.
enum ReminderText {
    static let detailsKey = "bauch.reminderDetails"
    static func isDetailed(_ defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: detailsKey) }

    /// - Parameter kind: Art des Termins („Ultraschall“); `nil` bei der täglichen Erinnerung.
    static func title(_ kind: String?, detailed: Bool) -> String {
        guard detailed else { return T("rem.neutral.title") }
        return kind ?? T("app.name")
    }

    static func supplement(detailed: Bool) -> String { T(detailed ? "rem.supplement" : "rem.neutral") }
}

/// Erinnerung an einen Termin.
enum AppointmentReminder {
    static let prefix = "appt."
    @MainActor static func id(_ item: Appointment) -> String { prefix + item.id.uuidString }

    enum Outcome { case scheduled, denied, tooLate }

    /// Am Vortag um 18 Uhr; ist das schon vorbei, zwei Stunden vorher; ist auch das vorbei, gar nicht.
    static func fireDate(for date: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> Date? {
        if let dayBefore = calendar.date(byAdding: .day, value: -1, to: date),
           let evening = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: dayBefore), evening > now { return evening }
        let shortly = date.addingTimeInterval(-2 * 3600)
        return shortly > now ? shortly : nil
    }

    /// „Morgen um 09:30“, „Heute um 09:30“ – je nachdem, wann die Mitteilung kommt.
    static func body(for date: Date, fire: Date, calendar: Calendar = CalendarDay.calendar) -> String {
        T(calendar.isDate(date, inSameDayAs: fire) ? "appt.reminder.today" : "appt.reminder.body", ClockText.time(date, calendar: calendar))
    }

    @MainActor static func schedule(_ item: Appointment) async -> Outcome {
        cancel(item)
        let (id, title, date) = (id(item), ReminderText.title(item.title, detailed: ReminderText.isDetailed()), item.date)
        guard let fire = fireDate(for: date) else { return .tooLate }
        guard await Reminders.requestPermission() else { return .denied }
        await Reminders.scheduleOnce(id: id, at: fire, title: title, body: body(for: date, fire: fire))
        // Nur melden, was iOS auch angenommen hat.
        return await OwnReminders.isScheduled(id) ? .scheduled : .denied
    }

    /// Glocke nur, wenn zu diesem Termin wirklich noch eine Mitteilung kommt, nicht schon beim bloßen Wunsch.
    static func showsBell(id: String, remind: Bool, date: Date, scheduled: Set<String>, now: Date = .now) -> Bool {
        remind && date > now && scheduled.contains(id)
    }

    /// Wunsch gesetzt, aber es kommt nichts, obwohl die Zeit der Erinnerung noch bevorsteht: Das muss die App sagen.
    static func isMissing(id: String, remind: Bool, date: Date, scheduled: Set<String>, now: Date = .now) -> Bool {
        remind && !scheduled.contains(id) && eveningBefore(date, now: now) != nil
    }

    private static func eveningBefore(_ date: Date, now: Date) -> Date? {
        fireDate(for: date, now: now).flatMap { CalendarDay.calendar.isDate($0, inSameDayAs: date) ? nil : $0 }
    }

    /// Welche Mitteilungen neu geschrieben werden: alle noch geplanten (Sprache) und die, die fehlen (z. B. neues iPhone).
    /// War die Erinnerung am Vorabend schon da, kommt keine zweite.
    static func needsRefresh(id: String, remind: Bool, date: Date, scheduled: Set<String>, now: Date = .now) -> Bool {
        showsBell(id: id, remind: remind, date: date, scheduled: scheduled, now: now)
            || isMissing(id: id, remind: remind, date: date, scheduled: scheduled, now: now)
    }

    /// Schreibt geplante Mitteilungen in der jetzigen Sprache der App neu. Fragt nie nach der Erlaubnis.
    @MainActor static func refresh(_ items: [Appointment]) async {
        guard await Reminders.isAuthorized() else { return }
        let scheduled = await OwnReminders.scheduledIDs()
        for item in items where needsRefresh(id: id(item), remind: item.remind, date: item.date, scheduled: scheduled) {
            guard let fire = fireDate(for: item.date) else { continue }
            // Gleiche Kennung: ersetzt die alte Mitteilung.
            await Reminders.scheduleOnce(id: id(item), at: fire, title: ReminderText.title(item.title, detailed: ReminderText.isDetailed()), body: body(for: item.date, fire: fire))
        }
    }

    @MainActor static func cancel(_ item: Appointment) { Reminders.cancel([id(item)]) }
}

enum AppointmentText {
    /// „heute“, „morgen“, „in 3 Tagen“
    static func days(until date: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> String {
        let days = CalendarDay.days(from: now, to: date, calendar: calendar)
        switch days {
        case ...0: return T("home.next.today")
        case 1: return T("home.next.tomorrow")
        default: return T("home.next.in", days)
        }
    }
}

/// Uhrzeiten in der Sprache der App.
enum ClockText {
    static func time(_ date: Date, calendar: Calendar = CalendarDay.calendar) -> String {
        var style = Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguage.locale)
        style.timeZone = calendar.timeZone
        return date.formatted(style.gregorian)
    }

    static func hour(_ hour: Int) -> String {
        time(CalendarDay.calendar.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now)
    }
}
