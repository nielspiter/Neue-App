import Foundation
import PhotoCore

/// Die tägliche Erinnerung. Ihr Text wird neu gesetzt, sobald sich das „Warum“ oder der Stand der Aufgaben ändert.
enum DailyReminder {
    static let id = "leichtraum.daily"

    /// Was den Text bestimmt.
    struct Key: Equatable {
        let isOn: Bool
        let hour: Int
        let goal: String?
        let hasTask: Bool
    }

    /// Ohne offene Aufgabe verspricht der Text keine.
    static func body(goal: String?, hasTask: Bool) -> String {
        T(hasTask ? "rem.daily" : "rem.daily.none", AppRecipe.goalText(goal))
    }

    static func hasTask(_ spaces: [Space]) -> Bool { spaces.contains { !$0.isFinished && $0.nextTask != nil } }

    /// Schalter und Uhrzeit, wie sie unter „Ich“ stehen.
    static let onKey = "leichtraum.reminder"
    static let hourKey = "leichtraum.reminderHour"
    /// Nach dem ersten fertigen Block einmal angeboten. Danach steht die Erinnerung nur noch unter „Ich“.
    static let offeredKey = "leichtraum.reminderOffered"

    /// Nur nach einem Block mit Uhr, nur einmal und nie, wenn sie schon an ist oder das iPhone Mitteilungen ablehnt.
    static func offers(isOn: Bool, offeredBefore: Bool, ranClock: Bool, promise: Reminders.Promise) -> Bool {
        guard ranClock, !isOn, !offeredBefore else { return false }
        if case .none = promise { return false }
        return true
    }

    /// Setzt die Erinnerung neu. Fragt nie selbst um Erlaubnis.
    static func sync(_ key: Key) async {
        Reminders.cancel([id])
        guard key.isOn, await Reminders.isAuthorized() else { return }
        await Reminders.scheduleDaily(id: id, hour: key.hour, minute: 0, title: "Leichtraum", body: body(goal: key.goal, hasTask: key.hasTask))
    }
}

/// Was die Uhr beim Start wegen der Mitteilung tut.
enum TimerNotice: Equatable {
    /// Beim ersten Start mit einem Satz fragen.
    case ask
    case sure
    /// Keine Erlaubnis: In der Uhr steht, dass man selbst nachsehen muss.
    case quiet

    static let askedKey = "leichtraum.timerAsked"

    static func next(_ promise: Reminders.Promise, askedBefore: Bool) -> TimerNotice {
        switch promise {
        case .sure: return .sure
        case .ifAllowed: return askedBefore ? .quiet : .ask
        case .none: return .quiet
        }
    }
}
