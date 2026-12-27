import XCTest
import SwiftData
import PhotoCore
@testable import Hausrunde

/// Runde 12: der Abstand an jedem Punkt unterwegs, der genannte Kilometer immer an seiner Stelle, Abschnitte ohne Vergleich, Bild zum Teilen, Jahre, Namen, viele Läufe.
@MainActor
final class Runde12Tests: XCTestCase {
    private typealias Spot = (x: Double, y: Double)

    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let day = Date(timeIntervalSince1970: 1_790_000_000)
    private var live: Any?

    override func setUp() async throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        RunDraft.clear()
        live = UserDefaults.standard.object(forKey: LiveRun.defaultsKey)
        UserDefaults.standard.set(false, forKey: LiveRun.defaultsKey)
    }

    override func tearDown() async throws {
        UserDefaults.standard.set(live, forKey: LiveRun.defaultsKey)
        RunDraft.clear()
    }

    private var routes: [HomeRoute] { (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? [] }
    private var all: [Activity] { (try? context.fetch(FetchDescriptor<Activity>())) ?? [] }

    // MARK: Strecken

    /// Punkte alle 6 m.
    private func line(_ corners: [Spot]) -> [Spot] {
        var out: [Spot] = [corners[0]]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let steps = max(1, Int((hypot(b.x - a.x, b.y - a.y) / 6).rounded()))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f))
            }
        }
        return out
    }

    /// Start auf einer Geraden, an der Haustür liegt keine Ecke.
    private var ring: [Spot] { line([(x: 0, y: 0), (x: 900, y: 0), (x: 900, y: 1200), (x: -600, y: 1200), (x: -600, y: 0), (x: 0, y: 0)]) }
    private var street: [Spot] { line([(x: 0, y: 0), (x: 2400, y: 0), (x: 0, y: 0)]) }
    private var across: [Spot] { line([(x: 0, y: 0), (x: 1500, y: 0), (x: 1500, y: 1200), (x: 2700, y: 1200)]) }
    private var ways: [(name: String, line: [Spot])] { [(name: "Rundweg", line: ring), (name: "hin und zurück", line: street), (name: "A nach B", line: across)] }

    private func geo(_ p: Spot, _ time: Double) -> GeoPoint {
        GeoPoint(lat: 47.99 + p.y / 111_195, lon: 7.85 + p.x / (111_195 * cos(47.99 * Double.pi / 180)), time: time)
    }

    /// `steps` Punkte weiter vorn gestartet (negativ: davor). Auf dem Ring endet der Lauf auch dort, sonst am selben Ziel.
    private func moved(_ line: [Spot], _ steps: Int, isRing: Bool) -> [Spot] {
        guard steps != 0 else { return line }
        if isRing {
            let count = line.count - 1
            return (0...count).map { line[(($0 + steps) % count + count) % count] }
        }
        if steps > 0 { return Array(line.dropFirst(steps)) }
        let dx = line[1].x - line[0].x, dy = line[1].y - line[0].y
        var out: [Spot] = []
        for k in stride(from: -steps, to: 0, by: -1) { out.append((x: line[0].x - dx * Double(k), y: line[0].y - dy * Double(k))) }
        return out + line
    }

    /// 5:00 je km. Der erste Ort kommt nach `late` Sekunden; bis dahin läuft jemand schon, oder er steht (`stands`). `drift`: wandernder GPS-Fehler in m.
    private func track(_ line: [Spot], late: Double = 0, stands: Bool = false, drift: Double = 0, seed: Double = 1) -> [GeoPoint] {
        var out: [GeoPoint] = [], way = 0.0
        for (i, p) in line.enumerated() {
            if i > 0 { way += hypot(p.x - line[i - 1].x, p.y - line[i - 1].y) }
            let time = way * 0.3 + (stands ? late : 0)
            guard time >= late else { continue }
            let x = p.x + drift * (sin(time / 13 + seed) + sin(time / 29 + 2 * seed)), y = p.y + drift * (sin(time / 17 + 3 * seed) + sin(time / 23 + 5 * seed))
            out.append(geo((x: x, y: y), time))
        }
        return out
    }

    // MARK: X1: Der Abstand unterwegs

    private struct Seen {
        var least = Double.infinity
        var most = -Double.infinity
        var jump = 0.0
        var last: Double?
        var isUnsure = false
    }

    private func watch(_ run: [GeoPoint], _ best: [GeoPoint]) -> Seen {
        var rival = Rival(best: best, total: best.last?.time ?? 0), seen = Seen(), before: Double?
        for p in run {
            rival.advance(to: p)
            let gap = rival.gap(elapsed: p.time)
            if let gap {
                seen.least = min(seen.least, gap)
                seen.most = max(seen.most, gap)
                if let before { seen.jump = max(seen.jump, abs(gap - before)) }
            }
            before = gap
            seen.last = gap
        }
        seen.isUnsure = rival.isUnsure
        return seen
    }

    /// Wie auf dem iPhone: jeder Ort einzeln durch den Aufzeichner, mit Uhr, Auto-Pause und Erkennung. Gleich gelaufen steht vom ersten bis zum letzten Punkt 0 da,
    /// im Stehen gewartet durchgehend dieselbe Zahl, und die letzte ist das Ergebnis im Ziel.
    func testAbstandAnJedemPunktImAufzeichner() throws {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        for way in ways {
            for (a, b, stands) in [(0.0, 0.0, false), (5, 0, false), (12, 12, false), (0, 12, false), (12, 0, true)] {
                let label = "\(way.name), heute \(a) s, Bestzeit \(b) s, steht \(stands)"
                let best = track(way.line, late: b), run = track(way.line, late: a, stands: stands), wanted = stands ? a : 0
                let target = RouteTarget(id: UUID(), name: "R", sport: .run, length: RouteMath.length(best), shape: RouteBook.shape(of: best), best: best,
                                         bestTime: best.last?.time ?? 0)
                let recorder = Recorder()
                var clock = start
                recorder.forcedAccess = .ready
                recorder.now = { clock }
                XCTAssertTrue(recorder.start(sport: .run, target: target, candidates: []))
                var shown = 0
                let whole = RouteMath.length(run)
                for p in run {
                    clock = start + p.time
                    recorder.handle([Recorder.Fix(lat: p.lat, lon: p.lon, alt: nil, accuracy: 5, speed: 3.3, time: clock)])
                    guard let gap = recorder.gap else { continue }
                    shown += 1
                    XCTAssertEqual(gap, wanted, accuracy: 1, "\(label), nach \(Int(recorder.distance)) m")
                    // Das Bestzeit-Ich steht um denselben Abstand weiter vorn oder hinten, bis ins Ziel. Endet der Weg dort, wartet es am Ziel: Weiter als der Rest
                    // des Wegs ist es nie voraus. Auf dem Rundweg läuft es über den Startpunkt weiter.
                    let ahead = way.name == "Rundweg" ? wanted / 0.3 : min(wanted / 0.3, whole - recorder.distance)
                    if recorder.distance > 200 { XCTAssertEqual(recorder.bestDistance - recorder.distance, ahead, accuracy: 4, "\(label), nach \(Int(recorder.distance)) m") }
                }
                XCTAssertGreaterThan(shown, run.count - 15, label)
                let last = try XCTUnwrap(recorder.gap, label), done = try XCTUnwrap(recorder.finish(), label)
                XCTAssertEqual(last, RouteMath.shownGap(done.moving, target.bestTime), accuracy: 1, label)
                recorder.discard()
            }
        }
    }

    /// 0 bis 15 s ohne GPS heute, bei der Bestzeit oder beiden, drei Formen: nirgends mehr als 1 s daneben, auch nicht kurz nach dem Start oder vor dem Ziel.
    func testSpaetesGPSUnterwegs() throws {
        for way in ways {
            for late in stride(from: 1.0, through: 15, by: 2) {
                for (a, b) in [(late, 0.0), (0, late), (late, late)] {
                    for stands in [false, true] {
                        let label = "\(way.name), \(a) / \(b) s, steht \(stands)", seen = watch(track(way.line, late: a, stands: stands), track(way.line, late: b))
                        let wanted = stands ? a : 0
                        XCTAssertEqual(seen.least, wanted, accuracy: 1, label)
                        XCTAssertEqual(seen.most, wanted, accuracy: 1, label)
                        XCTAssertEqual(try XCTUnwrap(seen.last, label), wanted, accuracy: 0.6, label)
                    }
                }
            }
        }
    }

    /// Bis zu 80 m weiter vorn oder weiter hinten gestartet: kein Sprung, und die letzte Zahl ist das Ergebnis im Ziel.
    func testVersetzterStartUnterwegs() throws {
        for way in ways {
            let best = track(way.line), isRing = way.name == "Rundweg"
            for steps in [-13, -10, -7, -5, -3, -1, 1, 3, 5, 7, 10, 13] {
                let run = track(moved(way.line, steps, isRing: isRing)), seen = watch(run, best), label = "\(way.name), \(steps * 6) m"
                let end = RouteMath.shownGap(run.last?.time ?? 0, best.last?.time ?? 0)
                XCTAssertLessThan(seen.jump, 3, label)
                XCTAssertEqual(try XCTUnwrap(seen.last, label), end, accuracy: 3, label)
                XCTAssertLessThan(seen.most - seen.least, 4, label)
            }
        }
        // Woanders auf dem Ring und das GPS kam spät: Niemand weiß, wie viel Weg davor lag. Dann steht kein Abstand da, wie später bei Kilometer 1.
        for (steps, stands) in [(-10, true), (13, false)] {
            let seen = watch(track(moved(ring, steps, isRing: true), late: 12, stands: stands), track(ring))
            XCTAssertTrue(seen.isUnsure)
            XCTAssertNil(seen.last)
        }
    }

    /// Mit wanderndem GPS-Fehler: kein Sprung, kein Auflaufen über den Weg, am Ziel nahe am Ergebnis.
    func testGPSFehlerSpringtUnterwegsNicht() throws {
        for way in ways {
            for (a, b) in [(0.0, 0.0), (12, 0), (0, 12), (12, 12)] {
                for seed in 1...3 {
                    let run = track(way.line, late: a, drift: 4, seed: Double(seed)), best = track(way.line, late: b, drift: 4, seed: Double(seed) + 7.3)
                    let seen = watch(run, best), label = "\(way.name), \(a) / \(b) s, \(seed)"
                    XCTAssertLessThan(seen.jump, 3, label)
                    XCTAssertGreaterThan(seen.least, -8, label)
                    XCTAssertLessThan(seen.most, 8, label)
                    XCTAssertEqual(try XCTUnwrap(seen.last, label), 0, accuracy: 5, label)
                }
            }
        }
    }

    /// Andersherum gelaufen zählt der Weg; eine Pause mit ein paar Metern Ortswechsel macht keinen Sprung.
    func testAndersherumUndNachDerPause() throws {
        let back = watch(track(Array(ring.reversed())), track(ring))
        XCTAssertLessThan(back.jump, 3)
        XCTAssertEqual(try XCTUnwrap(back.last), 0, accuracy: 3)
        var paused = track(ring)
        // 36 m ohne Aufzeichnung weitergegangen, die Uhr stand: Am Ziel sind es 11 s weniger, und dorthin geht die Zahl in kleinen Schritten.
        for i in 405..<paused.count { paused[i].time -= 6 * 6 * 0.3 }
        paused.removeSubrange(400..<405)
        paused[400].gap = true
        let seen = watch(paused, track(ring))
        XCTAssertLessThan(seen.jump, 3)
        XCTAssertEqual(try XCTUnwrap(seen.last), -10.8, accuracy: 1)
        XCTAssertEqual(seen.most, 0, accuracy: 1)
    }

    // MARK: X3: Zwei Sekunden sind kein spätes GPS

    func testWenigeSekundenSindKeinSpaetesGPS() {
        for late in [2.0, 4] {
            for side in [-25.0, 25] {
                // Der erste Ort liegt 25 m daneben, danach stimmt das GPS.
                var today = track(ring, late: late), best = track(ring, late: late)
                today[0].lon += side / (111_195 * cos(47.99 * Double.pi / 180))
                best[0].lon -= side / (111_195 * cos(47.99 * Double.pi / 180))
                XCTAssertTrue(RouteBook.headStart(today: today, best: best).isSure)
                let rows = RouteBook.compareSplits(today: today, best: best, every: 1000, total: today.last?.time, bestTotal: best.last?.time)
                XCTAssertNotNil(rows[0].best)
            }
        }
        XCTAssertFalse(RouteBook.headStart(today: track(moved(ring, 13, isRing: true), late: 12), best: track(ring)).isSure)
    }

    // MARK: X2, X5: Der genannte Kilometer liegt an seiner Stelle

    private var shapes: [(name: String, points: [GeoPoint])] {
        let near: [Spot] = [(x: 0, y: 0), (x: 1500, y: 0), (x: 1500, y: 1200), (x: 0, y: 1200), (x: 0, y: 300)]
        let bend: [Spot] = [(x: 0, y: 0), (x: 2000, y: 0), (x: 2000, y: 400), (x: 0, y: 400)]
        var star: [Spot] = []
        for k in 0..<10 {
            let turn = 2 * Double.pi * Double(k) / 10, reach = k % 2 == 0 ? 1500.0 : 450
            star.append((x: cos(turn) * reach, y: sin(turn) * reach))
        }
        star.append(star[0])
        // Bucht von 900 m Tiefe und 200 m Breite.
        let bay: [Spot] = [(x: 0, y: 0), (x: 1800, y: 0), (x: 1800, y: 1400), (x: 1000, y: 1400), (x: 1000, y: 500), (x: 800, y: 500), (x: 800, y: 1400), (x: 0, y: 1400), (x: 0, y: 0)]
        let zigzag: [Spot] = [(x: 0, y: 0), (x: 900, y: 0), (x: 900, y: 700), (x: 1500, y: 700), (x: 1500, y: 100), (x: 2600, y: 100)]
        func mirrored(_ spots: [Spot]) -> [Spot] { spots.map { (x: -$0.x, y: $0.y) } }
        var out: [(name: String, points: [GeoPoint])] = []
        for (name, corners) in [("Fast-Runde", near), ("U", bend), ("Stern", star), ("Bucht", bay), ("Zickzack", zigzag)] {
            out.append((name: name + " links herum", points: RouteBook.shape(of: track(line(corners)))))
            out.append((name: name + " rechts herum", points: RouteBook.shape(of: track(line(mirrored(corners))))))
        }
        out.append((name: "A nach B", points: RouteBook.shape(of: track(across))))
        out.append((name: "hin und zurück", points: RouteBook.shape(of: track(street))))
        return out
    }

    func testGenannterKilometerLiegtAnSeinerStelle() throws {
        for shape in shapes {
            for reversed in [false, true] {
                let count = Int(RouteMath.length(shape.points) / 1000) + 1
                for km in 0..<count {
                    let marks = RouteBook.verdicts((0..<count).map { $0 == km }, along: shape.points, reversed: reversed, scale: 1, every: 1000)
                    guard marks.filter({ $0 }).count > 6 else { continue }
                    for size in [CGSize(width: 361, height: 300), CGSize(width: 288, height: 190)] {
                        let label = "\(shape.name), km \(km + 1), \(size.width), andersherum \(reversed)"
                        let picture = RingPicture.make(shape: shape.points, size: size, count: 5, best: 1, style: .saved, verdicts: marks.map { $0 ? .slower : .even }, most: marks,
                                                       reversed: reversed)
                        let strong = picture.parts.filter(\.isMost), kept = RingPicture.thinned(shape.points, most: picture.style.points)
                        XCTAssertEqual(strong.count, 1, label)
                        let part = try XCTUnwrap(strong.first, label), middle = part.points[part.points.count / 2]
                        func away(_ p: CGPoint) -> CGFloat { hypot(p.x - middle.x, p.y - middle.y) }
                        let nearest = try XCTUnwrap(picture.line.map(away).min()), own = try XCTUnwrap(kept.indices.filter { marks[kept[$0]] }.map { away(picture.line[$0]) }.min())
                        XCTAssertLessThan(own, nearest + 3, label)
                    }
                }
            }
        }
    }

    /// Die Fast-Runde trägt ihre Farben außen auf dem Ring, gleich in welche Richtung sie gelaufen wird.
    func testFastRundeHatFarbenAufDemRing() {
        for shape in shapes where shape.name.hasPrefix("Fast-Runde") || shape.name.hasPrefix("U ") {
            let picture = RingPicture.make(shape: shape.points, size: CGSize(width: 361, height: 300), count: 5, best: 1, style: .saved,
                                           verdicts: Array(repeating: .slower, count: shape.points.count))
            let front = picture.parts.filter { !$0.isBack }.reduce(0) { $0 + $1.points.count }, whole = picture.parts.reduce(0) { $0 + $1.points.count }
            XCTAssertFalse(picture.isOnLine, shape.name)
            XCTAssertGreaterThan(Double(front) / Double(whole), 0.7, shape.name)
        }
    }

    // MARK: Der Name am dicken Stück

    /// „km 6“ steht auch auf der geschlossenen Runde neben seinem Stück, bei jedem Kilometer und auf jedem iPhone.
    func testNameStehtAuchAmRundweg() throws {
        let lake = RouteBook.shape(of: DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312))
        for (count, best) in [(6, 4), (60, 58)] {
            for size in [CGSize(width: 370, height: 300), CGSize(width: 343, height: 200), CGSize(width: 288, height: 148)] {
                // Mit 60 Läufen auf dem schmalsten iPhone sind die Ringe selbst fast so hoch wie das Bild.
                if count == 60, size.height < 150 { continue }
                for km in 0..<7 {
                    let marks = RouteBook.verdicts((0..<8).map { $0 == km }, along: lake, reversed: false, scale: 1, every: 1000), label = "\(count), km \(km + 1), \(size)"
                    let picture = RingPicture.make(shape: lake, size: size, count: count, best: best, style: .saved, verdicts: marks.map { $0 ? .slower : .even }, most: marks)
                    let box = try XCTUnwrap(picture.markBox(CGSize(width: 40, height: 25)) ?? picture.markBox(RingPicture.nameSize), label)
                    XCTAssertTrue(CGRect(origin: .zero, size: size).contains(box), label)
                    XCTAssertGreaterThanOrEqual(RouteRace.gap(box, try XCTUnwrap(picture.rings.last).points), 6, label)
                }
            }
        }
    }

    // MARK: Ohne Vergleich ist nie schwarz

    func testOhneVergleichIstGrauUndStehtInDerLegende() throws {
        XCTAssertEqual(RouteVerdict.each([nil, 0, 9, -9]), [.unknown, .even, .slower, .faster])
        XCTAssertEqual(RouteVerdict.each([nil, nil]), [.even, .even], "gar kein Vergleich: eine schlichte Linie")
        let route = HomeRoute(name: "Ring", sport: .run, length: 5400, shape: RouteBook.shape(of: track(ring)))
        func run(_ points: [GeoPoint], day number: Int) -> Activity {
            Activity(start: day + Double(number) * 86_400, sport: .run, distance: RouteMath.length(points), moving: points.last?.time ?? 0, routeID: route.id, points: points)
        }
        // 78 m weiter auf dem Ring gestartet, das GPS kam nach 12 s, und auf dem dritten Kilometer 20 s verloren.
        var points = track(moved(ring, 13, isRing: true), late: 12)
        for i in points.indices { points[i].time += 20 * min(max((Double(i) * 6 - 2100) / 600, 0), 1) }
        let made = LastRing.make(route: route, last: run(points, day: 2), best: run(track(ring), day: 1), compares: true)
        XCTAssertEqual(made.sections.first, .unknown)
        XCTAssertTrue(made.hasUnknown)
        XCTAssertTrue(made.sections.contains(.slower))
        XCTAssertTrue(try XCTUnwrap(TodayView.spokenRing(made)).contains(T("sum.none") + ": \(Units.distanceUnit) 1"))
        let picture = RingPicture.make(shape: route.shape, size: CGSize(width: 361, height: 300), count: 2, best: 0, style: .saved, verdicts: made.verdicts, most: made.most)
        XCTAssertTrue(picture.parts.contains { $0.verdict == .unknown })
        let clean = LastRing.make(route: route, last: run(track(ring).map { GeoPoint(lat: $0.lat, lon: $0.lon, time: $0.time * 1.05) }, day: 3), best: run(track(ring), day: 1), compares: true)
        XCTAssertFalse(clean.hasUnknown, "dann steht auch nichts in der Legende")
    }

    // MARK: X4: Das Bild zum Teilen

    /// Nach „Nicht als Bestzeit werten“ gilt eine andere Bestzeit: Das Bild entsteht neu und zeigt den neuen Abstand.
    func testBildZumTeilenZiehtMit() throws {
        func save(_ points: [GeoPoint], _ number: Int) throws -> Activity {
            try Library.save(Recording(sport: .run, start: day + Double(number) * 86_400, points: points, moving: points.last?.time ?? 0, distance: RouteMath.length(points),
                                       target: nil), context: context)
        }
        _ = try save(track(ring).map { GeoPoint(lat: $0.lat, lon: $0.lon, time: $0.time * 1.02) }, 1)
        _ = try save(track(ring), 2)
        let early = try save(track(Array(ring.dropLast(10))), 3), last = try save(track(ring).map { GeoPoint(lat: $0.lat, lon: $0.lon, time: $0.time * 1.03) }, 4)
        let route = try XCTUnwrap(routes.first)
        func card() throws -> (facts: ShareCard.Facts, data: Data) {
            let target = try XCTUnwrap(Library.target(for: route, activities: all, without: last.id)), gap = RouteMath.shownGap(last.moving, target.bestTime)
            let gaps = RouteBook.compareSplits(today: last.points, best: target.best, every: 1000, total: last.moving, bestTotal: target.bestTime)
                .map { row in row.best.map { RouteMath.shownGap(row.today, $0) } }
            let card = ShareCard(title: route.name, date: last.start, points: last.points, moving: last.moving, distance: last.distance, sport: .run, gap: gap,
                                 index: RouteBook.splitIndex(last.points, every: 1000), gaps: gaps, most: nil)
            return (facts: ShareCard.Facts(title: route.name, moving: last.moving, gap: gap, gaps: gaps), data: try Data(contentsOf: XCTUnwrap(card.fileURL())))
        }
        XCTAssertEqual(Library.best(of: route, in: all)?.id, early.id)
        let before = try card(), same = try card()
        XCTAssertEqual(before.facts, same.facts, "ohne Änderung kein zweites Bild")
        Library.setNotBest(early, context: context)
        let after = try card()
        XCTAssertNotEqual(before.facts, after.facts)
        XCTAssertNotEqual(before.data, after.data)
    }

    // MARK: Jahre, Namen, Knöpfe, viele Läufe

    func testLaeufeNachJahren() {
        let calendar = WeekBand.isoCalendar
        func run(_ year: Int, _ month: Int, _ day: Int) -> Activity {
            Activity(start: calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 9)) ?? .now, sport: .run, distance: 5000, moving: 1500)
        }
        // Der 1. Januar 2027 gehört zur letzten Kalenderwoche von 2026, aber ins Jahr 2027.
        let years = RouteDetailView.years([run(2027, 1, 1), run(2026, 12, 31), run(2026, 3, 2), run(2024, 5, 5)])
        XCTAssertEqual(years.map(\.year), [2027, 2026, 2024])
        XCTAssertEqual(years.map(\.runs.count), [1, 2, 1])
        XCTAssertTrue(RouteDetailView.years([]).isEmpty)
    }

    /// 320 pt: Jedes Wort passt neben Ring und Zeit in eine Zeile, höchstens 2 pt kleiner.
    func testNamenAufDemSchmalenIPhone() {
        let column = max(TextWidth.of("39:43", "Jost-Light", 26), TextWidth.of("zuletzt +36 s", "Jost-Regular", 13)), room = 320 - 32 - 60 - 16 - column
        for name in ["Große Seerunde über den Kirchberg und zurück", "Rheinuferpromenade", "Kirchberg-Schleife am Abend"] {
            let size = Hyphens.size(of: name, in: room)
            XCTAssertGreaterThanOrEqual(size, 15)
            for word in name.split(separator: " ") { XCTAssertLessThanOrEqual(TextWidth.of(String(word), "Jost-Medium", size), room, String(word)) }
        }
    }

    func testAntwortenSindGleichHoch() {
        XCTAssertTrue(TodayView.answersFit(370, size: 16))
        let widest = ["offer.yes", "offer.no"].map { TextWidth.of(T($0), "Jost-Medium", 16) }.max() ?? 0
        XCTAssertFalse(TodayView.answersFit(2 * widest + 30, size: 16), "dann untereinander statt eine in zwei Zeilen")
    }

    /// 6, 14 und 60 Läufe sehen verschieden aus: Volle Zehner sind innen kräftiger.
    func testVieleLaeufeHabenKraeftigeZehner() {
        for style in [RingStyle.today, .saved] {
            XCTAssertEqual([6, 8, 14, 24, 60].map { RingLayout(count: $0, best: $0 - 1, style: style).tens }, [0, 0, 0, 1, 4])
            let layout = RingLayout(count: 60, best: 3, style: style)
            XCTAssertLessThanOrEqual(layout.tens, layout.lines.count)
            XCTAssertGreaterThanOrEqual(layout.tens, 2)
        }
    }

    func testNeueTexteInAllenSprachen() throws {
        for code in LanguageChoice.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in ["sum.none", "rec.unsure"] { XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code) \(key)") }
        }
    }
}
