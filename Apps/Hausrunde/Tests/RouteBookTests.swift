import XCTest
@testable import Hausrunde

final class RouteBookTests: XCTestCase {
    private func line(meters: Double, secPerKm: Double = 300, lonShift: Double = 0) -> [GeoPoint] {
        let degPerMeter = 1.0 / 111_195.0
        return stride(from: 0.0, through: meters, by: 10).map {
            GeoPoint(lat: 47.99 + $0 * degPerMeter, lon: 7.85 + lonShift, time: $0 / 1000 * secPerKm)
        }
    }

    func testClassifyExistingRoute() {
        let shape = RouteBook.shape(of: line(meters: 5000))
        let id = UUID()
        let match = RouteBook.classify(points: line(meters: 5020, secPerKm: 290), sport: .run,
                                       routes: [.init(id: id, sport: .run, shape: shape)], loose: [])
        XCTAssertEqual(match, .route(id))
    }

    func testClassifyNewRouteFromLooseTrack() {
        let partner = UUID()
        let match = RouteBook.classify(points: line(meters: 5000), sport: .run, routes: [],
                                       loose: [.init(id: partner, sport: .run, points: line(meters: 4980, lonShift: 0.0001))])
        XCTAssertEqual(match, .newRoute(partner: partner))
    }

    func testClassifyIgnoresOtherSport() {
        let match = RouteBook.classify(points: line(meters: 5000), sport: .ride, routes: [],
                                       loose: [.init(id: UUID(), sport: .run, points: line(meters: 5000))])
        XCTAssertEqual(match, RouteMatch.none)
    }

    func testBestEffort() {
        // 3 km mit 300 s/km, dann 2 km mit 240 s/km: schnellster Kilometer 240 s.
        var pts = line(meters: 3000, secPerKm: 300)
        let degPerMeter = 1.0 / 111_195.0
        for m in stride(from: 10.0, through: 2000, by: 10) {
            pts.append(GeoPoint(lat: 47.99 + (3000 + m) * degPerMeter, lon: 7.85, time: 900 + m / 1000 * 240))
        }
        XCTAssertEqual(RouteBook.bestEffort(pts, meters: 1000) ?? 0, 240, accuracy: 3)
        XCTAssertEqual(RouteBook.bestEffort(pts, meters: 5000) ?? 0, 1380, accuracy: 5)
        XCTAssertNil(RouteBook.bestEffort(pts, meters: 10_000))
    }

    func testLiveMatchOnPrefix() {
        let shape = RouteBook.shape(of: line(meters: 7000))
        XCTAssertTrue(RouteBook.liveMatch(sofar: line(meters: 800), shape: shape))
        XCTAssertFalse(RouteBook.liveMatch(sofar: line(meters: 800, lonShift: 0.01), shape: shape))
        XCTAssertFalse(RouteBook.liveMatch(sofar: line(meters: 200), shape: shape))
    }

    func testAscentIgnoresNoise() {
        let alts: [Double] = [100, 101, 100, 102, 105, 104, 110, 108, 112]
        let pts = alts.enumerated().map { GeoPoint(lat: 47.99, lon: 7.85, time: Double($0.offset), altitude: $0.element) }
        XCTAssertEqual(RouteBook.ascent(pts), 10, accuracy: 0.1)
    }

    func testDistanceAtTime() {
        let pts = line(meters: 2000, secPerKm: 300)
        XCTAssertEqual(RouteBook.distance(at: 300, in: pts), 1000, accuracy: 5)
    }

    func testCompareSplitsIncludesRest() {
        let today = line(meters: 2400, secPerKm: 310)
        let best = line(meters: 2400, secPerKm: 300)
        let rows = RouteBook.compareSplits(today: today, best: best, every: 1000)
        XCTAssertEqual(rows.count, 3)
        XCTAssertEqual(rows[0].today, 310, accuracy: 2)
        XCTAssertEqual(rows[0].best ?? 0, 300, accuracy: 2)
        XCTAssertEqual(RouteBook.restMeters(today, every: 1000), 400, accuracy: 5)
    }

    func testGapFormatting() {
        XCTAssertEqual(Units.gap(12), "+12 s")
        XCTAssertEqual(Units.gap(-8), "−8 s")
        XCTAssertEqual(Units.gap(65), "+1:05")
    }
}
