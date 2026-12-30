import Foundation
import PhotoCore

/// Mess-Erinnerungen morgens und abends (lokale Mitteilungen, kein Server).
struct ReminderPlan: Codable, Equatable {
    var morningOn = true
    var morningHour = 7
    var morningMinute = 30
    var eveningOn = true
    var eveningHour = 19
    var eveningMinute = 30

    static let key = "pulsbuch.reminders"
    static let ids = ["pulsbuch.morning", "pulsbuch.evening"]
    /// Ausgangswert ohne Zusage: So steht es, bevor jemand Erinnerungen gewählt hat und nach dem Löschen.
    static let off = ReminderPlan(morningOn: false, eveningOn: false)

    var isOn: Bool { morningOn || eveningOn }

    static func load(_ defaults: UserDefaults = .standard) -> ReminderPlan {
        guard let data = defaults.data(forKey: key), let plan = try? JSONDecoder().decode(ReminderPlan.self, from: data) else { return off }
        return plan
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }

    /// „7:30“ in der Schreibweise des iPhones. `nil`, wenn die Erinnerung aus ist.
    func timeText(_ part: Daypart) -> String? {
        switch part {
        case .morning: return morningOn ? Self.text(morningHour, morningMinute) : nil
        case .evening: return eveningOn ? Self.text(eveningHour, eveningMinute) : nil
        default: return nil
        }
    }

    /// Ist die Uhrzeit dieser Erinnerung heute schon vorbei?
    func isPast(_ part: Daypart, now: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
        let time = part == .morning ? morningHour * 60 + morningMinute : eveningHour * 60 + eveningMinute
        let clock = calendar.dateComponents([.hour, .minute], from: now)
        return (clock.hour ?? 0) * 60 + (clock.minute ?? 0) >= time
    }

    private static func text(_ hour: Int, _ minute: Int) -> String {
        let date = Calendar.current.date(bySettingHour: hour, minute: minute, second: 0, of: AppClock.now) ?? AppClock.now
        return date.shown(date: .omitted, time: .shortened)
    }
}

/// Plant die Erinnerungen ein. Schnelle Änderungen hintereinander (Uhrzeit drehen) laufen nacheinander, nur der letzte Stand zählt.
@MainActor
enum ReminderScheduler {
    private static var task: Task<Void, Never>?

    /// - Parameter ask: `true` nach einer Handlung des Nutzers: fragt beim ersten Mal nach der Erlaubnis.
    static func apply(ask: Bool) {
        let previous = task
        previous?.cancel()
        task = Task {
            await previous?.value
            guard !Task.isCancelled else { return }
            await schedule(ReminderPlan.load(), ask: ask)
        }
    }

    static func cancelAll() {
        task?.cancel()
        task = nil
        Reminders.cancel(ReminderPlan.ids)
    }

    private static func schedule(_ plan: ReminderPlan, ask: Bool) async {
        Reminders.cancel(ReminderPlan.ids)
        guard plan.isOn else { return }
        let allowed = ask ? await Reminders.requestPermission() : await Reminders.isAuthorized()
        guard allowed, !Task.isCancelled else { return }
        if plan.morningOn {
            await Reminders.scheduleDaily(id: ReminderPlan.ids[0], hour: plan.morningHour, minute: plan.morningMinute,
                                          title: T("reminder.title"), body: T("reminder.morning"))
        }
        // Zwischendurch ausgeschaltet oder alles gelöscht: nichts nachlegen.
        if Task.isCancelled { Reminders.cancel(ReminderPlan.ids); return }
        if plan.eveningOn {
            await Reminders.scheduleDaily(id: ReminderPlan.ids[1], hour: plan.eveningHour, minute: plan.eveningMinute,
                                          title: T("reminder.title"), body: T("reminder.evening"))
        }
        if Task.isCancelled { Reminders.cancel(ReminderPlan.ids) }
    }
}
