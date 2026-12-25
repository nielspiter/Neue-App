import Foundation

/// Offene Rechnungen auf der Tagesskala: je Fälligkeitstag eine Säule. Die Summe der Säulen ist immer die große Zahl
/// darüber; bezahltes Geld steht deshalb nicht hier, sondern unter „Zuletzt bezahlt“. Reine Rechnung ohne Oberfläche.
struct DayScaleModel: Equatable {
    struct Entry: Equatable {
        var id: UUID
        var due: Date?
        var cents: Int
        /// Kunde, wird bei der Säule vorgelesen.
        var name = ""
    }

    struct Bar: Identifiable, Equatable {
        /// Tage ab heute (negativ = überfällig).
        var day: Int
        var cents: Int
        var ids: [UUID]
        /// Fasst zusammen, was vor dem Anfang der Skala fällig war.
        var isOlder = false
        /// Kunden ohne Doppel, in der Reihenfolge der Rechnungen.
        var names: [String] = []
        var id: Int { day }
        var isOverdue: Bool { day < 0 }

        fileprivate mutating func add(_ entry: Entry) {
            cents += entry.cents
            ids.append(entry.id)
            if !entry.name.isEmpty, !names.contains(entry.name) { names.append(entry.name) }
        }
    }

    let firstDay: Int
    let bars: [Bar]

    init(_ entries: [Entry], today: Date, firstDay: Int = -14) {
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
    }

    var totalCents: Int { bars.reduce(0) { $0 + $1.cents } }
    /// Bis hier läuft das Zahlungsziel (das graue Stück endet mit der letzten Fälligkeit).
    var lastDueDay: Int { max(0, bars.last?.day ?? 0) }

    /// Höhe im Verhältnis zum größten Betrag; auch kleine Beträge bleiben sichtbar.
    func height(of bar: Bar, tallest: CGFloat, least: CGFloat = 10) -> CGFloat {
        let largest = bars.map(\.cents).max() ?? 0
        guard largest > 0 else { return least }
        return max(least, CGFloat(bar.cents) / CGFloat(largest) * tallest)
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
