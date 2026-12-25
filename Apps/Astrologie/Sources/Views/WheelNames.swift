import SwiftUI

/// Namen aller Planeten im Geburtsrad, ohne Oberfläche und darum prüfbar. Jeder Punkt behält seinen gerechneten Winkel; stehen Planeten
/// eng beieinander, rücken Punkte nach innen, die Namen fächern auf und eine Linie führt vom Punkt zum Namen. Alle Maße sind Punkte auf
/// dem Bildschirm, (0, 0) ist die Mitte des Rads.
struct WheelNames {
    struct Item {
        let body: Planet
        /// Bogenmaß, gegen den Uhrzeigersinn ab rechts.
        let angle: Double
        let text: String
    }

    struct Place {
        let body: Planet
        let dot: CGPoint
        let rect: CGRect
        /// Ende der Linie am Namen.
        let end: CGPoint
    }

    private(set) var places: [Place] = []
    private(set) var fontSize: CGFloat = 14

    static func font(_ size: CGFloat, _ body: Planet) -> UIFont {
        UIFont.systemFont(ofSize: size, weight: body == .sun || body == .moon ? .semibold : .regular)
    }

    /// `wish`: gewünschte Schriftgröße; wird es eng, nimmt das Rad eine kleinere, aber keine unter 11.
    init(items: [Item], scale: CGFloat, hasHorizon: Bool, wish: CGFloat) {
        guard !items.isEmpty else { return }
        let dots = Self.dots(items, scale: scale)
        var sizes: [CGFloat] = [wish]
        for size: CGFloat in [14, 13, 12, 11] where size * scale < wish { sizes.append(size * scale) }
        var best = Try()
        best.cost = .infinity
        for size in sizes {
            let solver = Solver(items: items, dots: dots, boxes: Self.boxes(items, size), scale: scale, hasHorizon: hasHorizon)
            let result = solver.best(anywhere: false)
            if result.cost < best.cost {
                best = result
                fontSize = size
            }
            if result.cost < Self.crossing { break }
        }
        if best.places.count < items.count, let smallest = sizes.last {
            let solver = Solver(items: items, dots: dots, boxes: Self.boxes(items, smallest), scale: scale, hasHorizon: hasHorizon)
            best = solver.best(anywhere: true)
            fontSize = smallest
        }
        places = best.places
    }

    private static func boxes(_ items: [Item], _ size: CGFloat) -> [CGSize] {
        items.map { item in
            let box = (item.text as NSString).size(withAttributes: [.font: font(size, item.body)])
            return CGSize(width: box.width + 4, height: box.height)
        }
    }

    /// Punkte im echten Winkel; Sonne und Mond zuerst, wer ihnen zu nahe kommt, rückt nach innen.
    static func dots(_ items: [Item], scale: CGFloat) -> [CGPoint] {
        func isBig(_ i: Int) -> Bool { items[i].body == .sun || items[i].body == .moon }
        let byAngle = items.indices.sorted { items[$0].angle < items[$1].angle }
        var out = [CGPoint](repeating: .zero, count: items.count)
        var placed: [CGPoint] = []
        for i in byAngle.filter(isBig) + byAngle.filter({ !isBig($0) }) {
            var dot = CGPoint.zero
            for ring: CGFloat in [130, 117, 104] {
                let r = ring * scale
                dot = CGPoint(x: r * CGFloat(cos(items[i].angle)), y: -r * CGFloat(sin(items[i].angle)))
                if placed.allSatisfy({ hypot($0.x - dot.x, $0.y - dot.y) >= 11 * scale }) { break }
            }
            out[i] = dot
            placed.append(dot)
        }
        return out
    }

    fileprivate static let crossing: CGFloat = 400
    fileprivate static let missing: CGFloat = 10_000

    fileprivate struct Try {
        var places: [Place] = []
        var cost: CGFloat = 0
    }

    /// Sucht zu einer Schriftgröße die beste Verteilung: Namen nacheinander setzen, in mehreren Reihenfolgen, die günstigste gewinnt.
    fileprivate struct Solver {
        let items: [Item]
        let dots: [CGPoint]
        let boxes: [CGSize]
        let scale: CGFloat
        let hasHorizon: Bool

        func best(anywhere: Bool) -> Try {
            var best = Try()
            best.cost = .infinity
            for order in orders() {
                let result = place(order, anywhere: anywhere)
                if result.cost < best.cost { best = result }
                if best.cost < CGFloat(items.count) * 30 * scale { break }
            }
            return best
        }

        private func orders() -> [[Int]] {
            let around = items.indices.sorted { items[$0].angle < items[$1].angle }
            func crowd(_ i: Int) -> Double {
                var sum = 0.0
                for j in items.indices where j != i {
                    let d = items[j].angle - items[i].angle
                    sum += exp(-6 * abs(atan2(sin(d), cos(d))))
                }
                return sum
            }
            let crowds = items.indices.map(crowd)
            var out: [[Int]] = [around, Array(around.reversed())]
            out.append(items.indices.sorted { crowds[$0] > crowds[$1] })
            out.append(items.indices.sorted { abs(dots[$0].y) > abs(dots[$1].y) })
            out.append(items.indices.sorted { abs(dots[$0].y) < abs(dots[$1].y) })
            for k in stride(from: 2, to: items.count, by: 2) {
                let head = Array(around[..<k]), tail = Array(around[k...])
                out.append(tail + head)
                out.append(Array(head.reversed()) + Array(tail.reversed()))
            }
            return out
        }

        private func place(_ order: [Int], anywhere: Bool) -> Try {
            var result = Try()
            var left: [Int] = []
            for i in order {
                if let found = nearPlace(i, result.places) {
                    result.places.append(found.place)
                    result.cost += found.cost
                } else {
                    left.append(i)
                }
            }
            for i in left {
                if anywhere, let spot = anyPlace(i, result.places) {
                    result.places.append(spot)
                    result.cost += WheelNames.crossing
                } else {
                    result.cost += WheelNames.missing
                }
            }
            return result
        }

        /// Platz in der Nähe des Punkts, ohne dass Namen, Punkte und Linien sich verdecken.
        private func nearPlace(_ i: Int, _ placed: [Place]) -> (place: Place, cost: CGFloat)? {
            let dot = dots[i], box = boxes[i]
            var best: (place: Place, cost: CGFloat)?
            for step in 0...48 {
                let turn = Double((step + 1) / 2 * 5) * (step % 2 == 0 ? 1 : -1)
                let angle = items[i].angle + turn * .pi / 180
                for ring in stride(from: CGFloat(108), through: 12, by: -8) {
                    let r = ring * scale
                    let x = r * CGFloat(cos(angle)), y = -r * CGFloat(sin(angle))
                    var rect = CGRect(x: x - box.width / 2, y: y - box.height / 2, width: box.width, height: box.height)
                    if hasHorizon {
                        // Ein Name bleibt ganz auf der Seite seines Punkts.
                        if dot.y < 0 { rect.origin.y = min(rect.origin.y, -3 * scale - box.height) } else { rect.origin.y = max(rect.origin.y, 3 * scale) }
                    }
                    let end = Self.nearest(dot, in: rect)
                    var cost = hypot(end.x - dot.x, end.y - dot.y) + CGFloat(abs(turn)) * 0.5
                    if let best, cost >= best.cost { continue }
                    guard fits(rect, reach: 121), isClear(rect, of: placed, gap: 2) else { continue }
                    if placed.contains(where: { Self.crosses(dot, end, $0.rect) || Self.crosses($0.dot, $0.end, rect) }) { continue }
                    for other in placed where Self.crosses(dot, end, other.dot, other.end) { cost += WheelNames.crossing }
                    for (j, other) in dots.enumerated() where j != i && Self.distance(other, dot, end) < 6.5 * scale { cost += 60 }
                    if let best, cost >= best.cost { continue }
                    best = (place: Place(body: items[i].body, dot: dot, rect: rect, end: end), cost: cost)
                }
            }
            return best
        }

        /// Notlösung bei sehr engen Gruppen: der nächste freie Platz in derselben Hälfte.
        private func anyPlace(_ i: Int, _ placed: [Place]) -> Place? {
            let dot = dots[i], box = boxes[i]
            var best: Place?
            var shortest = CGFloat.infinity
            for column in -15...15 {
                for line in -30...30 {
                    let x = CGFloat(column * 8) * scale, y = CGFloat(line * 4) * scale
                    let rect = CGRect(x: x - box.width / 2, y: y - box.height / 2, width: box.width, height: box.height)
                    let isWrongSide: Bool = dot.y < 0 ? (rect.maxY > -3 * scale) : (rect.minY < 3 * scale)
                    if hasHorizon && isWrongSide { continue }
                    let end = Self.nearest(dot, in: rect), length = hypot(end.x - dot.x, end.y - dot.y)
                    guard length < shortest, fits(rect, reach: 124) else { continue }
                    if placed.contains(where: { $0.rect.insetBy(dx: -1, dy: -1).intersects(rect) }) { continue }
                    shortest = length
                    best = Place(body: items[i].body, dot: dot, rect: rect, end: end)
                }
            }
            return best
        }

        /// Im Rad und nicht auf der Mitte.
        private func fits(_ rect: CGRect, reach: CGFloat) -> Bool {
            let far = hypot(max(abs(rect.minX), abs(rect.maxX)), max(abs(rect.minY), abs(rect.maxY)))
            let near = Self.nearest(.zero, in: rect)
            return far <= reach * scale && hypot(near.x, near.y) >= 10 * scale
        }

        private func isClear(_ rect: CGRect, of placed: [Place], gap: CGFloat) -> Bool {
            for dot in dots {
                let p = Self.nearest(dot, in: rect)
                if hypot(p.x - dot.x, p.y - dot.y) < 8 * scale { return false }
            }
            let wide = rect.insetBy(dx: -gap, dy: -gap)
            return !placed.contains { $0.rect.intersects(wide) }
        }

        static func nearest(_ p: CGPoint, in rect: CGRect) -> CGPoint {
            CGPoint(x: min(max(p.x, rect.minX), rect.maxX), y: min(max(p.y, rect.minY), rect.maxY))
        }

        static func distance(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint) -> CGFloat {
            let dx = b.x - a.x, dy = b.y - a.y, length = dx * dx + dy * dy
            let t = length > 0 ? min(1, max(0, ((p.x - a.x) * dx + (p.y - a.y) * dy) / length)) : 0
            return hypot(a.x + t * dx - p.x, a.y + t * dy - p.y)
        }

        static func crosses(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> Bool {
            func side(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> CGFloat { (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x) }
            return side(a, b, c) * side(a, b, d) < 0 && side(c, d, a) * side(c, d, b) < 0
        }

        static func crosses(_ a: CGPoint, _ b: CGPoint, _ rect: CGRect) -> Bool {
            if rect.contains(a) || rect.contains(b) { return true }
            let topLeft = CGPoint(x: rect.minX, y: rect.minY), bottomRight = CGPoint(x: rect.maxX, y: rect.maxY)
            let topRight = CGPoint(x: rect.maxX, y: rect.minY), bottomLeft = CGPoint(x: rect.minX, y: rect.maxY)
            return crosses(a, b, topLeft, bottomRight) || crosses(a, b, topRight, bottomLeft)
        }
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
