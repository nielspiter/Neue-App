import XCTest
@testable import GainPlate

/// GP-0383: farbige Ringe an den kleinen Tellern und Gerichte als Stücke in Kaloriengröße.
@MainActor
final class Z2Gp0383StueckeTests: XCTestCase {
    /// Der Einstieg verspricht: Reicht es, wird der Rand grün. Das gilt auch für die Teller in Kalender und Fortschritt.
    func testSmallRimKeepsThePromiseOfTheFirstPage() {
        XCTAssertEqual(Z2PlateRing.smallRim(.inside), Z2PlateTone.range)
        XCTAssertEqual(Z2PlateRing.smallRim(.over), Z2PlateTone.over)
        XCTAssertEqual(Z2PlateRing.smallRim(.below), Z2PlateTone.open)
        XCTAssertEqual(Z2PlateRing.smallRim(nil), Z2PlateTone.ring)
        XCTAssertNotEqual(Z2PlateRing.smallRim(.inside), Z2PlateRing.smallRim(.over))
    }

    func testPieceIsAsWideAsItsCalories() throws {
        XCTAssertEqual(try XCTUnwrap(Z2MealPiece.turn(kcal: 600, goal: 3_000)), 0.2, accuracy: 0.0001)
        let small = try XCTUnwrap(Z2MealPiece.turn(kcal: 300, goal: 3_000))
        let large = try XCTUnwrap(Z2MealPiece.turn(kcal: 900, goal: 3_000))
        XCTAssertEqual(large, small * 3, accuracy: 0.0001)
        XCTAssertEqual(Z2MealPiece.turn(kcal: 20, goal: 3_000), Z2MealPiece.limits.lowerBound, "bleibt sichtbar")
        XCTAssertEqual(Z2MealPiece.turn(kcal: 2_500, goal: 3_000), Z2MealPiece.limits.upperBound)
    }

    func testNoPieceWithoutCaloriesOrGoal() {
        XCTAssertNil(Z2MealPiece.turn(kcal: 0, goal: 3_000))
        XCTAssertNil(Z2MealPiece.turn(kcal: 500, goal: 0))
        XCTAssertNil(Z2MealPiece.turn(kcal: .nan, goal: 3_000))
    }
}
