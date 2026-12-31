import CoreGraphics
import Foundation

// Der Ringstapel der neuen Gestaltung (`LookVariant.bold`): Auswahl der Läufe, Höhen und Linien ohne Oberfläche, in den Tests geprüft.

/// Ein Lauf im Stapel.
struct StackRun: Equatable, Sendable {
    var id: UUID
    var time: TimeInterval
    var isBest = false
    var isLast = false

    /// Welche Läufe Ringe bekommen, von der Bestzeit unten bis zum langsamsten oben. `whole`: nur ganze Runden, neueste zuerst; eine Abkürzung
    /// oder ein Umweg hat keinen vergleichbaren Platz. Bestzeit und letzter Lauf sind immer dabei, dazu die neuesten bis `most`.
    static func picked(_ whole: [StackRun], most: Int) -> [StackRun] {
        guard let best = whole.first(where: { $0.isBest }) else { return [] }
        var out: [StackRun] = [best]
        if let last = whole.first(where: { $0.isLast }), last.id != best.id { out.append(last) }
        for run in whole where out.count < most && !out.contains(where: { $0.id == run.id }) { out.append(run) }
        let others: [StackRun] = out.filter { $0.id != best.id }.sorted { $0.time < $1.time }
        return [best] + others
    }
}

/// Maße des Stapels je Ort.
struct StackLook: Equatable, Sendable {
    var most = 7
    /// Kleinster Höhenabstand zweier Ringe und Höhe je Sekunde.
    var gap: CGFloat = 12
    var perSecond: CGFloat = 1.05
    /// So flach liegt die Runde im Raum, und höchstens dieser Anteil der Bildhöhe gehört dem einzelnen Ring.
    var tilt: CGFloat = 0.40
    var share: CGFloat = 0.42
    /// Glättung: kleinster Radius einer Bucht und Abstand des Rings zur Strecke.
    var round: CGFloat = 40
    var out: CGFloat = 3
    /// Um so viel ist jeder höhere Ring links und rechts weiter, damit die Ränder nicht aufeinander liegen.
    var firstStep: CGFloat = 6
    var step: CGFloat = 3
    /// So nah dürfen sich zwei vordere Linien höchstens kommen; davor endet die ruhige.
    var clear: CGFloat = 4.5
    var margin: CGFloat = 5
    /// Faktor für alle Strichstärken.
    var weight: CGFloat = 1
    var points = 240
    var cell = 6.0

    static let large = StackLook()
    static let low = StackLook(gap: 10, perSecond: 0.72)
    static let mini = StackLook(most: 4, gap: 6, perSecond: 0.36, round: 12, out: 1, firstStep: 1.5, step: 1, clear: 1.8, margin: 2, weight: 0.6, points: 100, cell: 3)
}

/// Die fertig gerechneten Linien, von unten (schnell) nach oben (langsam).
struct RingStack: Equatable, Sendable {
    struct Ring: Equatable, Sendable {
        var id: UUID
        var points: [CGPoint]
        /// Geschlossen gezeichnet; von den ruhigen Ringen in der Mitte ist nur die vordere Hälfte zu sehen, wie bei einem echten Stapel.
        var isClosed: Bool
        var isBest: Bool
        var isLast: Bool
        /// Rechter Rand: Hier beginnt der Strich zum Wort.
        var edge: CGPoint
    }

    var size: CGSize
    var weight: CGFloat = 1
    var rings: [Ring] = []

    static func make(shape: [GeoPoint], runs: [StackRun], size: CGSize, look: StackLook) -> RingStack {
        var out = RingStack(size: size, weight: look.weight)
        guard let first = runs.first, let last = runs.last, shape.count > 1 else { return out }
        let laid = StackShape.laid(shape, most: look.points)
        let steps: [CGFloat] = runs.indices.map { i in i == 0 || !laid.isClosed ? 0 : look.firstStep + look.step * CGFloat(i - 1) }
        let widest: CGFloat = steps.last ?? 0
        let side: CGFloat = look.margin + widest
        let base = StackShape.flat(laid, width: size.width - 2 * side, height: look.share * size.height, look: look)
        guard let box = StackShape.box(base), box.width > 0 else { return out }

        let slower: [TimeInterval] = runs.map { max(0, $0.time - first.time) }
        let lifts = Self.lifts(slower, room: size.height - 2 * look.margin - box.height, look: look)
        let bottom: CGFloat = (size.height + box.height + (lifts.last ?? 0)) / 2
        let whole: [[CGPoint]] = runs.indices.map { i in
            let wide: CGFloat = 1 + 2 * steps[i] / box.width
            let up: CGFloat = bottom - box.maxY - lifts[i]
            return base.map { p in CGPoint(x: (p.x - box.midX) * wide + side + box.width / 2, y: p.y + up) }
        }
        let fronts: [[CGPoint]] = laid.isClosed ? whole.map { StackShape.front($0) } : whole
        for (i, run) in runs.enumerated() {
            var points: [CGPoint] = whole[i]
            let isQuiet = i > 0 && !run.isBest && !run.isLast && run.id != last.id
            if isQuiet, laid.isClosed {
                var beside: [[CGPoint]] = [fronts[i - 1]]
                if i + 1 < fronts.count { beside.append(fronts[i + 1]) }
                points = StackShape.trimmed(fronts[i], beside: beside, clear: look.clear)
            }
            guard points.count > 1, let edge = points.max(by: { $0.x < $1.x }) else { continue }
            out.rings.append(Ring(id: run.id, points: points, isClosed: laid.isClosed && !isQuiet, isBest: run.isBest, isLast: run.isLast, edge: edge))
        }
        return out
    }

    /// Höhe jedes Rings über der Bestzeit: jeder mindestens einen Abstand höher als der davor, der Rest nach den Sekunden. Ein einzelner sehr
    /// langsamer Lauf wird gekappt, sonst lägen alle anderen aufeinander.
    static func lifts(_ slower: [TimeInterval], room: CGFloat, look: StackLook) -> [CGFloat] {
        guard slower.count > 1 else { return slower.map { _ in 0 } }
        let others: [TimeInterval] = slower.dropFirst().sorted()
        let middle: TimeInterval = others[(others.count - 1) / 2]
        let most: TimeInterval = max(60, 2.5 * middle)
        let capped: [TimeInterval] = slower.map { min($0, most) }
        let top: TimeInterval = capped.max() ?? 0
        let count = CGFloat(slower.count - 1), free: CGFloat = max(0, room)
        let gap: CGFloat = min(look.gap, free / count)
        let used: CGFloat = min(free, count * gap + look.perSecond * CGFloat(top))
        let rest: CGFloat = used - count * gap
        return capped.enumerated().map { i, seconds in
            let share: CGFloat = top > 0 ? CGFloat(seconds / top) : 0
            return CGFloat(i) * gap + rest * share
        }
    }

    /// Höhen der Wörter (Mitte des Werts), von oben nach unten: jedes nah an seinem Ring, keins über einem anderen. nil: Es ist zu eng.
    static func heights(_ wanted: [CGFloat], block: CGFloat, top: CGFloat, bottom: CGFloat) -> [CGFloat]? {
        var out = wanted
        var low = top
        for i in out.indices {
            out[i] = max(out[i], low)
            low = out[i] + block
        }
        var high = bottom
        for i in out.indices.reversed() {
            out[i] = min(out[i], high)
            high = out[i] - block
        }
        guard let first = out.first else { return [] }
        return first >= top - 0.5 ? out : nil
    }
}

/// Die Strecke als liegende Form: gedreht, damit sie breiter als hoch ist, geglättet und flach.
enum StackShape {
    struct Laid: Equatable, Sendable {
        /// In Metern, y nach unten.
        var points: [CGPoint]
        /// Rundweg; sonst eine Linie von links nach rechts (von A nach B, oder hin und auf demselben Weg zurück).
        var isClosed: Bool
    }

    static func laid(_ shape: [GeoPoint], most: Int) -> Laid {
        guard let first = shape.first, let last = shape.last else { return Laid(points: [], isClosed: false) }
        let meters = 111_195.0, narrow: Double = cos(first.lat * .pi / 180)
        let all: [CGPoint] = shape.map { p in CGPoint(x: (p.lon - first.lon) * narrow * meters, y: (first.lat - p.lat) * meters) }
        var points: [CGPoint] = RingPicture.thinned(shape, most: most).map { all[$0] }
        var isClosed = first.distance(to: last) <= RouteMatcher.endpointTolerance
        if isClosed, let turn = turnaround(points) {
            // Hin und zurück liegen übereinander: Gezeichnet wird der Weg einmal.
            points = Array(points[...turn])
            isClosed = false
        }
        guard let box = box(points) else { return Laid(points: points, isClosed: isClosed) }
        if isClosed {
            if box.height > 1.4 * box.width { points = points.map { CGPoint(x: -$0.y, y: $0.x) } }
            return Laid(points: points, isClosed: true)
        }
        let angle = -direction(points), c = cos(angle), s = sin(angle)
        points = points.map { p in CGPoint(x: p.x * c - p.y * s, y: p.x * s + p.y * c) }
        return Laid(points: points, isClosed: false)
    }

    /// Wo eine reine Hin-und-zurück-Strecke umdreht; nil bei jeder anderen.
    static func turnaround(_ points: [CGPoint]) -> Int? {
        guard points.count > 4, let first = points.first else { return nil }
        func away(_ p: CGPoint) -> CGFloat { hypot(p.x - first.x, p.y - first.y) }
        guard let turn = points.indices.max(by: { away(points[$0]) < away(points[$1]) }) else { return nil }
        let share = Double(turn) / Double(points.count - 1)
        guard share > 0.3, share < 0.7 else { return nil }
        let back = Array(points[turn...]), near: CGFloat = min(45, 0.06 * away(points[turn]))
        let there: ArraySlice<CGPoint> = points[...turn]
        let same = there.filter { distance($0, to: back) <= near }.count
        return Double(same) >= 0.9 * Double(there.count) ? turn : nil
    }

    /// Richtung der größten Ausdehnung, zwischen −90° und 90°.
    static func direction(_ points: [CGPoint]) -> CGFloat {
        guard !points.isEmpty else { return 0 }
        let count = CGFloat(points.count)
        let x: CGFloat = points.reduce(0) { $0 + $1.x } / count, y: CGFloat = points.reduce(0) { $0 + $1.y } / count
        var xx: CGFloat = 0, yy: CGFloat = 0, xy: CGFloat = 0
        for p in points {
            let dx = p.x - x, dy = p.y - y
            xx += dx * dx
            yy += dy * dy
            xy += dx * dy
        }
        return 0.5 * atan2(2 * xy, xx - yy)
    }

    /// In Bildpunkten, höchstens so breit und hoch. Hohe Strecken liegen flacher, bevor sie schmaler werden.
    static func flat(_ laid: Laid, width: CGFloat, height: CGFloat, look: StackLook) -> [CGPoint] {
        guard let box = box(laid.points) else { return [] }
        let edge: CGFloat = laid.isClosed ? look.out : 0
        let wide = max(10, width - 2 * edge), high = max(4, height - 2 * edge)
        let w = max(box.width, 1), h = max(box.height, 1)
        let full: CGFloat = wide / w
        let tilt: CGFloat = min(look.tilt, max(0.28, high / (h * full)))
        let scale: CGFloat = min(full, high / (h * tilt))
        let points: [CGPoint] = laid.points.map { p in CGPoint(x: (p.x - box.minX) * scale, y: (p.y - box.minY) * scale * tilt) }
        guard laid.isClosed else { return points }
        let level = Double(look.out + look.round)
        let grid = RingGrid(RingField(points, closed: true), levels: level...level, cell: look.cell)
        let smooth = grid.ring(radius: Double(look.out), round: Double(look.round))
        return smooth.count > 8 ? smooth : points
    }

    /// Die vordere Hälfte eines Rings, vom linken zum rechten Rand.
    static func front(_ ring: [CGPoint]) -> [CGPoint] {
        guard let left = ring.indices.min(by: { ring[$0].x < ring[$1].x }), let right = ring.indices.max(by: { ring[$0].x < ring[$1].x }), left != right else { return ring }
        func way(_ from: Int, _ to: Int) -> [CGPoint] {
            var out: [CGPoint] = [ring[from]], i = from
            while i != to {
                i = (i + 1) % ring.count
                out.append(ring[i])
            }
            return out
        }
        func middle(_ points: [CGPoint]) -> CGFloat { points.reduce(0) { $0 + $1.y } / CGFloat(points.count) }
        let one = way(left, right), two = Array(way(right, left).reversed())
        return middle(one) > middle(two) ? one : two
    }

    /// Von der Mitte nach beiden Seiten, solange die Linie genug Abstand zu ihren Nachbarn hat.
    static func trimmed(_ line: [CGPoint], beside: [[CGPoint]], clear: CGFloat) -> [CGPoint] {
        guard line.count > 2 else { return line }
        func isFree(_ p: CGPoint) -> Bool { beside.allSatisfy { distance(p, to: $0) >= clear } }
        var from = line.count / 2, to = line.count / 2
        while from > 0, isFree(line[from - 1]) { from -= 1 }
        while to < line.count - 1, isFree(line[to + 1]) { to += 1 }
        return Array(line[from...to])
    }

    static func distance(_ p: CGPoint, to line: [CGPoint]) -> CGFloat {
        guard let first = line.first else { return .infinity }
        var least: CGFloat = hypot(first.x - p.x, first.y - p.y)
        for i in 1..<max(line.count, 1) {
            let a = line[i - 1], dx = line[i].x - a.x, dy = line[i].y - a.y
            let long: CGFloat = dx * dx + dy * dy
            guard long > 0 else { continue }
            let t: CGFloat = min(1, max(0, ((p.x - a.x) * dx + (p.y - a.y) * dy) / long))
            least = min(least, hypot(a.x + t * dx - p.x, a.y + t * dy - p.y))
        }
        return least
    }

    static func box(_ points: [CGPoint]) -> CGRect? {
        guard let first = points.first else { return nil }
        var low = first, high = first
        for p in points {
            low = CGPoint(x: min(low.x, p.x), y: min(low.y, p.y))
            high = CGPoint(x: max(high.x, p.x), y: max(high.y, p.y))
        }
        return CGRect(x: low.x, y: low.y, width: high.x - low.x, height: high.y - low.y)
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
        guard let ring = new.last, let box = StackShape.box(ring), let first = ring.first else { return }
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
