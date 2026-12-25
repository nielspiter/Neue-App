import Foundation

/// Was die Ordnerseiten von einer Karte wissen müssen.
struct BinderEntry: Equatable {
    var id: UUID
    var game: String
    var set: String
    /// Wie gedruckt, z. B. „112/180“.
    var number: String
}

/// Eine Tasche auf der Ordnerseite.
enum BinderPocket: Equatable {
    case card(UUID)
    /// Diese Nummer des Sets fehlt noch.
    case missing(String)
    case free
}

/// Eine Ordnerseite mit neun Taschen.
struct BinderSheet: Identifiable, Equatable {
    var id: String
    var game: String
    var set: String
    var pockets: [BinderPocket]
    /// Verschiedene Nummern des Sets, die da sind, und die gedruckte Set-Größe (`nil` = nicht bekannt).
    var owned: Int
    var total: Int?
    /// Seite im Set, ab 1 gezählt; `nil`, wenn die Karten keine Nummer haben.
    var page: Int?

    /// „Seite 13 von 20“: 180 Nummern brauchen 20 Seiten zu neun Taschen. Ohne gedruckte Set-Größe unbekannt.
    var pageInSet: (page: Int, count: Int)? {
        guard let page, let total, total > 0 else { return nil }
        let count = (total + BinderPages.perPage - 1) / BinderPages.perPage
        return page <= count ? (page, count) : nil
    }
}

/// Sammelseiten wie im echten Ordner: Jedes Set steckt nach Nummern, fehlende Nummern bleiben als leere Tasche mit Nummer
/// sichtbar. Gezeigt werden nur Seiten, auf denen mindestens eine Karte steckt.
enum BinderPages {
    static let perPage = 9

    struct Printed: Equatable {
        var value: Int
        var total: Int?
        /// Stellen wie gedruckt, damit „025“ auch „026“ neben sich hat.
        var width: Int
    }

    /// „112/180“ → 112 von 180. Nummern mit Buchstaben („LOB-EN005“, „TG12/TG30“) haben keine feste Lücke daneben.
    static func printed(_ number: String) -> Printed? {
        let text = number.trimmingCharacters(in: CharacterSet.whitespaces.union(CharacterSet(charactersIn: "#")))
        let parts = text.split(separator: "/", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
        guard parts.count <= 2, let first = parts.first, !first.isEmpty, first.count <= 4,
              first.allSatisfy(\.isNumber), let value = Int(first), value > 0 else { return nil }
        guard parts.count == 2 else { return Printed(value: value, total: nil, width: first.count) }
        guard let total = Int(parts[1]), total > 0, total <= 2_000 else { return nil }
        return Printed(value: value, total: total, width: first.count)
    }

    static func sheets(_ entries: [BinderEntry]) -> [BinderSheet] {
        let groups = Dictionary(grouping: entries) { entry in
            entry.game + "|" + entry.set.trimmingCharacters(in: .whitespaces).lowercased()
        }
        let ordered = groups.sorted { ($1.value.count, $0.key) < ($0.value.count, $1.key) }
        return ordered.flatMap { sheets(key: $0.key, entries: $0.value) }
    }

    private static func sheets(key: String, entries: [BinderEntry]) -> [BinderSheet] {
        guard let first = entries.first else { return [] }
        let title = first.set.trimmingCharacters(in: .whitespaces)
        var byNumber: [Int: UUID] = [:]
        var rest: [UUID] = []
        var width = 1
        var totals: [Int: Int] = [:]
        for entry in entries {
            // Ohne Set sagt eine Nummer nichts über ihre Nachbarn.
            guard !title.isEmpty, let number = printed(entry.number), byNumber[number.value] == nil else {
                rest.append(entry.id)
                continue
            }
            byNumber[number.value] = entry.id
            width = max(width, number.width)
            if let total = number.total { totals[total, default: 0] += 1 }
        }
        let total = totals.max { ($0.value, $1.key) < ($1.value, $0.key) }?.key
        // Bis hierher gibt es die Nummern sicher: Set-Größe oder höchste eigene Nummer.
        let known = max(total ?? 0, byNumber.keys.max() ?? 0)
        let pages = Set(byNumber.keys.map { ($0 - 1) / perPage }).sorted()
        var result = pages.map { page -> BinderSheet in
            let pockets = (1...perPage).map { slot -> BinderPocket in
                let number = page * perPage + slot
                if let id = byNumber[number] { return .card(id) }
                return number <= known ? .missing(pad(number, width)) : .free
            }
            return BinderSheet(id: "\(key)#\(page)", game: first.game, set: title, pockets: pockets, owned: byNumber.count, total: total, page: page + 1)
        }
        for start in stride(from: 0, to: rest.count, by: perPage) {
            var pockets = rest[start..<min(start + perPage, rest.count)].map { BinderPocket.card($0) }
            pockets += Array(repeating: .free, count: perPage - pockets.count)
            result.append(BinderSheet(id: "\(key)#r\(start)", game: first.game, set: title, pockets: pockets, owned: byNumber.count, total: total))
        }
        return result
    }

    private static func pad(_ number: Int, _ width: Int) -> String {
        let text = String(number)
        return String(repeating: "0", count: max(width - text.count, 0)) + text
    }
}
