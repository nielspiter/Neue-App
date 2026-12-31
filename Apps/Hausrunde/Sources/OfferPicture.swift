import CoreGraphics
import Foundation
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`): Linien ohne Oberfläche, in den Tests geprüft.

/// Kleinstes Rechteck um eine Linie und die Fläche darin.
enum PointBox {
    static func of(_ points: [CGPoint]) -> CGRect? {
        guard let first = points.first else { return nil }
        var low = first, high = first
        for p in points {
            low = CGPoint(x: min(low.x, p.x), y: min(low.y, p.y))
            high = CGPoint(x: max(high.x, p.x), y: max(high.y, p.y))
        }
        return CGRect(x: low.x, y: low.y, width: high.x - low.x, height: high.y - low.y)
    }

    /// Fläche in einer geschlossenen Linie.
    static func area(_ ring: [CGPoint]) -> CGFloat {
        var sum: CGFloat = 0
        for i in ring.indices {
            let a = ring[i], b = ring[(i + 1) % ring.count]
            sum += a.x * b.y - b.x * a.y
        }
        return abs(sum) / 2
    }
}

/// „Ist das deine neue Runde?“ als Bild: die Runde mit ihrer Bestzeit in Grün, darin die anders gelaufenen Male.
struct OfferPicture: Equatable, Sendable {
    /// Breite der beiden Zeilen in der Mitte („3-mal 6,9 km“ in 30 pt, „statt 7,4 km“ in 17 pt).
    struct Words: Equatable, Sendable {
        var head: CGFloat
        var tail: CGFloat
        /// Größte Schrift der ersten Zeile.
        var size: CGFloat = 30
    }

    var old: [CGPoint] = []
    var new: [[CGPoint]] = []
    var isClosed = true
    /// Platz der Wörter; nil: Sie passen nicht hinein und stehen darunter.
    var words: CGRect?
    var headSize: CGFloat = 0
    var tailSize: CGFloat { headSize < 23 ? 15 : 17 }

    static func make(old: [GeoPoint], new: [GeoPoint], count: Int, size: CGSize, tilt: CGFloat, words: Words) -> OfferPicture {
        var out = OfferPicture()
        guard let first = old.first, let last = old.last, old.count > 1, new.count > 1 else { return out }
        out.isClosed = first.distance(to: last) <= RouteMatcher.endpointTolerance
        // Luft für die Ringe außen, bei offenen Strecken für die Linien darüber.
        let side: CGFloat = out.isClosed ? 20 : 8, above: CGFloat = out.isClosed ? 20 : 28
        let room = CGSize(width: size.width - 2 * side, height: (size.height - 2 * above) / tilt)
        guard room.width > 20, room.height > 20, let place = RouteGlyph.projector(old + new, in: room, inset: 0) else { return out }
        func flat(_ shape: [GeoPoint]) -> [CGPoint] {
            let kept = RingPicture.thinned(shape, most: 240)
            return kept.map { i in
                let p = place(shape[i])
                return CGPoint(x: p.x + side, y: p.y * tilt + above)
            }
        }
        let known = flat(old), run = flat(new), shown = min(3, max(1, count))
        guard out.isClosed else {
            out.old = known
            out.new = (0..<shown).map { i in run.map { p in CGPoint(x: p.x, y: p.y - 7 - 6 * CGFloat(i)) } }
            return out
        }
        // Jede Linie liegt überall mindestens 4 pt außerhalb der vorigen, die Runde selbst ganz außen.
        let grid = RingGrid(RingField(run, closed: true), levels: 12.5...(0.5 + 4 * Double(shown) + 12), cell: 5)
        out.new = (0..<shown).reversed().map { i in grid.ring(radius: 0.5 + 4 * Double(i), round: 12) }
        let edge = 7.5 + 4 * Double(shown - 1)
        out.old = RingGrid(RingField(known, closed: true), levels: (edge + 20)...(edge + 20), cell: 6).ring(radius: edge, round: 20)
        out.findRoom(words)
        return out
    }

    /// Sucht die größte Schrift, die ganz im innersten Ring Platz hat, möglichst in der Mitte.
    private mutating func findRoom(_ text: Words) {
        guard let ring = new.last, let box = PointBox.of(ring), let first = ring.first else { return }
        // `new` steht von außen nach innen.
        let line = ring + [first]
        for size in [text.size, 30, 26, 23, 21, 19, 17] as [CGFloat] where size <= text.size {
            let small: CGFloat = size < 23 ? 15 : 17
            let width: CGFloat = max(text.head * size / 30, text.tail * small / 17), height: CGFloat = 1.15 * size + 1.2 * small
            var best: (away: CGFloat, box: CGRect)?
            for across in stride(from: CGFloat(0.3), through: 0.7, by: 0.05) {
                for down in stride(from: CGFloat(0.3), through: 0.7, by: 0.05) {
                    let x: CGFloat = box.minX + across * box.width, y: CGFloat = box.minY + down * box.height
                    let found = CGRect(x: x - width / 2, y: y - height / 2, width: width, height: height)
                    let away: CGFloat = hypot(x - box.midX, y - box.midY)
                    guard away < best?.away ?? .infinity, Self.isInside(CGPoint(x: x, y: y), ring), RouteRace.gap(found, line) >= 5 else { continue }
                    best = (away: away, box: found)
                }
            }
            if let best {
                words = best.box
                headSize = size
                return
            }
        }
    }

    static func isInside(_ p: CGPoint, _ ring: [CGPoint]) -> Bool {
        var inside = false
        for i in ring.indices {
            let a = ring[i], b = ring[(i + 1) % ring.count]
            guard (a.y <= p.y) != (b.y <= p.y) else { continue }
            let x: CGFloat = a.x + (b.x - a.x) * (p.y - a.y) / (b.y - a.y)
            if x > p.x { inside.toggle() }
        }
        return inside
    }

    /// Teilt „3-mal 6,9 km statt 7,4 km.“ nach der neuen Länge in zwei Zeilen; nil, wenn der Satz in einer Sprache anders gebaut ist.
    static func lines(_ sentence: String, after length: String) -> (head: String, tail: String)? {
        guard let range = sentence.range(of: length) else { return nil }
        let head = String(sentence[..<range.upperBound])
        let tail = sentence[range.upperBound...].trimmingCharacters(in: CharacterSet(charactersIn: " ."))
        return tail.isEmpty ? nil : (head: head, tail: tail)
    }
}
