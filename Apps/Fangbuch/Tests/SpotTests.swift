import XCTest
import SwiftData
@testable import Fangbuch

/// Eigene Karte: Nadeln nur aus Fängen mit Ort, eine je Stelle, und der Ort lässt sich weglassen.
@MainActor
final class SpotTests: XCTestCase {
    private func entry(_ latitude: Double?, _ longitude: Double?, water: String = "", day: Int = 1) -> Catch {
        let date = Date(timeIntervalSince1970: 1_800_000_000 + Double(day) * 86_400)
        let item = Catch(analysis: .manual(species: .pike, name: "Hecht", lengthCm: 60), region: .by, lengthCm: 60, measured: true,
                         bait: .worm, water: water, released: true, photo: nil, date: date)
        item.latitude = latitude
        item.longitude = longitude
        return item
    }

    func testOnlyCatchesWithPlaceBecomePins() {
        XCTAssertTrue(CatchSpot.all([]).isEmpty)
        XCTAssertTrue(CatchSpot.all([entry(nil, nil), entry(47.9, nil), entry(nil, 11.1), entry(200, 11)]).isEmpty)
        XCTAssertEqual(CatchSpot.all([entry(47.9, 11.1), entry(nil, nil)]).map(\.count), [1])
    }

    func testOnePinPerRoundedPlaceNewestFirst() {
        let old = entry(47.99, 11.13, water: "Ammersee", day: 1)
        let new = entry(47.9901, 11.1299, day: 3)
        let other = entry(48.5, 12.0, water: "Isar", day: 2)
        let spots = CatchSpot.all([old, other, new])
        XCTAssertEqual(spots.map(\.count), [2, 1])
        XCTAssertEqual(spots.first?.water, "Ammersee", "neuester vorhandener Name")
        XCTAssertEqual(CatchSpot.items([old, other, new], at: spots[0].id).map(\.date), [new.date, old.date])
    }

    func testRegionShowsEveryPin() {
        let spots = CatchSpot.all([entry(47.0, 8.0), entry(54.0, 14.0)])
        let region = CatchSpot.region(spots)
        for spot in spots {
            XCTAssertLessThanOrEqual(abs(spot.latitude - region.center.latitude), region.span.latitudeDelta / 2)
            XCTAssertLessThanOrEqual(abs(spot.longitude - region.center.longitude), region.span.longitudeDelta / 2)
        }
        XCTAssertGreaterThan(CatchSpot.region(CatchSpot.all([entry(47, 8)])).span.latitudeDelta, 0.05)
    }

    func testRemovedPlaceRemovesThePinAndKeepsTheCatch() {
        let item = entry(47.9, 11.1, water: "Ammersee")
        item.placeFromPhoto = true
        let date = item.date
        item.removePlace()
        XCTAssertNil(item.latitude)
        XCTAssertNil(item.longitude)
        XCTAssertFalse(item.placeFromPhoto)
        XCTAssertTrue(CatchSpot.all([item]).isEmpty)
        XCTAssertEqual(item.water, "Ammersee")
        XCTAssertEqual(item.date, date)
        XCTAssertEqual(item.lengthCm, 60)
    }

    /// Gewässer, Karte und das Fangbuch aus „Heute“ öffnen den Fang als Schritt im Pfad: Zurück führt genau eine Seite zurück.
    func testWaterMapAndTodayPagesAreSteps() throws {
        let item = entry(47.9, 11.1, water: "Isar")
        let stat = try XCTUnwrap(CatchInsights.waterStats([item]).first)
        let spot = try XCTUnwrap(CatchSpot.all([item]).first)
        for start: [FangStep] in [[.water(stat)], [.map, .spot(spot)], [.log]] {
            var path = FangStep.path(start, adding: .entry(item))
            path = FangStep.path(path, adding: .entry(item))
            XCTAssertEqual(path, start + [.entry(item)], "Doppeltipp")
            path.removeLast()
            XCTAssertEqual(path, start)
            XCTAssertEqual(FangStep.path(path, adding: .entry(item)).last, .entry(item), "derselbe Fang geht wieder auf")
        }
        XCTAssertEqual(FangStep.path([.log], adding: .backup), [.log, .backup])
    }

    /// Fang und Sicherung liegen im Bereich „Ich“ als eigene Schritte im Pfad: Zurück führt ins Fangbuch, ein Doppeltipp öffnet nur eine Seite.
    func testLogPagesAreStepsInThePath() {
        let first = entry(nil, nil)
        let second = entry(nil, nil, day: 2)
        var path = ProfileScreen.path([.log], adding: .entry(first))
        XCTAssertEqual(path, [.log, .entry(first)])
        path = ProfileScreen.path(path, adding: .entry(first))
        XCTAssertEqual(path.count, 2)
        path.removeLast()
        XCTAssertEqual(path, [.log])
        XCTAssertEqual(ProfileScreen.path(path, adding: .entry(second)), [.log, .entry(second)])
        XCTAssertEqual(ProfileScreen.path(path, adding: .backup), [.log, .backup])
    }
}
