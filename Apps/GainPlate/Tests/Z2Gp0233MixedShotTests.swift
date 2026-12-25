import XCTest
@testable import GainPlate

/// GP-0233: Belegfoto B1.2 „gemischtes Gericht“. Das Beispiel trägt `mixedDish`, alle Zahlen kommen aus `BasicFoods`
/// (nichts erfunden), und die Ansicht nennt dann `result.mixed`.
final class Z2Gp0233MixedShotTests: XCTestCase {
    func testEveryPartComesFromTheFoodList() throws {
        for part in Z2MixedShot.parts {
            XCTAssertNotNil(BasicFoods.all.first { $0.id == part.id }, part.id)
            XCTAssertGreaterThan(part.grams, 0, part.id)
        }
        XCTAssertEqual(Z2MixedShot.items().count, Z2MixedShot.parts.count)
    }

    func testValuesAreTheListValuesForTheGrams() throws {
        let items = Z2MixedShot.items(language: "de")
        for (part, item) in zip(Z2MixedShot.parts, items) {
            let food = try XCTUnwrap(BasicFoods.all.first { $0.id == part.id })
            let f = part.grams / 100
            XCTAssertEqual(item.name, food.de)
            XCTAssertEqual(item.kcal, food.kcal * f, accuracy: 0.5, part.id)
            XCTAssertEqual(item.protein, food.protein * f, accuracy: 0.05, part.id)
            XCTAssertEqual(item.carbs, food.carbs * f, accuracy: 0.05, part.id)
            XCTAssertEqual(item.fat, food.fat * f, accuracy: 0.05, part.id)
        }
    }

    func testSampleIsMixedAndTotalsAddUp() throws {
        let sample = try XCTUnwrap(Z2MixedShot.sample())
        XCTAssertTrue(sample.mixedDish)
        XCTAssertTrue(sample.isFood)
        XCTAssertEqual(sample.total.kcal, sample.items.reduce(0) { $0 + $1.kcal }, accuracy: 0.01)
        XCTAssertEqual(sample.total.protein, sample.items.reduce(0) { $0 + $1.protein }, accuracy: 0.11)
        XCTAssertEqual(sample.total.fat, sample.items.reduce(0) { $0 + $1.fat }, accuracy: 0.11)
    }

    func testMissingFoodGivesNoSample() {
        XCTAssertNil(Z2MixedShot.sample(foods: []))
    }

    func testTextsExistInBothLanguages() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let keys = ["gp233.shot.name", "gp233.shot.reason"] + Z2MixedShot.parts.map(\.measureKey)
        for lang in ["de", "en"] {
            let text = try String(contentsOf: app.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for key in keys { XCTAssertTrue(text.contains("\"\(key)\" = "), "\(key) fehlt in \(lang)") }
        }
    }

    func testResultViewShowsTheMixedHint() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: app.appendingPathComponent("Sources/Views/MealResultView.swift"), encoding: .utf8)
        XCTAssertTrue(view.contains("if analysis.mixedDish { parts.append(T(\"result.mixed\")) }"))
        XCTAssertTrue(view.contains("EstimateShots.sample ?? scan.output"))
    }
}
