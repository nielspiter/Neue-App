import XCTest
@testable import GainPlate

/// GP-0131 (Inventar Nr. 74): Eintrag-Detail mit Umschalter Portion / g / oz – nur Stufe 2, vorhandene Rechnung.
final class Z2Gp0131EntryAmountTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0131c-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2EntryAmount.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2EntryAmount.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2EntryAmount.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testUnitsOffered() {
        XCTAssertEqual(Z2EntryAmount.units(amountGrams: nil, isLiquid: false), [.portion])
        XCTAssertEqual(Z2EntryAmount.units(amountGrams: 0, isLiquid: false), [.portion])
        XCTAssertEqual(Z2EntryAmount.units(amountGrams: 150, isLiquid: false, ounces: true), [.portion, .grams, .ounces])
        XCTAssertEqual(Z2EntryAmount.units(amountGrams: 150, isLiquid: false, ounces: false), [.portion, .grams])
        // Deutsche Einstellung ohne eigene Wahl: nie Unzen.
        XCTAssertFalse(Z2EntryAmount.offersOunces(system: Locale(identifier: "de_DE").measurementSystem, mass: .kg))
        XCTAssertTrue(Z2EntryAmount.offersOunces(system: Locale(identifier: "en_US").measurementSystem, mass: .kg))
        XCTAssertTrue(Z2EntryAmount.offersOunces(system: .metric, mass: .lb))
        XCTAssertEqual(Z2EntryAmount.units(amountGrams: 330, isLiquid: true), [.portion, .grams])
    }

    func testPortionReference() {
        XCTAssertEqual(Z2EntryAmount.portions(storedAmount: 2, storedUnit: "portion", grams: 300, gramsAtOpen: 150), 2)
        XCTAssertEqual(Z2EntryAmount.portions(storedAmount: 300, storedUnit: "g", grams: 300, gramsAtOpen: 150), 2)
        XCTAssertEqual(Z2EntryAmount.portions(storedAmount: 0, storedUnit: "", grams: nil, gramsAtOpen: nil), 1)
    }

    func testShownAndFactor() throws {
        XCTAssertEqual(Z2EntryAmount.shown(.portion, grams: 150, portions: 1), 1)
        XCTAssertEqual(Z2EntryAmount.shown(.grams, grams: 150, portions: 1), 150)
        let oz = try XCTUnwrap(Z2EntryAmount.shown(.ounces, grams: 283.49523125, portions: 1))
        XCTAssertEqual(oz, 10, accuracy: 0.0001)
        XCTAssertEqual(Z2EntryAmount.factor(.portion, entered: 1.5, grams: 150, portions: 1), 1.5)
        XCTAssertEqual(Z2EntryAmount.factor(.grams, entered: 300, grams: 150, portions: 1), 2)
        XCTAssertNil(Z2EntryAmount.factor(.ounces, entered: 10, grams: 283.49523125, portions: 1), "10 oz = unverändert")
        XCTAssertEqual(try XCTUnwrap(Z2EntryAmount.factor(.ounces, entered: 20, grams: 283.49523125, portions: 1)),
                       2, accuracy: 0.0001)
        XCTAssertNil(Z2EntryAmount.factor(.grams, entered: 150, grams: 150, portions: 1), "unverändert")
        XCTAssertNil(Z2EntryAmount.factor(.grams, entered: nil, grams: 150, portions: 1))
        XCTAssertNil(Z2EntryAmount.factor(.grams, entered: 0, grams: 150, portions: 1))
        XCTAssertNil(Z2EntryAmount.factor(.grams, entered: 100, grams: nil, portions: 1))
    }

    func testFactorChangesMealThroughExistingPath() throws {
        let meal = Meal(name: "Skyr (150 g)", kcal: 99, protein: 16.5, carbs: 6, fat: 0.3, confidence: "high",
                        items: [MealItem(name: "Skyr", grams: 150, kcal: 99, protein: 16.5, carbs: 6, fat: 0.3)],
                        origin: .package)
        let factor = try XCTUnwrap(Z2EntryAmount.factor(.ounces, entered: 10.582, grams: meal.amountGrams,
                                                        portions: 1))
        meal.setAmount(grams: (meal.amountGrams ?? 0) * factor)
        XCTAssertEqual(meal.amountGrams ?? 0, 300, accuracy: 0.1)
        XCTAssertEqual(meal.kcal, 198, accuracy: 0.2)
    }

    func testDeltaBadge() {
        XCTAssertNil(Z2EntryAmount.kcalDelta(now: 200, atOpen: nil))
        XCTAssertNil(Z2EntryAmount.kcalDelta(now: 200, atOpen: 200.2))
        XCTAssertEqual(Z2EntryAmount.kcalDelta(now: 300, atOpen: 200), 100)
        XCTAssertEqual(Z2EntryAmount.kcalDelta(now: 150, atOpen: 200), -50)
    }

    func testTextAndTapTargets() {
        XCTAssertEqual(Z2EntryAmount.text(1.5, unit: .portion, locale: Locale(identifier: "de_DE")), "1,5")
        XCTAssertEqual(Z2EntryAmount.text(150.04, unit: .grams, locale: Locale(identifier: "en_US")), "150")
        XCTAssertGreaterThanOrEqual(Z2EntryAmount.minTap, 44)
    }

    func testTextsInBothLanguages() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in Z2EntryAmount.keys {
                let text = try XCTUnwrap(table[key], "\(language): \(key)")
                XCTAssertFalse(text.isEmpty, "\(language): \(key)")
            }
        }
    }
}
