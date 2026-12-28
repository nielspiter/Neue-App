import Foundation
import PhotoCore

/// Erinnerung am Abend vor jeder Übergabe und jedem Termin, 18 Uhr. Läuft nur auf dem iPhone. Der Text nennt keine Namen,
/// weil er auf dem Sperrbildschirm stehen kann. Geplant werden die nächsten 20 Übergaben und die nächsten 20 Tage mit
/// Terminen (iOS erlaubt höchstens 64 je App), erneuert bei jedem Öffnen und jeder Änderung.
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

    /// Alle Termine eines Tages in einer Mitteilung.
    struct EventItem: Equatable {
        var id: String
        /// Abend vor den Terminen.
        var day: CivilDay
        var count: Int
        /// Beginn der Termine mit Uhrzeit, der früheste zuerst.
        var times: [Int]
        var bring: [String]
    }

    static let eventIDs = (0..<limit).map { "pendelplan.event.\($0)" }

    /// Mehrtägige Termine melden sich nur vor dem ersten Tag. `names` sind alle Namen in der App: Was einen davon enthält,
    /// bleibt aus der Mitteilung weg.
    static func eventItems(_ events: [FamilyEvent], names: [String], today: CivilDay, nowMinutes: Int) -> [EventItem] {
        let first = today.adding(days: nowMinutes < hour * 60 ? 1 : 2)
        let span = DayRange(first, today.adding(days: 200))
        let open = events.flatMap { $0.occurrences(in: span) }.filter { $0.day >= first }
        let days = Dictionary(grouping: open, by: \.day).sorted { $0.key < $1.key }.prefix(limit)
        return zip(eventIDs, days).map { id, entry in
            let list = entry.value.sorted { ($0.startMinutes ?? -1) < ($1.startMinutes ?? -1) }
            var bring: [String] = []
            for thing in list.flatMap(\.bring) where !bring.contains(thing) && !mentions(thing, names) { bring.append(thing) }
            return EventItem(id: id, day: entry.key.adding(days: -1), count: list.count, times: list.compactMap(\.startMinutes), bring: bring)
        }
    }

    private static func mentions(_ text: String, _ names: [String]) -> Bool {
        names.contains { !$0.isEmpty && text.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
    }

    static func title(_ item: EventItem) -> String { item.count == 1 ? T("reminder.event.title") : T("reminder.events.title") }

    /// „Um 19:00. Was mitgeht: Turnbeutel. Mehr steht in der App.“ Den Titel des Termins nennt sie nicht, darin stehen oft Namen.
    static func body(_ item: EventItem) -> String {
        var parts: [String] = []
        if !item.times.isEmpty { parts.append(T("reminder.event.time", Fmt.list(item.times.map(Fmt.time)))) }
        if !item.bring.isEmpty { parts.append(T("event.bring") + ": " + Fmt.list(item.bring) + ".") }
        parts.append(T("reminder.event.more"))
        return parts.joined(separator: " ")
    }

    /// Alle Namen, die in der App stehen.
    static func names(_ data: AppData) -> [String] {
        (data.children.map(\.name) + [data.otherParentName, data.ownName ?? ""])
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    /// Schaltet die Erinnerung und fragt erst beim Einschalten nach der Erlaubnis. `false` = nicht erlaubt, der Schalter bleibt aus.
    static func turn(_ on: Bool, store: DataStore) async -> Bool {
        store.update { $0.handoverReminder = on ? true : nil }
        if on, await !Reminders.requestPermission() {
            store.update { $0.handoverReminder = nil }
            return false
        }
        sync(store)
        return true
    }

    private static var running: Task<Void, Never>?

    /// Plant neu nach dem heutigen Stand. Läuft nacheinander, damit ein alter Lauf keinen neuen überschreibt.
    static func sync(_ store: DataStore) {
        let on = store.data.handoverReminder == true
        let list = on ? store.calculator.map { items($0, today: store.today, nowMinutes: store.nowMinutes) } ?? [] : []
        let events = on ? eventItems(store.data.events, names: names(store.data), today: store.today, nowMinutes: store.nowMinutes) : []
        let previous = running
        previous?.cancel()
        running = Task {
            await previous?.value
            Reminders.cancel(ids + eventIDs + [oldTrialID])
            guard !(list.isEmpty && events.isEmpty), await Reminders.isAuthorized() else { return }
            for item in list {
                if Task.isCancelled { return }
                await Reminders.scheduleOnce(id: item.id, at: item.day.date(minutes: hour * 60), title: T("reminder.title"),
                                             body: T("reminder.body", Fmt.time(item.handoverMinutes)))
            }
            for item in events {
                if Task.isCancelled { return }
                await Reminders.scheduleOnce(id: item.id, at: item.day.date(minutes: hour * 60), title: title(item), body: body(item))
            }
        }
    }
}
