import Foundation
import UserNotifications
import PhotoCore

/// Eine geplante Mitteilung zu einem Brief.
struct ReminderFire: Equatable {
    var id: String
    var date: Date
    /// Tage vor der Frist (3, 1 oder 0).
    var daysBefore: Int
    /// Frist nur geschätzt: Die Mitteilung sagt das auch.
    var isOpen: Bool
}

/// Was über die Erinnerung eines Briefs wirklich gilt. Steht so auf der Seite, nie nur „an“.
enum ReminderState: Equatable {
    /// Keine Frist mit Tag, nichts zu erinnern.
    case nothing
    case off
    /// Noch nicht nach der Erlaubnis gefragt.
    case ask
    /// Mitteilungen sind in den iPhone-Einstellungen aus.
    case denied
    /// Alle Zeitpunkte sind schon vorbei.
    case tooLate
    /// Geplant, nächste Mitteilung an diesem Tag.
    case planned(Date)
}

enum ReminderPlan {
    static let hour = 9
    static let offsets = [3, 1, 0]
    private static let maxDeadlines = 6

    /// Alle künftigen Mitteilungen: 3 Tage vorher, am Vortag und am Tag selbst, je um 9 Uhr, für jede Frist des Briefs.
    static func fires(id: UUID, dueDates: [DueDate], now: Date = .now, calendar: Calendar = .current) -> [ReminderFire] {
        // Zwei Fristen am selben Tag (Zahlung und Einspruch) ergeben eine Mitteilung.
        var days: [DueDate] = []
        for due in dueDates.sorted(by: { $0.date < $1.date }) {
            if let same = days.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: due.date) }) {
                days[same].isOpen = days[same].isOpen && due.isOpen
            } else {
                days.append(due)
            }
        }
        var result: [ReminderFire] = []
        for (index, due) in days.prefix(maxDeadlines).enumerated() {
            for offset in offsets {
                guard let day = calendar.date(byAdding: .day, value: -offset, to: due.date),
                      let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day), date > now else { continue }
                result.append(ReminderFire(id: identifier(id, index, offset), date: date, daysBefore: offset, isOpen: due.isOpen))
            }
        }
        return result.sorted { $0.date < $1.date }
    }

    private static func identifier(_ id: UUID, _ index: Int, _ offset: Int) -> String {
        "briefklar.\(id.uuidString).\(index).\(offset)"
    }

    /// Alle Kennungen, die zu einem Brief gehören können (auch die beiden aus früheren Fassungen).
    static func identifiers(_ id: UUID) -> [String] {
        (0..<maxDeadlines).flatMap { index in offsets.map { identifier(id, index, $0) } }
            + ["briefklar.\(id.uuidString).early", "briefklar.\(id.uuidString).day"]
    }

    static func text(_ fire: ReminderFire, title: String) -> String {
        switch (fire.daysBefore, fire.isOpen) {
        case (0, false): return T("notify.day", title)
        case (0, true): return T("notify.day.open", title)
        case (1, false): return T("notify.tomorrow", title)
        case (1, true): return T("notify.tomorrow.open", title)
        case (_, false): return T("notify.early", title)
        case (_, true): return T("notify.early.open", title)
        }
    }

    static func state(wanted: Bool, hasDueDate: Bool, permission: Reminders.Promise, planned: [Date], possible: Int) -> ReminderState {
        guard hasDueDate else { return .nothing }
        guard possible > 0 else { return .tooLate }
        guard wanted else { return .off }
        switch permission {
        case .none: return .denied
        case .ifAllowed: return .ask
        case .sure: return planned.min().map { .planned($0) } ?? .off
        }
    }

    /// Plant neu, ohne nach der Erlaubnis zu fragen, und meldet, was danach wirklich geplant ist.
    @MainActor
    @discardableResult
    static func sync(_ item: LetterCase) async -> ReminderState {
        // Werte vor dem ersten Warten lesen: Der Brief kann währenddessen gelöscht werden.
        let id = item.id, title = item.title, wanted = item.remindersOn, closed = item.isClosed
        let dueDates = closed ? [] : item.dueDates
        let fires = ReminderPlan.fires(id: id, dueDates: dueDates)
        let permission = await Reminders.promise()
        cancel(id)
        var planned: [Date] = []
        if wanted, permission == .sure {
            for fire in fires {
                await Reminders.scheduleOnce(id: fire.id, at: fire.date, title: fire.daysBefore == 0 ? T("notify.title.today") : T("notify.title"),
                                             body: text(fire, title: title))
            }
            let pending = Set(await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier))
            planned = fires.filter { pending.contains($0.id) }.map(\.date)
        }
        return state(wanted: wanted, hasDueDate: !dueDates.isEmpty, permission: permission, planned: planned, possible: fires.count)
    }

    /// Der Nutzer hat „erinnern“ getippt: jetzt fragen, erst nach dem Ja planen.
    @MainActor
    static func enable(_ item: LetterCase) async -> ReminderState {
        item.remindersOn = true
        await Reminders.requestPermission()
        return await sync(item)
    }

    static func cancel(_ id: UUID) {
        Reminders.cancel(identifiers(id))
    }
}
