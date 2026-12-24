import Foundation

/// Eine Zeile der Einkaufsliste: ein Schritt mit Preis aus einem Raum.
struct ShoppingEntry: Identifiable {
    let room: SavedRoom
    let index: Int
    let change: InteriorProposal.Change
    var id: String { "\(room.id.uuidString)-\(index)" }
}

/// Einkaufsliste über alle Räume: alles, was etwas kostet.
enum ShoppingList {
    /// Noch zu kaufen: nicht als gekauft markiert und nicht erledigt.
    static func open(_ rooms: [SavedRoom]) -> [ShoppingEntry] {
        entries(rooms) { room, index, change in !change.isBought && !room.done.contains(index) }
    }

    static func bought(_ rooms: [SavedRoom]) -> [ShoppingEntry] {
        entries(rooms) { _, _, change in change.isBought }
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
            lines.append("• \(entry.change.title) (\(entry.change.priceText))" + (note.isEmpty ? "" : " – \(note)"))
        }
        return lines.joined(separator: "\n")
    }

    /// Geschätzte Summe der Zeilen.
    static func estimate(_ entries: [ShoppingEntry]) -> String {
        InteriorProposal.rangeText(entries.reduce(0) { $0 + $1.change.low }, entries.reduce(0) { $0 + $1.change.high })
    }
}
