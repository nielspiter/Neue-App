import XCTest
@testable import Hausrunde

/// Bestzeit, Auswertung je Kilometer, Preise und Beispieldaten.
@MainActor
final class LibraryTests: XCTestCase {
    private func track(_ meters: Double, secPerKm: Double) -> [GeoPoint] {
        stride(from: 0.0, through: meters, by: 10).map { GeoPoint(lat: 47.99 + $0 / 111_195, lon: 7.85, time: $0 / 1000 * secPerKm) }
    }

    /// N4: Eine abgekürzte Runde ist keine Bestzeit.
    func testKuerzereRundeIstKeineBestzeit() {
        let route = HomeRoute(name: "Ost", sport: .run, length: 5000, shape: track(5000, secPerKm: 300))
        let full = Activity(start: .now, sport: .run, distance: 5000, moving: 1500, routeID: route.id, points: track(5000, secPerKm: 300))
        let short = Activity(start: .now, sport: .run, distance: 4500, moving: 1395, routeID: route.id, points: track(4500, secPerKm: 310))
        XCTAssertEqual(Library.best(of: route, in: [full, short])?.id, full.id)
        XCTAssertEqual(Library.target(for: route, activities: [short, full])?.bestTime, 1500)
        let gps = Activity(start: .now, sport: .run, distance: 4930, moving: 1480, routeID: route.id)
        XCTAssertEqual(Library.best(of: route, in: [full, short, gps])?.id, gps.id, "2 % sind GPS-Ungenauigkeit")
        XCTAssertEqual(Library.best(of: route, in: [short])?.id, short.id, "nur eine kürzere: besser als keine")
    }

    func testAbschnitteFuerDieFarben() {
        let pts = track(2500, secPerKm: 300)
        let index = RouteBook.splitIndex(pts, every: 1000)
        XCTAssertEqual(index.count, pts.count)
        XCTAssertEqual(index.first, 0)
        XCTAssertEqual(index[150], 1)
        XCTAssertEqual(index.last, 2)
        XCTAssertEqual(RouteVerdict.of(-6), .faster)
        XCTAssertEqual(RouteVerdict.of(1.4), .even)
        XCTAssertEqual(RouteVerdict.of(6), .slower)
        XCTAssertEqual(RouteVerdict.of(nil), .even)
        XCTAssertEqual(RouteResult.widest([3, -9, 4, nil]), 1)
        XCTAssertNil(RouteResult.widest([nil, nil]))
    }

    func testFingerTrifftDenKilometer() throws {
        let pts = DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)
        let index = RouteBook.splitIndex(pts, every: 1000), size = CGSize(width: 361, height: 280)
        let place = try XCTUnwrap(RouteGlyph.projector(pts, in: size, inset: RouteResult.inset))
        for km in 0..<7 {
            let middle = try XCTUnwrap(pts.indices.first { index[$0] == km }) + 50
            XCTAssertEqual(RouteResult.hit(place(pts[middle]), points: pts, index: index, size: size), km)
        }
    }

    /// Geteilt wird nur, was außerhalb der Schutzzone liegt.
    func testSchutzzoneImFarbigenBild() throws {
        let pts = track(3000, secPerKm: 300)
        let shown = try XCTUnwrap(PrivacyZone.range(pts))
        XCTAssertGreaterThanOrEqual(pts[0].distance(to: pts[shown.lowerBound]), 200)
        XCTAssertGreaterThanOrEqual(pts[pts.count - 1].distance(to: pts[shown.upperBound]), 200)
    }

    func testKleingedrucktesNenntTagUndBetrag() {
        let today = Date(timeIntervalSince1970: 1_797_900_000)
        let text = PlusView.terms(price: "24,99 €", isYear: true, trialDays: 7, today: today)
        XCTAssertTrue(text.contains("24,99 €"))
        let day = Calendar.current.date(byAdding: .day, value: 7, to: today)!
        XCTAssertTrue(text.contains(day.formatted(.dateTime.day().month(.wide).year().locale(LanguageChoice.locale))))
        XCTAssertFalse(PlusView.terms(price: "3,99 €", isYear: false, trialDays: 0, today: today).contains(T("plus.try", 7)))
    }

    /// Die Beispielrunde ist mal schneller, mal langsamer als die Bestzeit (sonst zeigt die Auswertung nichts).
    func testBeispielrundeIstGemischt() {
        let shape = DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1)
        let best = DemoData.timed(shape, secPerKm: 310.3)
        let last = DemoData.timed(shape, secPerKm: 312, perKm: [1.02, 0.97, 0.99, 1.0, 1.04, 1.07, 0.98, 1.0])
        let kinds = RouteBook.compareSplits(today: last, best: best, every: 1000).map { split in RouteVerdict.of(split.best.map { split.today - $0 }) }
        XCTAssertTrue(kinds.contains(.faster))
        XCTAssertTrue(kinds.contains(.slower))
        XCTAssertTrue(kinds.contains(.even))
        XCTAssertGreaterThan(last.last?.time ?? 0, best.last?.time ?? 0)
    }
}
