import Foundation
import UserNotifications
import PhotoCore

/// Erinnerung ans erneute Prüfen als iPhone-Mitteilung. Wird nur auf dem Gerät geplant, kein Server.
/// Aus, bis man sie im Profil einschaltet.
enum RecheckReminder {
    static let enabledKey = "spurenfrei.recheckReminder"
    static let idPrefix = "spurenfrei.recheck."
    /// iOS erlaubt höchstens 64 geplante Mitteilungen je App; wir bleiben weit darunter.
    static let maxPlanned = 20
    static let hour = 10

    static var isEnabled: Bool { UserDefaults.standard.bool(forKey: enabledKey) }

    struct Plan: Equatable, Sendable {
        let id: String
        let title: String
        let body: String
        let date: Date
    }

    /// Welche Mitteilungen geplant werden: je Produkt die neueste Prüfung, fällig nach `recheckDays`,
    /// nur in der Zukunft, die nächsten zuerst. Schon fällige Produkte bekommen eine Mitteilung morgen.
    static func plans(for checks: [Check], now: Date = .now, calendar: Calendar = .current) -> [Plan] {
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        let items: [(Check, Date)] = ShelfInsights.latestPerProduct(checks).map { check in
            let due = calendar.date(byAdding: .day, value: ShelfInsights.recheckDays, to: check.date) ?? check.date
            return (check, max(due, tomorrow))
        }
        // Alles, was schon fällig ist, in einer Sammel-Mitteilung statt vieler einzelner.
        let overdue = items.filter { calendar.isDate($0.1, inSameDayAs: tomorrow) }
        var out: [Plan] = []
        if overdue.count > 1 {
            out.append(Plan(id: idPrefix + "overdue", title: T("reminder.title"),
                            body: T("reminder.body.many", overdue.count), date: at(hour, on: tomorrow, calendar)))
        }
        let singles = overdue.count > 1 ? items.filter { !calendar.isDate($0.1, inSameDayAs: tomorrow) } : items
        for (check, date) in singles.sorted(by: { $0.1 < $1.1 }) {
            out.append(Plan(id: idPrefix + check.productKey, title: T("reminder.title"),
                            body: T("reminder.body.one", check.productName), date: at(hour, on: date, calendar)))
        }
        return Array(out.prefix(maxPlanned))
    }

    private static func at(_ hour: Int, on date: Date, _ calendar: Calendar) -> Date {
        calendar.date(bySettingHour: hour, minute: 0, second: 0, of: date) ?? date
    }

    /// Fragt nach der Erlaubnis. Gibt zurück, ob Mitteilungen erlaubt sind.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Plant alle Mitteilungen neu (oder entfernt sie nur, wenn ausgeschaltet).
    @MainActor
    static func reschedule(checks: [Check]) {
        let planned = isEnabled ? plans(for: checks) : []
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            let old = pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) }
            center.removePendingNotificationRequests(withIdentifiers: old)
            for plan in planned {
                let content = UNMutableNotificationContent()
                content.title = plan.title
                content.body = plan.body
                content.sound = .default
                let parts = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: plan.date)
                let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
                center.add(UNNotificationRequest(identifier: plan.id, content: content, trigger: trigger))
            }
        }
    }

    static func removeAll() {
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            center.removePendingNotificationRequests(withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) })
        }
    }
}
