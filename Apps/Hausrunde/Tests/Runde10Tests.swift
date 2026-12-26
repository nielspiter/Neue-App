import XCTest
import SwiftData
import PhotoCore
@testable import Hausrunde

/// Runde 10: Wartezeit auf das GPS, fehlende Meter an Start und Ziel, unterbrochene Ringe, Liste der Runden, Zahlen an den Kilometern.
@MainActor
final class Runde10Tests: XCTestCase {
    private typealias Spot = (x: Double, y: Double)
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let day = Date(timeIntervalSince1970: 1_790_000_000)

    override func setUp() async throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        RunDraft.clear()
    }

    private var routes: [HomeRoute] { (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? [] }
    private var all: [Activity] { (try? context.fetch(FetchDescriptor<Activity>())) ?? [] }

    /// Punkte alle 3 m.
    private func line(_ corners: [Spot]) -> [Spot] {
        var out: [Spot] = [corners[0]]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let steps = max(1, Int((hypot(b.x - a.x, b.y - a.y) / 3).rounded()))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f))
            }
        }
        return out
    }

    /// 5,4 km, Start an einer Ecke.
    private var ring: [Spot] { line([(x: 0, y: 0), (x: 1500, y: 0), (x: 1500, y: 1200), (x: 0, y: 1200), (x: 0, y: 0)]) }

    /// 0,3 s je Meter (5:00 je km). `late`: Der erste Ort kommt erst nach so vielen Sekunden, die Uhr läuft schon.
    private func track(_ line: [Spot], late: Double = 0, slower: Double = 1) -> [GeoPoint] {
        let east = 111_195 * cos(47.99 * Double.pi / 180)
        var time = 0.0
        var out: [GeoPoint] = []
        for (i, p) in line.enumerated() {
            if i > 0 { time += hypot(p.x - line[i - 1].x, p.y - line[i - 1].y) * 0.3 * slower }
            if time >= late { out.append(GeoPoint(lat: 47.99 + p.y / 111_195, lon: 7.85 + p.x / east, time: time)) }
        }
        return out
    }

    @discardableResult
    private func save(_ points: [GeoPoint], day number: Int, extra: Double = 0) throws -> Activity {
        let recording = Recording(sport: .run, start: day + Double(number) * 86_400, points: points, moving: (points.last?.time ?? 0) + extra,
                                  distance: RouteMath.length(points), target: nil)
        return try Library.save(recording, context: context)
    }

    // MARK: V1, V4: Die Wartezeit auf das GPS

    private func gaps(_ today: [GeoPoint], _ best: [GeoPoint]) -> [Double] {
        let rows = RouteBook.compareSplits(today: today, best: best, every: 1000, total: today.last?.time, bestTotal: best.last?.time)
        return rows.map { $0.today - ($0.best ?? 0) }
    }

    func testWartezeitStehtImErstenKilometer() {
        let now = track(ring), late = track(ring, late: 12)
        XCTAssertEqual(late.first?.time ?? 0, 12, accuracy: 1)
        for (today, best, sign) in [(late, now, 1.0), (now, late, -1)] {
            let found = gaps(today, best)
            XCTAssertEqual(found.count, 6)
            XCTAssertEqual(found.first ?? 0, 10 * sign, accuracy: 3)
            for gap in found.dropFirst() { XCTAssertEqual(RouteVerdict.of(gap), .even, "\(found)") }
            XCTAssertEqual(found.reduce(0, +), RouteMath.shownGap(today.last?.time ?? 0, best.last?.time ?? 0))
        }
        // Beide mit derselben Wartezeit: überall gleich.
        XCTAssertTrue(gaps(late, late).allSatisfy { $0 == 0 })
    }

    /// Auch ohne vergleichbare Bestzeit (andersherum, eigene Angabe, kürzere Runde) ergeben die Kilometer die Zeit, die oben steht.
    func testKilometerErgebenImmerDieGesamtzeit() {
        let today = track(ring, late: 12), total = (today.last?.time ?? 0) + 7
        for best in [[], track(ring), track(Array(ring.prefix(1500)))] {
            let rows = RouteBook.compareSplits(today: today, best: best, every: 1000, total: total)
            XCTAssertEqual(rows.reduce(0.0) { $0 + $1.today }, total.rounded())
        }
        // Übernommenes Training, dessen Dauer kürzer ist als seine Spur: keine negative Zeile.
        let odd = RouteBook.compareSplits(today: today, best: [], every: 1000, total: 900)
        XCTAssertTrue(odd.allSatisfy { $0.today >= 0 })
    }

    // MARK: V2: Start und Ziel

    private func ends(_ run: [GeoPoint], _ reference: [GeoPoint]) -> Double? {
        guard case .ends(let meters)? = RouteShortfall.of(points: run, shape: RouteBook.shape(of: reference)) else { return nil }
        return meters
    }

    func testAnDerEckeVorDemHausBeendet() throws {
        let first = try save(track(ring), day: 1)
        try save(track(ring, slower: 1.01), day: 2)
        let early = try save(track(Array(ring.dropLast(20))), day: 3)
        let route = try XCTUnwrap(routes.first)
        // Es bleibt eine ganze Runde und eine Bestzeit, aber es steht dabei.
        XCTAssertLessThan(early.moving, first.moving)
        XCTAssertEqual(Library.fit(early, on: route), .whole)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, early.id)
        let short = try XCTUnwrap(RouteShortfall.of(points: early.points, shape: route.shape))
        guard case .ends(let meters) = short else { return XCTFail("an Start und Ziel") }
        XCTAssertEqual(meters, 60, accuracy: 4)
        XCTAssertTrue(short.text.contains("60\u{00A0}m"))
    }

    func testFehlendeMeterAnStartUndZiel() throws {
        let street = line([(x: 0, y: 0), (x: 2500, y: 0), (x: 0, y: 0)]), across = line([(x: 0, y: 0), (x: 1500, y: 0), (x: 1500, y: 1200), (x: 2800, y: 1200)])
        for (name, way) in [("Rundweg", ring), ("hin und zurück", street), ("A nach B", across)] {
            let whole = track(way)
            XCTAssertNil(RouteShortfall.of(points: whole, shape: RouteBook.shape(of: whole)), name)
            XCTAssertEqual(try XCTUnwrap(ends(track(Array(way.dropLast(20))), whole), name), 60, accuracy: 5, name)
            XCTAssertEqual(try XCTUnwrap(ends(track(Array(way.dropFirst(20))), whole), name), 60, accuracy: 5, name)
            XCTAssertEqual(try XCTUnwrap(ends(track(Array(way.dropFirst(10).dropLast(10))), whole), name), 60, accuracy: 5, name)
            // Unter 30 m sagt Lapio nichts: So genau ist das GPS nicht.
            XCTAssertNil(ends(track(Array(way.dropLast(7))), whole), name)
            // Das erste GPS kam nach 15 s, gelaufen wurde alles: Diese Zeit zählt ja mit.
            XCTAssertNil(ends(track(way, late: 15), whole), name)
        }
        // Andersherum gelaufen und vor dem Ziel aufgehört.
        XCTAssertEqual(try XCTUnwrap(ends(track(Array(ring.reversed().dropLast(20))), track(ring))), 60, accuracy: 5)
    }

    /// Woanders auf dem Ring gestartet und dort aufgehört: Es fehlt nichts, auch wenn der Weg an der Haustür abbiegt.
    func testVersetzterStartAufDemRing() {
        let whole = track(ring)
        XCTAssertNil(ends(track(Array(ring[20...]) + Array(ring[1...20])), whole))
        XCTAssertNil(ends(track(Array(ring[(ring.count - 21)...]) + Array(ring[1...(ring.count - 21)])), whole))
    }

    /// Der Hinweis ändert die Wertung nicht: Ehrliche Läufe mit wanderndem GPS-Fehler bleiben ganz und fast immer ohne Hinweis.
    func testEhrlicheLaeufeBleibenGanzUndOhneHinweis() {
        var state: UInt64 = 88_172_645_463_325_252
        func unit() -> Double {
            state ^= state << 13
            state ^= state >> 7
            state ^= state << 17
            return Double(state >> 11) / Double(1 << 53)
        }
        func drifted(_ points: [GeoPoint]) -> [GeoPoint] {
            let waves = (0..<12).map { _ in (long: 40 + 160 * unit(), from: 2 * Double.pi * unit()) }
            // Streuung 4 m je Achse.
            func off(_ range: Range<Int>, _ time: Double) -> Double {
                var sum = 0.0
                for i in range { sum += sin(2 * Double.pi * time / waves[i].long + waves[i].from) }
                return sum * 4 * 0.5774
            }
            let east = 111_195 * cos(47.99 * Double.pi / 180)
            var out = points
            for i in out.indices {
                out[i].lat += off(0..<6, points[i].time) / 111_195
                out[i].lon += off(6..<12, points[i].time) / east
            }
            return out
        }
        let clean = track(ring)
        var whole = 0, hinted = 0
        for _ in 0..<20 {
            let reference = drifted(clean), run = drifted(clean)
            if RouteFit.of(points: run, distance: RouteMath.length(run), shape: RouteBook.shape(of: reference), length: RouteMath.length(reference)) == .whole { whole += 1 }
            if ends(run, reference) != nil { hinted += 1 }
        }
        XCTAssertEqual(whole, 20)
        XCTAssertLessThanOrEqual(hinted, 1)
    }

    // MARK: V5: Reiter gewechselt, während gerechnet wird

    private final class Seen { var pictures: [RingPicture] = [] }

    func testRingeErscheinenNachEinerUnterbrechung() async {
        let points = track(ring), plan = RingPlan(id: UUID().uuidString, count: 6, best: 4, style: .today), size = CGSize(width: 268, height: 214), key = plan.key(size)
        let seen = Seen()
        let first = Task { await RingStore.deliver(key, plan: plan, size: size, isEmpty: true, shape: { points }, show: { seen.pictures.append($0) }) }
        first.cancel()
        await first.value
        XCTAssertTrue(seen.pictures.allSatisfy(\.rings.isEmpty), "unterbrochen: höchstens die Strecke")
        XCTAssertNotNil(RingStore.picture(key), "gerechnet und aufgehoben")
        // Zurück auf dem Reiter: Die Strecke steht noch da, jetzt kommen die Ringe.
        await RingStore.deliver(key, plan: plan, size: size, isEmpty: false, shape: { points }, show: { seen.pictures.append($0) })
        XCTAssertEqual(seen.pictures.last?.rings.count, 6)
    }

    // MARK: V6: Liste der Runden

    func testListeRechnetJedeRundeRichtig() {
        let names = ["Ost", "West", "Nord"]
        let routes = names.map { HomeRoute(name: $0, sport: $0 == "Nord" ? .ride : .run, length: 5000, shape: []) }
        var runs: [Activity] = []
        for (i, route) in routes.enumerated() {
            for k in 0...(i + 1) {
                runs.append(Activity(start: day + Double(k * 10 + i), sport: route.sport, distance: 5000, moving: 1500 - Double(k % 2) * 60, routeID: route.id))
            }
        }
        runs.append(Activity(start: day, sport: .run, distance: 3000, moving: 900))
        let entries = RoutesView.entries(routes, runs)
        XCTAssertEqual(entries.map(\.route.name), ["Nord", "West", "Ost"], "die häufigste zuerst")
        for entry in entries {
            XCTAssertEqual(entry.runs.map(\.id), Library.runs(of: entry.route, in: runs).map(\.id))
            XCTAssertEqual(entry.best?.moving, 1440)
        }
        XCTAssertEqual(RoutesView.entries(routes, runs, filter: "ride").map(\.route.name), ["Nord"])
        XCTAssertEqual(RoutesView.entries(routes, []).map(\.runs.count), [0, 0, 0])
    }

    /// 20 Runden, 1.000 Einheiten: ein Durchgang, nicht einer je Zeile.
    func testListeMitVielenEinheitenIstSchnell() {
        let routes = (0..<20).map { HomeRoute(name: "\($0)", sport: .run, length: 5000, shape: []) }
        let runs = (0..<1000).map { Activity(start: day + Double($0), sport: .run, distance: 5000, moving: 1500, routeID: routes[$0 % 20].id) }
        let start = Date()
        XCTAssertEqual(RoutesView.entries(routes, runs).reduce(0) { $0 + $1.runs.count }, 1000)
        XCTAssertLessThan(Date().timeIntervalSince(start), 1)
    }

    // MARK: Zeichnung und große Zahlen

    /// Die Zahl sitzt in der Mitte ihres Kilometers, nicht an seiner Grenze.
    func testZahlSitztInDerMitteDesKilometers() throws {
        let points = track(ring), index = RouteBook.splitIndex(points, every: 1000)
        let place = try XCTUnwrap(RouteGlyph.projector(points, in: CGSize(width: 361, height: 280), inset: RouteResult.inset)), line = points.map(place)
        for split in 0..<5 {
            let at = try XCTUnwrap(RouteResult.middle(of: split, index: index, line: line))
            XCTAssertEqual(index[at], split)
            XCTAssertEqual(RouteMath.length(Array(points[...at])), Double(split) * 1000 + 500, accuracy: 10)
        }
        XCTAssertNil(RouteResult.middle(of: 9, index: index, line: line))
    }

    /// Der Ring nach dem Speichern betont denselben Kilometer wie der Satz und die Zeichnung davor.
    func testRingBetontDenGenanntenKilometer() throws {
        try save(track(ring), day: 1)
        let best = try save(track(ring, slower: 0.99), day: 2)
        var points = track(ring)
        // Kilometer 2 verliert 8 s, Kilometer 4 verliert 30 s.
        for i in points.indices {
            let meters = Double(i) * 3
            points[i].time += 8 * min(max((meters - 1000) / 1000, 0), 1) + 30 * min(max((meters - 3000) / 1000, 0), 1)
        }
        let last = try save(points, day: 3)
        let route = try XCTUnwrap(routes.first), made = LastRing.make(route: route, last: last, best: best, compares: true)
        XCTAssertEqual(made.sections[1], .slower)
        XCTAssertEqual(made.sections[3], .slower)
        XCTAssertEqual(made.most.count, route.shape.count)
        let picture = RingPicture.make(shape: route.shape, size: CGSize(width: 361, height: 300), count: 3, best: 1, style: .saved, verdicts: made.verdicts, most: made.most)
        let strong = picture.parts.filter(\.isMost)
        XCTAssertEqual(strong.map(\.verdict), [.slower])
        XCTAssertTrue(picture.parts.contains { $0.verdict == .slower && !$0.isMost })
        let middle = try XCTUnwrap(made.most.firstIndex(of: true)), place = try XCTUnwrap(RouteMath.point(at: 3050, on: last.points))
        XCTAssertLessThan(route.shape[middle].distance(to: place), 90)
    }

    /// Zeit, Tempo und Strecke passen in jeder Länge gleich groß nebeneinander, auf jedem iPhone.
    func testWerteUnterwegsPassenNebeneinander() {
        for (page, most) in [(CGFloat(402), CGFloat(46)), (375, 40), (320, 40)] {
            for (values, least) in [(["24:03", "5:18", "4,53"], page < 350 ? CGFloat(32) : most), (["1:24:03", "12:18", "104,53"], 24)] {
                for goal in ["von 7,4 km", "van 104,5 km"] {
                    let labels = ["Tiempo", "min/km", goal], size = RecordView.sizes(values, labels: labels, width: page - 32, most: most)
                    var used: CGFloat = 0
                    for (value, label) in zip(values, labels) {
                        used += max(TextWidth.of(value, "Jost-Medium", size.value), TextWidth.of(label, "Jost-Regular", size.label))
                    }
                    XCTAssertLessThanOrEqual(used + 16, page - 32, "\(page) \(values)")
                    XCTAssertGreaterThanOrEqual(size.value, least, "\(page) \(values)")
                    XCTAssertGreaterThanOrEqual(size.label, 14)
                }
            }
        }
    }

    /// Flache Runden bekommen keine leere Fläche darüber und darunter, hohe nie mehr als den Platz.
    func testHoeheDerRundeUnterwegs() {
        XCTAssertEqual(RouteRace.height(RouteGlyph.sample, width: 361, most: 330), 269, accuracy: 25)
        XCTAssertEqual(RouteRace.height(track(line([(x: 0, y: 0), (x: 0, y: 3000)])), width: 361, most: 330), 330)
        XCTAssertEqual(RouteRace.height(track(line([(x: 0, y: 0), (x: 3000, y: 0)])), width: 361, most: 330), 170)
        XCTAssertEqual(RouteRace.height(RouteGlyph.sample, width: 288, most: 120), 120)
    }

    /// Größte Schrift: Der Abstand in der Zeile zum letzten Lauf ist rot wie sonst neben den Ringen.
    func testZuletztIstFarbig() {
        let route = HomeRoute(name: "See", sport: .run, length: 5000, shape: [])
        func run(_ moving: Double) -> Activity { Activity(start: day, sport: .run, distance: 5000, moving: moving, routeID: route.id) }
        let best = run(1500), slow = TodayView.lastLine(run(1536), best: best, on: route)
        XCTAssertEqual(String(slow.characters), T("routes.last", "+36 s"))
        XCTAssertEqual(slow.runs.count, 2)
        XCTAssertEqual(TodayView.lastLine(best, best: best, on: route).runs.count, 1)
    }
}
