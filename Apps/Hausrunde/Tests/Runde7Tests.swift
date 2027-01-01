import XCTest
import CoreLocation
import HealthKit
import SwiftData
@testable import Hausrunde

/// Runde 7: Pausen aus Apple Health, Farben in beiden Richtungen, eigene Angabe, Dateien einer gelöschten Einheit.
@MainActor
final class Runde7Tests: XCTestCase {
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let day = Date(timeIntervalSince1970: 1_798_000_000)

    override func setUp() async throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private var routes: [HomeRoute] { (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? [] }
    private var all: [Activity] { (try? context.fetch(FetchDescriptor<Activity>())) ?? [] }

    // MARK: Strecke

    /// Rundweg 1400 × 1100 m (5 km), Punkte alle 5 m.
    private var ring: [(x: Double, y: Double)] {
        let corners: [(Double, Double)] = [(0, 0), (1400, 0), (1400, 1100), (0, 1100), (0, 0)]
        var out: [(x: Double, y: Double)] = [(x: 0, y: 0)]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let steps = Int(hypot(b.0 - a.0, b.1 - a.1) / 5)
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.0 + (b.0 - a.0) * f, y: a.1 + (b.1 - a.1) * f))
            }
        }
        return out
    }

    private func geo(_ p: (x: Double, y: Double), _ time: Double) -> GeoPoint {
        GeoPoint(lat: 47.99 + p.y / 111_195, lon: 7.85 + p.x / (111_195 * cos(47.99 * .pi / 180)), time: time)
    }

    /// `secPerKm` je Kilometer dieses Laufs.
    private func track(_ secPerKm: [Double], reversed: Bool = false) -> [GeoPoint] {
        let line: [(x: Double, y: Double)] = reversed ? ring.reversed() : ring
        var time = 0.0, meters = 0.0
        return line.map { p in
            let point = geo(p, time)
            time += 5.0 / 1000 * secPerKm[min(Int(meters / 1000), secPerKm.count - 1)]
            meters += 5
            return point
        }
    }

    @discardableResult
    private func save(_ points: [GeoPoint], day number: Int) -> Activity {
        let moving = points.last?.time ?? 0
        return try! Library.save(Recording(sport: .run, start: day + Double(number) * 86_400, points: points, moving: moving,
                                      distance: RouteMath.length(points), target: nil), context: context)
    }

    // MARK: R7: Pausen aus Apple Health

    private func location(_ p: (x: Double, y: Double), _ seconds: Double) -> CLLocation {
        let g = geo(p, 0)
        return CLLocation(coordinate: CLLocationCoordinate2D(latitude: g.lat, longitude: g.lon), altitude: 200, horizontalAccuracy: 5,
                          verticalAccuracy: 5, timestamp: day + seconds)
    }

    private func event(_ type: HKWorkoutEventType, _ seconds: Double) -> HKWorkoutEvent {
        HKWorkoutEvent(type: type, dateInterval: DateInterval(start: day + seconds, duration: 0), metadata: nil)
    }

    /// Ein Training der Uhr: 5 km in 300 s/km, nach `at` Metern `stop` Sekunden Pause. `walk`: So viele Meter ging es in der Pause weiter.
    private func watch(at: Double, stop: Double, walk: Double) -> (places: [CLLocation], end: Double) {
        var places: [CLLocation] = []
        var clock = 0.0, meters = 0.0
        for p in ring {
            places.append(location(p, clock))
            let pausing = meters >= at && meters < at + max(walk, 0.001) && walk > 0
            clock += pausing ? stop / (walk / 5) : 1.5
            if walk == 0, meters == at { clock += stop }
            meters += 5
        }
        return (places: places, end: clock)
    }

    func testPauseImStehenVerschiebtKeinenKilometer() {
        let run = watch(at: 2500, stop: 120, walk: 0)
        let events = [event(.pause, 750.5), event(.resume, 870.5)]
        let read = HealthLink.track(locations: run.places, events: events, start: day, end: day + run.end, duration: run.end - 120)
        XCTAssertEqual(read.moving, run.end - 120, accuracy: 0.01)
        XCTAssertEqual(read.points.filter { $0.gap == true }.count, 1)
        let splits = RouteBook.splitsWithRest(read.points, every: 1000)
        XCTAssertEqual(splits.count, 5)
        for (i, time) in splits.enumerated() { XCTAssertEqual(time, 300, accuracy: 3, "Kilometer \(i + 1)") }
        XCTAssertEqual(splits.reduce(0, +), read.moving, accuracy: 3, "Summe der Abschnitte gleich Dauer")
        // So war es vorher: Kilometer 3 zwei Minuten zu lang.
        let raw = RouteBook.splitsWithRest(HealthLink.points(from: run.places, start: day), every: 1000)
        XCTAssertGreaterThan(raw[2], 400)
    }

    /// Pause gedrückt, 150 m weitergegangen, „Weiter“: Der Weg fehlt, das ist keine ganze Runde und keine Bestzeit.
    func testInDerPauseWeitergegangenIstKeineBestzeit() throws {
        save(track([300]), day: 1)
        let honest = save(track([299]), day: 2)
        let run = watch(at: 2500, stop: 150, walk: 150)
        let read = HealthLink.track(locations: run.places, events: [event(.pause, 750), event(.resume, 900)], start: day, end: day + run.end, duration: run.end - 150)
        XCTAssertLessThan(read.moving, honest.moving - 30)
        let walked = Activity(start: day, sport: .run, distance: 4850, moving: read.moving, source: .health, points: read.points)
        context.insert(walked)
        Library.assign(walked, context: context)
        let route = try XCTUnwrap(routes.first)
        XCTAssertEqual(walked.routeID, route.id)
        XCTAssertEqual(Library.fit(walked, on: route), .shorter)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, honest.id)
    }

    /// Von der Uhr erkannte Pausen zählen nur, wenn die Dauer sie auch abzieht. Ohne „Weiter“ gilt die Pause bis zum Ende.
    func testPausenPassenZurDauer() {
        let events = [event(.pause, 100), event(.resume, 160), event(.motionPaused, 300), event(.motionResumed, 340), event(.lap, 400)]
        func sum(_ events: [HKWorkoutEvent], _ duration: Double) -> Double {
            HealthLink.pauses(events, start: day, end: day + 1000, duration: duration).reduce(0) { $0 + $1.duration }
        }
        XCTAssertEqual(sum(events, 940), 60, accuracy: 0.01)
        XCTAssertEqual(sum(events, 900), 100, accuracy: 0.01)
        XCTAssertEqual(sum(events, 1000), 0, accuracy: 0.01)
        XCTAssertEqual(sum([event(.pause, 900)], 900), 100, accuracy: 0.01)
        XCTAssertEqual(sum([event(.resume, 50), event(.pause, 400), event(.pause, 420), event(.resume, 450)], 950), 50, accuracy: 0.01)
        XCTAssertEqual(sum([], 940), 0, accuracy: 0.01)
    }

    /// Eine App schreibt nur die kürzere Dauer: Die Zeitlücke in der Spur ist die Pause. Gibt es auch die nicht, zählt die Zeit mit.
    func testDauerOhneEreignisse() {
        let gap = watch(at: 2500, stop: 120, walk: 0)
        let read = HealthLink.track(locations: gap.places, events: [], start: day, end: day + gap.end, duration: gap.end - 120)
        XCTAssertEqual(read.moving, gap.end - 120, accuracy: 0.01)
        XCTAssertEqual(read.points.last?.time ?? 0, read.moving, accuracy: 3)
        XCTAssertEqual(read.points.filter { $0.gap == true }.count, 1)
        let walked = watch(at: 2500, stop: 120, walk: 150)
        let unknown = HealthLink.track(locations: walked.places, events: [], start: day, end: day + walked.end, duration: walked.end - 120)
        XCTAssertEqual(unknown.moving, walked.end, accuracy: 0.01, "keine zu schnelle Zeit aus einer Pause, die niemand kennt")
        let plain = HealthLink.track(locations: gap.places, events: [], start: day, end: day + gap.end, duration: gap.end)
        XCTAssertEqual(plain.moving, gap.end, accuracy: 0.01)
        XCTAssertTrue(plain.points.allSatisfy { $0.gap == nil })
    }

    /// Schon übernommen, ohne Pausen gelesen: Die falsche Bestzeit verschwindet. Gibt Health weniger her als gespeichert, bleibt alles.
    func testUebernommeneLaeufeWerdenNeuGelesen() throws {
        save(track([300]), day: 1)
        let honest = save(track([299]), day: 2)
        let route = try XCTUnwrap(routes.first)
        let run = watch(at: 2500, stop: 150, walk: 150)
        let raw = HealthLink.points(from: run.places, start: day)
        let old = Activity(start: day, sport: .run, distance: 4850, moving: run.end - 150, source: .health, points: raw)
        old.healthID = UUID()
        context.insert(old)
        Library.assign(old, context: context)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, old.id, "das war der Fehler")
        XCTAssertTrue(HealthLink.needsReread(old, now: day))

        let read = HealthLink.track(locations: run.places, events: [event(.pause, 750), event(.resume, 900)], start: day, end: day + run.end, duration: run.end - 150)
        let before = old.pointsData, fit = old.fitRaw
        XCTAssertFalse(Library.replaceTrack(of: old, points: [], moving: 1, read: 0, context: context))
        XCTAssertFalse(Library.replaceTrack(of: old, points: Array(read.points.prefix(300)), moving: 400, read: 300, context: context))
        XCTAssertEqual(old.pointsData, before)
        XCTAssertEqual(old.fitRaw, fit)
        XCTAssertEqual(old.moving, run.end - 150, accuracy: 0.01)
        XCTAssertTrue(HealthLink.needsReread(old, now: day), "beim nächsten Mal wieder")

        XCTAssertTrue(Library.replaceTrack(of: old, points: read.points, moving: read.moving, read: run.places.count, context: context))
        XCTAssertEqual(old.routeID, route.id)
        XCTAssertEqual(Library.fit(old, on: route), .shorter)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, honest.id)
        XCTAssertFalse(HealthLink.needsReread(old, now: day))
        XCTAssertEqual(all.count, 3)
        // Eigene Aufzeichnungen und alte Laufband-Einheiten bleiben unberührt.
        XCTAssertFalse(HealthLink.needsReread(honest, now: day))
        let indoor = Activity(start: day, sport: .run, distance: 5000, moving: 1500, source: .health)
        indoor.healthID = UUID()
        XCTAssertTrue(HealthLink.needsReread(indoor, now: day + 86_400))
        XCTAssertFalse(HealthLink.needsReread(indoor, now: day + 8 * 86_400))
    }

    // MARK: R8: Farben in beiden Richtungen

    /// 40 s auf dem ersten Kilometer des letzten Laufs verloren. Rot liegt dort, wo er seinen ersten Kilometer lief, in jeder Kombination
    /// aus Referenz, Bestzeit und letztem Lauf.
    func testFarbenLiegenAmRichtigenOrt() throws {
        for reference in [false, true] {
            for best in [false, true] {
                for last in [false, true] {
                    try setUpEmpty()
                    let name = "Referenz \(reference), Bestzeit \(best), zuletzt \(last)"
                    save(track([320], reversed: reference), day: 1)
                    save(track([319], reversed: reference), day: 2)
                    let quick = save(track([300], reversed: best), day: 3)
                    let latest = save(track([340, 300, 300, 300, 300], reversed: last), day: 4)
                    let route = try XCTUnwrap(routes.first, name)
                    XCTAssertEqual(routes.count, 1, name)
                    XCTAssertEqual(Library.best(of: route, in: all)?.id, quick.id, name)
                    let made = LastRing.make(route: route, last: latest, best: quick, compares: true)
                    XCTAssertEqual(made.isCompared, best == last, name)
                    guard best == last else { continue }
                    let shape = route.shape
                    XCTAssertEqual(made.verdicts.count, shape.count, name)
                    XCTAssertEqual(made.sections, [.slower, .even, .even, .even, .even], name)
                    // Der Ort nach 500 m des letzten Laufs ist rot, der nach 1500 m und 4500 m nicht.
                    for (meters, wanted) in [(500.0, RouteVerdict.slower), (1500, .even), (4500, .even)] {
                        let place = try XCTUnwrap(RouteMath.point(at: meters, on: latest.points))
                        let near = try XCTUnwrap(shape.indices.min { shape[$0].distance(to: place) < shape[$1].distance(to: place) })
                        XCTAssertEqual(made.verdicts[near], wanted, "\(name), \(meters) m")
                    }
                    let first = last == reference
                    XCTAssertEqual(made.verdicts[shape.count / 10], first ? .slower : .even, name)
                    XCTAssertEqual(made.verdicts[shape.count * 9 / 10], first ? .even : .slower, name)
                }
            }
        }
    }

    private func setUpEmpty() throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testUmgedrehteSpurBehaeltIhreLuecke() {
        var points = track([300])
        points[400].gap = true
        points.removeSubrange(300..<400)
        let back = RouteMath.reversed(points)
        XCTAssertEqual(RouteMath.length(back), RouteMath.length(points), accuracy: 0.01)
        XCTAssertEqual(back.filter { $0.gap == true }.count, 1)
        XCTAssertNil(back[0].gap)
        XCTAssertEqual(RouteMath.length(RouteMath.reversed(back)), RouteMath.length(points), accuracy: 0.01)
    }

    /// Unterwegs steht „Du“ an der richtigen Stelle, auch andersherum, und das ändert sich auf halber Strecke nicht.
    func testRichtungUnterwegs() {
        let shape = RouteBook.shape(of: track([300]))
        for (reversed, name) in [(false, "wie die Runde"), (true, "andersherum")] {
            let run = track([300], reversed: reversed)
            for count in [60, 200, 500, 505, 800, 1000] {
                XCTAssertEqual(RouteMatcher.startsReversed(Array(run.prefix(count)), shape), reversed, "\(name), \(count * 5) m")
            }
            XCTAssertFalse(RouteMatcher.startsReversed([], shape))
        }
    }

    // MARK: R10: Eigene Angabe

    func testEigeneAngabeGehtVorUndLaesstSichZuruecknehmen() async throws {
        save(track([300]), day: 1)
        let honest = save(track([299]), day: 2)
        let route = try XCTUnwrap(routes.first)
        // Das GPS sprang in der Pause um 35 m: gemessen „kürzer“, gelaufen ganz.
        var points = track([290])
        points[500].gap = true
        for i in 500..<520 { points[i].lat += 35 / 111_195 }
        let odd = save(points, day: 3)
        XCTAssertEqual(Library.fit(odd, on: route), .shorter)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, honest.id)

        Library.setOwnWhole(odd, true, context: context)
        XCTAssertEqual(Library.fit(odd, on: route), .whole)
        XCTAssertEqual(Library.measured(odd, on: route), .shorter)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, odd.id)
        XCTAssertEqual(Library.lastText(odd, best: odd, on: route), T("routes.last.best"))

        // Neue Fassung der Regel: Die Angabe bleibt.
        route.rule = 2
        await Library.upgrade(context: context)
        XCTAssertEqual(route.rule, HomeRoute.currentRule)
        XCTAssertEqual(Library.fit(odd, on: route), .whole)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, odd.id)

        Library.setOwnWhole(odd, false, context: context)
        XCTAssertEqual(Library.fit(odd, on: route), .shorter)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, honest.id)
        // Ohne Runde gibt es nichts anzugeben.
        Library.remove(route, context: context)
        Library.setOwnWhole(odd, true, context: context)
        XCTAssertNil(odd.ownWhole)
    }

    /// Fünf Pausen im Stehen, das GPS springt jedes Mal um 14 m: Früher summierte sich das zu fehlendem Weg.
    func testVielePausenImStehenBleibenGanz() throws {
        save(track([300]), day: 1)
        save(track([301]), day: 2)
        var points = track([298])
        for i in [150, 300, 450, 600, 750] {
            points[i].gap = true
            points[i].lat += 14 / 111_195
        }
        let run = save(points, day: 3)
        let route = try XCTUnwrap(routes.first)
        XCTAssertEqual(Library.fit(run, on: route), .whole)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, run.id)
    }

    // MARK: R11: Dateien

    func testTabelleZeigtUmlauteUndNamenAlsText() throws {
        let one = save(track([300]), day: 1)
        let route = HomeRoute(name: "=Mühle, \"kurz\"", sport: .run, length: 5000, shape: [])
        one.routeID = route.id
        let data = try Data(contentsOf: try XCTUnwrap(Export.csv([one], routes: [route], locale: Locale(identifier: "en_US"))))
        XCTAssertEqual(Array(data.prefix(3)), [0xEF, 0xBB, 0xBF], "ohne Kennung zeigt Excel „MÃ¼hle“")
        let text = try XCTUnwrap(String(data: data.dropFirst(3), encoding: .utf8))
        XCTAssertTrue(text.hasSuffix(",\"'=Mühle, \"\"kurz\"\"\"\n"), text)
        XCTAssertEqual(Export.csvCell("Seerunde"), "\"Seerunde\"")
    }

    /// Deutsches Excel trennt Spalten am Semikolon; mit Komma stand alles in einer Spalte.
    func testTabelleOeffnetSichInJederRegionInSpalten() throws {
        let one = save(track([300]), day: 1)
        let route = HomeRoute(name: "See; Wald, \"kurz\"", sport: .run, length: 5000, shape: [])
        one.routeID = route.id
        for (region, separator) in [("de_DE", ";"), ("en_US", ",")] {
            let url = try XCTUnwrap(Export.csv([one], routes: [route], locale: Locale(identifier: region)))
            let text = try XCTUnwrap(String(data: try Data(contentsOf: url).dropFirst(3), encoding: .utf8))
            let head = ["start", "sport", "distance_m", "moving_s", "ascent_m", "route"].joined(separator: separator)
            XCTAssertTrue(text.hasPrefix(head + "\n"), text)
            XCTAssertTrue(text.contains(separator + "run" + separator + String(Int(one.distance)) + separator), text)
            XCTAssertTrue(text.hasSuffix(separator + "\"See; Wald, \"\"kurz\"\"\"\n"), text)
        }
    }

    func testEinheitLoeschenNimmtIhreDateienMit() throws {
        let one = save(track([300]), day: 1), two = save(track([300]), day: 2)
        let gpx = try XCTUnwrap(Export.gpx(one)), other = try XCTUnwrap(Export.gpx(two))
        let image = Export.folder.appendingPathComponent(Export.imageName(one.start))
        let loose = FileManager.default.temporaryDirectory.appendingPathComponent(Export.gpxName(one.start))
        for file in [image, loose] { try Data("x".utf8).write(to: file) }
        Library.delete(one, context: context)
        for file in [gpx, image, loose] { XCTAssertFalse(FileManager.default.fileExists(atPath: file.path), file.lastPathComponent) }
        XCTAssertTrue(FileManager.default.fileExists(atPath: other.path), "die andere Einheit behält ihre")
        Library.delete(two, context: context)
        XCTAssertFalse(FileManager.default.fileExists(atPath: other.path))
    }

    // MARK: D1: Der neue Ring

    func testNeuerRingLiegtAussen() throws {
        save(track([310]), day: 1)
        save(track([300]), day: 2)
        let slower = save(track([340, 300, 300, 300, 300]), day: 3)
        let route = try XCTUnwrap(routes.first)
        let made = try XCTUnwrap(NewRing.make(slower, on: route, activities: all, compares: true))
        XCTAssertEqual(made.number, 3)
        XCTAssertEqual(made.rings, [false, true, false])
        XCTAssertTrue(made.last.isCompared)
        XCTAssertFalse(made.isBest)
        // Direkt nach dem Speichern kennt die Ansicht die Einheit noch nicht.
        XCTAssertEqual(NewRing.make(slower, on: route, activities: all.filter { $0.id != slower.id }, compares: true)?.rings, made.rings)
        XCTAssertFalse(try XCTUnwrap(NewRing.make(slower, on: route, activities: all, compares: false)).last.isCompared)

        let quick = save(track([290]), day: 4)
        let best = try XCTUnwrap(NewRing.make(quick, on: route, activities: all, compares: true))
        XCTAssertTrue(best.isBest)
        XCTAssertEqual(best.rings, [false, false, false, true])
        XCTAssertEqual(best.number, 4)
    }

    func testNameDesRings() {
        func name(_ route: String) -> String {
            SummaryView.ringName(NewRing(name: route, shape: [], number: 6, rings: [], last: LastRing(), isBest: false))
        }
        XCTAssertEqual(name("Seerunde"), T("sum.ring.round", 6, "Seerunde"))
        XCTAssertEqual(name("Arbeitsweg"), T("sum.ring", 6, "Arbeitsweg"))
        // „auf der Große Seerunde“ wäre falsches Deutsch.
        for other in ["Große Seerunde", "Runde am See", "Rundenweg"] { XCTAssertEqual(name(other), T("sum.ring", 6, other)) }
        XCTAssertTrue(name("Seerunde").contains("6") && name("Seerunde").contains("Seerunde"))
    }

    // MARK: D2, D4: kleines iPhone

    /// In der niedrigen Zeichnung bleibt von der Runde etwas übrig, auch mit neun Läufen und der Frage darunter.
    func testRingeAufDemKleinenIPhone() {
        XCTAssertGreaterThan(132 - 2 * RingLayout.inset(count: 9, style: .today), 45)
        XCTAssertGreaterThan(188 - 2 * RingLayout.inset(count: 60, style: .today), 80)
        XCTAssertGreaterThan(72 - 2 * RingLayout.inset(count: 60, style: .list), 18)
        XCTAssertEqual(RouteResult.lensRadius(196), 46)
        XCTAssertEqual(RouteResult.lensRadius(320), 56)
        XCTAssertFalse(RouteResult.hasRoomForLens(164), "die Lupe verdeckte die halbe Runde")
        XCTAssertTrue(RouteResult.hasRoomForLens(200))
    }

    /// Die Frage nennt den Namen nur, wenn sie nicht zur Runde gehört, die groß darüber steht.
    func testFrageIstKurz() {
        let route = HomeRoute(name: "Seerunde", sport: .run, length: 7400, shape: [])
        let short = TodayView.offerText(route, times: 3, length: 6900, named: false)
        XCTAssertFalse(short.contains("Seerunde"))
        XCTAssertTrue(short.contains("3") && short.contains(T("offer.keeps")))
        XCTAssertTrue(TodayView.offerText(route, times: 3, length: 6900, named: true).hasPrefix("Seerunde: "))
    }
}
