import Foundation
import PhotoCore

/// Erinnerung am Abend vor jeder Übergabe, 18 Uhr. Läuft nur auf dem iPhone. Der Text nennt keine Namen, weil er auf
/// dem Sperrbildschirm stehen kann. Geplant werden die nächsten 20 Übergaben, erneuert bei jedem Öffnen und jeder Änderung.
@MainActor
enum HandoverReminders {
    struct Item: Equatable {
        var id: String
        /// Abend vor der Übergabe.
        var day: CivilDay
        var handoverMinutes: Int
    }

    static let limit = 20
    static let hour = 18
    static let ids = (0..<limit).map { "pendelplan.handover.\($0)" }
    /// Kennung der Testwochen-Erinnerung aus früheren Fassungen; heute erinnert der Kern.
    static let oldTrialID = "pendelplan.trial.reminder"

    /// Welche Erinnerungen ab jetzt zu planen sind. Liegt der Vorabend schon hinter uns, fällt die Übergabe weg.
    static func items(_ calculator: PlanCalculator, today: CivilDay, nowMinutes: Int) -> [Item] {
        let changes = calculator.changeovers(in: DayRange(today, today.adding(days: 200)))
        let open = changes.filter { change in
            let eve = change.day.adding(days: -1)
            return eve > today || (eve == today && nowMinutes < hour * 60)
        }
        return zip(ids, open.prefix(limit)).map { id, change in
            Item(id: id, day: change.day.adding(days: -1), handoverMinutes: change.minutes)
        }
    }

    private static var running: Task<Void, Never>?

    /// Plant neu nach dem heutigen Stand. Läuft nacheinander, damit ein alter Lauf keinen neuen überschreibt.
    static func sync(_ store: DataStore) {
        let on = store.data.handoverReminder == true
        let list = on ? store.calculator.map { items($0, today: store.today, nowMinutes: store.nowMinutes) } ?? [] : []
        let previous = running
        previous?.cancel()
        running = Task {
            await previous?.value
            Reminders.cancel(ids + [oldTrialID])
            guard !list.isEmpty, await Reminders.isAuthorized() else { return }
            for item in list {
                if Task.isCancelled { return }
                await Reminders.scheduleOnce(id: item.id, at: item.day.date(minutes: hour * 60), title: T("reminder.title"),
                                             body: T("reminder.body", Fmt.time(item.handoverMinutes)))
            }
        }
    }
}
