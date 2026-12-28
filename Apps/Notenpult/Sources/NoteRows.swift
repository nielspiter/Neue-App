import Foundation

/// Eine Reihe beim Üben: ein bis wenige Takte einer Notenzeile, so groß, dass man sie vom Pult aus lesen kann.
struct NoteRow: Equatable {
    /// Ein Takt (ab 0, über alle Seiten gezählt) oder ein Teil davon, als Anteil der Bildbreite.
    struct Piece: Equatable {
        let from: Double
        let to: Double
        let bar: Int
    }

    let picture: Int
    let pieces: [Piece]
    /// Senkrechter Bereich auf der Seite (0 bis 1), knapp um den Druck dieser Takte.
    let range: ClosedRange<Double>
    /// Linke Kante des Ausschnitts: am Zeilenanfang samt einer Klammer davor, sonst der Taktstrich.
    let start: Double
    /// Einzug dieser Kante in Punkten: Steht irgendwo eine Klammer, rücken die Reihen ohne Klammer so weit ein. So beginnen die Notenlinien
    /// aller Reihen an derselben Stelle.
    let inset: CGFloat
    /// Taktzahl, die über den Zeilenanfang rückt.
    let number: BarNumber?
    /// Größe des ganzen Bildes; davon ist nur dieser Ausschnitt zu sehen.
    let image: CGSize
    /// Abstand der Notenlinien in Punkten.
    let pitch: CGFloat

    var height: CGFloat { image.height * CGFloat(range.upperBound - range.lowerBound) }
    var from: Double { pieces.first?.from ?? 0 }
    var to: Double { pieces.last?.to ?? 1 }
    func contains(_ bar: Int) -> Bool { pieces.contains { $0.bar == bar } }
}

/// Bricht Notenzeilen so um, dass die Linien rund 9 Punkte auseinanderliegen, in allen Reihen gleich weit: an Taktstrichen, in sehr
/// langen Takten an einer Stelle ohne Noten. Ohne Ansicht, damit es prüfbar ist.
enum NoteRows {
    /// Aus gut einer Armlänge (60 cm) lesbar.
    static let least: CGFloat = 9
    /// Auf dem schmalen iPhone eine Spur weniger: So passen weiter zwei Takte in die Reihe, und die Taktzahl klebt nicht am Rand.
    static func least(_ width: CGFloat) -> CGFloat { width < 380 ? 8.6 : least }
    /// Steht in jeder Reihe nur ein Takt, bleibt rechts lieber Platz, als dass er riesig wird und weniger Reihen passen.
    private static func most(_ count: Int, _ least: CGFloat) -> CGFloat { (count == 1 ? 10.5 : 13) * least / Self.least }
    /// Rand links und rechts, auch für die Taktzahlen; er ist schmaler als der für Text, denn hier zählt jeder Punkt.
    static let margin: CGFloat = 16
    /// Luft zwischen zwei Reihen; darin liegt auch der Strich unter dem laufenden Takt.
    static let gap: CGFloat = 6

    static func rows(_ pages: [(staves: SheetStaves, size: CGSize)], width: CGFloat, least wanted: CGFloat? = nil) -> [NoteRow] {
        let least: CGFloat = wanted ?? Self.least(width)
        let room = max(1, width - 2 * margin)
        // Die breiteste Klammer, in Linienabständen: So viel bleibt vor jeder Reihe frei.
        let lead: Double = pages.flatMap(\.staves.lines).map { $0.overhang / max($0.pitch, 0.0001) }.max() ?? 0
        var drafts: [Draft] = []
        var bar = 0
        for (index, page) in pages.enumerated() {
            for line in page.staves.lines {
                let widest: Double = max(1, Double(room / least) - lead) * line.pitch
                for group in groups(pieces(line, first: bar, widest: widest), widest: widest) {
                    drafts.append(Draft(picture: index, line: line, pieces: group, size: page.size))
                }
                bar += line.barCount
            }
        }
        // Alle Reihen gleich groß, die längste füllt die Breite; kurze bleiben kurz.
        let longest = drafts.map(\.length).max() ?? 1
        let pitch: CGFloat = min(room / CGFloat(max(1, longest + lead)), most(drafts.map(\.pieces.count).max() ?? 1, least))
        return drafts.map { $0.row(pitch: pitch, lead: lead) }
    }

    private struct Draft {
        let picture: Int
        let line: StaffLine
        let pieces: [NoteRow.Piece]
        let size: CGSize
        private var from: Double { pieces.first?.from ?? line.left }
        private var to: Double { pieces.last?.to ?? line.right }
        private var isFirst: Bool { from <= line.left }
        private var start: Double { isFirst ? max(0, from - line.overhang) : from }
        /// Länge der Notenlinien in Linienabständen.
        var length: Double { (to - from) / max(line.pitch, 0.0001) }

        func row(pitch: CGFloat, lead: Double) -> NoteRow {
            let imageWidth: CGFloat = pitch / CGFloat(max(line.pitch, 0.0001)), number = isFirst ? line.number : nil
            let ratio = Double(size.height / max(size.width, 1))
            let ink: ClosedRange<Double> = line.reach(start, to) ?? 0...1
            let air: Double = 0.3 * line.pitch / max(ratio, 0.001)
            // Eine höher gerückte Taktzahl darf über den Rand des Bildes hinaus: Dort ist nur Grund.
            let above: Double = number.map { $0.top - $0.lift } ?? 1
            let top: Double = min(max(0, ink.lowerBound - air), above), bottom: Double = min(1, ink.upperBound + air)
            return NoteRow(picture: picture, pieces: pieces, range: top...bottom, start: start,
                           inset: CGFloat(lead) * pitch - CGFloat(from - start) * imageWidth, number: number,
                           image: CGSize(width: imageWidth, height: imageWidth * CGFloat(ratio)), pitch: pitch)
        }
    }

    /// Die Takte einer Zeile; ein zu breiter ist an leeren Stellen geteilt.
    private static func pieces(_ line: StaffLine, first: Int, widest: Double) -> [NoteRow.Piece] {
        let edges = line.edges
        var out: [NoteRow.Piece] = []
        for (index, (from, to)) in zip(edges, edges.dropFirst()).enumerated() {
            let share: Double = (to - from) / max(widest, 0.001)
            let count = Int((share - 0.001).rounded(.up))
            var start = from
            if count > 1 {
                let step = (to - from) / Double(count)
                for part in 1..<count {
                    let wish = from + Double(part) * step
                    // Die leere Stelle, die dem gleichmäßigen Teilen am nächsten kommt.
                    let low: Double = max(start + 0.3 * step, wish - 0.35 * step), high: Double = min(to - 0.3 * step, wish + 0.35 * step)
                    let near = line.free.filter { $0 > low && $0 < high }
                    guard let cut = near.min(by: { abs($0 - wish) < abs($1 - wish) }) else { continue }
                    out.append(NoteRow.Piece(from: start, to: cut, bar: first + index))
                    start = cut
                }
            }
            out.append(NoteRow.Piece(from: start, to: to, bar: first + index))
        }
        return out
    }

    /// So wenige Reihen wie möglich, und diese möglichst gleich breit.
    private static func groups(_ pieces: [NoteRow.Piece], widest: Double) -> [[NoteRow.Piece]] {
        /// Breite von einem Stück bis zum Ende eines anderen.
        func width(_ a: NoteRow.Piece, _ b: NoteRow.Piece) -> Double { b.to - a.from }
        func fill(_ limit: Double) -> [[NoteRow.Piece]] {
            var out: [[NoteRow.Piece]] = []
            for piece in pieces {
                if let first = out.last?.first, width(first, piece) <= limit + 1e-9 { out[out.count - 1].append(piece) } else { out.append([piece]) }
            }
            return out
        }
        let count = fill(widest).count
        var widths: [Double] = []
        for i in pieces.indices { for j in i..<pieces.count { widths.append(width(pieces[i], pieces[j])) } }
        // Der schmalste Rahmen, in dem es bei derselben Zahl bleibt.
        for width in widths.sorted() where width <= widest {
            let out = fill(width)
            if out.count == count { return out }
        }
        return fill(widest)
    }

    // MARK: Seiten

    /// Welche Reihen zusammen zu sehen sind. Passen nicht alle, beginnt die nächste Seite mit der letzten Reihe der vorigen: Wer dort
    /// ankommt, sieht schon, wie es weitergeht. `spans`: die Reihen jedes Takts; ein geteilter Takt, der nicht mehr ganz auf die Seite
    /// passt, beginnt die nächste, damit er irgendwo ganz steht.
    static func windows(_ heights: [CGFloat], limit: CGFloat, spans: [ClosedRange<Int>] = []) -> [Range<Int>] {
        func end(_ start: Int) -> Int {
            var end = start + 1, used = heights[start]
            while end < heights.count, used + gap + heights[end] <= limit {
                used += gap + heights[end]
                end += 1
            }
            return end
        }
        var out: [Range<Int>] = []
        var start = 0
        while start < heights.count {
            let stop = end(start)
            out.append(start..<stop)
            if stop == heights.count { break }
            let next = stop - start > 1 ? stop - 1 : stop
            // Der erste Takt, der hier nicht mehr ganz steht, muss auf der nächsten Seite ganz stehen.
            if let cut = spans.first(where: { $0.lowerBound > start && $0.upperBound >= stop }), cut.lowerBound < next || cut.upperBound >= end(next) {
                start = cut.lowerBound
            } else {
                start = next
            }
        }
        return out
    }

    /// Je Takt die Reihen, auf denen er steht.
    static func spans(_ rows: [NoteRow]) -> [ClosedRange<Int>] {
        var out: [ClosedRange<Int>] = []
        for (index, row) in rows.enumerated() {
            for piece in row.pieces {
                if piece.bar < out.count { out[piece.bar] = out[piece.bar].lowerBound...index } else { out.append(index...index) }
            }
        }
        return out
    }
}

/// Die Reihen und wie sie sich auf Seiten verteilen. Ohne Ansicht, damit es prüfbar ist.
struct NotePages: Equatable {
    let rows: [NoteRow]
    let windows: [Range<Int>]
    private let spans: [ClosedRange<Int>]

    /// Höhe der Zeile unter den Noten, wenn es mehrere Seiten gibt.
    static let footer: CGFloat = 20
    /// Mehr Punkte passen nicht nebeneinander; dann steht dort „3 von 40“.
    static let mostDots = 12

    /// `keepsBars`: Jeder Takt muss auf einer Seite ganz zu sehen sein. Ist er selbst dafür zu groß, werden alle Noten kleiner.
    /// `resting`: Höhe vor dem Start. Sie bestimmt dann auch beim Spielen, wie groß die Noten sind: Beim Start springt nichts.
    init(_ pages: [(staves: SheetStaves, size: CGSize)], width: CGFloat, limit: CGFloat, resting: CGFloat? = nil, keepsBars: Bool) {
        var least = NoteRows.least(width)
        while true {
            let rows = NoteRows.rows(pages, width: width, least: least), heights = rows.map(\.height), spans = NoteRows.spans(rows)
            func split(_ limit: CGFloat) -> (windows: [Range<Int>], room: CGFloat) {
                let all = NoteRows.windows(heights, limit: limit, spans: spans)
                guard all.count > 1 else { return (all, limit) }
                return (NoteRows.windows(heights, limit: limit - Self.footer, spans: spans), limit - Self.footer)
            }
            let windows = split(limit).windows, room = split(min(limit, resting ?? limit)).room
            let fits = spans.allSatisfy { span in
                heights[span].reduce(0, +) + NoteRows.gap * CGFloat(span.count - 1) <= room
            }
            // Unter 2 Punkten Linienabstand ist nichts mehr zu lesen; so eng wird es auf keinem iPhone.
            if fits || !keepsBars || least < 2 {
                self.rows = rows
                self.windows = windows
                self.spans = spans
                return
            }
            least -= 0.5
        }
    }

    /// So hoch wird die höchste Seite, wenn die Reihen `gap` auseinanderstehen, samt der Zeile darunter.
    func height(gap: CGFloat) -> CGFloat {
        let tallest: CGFloat = windows.map { rows[$0].map(\.height).reduce(0, +) + gap * CGFloat($0.count - 1) }.max() ?? 0
        return tallest + (windows.count > 1 ? Self.footer : 0)
    }

    /// Abstand der Reihen, der auf jeder Seite passt, höchstens 24.
    func gap(limit: CGFloat) -> CGFloat {
        let used: CGFloat = windows.count > 1 ? Self.footer : 0
        let free = windows.map { (limit - used - rows[$0].map(\.height).reduce(0, +)) / CGFloat($0.count) }.min() ?? 0
        return min(24, max(NoteRows.gap, free))
    }

    /// Der erste Takt, der auf einer Seite zu sehen ist.
    func firstBar(ofWindow index: Int) -> Int { windows.indices.contains(index) ? rows[windows[index].lowerBound].pieces.first?.bar ?? 0 : 0 }

    /// Die Seite zu einem Takt: die späteste, auf der er ganz steht.
    func window(ofBar bar: Int) -> Int {
        guard spans.indices.contains(bar) else { return max(0, windows.count - 1) }
        let span = spans[bar]
        return windows.lastIndex { $0.contains(span.lowerBound) && $0.contains(span.upperBound) }
            ?? windows.lastIndex { $0.contains(span.lowerBound) } ?? 0
    }
}

/// Welche Stelle der Noten zu sehen ist. Hochkant und quer teilen dieselben Noten verschieden auf; darum merkt sie sich auch den ersten
/// sichtbaren Takt, und nach dem Drehen geht es bei ihm weiter.
struct NotePlace: Equatable {
    private var page = 0
    private(set) var bar = 0
    private var isTurned = false

    /// Geblättert: Seite `page` dieser Lage, sie beginnt mit Takt `bar`.
    mutating func show(_ page: Int, bar: Int) {
        self.page = page
        self.bar = bar
        isTurned = false
    }

    /// Das iPhone wurde gedreht: Ab jetzt zählt der Takt, bis wieder geblättert wird.
    mutating func turn() { isTurned = true }

    /// Die Seite in dieser Lage, immer eine, die es gibt. `ofBar`: auf welcher ein Takt steht.
    func index(count: Int, ofBar: (Int) -> Int?) -> Int { PageLine.valid(isTurned ? ofBar(bar) ?? 0 : page, count: count) }
}

/// Welcher Takt zum laufenden Klick gehört. Vor jedem Durchgang klickt ein Takt voraus, damit das Instrument bereit ist.
enum PlayPosition: Equatable {
    /// Der Takt vorweg.
    case countIn
    /// Takt ab 0.
    case bar(Int)

    /// `clicked`: volle Takte seit „Start“. Ein Abschnitt beginnt nach dem letzten Takt wieder mit dem Takt vorweg, das ganze Stück endet.
    init(clicked: Int, bars: Int, repeats: Bool) {
        let place = repeats ? clicked % (bars + 1) : min(clicked, bars)
        self = place == 0 ? .countIn : .bar(place - 1)
    }

    /// Dem Klick nach: nur, wenn feststeht, wie viele Takte es sind (`bars`), und nur, bis der Spieler selbst geblättert hat.
    static func following(_ clicked: Int?, bars: Int?, repeats: Bool, isByHand: Bool) -> PlayPosition? {
        guard !isByHand, let clicked, let bars, bars > 0 else { return nil }
        return PlayPosition(clicked: clicked, bars: bars, repeats: repeats)
    }

    /// Der Takt, der zu lesen ist; beim Takt vorweg schon der erste.
    var bar: Int {
        if case .bar(let bar) = self { return bar }
        return 0
    }
}
