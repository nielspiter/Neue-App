import XCTest
@testable import GainPlate

/// DA-Z2-0004: Tests für `FoodNutrients.swift` (weitere Nährwerte aus Open Food Facts).
/// Reine Rechnung ohne Netz und ohne Oberfläche. Ergänzt `NutrientTests` um die Randfälle beim Einlesen.
final class Z2CoverageFoodNutrientsTests: XCTestCase {
    private func spec(_ key: String) throws -> NutrientSpec {
        try XCTUnwrap(OpenFoodFacts.nutrientSpecs.first { $0.key == key }, key)
    }

    // MARK: Einheiten

    func testUnitFactorsAndSymbols() {
        XCTAssertEqual(NutrientUnit.g.factorFromGrams, 1)
        XCTAssertEqual(NutrientUnit.mg.factorFromGrams, 1_000)
        XCTAssertEqual(NutrientUnit.ug.factorFromGrams, 1_000_000)
        XCTAssertEqual(NutrientUnit.g.symbol, "g")
        XCTAssertEqual(NutrientUnit.mg.symbol, "mg")
        XCTAssertTrue(NutrientUnit.ug.symbol.hasSuffix("g"))
        XCTAssertEqual(NutrientUnit.ug.symbol.count, 2)
        XCTAssertEqual(Set([NutrientUnit.g, .mg, .ug].map(\.symbol)).count, 3)
    }

    // MARK: Katalog

    func testSpecsAreUniqueAndWellFormed() {
        let specs = OpenFoodFacts.nutrientSpecs
        XCTAssertEqual(Set(specs.map(\.key)).count, specs.count, "Schlüssel doppelt")
        XCTAssertEqual(Set(specs.map(\.name)).count, specs.count, "Namen doppelt")
        for spec in specs {
            XCTAssertFalse(spec.key.isEmpty)
            XCTAssertFalse(spec.name.isEmpty)
            XCTAssertEqual(spec.key, spec.key.lowercased(), spec.key)
            XCTAssertFalse(spec.key.contains("_100g"), "der Schlüssel steht ohne Endung: \(spec.key)")
        }
    }

    func testEveryGroupHasEntries() {
        for group in [NutrientGroup.carbs, .fat, .other, .micro] {
            XCTAssertFalse(OpenFoodFacts.nutrientSpecs.filter { $0.group == group }.isEmpty, "\(group)")
        }
    }

    func testSpecialSpecsHaveTheirUnitAndGroup() throws {
        let salt = try spec("salt")
        XCTAssertEqual(salt.unit, .g)
        XCTAssertEqual(salt.group, .other)
        let sodium = try spec("sodium")
        XCTAssertEqual(sodium.unit, .mg)
        let b12 = try spec("vitamin-b12")
        XCTAssertEqual(b12.unit, .ug)
        XCTAssertEqual(b12.group, .micro)
        let saturated = try spec("saturated-fat")
        XCTAssertEqual(saturated.group, .fat)
        let sugars = try spec("sugars")
        XCTAssertEqual(sugars.group, .carbs)
    }

    func testSpecOrderKeepsGroupsTogether() {
        // Anzeige-Reihenfolge: erst Kohlenhydrate, dann Fett, dann Sonstige, dann Vitamine und Mineralstoffe.
        let groups = OpenFoodFacts.nutrientSpecs.map(\.group.rawValue)
        XCTAssertEqual(groups, groups.sorted())
    }

    // MARK: Zahlen lesen

    func testNumberAcceptsNumbersAndTexts() {
        XCTAssertEqual(OpenFoodFacts.number(4.2), 4.2)
        XCTAssertEqual(OpenFoodFacts.number(3), 3)
        XCTAssertEqual(OpenFoodFacts.number("4,2"), 4.2)
        XCTAssertEqual(OpenFoodFacts.number("4.2"), 4.2)
        XCTAssertEqual(OpenFoodFacts.number("  7 "), 7)
        XCTAssertEqual(OpenFoodFacts.number("0"), 0)
    }

    func testNumberRejectsEmptyAndUnreadable() {
        XCTAssertNil(OpenFoodFacts.number(nil))
        XCTAssertNil(OpenFoodFacts.number(""))
        XCTAssertNil(OpenFoodFacts.number("   "))
        XCTAssertNil(OpenFoodFacts.number("viel"))
        XCTAssertNil(OpenFoodFacts.number(["a": 1]))
    }

    // MARK: Weitere Nährwerte je 100 g

    func testExtraNutrientsConvertGramsToDisplayUnit() throws {
        let nutriments: [String: Any] = [
            "sugars_100g": 4.5,
            "sodium_100g": 0.12,
            "vitamin-b12_100g": 0.0000025
        ]
        let list = OpenFoodFacts.extraNutrients(nutriments)
        XCTAssertEqual(list.count, 3)
        let sugars = try XCTUnwrap(list.first { $0.id == "sugars" })
        XCTAssertEqual(sugars.per100, 4.5, accuracy: 1e-9)
        let sodium = try XCTUnwrap(list.first { $0.id == "sodium" })
        XCTAssertEqual(sodium.per100, 120, accuracy: 1e-9, "0,12 g sind 120 mg")
        let b12 = try XCTUnwrap(list.first { $0.id == "vitamin-b12" })
        XCTAssertEqual(b12.per100, 2.5, accuracy: 1e-9, "0,0000025 g sind 2,5 µg")
    }

    func testExtraNutrientsKeepDisplayOrderNotInputOrder() {
        let nutriments: [String: Any] = ["vitamin-c_100g": 0.01, "sugars_100g": 1.0, "fiber_100g": 2.0, "salt_100g": 0.5]
        let keys = OpenFoodFacts.extraNutrients(nutriments).map(\.id)
        let order = OpenFoodFacts.nutrientSpecs.map(\.key)
        XCTAssertEqual(keys, keys.sorted { order.firstIndex(of: $0)! < order.firstIndex(of: $1)! })
        XCTAssertEqual(Set(keys), ["vitamin-c", "sugars", "fiber", "salt"])
    }

    func testExtraNutrientsDropImpossibleValues() {
        let nutriments: [String: Any] = [
            "sugars_100g": -1.0,
            "fiber_100g": 100.5,
            "salt_100g": Double.nan,
            "starch_100g": Double.infinity,
            "polyols_100g": "inf",
            "iron_100g": "viel",
            "zinc_100g": ""
        ]
        XCTAssertTrue(OpenFoodFacts.extraNutrients(nutriments).isEmpty)
    }

    func testExtraNutrientsBoundaries() {
        let list = OpenFoodFacts.extraNutrients(["fiber_100g": 100.0, "salt_100g": 0.0, "sugars_100g": 100.01])
        XCTAssertEqual(Set(list.map(\.id)), ["fiber", "salt"], "100 und 0 gelten, mehr als 100 nicht")
        XCTAssertEqual(list.first { $0.id == "salt" }?.per100, 0)
    }

    func testExtraNutrientsReadTextNumbers() {
        let list = OpenFoodFacts.extraNutrients(["fiber_100g": "2,5", "salt_100g": 1])
        XCTAssertEqual(list.first { $0.id == "fiber" }?.per100, 2.5)
        XCTAssertEqual(list.first { $0.id == "salt" }?.per100, 1)
    }

    func testExtraNutrientsIgnoreKeysWithoutSuffixAndUnknownKeys() {
        let list = OpenFoodFacts.extraNutrients(["fiber": 2.0, "fiber_serving": 2.0, "unknown_100g": 5.0, "energy-kcal_100g": 300.0])
        XCTAssertTrue(list.isEmpty)
        XCTAssertTrue(OpenFoodFacts.extraNutrients([:]).isEmpty)
    }

    func testAlcoholComesLastAndIsConvertedFromVolumePercent() throws {
        let list = OpenFoodFacts.extraNutrients(["alcohol_100g": 5.0, "fiber_100g": 1.0])
        XCTAssertEqual(list.map(\.id), ["fiber", "alcohol"])
        let alcohol = try XCTUnwrap(list.last)
        XCTAssertEqual(alcohol.per100, 5.0 * NutrientCatalog.alcoholDensity, accuracy: 1e-9)
        XCTAssertEqual(alcohol.spec, NutrientCatalog.alcohol)
    }

    func testAlcoholOnlyBetweenZeroExclusiveAndHundred() {
        XCTAssertTrue(OpenFoodFacts.extraNutrients(["alcohol_100g": 0.0]).isEmpty)
        XCTAssertTrue(OpenFoodFacts.extraNutrients(["alcohol_100g": -2.0]).isEmpty)
        XCTAssertTrue(OpenFoodFacts.extraNutrients(["alcohol_100g": 100.5]).isEmpty)
        XCTAssertEqual(OpenFoodFacts.extraNutrients(["alcohol_100g": 100.0]).count, 1)
        XCTAssertEqual(OpenFoodFacts.extraNutrients(["alcohol_100g": "40"]).count, 1)
    }

    // MARK: Wert für die gegessene Menge

    func testNutrientValueScalesWithAmount() throws {
        let nutrient = FoodNutrient(spec: try spec("calcium"), per100: 120)
        XCTAssertEqual(nutrient.value(amount: 100), 120, accuracy: 1e-9)
        XCTAssertEqual(nutrient.value(amount: 250), 300, accuracy: 1e-9)
        XCTAssertEqual(nutrient.value(amount: 0), 0)
        XCTAssertEqual(nutrient.value(amount: -50), 0, "keine negative Menge")
        XCTAssertEqual(nutrient.id, "calcium")
    }

    func testNutrientTextCarriesTheUnit() throws {
        let calcium = FoodNutrient(spec: try spec("calcium"), per100: 120)
        XCTAssertEqual(calcium.text(amount: 100), "120 mg")
        let b12 = FoodNutrient(spec: try spec("vitamin-b12"), per100: 2.5)
        let text = b12.text(amount: 100)
        XCTAssertTrue(text.hasSuffix(" " + NutrientUnit.ug.symbol), text)
        XCTAssertTrue(text.contains("2"), text)
    }

    func testSmallNutrientValuesDoNotRoundToZero() throws {
        let tiny = FoodNutrient(spec: try spec("salt"), per100: 0.04)
        XCTAssertNotEqual(tiny.text(amount: 100), "0 g")
        XCTAssertTrue(tiny.text(amount: 100).contains("4"))
    }

    func testProductMicrosUseAmountOverHundred() throws {
        let product = FoodProduct(id: "4006381333931", name: "Müsli", brand: "Hof", kcal100: 380, protein100: 9, carbs100: 60,
                                  fat100: 7, servingGrams: 50,
                                  extras: [FoodNutrient(spec: try spec("salt"), per100: 2),
                                           FoodNutrient(spec: try spec("fiber"), per100: 8)])
        let micros = product.micros(amount: 150)
        XCTAssertEqual(micros.count, 2)
        XCTAssertEqual(micros["salt"] ?? 0, 3, accuracy: 1e-9)
        XCTAssertEqual(micros["fiber"] ?? 0, 12, accuracy: 1e-9)
        XCTAssertEqual(product.micros(amount: 0)["salt"], 0)
    }

    func testProductWithoutExtrasHasNoMicros() {
        let product = FoodProduct(id: "4006381333931", name: "Müsli", brand: "", kcal100: 380, protein100: 9, carbs100: 60,
                                  fat100: 7, servingGrams: nil)
        XCTAssertTrue(product.micros(amount: 100).isEmpty, "unbekannt bleibt unbekannt, nie 0")
    }
}
