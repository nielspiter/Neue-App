import XCTest
@testable import GainPlate

/// GP-0047 (D217): Eingabeprüfung der Formulare „Eigene Mahlzeit“ und „Eigenes Lebensmittel“ (neue Oberfläche).
/// Sie muss genau der des alten Formulars entsprechen.
final class OwnFormRulesTests: XCTestCase {
    private func defaults(newSurface: Bool?, stage2: Bool?) -> UserDefaults {
        let name = "OwnFormRulesTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        if let newSurface { d.set(newSurface, forKey: NewSurface.defaultsKey) }
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    func testNewFormOnlyWithNewSurfaceAndStage2() {
        XCTAssertTrue(OwnFormRules.usesNewForm(defaults: defaults(newSurface: true, stage2: true)))
        XCTAssertFalse(OwnFormRules.usesNewForm(defaults: defaults(newSurface: true, stage2: false)), "Stufe 1 bleibt alt")
        XCTAssertFalse(OwnFormRules.usesNewForm(defaults: defaults(newSurface: false, stage2: true)), "alte Oberfläche bleibt alt")
        XCTAssertFalse(OwnFormRules.usesNewForm(defaults: defaults(newSurface: false, stage2: false)))
    }

    func testFoodNeedsKcal() {
        XCTAssertEqual(OwnFormRules.foodIssue(kcal: nil, perPortion: false, servingGrams: nil), .needsKcal)
        XCTAssertEqual(OwnFormRules.foodIssue(kcal: 0, perPortion: false, servingGrams: nil), .needsKcal)
        XCTAssertEqual(OwnFormRules.foodIssue(kcal: -5, perPortion: false, servingGrams: nil), .needsKcal)
        XCTAssertNil(OwnFormRules.foodIssue(kcal: 120, perPortion: false, servingGrams: nil), "je 100 g braucht keine Portion")
        XCTAssertTrue(OwnFormRules.canSaveFood(kcal: 0.5, perPortion: false, servingGrams: nil))
    }

    func testFoodPerPortionNeedsServingWeight() {
        XCTAssertEqual(OwnFormRules.foodIssue(kcal: 200, perPortion: true, servingGrams: nil), .needsServingGrams)
        XCTAssertEqual(OwnFormRules.foodIssue(kcal: 200, perPortion: true, servingGrams: 0), .needsServingGrams)
        XCTAssertNil(OwnFormRules.foodIssue(kcal: 200, perPortion: true, servingGrams: 45))
        XCTAssertEqual(OwnFormRules.foodIssue(kcal: nil, perPortion: true, servingGrams: 45), .needsKcal)
        XCTAssertFalse(OwnFormRules.canSaveFood(kcal: 200, perPortion: true, servingGrams: nil))
    }

    func testHintKeysMatchIssue() {
        XCTAssertEqual(OwnFormRules.foodHintKey(.needsKcal), "gp47.food.hint.kcal")
        XCTAssertEqual(OwnFormRules.foodHintKey(.needsServingGrams), "gp47.food.hint.serving")
        XCTAssertNil(OwnFormRules.foodHintKey(nil))
        XCTAssertEqual(OwnFormRules.dishHintKey(.needsItem), "gp47.dish.hint.items")
        XCTAssertNil(OwnFormRules.dishHintKey(nil))
    }

    func testImplausibleHintOnlyForSavableValues() {
        let fine = Nutrients(kcal: 250, protein: 20, carbs: 30, fat: 5)
        let tooMuchKcal = Nutrients(kcal: 950, protein: 10, carbs: 10, fat: 10)
        let tooMuchWeight = Nutrients(kcal: 400, protein: 60, carbs: 50, fat: 10)
        XCTAssertFalse(OwnFormRules.showsImplausibleHint(canSave: true, per100: fine))
        XCTAssertTrue(OwnFormRules.showsImplausibleHint(canSave: true, per100: tooMuchKcal))
        XCTAssertTrue(OwnFormRules.showsImplausibleHint(canSave: true, per100: tooMuchWeight))
        XCTAssertFalse(OwnFormRules.showsImplausibleHint(canSave: false, per100: tooMuchKcal), "kein Hinweis, solange etwas fehlt")
    }

    func testDishNeedsAtLeastOneItem() {
        XCTAssertEqual(OwnFormRules.dishIssue(itemCount: 0), .needsItem)
        XCTAssertNil(OwnFormRules.dishIssue(itemCount: 1))
        XCTAssertFalse(OwnFormRules.canSaveDish(itemCount: 0))
        XCTAssertTrue(OwnFormRules.canSaveDish(itemCount: 3))
    }

    func testManualIngredientNeedsAmountAndKcal() {
        XCTAssertFalse(OwnFormRules.canAddManualItem(grams: nil, kcal100: 100))
        XCTAssertFalse(OwnFormRules.canAddManualItem(grams: 50, kcal100: nil))
        XCTAssertFalse(OwnFormRules.canAddManualItem(grams: 0, kcal100: 100))
        XCTAssertFalse(OwnFormRules.canAddManualItem(grams: 50, kcal100: 0))
        XCTAssertTrue(OwnFormRules.canAddManualItem(grams: 50, kcal100: 100))
    }

    func testPortionRangeIsOneToTwentyFour() {
        XCTAssertEqual(OwnFormRules.portionRange.lowerBound, 1)
        XCTAssertEqual(OwnFormRules.portionRange.upperBound, 24)
    }

    func testManualIngredientMathScalesPer100() {
        let item = OwnDishMath.item(name: "Reis", grams: 250, kcal100: 130, protein100: 2.7, carbs100: 28, fat100: 0.3)
        XCTAssertEqual(item.kcal, 325, accuracy: 0.001)
        XCTAssertEqual(item.protein, 6.75, accuracy: 0.001)
    }
}
