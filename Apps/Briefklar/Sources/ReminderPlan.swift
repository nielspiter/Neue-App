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
    /// Termin statt Frist: eigener Wortlaut.
    var isAppointment: Bool = false
    /// Ab dem Briefdatum gerechnet: „Handle heute, dann bist du rechtzeitig“ statt „Heute ist die Frist“.
    var isSafe: Bool = false
    /// Nur der angegebene Ankunftstag trägt das Datum: Das sagt auch die Mitteilung.
    var isOwnWord: Bool = false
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
    /// Am Tag eines Termins vor 11 Uhr kommt die Mitteilung schon um 7.
    static let earlyHour = 7
    static let offsets = [3, 1, 0]
    private static let maxDeadlines = 6

    /// Alle künftigen Mitteilungen: 3 Tage vorher, am Vortag und am Tag selbst, um 9 Uhr, für jede Frist des Briefs.
    static func fires(id: UUID, dueDates: [DueDate], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [ReminderFire] {
        // Zwei Fristen am selben Tag (Zahlung und Einspruch) ergeben eine Mitteilung.
        var days: [DueDate] = []
        // Vergangene Tage zählen nicht mit: Sonst verbrauchen bezahlte Raten die Plätze, und die nächste bleibt ohne Erinnerung.
        let coming = dueDates.filter { Letters.daysLeft(until: $0.date, now: now, calendar: calendar) >= 0 }
        for due in coming.sorted(by: { $0.date < $1.date }) {
            if let same = days.firstIndex(where: { calendar.isDate($0.date, inSameDayAs: due.date) }) {
                days[same].isOpen = days[same].isOpen && due.isOpen
                if days[same].kind != due.kind { days[same].kind = "other" }
                days[same].time = days[same].time ?? due.time
                days[same].isSafe = days[same].isSafe && due.isSafe
                days[same].isOwnWord = days[same].isOwnWord && due.isOwnWord
            } else {
                days.append(due)
            }
        }
        var result: [ReminderFire] = []
        for (index, due) in days.prefix(maxDeadlines).enumerated() {
            for offset in offsets {
                let hour = offset == 0 && (due.time?.hour ?? 12) < 11 ? earlyHour : Self.hour
                guard let day = calendar.date(byAdding: .day, value: -offset, to: due.date),
                      let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day), date > now else { continue }
                // Termin um 6:30 Uhr: Eine Mitteilung um 7 käme zu spät, es bleibt die am Vortag.
                if offset == 0, due.isAppointment, let time = due.time, time.hour * 60 + time.minute <= hour * 60 { continue }
                result.append(ReminderFire(id: identifier(id, index, offset), date: date, daysBefore: offset, isOpen: due.isOpen,
                                           isAppointment: due.isAppointment, isSafe: due.isSafe && !due.isOpen, isOwnWord: due.isOwnWord))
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

    /// - Parameter hasWarning: Der Brief hat Warnzeichen. Sie stehen zuerst, die Frist folgt in derselben Mitteilung.
    /// - Parameter opensYourself: Amt mit Link oder Code: Der sichere Weg steht am Ende dabei.
    static func text(_ fire: ReminderFire, title: String, hasWarning: Bool = false, opensYourself: Bool = false) -> String {
        if opensYourself { return text(fire, title: title, hasWarning: hasWarning) + " " + T("action.openYourself") + "." }
        if hasWarning { return T("notify.check") + " " + text(fire, title: title) }
        if fire.isOwnWord {
            var plain = fire
            plain.isOwnWord = false
            return text(plain, title: title) + " " + T("own.notify")
        }
        if fire.isAppointment, !fire.isOpen {
            switch fire.daysBefore {
            case 0: return T("notify.day.appear", title)
            case 1: return T("notify.tomorrow.appear", title)
            default: return T("notify.early.appear", title)
            }
        }
        if fire.isSafe { return T(fire.daysBefore == 0 ? "notify.day.safe" : fire.daysBefore == 1 ? "notify.tomorrow.safe" : "notify.early.safe", title) }
        switch (fire.daysBefore, fire.isOpen) {
        case (0, false): return T("notify.day", title)
        case (0, true): return T("notify.day.open", title)
        case (1, false): return T("notify.tomorrow", title)
        case (1, true): return T("notify.tomorrow.open", title)
        case (_, false): return T("notify.early", title)
        case (_, true): return T("notify.early.open", title)
        }
    }

    static func heading(_ fire: ReminderFire) -> String {
        if fire.isAppointment { return T("notify.title.appear") }
        if fire.isSafe { return T(fire.daysBefore == 0 ? "notify.title.safe.today" : "notify.title.safe") }
        return fire.daysBefore == 0 ? T("notify.title.today") : T("notify.title")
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
        guard item.modelContext != nil else { return .nothing }
        // Briefe aus früheren Fassungen waren ab dem Ankunftstag gerechnet.
        if !item.isClosed { item.recalculate() }
        // Werte vor dem ersten Warten lesen: Der Brief kann währenddessen gelöscht werden.
        let id = item.id, title = item.reminderTitle, wanted = item.remindersOn, closed = item.isClosed
        let hasWarning = item.hasWarning, opensYourself = item.opensYourself
        let dueDates = closed ? [] : item.dueDates
        let fires = ReminderPlan.fires(id: id, dueDates: dueDates)
        let permission = await Reminders.promise()
        cancel(id)
        var planned: [Date] = []
        if wanted, permission == .sure {
            for fire in fires {
                await Reminders.scheduleOnce(id: fire.id, at: fire.date, title: heading(fire), body: text(fire, title: title, hasWarning: hasWarning, opensYourself: opensYourself))
            }
            // Während des Planens gelöscht oder erledigt: nichts stehen lassen.
            if item.modelContext == nil || item.isClosed {
                remove(id)
                return .nothing
            }
            let pending = Set(await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier))
            planned = fires.filter { pending.contains($0.id) }.map(\.date)
        }
        return state(wanted: wanted, hasDueDate: !dueDates.isEmpty, permission: permission, planned: planned, possible: fires.count)
    }

    /// Der Nutzer hat „erinnern“ getippt: jetzt fragen, erst nach dem Ja planen.
    @MainActor
    static func enable(_ item: LetterCase) async -> ReminderState {
        guard item.modelContext != nil else { return .nothing }
        item.remindersOn = true
        await Reminders.requestPermission()
        return await sync(item)
    }

    static func cancel(_ id: UUID) {
        Reminders.cancel(identifiers(id))
    }

    /// Brief erledigt oder gelöscht: geplante Mitteilungen und solche, die noch auf dem Sperrbildschirm stehen.
    static func remove(_ id: UUID) {
        cancel(id)
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: identifiers(id))
    }

    /// „Alle Daten löschen“: jede Mitteilung von Briefen, auch wenn der Brief dazu schon fehlt.
    static func removeAll() async {
        let center = UNUserNotificationCenter.current()
        let ids = await center.pendingNotificationRequests().map(\.identifier) + center.deliveredNotifications().map(\.request.identifier)
        let own = ids.filter { $0.hasPrefix("briefklar.") }
        center.removePendingNotificationRequests(withIdentifiers: own)
        center.removeDeliveredNotifications(withIdentifiers: own)
    }
}
