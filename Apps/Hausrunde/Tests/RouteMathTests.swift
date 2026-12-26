import XCTest
@testable import Hausrunde

final class RouteMathTests: XCTestCase {
    /// Gerade Spur nach Norden: `meters` lang, Punkt alle 10 m, `secPerKm` Tempo.
    private func line(from lat: Double = 47.99, lon: Double = 7.85, meters: Double, secPerKm: Double = 300, lonShift: Double = 0) -> [GeoPoint] {
        let degPerMeter = 1.0 / 111_195.0
        return stride(from: 0.0, through: meters, by: 10).map {
            GeoPoint(lat: lat + $0 * degPerMeter, lon: lon + lonShift, time: $0 / 1000 * secPerKm)
        }
    }

    func testLengthAndSplits() {
        let pts = line(meters: 3000, secPerKm: 316)
        XCTAssertEqual(RouteMath.length(pts), 3000, accuracy: 5)
        let s = RouteMath.splits(pts)
        XCTAssertEqual(s.count, 3)
        XCTAssertEqual(s[0], 316, accuracy: 2)
        XCTAssertEqual(RouteMath.paceText(seconds: 948, meters: 3000), "5:16")
    }

    func testDurationText() {
        XCTAssertEqual(RouteMath.durationText(2292), "38:12")
        XCTAssertEqual(RouteMath.durationText(3725), "1:02:05")
    }

    func testSameRouteRecognized() {
        let a = line(meters: 5000, secPerKm: 300)
        let b = line(meters: 5050, secPerKm: 320, lonShift: 0.0002) // ca. 15 m daneben
        XCTAssertTrue(RouteMatcher.isSameRoute(a, b))
    }

    func testDifferentRouteRejected() {
        let a = line(meters: 5000)
        let b = line(meters: 5000, lonShift: 0.01) // ca. 750 m daneben
        XCTAssertFalse(RouteMatcher.isSameRoute(a, b))
        XCTAssertFalse(RouteMatcher.isSameRoute(a, line(meters: 7000)))
    }

    func testLiveGap() {
        let best = line(meters: 7400, secPerKm: 310)
        let gap = Rival(best: best, total: 2294, points: line(meters: 1000)).gap(elapsed: 322)
        XCTAssertEqual(gap ?? 0, 12, accuracy: 1)
    }

    func testWeekBand() {
        let cal = WeekBand.isoCalendar
        let monday = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 18))!
        let wed = cal.date(byAdding: .day, value: 2, to: monday)!
        let band = WeekBand.make(entries: [(monday, 7.4), (wed, 11.2), (wed, 5.0)], weekOf: wed, goalKm: 30, calendar: cal)
        XCTAssertEqual(band.kmPerDay[0], 7.4, accuracy: 0.01)
        XCTAssertEqual(band.kmPerDay[2], 16.2, accuracy: 0.01)
        XCTAssertEqual(band.total, 23.6, accuracy: 0.01)
        XCTAssertEqual(band.thickness[2], 1)
    }

    /// Schutzzone: Beim Teilen fehlen je 200 m am Anfang und Ende; zu kurze Strecken werden gar nicht gezeigt.
    func testPrivacyZoneTrimsStartAndEnd() {
        let pts = line(meters: 2000)
        let trimmed = PrivacyZone.trim(pts)
        XCTAssertEqual(RouteMath.length(trimmed), 1600, accuracy: 25)
        XCTAssertGreaterThanOrEqual(pts[0].distance(to: trimmed[0]), 195)
        XCTAssertTrue(PrivacyZone.trim(line(meters: 350)).isEmpty)
    }
}
