import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0355 USDA (Lauf 48668235115): Haushaltsmaße je Grundlebensmittel aus food_portion.csv im Feld `portions` von
/// `Resources/BasicFoods.json`. Das Lebensmittel-Blatt der Suche (Stufe 2) zeigt sie unter der Gramm-Eingabe, Name und
/// Gramm genau aus der Liste, sortiert EL, TL, Stück, Scheibe, Tasse; die ersten fünf sofort, der Rest unter
/// „Weitere Maße“. Nichts geschätzt.
final class Z2Gp0355dPortionsTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func foods() throws -> [BasicFood] {
        BasicFoods.decode(try Data(contentsOf: root.appendingPathComponent("Resources/BasicFoods.json")))
    }

    private func table() throws -> USDATables.File {
        try XCTUnwrap(USDATables.decode(try Data(contentsOf: root.appendingPathComponent("Resources/Ingredients.json"))))
    }

    private func measures(_ id: String, language: String = "de") throws -> [Z2Measures.Measure] {
        let all = try foods()
        let food = try XCTUnwrap(all.first { $0.id == id }, id)
        return Z2Measures.forProduct(food.product(language: language), foods: all, portions: try table().portions,
                                     language: language)
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testFileCarriesPortionsForManyFoods() throws {
        let all = try foods()
        XCTAssertEqual(all.count, 475)
        XCTAssertEqual(all.filter { !($0.portions ?? []).isEmpty }.count, 353)
        for food in all {
            for portion in food.portions ?? [] {
                XCTAssertGreaterThan(portion.grams, 0, food.id)
                XCTAssertGreaterThan(portion.amount, 0, food.id)
                XCTAssertFalse(portion.label.isEmpty, food.id)
                XCTAssertFalse(portion.en.isEmpty, food.id)
                XCTAssertTrue(Z2Measures.usdaOrder.contains(Z2Measures.category(portion.label)), "\(food.id): \(portion.label)")
            }
        }
    }

    /// Rührei (Suche „Rührei“ → `eggscrambled`) zeigt das Stück-Maß aus USDA.
    func testScrambledEggShowsPieceFromUsda() throws {
        XCTAssertEqual(BasicFoods.search("Rührei", in: try foods(), language: "de").first?.id, "eggscrambled")
        let list = try measures("eggscrambled")
        XCTAssertTrue(list.contains(.init(unit: .piece, grams: 61, title: "1 Stück, groß")))
        XCTAssertEqual(list.map(\.title), ["1 EL", "1 Stück, groß", "1 Tasse"], "EL, Stück, Tasse")
        // Englisch mit dem englischen Namen aus der Liste.
        XCTAssertEqual(try measures("eggscrambled", language: "en").map(\.title), ["1 tbsp", "1 large", "1 cup"])
        // Eine Anzahl rechnet mit genau diesen Gramm.
        let piece = try XCTUnwrap(list.first { $0.unit == .piece })
        XCTAssertEqual(Z2Measures.grams(count: 2, measure: piece), 122)
    }

    /// Olivenöl: EL mit genau 13,5 g wie in der Liste, dann TL, dann Tasse.
    func testOilShowsTablespoonWithExactGrams() throws {
        let list = try measures("oliveoil")
        XCTAssertEqual(list, [.init(unit: .tablespoon, grams: 13.5, title: "1 EL"),
                              .init(unit: .teaspoon, grams: 4.5, title: "1 TL"),
                              .init(unit: .cup, grams: 216, title: "1 Tasse")])
        // Das ältere Maß aus Ingredients.json (EL 13,5 g) steht nicht doppelt da.
        XCTAssertEqual(list.filter { $0.grams == 13.5 }.count, 1)
    }

    /// Menge vor dem Namen genau wie in der Liste („0,5 Tasse“ = 78 g bei Salzkartoffeln), Stück vor Tasse.
    func testAmountStaysAsListed() throws {
        let list = try measures("potatoboiled")
        XCTAssertEqual(list.last, Z2Measures.Measure(unit: .cup, grams: 78, title: "0,5 Tasse"))
        XCTAssertEqual(try measures("potatoboiled", language: "en").last?.title, "0.5 cup")
        XCTAssertEqual(list.first?.unit, .piece)
    }

    /// Ohne Maße in der Liste und ohne belegtes älteres Maß: nur die Gramm-Eingabe (keine Knöpfe).
    func testFoodWithoutPortionsShowsOnlyGrams() throws {
        let all = try foods()
        let quail = try XCTUnwrap(all.first { $0.id == "quailegg" })
        XCTAssertTrue((quail.portions ?? []).isEmpty)
        XCTAssertEqual(try measures("quailegg"), [])
        let sheet = try source("Sources/Views/FoodLookupSection.swift")
        XCTAssertTrue(sheet.contains("if !measures.isEmpty {\n                Z2MeasurePicker(measures: measures"))
    }

    /// Ältere Dateien ohne `portions` lesen sich weiter; ohne Feld keine USDA-Maße.
    func testDecodingWithoutPortionsWorks() throws {
        let json = """
        {"source":"USDA FoodData Central, SR Legacy 2018-04","foods":[
        {"id":"apple","group":"fruit","de":"Apfel","en":"Apple","kcal":52,"protein":0.3,"carbs":13.8,"fat":0.2}]}
        """
        let list = BasicFoods.decode(Data(json.utf8))
        XCTAssertEqual(list.count, 1)
        XCTAssertNil(list.first?.portions)
        XCTAssertEqual(Z2Measures.usda(list.first, language: "de"), [])
        let withPortions = """
        {"source":"x","foods":[{"id":"oil","group":"fat","de":"Öl","en":"Oil","kcal":884,"protein":0,"carbs":0,"fat":100,
        "portions":[{"label":"Tasse","en":"cup","amount":1,"grams":216.0},{"label":"EL","en":"tbsp","amount":1,"grams":13.5}]}]}
        """
        let oil = try XCTUnwrap(BasicFoods.decode(Data(withPortions.utf8)).first)
        XCTAssertEqual(oil.portions?.count, 2)
        XCTAssertEqual(Z2Measures.usda(oil, language: "de").map(\.title), ["1 EL", "1 Tasse"], "EL vor Tasse")
    }

    /// Höchstens fünf sofort, der Rest unter „Weitere Maße“ (Ei roh hat sechs USDA-Maße).
    func testMoreThanFiveGoUnderMoreMeasures() throws {
        XCTAssertEqual(Z2Measures.visibleCount, 5)
        let egg = try measures("egg")
        XCTAssertEqual(egg.count, 6)
        XCTAssertEqual(egg.last?.title, "1 Tasse")
        let picker = try source("Sources/Views/Z2MeasurePicker.swift")
        XCTAssertTrue(picker.contains("measures.prefix(Z2Measures.visibleCount)"))
        XCTAssertTrue(picker.contains("T(\"gp355d.measure.more\")"))
        XCTAssertTrue(picker.contains(".frame(minHeight: 44)"))
        XCTAssertTrue(picker.contains(".accessibilityLabel(spoken)"))
        XCTAssertTrue(picker.contains("typeSize.isAccessibilitySize"))
        for key in ["gp355d.measure.more", "gp355d.measure.open", "gp355d.measure.closed", "gp355d.measure.a11y.g",
                    "gp355d.measure.a11y.ml"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testCategoryAndUnit() {
        XCTAssertEqual(Z2Measures.category("Stück, groß"), "Stück")
        XCTAssertEqual(Z2Measures.category("EL"), "EL")
        XCTAssertEqual(Z2Measures.unit(forLabel: "Scheibe, dünn"), .piece)
        XCTAssertEqual(Z2Measures.unit(forLabel: "TL"), .teaspoon)
        XCTAssertEqual(Z2Measures.amountText(0.33, language: "de"), "0,33")
        XCTAssertEqual(Z2Measures.amountText(1, language: "en"), "1")
    }
}
