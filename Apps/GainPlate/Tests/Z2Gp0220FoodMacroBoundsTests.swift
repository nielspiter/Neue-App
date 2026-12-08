import XCTest
@testable import GainPlate

/// GP-0220 (Prüfung Robustheit 8.12.): Eiweiß, Kohlenhydrate und Fett aus Open Food Facts nur in 0…100 g je 100 g und
/// endlich; Tippfehler der offenen Datenbank (Wert je kg, negativ, „nan“) werden 0 = unbekannt statt ins Tagebuch gebucht.
final class Z2Gp0220FoodMacroBoundsTests: XCTestCase {

    func testImplausibleMacrosBecomeUnknown() throws {
        let p = try XCTUnwrap(OpenFoodFacts.product(from: [
            "product_name": "Test",
            "nutriments": ["energy-kcal_100g": 380.0, "proteins_100g": 450.0, "fat_100g": -3.0, "carbohydrates_100g": "nan"] as [String: Any]
        ], code: "4006381333931", language: "de"))
        XCTAssertEqual(p.protein100, 0)
        XCTAssertEqual(p.fat100, 0)
        XCTAssertEqual(p.carbs100, 0)
        XCTAssertEqual(p.kcal100, 380)
    }

    func testPlausibleMacrosStayExactly() throws {
        let p = try XCTUnwrap(OpenFoodFacts.product(from: [
            "product_name": "Haferflocken",
            "nutriments": ["energy-kcal_100g": 372, "proteins_100g": 13.5, "fat_100g": "7,0", "carbohydrates_100g": 58.7] as [String: Any]
        ], code: "4000000000001", language: "de"))
        XCTAssertEqual(p.protein100, 13.5, accuracy: 0.0001)
        XCTAssertEqual(p.fat100, 7.0, accuracy: 0.0001)
        XCTAssertEqual(p.carbs100, 58.7, accuracy: 0.0001)
    }

    func testRuleBounds() {
        XCTAssertEqual(OpenFoodFacts.macro(nil), 0)
        XCTAssertEqual(OpenFoodFacts.macro(.infinity), 0)
        XCTAssertEqual(OpenFoodFacts.macro(-0.1), 0)
        XCTAssertEqual(OpenFoodFacts.macro(100), 100)
        XCTAssertEqual(OpenFoodFacts.macro(100.1), 0)
        XCTAssertEqual(OpenFoodFacts.macro(0), 0)
    }
}
