import XCTest
import SwiftData
import PhotoCore
@testable import Hausrunde

/// Runde 13: ein Ring gewählt, Monate mit den Ringen ihrer Runden, Abstand in jeder Zeile, niedrige Zeichnung.
@MainActor
final class Runde13Tests: XCTestCase {
    private var container: ModelContainer!

    override func setUp() async throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private let day = Date(timeIntervalSince1970: 1_790_000_000)
    private let lake = DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1)

    private func route(_ name: String = "Seerunde") -> HomeRoute {
        HomeRoute(name: name, sport: .run, length: 7400, shape: RouteBook.shape(of: DemoData.timed(lake, secPerKm: 310)))
    }

    /// Nur die Zahlen, ohne Spur: Dafür genügt die Länge.
    private func run(_ route: HomeRoute?, _ number: Int, _ moving: TimeInterval, meters: Double = 7400) -> Activity {
        Activity(start: day + Double(number) * 86_400, sport: .run, distance: meters, moving: moving, routeID: route?.id)
    }

    // MARK: Ein Ring gewählt

    /// Jede Stelle eines Rings führt zu seinem Lauf, auch wenn die Bestzeit unter den älteren liegt.
    func testTippenFindetDenRing() throws {
        for (count, best) in [(6, 4), (60, 3)] {
            let picture = RingPicture.make(shape: route().shape, size: CGSize(width: 276, height: 206), count: count, best: best, style: .today)
            XCTAssertEqual(picture.rings.first { $0.isBest }?.place, best)
            XCTAssertEqual(picture.rings.last?.place, count - 1)
            XCTAssertEqual(Set(picture.rings.map(\.place)).count, picture.rings.count, "kein Lauf zweimal")
            for ring in picture.rings { XCTAssertEqual(picture.run(at: ring.points[ring.points.count / 3]), ring.place) }
            let middle = CGPoint(x: picture.line.map(\.x).reduce(0, +) / CGFloat(picture.line.count), y: picture.line.map(\.y).reduce(0, +) / CGFloat(picture.line.count))
            XCTAssertNil(picture.run(at: middle), "in der Mitte liegt kein Ring")
        }
    }

    func testGewaehlterLaufErsetztZuletzt() throws {
        let home = route(), runs = [run(home, 5, 2419), run(home, 4, 2383), run(home, 3, 2463), run(home, 2, 2300, meters: 6000)], best = runs[1]
        XCTAssertEqual(Library.best(of: home, in: runs)?.id, best.id)
        XCTAssertEqual(runs.map { RouteRings.place(of: $0, in: runs) }, [3, 2, 1, 0])
        let usual = RingWord.words(best: best, last: runs[0], on: home)
        let words = RouteRings.words(usual, chosen: runs[2], best: best, on: home, width: 60, size: 18)
        XCTAssertEqual(words.map(\.value), [RouteMath.durationText(2383), "+1:20"])
        XCTAssertEqual(words.map(\.isBest), [true, false])
        XCTAssertTrue(words[1].isSlower)
        XCTAssertNotEqual(words[1].title, usual[1].title, "statt „zuletzt“ steht der Tag da")
        let own = RouteRings.words(usual, chosen: best, best: best, on: home, width: 60, size: 18)
        XCTAssertEqual(own.map(\.isBest), [true])
        // Kürzere Runde: kein Abstand, denn der wäre falsch.
        let short = RouteRings.words(usual, chosen: runs[3], best: best, on: home, width: 60, size: 18)
        XCTAssertFalse(try XCTUnwrap(short.last).value.contains("−"))
        for word in words + own + short { XCTAssertLessThanOrEqual(RouteRings.size(of: word, 18, room: 60, least: 11), 18) }
    }

    func testVoiceOverGehtVonRingZuRing() {
        let home = route(), runs = [run(home, 3, 2419), run(home, 2, 2383), run(home, 1, 2463)]
        XCTAssertEqual(RouteDetailView.next(nil, in: runs, older: true), runs[0].id)
        XCTAssertEqual(RouteDetailView.next(runs[0].id, in: runs, older: true), runs[1].id)
        XCTAssertEqual(RouteDetailView.next(runs[2].id, in: runs, older: true), runs[2].id, "am ältesten ist Schluss")
        XCTAssertEqual(RouteDetailView.next(runs[1].id, in: runs, older: false), runs[0].id)
        XCTAssertNil(RouteDetailView.next(runs[0].id, in: runs, older: false), "danach ist nichts gewählt")
        XCTAssertNil(RouteDetailView.next(nil, in: [], older: true))
        XCTAssertTrue(RouteDetailView.spoken(runs[2], best: runs[1], on: home).hasSuffix("+1:20"))
    }

    /// Jede Zeile nennt ihren Abstand; die Bestzeit selbst und eine Abkürzung haben keinen.
    func testAbstandInJederZeile() {
        let home = route(), best = run(home, 1, 2383)
        XCTAssertEqual(RouteDetailView.delta(run(home, 2, 2419), best: best, on: home), "+36 s")
        XCTAssertNil(RouteDetailView.delta(best, best: best, on: home))
        XCTAssertNil(RouteDetailView.delta(run(home, 3, 2000, meters: 6000), best: best, on: home))
        XCTAssertNil(RouteDetailView.delta(best, best: nil, on: home))
    }

    // MARK: Monate

    /// Ein Monat zeigt je Runde nur seine eigenen Läufe; grün ist er nur, wenn die Bestzeit in ihm liegt.
    func testMonatZeigtNurSeineLaeufe() {
        let home = route(), hill = route("Kirchberg")
        let old = [run(home, 1, 2300), run(home, 2, 2500), run(hill, 3, 2600)], new = [run(home, 40, 2400), run(home, 41, 2410), run(home, 42, 2420), run(hill, 43, 2500), run(hill, 44, 2550), run(nil, 45, 1800)]
        let all = RoutesView.entries([home, hill], old + new)
        let last = HistoryView.rounds(all, in: new), first = HistoryView.rounds(all, in: old)
        XCTAssertEqual(last.map(\.route.name), ["Seerunde", "Kirchberg"])
        XCTAssertEqual(last.map(\.runs.count), [3, 2])
        XCTAssertNil(last[0].best, "die Bestzeit fiel früher")
        XCTAssertEqual(last[1].best?.moving, 2500)
        XCTAssertEqual(first.map(\.runs.count), [2, 1])
        XCTAssertEqual(first[0].best?.moving, 2300)
        XCTAssertTrue(HistoryView.rounds(all, in: [new[5]]).isEmpty, "ohne Hausrunde kein Bild")
        for one in last + first {
            let plan = RingPlan(route: one.route, runs: one.runs, best: one.best, style: .period)
            let picture = RingPicture.make(shape: one.route.shape, size: CGSize(width: 84, height: 72), count: plan.count, best: plan.best, style: plan.style)
            XCTAssertEqual(picture.rings.count, one.runs.count)
            XCTAssertEqual(picture.rings.contains(where: \.isBest), one.best != nil)
            XCTAssertTrue(picture.rings.flatMap(\.points).allSatisfy { CGRect(x: 0, y: 0, width: 84, height: 72).contains($0) })
        }
    }

    // MARK: Niedrige Zeichnung

    /// Fehlerhinweis auf dem kleinen iPhone: Die Runde füllt gut die Hälfte der niedrigen Zeichnung, und jede Stelle ist zu treffen.
    func testNiedrigeZeichnungBleibtGross() throws {
        let points = RouteBook.shape(of: DemoData.timed(lake, secPerKm: 310)), index = RouteBook.splitIndex(points, every: 1000)
        for (size, least) in [(CGSize(width: 343, height: 134), 0.5), (CGSize(width: 343, height: 264), 0.6)] {
            let place = try XCTUnwrap(RouteResult.place(points, whole: [], in: size)), ys = points.map { place($0).y }
            let high = try XCTUnwrap(ys.max()) - XCTUnwrap(ys.min())
            XCTAssertGreaterThan(high / size.height, least)
            XCTAssertGreaterThanOrEqual(try XCTUnwrap(ys.min()), 29, "Platz für die Zahlen")
            let middle = try XCTUnwrap(RouteResult.middle(of: 3, index: index, line: points.map(place)))
            XCTAssertEqual(RouteResult.hit(place(points[middle]), points: points, index: index, size: size), 3)
        }
    }
}
