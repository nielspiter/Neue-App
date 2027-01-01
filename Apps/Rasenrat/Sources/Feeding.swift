import Foundation
import PhotoCore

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

    /// Antwort auf die Frage vor der ersten Menge: höchstens so viel Prozent, Art und Menge bleiben.
    static func answer(_ percent: Double, for slot: FeedSlot) {
        var pack = pack(slot)
        pack.percent = percent
        save(pack, for: slot)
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
    /// Dünger je m²; 0 = die Grenze für zwölf Monate ist erreicht.
    let grams: Double
    let maxGrams: Double
    /// Stickstoff in den zwölf Monaten bis zu dieser Gabe, diese mitgezählt.
    var yearTotal: Double = 0

    /// Reiner Stickstoff je m².
    var nitrogen: Double { grams * percent / 100 }
}

/// Eine Düngung, die stattgefunden hat.
struct FeedEvent: Equatable {
    let date: Date
    /// Stickstoff in g je m²; 0 = nicht bekannt.
    var nitrogen: Double = 0
    /// Ohne die App gedüngt (Tagebuch, Antwort auf die kurze Frage).
    var isOwn = false
    /// Gabe des Kalenders in diesem Rasenjahr; `nil` = neben dem Kalender oder aus einem früheren Jahr.
    var slot: FeedSlot?

    /// Eintrag im Tagebuch, aus dem sie stammt.
    var entryID: UUID?

    /// So viel zählt ein Haken mindestens: Wer düngt, folgt oft der Packung statt der App.
    static let least: Double = 5
    /// Geschätzt, wenn ohne die App gedüngt wurde und die Menge fehlt: eine übliche Gabe. Quelle: APP.md, „Quellen der Düngermengen“.
    static let unknown: Double = 7
    var isEstimated: Bool { isOwn && nitrogen <= 0 }
    /// Eine eingetragene Menge gilt genau.
    var counted: Double { isOwn ? (nitrogen > 0 ? nitrogen : Self.unknown) : max(nitrogen, Self.least) }
}

/// Teilt den Stickstoff auf die Gaben auf. In keinen zwölf Monaten kommt mehr als die Grenze zusammen, alles schon Gedüngte zählt mit.
struct FeedYear: Equatable {
    let limit: Double
    /// Stickstoff aus Düngungen neben dem Kalender, die in den zwölf Monaten vor der nächsten Gabe liegen.
    let extra: Double
    let doses: [FeedDose]

    /// Höchste Summe in zwölf Monaten.
    var total: Double { doses.map(\.yearTotal).max() ?? extra }
    func dose(_ slot: FeedSlot) -> FeedDose? { doses.first { $0.slot == slot } }

    /// Zwölf Monate, einen Tag vorsichtiger.
    static let window: TimeInterval = 366 * 86_400

    /// Alles im selben Jahr.
    /// - Parameters:
    ///   - done: schon erledigte Gaben; sie zählen zuerst.
    ///   - extras: Zahl der weiteren Düngungen.
    static func make(limit: Double, packs: [FeedSlot: FeedPack], done: Set<FeedSlot> = [], extras: Int = 0) -> FeedYear {
        let day = Date(timeIntervalSince1970: 0)
        let events = (0..<max(extras, 0)).map { _ in FeedEvent(date: day) } + FeedSlot.allCases.filter(done.contains).map { FeedEvent(date: day, slot: $0) }
        return make(limit: limit, packs: packs, events: events, due: [:], now: day)
    }

    /// - Parameters:
    ///   - events: alles, was gedüngt wurde.
    ///   - due: wann eine offene Gabe an der Reihe ist; ohne Angabe ist ihr Fenster vorbei: Sie bekommt nur, was die anderen übrig lassen.
    ///   - countsEstimates: `false` rechnet, als wären Düngungen ohne Mengenangabe nicht gewesen. Nur um zu erkennen, ob allein die Schätzung sperrt.
    static func make(limit: Double, packs: [FeedSlot: FeedPack], events: [FeedEvent], due: [FeedSlot: Date], now: Date,
                     countsEstimates: Bool = true) -> FeedYear {
        func amount(_ event: FeedEvent) -> Double { event.isEstimated && !countsEstimates ? 0 : event.counted }
        var given: [(date: Date, nitrogen: Double)] = events.filter { $0.slot == nil }.map { ($0.date, amount($0)) }
        func sum(until date: Date) -> Double { given.filter { $0.date > date - window }.map(\.nitrogen).reduce(0, +) }

        var doses: [FeedDose] = []
        // Erledigt: Die gemerkte Menge bleibt, wie sie war. Ohne gemerkte Menge steht da, was höchstens gepasst hätte.
        for slot in FeedSlot.allCases {
            guard let event = events.first(where: { $0.slot == slot }) else { continue }
            let before = sum(until: event.date)
            let wish = wanted(packs[slot] ?? FeedPack(), slot: slot, limit: limit, left: max(limit - before, 0))
            let known = event.nitrogen > 0 ? Nitrogen.grams(event.nitrogen, percent: wish.percent) : wish.grams
            let counted = event.isOwn ? amount(event) : max(event.counted, known * wish.percent / 100)
            given.append((event.date, counted))
            doses.append(FeedDose(slot: slot, percent: wish.percent, isAssumed: wish.isAssumed, isOrganic: wish.isOrganic,
                                  grams: known, maxGrams: max(wish.maxGrams, known), yearTotal: before + counted))
        }
        let open = FeedSlot.allCases.enumerated().filter { item in !doses.contains { $0.slot == item.element } }
            .map { (slot: $0.element, date: max(due[$0.element] ?? now, now), order: $0.offset + (due[$0.element] == nil ? 10 : 0)) }
            .sorted { ($0.order / 10, $0.date, $0.order) < ($1.order / 10, $1.date, $1.order) }
        let extra = events.filter { $0.slot == nil && $0.date > (open.first?.date ?? now) - window }.map(amount).reduce(0, +)
        for item in open {
            let before = sum(until: item.date)
            var dose = wanted(packs[item.slot] ?? FeedPack(), slot: item.slot, limit: limit, left: max(limit - before, 0))
            dose.yearTotal = before + dose.nitrogen
            given.append((item.date, dose.nitrogen))
            doses.append(dose)
        }
        return FeedYear(limit: limit, extra: extra, doses: doses)
    }

    /// Gewünschte oder übliche Menge, höchstens so viel, wie noch übrig ist.
    private static func wanted(_ pack: FeedPack, slot: FeedSlot, limit: Double, left: Double) -> FeedDose {
        let percent = pack.percent ?? Nitrogen.assumedPercent
        let top = Nitrogen.grams(min(Nitrogen.perDose(organic: pack.isOrganic), left), percent: percent)
        let wish = pack.grams ?? Nitrogen.grams(Nitrogen.standard(limit), percent: percent)
        let grams = top < Nitrogen.smallestGrams ? 0 : min(max(wish.rounded(.down), Nitrogen.smallestGrams), top)
        return FeedDose(slot: slot, percent: percent, isAssumed: pack.percent == nil, isOrganic: pack.isOrganic,
                        grams: grams, maxGrams: top < Nitrogen.smallestGrams ? 0 : top)
    }
}

/// Gehalt und Menge, mit denen ein Eintrag beginnt: die eigene Packung, sonst eine übliche mit 20 %.
struct FeedAmount: Equatable {
    var percent: Double = 20
    var grams: Double = 25

    var nitrogen: Double { grams * percent / 100 }

    static func start(_ date: Date, packs: [FeedSlot: FeedPack], southern: Bool, calendar: Calendar = TextLanguage.calendar) -> FeedAmount {
        let month = Hemisphere.shift(calendar.component(.month, from: date), southern: southern)
        let first: FeedSlot = month < 6 ? .spring : (month < 9 ? .summer : .autumn)
        guard let pack = ([first] + FeedSlot.allCases).compactMap({ packs[$0] }).first(where: { $0.percent != nil }), let percent = pack.percent else {
            return FeedAmount()
        }
        // Eine übliche Gabe hat etwa 5 g Stickstoff; eingestellt wird in Schritten von 5 g Dünger.
        let grams = pack.grams ?? 5 / percent * 100
        return FeedAmount(percent: percent.rounded(), grams: min(max((grams / 5).rounded() * 5, 5), 300))
    }
}

/// Eine Düngung, deren Menge fehlt und nachgetragen werden kann.
struct FeedEstimate: Identifiable, Equatable {
    let date: Date
    /// Eintrag im Tagebuch; `nil` = Antwort zu einem Foto.
    let entryID: UUID?
    var id: String { "\(date.timeIntervalSince1970)-\(entryID?.uuidString ?? "")" }
}

/// Warum gerade nicht gedüngt wird.
enum FeedBlock: Equatable {
    /// Der Rasen ist trocken; Dünger würde ihn verbrennen.
    case dry
    case recent(last: Date, until: Date)
    /// In den letzten zwölf Monaten ist genug Stickstoff gegeben.
    case yearLimit
    /// Genug nur, weil so viele Düngungen ohne Menge geschätzt sind. Die App fragt nach der Menge, statt zu sperren.
    case estimated(Int)

    var text: String {
        switch self {
        case .dry: return T("feed.block.dry")
        case .recent(let last, let until): return T("feed.block.recent", last.shortDay, until.shortDay)
        case .yearLimit: return T("feed.block.year")
        case .estimated(let count): return T("feed.block.estimated", count, Int(FeedEvent.unknown))
        }
    }

    static func recent(_ dates: [Date], now: Date, calendar: Calendar = TextLanguage.calendar) -> FeedBlock? {
        guard let last = dates.filter({ $0 <= now }).max(),
              let until = calendar.date(byAdding: .day, value: Nitrogen.pauseDays, to: last),
              // Ganze Tage: Am genannten Tag darf wieder gedüngt werden, auch morgens.
              calendar.startOfDay(for: until) > calendar.startOfDay(for: now) else { return nil }
        return .recent(last: last, until: until)
    }
}
