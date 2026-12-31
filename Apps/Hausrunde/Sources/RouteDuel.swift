import CoreGraphics
import Foundation
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der letzte Lauf gegen die Bestzeit. Aussagen und Linien ohne Oberfläche, in den Tests geprüft.

/// Was „Heute“ groß über den letzten Lauf sagt.
struct RouteDuel: Equatable {
    enum State: Equatable {
        /// Ganze Runde, nicht schneller als die Bestzeit.
        case behind
        /// Der letzte Lauf ist die Bestzeit.
        case best
        /// Dasselbe, und es gibt nur diesen einen Lauf.
        case only
        /// Kürzer, mit Umweg oder andere Strecke: Es gibt eine Bestzeit, aber keinen Vergleich.
        case apart
        /// Noch keine ganze Runde.
        case open
    }

    var state: State
    /// „+36 s“ oder „39:43“; leer ohne Bestzeit.
    var big: String
    /// „zur Bestzeit 39:43“
    var small: String
    var isSlower = false
    /// So viele Meter fehlten dem letzten Lauf, als die Bestzeit im Ziel war; nil, wenn seine Spur das nicht hergibt.
    var left: Double?
    /// Der letzte Lauf ging der Referenz entgegen.
    var reversed = false
    /// „zuletzt kürzer“ (nur `apart` und `open`).
    var note = ""
    /// So viele Sekunden schneller als die Bestzeit davor (nur `best`).
    var gain: TimeInterval?

    var showsLast: Bool { state == .behind }

    @MainActor static func of(_ route: HomeRoute, runs: [Activity], best: Activity?) -> RouteDuel {
        let last: Activity? = runs.first
        let note: String = last.map { Library.lastText($0, best: best, on: route) } ?? ""
        guard let best else { return RouteDuel(state: .open, big: "", small: T("duel.open"), note: note) }
        let time = RouteMath.durationText(best.moving)
        guard let last, last.id != best.id else {
            var out = RouteDuel(state: runs.count > 1 ? .best : .only, big: time, small: T("routes.best"))
            if let before = Library.best(of: route, in: runs, without: best.id) {
                let gap = RouteMath.shownGap(before.moving, best.moving)
                out.gain = gap > 0 ? gap : nil
            }
            return out
        }
        guard Library.fit(last, on: route) == .whole else {
            return RouteDuel(state: .apart, big: time, small: T("routes.best"), note: note)
        }
        let gap = RouteMath.shownGap(last.moving, best.moving)
        var out = RouteDuel(state: .behind, big: Units.gap(gap), small: T("duel.to", time), isSlower: gap > 0)
        if gap > 0, let rest = Library.rest(of: last, against: best, on: route) {
            out.left = rest.meters
            out.reversed = rest.reversed
        }
        return out
    }

    /// Ohne die Meter: für den niedrigen Platz über einer offenen Frage.
    var withoutMeters: RouteDuel {
        var out = self
        out.left = nil
        return out
    }

    /// „90 m“, ab einem Kilometer „1,2 km“.
    static func metersText(_ meters: Double) -> String {
        let rounded = RouteShortfall.rounded(meters)
        return rounded < 1000 ? "\(rounded) m" : "\(Units.distance(meters)) \(Units.distanceUnit)"
    }

    /// Was die Farben heißen. Im Dunkeln ist der Ring des letzten Laufs weiß.
    /// `tellsMeters`: Die Meter stehen nicht im Bild (weit zurück, oder für VoiceOver), dann nennt sie der Satz.
    func caption(_ sport: Sport, isDark: Bool, tellsMeters: Bool) -> String {
        let isRun = sport == .run
        switch state {
        case .behind:
            let ink = T(isDark ? "duel.white" : "duel.black")
            let key = left == nil ? "duel.rings" : "duel.finish"
            let text = T(isRun ? key + ".run" : key, ink)
            guard tellsMeters, let left else { return text }
            return text + " " + T("duel.left", Self.metersText(left))
        case .best:
            let text = T(isRun ? "duel.best.run" : "duel.best")
            guard let gain else { return text }
            let wide = abs(gain) >= 60 ? Units.gapPlain(gain) + " min" : Units.gapPlain(gain)
            return text + " " + T("duel.gain", wide)
        case .only:
            return T("duel.green") + " " + T("duel.next")
        case .apart:
            return T("duel.green") + " " + T("duel.none", Self.upperFirst(note))
        case .open:
            return T("duel.none", Self.upperFirst(note))
        }
    }

    /// Alles, was Bild und Zahl zeigen, als Satz.
    func spoken(_ sport: Sport, isDark: Bool) -> String {
        let head: String = [big, small].filter { !$0.isEmpty }.joined(separator: " ")
        return head + ". " + caption(sport, isDark: isDark, tellsMeters: true)
    }

    static func upperFirst(_ text: String) -> String {
        guard let first = text.first else { return text }
        return String(first).uppercased(with: LanguageChoice.locale) + text.dropFirst()
    }

    /// So viele Meter der Spur fehlten nach `time` Sekunden noch bis zu ihrem Ende. nil, wenn sie es nicht sicher sagt: Sie endet nicht mit der Uhr
    /// (`total`), danach war noch eine Pause, oder die Orte liegen dort weit auseinander.
    static func metersLeft(_ points: [GeoPoint], at time: TimeInterval, total: TimeInterval) -> Double? {
        guard points.count > 1, let end = points.last, abs(total - end.time) <= 10, time < end.time else { return nil }
        guard let after = points.firstIndex(where: { $0.time >= time }), after > 0 else { return nil }
        guard !points[after...].contains(where: { $0.gap == true }) else { return nil }
        guard points[after - 1].distance(to: points[after]) <= 50 else { return nil }
        let left = RouteMath.length(points) - RouteBook.distance(at: time, in: points)
        return left >= 5 ? left : nil
    }
}

extension Library {
    /// Wo der letzte Lauf war, als die Bestzeit im Ziel war. Nur für gemessene ganze Runden, denen laut GPS nichts fehlt; einmal gerechnet.
    static func rest(of last: Activity, against best: Activity, on route: HomeRoute) -> (meters: Double, reversed: Bool)? {
        guard measured(last, on: route) == .whole, measured(best, on: route) == .whole, last.unknownPause == nil, best.unknownPause == nil else { return nil }
        let key = "\(last.id) \(last.distance) \(last.moving) \(best.id) \(best.moving) \(RingPlan.id(of: route))"
        if let known = knownRest[key] { return known.meters > 0 ? known : nil }
        var out: (meters: Double, reversed: Bool) = (meters: 0, reversed: false)
        if missing(last, on: route) == nil, missing(best, on: route) == nil {
            let points = last.points
            if let meters = RouteDuel.metersLeft(points, at: best.moving, total: last.moving), let way = RouteMatcher.direction(points, route.shape) {
                out = (meters: meters, reversed: way == .reversed)
            }
        }
        knownRest[key] = out
        return out.meters > 0 ? out : nil
    }

    private static var knownRest: [String: (meters: Double, reversed: Bool)] = [:]
}

/// Die fertig gerechneten Linien: grün die Bestzeit, außen der letzte Lauf, dazu die Lupe am Ziel und der Platz der großen Zahl.
struct DuelPicture: Equatable, Sendable {
    /// Breite der großen Zahl in 56 pt und der Zeile darunter in 17 pt.
    struct Words: Equatable, Sendable {
        var big: CGFloat
        var small: CGFloat
        /// Vergrößerung nach der eingestellten Schriftgröße.
        var scale: CGFloat = 1
    }

    /// Die letzten Meter groß: Laufrichtung immer nach oben, die Höhe maßstäblich, Kurven nur angedeutet.
    struct Lens: Equatable, Sendable {
        var center: CGPoint
        var radius: CGFloat
        /// Mitte der Ziellinie.
        var goal: CGPoint
        /// Abstand beider Linien von der Mitte.
        static let beside: CGFloat = 11
        var green: [CGPoint] = []
        var ink: [CGPoint] = []
        var missing: [CGPoint] = []
        /// Wie die Runde hinter dem Ziel weitergeht; leer, wenn sie dort endet.
        var beyond: [[CGPoint]] = []
        /// Hier war der letzte Lauf.
        var dot: CGPoint = .zero
        /// Das Ziel auf der Runde, wenn die Lupe daneben liegt: Dorthin führt ein Strich.
        var foot: CGPoint?
    }

    var size: CGSize
    var best: [CGPoint] = []
    /// Ring des letzten Laufs, beginnt am Start; leer ohne Vergleich.
    var last: [CGPoint] = []
    /// Weit zurück: das Stück, das noch fehlte. Dann endet `last` dort.
    var rest: [CGPoint] = []
    var lens: Lens?
    /// Platz der Wörter; nil: Sie stehen in einer Zeile unter dem Bild.
    var words: CGRect?
    var bigSize: CGFloat = 0
    var smallSize: CGFloat = 0

    /// Höhe der Zeile unter dem Bild, wenn die Wörter nicht hineinpassen.
    static let line: CGFloat = 56
    private static let inset: CGFloat = 12
    private static let round: CGFloat = 45

    /// `goalWidth`: Breite des Worts „Ziel“ in 15 pt; für ein längeres rückt die Ziellinie in der Lupe etwas nach rechts.
    static func make(shape: [GeoPoint], size: CGSize, showsLast: Bool, left: Double?, reversed: Bool, words: Words?, goalWidth: CGFloat = 28) -> DuelPicture {
        guard shape.count > 1, size.width > 100, size.height > 60 else { return DuelPicture(size: size) }
        let aside: CGFloat = min(10, max(0, goalWidth - 28))
        var out = drawn(shape, size, height: size.height, showsLast: showsLast, left: left, reversed: reversed, aside: aside)
        guard let words else { return out }
        out.findRoom(words)
        if out.words == nil {
            let scale: CGFloat = max(1, words.scale)
            out = drawn(shape, size, height: size.height - line * scale, showsLast: showsLast, left: left, reversed: reversed, aside: aside)
            let wide: CGFloat = words.big * 44 / 56 + 10 + words.small
            let fit: CGFloat = min(scale, size.width / max(wide, 1))
            out.bigSize = 44 * fit
            out.smallSize = 17 * fit
        }
        return out
    }

    private static func drawn(_ shape: [GeoPoint], _ size: CGSize, height: CGFloat, showsLast: Bool, left: Double?, reversed: Bool,
                              aside: CGFloat) -> DuelPicture {
        var out = DuelPicture(size: size)
        let isRing = shape[0].distance(to: shape[shape.count - 1]) <= RouteMatcher.endpointTolerance
        let kept = RingPicture.thinned(shape, most: 240)
        /// Die Strecke in Laufrichtung, höchstens so breit.
        func placed(_ width: CGFloat) -> [CGPoint] {
            guard let place = RouteGlyph.projector(shape, in: CGSize(width: width, height: height), inset: inset) else { return [] }
            let line: [CGPoint] = kept.map { place(shape[$0]) }
            return reversed ? Array(line.reversed()) : line
        }
        let meters = max(RouteMath.length(shape), 1)
        let radius: CGFloat = min(76, max(66, 0.265 * height))
        let narrow: CGFloat = size.width - radius + 4
        var line = placed(narrow), isRight = true, hasLens = false
        if showsLast, let left, let box = PointBox.of(line), let goal = line.last {
            // Ist das fehlende Stück schon auf der Runde gut zu sehen, braucht es keine Lupe.
            let seen: CGFloat = CGFloat(left / meters) * length(line)
            hasLens = seen < 40 && height >= 2 * radius + 4
            isRight = goal.x >= box.midX
        }
        if hasLens, let box = PointBox.of(line) {
            let move: CGFloat = isRight ? narrow - inset - box.maxX : size.width - narrow + inset - box.minX
            line = line.map { CGPoint(x: $0.x + move, y: $0.y) }
        } else {
            line = placed(size.width)
        }
        guard line.count > 1 else { return out }

        let level = Double(round)
        let grid = RingGrid(RingField(line, closed: isRing), levels: (0.5 + level)...(9.5 + level), cell: 6)
        let inner = grid.ring(radius: 0.5, round: level)
        out.best = inner.count > 2 ? RingPicture.started(inner, on: line, reversed: false) : line
        guard showsLast else { return out }
        let outer = grid.ring(radius: 9.5, round: level)
        out.last = RingPicture.started(outer.count > 2 ? outer : line, on: line, reversed: false)
        guard let left else { return out }
        if hasLens {
            let x: CGFloat = isRight ? size.width - radius - 3 : radius + 3
            let goal = line[line.count - 1]
            let y: CGFloat = min(height - radius - 2, max(radius + 2, goal.y))
            let way: [GeoPoint] = reversed ? RouteMath.reversed(shape) : shape
            var lens = Self.lens(shape: way, isRing: isRing, left: left, center: CGPoint(x: x, y: y), radius: radius, aside: aside)
            if hypot(goal.x - x, goal.y - y) > radius - 4 { lens.foot = goal }
            out.lens = lens
        } else if isRing {
            out.cut(line: line, share: left / meters)
        }
        return out
    }

    /// Der Ring endet dort, wo der letzte Lauf war; der Rest ist `rest`. Bei hin und zurück hat der Ring keine eigene Stelle dafür, dann bleibt er ganz.
    private mutating func cut(line: [CGPoint], share: Double) {
        let around: CGFloat = Self.length(best)
        guard PointBox.area(best) > 0.01 * around * around else { return }
        let dots = RingPicture.evenly(last, every: 2)
        guard dots.count > 10, let first = dots.first else { return }
        let here = Self.point(on: line, at: Self.length(line) * CGFloat(1 - min(share, 1)))
        let i = RingPicture.closest(to: here, on: dots)
        guard i > 1, i < dots.count - 2 else { return }
        last = Array(dots[...i])
        rest = Array(dots[i...]) + [first]
    }

    // MARK: Lupe

    private static func lens(shape: [GeoPoint], isRing: Bool, left: Double, center: CGPoint, radius: CGFloat, aside: CGFloat) -> Lens {
        let share: CGFloat = radius / 76
        let goal = CGPoint(x: center.x - 6 + 0.3 * (76 - radius) + aside, y: center.y - 20 * share)
        var out = Lens(center: center, radius: radius, goal: goal)
        let track = MeterTrack(shape), long: CGFloat = 52 * share
        // Bildpunkte je Meter: Das fehlende Stück ist immer gleich lang.
        let zoom = Double(long) / max(left, 1)
        let below = Double(center.y + radius - goal.y + 8), above = Double(goal.y - center.y + radius + 8)
        let before: [CGPoint] = track.unrolled(from: -below / zoom, to: 0, along: left, zoom: zoom)
        func shifted(_ points: [CGPoint], _ x: CGFloat) -> [CGPoint] { points.map { CGPoint(x: goal.x + $0.x + x, y: goal.y + $0.y) } }
        out.green = shifted(before, -Lens.beside)
        let own = shifted(before, Lens.beside)
        let turn: CGFloat = goal.y + long
        // `before` läuft von unten zum Ziel.
        let i = own.firstIndex { $0.y < turn } ?? own.count
        if i > 0, i < own.count {
            let a = own[i - 1], b = own[i]
            let f: CGFloat = a.y > b.y ? (a.y - turn) / (a.y - b.y) : 0
            out.dot = CGPoint(x: a.x + (b.x - a.x) * f, y: turn)
            out.ink = Array(own[..<i]) + [out.dot]
            out.missing = [out.dot] + Array(own[i...])
        }
        if isRing {
            let after: [CGPoint] = track.unrolled(from: 0, to: above / zoom, along: left, zoom: zoom)
            out.beyond = [shifted(after, -Lens.beside), shifted(after, Lens.beside)]
        }
        return out
    }

    // MARK: Wörter

    /// Größte Schrift, die in der Runde Platz hat; sonst die größte daneben (schmale Runden).
    private mutating func findRoom(_ text: Words) {
        guard let box = PointBox.of(best), let first = best.first else { return }
        let ring: [CGPoint] = best + [first]
        var from: CGFloat = box.minX, to: CGFloat = box.maxX
        if let lens {
            if lens.center.x > size.width / 2 { to = min(to, lens.center.x - lens.radius) } else { from = max(from, lens.center.x + lens.radius) }
        }
        let middle = CGPoint(x: (from + to) / 2, y: box.midY)
        let top: CGFloat = size.height < 270 ? 46 : 56
        let sizes: [CGFloat] = [56, 50, 46, 42, 38, 34].filter { $0 <= top }
        for plain in sizes {
            let wanted = Self.block(plain, text)
            guard let found = Self.inside(wanted.size, ring: ring, box: box, middle: middle, lens: lens) else { continue }
            words = found
            bigSize = wanted.big
            smallSize = wanted.small
            return
        }
        let isLeft = (lens?.center.x ?? size.width) > size.width / 2
        let room: ClosedRange<CGFloat> = isLeft ? 0...max(0, box.minX - 14) : min(size.width, box.maxX + 14)...size.width
        let wide: CGFloat = room.upperBound - room.lowerBound
        for plain in sizes {
            let wanted = Self.block(plain, text)
            guard wanted.size.width <= wide - 4 else { continue }
            let x: CGFloat = (room.lowerBound + wide / 2) - wanted.size.width / 2
            words = CGRect(origin: CGPoint(x: x, y: (size.height - wanted.size.height) / 2), size: wanted.size)
            bigSize = wanted.big
            smallSize = wanted.small
            return
        }
    }

    private static func block(_ plain: CGFloat, _ text: Words) -> (size: CGSize, big: CGFloat, small: CGFloat) {
        let big: CGFloat = text.big > 0 ? plain * text.scale : 0
        let small: CGFloat = (plain >= 44 ? 17 : 15) * text.scale
        let width: CGFloat = max(text.big * big / 56, text.small * small / 17)
        return (size: CGSize(width: width, height: 0.95 * big + 1.35 * small), big: big, small: small)
    }

    private static func inside(_ size: CGSize, ring: [CGPoint], box: CGRect, middle: CGPoint, lens: Lens?) -> CGRect? {
        var best: (away: CGFloat, box: CGRect)?
        for across in 1..<20 {
            for down in 1..<20 {
                let x: CGFloat = box.minX + CGFloat(across) * 0.05 * box.width
                let y: CGFloat = box.minY + CGFloat(down) * 0.05 * box.height
                let away: CGFloat = hypot(x - middle.x, y - middle.y)
                guard away < best?.away ?? .infinity else { continue }
                let found = CGRect(x: x - size.width / 2, y: y - size.height / 2, width: size.width, height: size.height)
                if let lens, RouteRace.gap(found, [lens.center, lens.center]) < lens.radius + 7 { continue }
                guard OfferPicture.isInside(CGPoint(x: x, y: y), ring), RouteRace.gap(found, ring) >= 9 else { continue }
                best = (away: away, box: found)
            }
        }
        return best?.box
    }

    // MARK: Hilfen

    static func length(_ line: [CGPoint]) -> CGFloat {
        var sum: CGFloat = 0
        for (a, b) in zip(line, line.dropFirst()) { sum += hypot(b.x - a.x, b.y - a.y) }
        return sum
    }

    static func point(on line: [CGPoint], at wanted: CGFloat) -> CGPoint {
        var passed: CGFloat = 0
        for (a, b) in zip(line, line.dropFirst()) {
            let long: CGFloat = hypot(b.x - a.x, b.y - a.y)
            if long > 0, passed + long >= wanted {
                let f: CGFloat = max(0, wanted - passed) / long
                return CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f)
            }
            passed += long
        }
        return line.last ?? .zero
    }
}

/// Eine Strecke in Metern, nach dem Weg abgefragt.
private struct MeterTrack {
    private let points: [CGPoint]
    private let reached: [Double]
    private var total: Double { reached.last ?? 0 }

    init(_ shape: [GeoPoint]) {
        let first = shape.first ?? GeoPoint(lat: 0, lon: 0)
        let meters = 111_195.0, narrow: Double = cos(first.lat * .pi / 180)
        // y nach Norden.
        points = shape.map { CGPoint(x: ($0.lon - first.lon) * narrow * meters, y: ($0.lat - first.lat) * meters) }
        var sums: [Double] = [0]
        for (a, b) in zip(points, points.dropFirst()) { sums.append(sums[sums.count - 1] + Double(hypot(b.x - a.x, b.y - a.y))) }
        reached = sums
    }

    /// Ort so viele Meter vor (negativ) oder nach dem Ziel; danach beginnt die Runde wieder vorn.
    private func place(_ meters: Double) -> CGPoint {
        let wanted: Double = min(total, max(0, meters <= 0 ? total + meters : meters))
        guard let i = reached.firstIndex(where: { $0 >= wanted }), i > 0 else { return points.first ?? .zero }
        let long = reached[i] - reached[i - 1]
        let f = CGFloat(long > 0 ? (wanted - reached[i - 1]) / long : 0)
        let a = points[i - 1], b = points[i]
        return CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f)
    }

    /// Das Stück um das Ziel aufgerollt: nach oben der Weg im Maßstab `zoom`, zur Seite die Abweichung von der Richtung der letzten `along` Meter,
    /// höchstens 14 pt. So liegt nie eine Kurve über den Wörtern der Lupe.
    func unrolled(from: Double, to: Double, along: Double, zoom: Double) -> [CGPoint] {
        guard points.count > 1 else { return [] }
        let end = place(0), back = place(-along)
        let long = max(Double(hypot(end.x - back.x, end.y - back.y)), 0.001)
        let ux = Double(end.x - back.x) / long, uy = Double(end.y - back.y) / long
        let steps = 24
        var out: [CGPoint] = (0...steps).map { i in
            let meters: Double = from + (to - from) * Double(i) / Double(steps)
            let p = place(meters)
            let dx = Double(p.x - end.x), dy = Double(p.y - end.y)
            // Hinter dem Ziel liegt der Start oft ein paar Meter daneben: Die Linie schließt trotzdem an.
            let side: Double = meters == 0 ? 0 : (dx * uy - dy * ux) * zoom
            return CGPoint(x: side, y: -meters * zoom)
        }
        for _ in 0..<3 {
            let before = out
            for i in 1..<steps { out[i].x = (before[i - 1].x + 2 * before[i].x + before[i + 1].x) / 4 }
        }
        let widest: CGFloat = out.map { abs($0.x) }.max() ?? 0
        guard widest > 14 else { return out }
        return out.map { CGPoint(x: $0.x * 14 / widest, y: $0.y) }
    }
}
