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
        return Library.save(Recording(sport: .run, start: clock, points: pts, moving: pts.last?.time ?? 0, distance: length * measured, target: nil),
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
            Library.save(try XCTUnwrap(recorder.finish()), context: context)
        }
        try record(5000, speed: 5000 / 1500)
        try record(4520, speed: 4520 / 1395)
        try record(5000, speed: 5000 / 1480)
        XCTAssertEqual(routes.count, 1)
        XCTAssertEqual(routes[0].length, 5000, accuracy: 40)
        XCTAssertEqual(bestTime(routes[0]) ?? 0, 1480, accuracy: 6)
    }
}
