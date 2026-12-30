import Foundation
import Observation

/// Blättern durch Einträge. Die Liste ist die vom Öffnen, und die offene Sache hängt an ihrer Kennung, nie an einer Stelle:
/// Ändert sich ihr Wert, ordnet sich die Liste dahinter neu, das Blatt bleibt bei derselben Sache.
struct ItemWalk {
    let items: [Item]
    private(set) var currentID: UUID

    init(items: [Item], start: Item) {
        self.items = items.contains { !$0.isGone && $0.id == start.id } ? items : [start]
        currentID = start.id
    }

    var current: Item? { items.first { !$0.isGone && $0.id == currentID } }
    /// Platz in der Liste vom Öffnen, ab 1.
    var position: Int { (items.firstIndex { !$0.isGone && $0.id == currentID } ?? 0) + 1 }

    func canStep(_ delta: Int) -> Bool { target(delta) != nil }

    mutating func step(_ delta: Int) {
        if let next = target(delta) { currentID = next.id }
    }

    /// Nächste Sache, die es noch gibt.
    private func target(_ delta: Int) -> Item? {
        var next = position - 1 + delta
        while items.indices.contains(next), items[next].isGone { next += delta }
        return items.indices.contains(next) ? items[next] : nil
    }
}

/// Stand einer Sache samt ihrem Raum: Auch das Umräumen ist eine Änderung, die in die Sicherung gehört.
struct ItemState: Equatable {
    let record: BackupFile.ItemRecord
    let room: UUID?

    init(_ item: Item) {
        record = BackupFile.ItemRecord(item)
        room = item.room?.id
    }
}

/// Frühere Einträge unter „Marke und Modell“, die häufigsten zuerst.
enum BrandSuggestions {
    static func make(typed: String, brands: [String], limit: Int = 3) -> [String] {
        let wanted = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        var names: [String: String] = [:]
        var counts: [String: Int] = [:]
        for brand in brands {
            let name = brand.trimmingCharacters(in: .whitespacesAndNewlines)
            let key = name.lowercased()
            guard !key.isEmpty, key != wanted.lowercased() else { continue }
            if names[key] == nil { names[key] = name }
            counts[key, default: 0] += 1
        }
        let fitting: [String] = counts.keys.filter { wanted.isEmpty || $0.contains(wanted.lowercased()) }
        let sorted: [String] = fitting.sorted { left, right in
            let a = counts[left, default: 0]
            let b = counts[right, default: 0]
            return a != b ? a > b : left < right
        }
        return sorted.prefix(limit).compactMap { names[$0] }
    }
}

/// Die zwei Betragsfelder, während getippt wird. In die Sache kommt ein Betrag erst mit `commit`, also wenn die Eingabe fertig ist.
/// Ein eigenes Objekt, damit der letzte Stand auch beim Schließen des Blatts sicher noch da ist.
@Observable
final class AmountDraft {
    var own = ""
    var price = ""

    func fill(from item: Item) {
        own = AmountEntry.text(item.ownNewValue)
        price = AmountEntry.text(item.unitPrice)
    }

    func commit(to item: Item) {
        let newOwn = AmountEntry.finish(own, old: item.ownNewValue)
        if newOwn != item.ownNewValue { item.ownNewValue = newOwn }
        let newPrice = AmountEntry.finish(price, old: item.unitPrice)
        // Von Hand geändert: Der Preis stammt nicht mehr vom Beleg.
        if newPrice != item.unitPrice { item.setOwnPrice(newPrice) }
        fill(from: item)
    }
}
