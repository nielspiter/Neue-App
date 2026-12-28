import Foundation

/// Die drei Düngergaben im Pflegekalender.
enum FeedSlot: String, CaseIterable, Identifiable {
    case spring = "feed_spring", summer = "feed_summer", autumn = "feed_autumn"
    var id: String { rawValue }
}

/// Grenzen für Stickstoff (N). Quellen und wie sie gelesen wurden: APP.md, „Quellen der Düngermengen“.
enum Nitrogen {
    /// Solange der Gehalt der Packung nicht eingestellt ist, rechnet die App vorsichtig mit einem hohen Gehalt.
    static let assumedPercent: Double = 28
    static let percentRange: ClosedRange<Double> = 3...46
    /// Weniger lässt sich kaum gleichmäßig streuen.
    static let smallestGrams: Double = 5
    /// So lange nach einer Düngung keine neue.
    static let pauseDays = 42

    /// Höchstens je Gabe in g N/m²: schnell wirkend 5, organisch 10.
    static func perDose(organic: Bool) -> Double { organic ? 10 : 5 }
    /// Höchstens im Jahr in g N/m²: 20, im Schatten 10.
    static func perYear(_ use: LawnUse, sun: Sun = .sunny) -> Double { use == .shade || sun == .shady ? 10 : 20 }
    /// Vorgabe je Gabe: 5, im Schatten ein Drittel der Jahresgrenze.
    static func standard(_ limit: Double) -> Double { min(5, limit / 3) }

    static func grams(_ nitrogen: Double, percent: Double) -> Double { (max(nitrogen, 0) / percent * 100 + 1e-9).rounded(.down) }
}

/// Was auf der eigenen Packung steht, je Gabe, denn Frühjahrs- und Herbstdünger unterscheiden sich.
struct FeedPack: Equatable {
    /// Stickstoff in Prozent, die erste Zahl auf der Packung („20-5-8“); `nil` = noch nicht eingestellt.
    var percent: Double?
    var isOrganic = false
    /// Eigener Wert je m² in Gramm; gilt nur bis zur Grenze.
    var grams: Double?
}

/// Merkt die Angaben zur Packung auf dem iPhone.
enum FeedPacks {
    static let key = "rasen.feedPacks"

    static var all: [String: Double] { UserDefaults.standard.dictionary(forKey: key) as? [String: Double] ?? [:] }

    static func pack(_ slot: FeedSlot) -> FeedPack { pack(slot, in: all) }

    static func pack(_ slot: FeedSlot, in values: [String: Double]) -> FeedPack {
        let percent = values[slot.rawValue + ".n"].map { min(max($0, Nitrogen.percentRange.lowerBound), Nitrogen.percentRange.upperBound) }
        return FeedPack(percent: percent, isOrganic: (values[slot.rawValue + ".organic"] ?? 0) > 0, grams: values[slot.rawValue + ".g"])
    }

    static var packs: [FeedSlot: FeedPack] { Dictionary(uniqueKeysWithValues: FeedSlot.allCases.map { ($0, pack($0)) }) }

    static func save(_ pack: FeedPack, for slot: FeedSlot) {
        var values = all
        values[slot.rawValue + ".n"] = pack.percent
        values[slot.rawValue + ".organic"] = pack.isOrganic ? 1 : nil
        values[slot.rawValue + ".g"] = pack.grams
        UserDefaults.standard.set(values, forKey: key)
    }

    /// Aus einer Sicherung: Vorhandenes bleibt.
    static func restore(_ values: [String: Double]) {
        UserDefaults.standard.set(all.merging(values) { own, _ in own }, forKey: key)
    }

    static func reset() { UserDefaults.standard.removeObject(forKey: key) }
}

/// Eine gerechnete Gabe.
struct FeedDose: Equatable {
    let slot: FeedSlot
    let percent: Double
    /// Der Gehalt ist angenommen, nicht eingestellt.
    let isAssumed: Bool
    let isOrganic: Bool
    /// Dünger je m²; 0 = die Jahresgrenze ist erreicht.
    let grams: Double
    let maxGrams: Double

    /// Reiner Stickstoff je m².
    var nitrogen: Double { grams * percent / 100 }
}

/// Teilt den Stickstoff eines Jahres auf die Gaben auf. Zusammen mit allem, was schon gedüngt ist, nie über der Jahresgrenze.
struct FeedYear: Equatable {
    let limit: Double
    /// Stickstoff aus Düngungen neben dem Kalender (je 5 g N/m² angenommen).
    let extra: Double
    let doses: [FeedDose]

    var total: Double { extra + doses.map(\.nitrogen).reduce(0, +) }
    func dose(_ slot: FeedSlot) -> FeedDose? { doses.first { $0.slot == slot } }

    /// - Parameters:
    ///   - done: schon erledigte Gaben; sie zählen zuerst.
    ///   - extras: Zahl der weiteren Düngungen in diesem Jahr laut Tagebuch.
    static func make(limit: Double, packs: [FeedSlot: FeedPack], done: Set<FeedSlot> = [], extras: Int = 0) -> FeedYear {
        let extra = Double(max(extras, 0)) * 5
        var left = max(limit - extra, 0)
        let order = FeedSlot.allCases.filter(done.contains) + FeedSlot.allCases.filter { !done.contains($0) }
        let doses = order.map { slot -> FeedDose in
            let pack = packs[slot] ?? FeedPack()
            let percent = pack.percent ?? Nitrogen.assumedPercent
            let top = Nitrogen.grams(min(Nitrogen.perDose(organic: pack.isOrganic), left), percent: percent)
            let wanted = pack.grams ?? Nitrogen.grams(Nitrogen.standard(limit), percent: percent)
            let grams = top < Nitrogen.smallestGrams ? 0 : min(max(wanted.rounded(.down), Nitrogen.smallestGrams), top)
            left = max(left - grams * percent / 100, 0)
            return FeedDose(slot: slot, percent: percent, isAssumed: pack.percent == nil, isOrganic: pack.isOrganic,
                            grams: grams, maxGrams: top < Nitrogen.smallestGrams ? 0 : top)
        }
        return FeedYear(limit: limit, extra: extra, doses: doses)
    }
}

/// Warum gerade nicht gedüngt wird.
enum FeedBlock: Equatable {
    /// Der Rasen ist trocken; Dünger würde ihn verbrennen.
    case dry
    case recent(last: Date, until: Date)
    /// Für dieses Jahr ist genug Stickstoff gegeben.
    case yearLimit

    var text: String {
        switch self {
        case .dry: return T("feed.block.dry")
        case .recent(let last, let until): return T("feed.block.recent", last.shortDay, until.shortDay)
        case .yearLimit: return T("feed.block.year")
        }
    }

    static func recent(_ dates: [Date], now: Date, calendar: Calendar = .current) -> FeedBlock? {
        guard let last = dates.filter({ $0 <= now }).max(),
              let until = calendar.date(byAdding: .day, value: Nitrogen.pauseDays, to: last), until > now else { return nil }
        return .recent(last: last, until: until)
    }
}
