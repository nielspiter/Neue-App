import Foundation
import Observation
import UserNotifications
import PhotoCore

/// Suche und Filter über alle Einträge, wie in guten Inventar-Apps: Name, Marke, Seriennummer, Notiz, Warengruppe, Raum.
enum ItemFilter: String, CaseIterable, Identifiable {
    case all, check, noReceipt, valuables, noValue, warranty

    var id: String { rawValue }
    var title: String { T("filter.\(rawValue)") }

    func matches(_ item: Item, now: Date = .now) -> Bool {
        switch self {
        case .all: return true
        case .check: return item.needsCheck
        case .noReceipt: return !item.hasReceipt
        case .valuables: return item.isValuable
        case .noValue: return item.valueSource == .none
        case .warranty: return (item.warrantyUntil ?? .distantPast) >= Calendar.current.startOfDay(for: now)
        }
    }
}

enum ItemSearch {
    /// Treffer, teuerste zuerst. Leere Suche mit Filter "alle" liefert alles.
    static func results(_ items: [Item], query: String, filter: ItemFilter, now: Date = .now) -> [Item] {
        let words = query.split(separator: " ").map(String.init).filter { !$0.isEmpty }
        return items
            .filter { filter.matches($0, now: now) }
            .filter { item in
                let haystack = [item.name, item.brandModel, item.serial, item.note, item.category.title, item.room?.name ?? ""]
                    .joined(separator: " ")
                return words.allSatisfy { haystack.localizedCaseInsensitiveContains($0) }
            }
            .sorted { $0.totalRange.high > $1.totalRange.high }
    }
}

/// Erinnerung vor Ende der Garantie, nur als Mitteilung auf dem iPhone.
enum WarrantyReminder {
    static let leadDays = 30

    static func id(_ itemID: UUID) -> String { prefix + itemID.uuidString }

    /// Welche Sache zu einer angetippten Mitteilung gehört; nil bei allen anderen Mitteilungen.
    static func itemID(from identifier: String) -> UUID? {
        guard identifier.hasPrefix(prefix) else { return nil }
        return UUID(uuidString: String(identifier.dropFirst(prefix.count)))
    }

    /// 30 Tage vor Ende, 18 Uhr; nil, wenn das schon vorbei ist.
    static func remindDate(until: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard let day = calendar.date(byAdding: .day, value: -leadDays, to: calendar.startOfDay(for: until)),
              let at = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day), at > now else { return nil }
        return at
    }

    /// Garantien, die in den nächsten `days` Tagen enden, früheste zuerst.
    static func endingSoon(_ items: [Item], within days: Int = 60, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Item] {
        let start = calendar.startOfDay(for: now)
        guard let end = calendar.date(byAdding: .day, value: days, to: start) else { return [] }
        return items
            .filter { item in item.warrantyUntil.map { $0 >= start && $0 <= end } ?? false }
            .sorted { ($0.warrantyUntil ?? .distantFuture) < ($1.warrantyUntil ?? .distantFuture) }
    }

    /// iOS merkt sich höchstens 64 Mitteilungen je App; die nächsten 40 reichen und werden bei jedem Öffnen aufgefüllt.
    static let maxPending = 40
    static let prefix = "habgut.warranty."

    struct Plan: Equatable {
        var id: String
        var name: String
        var until: Date
        var at: Date
    }

    /// Welche Erinnerungen vorgemerkt gehören: nur künftige, die nächsten zuerst.
    static func plans(_ items: [Item], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Plan] {
        let all = items.compactMap { item -> Plan? in
            guard !item.warrantyReminderOff, let until = item.warrantyUntil, let at = remindDate(until: until, now: now, calendar: calendar) else { return nil }
            return Plan(id: id(item.id), name: item.displayName, until: until, at: at)
        }
        return Array(all.sorted { $0.at < $1.at }.prefix(maxPending))
    }

    /// Gleicht die vorgemerkten Erinnerungen mit der Liste ab: Gelöschtes verschwindet, Geändertes wird neu geplant.
    @MainActor
    static func refresh(_ items: [Item]) async {
        let wanted = plans(items)
        await cancelAll()
        guard !wanted.isEmpty, await Reminders.isAuthorized() else { return }
        for plan in wanted {
            await Reminders.scheduleOnce(id: plan.id, at: plan.at, title: T("warranty.reminder.title"),
                                         body: T("warranty.reminder.body", plan.name, plan.until.longText))
        }
    }

    static func cancelAll() async {
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier)
        Reminders.cancel(pending.filter { $0.hasPrefix(prefix) })
    }
}

/// Merkt sich die angetippte Garantie-Erinnerung, damit die App die Sache öffnet.
@MainActor
@Observable
final class ReminderTap: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderTap()

    var itemID: UUID?

    /// Auch bei offener App zeigen: Ohne das verschluckt iOS die Erinnerung.
    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                            withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                            withCompletionHandler completionHandler: @escaping () -> Void) {
        let identifier = response.notification.request.identifier
        Task { @MainActor in
            if let id = WarrantyReminder.itemID(from: identifier) { self.itemID = id }
        }
        completionHandler()
    }
}

/// Summen je Warengruppe, größte zuerst; share ist der Anteil an der oberen Grenze der ganzen Liste.
enum CategoryBreakdown {
    struct Group: Equatable {
        var category: ItemCategory
        var range: ValueRange
        var share: Double
    }

    static func make(_ items: [Item]) -> [Group] {
        let total = Totals(items: items).all.high
        guard total > 0 else { return [] }
        return Dictionary(grouping: items, by: \.category)
            .map { category, list in
                let range = Totals(items: list).all
                return Group(category: category, range: range, share: range.high / total)
            }
            .filter { !$0.range.isZero }
            .sorted { $0.range.high > $1.range.high }
    }
}
