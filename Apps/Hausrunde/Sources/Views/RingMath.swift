import SwiftUI

/// Maße der Jahresringe je Ort. `gap`: Abstand der Ringe, bis sechs Läufe voll, danach enger, nie unter dem Anteil `least`.
/// `extra`: Abstand des letzten Rings zu seinem Nachbarn; nil = wie alle. `round`: kleinster Radius in einer Bucht.
struct RingStyle: Equatable, Sendable {
    var gap: CGFloat
    var least: CGFloat
    var extra: CGFloat?
    var round: CGFloat
    /// Luft außerhalb des äußersten Rings (halbe Strichstärke und Abstand zum Rand).
    var margin: CGFloat
    var line: CGFloat = 3.5
    var ring: CGFloat = 1
    var best: CGFloat = 2.5
    /// Letzter Lauf: Stärke in Tinte; nil = fein wie alle anderen.
    var newest: CGFloat?
    var newestBest: CGFloat = 3.5
    /// Dunkle Kante um Grün (nur im Hellen).
    var hasEdge = true
    var hasStart = true
    /// Links bündig statt mittig.
    var leads = false
    /// Nach dem Speichern steht „Bestzeit“ außen neben ihrem Ring.
    var namesBest = false
    /// So viele Läufe haben je einen Ring.
    var single = 8
    /// Ältere Läufe als dichte feine Linien innen; sonst fehlen sie, und die Runde bleibt immer gleich groß.
    var hasOld = true
    /// Höchstens so viele Punkte der Strecke, und Weite des Rechengitters.
    var points = 300
    var cell = 6.0

    static let today = RingStyle(gap: 4, least: 0.8, extra: 9, round: 44, margin: 3, newest: 3, leads: true)
    static let welcome = RingStyle(gap: 4, least: 0.8, extra: nil, round: 44, margin: 3.5, newest: nil)
    static let saved = RingStyle(gap: 4.4, least: 0.8, extra: 10, round: 52, margin: 11.5, best: 3, newest: 3.5, newestBest: 4, namesBest: true)
    /// Kleines Bild: Mehr als sechs Ringe liefen zu einer grauen Fläche zusammen.
    static let list = RingStyle(gap: 2.6, least: 1, extra: 3.9, round: 16, margin: 1.1, line: 2.5, ring: 0.9, best: 2.2, newest: 1.5, newestBest: 2.2,
                                hasEdge: false, hasStart: false, single: 6, hasOld: false, points: 120, cell: 3)
    /// „Verlauf“, Monat und Jahr: dasselbe Zeichen, nur mit den Läufen dieser Zeit.
    static let period = RingStyle(gap: 2.6, least: 1, extra: 3.9, round: 16, margin: 1.2, line: 2.5, ring: 0.9, best: 2.2, newest: 1.5, newestBest: 2.2,
                                  hasEdge: false, hasStart: false, leads: true, single: 6, hasOld: false, points: 120, cell: 3)
    /// Dasselbe Zeichen in der kurzen Liste auf „Heute“: höchstens vier Ringe.
    static let mini = RingStyle(gap: 2.3, least: 1, extra: 3.5, round: 12, margin: 1.1, line: 2, ring: 0.75, best: 2, newest: 1.5, newestBest: 2,
                                hasEdge: false, hasStart: false, single: 4, hasOld: false, points: 120, cell: 3)
}

/// Wo die Ringe liegen: Abstand jeder Ringmitte von der Strecke. Die letzten acht Läufe haben je einen Ring, ältere liegen innen
/// als wenige feine Linien dicht beieinander. Ist die Bestzeit darunter, ist eine davon grün: So hat jede Runde immer genau einen grünen Ring.
struct RingLayout: Equatable {
    struct Ring: Equatable {
        var radius: CGFloat
        var isBest = false
        var isNewest = false
        /// Der wievielte Lauf das ist, 0 = ältester.
        var place = 0
    }

    var rings: [Ring] = []
    /// Feine Linien der älteren Läufe, rund eine je zehn.
    var lines: [CGFloat] = []
    /// So viele davon, von innen, stehen für volle zehn Läufe und sind kräftiger: Man sieht, ob es 14 oder 60 sind.
    var tens = 0
    var core: ClosedRange<CGFloat>?
    /// Abstand des äußersten Rings; 0 ohne Lauf.
    var outer: CGFloat = 0

    /// `best`: Platz der Bestzeit, 0 = ältester Lauf.
    init(count: Int, best: Int?, style: RingStyle) {
        guard count > 0 else { return }
        let gap = max(style.gap * style.least, min(style.gap, style.gap * 6 / CGFloat(count)))
        let old = max(0, count - style.single)
        var r = 0.4 * gap, shown = Array(old..<count)
        // Ohne ältere Läufe im Bild nimmt die Bestzeit den innersten Platz.
        if !style.hasOld, let best, best < old { shown[0] = best }
        if old > 0, style.hasOld {
            let from = 1.15 * gap
            let wide = min(3.2 * gap, 0.6 * gap * CGFloat(old).squareRoot())
            core = from...(from + wide)
            r = from + wide
            let count = max(1, Int(wide / (0.75 * gap))), step = wide / CGFloat(count)
            lines = (0..<count).map { from + (CGFloat($0) + 0.5) * step }
            if let best, best < old { rings.append(Ring(radius: lines.remove(at: count / 2), isBest: true, place: best)) }
            tens = min(lines.count, old / 10)
        }
        for i in shown {
            let newest = i == count - 1
            r += newest && count > 1 ? (style.extra ?? gap) : gap
            rings.append(Ring(radius: r, isBest: i == best, isNewest: newest, place: i))
        }
        outer = r
    }

    /// Rand um die Strecke: mindestens für sechs Ringe, damit die Runde nicht schrumpft, während sie ihre ersten bekommt.
    static func inset(count: Int, style: RingStyle) -> CGFloat {
        max(RingLayout(count: count, best: nil, style: style).outer, RingLayout(count: 6, best: nil, style: style).outer) + style.margin
    }
}

/// Die fertig gerechneten Linien einer Runde mit ihren Ringen. Wird abseits des Hauptfadens gerechnet und aufgehoben (`RingStore`).
struct RingPicture: Sendable, Equatable {
    struct Ring: Sendable, Equatable {
        var points: [CGPoint]
        var isBest: Bool
        var isNewest: Bool
        var radius: CGFloat
        /// Der wievielte Lauf das ist, 0 = ältester.
        var place: Int
    }

    /// Ein Stück des letzten Rings in einer Farbe.
    struct Part: Sendable, Equatable {
        var points: [CGPoint]
        var verdict: RouteVerdict
        /// Der eine Kilometer, den der Satz nennt.
        var isMost = false
        var isLoop = false
        /// Offene Strecke: die andere Seite des Rings und seine Enden. Dort wurde nichts gemessen.
        var isBack = false
    }

    /// Farbe und Betonung eines Punkts.
    struct Mark: Hashable {
        var verdict: RouteVerdict
        var isMost = false
        var isBack = false
    }

    var size: CGSize
    var style: RingStyle
    var line: [CGPoint] = []
    /// Stellen, an denen die Spur unterbrochen war: Dort beginnt die gezeichnete Strecke neu.
    var breaks: Set<Int> = []
    /// Ältere Läufe: feine Linien innen.
    var core: [[CGPoint]] = []
    /// Die innersten davon stehen für je zehn Läufe.
    var tens = 0
    var rings: [Ring] = []
    /// Farben des letzten Laufs auf seinem Ring, bei offenen Strecken nur auf einer Seite.
    var parts: [Part] = []
    /// Auf dem Ring hat ein Kilometer keinen eigenen Platz (enge Bucht): Dann liegen die Farben auf der Strecke selbst.
    var isOnLine = false
    var isOpen = false

    /// `verdicts` und `most`: ein Eintrag je Punkt der Strecke (`LastRing`), leer = einfarbig. `reversed`: Der Lauf ging der Strecke entgegen.
    static func make(shape: [GeoPoint], size: CGSize, count: Int, best: Int?, style: RingStyle, verdicts: [RouteVerdict] = [], most: [Bool] = [],
                     reversed: Bool = false, ringsToo: Bool = true) -> RingPicture {
        // Neben dem genannten Kilometer steht sein Name. Fehlt dafür der Platz, wird die Runde etwas kleiner, aber nie niedriger als 60 pt.
        let spare = min(size.width, size.height) / 2 - RingLayout.inset(count: count, style: style) - 30
        var out = drawn(shape: shape, size: size, count: count, best: best, style: style, verdicts: verdicts, most: most, reversed: reversed, ringsToo: ringsToo, free: 0)
        // Dasselbe gilt für das Wort „Bestzeit“ nach dem Speichern.
        func lacksRoom() -> Bool {
            let mark = out.markBox(nameSize)
            if out.parts.contains(where: \.isMost), mark == nil { return true }
            return style.namesBest && out.hasOtherBest && out.bestPlace(bestSize, beside: mark) == nil
        }
        for free in [8, 16, 24, 32] as [CGFloat] where free <= spare && lacksRoom() {
            out = drawn(shape: shape, size: size, count: count, best: best, style: style, verdicts: verdicts, most: most, reversed: reversed, ringsToo: ringsToo, free: free)
        }
        guard style.namesBest, out.bestPlace(bestSize, beside: out.markBox(nameSize))?.isVivid == true else { return out }
        // Steht das Wort an einem farbigen Stück, macht eine etwas kleinere Runde Platz an einem grauen; hilft das nicht, bleibt sie groß.
        for free in [8, 16, 24] as [CGFloat] where free <= spare {
            let less = drawn(shape: shape, size: size, count: count, best: best, style: style, verdicts: verdicts, most: most, reversed: reversed, ringsToo: ringsToo, free: free)
            let mark = less.markBox(nameSize)
            if mark != nil || !less.parts.contains(where: \.isMost), less.bestPlace(bestSize, beside: mark)?.isVivid == false { return less }
        }
        return out
    }

    /// Platz für „km 12“ oder „0,4 km“ in 17 pt.
    static let nameSize = CGSize(width: 52, height: 25)
    /// Platz für „Melhor tempo“ in 13 pt.
    static let bestSize = CGSize(width: 84, height: 19)

    /// Der grüne Ring ist nicht der neueste: Dann braucht er seinen Namen, sonst nennt ihn die Überschrift.
    var hasOtherBest: Bool { rings.contains { $0.isBest && !$0.isNewest } }

    private static func drawn(shape: [GeoPoint], size: CGSize, count: Int, best: Int?, style: RingStyle, verdicts: [RouteVerdict], most: [Bool],
                              reversed: Bool, ringsToo: Bool, free: CGFloat) -> RingPicture {
        var out = RingPicture(size: size, style: style)
        let inset = min(RingLayout.inset(count: count, style: style) + free, max(0, min(size.width, size.height) / 2 - 8))
        guard shape.count > 1, let place = RouteGlyph.projector(shape, in: size, inset: inset) else { return out }
        let kept = thinned(shape, most: style.points)
        var line = kept.map { place(shape[$0]) }
        if style.leads, let left = line.map(\.x).min() { line = line.map { CGPoint(x: $0.x - left + inset, y: $0.y) } }
        out.line = line
        out.breaks = Set(kept.indices.filter { $0 > 0 && shape[kept[$0]].gap == true })
        out.isOpen = shape[0].distance(to: shape[shape.count - 1]) > RouteMatcher.endpointTolerance
        guard ringsToo, count > 0 else { return out }

        let layout = RingLayout(count: count, best: best, style: style)
        let least = layout.core?.lowerBound ?? layout.rings.map(\.radius).min() ?? 0
        let levels = Double(least + style.round)...Double(layout.outer + style.round)
        let grid = RingGrid(RingField(line, closed: !out.isOpen), levels: levels, cell: style.cell)
        func ring(_ r: CGFloat) -> [CGPoint] { grid.ring(radius: Double(r), round: Double(style.round)) }
        out.core = layout.lines.map(ring)
        out.tens = layout.tens
        out.rings = layout.rings.map { one in
            let points = ring(one.radius)
            return Ring(points: one.isNewest ? started(points, on: line, reversed: reversed) : points, isBest: one.isBest, isNewest: one.isNewest, radius: one.radius,
                        place: one.place)
        }
        guard verdicts.count == shape.count, let newest = out.rings.last, !newest.isBest else { return out }
        let own = kept.map { Mark(verdict: verdicts[$0], isMost: most.count == shape.count && most[$0]) }
        if let parts = colored(ring: newest.points, line: line, marks: own, reversed: reversed, isOpen: out.isOpen) {
            out.parts = parts
        } else {
            out.parts = pieces(along: line, marks: own)
            out.isOnLine = true
        }
        return out
    }

    /// Jeder n-te Punkt, dazu Anfang, Ende und beide Seiten einer Unterbrechung.
    static func thinned(_ shape: [GeoPoint], most: Int) -> [Int] {
        let step = max(1, Int((Double(shape.count - 1) / Double(max(most, 2))).rounded(.up)))
        return shape.indices.filter { i in
            if i % step == 0 || i == shape.count - 1 || shape[i].gap == true { return true }
            return shape[i + 1].gap == true
        }
    }

    /// Der Ring beginnt neben dem Startpunkt und läuft in Laufrichtung: So wächst er wie der Lauf.
    static func started(_ ring: [CGPoint], on line: [CGPoint], reversed: Bool) -> [CGPoint] {
        let way = reversed ? Array(line.reversed()) : line
        guard ring.count > 2, let start = way.first, way.count > 1 else { return ring }
        let from = ring.indices.min { hypot(ring[$0].x - start.x, ring[$0].y - start.y) < hypot(ring[$1].x - start.x, ring[$1].y - start.y) } ?? 0
        let turned = Array(ring[from...]) + Array(ring[..<from])
        let ahead = way[min(6, way.count - 1)]
        let next = turned[min(4, turned.count - 1)], first = turned[0]
        let same = (next.x - first.x) * (ahead.x - start.x) + (next.y - first.y) * (ahead.y - start.y)
        return same >= 0 ? turned : [turned[0]] + turned.dropFirst().reversed()
    }

    // MARK: Farben

    /// Zusammenhängende Stücke auf der Strecke selbst.
    private static func pieces(along line: [CGPoint], marks: [Mark]) -> [Part] {
        var out: [Part] = [], from = 0
        while from < line.count - 1 {
            var to = from + 1
            while to < line.count - 1, marks[to] == marks[from] { to += 1 }
            out.append(Part(points: Array(line[from...to]), verdict: marks[from].verdict, isMost: marks[from].isMost))
            from = to
        }
        return out
    }

    /// Der letzte Ring in den Farben des Laufs: Jede Stelle bekommt die Wertung des nächsten Streckenpunkts. Von A nach B trägt sie nur eine Seite, die, auf der
    /// mehr von der Strecke Platz hat; sind beide gleich gut, die linke. nil: Auf dem Ring hätte ein Stück keinen Platz an seiner Stelle.
    private static func colored(ring: [CGPoint], line: [CGPoint], marks: [Mark], reversed: Bool, isOpen: Bool) -> [Part]? {
        guard ring.count > 2, line.count > 1, marks.count == line.count else { return [] }
        let dots = evenly(ring, every: 1.2)
        if !isOpen {
            // Ein Stück ab 14 pt ist auch dann zu sehen, wenn der Rest des Kilometers in einer Bucht liegt.
            let near = dots.map { nearest(to: $0, on: line, reversed: reversed) }, around = near.map { marks[$0] }
            guard longest(around)?.count ?? 0 >= 12 || hasPlace(marks, covered: covered(near, count: line.count), onlyMost: true) else { return nil }
            return loop(ring: ring, dots: dots, marks: around)
        }
        let near = dots.map { closest(to: $0, on: line) }
        let sides = [false, true].map { isRight in
            dots.indices.map { isBeside(dots[$0], line, at: near[$0], reversed: reversed != isRight) ? near[$0] : nil }
        }
        let places = sides.map { covered($0, count: line.count) }, share = places.map { place in place.filter { $0 }.count }
        let first = share[1] > share[0] + line.count / 20 ? 1 : 0
        guard let side = [first, 1 - first].first(where: { hasPlace(marks, covered: places[$0], onlyMost: false) }) else { return nil }
        return loop(ring: ring, dots: dots, marks: sides[side].map { $0.map { marks[$0] } ?? Mark(verdict: .even, isBack: true) })
    }

    /// Welche Streckenpunkte eine Stelle auf dem Ring haben; in einer sanften Biegung liegen die Stellen etwas weiter auseinander.
    private static func covered(_ near: [Int?], count: Int) -> [Bool] {
        var out = [Bool](repeating: false, count: count)
        for i in near.compactMap({ $0 }) { for k in max(0, i - 2)...min(count - 1, i + 2) { out[k] = true } }
        return out
    }

    /// Hat jedes Stück genug Platz an seiner Stelle? In einer Ecke nach innen fällt immer etwas weg: Vom genannten Kilometer müssen 40 % zu sehen sein, von den
    /// anderen Farben 30 %, von „gleich“ ein Rest. `onlyMost`: nur nach dem genannten gefragt.
    private static func hasPlace(_ marks: [Mark], covered: [Bool], onlyMost: Bool) -> Bool {
        var from = 0
        while from < marks.count {
            var to = from + 1
            while to < marks.count, marks[to] == marks[from] { to += 1 }
            let found = Double(covered[from..<to].filter { $0 }.count) / Double(to - from), mark = marks[from]
            let least = mark.isMost ? 0.4 : mark.verdict == .even ? 0.1 : 0.3
            if mark.isMost || (!onlyMost && to - from > 3), found < least { return false }
            from = to
        }
        return true
    }

    /// Gleiche Stellen nebeneinander werden ein Stück; Stücke unter 6 pt gehen im Nachbarn auf. Der genannte Kilometer ist genau ein Stück, mindestens 14 pt lang.
    private static func loop(ring: [CGPoint], dots: [CGPoint], marks: [Mark]) -> [Part] {
        var around = marks
        let count = dots.count
        if let long = longest(around), let mark = around.first(where: \.isMost) {
            // In einer Bucht berührt ein Kilometer den Ring an zwei Stellen: Dick ist nur die längere.
            for i in around.indices where around[i].isMost && (i - long.from + count) % count >= long.count { around[i].isMost = false }
            let more = max(0, 12 - long.count + 1) / 2
            if more > 0 { for k in -more..<(long.count + more) { around[(long.from + k + count) % count] = mark } }
        }
        // Die Zeichnung beginnt an einem Farbwechsel, sonst läge mitten in einer Farbe eine Naht.
        let start = around.indices.first { around[$0] != around[($0 + count - 1) % count] } ?? 0
        var runs: [(from: Int, to: Int, mark: Mark)] = []
        for i in 0..<count {
            let mark = around[(start + i) % count]
            if let last = runs.last, last.mark == mark { runs[runs.count - 1].to = i + 1 } else { runs.append((from: i, to: i + 1, mark: mark)) }
        }
        let long = runs.filter { Double($0.to - $0.from) * 1.2 >= 6 }
        let kept = long.isEmpty ? Array(runs.prefix(1)) : long
        var joined: [(from: Int, to: Int, mark: Mark)] = []
        for run in kept {
            if let last = joined.last, last.mark == run.mark {
                joined[joined.count - 1].to = run.to
            } else {
                if !joined.isEmpty { joined[joined.count - 1].to = run.from }
                joined.append(run)
            }
        }
        if joined.count > 1, let first = joined.first, let last = joined.last, first.mark == last.mark {
            joined.removeFirst()
            joined[joined.count - 1].to = count + first.to
        } else if !joined.isEmpty {
            joined[joined.count - 1].to = count + joined[0].from
        }
        if joined.count == 1 { return [Part(points: ring, verdict: joined[0].mark.verdict, isMost: joined[0].mark.isMost, isLoop: true, isBack: joined[0].mark.isBack)] }
        return joined.map { run in
            Part(points: (run.from...run.to).map { dots[(start + $0) % count] }, verdict: run.mark.verdict, isMost: run.mark.isMost,
                 isBack: run.mark.isBack)
        }
    }

    /// Das längste Stück des genannten Kilometers auf dem geschlossenen Ring.
    private static func longest(_ around: [Mark]) -> (from: Int, count: Int)? {
        let count = around.count
        guard let other = around.firstIndex(where: { !$0.isMost }) else { return around.isEmpty ? nil : (from: 0, count: count) }
        var best: (from: Int, count: Int)?, run = 0
        for k in 1...count {
            if around[(other + k) % count].isMost {
                run += 1
            } else {
                if run > best?.count ?? 0 { best = (from: (other + k - run + count) % count, count: run) }
                run = 0
            }
        }
        return best
    }

    /// Von A nach B: Die Stelle liegt in Laufrichtung links neben der Strecke, nicht rechts und nicht jenseits von Start oder Ziel.
    static func isBeside(_ q: CGPoint, _ line: [CGPoint], at i: Int, reversed: Bool) -> Bool {
        let a = line[max(0, i - 1)], b = line[min(line.count - 1, i + 1)], p = line[i]
        let x = b.x - a.x, y = b.y - a.y, dx = q.x - p.x, dy = q.y - p.y, along = x * dx + y * dy
        if (i == 0 && along < 0) || (i == line.count - 1 && along > 0) { return false }
        let side = x * dy - y * dx
        return reversed ? side > 0 : side < 0
    }

    /// Platz für den Namen des genannten Kilometers außen neben seinem Stück; nil, wenn er dort nicht ganz ins Bild passt.
    func markBox(_ text: CGSize) -> CGRect? {
        guard let part = parts.first(where: \.isMost), let ring = rings.last?.points, ring.count > 8, line.count > 1 else { return nil }
        // Liegen die Farben auf der Strecke, steht der Name außen am Ring, wo er ihr am nächsten ist.
        if isOnLine { return place(text, at: Self.closest(to: part.points[part.points.count / 2], on: ring), of: ring, ring: ring) }
        // Am besten neben der Mitte; reicht dort der Platz bis zum Bildrand nicht, weiter vorn oder hinten an demselben Stück.
        let last = Double(part.points.count - 1)
        for share in [0.5, 0.35, 0.65, 0.2, 0.8, 0.08, 0.92] {
            if let box = place(text, at: Int((last * share).rounded()), of: part.points, ring: ring) { return box }
        }
        return nil
    }

    private func place(_ text: CGSize, at i: Int, of own: [CGPoint], ring: [CGPoint]) -> CGRect? {
        let p = own[i], foot = line[Self.nearest(to: p, on: line, reversed: false)]
        // Quer zum Ring, weg von der Strecke. In einer Biegung zeigt der nächste Streckenpunkt in eine andere Richtung.
        let a = own[max(0, i - 4)], b = own[min(own.count - 1, i + 4)], long = max(hypot(b.x - a.x, b.y - a.y), 0.001)
        let side: CGFloat = (b.y - a.y) * (p.x - foot.x) - (b.x - a.x) * (p.y - foot.y) < 0 ? -1 : 1
        let nx = side * (b.y - a.y) / long, ny = -side * (b.x - a.x) / long
        let outer = rings.last?.radius ?? 0, frame = CGRect(origin: .zero, size: size)
        for free in [10, 16, 24, 34] as [CGFloat] {
            // Zuerst quer zum Ring, am Bildrand waagrecht oder senkrecht daneben.
            for way in [CGPoint(x: nx, y: ny), CGPoint(x: nx < 0 ? -1 : 1, y: 0), CGPoint(x: 0, y: ny < 0 ? -1 : 1)] {
                let reach = free + abs(way.x) * text.width / 2 + abs(way.y) * text.height / 2
                let middle = CGPoint(x: p.x + way.x * reach, y: p.y + way.y * reach)
                let box = CGRect(x: middle.x - text.width / 2, y: middle.y - text.height / 2, width: text.width, height: text.height)
                guard frame.contains(box), RouteRace.gap(box, ring) >= 6 else { continue }
                // Nie zwischen Ring und Strecke.
                if line.allSatisfy({ hypot($0.x - middle.x, $0.y - middle.y) > outer }) { return box }
            }
        }
        return nil
    }

    /// Wo „Bestzeit“ steht: außen neben der Runde, mit dem kürzesten Strich zum grünen Ring, lieber oben als unten, frei von `mark` („km 6“).
    /// Am liebsten kreuzt er ein graues Stück: Über einem farbigen sähe es aus, als hieße dieses „Bestzeit“. `edge`: Ende des Strichs.
    func bestPlace(_ text: CGSize, beside mark: CGRect?) -> (box: CGRect, foot: CGPoint, edge: CGPoint, isVivid: Bool)? {
        guard let best = rings.first(where: { $0.isBest && !$0.isNewest }), let outer = rings.last?.points, outer.count > 8, line.count > 1 else { return nil }
        let vivid = parts.filter { !$0.isBack && $0.verdict != .even }.flatMap(\.points)
        let thick = parts.filter(\.isMost).flatMap(\.points), frame = CGRect(origin: .zero, size: size)
        var found: (cost: CGFloat, box: CGRect, foot: CGPoint, edge: CGPoint, isVivid: Bool)?
        for k in 0..<36 {
            guard let box = place(text, at: k * outer.count / 36, of: outer, ring: outer), frame.contains(box) else { continue }
            if let mark, box.intersects(mark.insetBy(dx: -8, dy: -4)) { continue }
            let foot = best.points[Self.closest(to: CGPoint(x: box.midX, y: box.midY), on: best.points)]
            let near = box.insetBy(dx: -4, dy: 0), edge = CGPoint(x: min(near.maxX, max(near.minX, foot.x)), y: min(near.maxY, max(near.minY, foot.y)))
            // Der Strich kreuzt nur den Ring dieses Laufs, nie den dicken Kilometer oder „km 6“.
            let stem = (0...12).map { CGPoint(x: foot.x + (edge.x - foot.x) * CGFloat($0) / 12, y: foot.y + (edge.y - foot.y) * CGFloat($0) / 12) }
            if stem.contains(where: { p in thick.contains { hypot($0.x - p.x, $0.y - p.y) < 8 } || mark?.insetBy(dx: -4, dy: 0).contains(p) == true }) { continue }
            let isVivid = stem.contains { p in vivid.contains { hypot($0.x - p.x, $0.y - p.y) < 5 } }
            let cost = hypot(edge.x - foot.x, edge.y - foot.y) + (box.midY > size.height / 2 ? 10 : 0) + (isVivid ? 24 : 0)
            if cost < found?.cost ?? .infinity { found = (cost: cost, box: box, foot: foot, edge: edge, isVivid: isVivid) }
        }
        return found.map { (box: $0.box, foot: $0.foot, edge: $0.edge, isVivid: $0.isVivid) }
    }

    /// Der nächste Streckenpunkt, ohne Rücksicht auf hin und zurück: Eine offene Strecke hat nur einen Weg.
    static func closest(to q: CGPoint, on line: [CGPoint]) -> Int {
        line.indices.min { hypot(line[$0].x - q.x, line[$0].y - q.y) < hypot(line[$1].x - q.x, line[$1].y - q.y) } ?? 0
    }

    /// Nächster Streckenpunkt. Liegen Hin- und Rückweg gleich nah, gilt der, von dem aus die Stelle in Laufrichtung rechts liegt.
    static func nearest(to q: CGPoint, on line: [CGPoint], reversed: Bool) -> Int {
        var least = CGFloat.infinity
        for p in line { least = min(least, hypot(p.x - q.x, p.y - q.y)) }
        var best = 0, bestAway = CGFloat.infinity, right = -1, rightAway = CGFloat.infinity, hasLeft = false
        for i in line.indices {
            let p = line[i], away = hypot(p.x - q.x, p.y - q.y)
            guard away < least + 1.5 else { continue }
            if away < bestAway { bestAway = away; best = i }
            let a = line[max(0, i - 1)], b = line[min(line.count - 1, i + 1)]
            let side = (b.x - a.x) * (q.y - p.y) - (b.y - a.y) * (q.x - p.x)
            let onRight = reversed ? side < 0 : side > 0
            if onRight {
                if away < rightAway { rightAway = away; right = i }
            } else if side != 0 {
                hasLeft = true
            }
        }
        return right >= 0 && hasLeft ? right : best
    }

    /// Punkte in gleichen Abständen auf einer geschlossenen Linie.
    static func evenly(_ loop: [CGPoint], every step: CGFloat) -> [CGPoint] {
        guard let first = loop.first, loop.count > 1 else { return loop }
        let closed = loop + [first]
        var total: CGFloat = 0
        for i in 1..<closed.count { total += hypot(closed[i].x - closed[i - 1].x, closed[i].y - closed[i - 1].y) }
        let count = max(24, Int(total / step)), wide = total / CGFloat(count)
        var out: [CGPoint] = [], passed: CGFloat = 0, next: CGFloat = 0
        for i in 1..<closed.count {
            let a = closed[i - 1], b = closed[i], long = hypot(b.x - a.x, b.y - a.y)
            while long > 0, next <= passed + long, out.count < count {
                let f = (next - passed) / long
                out.append(CGPoint(x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f))
                next += wide
            }
            passed += long
        }
        return out
    }

    /// Der Lauf, dessen Ring dem Finger am nächsten liegt; nil, wenn dort keiner ist. Ältere Läufe ohne eigenen Ring lassen sich so nicht wählen.
    func run(at p: CGPoint, within reach: CGFloat = 24) -> Int? {
        var best: (away: CGFloat, place: Int)?
        for ring in rings {
            let away = RouteRace.gap(CGRect(origin: p, size: .zero), ring.points + ring.points.prefix(1))
            if away <= reach, away < best?.away ?? .infinity { best = (away: away, place: ring.place) }
        }
        return best?.place
    }

    // MARK: Hilfen für die Wörter

    /// Äußerster Schnittpunkt einer waagrechten Linie mit einem Ring.
    static func rightmost(of ring: [CGPoint], at y: CGFloat) -> CGFloat? {
        var best: CGFloat?
        for i in ring.indices {
            let a = ring[i], b = ring[(i + 1) % ring.count]
            guard (a.y <= y) != (b.y <= y) else { continue }
            let x = a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y)
            best = max(best ?? x, x)
        }
        return best
    }
}

/// Entfernung zur Strecke. Eine geschlossene Runde ist eine Fläche: Innen ist die Entfernung 0.
struct RingField {
    private let xs: [Double]
    private let ys: [Double]
    /// Je zwölf Stücke ein Kreis, der sie umschließt: Liegt er weiter weg als der beste Fund, braucht keins von ihnen geprüft zu werden.
    private let blocks: [Block]
    let isClosed: Bool

    private struct Block {
        var x: Double
        var y: Double
        var reach: Double
        var from: Int
        var to: Int
    }

    struct Foot {
        var away: Double
        var x: Double
        var y: Double
    }

    init(_ line: [CGPoint], closed: Bool) {
        let all = closed && line.count > 2 ? line + [line[0]] : line
        let xs = all.map { Double($0.x) }, ys = all.map { Double($0.y) }
        self.xs = xs
        self.ys = ys
        isClosed = closed && line.count > 2
        var blocks: [Block] = [], from = 0
        while from < all.count - 1 {
            let to = min(from + 12, all.count - 1), x = (xs[from...to].min()! + xs[from...to].max()!) / 2, y = (ys[from...to].min()! + ys[from...to].max()!) / 2
            var reach = 0.0
            for i in from...to { reach = max(reach, hypot(xs[i] - x, ys[i] - y)) }
            blocks.append(Block(x: x, y: y, reach: reach, from: from, to: to))
            from = to
        }
        self.blocks = blocks
    }

    var bounds: (x: ClosedRange<Double>, y: ClosedRange<Double>) {
        (x: (xs.min() ?? 0)...(xs.max() ?? 0), y: (ys.min() ?? 0)...(ys.max() ?? 0))
    }

    /// Der nächste Ort auf der Strecke. `exact`: Nur in diesem Bereich muss die Entfernung stimmen, darunter und darüber genügt, dass sie es auch ist.
    func foot(_ x: Double, _ y: Double, exact: ClosedRange<Double> = 0...Double.infinity) -> Foot {
        // Zuerst der Kreis, der am nächsten liegt: Danach fallen fast alle anderen weg.
        var first = 0, least = Double.infinity
        for i in blocks.indices {
            let dx = blocks[i].x - x, dy = blocks[i].y - y, away = (dx * dx + dy * dy).squareRoot() - blocks[i].reach
            if away < least { least = away; first = i }
        }
        var best = Foot(away: .infinity, x: 0, y: 0)
        if least > exact.upperBound { return best }
        search(blocks[first], x, y, &best)
        if best.away < exact.lowerBound { return best }
        for i in blocks.indices where i != first {
            let dx = blocks[i].x - x, dy = blocks[i].y - y, near = best.away + blocks[i].reach
            if dx * dx + dy * dy < near * near { search(blocks[i], x, y, &best) }
        }
        return best
    }

    private func search(_ block: Block, _ x: Double, _ y: Double, _ best: inout Foot) {
        var least = best.away * best.away
        for i in (block.from + 1)...block.to {
            let ax = xs[i - 1], ay = ys[i - 1], dx = xs[i] - ax, dy = ys[i] - ay
            let long = dx * dx + dy * dy
            var t = 0.0
            if long > 0 { t = ((x - ax) * dx + (y - ay) * dy) / long }
            if t < 0 { t = 0 } else if t > 1 { t = 1 }
            let cx = ax + t * dx, cy = ay + t * dy
            let away = (x - cx) * (x - cx) + (y - cy) * (y - cy)
            if away < least { least = away; best = Foot(away: away.squareRoot(), x: cx, y: cy) }
        }
    }

    /// Wo eine waagrechte Linie die Runde kreuzt, von links nach rechts, mit der Richtung (+1 oder −1). Innen ist, wo die Summe rechts davon nicht 0 ist.
    func crossings(_ y: Double) -> [(x: Double, turn: Int)] {
        var out: [(x: Double, turn: Int)] = []
        for i in 1..<xs.count {
            let ay = ys[i - 1], by = ys[i]
            guard (ay <= y) != (by <= y) else { continue }
            out.append((x: xs[i - 1] + (xs[i] - xs[i - 1]) * (y - ay) / (by - ay), turn: by > ay ? 1 : -1))
        }
        return out.sorted { $0.x < $1.x }
    }
}

/// Rechnet die Ringe durch „Schließen“: erst um Abstand und `round` nach außen, dann um `round` zurück. Dabei füllt sich jede Einbuchtung mit einem Bogen,
/// und kein Ring bekommt eine Ecke. Zwei Ringe liegen überall mindestens so weit auseinander, wie ihre Abstände sich unterscheiden.
///
/// Der äußere Umriss kommt aus der Entfernung zur Strecke auf einem Gitter, jeder Punkt wird danach genau nachgerechnet. Zurück geht es auf der Geraden zum
/// nächsten Ort der Strecke, an einer Ecke des Umrisses auf einem Bogen um sie. Das Gitter gilt für alle Ringe einer Runde.
struct RingGrid {
    private let field: RingField
    private let cell: Double
    private let x0: Double
    private let y0: Double
    private let columns: Int
    private let rows: Int
    private var away: [Double]

    /// `levels`: kleinster und größter Umriss, der gebraucht wird.
    init(_ field: RingField, levels: ClosedRange<Double>, cell: Double) {
        self.field = field
        self.cell = cell
        let margin = levels.upperBound + 1.5 * cell, bounds = field.bounds
        let exact = max(0, levels.lowerBound - 1.5 * cell)...margin
        x0 = bounds.x.lowerBound - margin
        y0 = bounds.y.lowerBound - margin
        columns = Int((bounds.x.upperBound - bounds.x.lowerBound + 2 * margin) / cell) + 2
        rows = Int((bounds.y.upperBound - bounds.y.lowerBound + 2 * margin) / cell) + 2
        away = Array(repeating: 0, count: columns * rows)
        for j in 0..<rows {
            let y = y0 + Double(j) * cell, edges = field.isClosed ? field.crossings(y) : []
            var passed = 0, turns = edges.reduce(0) { $0 + $1.turn }
            for i in 0..<columns {
                let x = x0 + Double(i) * cell
                while passed < edges.count, edges[passed].x <= x { turns -= edges[passed].turn; passed += 1 }
                if turns != 0 { continue }
                away[j * columns + i] = field.foot(x, y, exact: exact).away
            }
        }
    }

    /// Ein Punkt des Umrisses und die Richtung dorthin von der Strecke aus.
    private struct Rim {
        var x: Double
        var y: Double
        var nx: Double
        var ny: Double
    }

    func ring(radius: Double, round: Double) -> [CGPoint] {
        let level = radius + round
        var rim: [Rim] = [], largest = -1.0
        for loop in loops(level) {
            let points = loop.map { point($0, level) }
            var area = 0.0
            for i in points.indices {
                let a = points[i], b = points[(i + 1) % points.count]
                area += a.x * b.y - b.x * a.y
            }
            if abs(area) > largest { largest = abs(area); rim = points }
        }
        var out: [CGPoint] = []
        for i in rim.indices { join(rim[i], rim[(i + 1) % rim.count], level: level, round: round, depth: 0, into: &out) }
        return out
    }

    /// Umrisse auf dem Gitter als Folgen von Gitterkanten: 2 · Knoten waagrecht, +1 senkrecht.
    private func loops(_ level: Double) -> [[Int]] {
        var next: [Int: Int] = [:]
        for j in 0..<(rows - 1) {
            for i in 0..<(columns - 1) {
                let a = j * columns + i
                let one = away[a] < level, two = away[a + 1] < level, three = away[a + columns + 1] < level, four = away[a + columns] < level
                if one == two, two == three, three == four { continue }
                let inside = [one, two, three, four]
                let edges = [2 * a, 2 * (a + 1) + 1, 2 * (a + columns), 2 * a + 1]
                for k in 0..<4 where inside[k] && !inside[(k + 1) % 4] {
                    var m = (k + 1) % 4
                    while !inside[(m + 1) % 4] { m = (m + 1) % 4 }
                    next[edges[k]] = edges[m]
                }
            }
        }
        var out: [[Int]] = []
        // Der kleinste Schlüssel zuerst: Dasselbe Bild entsteht jedes Mal gleich.
        for start in next.keys.sorted() where next[start] != nil {
            var loop: [Int] = [], edge = start
            while let following = next.removeValue(forKey: edge) {
                loop.append(edge)
                edge = following
            }
            if loop.count > 2 { out.append(loop) }
        }
        return out
    }

    /// Der Umrisspunkt auf einer Gitterkante, zweimal genau nachgerechnet.
    private func point(_ edge: Int, _ level: Double) -> Rim {
        let a = edge / 2, b = edge % 2 == 0 ? a + 1 : a + columns
        let ax = x0 + Double(a % columns) * cell, ay = y0 + Double(a / columns) * cell
        let bx = x0 + Double(b % columns) * cell, by = y0 + Double(b / columns) * cell
        var low = 0.0, high = 1.0, atLow = away[a] - level, atHigh = away[b] - level
        var out = Rim(x: ax, y: ay, nx: 1, ny: 0)
        for _ in 0..<2 {
            let t = low + (high - low) * atLow / (atLow - atHigh)
            let x = ax + (bx - ax) * t, y = ay + (by - ay) * t
            let foot = field.foot(x, y), off = foot.away - level
            out = Rim(x: x, y: y, nx: (x - foot.x) / foot.away, ny: (y - foot.y) / foot.away)
            if off == 0 { break }
            if (off < 0) == (atLow < 0) { low = t; atLow = off } else { high = t; atHigh = off }
        }
        return out
    }

    private func join(_ p: Rim, _ q: Rim, level: Double, round: Double, depth: Int, into out: inout [CGPoint]) {
        let turn = atan2(p.nx * q.ny - p.ny * q.nx, p.nx * q.nx + p.ny * q.ny)
        if abs(turn) > 0.2, depth < 7, hypot(p.x - q.x, p.y - q.y) > 0.05 {
            // Dazwischen liegt eine Ecke des Umrisses: annähern.
            let x = (p.x + q.x) / 2, y = (p.y + q.y) / 2, foot = field.foot(x, y)
            let nx = (x - foot.x) / foot.away, ny = (y - foot.y) / foot.away
            let middle = Rim(x: foot.x + nx * level, y: foot.y + ny * level, nx: nx, ny: ny)
            join(p, middle, level: level, round: round, depth: depth + 1, into: &out)
            join(middle, q, level: level, round: round, depth: depth + 1, into: &out)
            return
        }
        let ax = p.x - round * p.nx, ay = p.y - round * p.ny
        let bx = q.x - round * q.nx, by = q.y - round * q.ny
        out.append(CGPoint(x: ax, y: ay))
        let steps = Int(hypot(ax - bx, ay - by) / 3)
        guard steps > 0 else { return }
        for i in 1...steps {
            let t = Double(i) / Double(steps + 1)
            let c = cos(turn * t), s = sin(turn * t)
            let nx = p.nx * c - p.ny * s, ny = p.nx * s + p.ny * c
            out.append(CGPoint(x: p.x + (q.x - p.x) * t - round * nx, y: p.y + (q.y - p.y) * t - round * ny))
        }
    }
}
