import SwiftUI

/// Namen aller Planeten rund um das Geburtsrad, ohne Oberfläche und darum prüfbar. Die Namen stehen außen in der Reihenfolge der Planeten,
/// jeder Punkt behält seinen gerechneten Winkel. Stehen Planeten eng beieinander, rücken Punkte nach innen und Namen auseinander; eine
/// kurze Linie führt vom Punkt zum Namen, ohne eine andere zu kreuzen. Alle Maße sind Punkte auf dem Bildschirm, (0, 0) ist die Mitte des Rads.
struct WheelNames {
    struct Item {
        let body: Planet
        /// Bogenmaß, gegen den Uhrzeigersinn ab rechts.
        let angle: Double
        let text: String

        var isBig: Bool { body == .sun || body == .moon }
    }

    struct Place {
        let body: Planet
        let dot: CGPoint
        let rect: CGRect
        /// Ende der Linie am Namen.
        let end: CGPoint
    }

    /// Halbmesser der Scheibe mit Namen; außen herum bleibt Platz für die Schrift. Gilt für 393 pt Breite.
    static let disc: CGFloat = 118
    /// So weit bleiben die Namen von der Mitte weg.
    private static let reach: CGFloat = 127
    /// Mehr Platz ist links und rechts der Mitte nicht.
    static let halfWidth: CGFloat = 192
    /// Abstände der Punkte von der Mitte, von außen nach innen.
    private static let rings: [CGFloat] = [106, 94, 82, 70]

    private(set) var places: [Place] = []
    private(set) var fontSize: CGFloat = 14

    static func font(_ size: CGFloat, _ body: Planet) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: body == .sun || body == .moon ? .semibold : .regular)
    }

    /// `wish`: gewünschte Schriftgröße; wird es eng, nimmt das Rad eine kleinere, aber keine unter 11.
    init(items: [Item], scale: CGFloat, hasHorizon: Bool, wish: CGFloat) {
        guard !items.isEmpty else { return }
        var sizes: [CGFloat] = [wish]
        for size: CGFloat in [18, 17, 16, 15, 14, 13, 12, 11] where size * scale < wish { sizes.append(size * scale) }
        var rects: [CGRect] = []
        for size in sizes {
            fontSize = size
            rects = Self.rects(items, boxes: Self.boxes(items, size), scale: scale, hasHorizon: hasHorizon)
            if Self.isClean(rects, scale: scale) { break }
        }
        let dots = Self.dots(items, rects: rects, scale: scale)
        for i in items.indices {
            let end = Self.nearest(dots[i], in: rects[i])
            places.append(Place(body: items[i].body, dot: dots[i], rect: rects[i], end: end))
        }
    }

    private static func boxes(_ items: [Item], _ size: CGFloat) -> [CGSize] {
        items.map { item in
            let box = (item.text as NSString).size(withAttributes: [.font: font(size, item.body)])
            return CGSize(width: box.width + 4, height: box.height)
        }
    }

    // MARK: Namen

    /// Mit Horizont bleibt jeder Name auf der Seite seines Punkts.
    private enum Side { case above, below, free }

    /// Stellen der Namen: nah am eigenen Winkel, Nachbarn so weit auseinander, dass sich nichts verdeckt.
    private static func rects(_ items: [Item], boxes: [CGSize], scale: CGFloat, hasHorizon: Bool) -> [CGRect] {
        var out = [CGRect](repeating: .zero, count: items.count)
        var groups: [(side: Side, members: [Int])] = []
        if hasHorizon {
            groups.append((side: .above, members: items.indices.filter { sin(items[$0].angle) > 0 }))
            groups.append((side: .below, members: items.indices.filter { sin(items[$0].angle) <= 0 }))
        } else {
            groups.append((side: .free, members: Array(items.indices)))
        }
        for group in groups {
            let order = group.members.sorted { turn(items[$0].angle) < turn(items[$1].angle) }
            var at: [Double] = order.map { turn(items[$0].angle) }
            let low: Double = group.side == .below ? .pi : 0
            let high: Double = group.side == .above ? .pi : 2 * .pi
            for _ in 0..<600 {
                var now: [CGRect] = []
                for (k, i) in order.enumerated() { now.append(rect(at[k], boxes[i], scale: scale, side: group.side)) }
                var moved = false
                for k in order.indices {
                    var next = k + 1
                    if next == order.count {
                        guard group.side == .free, order.count > 2 else { continue }
                        next = 0
                    }
                    guard touches(now[k], now[next]) else { continue }
                    moved = true
                    at[k] -= 0.012
                    at[next] += 0.012
                    if group.side != .free {
                        at[k] = max(low, at[k])
                        at[next] = min(high, at[next])
                    }
                }
                if !moved { break }
            }
            for (k, i) in order.enumerated() { out[i] = rect(at[k], boxes[i], scale: scale, side: group.side) }
        }
        return out
    }

    /// Winkel zwischen 0 und 2π.
    private static func turn(_ angle: Double) -> Double {
        let rest = angle.truncatingRemainder(dividingBy: 2 * .pi)
        return rest < 0 ? rest + 2 * .pi : rest
    }

    /// Die Schrift liegt in dieser Richtung und berührt den Kreis `reach` gerade von außen.
    private static func rect(_ angle: Double, _ box: CGSize, scale: CGFloat, side: Side) -> CGRect {
        let dx = CGFloat(cos(angle)), dy = -CGFloat(sin(angle)), far = reach * scale
        func at(_ distance: CGFloat) -> CGRect {
            CGRect(x: dx * distance - box.width / 2, y: dy * distance - box.height / 2, width: box.width, height: box.height)
        }
        var low = far, high = far + (box.width + box.height) / 2 + 2
        for _ in 0..<16 {
            let middle = (low + high) / 2
            let p = nearest(.zero, in: at(middle))
            if hypot(p.x, p.y) < far { low = middle } else { high = middle }
        }
        var out = at(high)
        switch side {
        case .above: out.origin.y = min(out.origin.y, -9 * scale - box.height)
        case .below: out.origin.y = max(out.origin.y, 9 * scale)
        case .free: break
        }
        return out
    }

    private static func touches(_ a: CGRect, _ b: CGRect) -> Bool { a.insetBy(dx: -6, dy: -2).intersects(b) }

    private static func isClean(_ rects: [CGRect], scale: CGFloat) -> Bool {
        for (i, rect) in rects.enumerated() {
            if max(abs(rect.minX), abs(rect.maxX)) > halfWidth * scale { return false }
            for other in rects[(i + 1)...] where rect.insetBy(dx: -2, dy: 0).intersects(other) { return false }
        }
        return true
    }

    // MARK: Punkte

    /// Punkte im echten Winkel. Welcher nach innen rückt, entscheidet die Summe aus Kreuzungen, zu engen Punkten und langen Linien.
    private static func dots(_ items: [Item], rects: [CGRect], scale: CGFloat) -> [CGPoint] {
        func spot(_ i: Int, _ ring: CGFloat) -> CGPoint {
            let r = ring * scale
            return CGPoint(x: r * CGFloat(cos(items[i].angle)), y: -r * CGFloat(sin(items[i].angle)))
        }
        var dots = items.indices.map { spot($0, rings[0]) }
        var best = cost(dots, items, rects, scale)
        for _ in 0..<6 {
            var changed = false
            for i in items.indices {
                for ring in rings {
                    let old = dots[i]
                    dots[i] = spot(i, ring)
                    let now = cost(dots, items, rects, scale)
                    if now < best - 0.01 {
                        best = now
                        changed = true
                    } else {
                        dots[i] = old
                    }
                }
            }
            // Zwei zugleich: löst, was einer allein nicht löst.
            for i in items.indices {
                for j in 0..<i {
                    for first in rings {
                        for second in rings {
                            let old = (dots[i], dots[j])
                            dots[i] = spot(i, first)
                            dots[j] = spot(j, second)
                            let now = cost(dots, items, rects, scale)
                            if now < best - 0.01 {
                                best = now
                                changed = true
                            } else {
                                (dots[i], dots[j]) = old
                            }
                        }
                    }
                }
            }
            if !changed { break }
        }
        return dots
    }

    private static func cost(_ dots: [CGPoint], _ items: [Item], _ rects: [CGRect], _ scale: CGFloat) -> CGFloat {
        var sum: CGFloat = 0
        var ends: [CGPoint] = []
        for i in dots.indices { ends.append(nearest(dots[i], in: rects[i])) }
        for i in dots.indices {
            sum += hypot(ends[i].x - dots[i].x, ends[i].y - dots[i].y) / scale * 0.02
            for j in dots.indices where j != i {
                let room: CGFloat = items[j].isBig ? 9 : 7.5
                let away = distance(dots[j], dots[i], ends[i]) / scale
                sum += 4 * max(0, room - away)
                guard j < i else { continue }
                if crosses(dots[i], ends[i], dots[j], ends[j]) { sum += 40 }
                let need: CGFloat = items[i].isBig || items[j].isBig ? 11 : 9
                let apart = hypot(dots[i].x - dots[j].x, dots[i].y - dots[j].y) / scale
                sum += 30 * max(0, need - apart)
            }
        }
        return sum
    }

    static func nearest(_ p: CGPoint, in rect: CGRect) -> CGPoint {
        CGPoint(x: min(max(p.x, rect.minX), rect.maxX), y: min(max(p.y, rect.minY), rect.maxY))
    }

    static func distance(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx = b.x - a.x, dy = b.y - a.y
        let length: CGFloat = dx * dx + dy * dy
        guard length > 0 else { return hypot(p.x - a.x, p.y - a.y) }
        let along: CGFloat = (p.x - a.x) * dx + (p.y - a.y) * dy
        let t = min(1, max(0, along / length))
        return hypot(a.x + t * dx - p.x, a.y + t * dy - p.y)
    }

    /// Schneiden sich die Strecken a–b und c–d?
    static func crosses(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> Bool {
        func side(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> CGFloat {
            let first: CGFloat = (q.x - p.x) * (r.y - p.y)
            let second: CGFloat = (q.y - p.y) * (r.x - p.x)
            return first - second
        }
        let one = side(a, b, c) * side(a, b, d), two = side(c, d, a) * side(c, d, b)
        return one < 0 && two < 0
    }

    // MARK: Kleine Scheibe

    /// Punkte ohne Namen, für die kleine Scheibe: im echten Winkel, enge Nachbarn auf verschiedenen Ringen, damit keiner den anderen verdeckt.
    static func smallDots(_ items: [Item], radius: CGFloat, size: (Bool) -> CGFloat) -> [CGPoint] {
        var out = [CGPoint](repeating: .zero, count: items.count)
        var placed: [Int] = []
        let order = items.indices.filter { items[$0].isBig } + items.indices.filter { !items[$0].isBig }
        for i in order {
            var widest = -CGFloat.infinity
            for ring: CGFloat in [0.8, 0.62, 0.44, 0.28] {
                let r = radius * ring
                let p = CGPoint(x: r * CGFloat(cos(items[i].angle)), y: -r * CGFloat(sin(items[i].angle)))
                var gap = CGFloat.infinity
                for j in placed {
                    let touch = size(items[i].isBig) + size(items[j].isBig)
                    gap = min(gap, hypot(out[j].x - p.x, out[j].y - p.y) - touch)
                }
                if gap > widest {
                    widest = gap
                    out[i] = p
                }
                if gap >= 2 { break }
            }
            placed.append(i)
        }
        return out
    }
}

extension WheelNames {
    static func items(_ chart: NatalChart) -> [Item] {
        DailyReading.bodies.compactMap { body in
            guard let longitude = chart.reliable[body]?.longitude else { return nil }
            return Item(body: body, angle: WheelLayout.angle(longitude, ascendant: chart.ascendant ?? 0), text: TransitText.body(body))
        }
    }

    init(chart: NatalChart, scale: CGFloat) {
        let wish = min(InkFont.scaled(14), 14 * 1.4) * scale
        self.init(items: Self.items(chart), scale: scale, hasHorizon: chart.ascendant != nil, wish: wish)
    }
}

/// Merkt sich die letzte Verteilung: Beim Antippen und Neuzeichnen wird nicht noch einmal gesucht.
final class WheelNamesMemo {
    private var key = ""
    private var names: WheelNames?

    func names(_ chart: NatalChart, scale: CGFloat) -> WheelNames {
        let parts = WheelNames.items(chart).map { "\($0.text)\($0.angle)" }
        let now = parts.joined() + "\(scale) \(InkFont.scaled(14)) \(chart.ascendant ?? -1)"
        if let names, now == key { return names }
        let fresh = WheelNames(chart: chart, scale: scale)
        key = now
        names = fresh
        return fresh
    }
}
