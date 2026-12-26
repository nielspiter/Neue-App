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
    /// Beginnt hier die Notenzeile? Dann ragen Schlüssel und Taktzahl etwas in den Rand.
    let isStart: Bool
    /// Größe des ganzen Bildes; davon ist nur dieser Ausschnitt zu sehen.
    let image: CGSize
    /// Abstand der Notenlinien in Punkten.
    let pitch: CGFloat

    var height: CGFloat { image.height * CGFloat(range.upperBound - range.lowerBound) }
    var from: Double { pieces.first?.from ?? 0 }
    var to: Double { pieces.last?.to ?? 1 }
    func contains(_ bar: Int) -> Bool { pieces.contains { $0.bar == bar } }
}

/// Bricht Notenzeilen so um, dass die Linien mindestens 9 Punkte auseinanderliegen: an Taktstrichen, in sehr langen Takten an einer
/// Stelle ohne Noten. Ohne Ansicht, damit es prüfbar ist.
enum NoteRows {
    /// Aus gut einer Armlänge (60 cm) lesbar.
    static let least: CGFloat = 9
    /// Steht nur ein Takt in der Reihe, bleibt rechts lieber Platz, als dass er riesig wird und weniger Reihen passen.
    private static func most(_ count: Int) -> CGFloat { count == 1 ? 10.5 : 13 }
    /// Rand links und rechts; er ist schmaler als der für Text, denn hier zählt jeder Punkt.
    static let margin: CGFloat = 8
    /// Luft zwischen zwei Reihen; darin liegt auch der Strich unter dem laufenden Takt.
    static let gap: CGFloat = 6

    static func rows(_ pages: [(staves: SheetStaves, size: CGSize)], width: CGFloat) -> [NoteRow] {
        let room = max(1, width - 2 * margin)
        var drafts: [(row: Draft, scale: CGFloat)] = []
        var bar = 0
        for (index, page) in pages.enumerated() {
            for line in page.staves.lines {
                let widest = Double(room * CGFloat(line.pitch) / least)
                for group in groups(pieces(line, first: bar, widest: widest), widest: widest) {
                    let draft = Draft(picture: index, line: line, pieces: group, size: page.size)
                    drafts.append((draft, room / CGFloat(max(0.01, draft.length))))
                }
                bar += line.barCount
            }
        }
        // Alle Reihen etwa gleich groß; kurze füllen die Breite nur, solange sie nicht auffallen.
        let common = drafts.map { $0.scale * CGFloat($0.row.line.pitch) }.min() ?? least
        return drafts.map { entry -> NoteRow in
            let draft = entry.row, own: CGFloat = entry.scale * CGFloat(draft.line.pitch)
            let pitch: CGFloat = min(own, 1.1 * common, most(draft.pieces.count))
            return draft.row(imageWidth: pitch / CGFloat(draft.line.pitch), pitch: pitch)
        }
    }

    private struct Draft {
        let picture: Int
        let line: StaffLine
        let pieces: [NoteRow.Piece]
        let size: CGSize
        var from: Double { pieces.first?.from ?? line.left }
        var to: Double { pieces.last?.to ?? line.right }
        var length: Double { to - from }

        func row(imageWidth: CGFloat, pitch: CGFloat) -> NoteRow {
            let ratio = Double(size.height / max(size.width, 1))
            let isStart = from <= line.left
            let first: Double = isStart ? max(0, from - 3 * line.pitch) : from
            let ink: ClosedRange<Double> = line.reach(first, to) ?? 0...1
            let air: Double = 0.3 * line.pitch / max(ratio, 0.001)
            let top: Double = max(0, ink.lowerBound - air), bottom: Double = min(1, ink.upperBound + air)
            return NoteRow(picture: picture, pieces: pieces, range: top...bottom, isStart: isStart,
                           image: CGSize(width: imageWidth, height: imageWidth * CGFloat(ratio)), pitch: pitch)
        }
    }

    /// Die Takte einer Zeile; ein zu breiter ist an leeren Stellen geteilt.
    private static func pieces(_ line: StaffLine, first: Int, widest: Double) -> [NoteRow.Piece] {
        let edges = [line.left] + line.bars + [line.right]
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
        func fill(_ limit: Double) -> [[NoteRow.Piece]] {
            var out: [[NoteRow.Piece]] = []
            for piece in pieces {
                if let first = out.last?.first, piece.to - first.from <= limit + 1e-9 { out[out.count - 1].append(piece) } else { out.append([piece]) }
            }
            return out
        }
        let count = fill(widest).count
        var widths: [Double] = []
        for i in pieces.indices { for j in i..<pieces.count { widths.append(pieces[j].to - pieces[i].from) } }
        // Der schmalste Rahmen, in dem es bei derselben Zahl bleibt.
        for width in widths.sorted() where width <= widest {
            let out = fill(width)
            if out.count == count { return out }
        }
        return fill(widest)
    }

    // MARK: Seiten

    /// Welche Reihen zusammen zu sehen sind. Passen nicht alle, beginnt die nächste Seite mit der letzten Reihe der vorigen: Wer dort
    /// ankommt, sieht schon, wie es weitergeht.
    static func windows(_ heights: [CGFloat], limit: CGFloat) -> [Range<Int>] {
        var out: [Range<Int>] = []
        var start = 0
        while start < heights.count {
            var end = start + 1, used = heights[start]
            while end < heights.count, used + gap + heights[end] <= limit {
                used += gap + heights[end]
                end += 1
            }
            out.append(start..<end)
            if end == heights.count { break }
            start = end - start > 1 ? end - 1 : end
        }
        return out
    }

    /// Die Seite, auf der ein Takt steht; steht er auf zweien, gilt die spätere.
    static func window(ofBar bar: Int, _ windows: [Range<Int>], _ rows: [NoteRow]) -> Int {
        windows.lastIndex { range in range.contains { rows[$0].contains(bar) } } ?? 0
    }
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

    /// Der Takt, der zu lesen ist; beim Takt vorweg schon der erste.
    var bar: Int {
        if case .bar(let bar) = self { return bar }
        return 0
    }
}
