import XCTest
import CoreLocation
import HealthKit
import SwiftData
@testable import Hausrunde

/// Runde 8: kurze Wege in mehreren Pausen, gescheitertes Speichern, Richtung bei besonderen Formen, überlappende Streckenstücke, gelöschte
/// Einheiten, Bestzeit nach eigener Angabe, unbekannte Pausen.
@MainActor
final class Runde8Tests: XCTestCase {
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

    // MARK: Strecken

    /// Punkte alle 2 m.
    private func line(_ corners: [(Double, Double)]) -> [Spot] {
        var out: [Spot] = [(x: corners[0].0, y: corners[0].1)]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let steps = max(1, Int((hypot(b.0 - a.0, b.1 - a.1) / 2).rounded()))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.0 + (b.0 - a.0) * f, y: a.1 + (b.1 - a.1) * f))
            }
        }
        return out
    }

    private let block: [(Double, Double)] = [(0, 0), (1400, 0), (1400, 1100), (0, 1100), (0, 0)]

    private func geo(_ p: Spot, _ time: Double) -> GeoPoint {
        GeoPoint(lat: 47.99 + p.y / 111_195, lon: 7.85 + p.x / (111_195 * cos(47.99 * .pi / 180)), time: time)
    }

    /// 0,3 s je Meter (5:00 je km).
    private func track(_ line: [Spot], pace: Double = 0.3) -> [GeoPoint] {
        var time = 0.0
        var out: [GeoPoint] = []
        for (i, p) in line.enumerated() {
            if i > 0 { time += hypot(p.x - line[i - 1].x, p.y - line[i - 1].y) * pace }
            out.append(geo(p, time))
        }
        return out
    }

    /// Ein Lauf mit `count` Pausen, in jeder geht es `walk` Meter ohne Aufzeichnung weiter. `drift`: GPS-Fehler (m), nach jeder Pause neu.
    private func paused(_ line: [Spot], count: Int, walk: Double, drift: Double = 0, seed: UInt64 = 1) -> [GeoPoint] {
        var state = seed &* 2_862_933_555_777_941_757 &+ 3_037_000_493
        func normal() -> Double {
            func unit() -> Double {
                state ^= state << 13
                state ^= state >> 7
                state ^= state << 17
                return Double(state >> 11) / Double(1 << 53)
            }
            let size = (-2.0 * log(max(unit(), 1e-12))).squareRoot()
            return size * cos(2.0 * Double.pi * unit())
        }
        let keep = exp(-0.04), fresh = drift * (1 - keep * keep).squareRoot()
        let skip = Int((walk / 2).rounded()), piece = line.count / (count + 1)
        var out: [GeoPoint] = []
        var time = 0.0
        for part in 0...count {
            let from = part == 0 ? 0 : part * piece + skip
            let to = part == count ? line.count - 1 : (part + 1) * piece
            var ex = normal() * drift, ey = normal() * drift
            for i in from...to {
                if i > from { time += 0.6 }
                var point = geo((x: line[i].x + ex, y: line[i].y + ey), time)
                if part > 0, i == from { point.gap = true }
                // Wie der Aufzeichner: ein Punkt erst nach 3 m.
                if point.gap == true || out.last.map({ $0.distance(to: point) >= 3 }) ?? true { out.append(point) }
                ex = ex * keep + normal() * fresh
                ey = ey * keep + normal() * fresh
            }
        }
        return out
    }

    private func recording(_ points: [GeoPoint], day number: Int) -> Recording {
        Recording(sport: .run, start: day + Double(number) * 86_400, points: points, moving: points.last?.time ?? 0,
                  distance: RouteMath.length(points), target: nil)
    }

    @discardableResult
    private func save(_ points: [GeoPoint], day number: Int) throws -> Activity {
        try Library.save(recording(points, day: number), context: context)
    }

    private func fit(_ points: [GeoPoint], _ reference: [GeoPoint]) -> RouteFit {
        RouteFit.of(points: points, distance: RouteMath.length(points), shape: RouteBook.shape(of: reference), length: RouteMath.length(reference))
    }

    // MARK: U1: Kurze Wege in mehreren Pausen

    func testKurzeWegeInMehrerenPausenSindKuerzer() throws {
        let ring = line(block)
        let first = try save(track(ring), day: 1)
        try save(track(ring, pace: 0.302), day: 2)
        let route = try XCTUnwrap(routes.first)
        for (number, one) in [(4, 18.0), (6, 18), (4, 24), (8, 12), (3, 18)].enumerated() {
            let name = "\(one.0) Pausen zu \(one.1) m"
            let run = try save(paused(ring, count: one.0, walk: one.1), day: 3 + number)
            XCTAssertEqual(run.routeID, route.id, name)
            XCTAssertLessThan(run.moving, first.moving - 14, name)
            XCTAssertEqual(Library.fit(run, on: route), .shorter, name)
            XCTAssertEqual(Library.best(of: route, in: all)?.id, first.id, name)
        }
    }

    /// Dasselbe mit GPS-Fehler: Wer steht, behält seine Runde; wer weitergeht, bekommt keine Bestzeit.
    func testPausenMitStreuungWerdenGetrennt() {
        let ring = line(block), reference = paused(ring, count: 0, walk: 0, drift: 4, seed: 99)
        var stood = 0, walked = 0
        for seed in 1...20 {
            if fit(paused(ring, count: 5, walk: 0, drift: 4, seed: UInt64(seed * 7919)), reference) == .whole { stood += 1 }
            if fit(paused(ring, count: 6, walk: 18, drift: 4, seed: UInt64(seed * 104_729)), reference) == .whole { walked += 1 }
        }
        XCTAssertGreaterThanOrEqual(stood, 19)
        XCTAssertLessThanOrEqual(walked, 1)
    }

    /// Um die Ecke gegangen: Es zählt der Weg, nicht die Luftlinie. Zurück gegangen fehlt nichts.
    func testWegUmDieEckeUndZurueck() {
        var points = track(line(block))
        // 20 m vor der ersten Ecke bis 20 m dahinter.
        points[710].gap = true
        points.removeSubrange(691..<710)
        XCTAssertEqual(Skipped(points).way, 40, accuracy: 2)
        var back = track(line(block))
        back[600].gap = true
        for i in 600..<650 { back[i].lon -= 25 / (111_195 * cos(47.99 * .pi / 180)) }
        XCTAssertEqual(Skipped(back).way, -23, accuracy: 1)
        XCTAssertEqual(Skipped(back).single, 0)
    }

    /// Wer es immer so macht, auch auf der Referenz, vergleicht Gleiches mit Gleichem.
    func testGleicheGewohnheitZaehltNichtDoppelt() {
        let habit = paused(line(block), count: 5, walk: 18)
        XCTAssertEqual(fit(habit, habit), .whole)
        XCTAssertNil(RouteShortfall.of(points: habit, shape: RouteBook.shape(of: habit)))
        // Die Lücke ist in der gespeicherten Linie so groß, wie sie war.
        XCTAssertEqual(Skipped(RouteBook.shape(of: habit)).way, Skipped(habit).way, accuracy: 3)
    }

    /// Was zu wenig ist, um die Runde abzuerkennen, steht neben der Zeit.
    func testKleinesFehlendesStueckStehtDabei() throws {
        let ring = line(block), whole = track(ring), shape = RouteBook.shape(of: track(ring))
        let two = paused(ring, count: 2, walk: 18)
        XCTAssertEqual(fit(two, whole), .whole)
        guard case .pauses(let meters) = try XCTUnwrap(RouteShortfall.of(points: two, shape: shape)) else { return XCTFail("aus Pausen") }
        XCTAssertEqual(meters, 36, accuracy: 3)
        XCTAssertTrue(RouteShortfall.pauses(meters).text.contains("40\u{00A0}m"))
        XCTAssertNil(RouteShortfall.of(points: whole, shape: shape))
        XCTAssertNil(RouteShortfall.of(points: paused(ring, count: 5, walk: 0), shape: shape))
    }

    /// Fassung 3 hatte solche Läufe als ganz gespeichert: Nach der Umstellung ist die falsche Bestzeit weg.
    func testFalscheBestzeitAusFassungDreiVerschwindet() async throws {
        let ring = line(block)
        let first = try save(track(ring), day: 1)
        try save(track(ring, pace: 0.302), day: 2)
        let walked = try save(paused(ring, count: 6, walk: 18), day: 3)
        let route = try XCTUnwrap(routes.first)
        walked.fitRaw = RouteFit.whole.rawValue
        route.rule = 3
        XCTAssertEqual(Library.best(of: route, in: all)?.id, walked.id, "das war der Fehler")
        await Library.upgrade(context: context)
        XCTAssertEqual(route.rule, HomeRoute.currentRule)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, first.id)
        XCTAssertEqual(all.count, 3)
    }

    // MARK: R9: Zu früh umgedreht

    func testZuFruehUmgedrehtStehtDabei() throws {
        let full = track(line([(0, 0), (2500, 0), (0, 0)])), early = track(line([(0, 0), (2460, 0), (0, 0)]))
        let shape = RouteBook.shape(of: full)
        XCTAssertEqual(fit(early, full), .whole, "diese Grenze bleibt")
        guard case .turn(let meters) = try XCTUnwrap(RouteShortfall.of(points: early, shape: shape)) else { return XCTFail("vor der Wende") }
        XCTAssertEqual(meters, 40, accuracy: 14)
        XCTAssertNil(RouteShortfall.of(points: full, shape: shape))
        XCTAssertNil(RouteShortfall.beforeTurn(track(line(block)), RouteBook.shape(of: track(line(block)))), "ein Rundweg hat keine Wende")
    }

    // MARK: U2: Speichern

    private struct Full: Error {}

    func testGescheitertesSpeichernVerliertUndVerdoppeltNichts() throws {
        let rec = recording(track(line(block)), day: 1)
        RunDraft.save(rec)
        XCTAssertThrowsError(try Library.save(rec, context: context) { _ in throw Full() })
        XCTAssertThrowsError(try Library.save(rec, context: context) { _ in }, "gemeldet, aber nicht im Speicher")
        XCTAssertNotNil(RunDraft.load(), "die Sicherung bleibt")
        let kept = try Library.save(rec, context: context)
        XCTAssertEqual(try Library.save(rec, context: context).id, kept.id)
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(try ModelContext(container).fetchCount(FetchDescriptor<Activity>()), 1)
        XCTAssertEqual(Library.stored(rec, context: context)?.id, kept.id, "eine liegengebliebene Sicherung wird nicht noch einmal angeboten")
        XCTAssertNil(Library.stored(recording(rec.points, day: 2), context: context))
    }

    /// Eine beschädigte Sicherung wird beiseitegelegt, statt vom nächsten Start überschrieben zu werden. „Alle Einheiten löschen“ nimmt sie mit.
    func testBeschaedigteSicherungLiegtBeiseite() throws {
        defer { RunDraft.removeDamaged() }
        // Wartet, bis ein noch ausstehendes Löschen aus einem früheren Test durch ist.
        RunDraft.removeDamaged()
        let broken = Data("kaputt".utf8)
        try broken.write(to: RunDraft.url)
        XCTAssertNil(RunDraft.load())
        RunDraft.save(recording(track(line(block)), day: 1))
        XCTAssertNotNil(RunDraft.load())
        RunDraft.clear()
        XCTAssertNil(RunDraft.load())
        XCTAssertEqual(try Data(contentsOf: RunDraft.damagedURL), broken)
        XCTAssertTrue(Library.deleteAll(context: context))
        XCTAssertFalse(FileManager.default.fileExists(atPath: RunDraft.damagedURL.path))
    }

    func testVerwerfenNachGescheitertemSpeichern() throws {
        let first = try save(track(line(block)), day: 1)
        let rec = recording(track(line(block), pace: 0.29), day: 2)
        XCTAssertThrowsError(try Library.save(rec, context: context) { _ in throw Full() })
        Library.withdraw(rec, context: context)
        XCTAssertEqual(all.map(\.id), [first.id])
        XCTAssertTrue(routes.isEmpty)
        XCTAssertNil(first.routeID)
        // Ohne wartende Einheit passiert nichts.
        Library.withdraw(rec, context: context)
        XCTAssertEqual(all.count, 1)
    }

    // MARK: U3: Der Grund

    func testJedeWertungNenntIhrenGrund() {
        XCTAssertNil(RouteFit.whole.why(distance: 4500, usual: 5000))
        let shorter = RouteFit.shorter.why(distance: 6900, usual: 7400), longer = RouteFit.longer.why(distance: 7900, usual: 7400)
        let other = RouteFit.other.why(distance: 7400, usual: 7400)
        let reasons = [shorter, longer, other].compactMap { $0 }
        XCTAssertEqual(Set(reasons).count, 3)
        XCTAssertEqual(shorter, T("sum.not.shorter", Units.distance(500), Units.distanceUnit))
        // „0,0 km kürzer“ sagt nichts, und eine längere Strecke heißt nie kürzer. „Andere Strecke“ heißt nur eine andere Strecke.
        for distance in [7350.0, 7600] {
            XCTAssertEqual(RouteFit.shorter.why(distance: distance, usual: 7400), T("sum.not.shorter.bit"))
        }
        for distance in [7450.0, 7300] {
            XCTAssertEqual(RouteFit.longer.why(distance: distance, usual: 7400), T("sum.not.longer.bit"))
        }
        XCTAssertEqual(other, T("sum.not.other"))
        XCTAssertTrue((reasons + [T("sum.not.shorter.bit"), T("sum.not.longer.bit")]).allSatisfy { !$0.hasPrefix("sum.") })
    }

    // MARK: U4: Richtung

    func testRichtungNachDerReihenfolge() throws {
        let one: [(Double, Double)] = [(0, 0), (800, 0), (800, 600), (0, 600), (0, 0)]
        let two: [(Double, Double)] = [(0, 0), (-600, 0), (-600, -500), (0, -500), (0, 0)]
        let normal: [(Double, Double)] = one + Array(two.dropFirst()), other: [(Double, Double)] = two + Array(one.dropFirst())
        let eight = track(line(normal)), swapped = track(line(other), pace: 0.31)
        XCTAssertEqual(RouteMatcher.direction(eight, eight), .same)
        XCTAssertEqual(RouteMatcher.direction(track(Array(line(normal).reversed())), eight), .reversed)
        XCTAssertNil(RouteMatcher.direction(swapped, eight), "weder noch")
        XCTAssertFalse(RouteMatcher.isReversed(swapped, eight))
        let street = track(line([(0, 0), (1500, 0), (0, 0)]))
        XCTAssertEqual(RouteMatcher.direction(street, street), .same)

        // Dieselbe Acht, Schleifen vertauscht: Die Zeit zählt, Farben gibt es keine.
        let best = try save(eight, day: 1)
        try save(track(line(normal), pace: 0.32), day: 2)
        let last = try save(swapped, day: 3)
        let route = try XCTUnwrap(routes.first)
        XCTAssertEqual(Library.fit(last, on: route), .whole)
        XCTAssertFalse(LastRing.make(route: route, last: last, best: best, compares: true).isCompared)
    }

    /// Langer gemeinsamer Hin- und Rückweg, erst dahinter eine Schleife.
    func testGegenrichtungMitLangemStiel() {
        for stem in [400.0, 900, 1400] {
            let far = stem + 600
            let corners: [(Double, Double)] = [(0, 0), (stem, 0), (stem, 500), (far, 500), (far, -500), (stem, -500), (stem, 0), (0, 0)]
            let shape = RouteBook.shape(of: track(line(corners))), back = track(Array(line(corners).reversed())), ahead = track(line(corners))
            for meters in [stem + 150, stem + 800, 2 * stem + 2500] {
                XCTAssertTrue(RouteMatcher.startsReversed(Array(back.prefix(Int(meters / 2))), shape), "Stiel \(stem), \(meters) m")
                XCTAssertFalse(RouteMatcher.startsReversed(Array(ahead.prefix(Int(meters / 2))), shape), "Stiel \(stem), \(meters) m")
            }
        }
    }

    // MARK: U5: Überlappende Streckenstücke

    private func places(_ points: [GeoPoint], shift: Double = 0) -> [CLLocation] {
        points.enumerated().map { i, p in
            let side = i % 2 == 0 ? shift : -shift, late = shift == 0 ? 0.0 : 0.2
            let at = day.addingTimeInterval(p.time + late)
            return CLLocation(coordinate: CLLocationCoordinate2D(latitude: p.lat + side / 111_195, longitude: p.lon), altitude: 200, horizontalAccuracy: 5,
                              verticalAccuracy: 5, timestamp: at)
        }
    }

    func testUeberlappendeStueckeZaehlenEinmal() {
        let points = track(line(block))
        func length(_ pieces: [[CLLocation]]) -> Double { RouteMath.length(HealthLink.points(from: HealthLink.joined(pieces), start: day)) }
        let whole = places(points), other = places(points, shift: 3)
        XCTAssertGreaterThan(RouteMath.length(HealthLink.points(from: whole + other, start: day)), 7000, "das war der Fehler")
        XCTAssertEqual(length([Array(other.prefix(900)), whole]), 5000, accuracy: 10)
        // Nacheinander: Beide zählen, in jeder Reihenfolge.
        let first = Array(whole[..<1000]), second = Array(whole[1000...])
        XCTAssertEqual(HealthLink.joined([second, first]).count, whole.count)
        // Teilweise überlappend: Vom kürzeren bleibt, was allein liegt.
        XCTAssertEqual(length([Array(whole[..<1600]), Array(whole[1500...])]), 5000, accuracy: 10)
        XCTAssertTrue(HealthLink.joined([[], []]).isEmpty)
    }

    // MARK: U6: Gelöscht, während Health arbeitet

    func testGeloeschteEinheitWirdNichtMehrAngefasst() throws {
        let one = try save(track(line(block)), day: 1), two = try save(track(line(block)), day: 2)
        let entry = try XCTUnwrap(HealthLink.Entry(one)), other = try XCTUnwrap(HealthLink.Entry(two))
        XCTAssertEqual(entry.points.count, one.points.count)
        Library.delete(one, context: context)
        XCTAssertFalse(HealthLink.remember(UUID(), for: entry.id, context: context))
        let workout = UUID()
        XCTAssertTrue(HealthLink.remember(workout, for: other.id, context: context))
        XCTAssertEqual(two.healthID, workout)
        XCTAssertNil(HealthLink.Entry(two), "nicht noch einmal schreiben")
        Library.deleteAll(context: context)
        XCTAssertFalse(HealthLink.remember(UUID(), for: other.id, context: context))
        XCTAssertNil(HealthLink.living(other.id, context: context))
    }

    // MARK: U7: Bestzeit nach eigener Angabe

    func testAbstandUnterwegsGegenAngegebeneBestzeit() throws {
        let ring = line(block)
        try save(track(ring), day: 1)
        try save(track(ring, pace: 0.302), day: 2)
        // 150 m ausgelassen (Meter 1000 bis 1150), 45 s früher an jedem Ort danach.
        let cut = Array(ring[...500]) + Array(ring[575...])
        var points = track(cut)
        for i in 501..<points.count { points[i].time -= 45 }
        points[501].gap = true
        let odd = try save(points, day: 3)
        let route = try XCTUnwrap(routes.first)
        XCTAssertNil(try XCTUnwrap(Library.target(for: route, activities: all)).bestIsClaimed)
        Library.setOwnWhole(odd, true, context: context)
        let target = try XCTUnwrap(Library.target(for: route, activities: all))
        XCTAssertEqual(target.bestIsClaimed, true)
        XCTAssertTrue(Library.isClaimed(odd, on: route))

        let mine = track(ring), recorder = Recorder()
        func at(_ meters: Int) { recorder.showDemo(target: target, sofar: Array(mine[...(meters / 2)])) }
        at(800)
        XCTAssertEqual(try XCTUnwrap(recorder.gap), 0, accuracy: 2)
        for meters in [2000, 3600, 4980] {
            at(meters)
            XCTAssertEqual(try XCTUnwrap(recorder.gap), 45, accuracy: 2, "\(meters) m")
        }
        at(2000)
        XCTAssertEqual(recorder.bestDistance, 2150, accuracy: 10)
        XCTAssertTrue(TodayView.ringText(.run, runs: 3, hasBest: true, claimed: true).contains(T("today.rings.own")))
        XCTAssertFalse(TodayView.ringText(.run, runs: 3, hasBest: true).contains(T("today.rings.own")))
        // Wo die Bestzeit nicht war, steht kein Abstand.
        XCTAssertNil(RouteMatcher.gapByPlace(elapsed: 100, meters: 500, at: geo((x: 500, y: 200), 0), best: target.best))
    }

    // MARK: U8: Unbekannte Pause

    func testUnbekanntePauseWirdGenannt() throws {
        let points = track(line(block)), end = points.last?.time ?? 0
        let read = HealthLink.track(locations: places(points), events: [], start: day, end: day + end, duration: end - 120)
        XCTAssertEqual(read.unknown, 120, accuracy: 0.01)
        XCTAssertEqual(read.moving, end, accuracy: 0.01)
        let known = HealthLink.track(locations: places(points), events: [], start: day, end: day + end, duration: end)
        XCTAssertEqual(known.unknown, 0)
        let run = try save(points, day: 1)
        XCTAssertNil(run.unknownPause)
        Library.replaceTrack(of: run, points: read.points, moving: read.moving, unknown: read.unknown, read: points.count, context: context)
        XCTAssertEqual(run.unknownPause ?? 0, 120, accuracy: 0.01)
        Library.replaceTrack(of: run, points: known.points, moving: known.moving, read: points.count, context: context)
        XCTAssertNil(run.unknownPause)
        XCTAssertEqual(Units.pause(120), "2 min")
        XCTAssertEqual(Units.pause(40), "40 s")
    }
}
