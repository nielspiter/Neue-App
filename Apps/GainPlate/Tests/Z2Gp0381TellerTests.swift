import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0381: Der heutige Teller am einzelnen Gericht, die Erklärung der blauen Fläche und die Bezahlseite in größter Schrift.
@MainActor
final class Z2Gp0381TellerTests: XCTestCase {
    func testDishFollowsWhatIsEaten() throws {
        let arcs = try XCTUnwrap(Z2DishRim.arcs(eaten: 1_500, dish: 600, goal: 3_000, low: 2_740, high: 3_000))
        let eaten = try XCTUnwrap(arcs.eaten)
        let dish = try XCTUnwrap(arcs.dish)
        XCTAssertEqual(eaten.upperBound, 0.5, accuracy: 0.001)
        XCTAssertEqual(dish.lowerBound, 0.5, accuracy: 0.001)
        XCTAssertEqual(dish.upperBound, 0.7, accuracy: 0.001)
        XCTAssertNil(arcs.over)
    }

    func testEmptyDayShowsOnlyTheDish() throws {
        let arcs = try XCTUnwrap(Z2DishRim.arcs(eaten: 0, dish: 600, goal: 3_000, low: nil, high: nil))
        XCTAssertNil(arcs.eaten)
        XCTAssertEqual(try XCTUnwrap(arcs.dish).upperBound, 0.2, accuracy: 0.001)
    }

    func testPartBeyondTheRangeIsMarked() throws {
        let arcs = try XCTUnwrap(Z2DishRim.arcs(eaten: 2_700, dish: 900, goal: 3_000, low: 2_740, high: 3_000))
        let dish = try XCTUnwrap(arcs.dish)
        let over = try XCTUnwrap(arcs.over)
        XCTAssertEqual(dish.upperBound, over.lowerBound, accuracy: 0.001)
        XCTAssertEqual(over.lowerBound, 3_000.0 / 3_600.0, accuracy: 0.001)
        XCTAssertEqual(over.upperBound, 1, accuracy: 0.001)
        let late = try XCTUnwrap(Z2DishRim.arcs(eaten: 3_200, dish: 400, goal: 3_000, low: 2_740, high: 3_000))
        XCTAssertNil(late.dish, "schon über dem Bereich: das ganze Gericht liegt dahinter")
        XCTAssertNotNil(late.over)
    }

    func testNoArcsWithoutCaloriesOrGoal() {
        XCTAssertNil(Z2DishRim.arcs(eaten: 500, dish: 0, goal: 3_000, low: nil, high: nil))
        XCTAssertNil(Z2DishRim.arcs(eaten: 500, dish: 300, goal: 0, low: nil, high: nil))
    }

    func testBlueLegendOnlyWithAPieceWithoutPhoto() throws {
        let id = UUID()
        let plate = try XCTUnwrap(Z2PlateDay.make(portions: [.init(id: id, name: "A", kcal: 600, protein: 0)],
                                                  shownEaten: 600, goal: 3_000))
        let plain = Z2DayMark(has: true, level: nil, plate: plate)
        let pictured = Z2DayMark(has: true, level: nil, plate: plate, photos: [id: UIImage()])
        XCTAssertTrue(Z2CalendarPanel.hasPlainPiece([pictured, plain]))
        XCTAssertFalse(Z2CalendarPanel.hasPlainPiece([pictured]))
        XCTAssertFalse(Z2CalendarPanel.hasPlainPiece([Z2DayMark(has: true, level: nil, plate: nil)]))
    }

    func testPaywallShowsNoMonthlyPriceInLargestType() {
        XCTAssertNil(Recipe.paywall(largeType: true).monthlyPriceFormat)
        XCTAssertNotNil(Recipe.paywall().monthlyPriceFormat)
    }
}
