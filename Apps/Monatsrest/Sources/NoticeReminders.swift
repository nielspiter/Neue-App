import Foundation
import UserNotifications
import PhotoCore

/// Mitteilungen des iPhones hinter einer kleinen Schnittstelle, damit Tests mitzählen können.
protocol NoticeCenter: Sendable {
    func isAuthorized() async -> Bool
    func ask() async -> Bool
    func schedule(id: String, at date: Date, title: String, body: String) async
    func removePending(prefix: String) async
}

struct SystemNoticeCenter: NoticeCenter {
    func isAuthorized() async -> Bool { await Reminders.isAuthorized() }
    func ask() async -> Bool { await Reminders.requestPermission() }
    func schedule(id: String, at date: Date, title: String, body: String) async {
        await Reminders.scheduleOnce(id: id, at: date, title: title, body: body)
    }
    func removePending(prefix: String) async {
        let ids = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        Reminders.cancel(ids)
    }
}

/// Erinnerung an Kündigungsfristen: 14 Tage vorher, 3 Tage vorher und am letzten Tag, jeweils um 9 Uhr. Alles auf dem iPhone.
enum NoticeReminders {
    static let prefix = "mr.notice."
    static let onKey = "mr.noticeReminders"
    static let leadDays = [14, 3, 0]
    /// iOS hält höchstens 64 geplante Mitteilungen; die nächsten zuerst.
    static let maximum = 48

    static var isOn: Bool { UserDefaults.standard.object(forKey: onKey) as? Bool ?? true }

    struct Plan: Equatable {
        let id: String
        let date: Date
        let body: String
    }

    /// Nur Zeitpunkte, die noch kommen: Erneutes Planen meldet nie sofort.
    static func plans(_ fixed: [FixedCost], now: Date, discreet: Bool, calendar: Calendar = .current) -> [Plan] {
        var out: [Plan] = []
        for cost in fixed {
            guard let deadline = cost.openNotice(now: now, calendar: calendar) else { continue }
            for lead in leadDays {
                guard let day = calendar.date(byAdding: .day, value: -lead, to: deadline),
                      let date = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day), date > now else { continue }
                let body: String
                if discreet {
                    // App-Sperre an: kein Vertragsname auf dem Sperrbildschirm.
                    body = T("notice.discreet")
                } else {
                    body = lead == 0 ? T("notice.body.today", cost.name) : T("notice.body", cost.name, deadline.day(now, calendar: calendar))
                }
                out.append(Plan(id: "\(prefix)\(cost.id.uuidString).\(lead)", date: date, body: body))
            }
        }
        return Array(out.sorted { $0.date < $1.date }.prefix(maximum))
    }

    @MainActor
    static func refresh(_ store: BudgetStore, center: NoticeCenter = SystemNoticeCenter()) async {
        let items = isOn ? plans(store.fixed, now: store.now(), discreet: UserDefaults.standard.bool(forKey: MRPrivacy.lockKey)) : []
        await center.removePending(prefix: prefix)
        guard !items.isEmpty, await center.isAuthorized() else { return }
        for item in items { await center.schedule(id: item.id, at: item.date, title: "Quedo", body: item.body) }
    }

    /// Nach dem Sichern eines Vertrags mit Frist: Das ist der Moment, in dem die Frage nach Mitteilungen Sinn ergibt.
    @MainActor
    static func askAndRefresh(_ store: BudgetStore, center: NoticeCenter = SystemNoticeCenter()) async {
        if isOn, !plans(store.fixed, now: store.now(), discreet: false).isEmpty { _ = await center.ask() }
        await refresh(store, center: center)
    }
}
