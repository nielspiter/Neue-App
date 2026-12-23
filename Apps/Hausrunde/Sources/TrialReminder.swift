import Foundation
import StoreKit
import PhotoCore

/// Erinnerung vor dem Ende des Gratis-Tests: zwei Tage vorher, weil man bei Apple spätestens 24 Stunden vorher kündigen muss.
/// Der Tag auf der Bezahlseite und der geplante Zeitpunkt kommen aus derselben Rechnung (`Plan`).
enum TrialReminder {
    static let id = "core.trial"

    struct Plan: Equatable {
        /// Wann die Mitteilung kommt.
        let reminder: Date
        /// Erste Abbuchung.
        let end: Date

        init?(trialDays: Int, from start: Date, calendar: Calendar = .current) {
            guard trialDays > 1, let end = calendar.date(byAdding: .day, value: trialDays, to: start),
                  let reminder = calendar.date(byAdding: .day, value: Reminders.trialReminderDay(trialDays: trialDays), to: start) else { return nil }
            self.reminder = reminder
            self.end = end
        }

        /// Laufender Test, Ende wie von Apple gemeldet.
        init?(end: Date, calendar: Calendar = .current) {
            guard let reminder = calendar.date(byAdding: .day, value: -2, to: end) else { return nil }
            self.reminder = reminder
            self.end = end
        }

        var body: String { T("trial.push", TrialReminder.day(end), T("tab.me"), T("me.manage")) }
    }

    static func day(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.wide).locale(LanguageChoice.locale))
    }

    /// Zeile auf der Bezahlseite; zugesagt wird nur, was auch kommen kann.
    static func line(trialDays: Int, today: Date, promise: Reminders.Promise) -> String? {
        guard let plan = Plan(trialDays: trialDays, from: today) else { return nil }
        switch promise {
        case .sure: return T("plus.remind", day(plan.reminder))
        case .ifAllowed: return T("plus.remind.ask", day(plan.reminder))
        case .none: return nil
        }
    }

    typealias Send = (_ id: String, _ date: Date, _ title: String, _ body: String) async -> Void
    static let send: Send = { id, date, title, body in await Reminders.scheduleOnce(id: id, at: date, title: title, body: body) }

    static func schedule(_ plan: Plan, send: Send = TrialReminder.send) async {
        await send(id, plan.reminder, "Lapio", plan.body)
    }

    static func cancel() { Reminders.cancel([id]) }

    // MARK: Kündigung und Wechsel

    /// Was Apple über das laufende Abo sagt. `trialEnd` nur, solange der Gratis-Test läuft.
    struct Status: Equatable {
        var trialEnd: Date?
        var renews: Bool
    }

    /// Der Plan, der jetzt gelten soll. nil: keine Erinnerung (gekündigt, kein Abo oder kein Test mehr).
    static func wanted(_ status: Status?) -> Plan? {
        guard let status, status.renews, let end = status.trialEnd else { return nil }
        return Plan(end: end)
    }

    /// Beim Öffnen der App: Wer gekündigt oder in ein bezahltes Abo gewechselt hat, bekommt keine Erinnerung mehr. Ein erst später
    /// freigegebener Kauf bekommt sie jetzt, wenn Mitteilungen schon erlaubt sind. Ohne Antwort von Apple bleibt alles, wie es ist.
    @MainActor
    static func sync(_ purchases: Purchases) async {
        guard let subscription = (purchases.yearly ?? purchases.monthly)?.subscription, let list = try? await subscription.status else { return }
        var status: Status?
        for entry in list where entry.state == .subscribed || entry.state == .inGracePeriod {
            guard case .verified(let bought) = entry.transaction, case .verified(let renewal) = entry.renewalInfo else { continue }
            status = Status(trialEnd: bought.offerType == .introductory ? bought.expirationDate : nil, renews: renewal.willAutoRenew)
        }
        // Direkt nach dem Kauf kann Apples Liste noch leer sein.
        if status == nil, purchases.isPremium { return }
        guard let plan = wanted(status) else { return cancel() }
        if await Reminders.isAuthorized() { await schedule(plan) }
    }
}
