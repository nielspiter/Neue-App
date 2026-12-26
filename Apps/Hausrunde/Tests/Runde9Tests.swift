import XCTest
import SwiftData
import PhotoCore
@testable import Hausrunde

/// Oberfläche H2: Ringe, Wörter daran, Zeilen, die aufgehen, und der Stand vor einem Lauf.
@MainActor
final class Runde9Tests: XCTestCase {
    private let day = Date(timeIntervalSince1970: 1_790_000_000)

    // MARK: Lage der Ringe

    private func outer(_ count: Int, _ style: RingStyle) -> CGFloat { RingLayout(count: count, best: nil, style: style).outer }

    func testLageDerRinge() throws {
        let known: [(Int, CGFloat, CGFloat, CGFloat)] = [(1, 5.6, 6.2, 3.6), (2, 14.6, 16.2, 7.5), (6, 30.6, 33.8, 17.9), (8, 32.7, 36.0, 17.9), (14, 39.8, 43.9, 17.9), (60, 45.3, 50.0, 17.9)]
        for (count, today, saved, list) in known {
            XCTAssertEqual(outer(count, .today), today, accuracy: 0.06, "\(count) heute")
            XCTAssertEqual(outer(count, .saved), saved, accuracy: 0.06, "\(count) gespeichert")
            XCTAssertEqual(outer(count, .list), list, accuracy: 0.06, "\(count) Liste")
        }
        let sixty = RingLayout(count: 60, best: 3, style: .today), core = try XCTUnwrap(sixty.core)
        XCTAssertEqual(core.lowerBound, 3.7, accuracy: 0.06)
        XCTAssertEqual(core.upperBound, 13.9, accuracy: 0.06)
        XCTAssertNil(RingLayout(count: 8, best: 3, style: .today).core)
        // Ältere Läufe sind einzelne feine Linien mit Luft dazwischen, nie eine graue Fläche; eine davon ist hier die grüne.
        let old = (sixty.lines + sixty.rings.filter(\.isBest).map(\.radius)).sorted()
        XCTAssertEqual(old.count, 4)
        for (a, b) in zip(old, old.dropFirst()) { XCTAssertGreaterThan(b - a, 2.2) }
        XCTAssertTrue(old.allSatisfy { core.contains($0) })
        XCTAssertEqual(RingLayout(count: 60, best: 58, style: .today).lines.count, 4)
        // Kleine Bilder: höchstens sechs Ringe, die Runde bleibt gleich groß.
        XCTAssertEqual(RingLayout(count: 60, best: 3, style: .list).rings.count, 6)
        XCTAssertEqual(RingLayout.inset(count: 60, style: .list), RingLayout.inset(count: 1, style: .list))
        // Jede Runde hat genau einen grünen Ring, auch wenn die Bestzeit im dichten Kern liegt.
        for count in [1, 2, 6, 8, 9, 14, 60] {
            for best in 0..<count {
                let rings = RingLayout(count: count, best: best, style: .list).rings
                XCTAssertEqual(rings.filter(\.isBest).count, 1, "\(count), \(best)")
                XCTAssertEqual(rings.filter(\.isNewest).count, 1)
                XCTAssertEqual(rings.last?.isNewest, true)
            }
        }
        XCTAssertTrue(RingLayout(count: 0, best: nil, style: .today).rings.isEmpty)
        // Die Runde bleibt gleich groß, während sie ihre ersten sechs Ringe bekommt.
        XCTAssertEqual(RingLayout.inset(count: 1, style: .today), RingLayout.inset(count: 6, style: .today))
    }

    // MARK: Form der Ringe

    private func geo(_ places: [(x: Double, y: Double)]) -> [GeoPoint] {
        let east: Double = 111_195 * cos(47.99 * Double.pi / 180)
        return places.map { GeoPoint(lat: 47.99 + $0.y / 111_195, lon: 7.85 + $0.x / east) }
    }

    /// Runde, tief eingebuchtete Runde, Weg von A nach B, Stadtrunde mit Ecken, Acht, hin und zurück.
    private var shapes: [(name: String, points: [GeoPoint])] {
        let turns = (0...360).map { Double($0) * .pi / 180 }
        var eight: [(x: Double, y: Double)] = [], bay: [(x: Double, y: Double)] = []
        for a in turns {
            let wide: Double = 0.8 + 0.2 * sin(a)
            eight.append((x: 1350 * sin(a) + 250 * sin(2 * a), y: 850 * sin(2 * a) * wide))
            let off: Double = (a - Double.pi) / 0.35
            let reach: Double = 1000 - 700 * exp(-off * off)
            bay.append((x: reach * cos(a), y: 700 * sin(a)))
        }
        let corners: [(x: Double, y: Double)] = [(0, 0), (0, 1600), (1100, 1600), (1100, 2300), (2500, 2300), (2500, 1200), (3400, 1200), (3400, -500), (1700, -500), (1700, 0), (0, 0)]
        var town: [(x: Double, y: Double)] = []
        for i in 1..<corners.count {
            let a = corners[i - 1], b = corners[i]
            for k in 0..<30 {
                let f = Double(k) / 30
                town.append((x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f))
            }
        }
        town.append(corners[0])
        var out: [(x: Double, y: Double)] = []
        for i in 0...150 { out.append((x: Double(i) * 20, y: 300 * sin(Double(i) / 18))) }
        let lake = DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)
        return [(name: "See", points: lake), (name: "Bucht", points: geo(bay)), (name: "A nach B", points: geo(out)), (name: "Stadt", points: geo(town)),
                (name: "Acht", points: geo(eight)), (name: "hin und zurück", points: geo(out + Array(out.reversed().dropFirst())))]
    }

    private func distance(_ p: CGPoint, _ loop: [CGPoint]) -> CGFloat {
        var least = CGFloat.infinity
        for i in loop.indices {
            let a = loop[i], b = loop[(i + 1) % loop.count]
            let dx = b.x - a.x, dy = b.y - a.y, long = dx * dx + dy * dy
            let t = long > 0 ? min(1, max(0, ((p.x - a.x) * dx + (p.y - a.y) * dy) / long)) : 0
            least = min(least, hypot(p.x - a.x - t * dx, p.y - a.y - t * dy))
        }
        return least
    }

    /// Kein Ring berührt den nächsten oder die Strecke, keiner hat in einer Bucht eine Ecke, und alle bleiben im Bild.
    func testRingeBeruehrenSichNie() {
        let looks: [(size: CGSize, style: RingStyle)] = [(size: CGSize(width: 268, height: 214), style: .today), (size: CGSize(width: 361, height: 300), style: .saved),
                                                         (size: CGSize(width: 88, height: 80), style: .list), (size: CGSize(width: 54, height: 50), style: .mini)]
        for shape in shapes {
            for look in looks {
                for count in [6, 14] {
                    let name = "\(shape.name), \(count), \(look.size.width)"
                    let picture = RingPicture.make(shape: shape.points, size: look.size, count: count, best: count / 2, style: look.style)
                    XCTAssertEqual(picture.rings.count, min(count, look.style.single), name)
                    let frame = CGRect(origin: .zero, size: look.size).insetBy(dx: 0.4, dy: 0.4)
                    var inner: (points: [CGPoint], radius: CGFloat)?
                    let track = picture.isOpen ? picture.line + picture.line.reversed() : picture.line
                    for ring in picture.rings {
                        // Jeder dritte Punkt genügt.
                        let dots = stride(from: 0, to: ring.points.count, by: 3).map { ring.points[$0] }
                        XCTAssertTrue(ring.points.allSatisfy { frame.contains($0) }, name)
                        let near = dots.map { distance($0, track) }.min() ?? 0
                        XCTAssertGreaterThan(near, ring.radius - 0.4, name)
                        if let inner {
                            let apart = dots.map { distance($0, inner.points) }.min() ?? 0
                            XCTAssertGreaterThan(apart, ring.radius - inner.radius - 0.8, name)
                        }
                        XCTAssertLessThan(sharpestBay(ring.points), 0.6, name)
                        inner = (points: ring.points, radius: ring.radius)
                    }
                }
            }
        }
    }

    /// Größter Knick nach innen (Bogenmaß) auf rund 3 pt Weg.
    private func sharpestBay(_ ring: [CGPoint]) -> CGFloat {
        let dots = RingPicture.evenly(ring, every: 3)
        var area: CGFloat = 0
        for i in dots.indices {
            let a = dots[i], b = dots[(i + 1) % dots.count]
            area += a.x * b.y - b.x * a.y
        }
        var worst: CGFloat = 0
        for i in dots.indices {
            let a = dots[i], b = dots[(i + 1) % dots.count], c = dots[(i + 2) % dots.count]
            let ux = b.x - a.x, uy = b.y - a.y, vx = c.x - b.x, vy = c.y - b.y
            let turn = atan2(ux * vy - uy * vx, ux * vx + uy * vy)
            worst = max(worst, area > 0 ? -turn : turn)
        }
        return worst
    }

    /// 60 Läufe auf einer langen Spur: einmal gerechnet, schnell genug (hier im ungeschönten Testbau).
    func testRechenzeitDerRinge() {
        let long = DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 60_000, wobble: 0.3, seed: 3), secPerKm: 300)
        XCTAssertGreaterThan(long.count, 5000)
        let start = Date()
        let picture = RingPicture.make(shape: long, size: CGSize(width: 361, height: 300), count: 60, best: 30, style: .saved)
        let spent = Date().timeIntervalSince(start)
        print("Ringe, 60 Läufe, \(long.count) Punkte: \(Int(spent * 1000)) ms")
        XCTAssertEqual(picture.core.count, 3)
        XCTAssertEqual(picture.rings.count, 9)
        XCTAssertLessThanOrEqual(picture.line.count, 302)
        XCTAssertLessThan(spent, 3)
    }

    func testFertigesBildWirdAufgehoben() async {
        let points = DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)
        let plan = RingPlan(id: UUID().uuidString, count: 6, best: 4, style: .today), size = CGSize(width: 268, height: 214)
        XCTAssertNil(RingStore.picture(plan.key(size)))
        let made = await RingStore.load(plan.key(size), plan: plan, size: size, shape: points)
        XCTAssertEqual(RingStore.picture(plan.key(size)), made)
        XCTAssertNotEqual(plan.key(size), RingPlan(id: plan.id, count: 7, best: 4, style: .today).key(size))
        XCTAssertNotEqual(plan.key(size), RingPlan(id: plan.id, count: 6, best: 5, style: .today).key(size))
    }

    // MARK: Farben

    func testFarbenAmLetztenRing() throws {
        for shape in shapes {
            let count = shape.points.count
            let verdicts: [RouteVerdict] = (0..<count).map { i -> RouteVerdict in
                if i < count / 3 { return .slower }
                return i < count * 2 / 3 ? .even : .faster
            }
            let picture = RingPicture.make(shape: shape.points, size: CGSize(width: 361, height: 300), count: 6, best: 3, style: .saved, verdicts: verdicts)
            XCTAssertEqual(Set(picture.parts.map(\.verdict)), [.slower, .even, .faster], shape.name)
            // Nirgends eine Lücke: Jedes Stück beginnt, wo das vorige endet.
            for (a, b) in zip(picture.parts, picture.parts.dropFirst()) {
                let end = try XCTUnwrap(a.points.last), next = try XCTUnwrap(b.points.first)
                XCTAssertLessThan(hypot(end.x - next.x, end.y - next.y), 2, shape.name)
            }
            if picture.isOpen {
                // Von A nach B hat jeder Kilometer genau eine Stelle: auf dem Ring, in Laufrichtung links. Die andere Seite ist ein Strich ohne Wertung.
                XCTAssertEqual(shape.name, "A nach B")
                let front = picture.parts.filter { !$0.isBack }
                XCTAssertEqual(front.count, 3)
                XCTAssertEqual(picture.parts.count, 4)
                for part in front {
                    let q = part.points[part.points.count / 2], i = RingPicture.nearest(to: q, on: picture.line, reversed: false)
                    let a = picture.line[i - 1], b = picture.line[i + 1]
                    XCTAssertLessThan((b.x - a.x) * (q.y - a.y) - (b.y - a.y) * (q.x - a.x), 0, "links")
                }
            }
        }
        let same = Array(repeating: RouteVerdict.even, count: shapes[0].points.count)
        let quiet = RingPicture.make(shape: shapes[0].points, size: CGSize(width: 361, height: 300), count: 6, best: 3, style: .saved, verdicts: same)
        XCTAssertEqual(quiet.parts.count, 1)
        XCTAssertTrue(quiet.parts.allSatisfy(\.isLoop))
        // Die Bestzeit selbst ist ganz grün.
        XCTAssertTrue(RingPicture.make(shape: shapes[0].points, size: CGSize(width: 361, height: 300), count: 6, best: 5, style: .saved, verdicts: same).parts.isEmpty)
    }

    /// Hin und zurück auf demselben Weg: Jede Seite des Rings gehört zu dem Weg, der rechts liegt, auch andersherum gelaufen.
    func testHinUndZurueckHatZweiSeiten() throws {
        let there: [CGPoint] = (0...20).map { CGPoint(x: Double($0) * 10, y: 100) }
        let line: [CGPoint] = there + Array(there.dropLast().reversed())
        let below = RingPicture.nearest(to: CGPoint(x: 52, y: 120), on: line, reversed: false)
        let above = RingPicture.nearest(to: CGPoint(x: 52, y: 80), on: line, reversed: false)
        XCTAssertEqual(below, 5, "nach rechts gelaufen liegt unten rechts")
        XCTAssertEqual(above, 35)
        XCTAssertEqual(RingPicture.nearest(to: CGPoint(x: 52, y: 120), on: line, reversed: true), 35)
    }

    // MARK: Wörter

    func testWoerterStehenGetrennt() {
        for height in [132.0, 188, 206, 214, 226] as [CGFloat] {
            for block in [41.0, 53] as [CGFloat] {
                let y = RingWord.heights(count: 2, height: height, block: block, top: 4, bottom: height - 4)
                XCTAssertGreaterThanOrEqual(y[1] - y[0], block + 7.9)
                XCTAssertGreaterThan(y[0] - block * 0.72, -4)
                XCTAssertLessThan(y[1] + block * 0.28, height + 4)
            }
        }
        XCTAssertEqual(RingWord.heights(count: 1, height: 214, block: 41, top: 4, bottom: 210).count, 1)
    }

    func testWoerterNennenBestzeitUndLetztenLauf() throws {
        let route = HomeRoute(name: "See", sport: .run, length: 5000, shape: [])
        func run(_ meters: Double, _ moving: Double) -> Activity { Activity(start: day, sport: .run, distance: meters, moving: moving, routeID: route.id) }
        let best = run(5000, 1500), slow = run(5000, 1536), short = run(4500, 1300)
        let two = RingWord.words(best: best, last: slow, on: route)
        XCTAssertEqual(two.map(\.value), ["25:00", "+36 s"])
        XCTAssertEqual(two.map(\.isSlower), [false, true])
        XCTAssertEqual(RingWord.words(best: best, last: best, on: route).count, 1)
        XCTAssertEqual(RingWord.words(best: best, last: slow, on: route, bestOnly: true).count, 1)
        let note = try XCTUnwrap(RingWord.words(best: best, last: short, on: route).last)
        XCTAssertFalse(note.isSlower)
        XCTAssertTrue(T("routes.last.short").hasSuffix(note.value))
    }

    /// Kein Name berührt eine Linie, an zwölf Stellen rund um die Strecke, auch auf 320 pt.
    func testNamenNebenDerStrecke() throws {
        let lake = shapes[0].points
        for size in [CGSize(width: 361, height: 276), CGSize(width: 343, height: 236), CGSize(width: 288, height: 224)] {
            let place = try XCTUnwrap(RouteGlyph.projector(lake, in: size, inset: RouteRace.inset)), line = lake.map(place)
            for text in [CGSize(width: 19, height: 22), CGSize(width: 58, height: 22), CGSize(width: 90, height: 22)] {
                for k in 0..<12 {
                    let p = line[k * (line.count - 1) / 12], other = line[((k + 3) % 12) * (line.count - 1) / 12]
                    let box = RouteRace.nameBox(text, at: p, line: line, size: size, avoiding: [RouteRace.dotBox(other)])
                    XCTAssertGreaterThanOrEqual(RouteRace.gap(box, line) - 2.5, RouteRace.clearance, "\(size), \(text), \(k)")
                    XCTAssertTrue(CGRect(origin: .zero, size: size).contains(box))
                    XCTAssertFalse(box.intersects(RouteRace.dotBox(other)))
                }
            }
        }
    }

    func testAbstandInZahlUndEinheit() {
        XCTAssertEqual(Units.gapParts(-10).value, "10")
        XCTAssertEqual(Units.gapParts(-10).unit, "s")
        XCTAssertEqual(Units.gapParts(65).value, "1:05")
        XCTAssertNil(Units.gapParts(65).unit)
    }

    // MARK: Die Zeilen ergeben die Gesamtzeit

    func testSummeDerZeilenIstDieZahlOben() {
        let shape = DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), wide = DemoData.loop(center: (47.99, 7.86), meters: 7590, wobble: 0.22, seed: 1)
        for (name, other) in [("gleich lang", shape), ("anders gemessen", wide)] {
            for pace in stride(from: 300.1, through: 330, by: 3.7) {
                let mine = DemoData.timed(shape, secPerKm: 312, perKm: [1.02, 0.97, 0.99, 1.0, 1.04, 1.07, 0.98, 1.0])
                let best = DemoData.timed(other, secPerKm: pace)
                let totals = (today: (mine.last?.time ?? 0) + 0.4, best: (best.last?.time ?? 0) + 0.3)
                for unit in [1000.0, Units.meterPerMile] {
                    let rows = RouteBook.compareSplits(today: mine, best: best, every: unit, total: totals.today, bestTotal: totals.best)
                    XCTAssertEqual(rows.count, unit == 1000 ? 8 : 5)
                    let today = rows.reduce(0.0) { $0 + $1.today }, before = rows.reduce(0.0) { $0 + ($1.best ?? 0) }
                    XCTAssertEqual(today, totals.today.rounded(), name)
                    XCTAssertEqual(before, totals.best.rounded(), name)
                    let gaps = today - before
                    XCTAssertEqual(gaps, RouteMath.shownGap(totals.today, totals.best), name)
                    XCTAssertTrue(rows.allSatisfy { $0.today == $0.today.rounded() && $0.best == $0.best?.rounded() }, "ganze Sekunden")
                }
            }
        }
        // Verschieden gemessen: Der Unterschied steckt nicht im letzten, kurzen Stück.
        let one = DemoData.timed(shape, secPerKm: 310), two = DemoData.timed(wide, secPerKm: 302.2)
        let ends = (today: one.last?.time ?? 0, best: two.last?.time ?? 0)
        let rows = RouteBook.compareSplits(today: one, best: two, every: 1000, total: ends.today, bestTotal: ends.best)
        XCTAssertLessThan(abs((rows.last?.today ?? 0) - (rows.last?.best ?? 0)), 4)
    }

    // MARK: Stand vor diesem Lauf

    func testRingUndVorherZaehlenNurFruehereLaeufe() throws {
        let points = DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)
        let route = HomeRoute(name: "Seerunde", sport: .run, length: 7400, shape: RouteBook.shape(of: points))
        func run(_ days: Double, _ moving: Double) -> Activity {
            Activity(start: day.addingTimeInterval(days * 86_400), sport: .run, distance: 7400, moving: moving, routeID: route.id, points: points)
        }
        // Wie im Beispiel: Der fünfte Lauf ist die Bestzeit, der sechste kam später und war schneller als der vierte.
        let runs = [run(1, 2507), run(8, 2484), run(15, 2462), run(22, 2440), run(29, 2383), run(36, 2419)]
        let best = try XCTUnwrap(NewRing.make(runs[4], on: route, activities: runs, compares: true))
        XCTAssertEqual(best.number, 5)
        XCTAssertEqual(best.rings, [false, false, false, false, true])
        XCTAssertTrue(best.isBest)
        let last = try XCTUnwrap(NewRing.make(runs[5], on: route, activities: runs, compares: true))
        XCTAssertEqual(last.number, 6)
        XCTAssertEqual(last.rings, [false, false, false, false, true, false])
        XCTAssertFalse(last.isBest)
        // Ein früherer Lauf, bevor es die Bestzeit gab: Ring 3, und ihr Ring liegt trotzdem mit im Bild.
        let third = try XCTUnwrap(NewRing.make(runs[2], on: route, activities: runs, compares: true))
        XCTAssertEqual(third.number, 3)
        XCTAssertEqual(third.rings, [false, false, true, false])
        // Der erste Lauf einer Runde ist keine „neue“ Bestzeit.
        let first = try XCTUnwrap(NewRing.make(runs[0], on: route, activities: [runs[0]], compares: true))
        XCTAssertFalse(first.isBest)
        XCTAssertEqual(first.rings, [true])
    }

    func testNurNeueLaeufeLaufenInDerListe() {
        let id = UUID()
        XCTAssertFalse(RingSeen.isNew(id, count: 3), "noch nie gesehen")
        XCTAssertFalse(RingSeen.isNew(id, count: 3))
        XCTAssertTrue(RingSeen.isNew(id, count: 4))
        XCTAssertFalse(RingSeen.isNew(id, count: 4))
        RingSeen.begin([(id: id, count: 9)])
        XCTAssertFalse(RingSeen.isNew(id, count: 4))
    }

    // MARK: Texte

    private func table(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    /// Eine Anrede je Sprache: Französisch „vous“, Portugiesisch „você“.
    func testAnredeIstEinheitlich() throws {
        for (code, words) in [("fr", "tu|te|ton|ta|tes|toi"), ("pt", "teu|tua|teus|tuas|te|permitires")] {
            let test = try NSRegularExpression(pattern: "\\b(\(words))\\b", options: .caseInsensitive)
            for (key, text) in try table(code) {
                XCTAssertEqual(test.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text)), 0, "\(code) \(key): \(text)")
            }
        }
    }

    /// „Kilometer 6“ bricht nie um, und die Begrüßung nennt Ring und Bestzeit in jeder Sprache.
    func testTexteInAllenSprachen() throws {
        for code in LanguageChoice.codes {
            let texts = try table(code)
            for key in ["split.km", "split.mi"] { XCTAssertTrue(texts[key]?.contains("\u{00A0}%d") == true, "\(code) \(key)") }
            XCTAssertEqual(texts["paywall.headline"]?.components(separatedBy: "\n").count, 2, code)
            for key in ["q.welcome.b1", "sum.before", "rec.of"] { XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code) \(key)") }
        }
    }

    func testTrennenVerliertKeinenBuchstaben() {
        for name in ["Rheinuferpromenade", "Große Seerunde über den Kirchberg und zurück", "Kirchberg-Schleife am Abend", "Donaudampfschifffahrtsweg", "Ost", ""] {
            XCTAssertEqual(Hyphens.soft(name).replacingOccurrences(of: "\u{00AD}", with: ""), name)
        }
        XCTAssertEqual(Hyphens.soft("Kirchberg-Schleife"), "Kirchberg-Schleife", "bricht schon am Strich")
    }
}
