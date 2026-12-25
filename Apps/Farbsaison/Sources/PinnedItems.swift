import Foundation

/// Ein gemerktes Teil an seiner Farbe: Lage des Streifens in `railOrder` und das frisch gerechnete Urteil.
struct PinnedItem: Identifiable {
    let item: CheckedItem
    let verdict: ColorVerdict
    let strip: Int
    var id: ObjectIdentifier { ObjectIdentifier(item) }
}

/// Welche Teile an welchem Streifen hängen (getestet). `items` ist nach Datum sortiert, neueste zuerst.
enum PinnedItems {
    /// Alle Teile, deren Farbe in die Palette passt.
    static func fitting(_ items: [CheckedItem], type: SeasonType) -> [PinnedItem] {
        pins(items, type: type).filter { $0.verdict.stage == .near }
    }

    /// Je Palettenfarbe das neueste Teil, das passt oder knapp daneben liegt.
    static func newestPerColor(_ items: [CheckedItem], type: SeasonType) -> [PinnedItem] {
        var taken = Set<Int>()
        return pins(items, type: type).filter { pin in
            guard pin.verdict.stage != .far, pin.verdict.avoid == nil else { return false }
            return taken.insert(pin.strip).inserted
        }
    }

    /// Für die Seite „Typ“: das neueste passende Teil und, wenn vorhanden, das neueste aus der anderen Hälfte der Leiste.
    /// So liegt jedes Foto unter seinem eigenen Streifen. Von links nach rechts sortiert.
    static func pair(_ items: [CheckedItem], type: SeasonType) -> [PinnedItem] {
        let all = fitting(items, type: type)
        guard let first = all.first else { return [] }
        let half = type.palette.count / 2
        let second = all.first { ($0.strip < half) != (first.strip < half) }
        return [first, second].compactMap { $0 }.sorted { $0.strip < $1.strip }
    }

    /// Die vier Hauptfarben der Seite „Typ“, zwei je Hälfte der Leiste: zuerst Farben, an denen ein Foto liegt, dann die
    /// kennzeichnenden Farben des Typs, die kräftigste zuerst. Zwei je Hälfte, damit jedes Foto unter seinem Streifen bleibt.
    static func mainStrips(_ type: SeasonType, pinned: [Int]) -> [Int] {
        let order = type.railOrder
        let lead = type.leadColors
        let ranked = order.indices.sorted { first, second in
            let a = lead.contains(order[first]), b = lead.contains(order[second])
            return a == b ? ColorMath.lab(order[first].hex).chroma > ColorMath.lab(order[second].hex).chroma : a
        }
        let wishes = pinned + ranked.filter { !pinned.contains($0) }
        let half = order.count / 2
        let left = wishes.filter { $0 < half }.prefix(2)
        let right = wishes.filter { $0 >= half }.prefix(2)
        return (left + right).sorted()
    }

    /// Das neueste Teil, das nah an einer Meide-Farbe liegt, mit der Lage dieser Farbe.
    static func nearAvoided(_ items: [CheckedItem], type: SeasonType) -> (item: CheckedItem, color: NamedColor, index: Int)? {
        for item in items {
            guard let avoid = ColorVerdict(item.color, for: type).avoid, let index = type.avoid.firstIndex(of: avoid) else { continue }
            return (item: item, color: avoid, index: index)
        }
        return nil
    }

    private static func pins(_ items: [CheckedItem], type: SeasonType) -> [PinnedItem] {
        let order = type.railOrder
        return items.compactMap { item in
            let verdict = ColorVerdict(item.color, for: type)
            guard let strip = order.firstIndex(of: verdict.nearest) else { return nil }
            return PinnedItem(item: item, verdict: verdict, strip: strip)
        }
    }
}
