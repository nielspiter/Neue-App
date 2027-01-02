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
    /// „40:19“: die Zeit des letzten Laufs (nur `behind`). Mit der Bestzeit daneben lässt sich der Abstand nachrechnen.
    var lastTime = ""
    /// So viele Meter fehlten dem letzten Lauf, als die Bestzeit im Ziel war; nil, wenn seine Spur das nicht hergibt.
    var left: Double?
    /// Dasselbe als Anteil der Runde, 0…1.
    var share: Double = 0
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
        var out = RouteDuel(state: .behind, big: Units.gap(gap), small: T("duel.to", time), isSlower: gap > 0, lastTime: RouteMath.durationText(last.moving))
        if gap > 0, let rest = Library.rest(of: last, against: best, on: route) {
            out.left = rest.meters
            out.share = min(1, rest.meters / max(RouteMath.length(route.shape), 1))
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

    /// Ohne die Zeit des letzten Laufs: für eine Zeile, in der sie keinen Platz hat.
    var withoutTime: RouteDuel {
        var out = self
        out.lastTime = ""
        return out
    }

    /// „90 m“, ab einem Kilometer „1,2 km“.
    static func metersText(_ meters: Double) -> String {
        let rounded = RouteShortfall.rounded(meters)
        return rounded < 1000 ? "\(rounded) m" : "\(Units.distance(meters)) \(Units.distanceUnit)"
    }

    /// Was die Farben heißen. Im Dunkeln ist der Ring des letzten Laufs weiß.
    /// Mit `left` entfällt der Satz auf der Seite: Dann sind die Linien selbst beschriftet (`LapBars`).
    func caption(_ sport: Sport, isDark: Bool) -> String {
        let isRun = sport == .run
        switch state {
        case .behind:
            let ink = T(isDark ? "duel.white" : "duel.black")
            return T(isRun ? "duel.rings.run" : "duel.rings", ink)
        case .best:
            guard let gain else { return T(isRun ? "duel.best.run" : "duel.best") }
            let wide = abs(gain) >= 60 ? Units.gapPlain(gain) + " min" : Units.gapPlain(gain)
            return T(isRun ? "duel.best.run.gain" : "duel.best.gain", wide)
        case .only:
            return T("duel.green") + " " + T("duel.next")
        case .apart:
            return T("duel.green") + " " + T("duel.none", Self.upperFirst(note))
        case .open:
            return T("duel.none", Self.upperFirst(note))
        }
    }

    /// „Dein letzter Lauf 40:19“, die Beschriftung seiner Linie. Die Zeit bleibt am letzten Wort.
    func ownLine(_ sport: Sport) -> String {
        let name = T(sport == .run ? "duel.last.run" : "duel.last")
        return lastTime.isEmpty ? name : name + "\u{00A0}" + lastTime
    }

    /// Alles, was Bild und Zahl zeigen, als Satz.
    func spoken(_ sport: Sport, isDark: Bool) -> String {
        let head: String = [big, small].filter { !$0.isEmpty }.joined(separator: " ")
        let own: String = lastTime.isEmpty ? "" : ownLine(sport) + ". "
        let text: String = head + ". " + own + caption(sport, isDark: isDark)
        return left.map { text + " " + T("duel.left", Self.metersText($0)) } ?? text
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

/// Maßstab der Balken unter der Runde: Die ganze Breite ist die ganze Runde.
enum LapScale {
    /// Ein sehr kleiner Rückstand bleibt wenigstens so breit zu sehen; jeder größere hat seine wahre Länge.
    static let least: CGFloat = 12
    /// Luft links und rechts der Schrift im Balken.
    static let pad: CGFloat = 8

    /// Wo der letzte Lauf war, als die Bestzeit im Ziel war.
    static func here(_ width: CGFloat, share: Double) -> CGFloat {
        let missing: CGFloat = width * CGFloat(min(max(share, 0), 1))
        return max(0, width - max(least, missing))
    }

    /// So breit muss die Runde sein, damit `text` in den Balken des letzten Laufs passt.
    static func width(for text: CGFloat, share: Double) -> CGFloat {
        let done: CGFloat = 1 - CGFloat(min(max(share, 0), 1))
        return max(text + least, text / max(done, 0.001))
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

/// Die fertig gerechneten Linien: grün die Bestzeit, außen der letzte Lauf, dazu der Platz der großen Zahl.
struct DuelPicture: Equatable, Sendable {
    /// Breite der großen Zahl in 56 pt und der Zeile darunter in 17 pt.
    struct Words: Equatable, Sendable {
        var big: CGFloat
        var small: CGFloat
        /// Vergrößerung nach der eingestellten Schriftgröße.
        var scale: CGFloat = 1
    }

    var size: CGSize
    var best: [CGPoint] = []
    /// Ring des letzten Laufs, beginnt am Start; leer ohne Vergleich.
    var last: [CGPoint] = []
    /// Weit zurück: das Stück, das noch fehlte. Dann endet `last` dort.
    var rest: [CGPoint] = []
    /// Platz der Wörter; nil: Sie stehen in einer Zeile unter dem Bild.
    var words: CGRect?
    var bigSize: CGFloat = 0
    var smallSize: CGFloat = 0

    /// Höhe der Zeile unter dem Bild, wenn die Wörter nicht hineinpassen.
    static let line: CGFloat = 56
    private static let inset: CGFloat = 12
    private static let round: CGFloat = 45

    static func make(shape: [GeoPoint], size: CGSize, showsLast: Bool, left: Double?, reversed: Bool, words: Words?) -> DuelPicture {
        guard shape.count > 1, size.width > 100, size.height > 60 else { return DuelPicture(size: size) }
        var out = drawn(shape, size, height: size.height, showsLast: showsLast, left: left, reversed: reversed)
        guard let words else { return out }
        out.findRoom(words)
        if out.words == nil {
            let scale: CGFloat = max(1, words.scale)
            out = drawn(shape, size, height: size.height - line * scale, showsLast: showsLast, left: left, reversed: reversed)
            let wide: CGFloat = words.big * 44 / 56 + 10 + words.small
            let fit: CGFloat = min(scale, size.width / max(wide, 1))
            out.bigSize = 44 * fit
            out.smallSize = 17 * fit
        }
        return out
    }

    private static func drawn(_ shape: [GeoPoint], _ size: CGSize, height: CGFloat, showsLast: Bool, left: Double?, reversed: Bool) -> DuelPicture {
        var out = DuelPicture(size: size)
        let isRing = shape[0].distance(to: shape[shape.count - 1]) <= RouteMatcher.endpointTolerance
        guard let place = RouteGlyph.projector(shape, in: CGSize(width: size.width, height: height), inset: inset) else { return out }
        // Die Strecke in Laufrichtung.
        let forward: [CGPoint] = RingPicture.thinned(shape, most: 240).map { place(shape[$0]) }
        let line: [CGPoint] = reversed ? Array(forward.reversed()) : forward
        guard line.count > 1 else { return out }

        let level = Double(round)
        let grid = RingGrid(RingField(line, closed: isRing), levels: (0.5 + level)...(9.5 + level), cell: 6)
        let inner = grid.ring(radius: 0.5, round: level)
        out.best = inner.count > 2 ? RingPicture.started(inner, on: line, reversed: false) : line
        guard showsLast else { return out }
        let outer = grid.ring(radius: 9.5, round: level)
        out.last = RingPicture.started(outer.count > 2 ? outer : line, on: line, reversed: false)
        guard let left, isRing else { return out }
        // Nur ein Stück, das auf der Runde gut zu sehen ist, fehlt auch im Ring. Ein kurzes zeigen allein die Balken darunter.
        let share: Double = left / max(RouteMath.length(shape), 1)
        if CGFloat(share) * length(line) >= 40 { out.cut(line: line, share: share) }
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

    // MARK: Wörter

    /// Größte Schrift, die in der Runde Platz hat; sonst die größte daneben (schmale Runden).
    private mutating func findRoom(_ text: Words) {
        guard let box = PointBox.of(best), let first = best.first else { return }
        let ring: [CGPoint] = best + [first]
        let middle = CGPoint(x: box.midX, y: box.midY)
        let top: CGFloat = size.height < 225 ? 46 : 56
        let sizes: [CGFloat] = [56, 50, 46, 42, 38, 34].filter { $0 <= top }
        for plain in sizes {
            let wanted = Self.block(plain, text)
            guard let found = Self.inside(wanted.size, ring: ring, box: box, middle: middle) else { continue }
            words = found
            bigSize = wanted.big
            smallSize = wanted.small
            return
        }
        let room: ClosedRange<CGFloat> = 0...max(0, box.minX - 14)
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

    private static func inside(_ size: CGSize, ring: [CGPoint], box: CGRect, middle: CGPoint) -> CGRect? {
        var best: (away: CGFloat, box: CGRect)?
        for across in 1..<20 {
            for down in 1..<20 {
                let x: CGFloat = box.minX + CGFloat(across) * 0.05 * box.width
                let y: CGFloat = box.minY + CGFloat(down) * 0.05 * box.height
                let away: CGFloat = hypot(x - middle.x, y - middle.y)
                guard away < best?.away ?? .infinity else { continue }
                let found = CGRect(x: x - size.width / 2, y: y - size.height / 2, width: size.width, height: size.height)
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
