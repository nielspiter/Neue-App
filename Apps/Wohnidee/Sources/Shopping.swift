import Foundation

/// Eine Zeile der Einkaufsliste: ein Schritt mit Preis aus einem Raum.
struct ShoppingEntry: Identifiable {
    let room: SavedRoom
    let index: Int
    let change: InteriorProposal.Change
    var id: String { "\(room.id.uuidString)-\(index)" }
}

extension ShoppingEntry {
    /// Maß oder Menge: erst die eigene Notiz, sonst die Beschreibung des Schritts.
    var size: String {
        let own = change.note ?? ""
        return own.isEmpty ? change.detail : own
    }
}

/// Was zusammen gekauft wird, steht zusammen, egal für welchen Raum.
enum ShoppingGroup: String, CaseIterable, Identifiable {
    case paint, furniture, textile, light, plants, other
    var id: String { rawValue }
    var title: String { T("shop.group.\(rawValue)") }

    init(kind: String) {
        switch kind {
        case "paint", "floor": self = .paint
        case "furniture": self = .furniture
        case "textile": self = .textile
        case "light": self = .light
        case "plants", "outdoor": self = .plants
        default: self = .other
        }
    }

    var symbol: String {
        switch self {
        case .paint: return "paintbrush.fill"
        case .furniture: return "sofa.fill"
        case .textile: return "curtains.closed"
        case .light: return "lamp.floor.fill"
        case .plants: return "leaf.fill"
        case .other: return "shippingbox.fill"
        }
    }
}

struct ShoppingPart: Identifiable {
    let group: ShoppingGroup
    let entries: [ShoppingEntry]
    var id: String { group.rawValue }
}

/// Einkaufsliste über alle Räume: alles, was etwas kostet.
enum ShoppingList {
    /// Noch zu kaufen: nicht als gekauft markiert und nicht erledigt.
    static func open(_ rooms: [SavedRoom]) -> [ShoppingEntry] {
        entries(rooms) { room, index, change in change.stand(isDone: room.done.contains(index)) == .offen }
    }

    static func bought(_ rooms: [SavedRoom]) -> [ShoppingEntry] {
        entries(rooms) { _, _, change in change.isBought }
    }

    /// Nach Art der Anschaffung geordnet, ohne leere Gruppen.
    static func grouped(_ entries: [ShoppingEntry]) -> [ShoppingPart] {
        ShoppingGroup.allCases.compactMap { group in
            let mine = entries.filter { ShoppingGroup(kind: $0.change.kind) == group }
            return mine.isEmpty ? nil : ShoppingPart(group: group, entries: mine)
        }
    }

    private static func entries(_ rooms: [SavedRoom], where include: (SavedRoom, Int, InteriorProposal.Change) -> Bool) -> [ShoppingEntry] {
        rooms.flatMap { room -> [ShoppingEntry] in
            let changes = room.proposal?.changes ?? []
            return changes.enumerated().compactMap { index, change in
                change.isPurchase && include(room, index, change) ? ShoppingEntry(room: room, index: index, change: change) : nil
            }
        }
    }

    /// Liste als Text zum Teilen, nach Räumen geordnet.
    static func text(_ entries: [ShoppingEntry]) -> String {
        var lines: [String] = []
        var lastRoom: UUID?
        for entry in entries {
            if entry.room.id != lastRoom {
                if lastRoom != nil { lines.append("") }
                lines.append(entry.room.name)
                lastRoom = entry.room.id
            }
            let note = entry.change.note ?? ""
            let price = entry.change.paid.map { T("step.paid.v", $0.euro) } ?? entry.change.estimateText
            lines.append("• \(entry.change.title) (\(price))" + (note.isEmpty ? "" : " – \(note)"))
        }
        let estimated = entries.filter { $0.change.paid == nil }
        if estimated.contains(where: { !$0.change.isUnpriced }) { lines += ["", T("shop.text.sum", estimate(estimated))] }
        if let openLine = unpricedLine(estimated) { lines.append(openLine) }
        return lines.joined(separator: "\n")
    }

    /// „Dazu ohne Preis: 1“, damit die Summe nicht vollständig wirkt; `nil`, wenn alle Preise da sind.
    static func unpricedLine(_ entries: [ShoppingEntry]) -> String? {
        let count = entries.filter(\.change.isUnpriced).count
        return count > 0 && count < entries.count ? T("shop.unpriced", count) : nil
    }

    /// Geschätzte Summe der Zeilen.
    static func estimate(_ entries: [ShoppingEntry]) -> String {
        if !entries.isEmpty, entries.allSatisfy(\.change.isUnpriced) { return T("price.open") }
        return sum(entries)
    }

    private static func sum(_ entries: [ShoppingEntry]) -> String {
        InteriorProposal.rangeText(entries.reduce(0) { $0 + $1.change.low }, entries.reduce(0) { $0 + $1.change.high })
    }
}
