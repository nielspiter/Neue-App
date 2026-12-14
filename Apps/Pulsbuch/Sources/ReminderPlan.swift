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

    static func load(_ defaults: UserDefaults = .standard) -> ReminderPlan {
        guard let data = defaults.data(forKey: key), let plan = try? JSONDecoder().decode(ReminderPlan.self, from: data) else {
            return ReminderPlan()
        }
        return plan
    }

    func save(_ defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { defaults.set(data, forKey: Self.key) }
    }

    /// Nächste Erinnerung ab `now` (für die Startseite), `nil` wenn beide aus sind.
    func next(after now: Date = .now, calendar: Calendar = .current) -> (date: Date, daypart: Daypart)? {
        var candidates: [(Date, Daypart)] = []
        for dayOffset in 0...1 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: calendar.startOfDay(for: now)) else { continue }
            if morningOn, let d = calendar.date(bySettingHour: morningHour, minute: morningMinute, second: 0, of: day) { candidates.append((d, .morning)) }
            if eveningOn, let d = calendar.date(bySettingHour: eveningHour, minute: eveningMinute, second: 0, of: day) { candidates.append((d, .evening)) }
        }
        return candidates.filter { $0.0 > now }.min { $0.0 < $1.0 }.map { (date: $0.0, daypart: $0.1) }
    }

    /// Erinnerungen neu einplanen (fragt beim ersten Mal nach der Erlaubnis).
    func schedule() async {
        Reminders.cancel(Self.ids)
        guard morningOn || eveningOn else { return }
        guard await Reminders.requestPermission() else { return }
        if morningOn {
            await Reminders.scheduleDaily(id: Self.ids[0], hour: morningHour, minute: morningMinute,
                                          title: T("reminder.title"), body: T("reminder.morning"))
        }
        if eveningOn {
            await Reminders.scheduleDaily(id: Self.ids[1], hour: eveningHour, minute: eveningMinute,
                                          title: T("reminder.title"), body: T("reminder.evening"))
        }
    }
}
