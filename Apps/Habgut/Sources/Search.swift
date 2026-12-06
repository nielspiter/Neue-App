import Foundation
import PhotoCore

/// Suche und Filter über alle Einträge, wie in guten Inventar-Apps: Name, Marke, Seriennummer, Notiz, Warengruppe, Raum.
enum ItemFilter: String, CaseIterable, Identifiable {
    case all, noReceipt, valuables, noValue, warranty, unsure

    /// Fälle für das Filter-Menü. „Unsicher geschätzt“ (Paket HG-0005) erscheint nur mit dem Schalter der neuen Oberfläche.
    static func menuCases(newSurface: Bool = NewSurface.isOn) -> [ItemFilter] {
        allCases.filter { $0 != .unsure || newSurface }
    }

    var id: String { rawValue }
    var title: String { T("filter.\(rawValue)") }

    var symbol: String {
        switch self {
        case .all: return "line.3.horizontal.decrease.circle"
        case .noReceipt: return "doc.badge.plus"
        case .valuables: return "diamond"
        case .noValue: return "questionmark.circle"
        case .warranty: return "checkmark.seal"
        case .unsure: return "questionmark.diamond"
        }
    }

    func matches(_ item: Item, now: Date = .now) -> Bool {
        switch self {
        case .all: return true
        case .noReceipt: return !item.hasReceipt
        case .valuables: return item.isValuable
        case .noValue: return item.valueSource == .none
        case .warranty: return (item.warrantyUntil ?? .distantPast) >= Calendar.current.startOfDay(for: now)
        case .unsure: return item.isUnsureEstimate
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

    /// Suche auf der Raum-Seite (Paket HG-0004): nur über die Einträge dieses Raums, ohne Filter.
    static func results(in room: Room, query: String, now: Date = .now) -> [Item] {
        results(room.items, query: query, filter: .all, now: now)
    }
}

/// Erinnerung vor Ende der Garantie, nur als Mitteilung auf dem iPhone.
enum WarrantyReminder {
    static let leadDays = 30

    static func id(_ itemID: UUID) -> String { "habgut.warranty.\(itemID.uuidString)" }

    /// 30 Tage vor Ende, 18 Uhr; nil, wenn das schon vorbei ist.
    static func remindDate(until: Date, now: Date = .now, calendar: Calendar = .current) -> Date? {
        guard let day = calendar.date(byAdding: .day, value: -leadDays, to: calendar.startOfDay(for: until)),
              let at = calendar.date(bySettingHour: 18, minute: 0, second: 0, of: day), at > now else { return nil }
        return at
    }

    /// Garantien, die in den nächsten `days` Tagen enden, früheste zuerst.
    static func endingSoon(_ items: [Item], within days: Int = 60, now: Date = .now, calendar: Calendar = .current) -> [Item] {
        let start = calendar.startOfDay(for: now)
        guard let end = calendar.date(byAdding: .day, value: days, to: start) else { return [] }
        return items
            .filter { item in item.warrantyUntil.map { $0 >= start && $0 <= end } ?? false }
            .sorted { ($0.warrantyUntil ?? .distantFuture) < ($1.warrantyUntil ?? .distantFuture) }
    }

    @MainActor
    static func update(itemID: UUID, name: String, until: Date?) async {
        Reminders.cancel([id(itemID)])
        guard let until, let at = remindDate(until: until), await Reminders.isAuthorized() else { return }
        let label = name.isEmpty ? T("item.unnamed") : name
        await Reminders.scheduleOnce(id: id(itemID), at: at, title: T("warranty.reminder.title"),
                                     body: T("warranty.reminder.body", label, until.formatted(date: .long, time: .omitted)))
    }

    static func cancel(_ itemID: UUID) { Reminders.cancel([id(itemID)]) }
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
