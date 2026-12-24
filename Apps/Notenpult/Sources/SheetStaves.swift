import Foundation

/// Wo auf einem Notenbild die Notenzeilen stehen: welche Höhe jede Zeile einnimmt und wo ihre fünf Linien beginnen und enden.
/// Danach richten sich Größe (Linien von Textkante zu Textkante) und das Weiterblättern in ganzen Zeilen.
struct SheetStaves: Equatable {
    /// Je Zeile der senkrechte Bereich (0 bis 1), samt Noten darüber und darunter, Taktzahl und Text.
    let systems: [ClosedRange<Double>]
    /// Äußerste Spalten der Notenlinien (0 bis 1).
    let left: Double
    let right: Double

    init(systems: [ClosedRange<Double>], left: Double, right: Double) {
        self.systems = systems
        self.left = left
        self.right = right
    }

    /// Druck in einem Streifen zwischen zwei leeren Zwischenräumen.
    private struct Band {
        var top: Int
        var bottom: Int
        /// Spalten, in denen fünf Linien übereinanderliegen.
        var span: ClosedRange<Int>?
        var height: Int { bottom - top }
    }

    init(_ map: GrayMap) {
        let w = map.width, h = map.height
        let limit = GrayMap.level(map.pixels, 0.75) - 40
        let margin = w / 100
        var bands: [Band] = []
        var first: Int?, crossings = [Int](repeating: 0, count: w), before = [Bool](repeating: false, count: w)
        map.pixels.withUnsafeBufferPointer { pixels in
            for y in 0...h {
                var dark = 0
                if y < h {
                    for x in margin..<(w - margin) where Int(pixels[y * w + x]) < limit { dark += 1 }
                }
                if y < h, Double(dark) >= 0.004 * Double(w - 2 * margin) {
                    if first == nil {
                        first = y
                        for x in 0..<w {
                            crossings[x] = 0
                            before[x] = false
                        }
                    }
                    for x in 0..<w {
                        let now = Int(pixels[y * w + x]) < limit
                        if now, !before[x] { crossings[x] += 1 }
                        before[x] = now
                    }
                } else if let top = first {
                    bands.append(Band(top: top, bottom: y, span: Self.span(crossings, w)))
                    first = nil
                }
            }
        }
        let staves = Self.joined(bands)
        let spans = staves.compactMap(\.span)
        guard !staves.isEmpty, let from = spans.map(\.lowerBound).min(), let to = spans.map(\.upperBound).max() else {
            // Keine sicheren Linien: alles, was gedruckt ist, in voller Breite.
            let top = bands.first?.top ?? 0, bottom = bands.last?.bottom ?? h
            self.init(systems: [Double(top) / Double(h)...Double(max(bottom, top + 1)) / Double(h)], left: 0, right: 1)
            return
        }
        // Etwas Luft über und unter jeder Zeile, aber nie mehr als der halbe Weg zur nächsten.
        let air = max(1, h / 200)
        let ranges = staves.indices.map { i -> ClosedRange<Double> in
            let above = i == 0 ? air : min(air, (staves[i].top - staves[i - 1].bottom) / 2)
            let below = i == staves.count - 1 ? air : min(air, (staves[i + 1].top - staves[i].bottom) / 2)
            return Double(max(0, staves[i].top - above)) / Double(h)...Double(min(h, staves[i].bottom + below)) / Double(h)
        }
        self.init(systems: ranges, left: Double(from) / Double(w), right: Double(to + 1) / Double(w))
    }

    /// Längste Folge von Spalten mit mindestens vier Linien; Noten dazwischen dürfen kurz verdecken. Kürzer als 40 % der Breite ist es Text.
    private static func span(_ crossings: [Int], _ width: Int) -> ClosedRange<Int>? {
        let gap = max(2, width * 3 / 100)
        var best: ClosedRange<Int>?, from: Int?, last = 0
        for x in 0..<width where crossings[x] >= 4 {
            if from == nil || x - last > gap { from = x }
            last = x
            if let from, x - from > (best.map { $0.upperBound - $0.lowerBound } ?? 0) { best = from...x }
        }
        guard let best, Double(best.upperBound - best.lowerBound) > 0.4 * Double(width) else { return nil }
        return best
    }

    /// Taktzahlen, Tempo-Angabe und Liedtext gehören zur nächsten Notenzeile, wenn sie dicht daneben stehen; der Titel nicht.
    private static func joined(_ bands: [Band]) -> [Band] {
        var out = bands.filter { $0.span != nil }
        for band in bands where band.span == nil {
            let near = out.indices.map { i -> (index: Int, gap: Int) in (i, max(out[i].top - band.bottom, band.top - out[i].bottom)) }
            guard let next = near.min(by: { $0.gap < $1.gap }), next.gap * 4 < out[next.index].height else { continue }
            out[next.index].top = min(out[next.index].top, band.top)
            out[next.index].bottom = max(out[next.index].bottom, band.bottom)
        }
        return out
    }
}

/// Ein Stück Notenblatt, das auf einmal zu sehen ist.
struct SheetStretch: Equatable {
    let page: Int
    /// Senkrechter Bereich auf der Seite (0 bis 1).
    let range: ClosedRange<Double>
    /// Laufende Nummern der Zeilen darin, ab 1, über alle Seiten gezählt.
    let lines: ClosedRange<Int>
}

/// Teilt die Notenzeilen aller Seiten so auf, wie sie bei gegebener Höhe zusammen zu sehen sind. Ohne Ansicht, damit es prüfbar ist.
enum SheetPaging {
    struct Page {
        let staves: SheetStaves
        /// Höhe der ganzen Seite, wenn ihre Notenlinien die Breite füllen.
        let height: CGFloat
    }

    /// Immer ganze Zeilen; passt schon eine nicht, steht sie allein (und wird kleiner gezeigt).
    static func stretches(_ pages: [Page], limit: CGFloat) -> [SheetStretch] {
        var out: [SheetStretch] = []
        var number = 1
        for (index, page) in pages.enumerated() {
            var start = 0
            let systems = page.staves.systems
            while start < systems.count {
                var end = start
                while end + 1 < systems.count, CGFloat(systems[end + 1].upperBound - systems[start].lowerBound) * page.height <= limit { end += 1 }
                out.append(SheetStretch(page: index, range: systems[start].lowerBound...systems[end].upperBound, lines: (number + start)...(number + end)))
                start = end + 1
            }
            number += systems.count
        }
        return out
    }

    /// Alle Zeilen einer Seite zusammen.
    static func whole(_ staves: SheetStaves) -> ClosedRange<Double> {
        (staves.systems.first?.lowerBound ?? 0)...(staves.systems.last?.upperBound ?? 1)
    }
}
