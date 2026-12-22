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

    static func isScheduled(_ id: String) async -> Bool {
        guard await Reminders.isAuthorized() else { return false }
        return await UNUserNotificationCenter.current().pendingNotificationRequests().contains { $0.identifier == id }
    }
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
        let (id, title, date) = (id(item), item.title, item.date)
        guard let fire = fireDate(for: date) else { return .tooLate }
        guard await Reminders.requestPermission() else { return .denied }
        await Reminders.scheduleOnce(id: id, at: fire, title: title, body: body(for: date, fire: fire))
        return .scheduled
    }

    @MainActor static func cancel(_ item: Appointment) { Reminders.cancel([id(item)]) }
}

enum AppointmentText {
    /// „heute“, „morgen“, „in 3 Tagen“
    static func days(until date: Date, now: Date = .now, calendar: Calendar = CalendarDay.calendar) -> String {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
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
        return date.formatted(style)
    }

    static func hour(_ hour: Int) -> String {
        time(CalendarDay.calendar.date(bySettingHour: hour, minute: 0, second: 0, of: .now) ?? .now)
    }
}
