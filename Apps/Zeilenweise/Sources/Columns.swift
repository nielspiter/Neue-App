import Foundation

/// Stehen auf gleicher Höhe mehrere Spalten nebeneinander? Die Ränder der Auswertung sind geschätzt und dienen nur dazu, die Nachbarspalte
/// zu erkennen. Getrennt wird an der Lücke zwischen den Spalten, nie am genannten Wert: Von der eigenen Zeile fehlt so kein Buchstabe.
struct ColumnPlace: Hashable, Sendable {
    /// Genannter Teil der Breite.
    let own: ClosedRange<Double>
    /// Rechter Rand der nächsten Spalte links daneben, linker Rand der nächsten rechts daneben; `nil`: Dort steht nichts.
    var before: Double?
    var after: Double?

    /// So weit können die genannten Ränder danebenliegen (Anteil der Breite).
    static let slack = 0.12

    /// Lage mehrerer Zeilen zusammen unter allen Zeilen der Seite; `nil`, wenn die Auswertung keine Ränder nennt.
    static func of(_ lines: [ReadLine], in all: [ReadLine]) -> ColumnPlace? {
        let spans = lines.compactMap(\.span)
        guard let first = lines.first, spans.count == lines.count, let from = spans.map(\.lowerBound).min(), let to = spans.map(\.upperBound).max(),
              let top = lines.map(\.top).min(), let bottom = lines.map(\.bottom).max() else { return nil }
        var place = ColumnPlace(own: from...to)
        let ids = Set(lines.map(\.id))
        for other in all where other.page == first.page && !ids.contains(other.id) {
            guard let span = other.span else { continue }
            let height = min(bottom, other.bottom) - max(top, other.top)
            guard height > 0.2 * min(bottom - top, other.bottom - other.top) else { continue }
            // Zeilen derselben Spalte liegen übereinander, auch wenn sich ihre Höhen ein wenig überschneiden.
            let shared = min(to, span.upperBound) - max(from, span.lowerBound)
            guard shared < 0.5 * min(to - from, span.upperBound - span.lowerBound) else { continue }
            if span.lowerBound + span.upperBound > from + to {
                place.after = min(place.after ?? 1, span.lowerBound)
            } else {
                place.before = max(place.before ?? 0, span.upperBound)
            }
        }
        return place
    }

    /// Der eigene Teil der Breite, an den Lücken getrennt. `inked`: Steht in dieser Spalte des Bilds Tinte? Ohne Nachbarn die ganze Breite.
    /// `isSure`: Neben jeder Nachbarspalte war eine deutliche Lücke da; sonst bleibt diese Seite ganz stehen.
    func part(of inked: [Bool]) -> (range: ClosedRange<Double>, isSure: Bool) {
        let left = before.flatMap { Self.cut(inked, between: $0, and: own.lowerBound) }
        let right = after.flatMap { Self.cut(inked, between: own.upperBound, and: $0) }
        let from = left ?? 0, to = right ?? 1
        guard from < to else { return (0...1, false) }
        return (from...to, (before == nil || left != nil) && (after == nil || right != nil))
    }

    /// Reicht die Schrift ungefähr so weit wie genannt? Sonst fehlt in der Lesung etwas, das daneben steht.
    func fits(from start: Double, to end: Double) -> Bool { start >= own.lowerBound - Self.slack && end <= own.upperBound + Self.slack }

    /// Mitte der Lücke zwischen zwei Spalten; `nil`, wenn keine deutlich breiter ist als die übrigen.
    private static func cut(_ inked: [Bool], between one: Double, and two: Double) -> Double? {
        let count = Double(inked.count), middle = (one + two) / 2
        let from = min(one, two) - slack, to = max(one, two) + slack
        // Eine Linie der Tabelle steht mitten in der Lücke und teilt sie nicht.
        let thin = max(1, Int(count * 0.006))
        var gaps: [[Range<Int>]] = []
        var i = 0
        while i < inked.count {
            guard !inked[i] else { i += 1; continue }
            var end = i
            while end < inked.count, !inked[end] { end += 1 }
            if let last = gaps.last?.last, i - last.upperBound <= thin { gaps[gaps.count - 1].append(i..<end) } else { gaps.append([i..<end]) }
            i = end
        }
        // Der leere Rand der Seite ist keine Lücke zwischen Spalten.
        let found = gaps.compactMap { pieces -> (width: Double, place: Double)? in
            let inner = pieces.filter { $0.lowerBound > 0 && $0.upperBound < inked.count }
            guard let first = inner.first, let last = inner.last else { return nil }
            let start = Double(first.lowerBound) / count, end = Double(last.upperBound) / count
            guard end > from, start < to else { return nil }
            func away(_ piece: Range<Int>) -> Double { abs(Double(piece.lowerBound + piece.upperBound) / 2 / count - middle) }
            guard let piece = inner.min(by: { away($0) < away($1) }) else { return nil }
            return (end - start, Double(piece.lowerBound + piece.upperBound) / 2 / count)
        }
        .sorted { $0.width > $1.width }
        guard let best = found.first, best.width >= 0.012 else { return nil }
        if found.count > 1, found[1].width > 0.8 * best.width { return nil }
        return best.place
    }
}
