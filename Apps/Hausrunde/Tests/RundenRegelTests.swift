import XCTest
import SwiftData
@testable import Hausrunde

/// Die Regel der Hausrunde (`RouteFit`) an Daten, die die App wirklich anlegt: Jeder Lauf geht als Aufzeichnung mit GPS-Punkten durch
/// `Library.save`, Runden und Längen entstehen dabei von selbst.
@MainActor
final class RundenRegelTests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private var clock = Date(timeIntervalSince1970: 1_798_000_000)

    override func setUp() async throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        clock = Date(timeIntervalSince1970: 1_798_000_000)
    }

    // MARK: Strecken

    /// Rundweg von 4510 m mit einem Stichweg, der Länge und Form bestimmt: 5000 m ist die ganze Runde, darunter wird abgekürzt, darüber
    /// liegt ein Umweg. Punkte alle 10 m.
    private func path(_ meters: Double) -> [(x: Double, y: Double)] {
        let spur = (meters - 4510) / 2
        var corners: [(Double, Double)] = [(0, 0), (1400, 0), (1400, 855), (700, 855)]
        if spur > 0 { corners += [(700, 855 + spur), (700, 855)] }
        corners += [(0, 855), (0, 0)]
        var out: [(x: Double, y: Double)] = [(x: 0, y: 0)]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let long = hypot(b.0 - a.0, b.1 - a.1), steps = max(1, Int((long / 10).rounded()))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.0 + (b.0 - a.0) * f, y: a.1 + (b.1 - a.1) * f))
            }
        }
        return out
    }

    private func points(_ path: [(x: Double, y: Double)], seconds: Double, noise: Double = 0) -> [GeoPoint] {
        var seed = UInt64(clock.timeIntervalSince1970)
        func jitter() -> Double {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return (Double(seed >> 33) / Double(1 << 31) * 2 - 1) * noise
        }
        return path.enumerated().map { i, p in
            GeoPoint(lat: 47.99 + (p.y + jitter()) / 111_195, lon: 7.85 + (p.x + jitter()) / (111_195 * cos(47.99 * .pi / 180)),
                     time: Double(i) / Double(path.count - 1) * seconds)
        }
    }

    /// Ein Lauf am nächsten Tag, gespeichert wie nach dem Tippen auf „Speichern“. `measured`: so viel hat das GPS gemessen (1 = genau).
    @discardableResult
    private func run(_ meters: Double, _ time: Double, measured: Double = 1, noise: Double = 0, reversed: Bool = false,
                     edit: (inout [GeoPoint]) -> Void = { _ in }) -> Activity {
        clock += 86_400
        var line = path(meters)
        if reversed { line.reverse() }
        var pts = points(line, seconds: time, noise: noise)
        edit(&pts)
        let length = noise > 0 ? meters : RouteMath.length(pts)
        return try! Library.save(Recording(sport: .run, start: clock, points: pts, moving: pts.last?.time ?? 0, distance: length * measured, target: nil),
                            context: context)
    }

    private var routes: [HomeRoute] { (try? context.fetch(FetchDescriptor<HomeRoute>(sortBy: [SortDescriptor(\.created)]))) ?? [] }
    private var all: [Activity] { (try? context.fetch(FetchDescriptor<Activity>())) ?? [] }
    private func bestTime(_ route: HomeRoute) -> Double? { Library.best(of: route, in: all)?.moving }

    private let full = 1500.0, quick = 1480.0 // 25:00 und 24:40

    // MARK: Die Falltabelle

    func testFalltabelle() throws {
        struct Case {
            let name: String
            let length: Double
            let best: Double
            var asks = false
            let runs: () -> Void
        }
        func times(_ n: Int, _ body: () -> Void) { for _ in 0..<n { body() } }
        let cases: [Case] = [
            Case(name: "1 Prüfbericht: ganze Runde, dann Abkürzung", length: 5000, best: full) { self.run(5000, 1500); self.run(4520, 1395) },
            Case(name: "2 Prüfbericht: Abkürzung dazwischen", length: 5000, best: quick) {
                self.run(5000, 1500); self.run(4800, 1440); self.run(5000, 1480)
            },
            Case(name: "3 fünfmal gleich abgekürzt", length: 5000, best: quick, asks: true) {
                self.run(5000, 1500); self.run(5000, 1480); times(5) { self.run(4800, 1440) }
            },
            Case(name: "4 zwei Abkürzungen, bevor es drei ganze Runden gibt", length: 5000, best: quick, asks: true) {
                self.run(5000, 1500); self.run(4800, 1440); self.run(4800, 1430); self.run(5000, 1480)
            },
            Case(name: "5 immer abwechselnd", length: 5000, best: quick, asks: true) {
                times(4) { self.run(5000, 1500); self.run(4800, 1440) }; self.run(5000, 1480)
            },
            Case(name: "6 erste Aufzeichnung abgekürzt", length: 5000, best: full) { self.run(4520, 1395); self.run(5000, 1500) },
            Case(name: "7 Umweg, schneller Lauf", length: 5000, best: quick) {
                self.run(5000, 1500); self.run(5000, 1480); self.run(5400, 1470)
            },
            Case(name: "8 fünf gleiche Umwege löschen die Bestzeit nicht", length: 5000, best: quick, asks: true) {
                self.run(5000, 1500); self.run(5000, 1480); times(5) { self.run(5300, 1590) }
            },
            Case(name: "9 zweiter Lauf war ein Umweg", length: 5400, best: 1620, asks: true) {
                self.run(5000, 1500); self.run(5400, 1620); self.run(5000, 1480)
            },
            Case(name: "10 Gegenrichtung zählt für die Gesamtzeit", length: 5000, best: quick) {
                self.run(5000, 1500); self.run(5000, 1480, reversed: true)
            },
            Case(name: "11 GPS streut um 3 %, ganze Runden", length: 5150, best: quick) {
                self.run(5000, 1500, measured: 1.03, noise: 3); self.run(5000, 1490, measured: 0.97, noise: 3)
                self.run(5000, 1495, noise: 3); self.run(5000, 1480, measured: 0.97, noise: 3)
            },
            Case(name: "12 GPS misst die Abkürzung 3 % zu lang", length: 5000, best: full) {
                self.run(5000, 1500, noise: 3); self.run(5000, 1510, noise: 3); self.run(4800, 1440, measured: 1.03, noise: 3)
            },
            Case(name: "13 kurz vor dem Ende abgebrochen", length: 5000, best: full) {
                self.run(5000, 1500); self.run(5000, 1510); self.run(5000, 1450) { $0.removeLast(13) }
            },
            Case(name: "14 Pause an derselben Stelle", length: 5000, best: quick) {
                self.run(5000, 1500)
                self.run(5000, 1480) { pts in var again = pts[200]; again.gap = true; pts.insert(again, at: 201) }
            },
            Case(name: "15 in der Pause 300 m ohne Aufzeichnung weitergegangen", length: 5000, best: full) {
                self.run(5000, 1500); self.run(5000, 1510)
                self.run(5000, 1440) { pts in pts.removeSubrange(200..<230); pts[200].gap = true }
            },
            Case(name: "16 drei verschiedene Umwege: keine Frage", length: 5000, best: quick) {
                self.run(5000, 1500); self.run(5000, 1480); self.run(5480, 1650); self.run(5180, 1560); self.run(4800, 1440)
            },
        ]
        for one in cases {
            try setUpEmpty()
            one.runs()
            XCTAssertEqual(routes.count, 1, one.name)
            let route = try XCTUnwrap(routes.first, one.name)
            XCTAssertEqual(route.length, one.length, accuracy: 15, one.name)
            XCTAssertEqual(bestTime(route) ?? 0, one.best, accuracy: 0.5, one.name)
            XCTAssertEqual(route.offer != nil, one.asks, one.name)
            XCTAssertEqual(all.filter { $0.routeID == route.id }.count, all.count, "\(one.name): kein Lauf verloren")
        }
    }

    private func setUpEmpty() throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// Abbruch nach 3 km: keine Hausrunde, und an einer bestehenden ändert er nichts.
    func testAbbruchGehoertNichtZurRunde() {
        run(5000, 1500)
        run(5000, 900) { $0.removeLast(200) }
        XCTAssertTrue(routes.isEmpty)
        run(5000, 1480)
        XCTAssertEqual(routes.count, 1)
        XCTAssertEqual(bestTime(routes[0]) ?? 0, 1480, accuracy: 0.5)
        XCTAssertEqual(all.filter { $0.routeID == nil }.count, 1)
    }

    // MARK: Die Frage

    func testJaTrenntDieRundenUndBehaeltBeideBestzeiten() throws {
        run(5000, 1500); run(5000, 1480)
        run(4800, 1440); run(4800, 1430)
        XCTAssertNil(routes[0].offer, "zweimal ist noch keine neue Runde")
        run(4800, 1450)
        let old = try XCTUnwrap(routes.first)
        XCTAssertEqual(old.offer ?? 0, 4800, accuracy: 15)
        XCTAssertEqual(Library.offered(old, in: all).count, 3)
        Library.answerOffer(old, isNewRoute: true, context: context)
        XCTAssertEqual(routes.count, 2)
        let new = try XCTUnwrap(routes.first { $0.id != old.id })
        XCTAssertEqual(bestTime(old) ?? 0, 1480, accuracy: 0.5)
        XCTAssertEqual(old.length, 5000, accuracy: 15)
        XCTAssertEqual(new.length, 4800, accuracy: 15)
        XCTAssertEqual(bestTime(new) ?? 0, 1430, accuracy: 0.5)
        // Ab jetzt geht jeder Lauf zu seiner Runde, auch wenn er auf der anderen gestartet wurde.
        XCTAssertEqual(run(4800, 1445).routeID, new.id)
        XCTAssertEqual(run(5000, 1470).routeID, old.id)
        XCTAssertEqual(Library.match(points: points(path(4800), seconds: 1400), distance: 4800, sport: .run, preferred: old.id, routes: routes)?.route.id, new.id)
        XCTAssertNil(old.offer)
        XCTAssertNil(new.offer)
    }

    func testNeinFragtNichtNochEinmal() {
        run(5000, 1500); run(5000, 1480)
        for _ in 0..<3 { run(4800, 1440) }
        Library.answerOffer(routes[0], isNewRoute: false, context: context)
        for _ in 0..<5 { run(4800, 1435) }
        XCTAssertEqual(routes.count, 1)
        XCTAssertNil(routes[0].offer)
        XCTAssertEqual(bestTime(routes[0]) ?? 0, 1480, accuracy: 0.5)
        // Eine andere Strecke ist eine neue Frage.
        for _ in 0..<3 { run(5300, 1600) }
        XCTAssertEqual(routes[0].offer ?? 0, 5300, accuracy: 15)
    }

    // MARK: Ältere Fassungen, Anzeige

    /// So lagen die Daten in der letzten Fassung: Länge und Linie der zweiten, abgekürzten Einheit, keine Angabe zur Referenz.
    func testAlteDatenWerdenBerichtigt() async throws {
        let short = points(path(4520), seconds: 1395), whole = points(path(5000), seconds: 1500)
        let route = HomeRoute(name: "Ost", sport: .run, length: 4520, shape: RouteBook.shape(of: short))
        context.insert(route)
        for (i, pts) in [whole, short, points(path(5000), seconds: 1480)].enumerated() {
            context.insert(Activity(start: clock + Double(i) * 86_400, sport: .run, distance: RouteMath.length(pts), moving: pts.last?.time ?? 0,
                                    routeID: route.id, points: pts))
        }
        try context.save()
        XCTAssertEqual(bestTime(route) ?? 0, 1395, accuracy: 0.5, "das war der Fehler")
        await Library.upgrade(context: context)
        XCTAssertEqual(route.length, 5000, accuracy: 15)
        XCTAssertEqual(bestTime(route) ?? 0, 1480, accuracy: 0.5)
        XCTAssertEqual(all.filter { $0.routeID == route.id }.count, 3)
        // Ein zweiter Start ändert nichts mehr.
        run(4520, 1390)
        await Library.upgrade(context: context)
        XCTAssertEqual(route.length, 5000, accuracy: 15)
        XCTAssertEqual(bestTime(route) ?? 0, 1480, accuracy: 0.5)
    }

    func testAnzeigeNenntDenGrund() throws {
        run(5000, 1500); run(5000, 1480)
        let route = try XCTUnwrap(routes.first)
        func last(_ activity: Activity) -> String { Library.lastText(activity, best: Library.best(of: route, in: all), on: route) }
        XCTAssertEqual(last(run(5000, 1490)), T("routes.last", "+10 s"))
        XCTAssertEqual(last(run(4800, 1440)), T("routes.last.short"))
        XCTAssertEqual(last(run(5400, 1620)), T("routes.last.long"))
        XCTAssertEqual(Library.fit(run(5000, 1520, reversed: true), on: route), .whole)
        XCTAssertTrue(Library.spoken(route, in: all).contains("24:40"))
    }

    /// Andersherum gelaufen heißt „Kilometer 2“ ein anderes Wegstück; hinter einer Abkürzung auch.
    func testKilometerWerdenNurAufDemselbenWegVerglichen() {
        let best = points(path(5000), seconds: 1500)
        XCTAssertTrue(RouteMatcher.isReversed(points(path(5000).reversed(), seconds: 1500), best))
        XCTAssertFalse(RouteMatcher.isReversed(points(path(5000), seconds: 1480, noise: 3), best))
        XCTAssertGreaterThanOrEqual(RouteBook.sharedSplits(today: points(path(5000), seconds: 1480), best: best, every: 1000), 4)
        // Der Stichweg liegt zwischen km 2 und 4: Danach ist die Abkürzung 480 m voraus.
        XCTAssertLessThanOrEqual(RouteBook.sharedSplits(today: points(path(4520), seconds: 1390), best: best, every: 1000), 3)
        XCTAssertGreaterThanOrEqual(RouteBook.sharedSplits(today: points(path(4520), seconds: 1390), best: best, every: 1000), 2)
    }

    /// Einmal der ganze Weg: GPS-Orte in den Aufzeichner, beenden, speichern.
    func testVomAufzeichnerBisZurBestzeit() throws {
        func record(_ meters: Double, speed: Double) throws {
            clock += 86_400
            var now = clock
            let recorder = Recorder()
            recorder.forcedAccess = .ready
            recorder.now = { now }
            XCTAssertTrue(recorder.start(sport: .run, target: nil, candidates: []))
            var last: (x: Double, y: Double)?
            for p in path(meters) {
                if let last { now += hypot(p.x - last.x, p.y - last.y) / speed }
                last = p
                recorder.handle([Recorder.Fix(lat: 47.99 + p.y / 111_195, lon: 7.85 + p.x / (111_195 * cos(47.99 * .pi / 180)), alt: nil,
                                              accuracy: 5, speed: speed, time: now)])
            }
            try Library.save(XCTUnwrap(recorder.finish()), context: context)
        }
        try record(5000, speed: 5000 / 1500)
        try record(4520, speed: 4520 / 1395)
        try record(5000, speed: 5000 / 1480)
        XCTAssertEqual(routes.count, 1)
        XCTAssertEqual(routes[0].length, 5000, accuracy: 40)
        XCTAssertEqual(bestTime(routes[0]) ?? 0, 1480, accuracy: 6)
    }

    // MARK: Runde 6: Fehlender Weg ist keine ganze Runde

    /// Beliebige Strecke mit Punkten alle 5 m; `seconds` je Kilometer 300.
    private func along(_ corners: [(Double, Double)]) -> [(x: Double, y: Double)] {
        var out: [(x: Double, y: Double)] = [(x: corners[0].0, y: corners[0].1)]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let steps = max(1, Int((hypot(b.0 - a.0, b.1 - a.1) / 5).rounded()))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.0 + (b.0 - a.0) * f, y: a.1 + (b.1 - a.1) * f))
            }
        }
        return out
    }

    @discardableResult
    private func runAlong(_ corners: [(Double, Double)], pace: Double = 300, drift: Double = 0, seed: UInt64 = 1, edit: (inout [GeoPoint]) -> Void = { _ in }) -> Activity {
        clock += 86_400
        var line = along(corners)
        if drift > 0 {
            // Langsam wandernder GPS-Fehler, wie ihn ein iPhone zeigt, nicht je Punkt neu gewürfelt.
            var state = seed &* 2_862_933_555_777_941_757 &+ 3_037_000_493
            func normal() -> Double {
                func unit() -> Double {
                    state ^= state << 13; state ^= state >> 7; state ^= state << 17
                    return Double(state >> 11) / Double(1 << 53)
                }
                let size = (-2.0 * log(max(unit(), 1e-12))).squareRoot(), turn = 2.0 * Double.pi * unit()
                return size * cos(turn)
            }
            let keep: Double = exp(-0.05)
            let fresh: Double = drift * (1 - keep * keep).squareRoot()
            var ex = normal() * drift, ey = normal() * drift
            for i in line.indices {
                ex = ex * keep + normal() * fresh
                ey = ey * keep + normal() * fresh
                line[i] = (x: line[i].x + ex, y: line[i].y + ey)
            }
        }
        var length = 0.0
        for i in line.indices.dropFirst() { length += hypot(line[i].x - line[i - 1].x, line[i].y - line[i - 1].y) }
        var pts = points(line, seconds: length / 1000 * pace)
        edit(&pts)
        return try! Library.save(Recording(sport: .run, start: clock, points: pts, moving: pts.last?.time ?? 0, distance: RouteMath.length(pts), target: nil), context: context)
    }

    private let block = [(0.0, 0.0), (1400, 0), (1400, 1100), (0, 1100), (0, 0)]

    /// Pause gedrückt, 100 m weitergegangen, „Weiter“: 30 s zu schnell, das ist keine Bestzeit. In der Pause gestanden zählt weiter ganz.
    func testPauseMitHundertMeternIstKuerzer() throws {
        for (corners, name) in [(block, "5 km"), ([(0.0, 0.0), (900, 0), (900, 600), (0, 600), (0, 0)], "3 km")] {
            try setUpEmpty()
            let first = runAlong(corners)
            runAlong(corners)
            let walked = runAlong(corners) { pts in
                let skipped = pts[220].time - pts[200].time
                pts.removeSubrange(201..<220)
                pts[201].gap = true
                for i in pts.indices where i > 200 { pts[i].time -= skipped }
            }
            let route = try XCTUnwrap(routes.first, name)
            XCTAssertEqual(walked.routeID, route.id, name)
            XCTAssertLessThan(walked.moving, first.moving - 25, name)
            XCTAssertEqual(Library.fit(walked, on: route), .shorter, name)
            XCTAssertEqual(bestTime(route) ?? 0, first.moving, accuracy: 0.5, name)
            // Drei Pausen im Stehen: Das GPS springt um einige Meter, der Weg fehlt nicht.
            let stood = runAlong(corners, pace: 295) { pts in
                for i in [100, 250, 400] {
                    pts[i].gap = true
                    pts[i].lat += 9 / 111_195
                }
            }
            XCTAssertEqual(Library.fit(stood, on: route), .whole, name)
            XCTAssertEqual(bestTime(route) ?? 0, stood.moving, accuracy: 0.5, name)
        }
    }

    /// Hin und zurück auf derselben Straße, 40 m vor der Wende umgedreht: Der Weg liegt überall auf der Referenz, nur ihr Ende fehlt.
    func testZuFruehUmgedrehtIstKuerzer() throws {
        for half in [750.0, 1500] {
            try setUpEmpty()
            let first = runAlong([(0, 0), (half, 0), (0, 0)])
            runAlong([(0, 0), (half, 0), (0, 0)])
            let early = runAlong([(0, 0), (half - 40, 0), (0, 0)])
            let route = try XCTUnwrap(routes.first)
            XCTAssertEqual(early.routeID, route.id)
            XCTAssertEqual(Library.fit(early, on: route), .shorter, "\(half)")
            XCTAssertEqual(bestTime(route) ?? 0, first.moving, accuracy: 0.5)
        }
    }

    func testDreiAbgeschnitteneEckenSindKuerzer() throws {
        let first = runAlong(block)
        runAlong(block)
        let cut = runAlong([(0, 0), (1330, 0), (1400, 70), (1400, 1030), (1330, 1100), (70, 1100), (0, 1030), (0, 0)])
        let route = try XCTUnwrap(routes.first)
        XCTAssertEqual(cut.routeID, route.id)
        XCTAssertEqual(Library.fit(cut, on: route), .shorter)
        XCTAssertEqual(bestTime(route) ?? 0, first.moving, accuracy: 0.5)
    }

    /// 19 statt 20 Bahnrunden sind 5 % weniger und liegen überall auf der Bahn. Gezählt wird, wie oft es am Start vorbeiging.
    func testEineBahnrundeZuWenigIstKuerzer() throws {
        func track(_ laps: Int) -> [(Double, Double)] {
            let radius = 63.66
            return (0...(laps * 40)).map { (k: Int) -> (Double, Double) in
                let angle = Double(k) * Double.pi / 20
                return (radius * cos(angle), radius * sin(angle))
            }
        }
        let first = runAlong(track(20))
        runAlong(track(20))
        let fewer = runAlong(track(19)), honest = runAlong(track(20), pace: 290)
        let route = try XCTUnwrap(routes.first)
        XCTAssertEqual(fewer.routeID, route.id)
        XCTAssertLessThan(fewer.moving, first.moving - 100)
        XCTAssertEqual(Library.fit(fewer, on: route), .shorter)
        XCTAssertEqual(Library.fit(honest, on: route), .whole)
        XCTAssertEqual(bestTime(route) ?? 0, honest.moving, accuracy: 0.5)
    }

    /// Gegenprobe: Bei normaler GPS-Streuung (4 m, langsam wandernd) bleibt jede ehrliche Runde ganz, auf vier Formen.
    func testEhrlicheRundenBleibenGanz() throws {
        let shapes: [[(Double, Double)]] = [
            block, [(0, 0), (1500, 0), (0, 0)], [(0, 0), (450, 0), (450, 300), (0, 300), (0, 0)],
            [(0, 0), (800, 0), (800, 600), (0, 600), (0, 0), (-600, 0), (-600, -500), (0, -500), (0, 0)]
        ]
        for (nr, corners) in shapes.enumerated() {
            try setUpEmpty()
            for seed in 1...12 { runAlong(corners, drift: 4, seed: UInt64(seed * 7919 + nr)) }
            XCTAssertEqual(routes.count, 1, "Form \(nr)")
            let route = try XCTUnwrap(routes.first)
            XCTAssertEqual(all.filter { $0.routeID == route.id && Library.fit($0, on: route) == .whole }.count, 12, "Form \(nr)")
        }
    }

    /// Gespeicherte Läufe aus der vorigen Fassung werden neu gemessen, die falsche Bestzeit verschwindet, nichts geht verloren.
    func testGespeicherteLaeufeWerdenNeuGemessen() async throws {
        let first = runAlong(block)
        runAlong(block)
        let walked = runAlong(block) { pts in
            pts.removeSubrange(201..<220)
            pts[201].gap = true
        }
        let route = try XCTUnwrap(routes.first)
        // So stand es in der Fassung davor.
        walked.fitRaw = RouteFit.whole.rawValue
        walked.moving = first.moving - 30
        route.rule = 1
        route.name = "Runde 1 · 4,5 km"
        try context.save()
        XCTAssertEqual(bestTime(route), first.moving - 30, "das war der Fehler")
        await Library.upgrade(context: context)
        XCTAssertEqual(route.rule, HomeRoute.currentRule)
        XCTAssertEqual(Library.fit(walked, on: route), .shorter)
        XCTAssertEqual(bestTime(route) ?? 0, first.moving, accuracy: 0.5)
        XCTAssertEqual(all.count, 3)
        XCTAssertEqual(route.name, "Runde 1 · 5,0 km")
    }

    // MARK: Runde 6: Namen und Fragen

    func testNurUnveraenderteStandardnamenZiehenMit() {
        XCTAssertEqual(Library.nameFollowing(5000, old: "Runde 1 · 4,5 km"), "Runde 1 · 5,0 km")
        XCTAssertEqual(Library.nameFollowing(5000, old: "Loop 12 · 2.8 mi"), "Loop 12 · 3.1 mi")
        XCTAssertEqual(Library.nameFollowing(10_400, old: "Pętla 2 · 9,9 km"), "Pętla 2 · 10,4 km")
        for own in ["Seerunde", "Seerunde · 4,5 km", "Runde am See · 4,5 km", "Runde 1", "Runde 1 · lang", ""] {
            XCTAssertEqual(Library.nameFollowing(5000, old: own), own)
        }
    }

    /// Von den drei gefragten Läufen bleibt nur einer: Die Frage verschwindet wirklich, eine spätere kann wieder kommen.
    func testFrageEndetMitDenGeloeschtenLaeufen() throws {
        run(5000, 1500); run(5000, 1480)
        let odd = (0..<3).map { _ in run(4800, 1440) }
        let route = try XCTUnwrap(routes.first)
        XCTAssertNotNil(route.offer)
        Library.delete(odd[0], context: context)
        XCTAssertNotNil(route.offer, "zwei sind noch da")
        Library.delete(odd[1], context: context)
        XCTAssertNil(route.offer)
        XCTAssertEqual(all.count, 3)
        run(4800, 1435); run(4800, 1430)
        XCTAssertNotNil(route.offer, "dieselbe Strecke darf wieder gefragt werden, beantwortet war sie nie")
    }

    // MARK: Runde 6: Der äußerste Ring

    func testAeussersterRingZeigtDenLetztenLauf() throws {
        run(5000, 1500); run(5000, 1480)
        // Auf dem dritten Kilometer 40 s verloren, auf dem vierten 15 s gewonnen.
        let last = run(5000, 1480) { pts in
            for i in pts.indices {
                let km = Double(i) * 10 / 1000
                let third = min(max(km - 2, 0), 1), fourth = min(max(km - 3, 0), 1)
                pts[i].time += 40 * third - 15 * fourth
            }
        }
        let route = try XCTUnwrap(routes.first), best = try XCTUnwrap(Library.best(of: route, in: all))
        XCTAssertNotEqual(best.id, last.id)
        let ring = LastRing.make(route: route, last: last, best: best, compares: true)
        XCTAssertEqual(ring.verdicts.count, route.shape.count)
        XCTAssertEqual(ring.note, T("routes.last", "+25 s"))
        func verdict(_ meters: Double) -> RouteVerdict { ring.verdicts[Int(meters / 25)] }
        XCTAssertEqual([500, 1500, 2500, 3500, 4500].map { verdict($0) }, [.even, .even, .slower, .faster, .even])
        // Vier Stücke am Weg entlang: gleich, langsamer, schneller, gleich.
        XCTAssertEqual(zip(ring.verdicts, ring.verdicts.dropFirst()).filter { $0 != $1 }.count, 3)
        let spoken = try XCTUnwrap(TodayView.spokenRing(ring))
        // Genau diese Kilometer, kein Nachbar.
        let unit = Units.distanceUnit
        XCTAssertEqual(spoken, T("sum.slower") + ": \(unit) 3. " + T("sum.faster") + ": \(unit) 4")

        // Ohne vergleichbaren Lauf keine Farbe: gratis, Bestzeit selbst, Abkürzung, andersherum.
        XCTAssertFalse(LastRing.make(route: route, last: last, best: best, compares: false).isCompared)
        XCTAssertEqual(LastRing.make(route: route, last: best, best: best, compares: true), LastRing())
        XCTAssertEqual(LastRing.make(route: route, last: nil, best: best, compares: true), LastRing())
        let short = LastRing.make(route: route, last: run(4800, 1440), best: best, compares: true)
        XCTAssertFalse(short.isCompared)
        XCTAssertEqual(short.note, T("routes.last.short"))
        let back = LastRing.make(route: route, last: run(5000, 1520, reversed: true), best: best, compares: true)
        XCTAssertFalse(back.isCompared)
        XCTAssertEqual(back.note, T("routes.last", "+40 s"))
        XCTAssertNil(TodayView.spokenRing(back))
    }
}
