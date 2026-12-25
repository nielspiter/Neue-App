import Foundation

/// Offene Rechnungen auf der Tagesskala: je Fälligkeitstag eine Säule. Die Summe dieser Säulen ist immer die große Zahl
/// darüber. Eingegangenes Geld steht am Zahltag auf derselben Achse und zählt nicht in die Summe. Ohne Oberfläche.
struct DayScaleModel: Equatable {
    struct Entry: Equatable {
        var id: UUID
        /// Tag auf der Skala: Fälligkeit, bei eingegangenem Geld der Zahltag.
        var due: Date?
        var cents: Int
        /// Kunde, steht an der Säule.
        var name = ""
    }

    struct Bar: Identifiable, Equatable {
        /// Tage ab heute (negativ = überfällig).
        var day: Int
        var cents: Int
        var ids: [UUID]
        /// Fasst zusammen, was vor dem Anfang der Skala fällig war.
        var isOlder = false
        /// Eingegangenes Geld am Zahltag.
        var isReceived = false
        /// Kunden ohne Doppel, in der Reihenfolge der Rechnungen.
        var names: [String] = []
        var id: Int { day * 2 + (isReceived ? 1 : 0) }
        var isOverdue: Bool { day < 0 && !isReceived }

        /// Name an der Säule: „Lenz Immobilien“, bei mehreren Kunden „Lenz Immobilien +1“.
        var title: String {
            guard let first = names.first else { return "" }
            return DayScaleModel.shortName(first) + (names.count > 1 ? " +\(names.count - 1)" : "")
        }

        fileprivate mutating func add(_ entry: Entry) {
            cents += entry.cents
            ids.append(entry.id)
            if !entry.name.isEmpty, !names.contains(entry.name) { names.append(entry.name) }
        }
    }

    let firstDay: Int
    let bars: [Bar]
    /// Geld, das im sichtbaren Zeitraum bis heute eingegangen ist.
    let received: [Bar]

    init(_ entries: [Entry], received: [Entry] = [], today: Date, firstDay: Int = -14) {
        self.firstDay = firstDay
        var byDay: [Int: Bar] = [:]
        for entry in entries where entry.cents != 0 {
            // Ohne Fälligkeit (nur bei alten Daten) zählt die Rechnung zu heute.
            let day = entry.due.map { today.days(to: $0) } ?? 0
            let shown = max(firstDay, day)
            var bar = byDay[shown] ?? Bar(day: shown, cents: 0, ids: [])
            bar.add(entry)
            if day < firstDay { bar.isOlder = true }
            byDay[shown] = bar
        }
        bars = byDay.values.sorted { $0.day < $1.day }
        var paidByDay: [Int: Bar] = [:]
        for entry in received where entry.cents > 0 {
            guard let day = entry.due.map({ today.days(to: $0) }), (firstDay...0).contains(day) else { continue }
            var bar = paidByDay[day] ?? Bar(day: day, cents: 0, ids: [], isReceived: true)
            bar.add(entry)
            paidByDay[day] = bar
        }
        self.received = paidByDay.values.sorted { $0.day < $1.day }
    }

    /// Lange Namen enden an einem ganzen Wort.
    static func shortName(_ name: String, limit: Int = 22) -> String {
        guard name.count > limit else { return name }
        var words = name.split(separator: " ")
        while words.count > 1, words.joined(separator: " ").count > limit { words.removeLast() }
        let short = words.joined(separator: " ")
        return short.count > limit ? String(short.prefix(limit - 1)) + "…" : short
    }

    var totalCents: Int { bars.reduce(0) { $0 + $1.cents } }
    /// Bis hier läuft das Zahlungsziel (das graue Stück endet mit der letzten Fälligkeit).
    var lastDueDay: Int { max(0, bars.last?.day ?? 0) }

    /// Höhe im Verhältnis zum größten Betrag; auch kleine Beträge bleiben sichtbar.
    func height(of bar: Bar, tallest: CGFloat, least: CGFloat = 10) -> CGFloat {
        let largest = (bars + received).map(\.cents).max() ?? 0
        guard largest > 0 else { return least }
        return max(least, CGFloat(bar.cents) / CGFloat(largest) * tallest)
    }

    /// Ein Name, der wie eine Fahne rechts an seiner Säule steht.
    struct Flag {
        var x: CGFloat
        var width: CGFloat
        var weight: Int
    }

    /// Zeile je Fahne (0 = unterste). Reicht eine Fahne über die nächste Säule, steht sie eine Zeile höher als deren Fahne.
    /// Sind mehr als `most` Zeilen nötig, fällt der Name mit dem kleinsten Betrag weg (`nil`); antippen lässt sich die Säule trotzdem.
    static func lanes(_ flags: [Flag], most: Int, gap: CGFloat = 8) -> [Int?] {
        var hidden: Set<Int> = []
        while true {
            var lanes: [Int?] = Array(repeating: nil, count: flags.count)
            // Alle Fahnen, die eine Fahne nach oben schieben, auch mittelbar.
            var chains: [Int: Set<Int>] = [:]
            var tooHigh: Set<Int>?
            let order = flags.indices.filter { !hidden.contains($0) }.sorted { flags[$0].x > flags[$1].x }
            for index in order {
                let reach = flags[index].x + flags[index].width + gap
                var lane = 0
                var chain: Set<Int> = [index]
                for (other, under) in chains where flags[other].x < reach {
                    lane = max(lane, (lanes[other] ?? 0) + 1)
                    chain.formUnion(under)
                }
                lanes[index] = lane
                chains[index] = chain
                if lane >= most {
                    tooHigh = chain
                    break
                }
            }
            guard let tooHigh, let least = tooHigh.min(by: { (flags[$0].weight, $0) < (flags[$1].weight, $1) }) else { return lanes }
            hidden.insert(least)
        }
    }

    /// Wo die Beträge stehen dürfen. `rects`: Wunschplatz je Säule, `fixed`: belegte Fläche („Heute“). Berühren sich zwei,
    /// bleibt der größere Betrag; mit `raises` rückt stattdessen der höher stehende um eine Zeile nach oben.
    static func labels(_ rects: [CGRect], cents: [Int], fixed: CGRect, raises: Bool) -> [CGRect?] {
        var placed: [CGRect?] = Array(repeating: nil, count: rects.count)
        for index in rects.indices.sorted(by: { cents[$0] > cents[$1] }) {
            var rect = rects[index]
            if rect.intersects(fixed) {
                // Neben „Heute“ ausweichen, auf die Seite, auf der die Säule steht.
                rect.origin.x = rect.midX >= fixed.midX ? fixed.maxX + 4 : fixed.minX - 4 - rect.width
            }
            var hits = placed.compactMap { $0 }.filter { $0.insetBy(dx: -4, dy: 0).intersects(rect) }
            if raises, let hit = hits.first {
                rect.origin.y = min(rect.minY, hit.minY) - rect.height
                hits = placed.compactMap { $0 }.filter { $0.intersects(rect) }
                if rect.minY < 0 || rect.intersects(fixed) { hits = [hit] }
            }
            if hits.isEmpty { placed[index] = rect }
        }
        return placed
    }
}

/// Der Sprung vom Fälligkeitstag zum Tag der Zahlung (Seite „… hat bezahlt.“).
struct PaidHopModel: Equatable {
    /// Weiter weg wird die Skala gestaucht.
    static let farthestLate = 9
    static let farthestEarly = 13

    /// Tage nach (positiv) oder vor (negativ) der Fälligkeit.
    let late: Int

    init(due: Date?, paid: Date) { late = due.map { $0.days(to: paid) } ?? 0 }

    /// Platz des Fälligkeitstags, gezählt in Tagen ab dem Zahltag.
    var originDay: Int { late > 0 ? -min(late, Self.farthestLate) : min(-late, Self.farthestEarly) }
    var isSqueezed: Bool { originDay != -late }

    var text: String {
        switch late {
        case 0: T("paid.onTime")
        case 1: T("paid.late.one")
        case -1: T("paid.early.one")
        case 2...: T("paid.late.days", late)
        default: T("paid.early.days", -late)
        }
    }
}

/// Die gemeinsame Zeitachse aller wartenden Angebote: von der ersten Ausstellung bis zum letzten gültigen Tag, „Heute“ liegt
/// immer darauf. Tage zählen ab heute.
struct OfferAxis: Equatable {
    struct Span: Equatable {
        var from: Int
        var to: Int
    }

    let first: Int
    let last: Int

    init(_ spans: [Span]) {
        first = min(-7, max(-45, spans.map(\.from).min() ?? 0))
        last = max(14, min(60, spans.map(\.to).max() ?? 0))
    }

    static func span(of offer: BillingDocument, today: Date) -> Span {
        Span(from: today.days(to: offer.issueDate), to: today.days(to: offer.dueDate ?? offer.issueDate))
    }

    /// Platz eines Tages; was über die Achse hinausgeht, endet an ihrem Rand.
    func x(_ day: Int, width: CGFloat) -> CGFloat {
        CGFloat(min(max(day, first), last) - first) / CGFloat(last - first) * width
    }
}
