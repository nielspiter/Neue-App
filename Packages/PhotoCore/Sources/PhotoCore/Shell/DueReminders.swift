import Foundation
import UserNotifications

/// Eine Frist der App (z. B. Fahrtenbuch nachtragen, Antwort auf einen Brief). Bleibt nur auf dem Gerät.
public struct DueItem: Equatable, Sendable {
    /// Feste Kennung der Frist in der App.
    public let id: String
    public let date: Date
    /// Kurzer Text in der Mitteilung, z. B. „Fahrt vom 3.12. nachtragen".
    public let text: String

    public init(id: String, date: Date, text: String) {
        self.id = id
        self.date = date
        self.text = text
    }
}

/// Fristen-Erinnerungen: sammelt alle Fristen, an die am selben Tag erinnert wird, in EINER Mitteilung.
/// Lokal geplant (kein Server). Jeder Aufruf ersetzt die vorige Planung derselben `group`.
public enum DueReminders {
    /// Ein geplanter Erinnerungstag mit seinen Fristen.
    public struct Batch: Equatable, Sendable {
        public let id: String
        public let date: Date
        public let items: [DueItem]
    }

    /// iOS hält höchstens 64 geplante Mitteilungen je App; ein Teil bleibt für andere Erinnerungen frei.
    public static let maxBatches = 40

    /// Plant ohne iOS: an welchem Tag (`leadDays` vor der Frist, zur Stunde `hour`) welche Fristen erinnert werden.
    /// Vergangene Erinnerungen fallen weg; liegt der Erinnerungstag schon zurück, die Frist aber noch vor uns,
    /// wird heute zur nächsten vollen Stunde erinnert.
    public static func plan(_ items: [DueItem], group: String, leadDays: Int = 1, hour: Int = 9,
                            now: Date = Date(), calendar: Calendar = .current) -> [Batch] {
        var byDay: [Date: [DueItem]] = [:]
        for item in items where item.date > now {
            guard let day = calendar.date(byAdding: .day, value: -max(leadDays, 0), to: item.date),
                  var remind = calendar.date(bySettingHour: min(max(hour, 0), 23), minute: 0, second: 0, of: day) else { continue }
            if remind <= now {
                guard let nextHour = calendar.nextDate(after: now, matching: DateComponents(minute: 0), matchingPolicy: .nextTime),
                      nextHour < item.date else { continue }
                remind = nextHour
            }
            byDay[remind, default: []].append(item)
        }
        return byDay.keys.sorted().prefix(maxBatches).map { date in
            let items = byDay[date]!.sorted { ($0.date, $0.id) < ($1.date, $1.id) }
            return Batch(id: "\(group).due.\(Int(date.timeIntervalSince1970))", date: date, items: items)
        }
    }

    /// Mitteilungstext für einen Tag: eine Frist wörtlich, mehrere als Zahl plus die ersten Texte.
    public static func body(for batch: Batch) -> String {
        if batch.items.count == 1 { return batch.items[0].text }
        let shown = batch.items.prefix(3).map(\.text).joined(separator: " · ")
        let more = batch.items.count > 3 ? " …" : ""
        return L("due.many", batch.items.count) + ": " + shown + more
    }

    /// Ersetzt alle geplanten Fristen-Erinnerungen dieser `group`. Fragt nicht nach Erlaubnis (das macht die App
    /// im passenden Moment mit `Reminders.requestPermission()`); ohne Erlaubnis zeigt iOS einfach nichts.
    @discardableResult
    public static func schedule(_ items: [DueItem], group: String, title: String, leadDays: Int = 1, hour: Int = 9) async -> [Batch] {
        await cancelAll(group: group)
        let batches = plan(items, group: group, leadDays: leadDays, hour: hour)
        let center = UNUserNotificationCenter.current()
        for batch in batches {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body(for: batch)
            content.sound = .default
            content.threadIdentifier = "\(group).due"
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: batch.date)
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: batch.id, content: content, trigger: trigger))
        }
        return batches
    }

    /// Entfernt alle noch geplanten Fristen-Erinnerungen dieser `group`.
    public static func cancelAll(group: String) async {
        let center = UNUserNotificationCenter.current()
        let prefix = "\(group).due."
        let ids = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }
}
