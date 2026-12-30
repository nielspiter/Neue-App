import Foundation
import PhotoCore

/// Alle Erinnerungen der App laufen hier nacheinander durch, damit sich zwei schnelle Änderungen nicht überholen.
@MainActor
private enum ReminderQueue {
    private static var last: Task<Void, Never>?

    static func run(_ work: @escaping @MainActor () async -> Void) async {
        let before = last
        let task = Task { @MainActor in
            await before?.value
            await work()
        }
        last = task
        await task.value
    }
}

/// Abend-Erinnerung an die Routine, aber nur an Tagen, an denen noch nichts abgehakt ist.
/// Statt einer täglich wiederholten Mitteilung: einzelne Termine für die nächsten 7 Abende; heute fällt weg, sobald etwas abgehakt ist.
@MainActor
enum CareReminder {
    nonisolated static let enabledKey = "haarbild.reminders.care"
    nonisolated static let days = 7
    nonisolated static let hour = 21

    /// Danach, solange die App zu bleibt, noch so viele Wochen je ein Abend: nicht verstummen, aber auch nicht drängen.
    nonisolated static let laterWeeks = 8

    nonisolated static func ids() -> [String] {
        ["haarbild.care"] + (0..<days).map { "haarbild.care.\($0)" } + (1...laterWeeks).map { "haarbild.care.week.\($0)" }
    }

    static var isEnabled: Bool { UserDefaults.standard.bool(forKey: enabledKey) }

    /// Plant die nächsten Abende neu. `doneToday`: heute schon etwas abgehakt, dann heute keine Erinnerung.
    static func refresh(doneToday: Bool) async {
        await ReminderQueue.run {
            Reminders.cancel(ids())
            guard isEnabled else { return }
            for (offset, date) in evenings(doneToday: doneToday) {
                await Reminders.scheduleOnce(id: "haarbild.care.\(offset)", at: date, title: "Haarbild", body: T("rem.care"))
            }
            for (week, date) in later() {
                await Reminders.scheduleOnce(id: "haarbild.care.week.\(week)", at: date, title: "Haarbild", body: T("rem.care"))
            }
        }
    }

    /// Ein Abend je Woche nach den ersten sieben Tagen. Jedes Öffnen der App stellt alles neu.
    nonisolated static func later(now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(Int, Date)] {
        (1...laterWeeks).compactMap { week in
            guard let day = calendar.date(byAdding: .day, value: days - 1 + week * 7, to: now),
                  let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) else { return nil }
            return (week, date)
        }
    }

    /// Die nächsten Abende um 21 Uhr Ortszeit, ohne heute, wenn schon etwas abgehakt ist.
    nonisolated static func evenings(doneToday: Bool, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(Int, Date)] {
        (0..<days).compactMap { offset in
            if offset == 0, doneToday { return nil }
            guard let day = calendar.date(byAdding: .day, value: offset, to: now),
                  let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day), date > now else { return nil }
            return (offset, date)
        }
    }
}

/// Erinnerung am Tag des nächsten Checks, vormittags bei Tageslicht. Standard an, abschaltbar unter „Ich“.
@MainActor
enum CheckReminder {
    nonisolated static let enabledKey = "haarbild.reminders.check"
    nonisolated static let id = "haarbild.check"
    /// Bleibt der Check liegen, kommt die Erinnerung nach so vielen Tagen noch einmal.
    nonisolated static let followUps = [3, 7, 14]

    nonisolated static func ids() -> [String] { [id] + followUps.map { "\(id).\($0)" } }

    static var isEnabled: Bool { UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true }

    /// 10 Uhr am Tag des nächsten Checks. `nil` ohne ersten Check oder wenn der Termin schon vorbei ist.
    nonisolated static func date(plan: HairPlan?, lastCheck: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard let plan, let lastCheck else { return nil }
        let day = plan.nextCheck(after: lastCheck)
        guard let date = calendar.date(bySettingHour: 10, minute: 0, second: 0, of: day), date > now else { return nil }
        return date
    }

    /// Alle Erinnerungen zum nächsten Check, mit Kennung: am Tag selbst und die Wiederholungen. Vergangene fallen weg.
    nonisolated static func dates(plan: HairPlan?, lastCheck: Date?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(String, Date)] {
        guard let plan, let lastCheck else { return [] }
        let due = plan.nextCheck(after: lastCheck, calendar: calendar)
        return zip(ids(), [0] + followUps).compactMap { id, offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: due),
                  let date = calendar.date(bySettingHour: 10, minute: 0, second: 0, of: day), date > now else { return nil }
            return (id, date)
        }
    }

    /// Stellt den Termin neu, zum Beispiel nach einem Check, dem Löschen eines Checks oder einem neuen Rhythmus.
    static func refresh(plan: HairPlan?, lastCheck: Date?) async {
        await ReminderQueue.run {
            Reminders.cancel(ids())
            guard isEnabled else { return }
            for (id, date) in dates(plan: plan, lastCheck: lastCheck) {
                await Reminders.scheduleOnce(id: id, at: date, title: "Haarbild", body: T("rem.check"))
            }
        }
    }
}
