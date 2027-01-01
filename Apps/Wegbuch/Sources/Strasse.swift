import CoreGraphics
import Foundation

// Die Straße der neuen Gestaltung (`LookVariant.bold`): Geometrie und Anordnung ohne Oberfläche, in den Tests geprüft.
// Die Bahn liegt auf dem Boden und wird schräg von oben gezeigt; gerechnet wird auf dem Boden, gezeichnet mit `Strasse.tilt`.

/// Ein Abschnitt der gezeichneten Straße.
struct StrassenTeil: Equatable {
    /// `nil`: Hier beginnt das Buch, davor ist nichts.
    let kind: RoadKind?
    var km: Double = 0
    var label: String = ""
    /// Bekommt den Platz, der übrig ist.
    var isAnchor = false
    var isSelected = false
    /// Mindestens so lang im Verhältnis zu den anderen, auch wenn die Kilometer weniger hergeben.
    var least: Double = 0
}

/// Ein Ort mit seinem Tachostand, für das Schild an der Fuge.
struct StrassenOrt: Equatable {
    var name: String
    var stand: String
}

/// Beschriftung im Abschnitt.
struct StrassenText: Equatable {
    let center: CGPoint
    /// Drehung in Bogenmaß.
    let angle: CGFloat
    let size: CGFloat
    let box: CGRect
}

/// Schild mit Ort und Stand, durch einen Strich mit seiner Stelle verbunden.
struct StrassenSchild: Equatable {
    let place: StrassenOrt
    let point: CGPoint
    let box: CGRect
    /// Zwei Zeilen, sonst Ort und Stand nebeneinander.
    let isTall: Bool

    /// Wo der Strich das Schild trifft.
    var foot: CGPoint { Self.foot(from: point, to: box) }

    static func foot(from point: CGPoint, to box: CGRect) -> CGPoint {
        if point.y >= box.minY && point.y <= box.maxY {
            let y: CGFloat = min(max(point.y, box.minY + 12), box.maxY - 12)
            return CGPoint(x: point.x < box.minX ? box.minX : box.maxX, y: y)
        }
        let x: CGFloat = min(max(point.x, box.minX + 14), box.maxX - 14)
        return CGPoint(x: x, y: box.maxY < point.y ? box.maxY : box.minY)
    }
}

/// Verlauf der Straße in einer Fläche: unten von links nach rechts, in einer Kehre nach oben und nach links hinaus. Vor der ersten Fahrt
/// beginnt sie rechts unten und führt groß und leer nach links hinaus.
struct Strasse {
    /// Blick schräg von oben: Der Boden ist in der Höhe gestaucht.
    static let tilt: CGFloat = 0.64
    /// Dicke der Straße.
    static let depth: CGFloat = 9
    private static let turns: [CGPoint] = [
        CGPoint(x: -70, y: 378), CGPoint(x: 40, y: 369), CGPoint(x: 150, y: 366), CGPoint(x: 262, y: 362),
        CGPoint(x: 338, y: 330), CGPoint(x: 362, y: 268), CGPoint(x: 322, y: 212), CGPoint(x: 236, y: 186),
        CGPoint(x: 150, y: 166), CGPoint(x: 62, y: 128), CGPoint(x: -24, y: 92), CGPoint(x: -100, y: 66),
    ]
    private static let freshTurns: [CGPoint] = [
        CGPoint(x: 372, y: 243), CGPoint(x: 300, y: 231), CGPoint(x: 210, y: 201), CGPoint(x: 110, y: 157), CGPoint(x: 20, y: 110),
        CGPoint(x: -70, y: 60),
    ]
    /// So weit innen vom linken Bildrand ist die Straße noch nicht ganz da: Sie läuft weich aus dem Bild.
    static let fade: CGFloat = 32
    /// So weit rückt die Straße nach oben, damit ihre Kante und ihr Schatten unten nicht abgeschnitten sind.
    private static let lift: CGFloat = 8

    let size: CGSize
    /// Halbe Breite der Bahn auf dem Boden.
    let half: CGFloat
    /// Kantenlänge des Autobilds.
    let carSize: CGFloat
    /// Mittellinie auf dem Boden und der Weg bis zu jedem Punkt.
    let line: [CGPoint]
    let way: [CGFloat]

    var length: CGFloat { way.last ?? 0 }

    init(size: CGSize, isFresh: Bool = false) {
        self.size = size
        let wide: CGFloat = size.width / 402
        let points: [CGPoint]
        if isFresh {
            let tall: CGFloat = size.height / 222
            let scale: CGFloat = min(wide, tall)
            half = 50 * scale
            carSize = 196 * scale
            points = Self.freshTurns.map { CGPoint(x: $0.x * wide, y: $0.y * tall) }
        } else {
            let tall: CGFloat = size.height / 270
            let flat: CGFloat = size.height < 230 ? 0.9 : 1
            half = 32 * min(wide, 1) * flat
            carSize = 116 * wide
            let up: CGFloat = Self.lift / Self.tilt
            points = Self.turns.map { CGPoint(x: $0.x * wide, y: $0.y * tall - up) }
        }
        var line: [CGPoint] = []
        for index in 0..<(points.count - 1) {
            let a: CGPoint = points[max(index - 1, 0)]
            let b: CGPoint = points[index]
            let c: CGPoint = points[index + 1]
            let d: CGPoint = points[min(index + 2, points.count - 1)]
            for step in 0..<16 {
                let t: CGFloat = CGFloat(step) / 16
                line.append(CGPoint(x: Self.curve(a.x, b.x, c.x, d.x, t), y: Self.curve(a.y, b.y, c.y, d.y, t)))
            }
        }
        line.append(points[points.count - 1])
        var way: [CGFloat] = [0]
        for index in 1..<line.count {
            way.append(way[index - 1] + Self.distance(line[index - 1], line[index]))
        }
        self.line = line
        self.way = way
    }

    /// Catmull-Rom: läuft weich durch alle Punkte.
    private static func curve(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ t: CGFloat) -> CGFloat {
        let one: CGFloat = 2 * b + (c - a) * t
        let two: CGFloat = (2 * a - 5 * b + 4 * c - d) * t * t
        let three: CGFloat = (3 * b - a - 3 * c + d) * t * t * t
        return 0.5 * (one + two + three)
    }

    static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

    /// Punkt auf dem Boden nach `d` Punkten Weg und die Richtung dort.
    private func ground(_ d: CGFloat) -> (point: CGPoint, dx: CGFloat, dy: CGFloat) {
        let found: Int = way.firstIndex { $0 >= d } ?? (way.count - 1)
        let index: Int = max(found, 1)
        let a: CGPoint = line[index - 1]
        let b: CGPoint = line[index]
        let span: CGFloat = max(way[index] - way[index - 1], 0.001)
        let t: CGFloat = min(max((d - way[index - 1]) / span, 0), 1)
        return (CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t), b.x - a.x, b.y - a.y)
    }

    /// Stelle auf dem Bildschirm.
    func point(_ d: CGFloat) -> CGPoint {
        let spot: CGPoint = ground(d).point
        return CGPoint(x: spot.x, y: spot.y * Self.tilt)
    }

    /// Richtung auf dem Bildschirm, so gedreht, dass Schrift nie auf dem Kopf steht.
    func angle(_ d: CGFloat) -> CGFloat {
        let here = ground(d)
        var angle: CGFloat = atan2(here.dy * Self.tilt, here.dx)
        if angle > .pi / 2 { angle -= .pi }
        if angle < -.pi / 2 { angle += .pi }
        return angle
    }

    /// Umriss eines Abschnitts auf dem Bildschirm.
    func outline(from: CGFloat, to: CGFloat, half: CGFloat) -> [CGPoint] {
        let stops: [CGFloat] = [from] + way.filter { $0 > from && $0 < to } + [to]
        var left: [CGPoint] = []
        var right: [CGPoint] = []
        for d in stops {
            let here = ground(d)
            let norm: CGFloat = max(hypot(here.dx, here.dy), 0.001)
            let nx: CGFloat = -here.dy / norm * half
            let ny: CGFloat = here.dx / norm * half
            left.append(CGPoint(x: here.point.x + nx, y: (here.point.y + ny) * Self.tilt))
            right.append(CGPoint(x: here.point.x - nx, y: (here.point.y - ny) * Self.tilt))
        }
        return left + right.reversed()
    }

    /// Abstand eines Bildschirmpunkts zur Mittellinie (auf dem Boden) und wo auf dem Weg das ist.
    func nearest(_ screen: CGPoint, in range: ClosedRange<CGFloat>? = nil) -> (distance: CGFloat, at: CGFloat) {
        let x: CGFloat = screen.x
        let y: CGFloat = screen.y / Self.tilt
        var best: CGFloat = .greatestFiniteMagnitude
        var place: CGFloat = 0
        for index in 1..<line.count {
            if let range, way[index] < range.lowerBound - 40 || way[index - 1] > range.upperBound + 40 { continue }
            let a: CGPoint = line[index - 1]
            let vx: CGFloat = line[index].x - a.x
            let vy: CGFloat = line[index].y - a.y
            let square: CGFloat = max(vx * vx + vy * vy, 0.001)
            let raw: CGFloat = ((x - a.x) * vx + (y - a.y) * vy) / square
            let t: CGFloat = min(max(raw, 0), 1)
            let far: CGFloat = hypot(a.x + vx * t - x, a.y + vy * t - y)
            if far < best {
                best = far
                place = way[index - 1] + t * (way[index] - way[index - 1])
            }
        }
        return (best, place)
    }

    /// Liegt hier Straße, auch ihre Kante darunter? Genau gemessen; so prüfen die Tests die Schilder.
    func covers(_ point: CGPoint) -> Bool {
        for lift in [CGFloat(0), 5, 10] {
            let above = CGPoint(x: point.x, y: point.y - lift)
            if nearest(above).distance < half { return true }
        }
        return false
    }

    /// Quadrat, in das das Autobild gezeichnet wird.
    func carFrame(at d: CGFloat) -> CGRect {
        let spot: CGPoint = point(d)
        return CGRect(x: spot.x - carSize / 2, y: spot.y - carSize / 2 - 7, width: carSize, height: carSize)
    }

    /// Was das Auto davon wirklich verdeckt.
    func carBody(at d: CGFloat) -> CGRect {
        let frame: CGRect = carFrame(at: d)
        return CGRect(x: frame.minX + carSize * 0.07, y: frame.minY + carSize * 0.29, width: carSize * 0.87, height: carSize * 0.46)
    }

    /// So weit kann das Auto am Ende der Straße vorfahren, ohne dass der linke Bildrand es anschneidet.
    var carStop: CGFloat {
        var at: CGFloat = length
        while at > 0 {
            let body: CGRect = carBody(at: at)
            if body.minX >= 6 && body.minY >= 2 { return at }
            at -= 4
        }
        return 0
    }

    /// Bei offenen Fahrten stehen Strecke, Vorschlag und Knöpfe darunter: auf großen iPhones etwas flacher.
    static func openHeight(screen: CGFloat) -> CGFloat { min(height(screen: screen), 302) }

    /// Höhe des Bilds: auf dem iPhone SE flach, damit Knopf und Fahrtarten darunter ohne Rollen zu sehen sind.
    static func height(screen: CGFloat) -> CGFloat {
        min(max(214 + (screen - 667) * 0.435, 214), 320)
    }

    /// Vor der ersten Fahrt ist die Straße das führende Bild: so hoch, dass Stand, Knopf und Zeilen darunter noch ganz zu sehen sind.
    /// Auf schmalen iPhones ist die Überschrift zweizeilig.
    static func freshHeight(screen: CGSize) -> CGFloat {
        let title: CGFloat = screen.width < 390 ? 40 : 0
        return min(max(170 + (screen.height - 667) * 0.6 - title, 170), 340)
    }

    /// Lange Ortsnamen gekürzt: Das Schild muss neben die Straße passen.
    static func short(_ name: String) -> String {
        guard name.count > 14 else { return name }
        let head: String = String(name.prefix(12)).trimmingCharacters(in: .whitespaces)
        return head + "…"
    }
}

/// Wo alles steht: Abschnitte, Auto, Kilometer und Schilder. Schilder liegen neben der Straße und verdecken weder ihren Rand noch
/// Kilometer; Kilometer stehen nie unter dem Auto oder am Bildrand. Passt ein Text nicht, fehlt er (VoiceOver liest ihn trotzdem).
struct StrassenPlan {
    let road: Strasse
    let ranges: [ClosedRange<CGFloat>]
    /// Wo das Auto steht; `nil`: Die Straße geht nach dem Bild weiter.
    let carAt: CGFloat?
    let texts: [Int: StrassenText]
    let signs: [StrassenSchild]

    /// Breite eines Texts: Text, Schriftgröße, kräftig.
    typealias Measure = (String, CGFloat, Bool) -> CGFloat

    /// `span` verbindet zwei Stände zu „84.259 bis 84.283“. `pairs`: Zwei Schilder haben möglichst dieselbe Form.
    init(_ parts: [StrassenTeil], from start: StrassenOrt? = nil, to end: StrassenOrt? = nil, size: CGSize, hasCar: Bool, pairs: Bool = false,
         span: (String, String) -> String = { $0 + "–" + $1 }, measure: Measure) {
        // Vor der ersten Fahrt steht das Auto auf dem Anfang der Straße; ein Stück davon ist hinter ihm zu sehen.
        let isFresh: Bool = parts.allSatisfy { $0.kind == nil || $0.kind == .ahead }
        let road = Strasse(size: size, isFresh: isFresh)
        // Während einer Fahrt liegt schon ein Stück der gefahrenen Strecke hinter dem Auto.
        let isRunning: Bool = parts.last?.kind == .running
        let ahead: CGFloat = isRunning ? 0.9 : (isFresh ? 0.72 : 0.08)
        // Die freie Straße beginnt früh genug, dass das ganze Auto im Bild steht.
        let stop: CGFloat = road.carStop
        let free: CGFloat = hasCar && !isRunning ? road.length - stop + road.carSize * ahead : 0
        let ranges: [ClosedRange<CGFloat>] = Self.ranges(parts, length: road.length, hasCar: hasCar, free: free)
        var carAt: CGFloat?
        if hasCar, let last = ranges.last {
            let wanted: CGFloat = last.lowerBound + road.carSize * ahead
            carAt = isRunning ? wanted : min(wanted, stop)
        }
        let car: CGRect? = carAt.map { road.carBody(at: $0) }
        self.road = road
        self.ranges = ranges
        self.carAt = carAt

        // Stellen, an denen Schilder hängen. Steht dort schon das Auto, nennt das erste Schild beide Stände.
        var places: [StrassenOrt] = []
        var spots: [CGPoint] = []
        var both: StrassenOrt?
        if let index = parts.firstIndex(where: \.isSelected), let start, let end {
            let stands: [String] = [start.stand, end.stand].filter { !$0.isEmpty }
            let joined: String = stands.count == 2 ? span(stands[0], stands[1]) : stands.first ?? ""
            both = StrassenOrt(name: start.name, stand: joined)
            let first: CGPoint = road.point(ranges[index].lowerBound)
            let second: CGPoint = road.point(ranges[index].upperBound)
            let seen: ClosedRange<CGFloat> = 6...max(size.width - 6, 7)
            if seen.contains(first.x) {
                places = [start, end]
                spots = [first, second]
                let hidden: Bool = car.map { $0.insetBy(dx: -7, dy: -7).contains(second) } ?? false
                if hidden || !seen.contains(second.x) {
                    places = [both ?? start]
                    spots = [first]
                }
            }
        }
        let pins: [CGRect] = spots.map { CGRect(x: $0.x - 8, y: $0.y - 8, width: 16, height: 16) }

        // Zuerst die gewählte Fahrt, dann die übrigen.
        var taken: [CGRect] = pins
        if let car { taken.append(car) }
        var texts: [Int: StrassenText] = [:]
        let order: [Int] = parts.indices.filter { parts[$0].isSelected } + parts.indices.filter { !parts[$0].isSelected }
        for index in order where !parts[index].label.isEmpty {
            let isMain: Bool = parts[index].isSelected && parts[index].kind != .hole
            let largest: Int = isMain ? 34 : (parts[index].isSelected ? 22 : 18)
            guard let text = Self.text(parts[index].label, in: ranges[index], road: road, largest: largest, isStrong: !isMain,
                                       inset: isMain || parts[index].kind == .hole ? 12 : 5,
                                       avoid: taken, measure: measure) else { continue }
            texts[index] = text
            taken.append(text.box)
        }
        self.texts = texts
        let blocked: [CGRect] = taken.filter { !pins.contains($0) }
        signs = spots.isEmpty ? [] : Self.signs(places, at: spots, both: both, pairs: pairs, pins: pins, road: road, blocked: blocked,
                                                   measure: measure)
    }

    // MARK: Abschnitte

    /// Längere Fahrten sind länger, aber nie so kurz, dass die Zahl nicht hineinpasst. Übriger Platz gehört der Fahrt, um die es geht.
    /// `free`: So lang ist das letzte Stück mindestens, damit das Auto darauf ganz zu sehen ist.
    static func ranges(_ parts: [StrassenTeil], length: CGFloat, hasCar: Bool, free: CGFloat = 0) -> [ClosedRange<CGFloat>] {
        var weights: [Double] = []
        for (index, part) in parts.enumerated() {
            var weight: Double = min(max(part.km, 11), 26)
            if part.kind == .hole { weight = max(weight, 16) }
            if part.kind == .ahead { weight = 17 }
            if part.kind == .running { weight = 30 }
            if part.kind == nil { weight = 12 }
            // Links läuft die Straße aus dem Bild.
            if index == 0 && part.kind != nil { weight = max(weight, 18) }
            if part.isAnchor { weight = max(weight, 24) }
            weights.append(max(weight, part.least))
        }
        // Das Auto verdeckt das Ende der letzten Fahrt.
        if hasCar && weights.count > 1 { weights[weights.count - 2] = max(weights[weights.count - 2], 20) }
        let rest: Double = 110 - weights.reduce(0, +)
        if rest > 0, let index = parts.firstIndex(where: \.isAnchor) { weights[index] += rest }
        if free > 0 && free < length && weights.count > 1 {
            let before: Double = weights.dropLast().reduce(0, +)
            let share: Double = Double(free / length)
            weights[weights.count - 1] = max(weights[weights.count - 1], before * share / (1 - share))
        }
        let sum: Double = max(weights.reduce(0, +), 1)
        var result: [ClosedRange<CGFloat>] = []
        var at: CGFloat = 0
        for weight in weights {
            let next: CGFloat = at + CGFloat(weight / sum) * length
            result.append(at...next)
            at = next
        }
        return result
    }

    // MARK: Kilometer

    /// Größte Schrift, mit der der Text ganz auf dem Belag seines Abschnitts steht, möglichst in dessen Mitte.
    private static func text(_ label: String, in range: ClosedRange<CGFloat>, road: Strasse, largest: Int, isStrong: Bool, inset: CGFloat,
                             avoid: [CGRect], measure: Measure) -> StrassenText? {
        let middle: CGFloat = (range.lowerBound + range.upperBound) / 2
        let from: CGFloat = range.lowerBound + inset
        let to: CGFloat = range.upperBound - inset
        for whole in stride(from: largest, through: 12, by: -1) {
            let size: CGFloat = CGFloat(whole)
            let width: CGFloat = measure(label, size, isStrong)
            // Höhe der Ziffern.
            let height: CGFloat = size * 0.74
            for step in 0..<40 {
                let shift: CGFloat = CGFloat((step + 1) / 2) * 8 * (step % 2 == 1 ? 1 : -1)
                let at: CGFloat = middle + shift
                guard at - width / 2 >= from, at + width / 2 <= to else { continue }
                let center: CGPoint = road.point(at)
                let angle: CGFloat = road.angle(at)
                let corners: [CGPoint] = box(center, width: width, height: height, angle: angle)
                let fits: Bool = corners.allSatisfy { corner in
                    guard corner.x >= 20, corner.x <= road.size.width - 12 else { return false }
                    let near = road.nearest(corner, in: range)
                    return near.distance <= road.half - 9 && near.at >= from && near.at <= to
                }
                guard fits else { continue }
                let bounds: CGRect = hull(corners)
                if avoid.contains(where: { $0.intersects(bounds) }) { continue }
                return StrassenText(center: center, angle: angle, size: size, box: bounds)
            }
        }
        return nil
    }

    /// Ecken und Mitten der langen Seiten eines gedrehten Rechtecks.
    private static func box(_ center: CGPoint, width: CGFloat, height: CGFloat, angle: CGFloat) -> [CGPoint] {
        var result: [CGPoint] = []
        for v in [-height / 2, height / 2] {
            for u in [-width / 2, 0, width / 2] {
                let x: CGFloat = center.x + u * cos(angle) - v * sin(angle)
                let y: CGFloat = center.y + u * sin(angle) + v * cos(angle)
                result.append(CGPoint(x: x, y: y))
            }
        }
        return result
    }

    static func hull(_ points: [CGPoint]) -> CGRect {
        let xs: [CGFloat] = points.map(\.x)
        let ys: [CGFloat] = points.map(\.y)
        let left: CGFloat = xs.min() ?? 0
        let top: CGFloat = ys.min() ?? 0
        return CGRect(x: left, y: top, width: (xs.max() ?? 0) - left, height: (ys.max() ?? 0) - top)
    }

    // MARK: Schilder

    private static let cell: CGFloat = 4

    /// Beide Schilder so nah wie möglich an ihrer Stelle; ist es zu eng, einzeilig, und sonst ein Schild mit beiden Ständen.
    private static func signs(_ places: [StrassenOrt], at spots: [CGPoint], both: StrassenOrt?, pairs: Bool, pins: [CGRect],
                              road: Strasse, blocked: [CGRect], measure: Measure) -> [StrassenSchild] {
        let map: [[Bool]] = roadMap(road)
        if places.count == 2 {
            let tries: [(first: Bool, second: Bool, lean: CGFloat)] = [
                (true, true, 0), (true, false, 0), (true, false, -50), (false, true, 0), (false, false, 0), (false, false, -50),
            ]
            // Auf flachen Bildern sonst eines zweizeilig, eines einzeilig.
            let forms = pairs ? tries.filter { $0.first == $0.second } + tries.filter { $0.first != $0.second } : tries
            for one in forms {
                var best: [StrassenSchild] = []
                var length: CGFloat = .greatestFiniteMagnitude
                for order in [[0, 1], [1, 0]] {
                    var avoid: [CGRect] = blocked
                    var found: [Int: StrassenSchild] = [:]
                    var posts: [StrassenSchild] = []
                    for index in order {
                        let isTall: Bool = index == 0 ? one.first : one.second
                        let lean: CGFloat = index == 0 ? one.lean : 0
                        guard let sign = sign(places[index], at: spots[index], isTall: isTall, lean: lean, road: road, map: map,
                                              avoid: avoid + [pins[1 - index]], posts: posts, measure: measure) else { break }
                        found[index] = sign
                        posts.append(sign)
                        avoid.append(sign.box)
                    }
                    guard let a = found[0], let b = found[1] else { continue }
                    let sum: CGFloat = Strasse.distance(a.point, a.foot) + Strasse.distance(b.point, b.foot)
                    if sum < length {
                        length = sum
                        best = [a, b]
                    }
                }
                if !best.isEmpty { return best }
            }
        }
        guard let single = places.count == 1 ? places.first : both else { return [] }
        let avoid: [CGRect] = blocked + pins.dropFirst()
        for isTall in [true, false] {
            if let sign = sign(single, at: spots[0], isTall: isTall, lean: 0, road: road, map: map, avoid: avoid, measure: measure) {
                return [sign]
            }
        }
        return []
    }

    /// Wo Straße liegt (auch ihre Kante), auf einem Raster. Geht die Mittellinie entlang, statt jedes Feld zu messen.
    private static func roadMap(_ road: Strasse) -> [[Bool]] {
        let columns: Int = Int(road.size.width / cell) + 2
        let rows: Int = Int(road.size.height / cell) + 2
        var map: [[Bool]] = Array(repeating: Array(repeating: false, count: columns), count: rows)
        let reach: CGFloat = road.half + 4
        for spot in road.line {
            for lift in [CGFloat(0), 5, 10] {
                let center = CGPoint(x: spot.x, y: spot.y * Strasse.tilt + lift)
                let top: Int = max(Int((center.y - reach * Strasse.tilt) / cell), 0)
                let bottom: Int = min(Int((center.y + reach * Strasse.tilt) / cell) + 1, rows - 1)
                let left: Int = max(Int((center.x - reach) / cell), 0)
                let right: Int = min(Int((center.x + reach) / cell) + 1, columns - 1)
                guard top <= bottom, left <= right else { continue }
                for row in top...bottom {
                    let dy: CGFloat = (CGFloat(row) * cell - center.y) / Strasse.tilt
                    for column in left...right where !map[row][column] {
                        let dx: CGFloat = CGFloat(column) * cell - center.x
                        if dx * dx + dy * dy < reach * reach { map[row][column] = true }
                    }
                }
            }
        }
        return map
    }

    private static func isFree(_ box: CGRect, _ map: [[Bool]]) -> Bool {
        let top: Int = Int((box.minY / cell).rounded())
        let bottom: Int = Int((box.maxY / cell).rounded())
        let left: Int = Int((box.minX / cell).rounded())
        let right: Int = Int((box.maxX / cell).rounded())
        for row in top...bottom where row >= 0 && row < map.count {
            for column in left...right where column >= 0 && column < map[row].count {
                if map[row][column] { return false }
            }
        }
        return true
    }

    /// Schriftgrößen: zweizeilig Ort 16 und Stand 14, einzeilig beides 14.
    static func signSize(_ place: StrassenOrt, isTall: Bool, measure: Measure) -> CGSize {
        let stand: CGFloat = place.stand.isEmpty ? 0 : measure(place.stand, 14, false)
        if isTall { return CGSize(width: max(measure(place.name, 16, true), stand) + 22, height: 44) }
        let gap: CGFloat = place.stand.isEmpty ? 0 : 6
        return CGSize(width: measure(place.name, 14, true) + gap + stand + 18, height: 28)
    }

    /// Der nächste freie Platz neben der Straße. `lean` rückt den Wunschplatz zur Seite. `posts`: schon gesetzte Schilder, deren Strich
    /// frei bleiben muss.
    private static func sign(_ place: StrassenOrt, at point: CGPoint, isTall wanted: Bool, lean: CGFloat, road: Strasse, map: [[Bool]],
                             avoid: [CGRect], posts: [StrassenSchild] = [], measure: Measure) -> StrassenSchild? {
        guard !place.name.isEmpty else { return nil }
        let isTall: Bool = wanted && !place.stand.isEmpty
        let size: CGSize = signSize(place, isTall: isTall, measure: measure)
        let field = CGRect(x: 14, y: 2, width: road.size.width - 28, height: road.size.height - 4)
        let air: CGFloat = isTall ? 6 : 1
        var best: CGRect?
        var nearest: CGFloat = .greatestFiniteMagnitude
        for dy in stride(from: CGFloat(-150), through: 120, by: 6) {
            for dx in stride(from: CGFloat(-210), through: 210, by: 10) {
                let far: CGFloat = hypot(dx - lean, dy)
                guard far < nearest else { continue }
                let box = CGRect(x: point.x + dx - size.width / 2, y: point.y + dy - size.height / 2, width: size.width, height: size.height)
                guard field.contains(box) else { continue }
                let foot: CGPoint = StrassenSchild.foot(from: point, to: box)
                guard Strasse.distance(point, foot) <= 110 else { continue }
                let wide: CGRect = box.insetBy(dx: -air, dy: -air)
                guard !avoid.contains(where: { $0.intersects(wide) }), isFree(box, map), !crosses(point, foot, avoid) else { continue }
                let free: [CGRect] = [box.insetBy(dx: -3, dy: -3)]
                if posts.contains(where: { crosses($0.point, $0.foot, free) }) { continue }
                if posts.contains(where: { linesMeet(point, foot, $0.point, $0.foot) }) { continue }
                nearest = far
                best = box
            }
        }
        return best.map { StrassenSchild(place: place, point: point, box: $0, isTall: isTall) }
    }

    /// Zwei Striche kreuzen sich: Dann ordnet man die Orte falsch zu.
    static func linesMeet(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> Bool {
        func side(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> CGFloat {
            let first: CGFloat = (q.x - p.x) * (r.y - p.y)
            let second: CGFloat = (q.y - p.y) * (r.x - p.x)
            return first - second
        }
        let splitsSecond: Bool = side(a, b, c) * side(a, b, d) < 0
        let splitsFirst: Bool = side(c, d, a) * side(c, d, b) < 0
        return splitsSecond && splitsFirst
    }

    /// Der Strich läuft über eine Zahl, ein Schild oder das Auto.
    static func crosses(_ a: CGPoint, _ b: CGPoint, _ boxes: [CGRect]) -> Bool {
        // Alle 3 Punkte geprüft, damit kein schmaler Text durchrutscht.
        let steps: Int = max(8, Int((Strasse.distance(a, b) / 3).rounded(.up)))
        for step in 0...steps {
            let t: CGFloat = CGFloat(step) / CGFloat(steps)
            let x: CGFloat = a.x + (b.x - a.x) * t
            let y: CGFloat = a.y + (b.y - a.y) * t
            let dot = CGRect(x: x - 2, y: y - 2, width: 4, height: 4)
            if boxes.contains(where: { $0.intersects(dot) }) { return true }
        }
        return false
    }
}

extension Rules {
    /// Ausschnitt der Straße: bis zu `before` Stücke vor der Fahrt, um die es geht, und was danach kommt. Zusammen mit der freien Straße
    /// am Ende höchstens `sections` Abschnitte.
    static func roadWindow(count: Int, anchor: Int, before: Int = 2, sections: Int = 7) -> Range<Int> {
        guard count > 0 else { return 0..<0 }
        let first: Int = max(min(anchor, count - 1) - before, 0)
        // Reicht der Ausschnitt nicht bis zur letzten Fahrt, gibt es keine freie Straße; dann ist Platz für eine mehr.
        let most: Int = count - first > sections ? sections : sections - 1
        return first..<min(first + most, count)
    }

    /// Die letzten Stücke, wenn nichts mehr offen ist.
    static func roadEnd(count: Int) -> Range<Int> { max(count - 6, 0)..<max(count, 0) }

    /// Kilometer je Fahrtart im Monat, auf 0,1 km gerundet. Was das Runden verschiebt, trägt die größte Zahl, damit sie zusammen die Summe
    /// darüber ergeben.
    static func purposeKm(_ parts: [RoadPart], total: Double) -> [Purpose: Double] {
        var tenths: [Purpose: Int] = [:]
        for purpose in Purpose.allCases {
            let km: Double = parts.filter { $0.kind == .booked(purpose) }.reduce(0) { $0 + $1.km }
            if km > 0 { tenths[purpose] = Int((km * 10).rounded()) }
        }
        let missing: Int = Int((total * 10).rounded()) - tenths.values.reduce(0, +)
        if abs(missing) <= 2, let largest = tenths.max(by: { $0.value < $1.value })?.key { tenths[largest, default: 0] += missing }
        return tenths.mapValues { Double($0) / 10 }
    }

    /// Wie viele Fahrten der Ausschnitt zeigt; `nil`, wenn er genau die Summe des Monats ergibt und nichts zu erklären ist.
    static func lastTrips(_ shown: [RoadStep], monthKm: Double) -> Int? {
        var count = 0
        var km: Double = 0
        for case .trip(let trip) in shown {
            count += 1
            km += trip.distance
        }
        return count > 0 && abs(km - monthKm) >= 0.05 ? count : nil
    }

    /// Die Stücke vor der laufenden Fahrt: nur drei, damit dahinter das ganze Auto ins Bild passt.
    static func roadBeforeRunning(count: Int) -> Range<Int> { max(count - 3, 0)..<max(count, 0) }
}
