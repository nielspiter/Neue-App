import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0355 Stufe 2 (Video 10.12., F18): Jedes eingebaute Gericht in `Resources/Dishes.json` wird hier aus
/// `Resources/BasicFoods.json` (USDA FoodData Central, SR Legacy 2018-04) nachgerechnet: Gramm × Wert je 100 g, Summe des
/// ganzen Rezepts. Gleiche Rechnung wie `tools/dish_values.py --check-dishes`. Keine erfundenen Zahlen (Messlatte Nr. 38).
final class Z2Gp0355bDishValuesTests: XCTestCase {
    private struct DishFile: Decodable {
        struct Part: Decodable { let id: String; let grams: Double }
        struct Dish: Decodable {
            let id: String
            let de: String
            let en: String
            let ingredients: [Part]
            let grams: Double
            let kcal: Double
            let protein: Double
            let carbs: Double
            let fat: Double
        }
        struct Omitted: Decodable { let id: String; let missing: [String] }
        struct Missing: Decodable { let ingredient: String; let usda: String }
        let source: String
        let basis: String
        let dishes: [Dish]
        let omitted: [Omitted]
        let missingBasicFoods: [Missing]
    }

    private struct BasicFile: Decodable {
        struct Food: Decodable {
            let id: String
            let kcal: Double
            let protein: Double
            let carbs: Double
            let fat: Double
            let fdcId: Int?
        }
        let source: String
        let foods: [Food]
    }

    private struct IngredientFile: Decodable {
        struct Row: Decodable { let id: String; let fdcId: Int }
        let ingredients: [Row]
    }

    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func load<T: Decodable>(_ path: String, as type: T.Type) throws -> T {
        try JSONDecoder().decode(T.self, from: Data(contentsOf: root.appendingPathComponent(path)))
    }

    func testEveryDishRecomputesFromBasicFoods() throws {
        let dishes = try load("Resources/Dishes.json", as: DishFile.self)
        let basics = try load("Resources/BasicFoods.json", as: BasicFile.self)
        XCTAssertEqual(dishes.source, basics.source, "dieselbe Quelle wie die Grundlebensmittel")
        XCTAssertEqual(dishes.basis, "BasicFoods.json")
        let byID = Dictionary(basics.foods.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        XCTAssertEqual(dishes.dishes.count, 71)
        for dish in dishes.dishes {
            XCTAssertFalse(dish.ingredients.isEmpty, dish.id)
            var kcal = 0.0, protein = 0.0, carbs = 0.0, fat = 0.0, grams = 0.0
            for part in dish.ingredients {
                let food = try XCTUnwrap(byID[part.id], "\(dish.id): \(part.id) fehlt in BasicFoods.json")
                XCTAssertGreaterThan(part.grams, 0, dish.id)
                kcal += food.kcal * part.grams / 100
                protein += food.protein * part.grams / 100
                carbs += food.carbs * part.grams / 100
                fat += food.fat * part.grams / 100
                grams += part.grams
            }
            XCTAssertEqual(dish.kcal, kcal, accuracy: 0.051, "\(dish.id) kcal")
            XCTAssertEqual(dish.protein, protein, accuracy: 0.051, "\(dish.id) Eiweiß")
            XCTAssertEqual(dish.carbs, carbs, accuracy: 0.051, "\(dish.id) Kohlenhydrate")
            XCTAssertEqual(dish.fat, fat, accuracy: 0.051, "\(dish.id) Fett")
            XCTAssertEqual(dish.grams, grams, accuracy: 0.051, "\(dish.id) Gramm")
        }
    }

    /// Die Gerichte stammen aus dem Wochenplan (gleiche Gramm), die Zutaten sind über die FDC-Nummer zugeordnet; jedes
    /// Wochenplan-Gericht ist entweder drin oder mit fehlender Zutat weggelassen.
    func testDishesComeFromTheWeekPlanWithTheSameUsdaRows() throws {
        let dishes = try load("Resources/Dishes.json", as: DishFile.self)
        let basics = try load("Resources/BasicFoods.json", as: BasicFile.self)
        let ingredients = try load("Resources/Ingredients.json", as: IngredientFile.self)
        let basicFdc = Dictionary(basics.foods.map { ($0.id, $0.fdcId) }, uniquingKeysWith: { first, _ in first })
        let ingredientFdc = Dictionary(ingredients.ingredients.map { ($0.id, $0.fdcId) }, uniquingKeysWith: { first, _ in first })
        let plan: [PlanDish] = PlanDish.all + PlanDish.leanMore
        XCTAssertEqual(plan.count, 108)
        let included = Set(dishes.dishes.map(\.id))
        let omitted = Set(dishes.omitted.map(\.id))
        XCTAssertTrue(included.isDisjoint(with: omitted))
        XCTAssertEqual(included.union(omitted), Set(plan.map(\.id)))
        for dish in dishes.dishes {
            let source = try XCTUnwrap(plan.first { $0.id == dish.id })
            XCTAssertEqual(dish.ingredients.map(\.grams), source.ingredients.map(\.grams), dish.id)
            for (part, original) in zip(dish.ingredients, source.ingredients) {
                XCTAssertEqual(basicFdc[part.id] ?? nil, ingredientFdc[original.id], "\(dish.id): \(original.id) -> \(part.id)")
            }
        }
        // Weggelassen nur wegen einer Zutat, die in BasicFoods fehlt (keine Schätzung).
        let usable = Set(basicFdc.values.compactMap { $0 })
        let missing = Set(dishes.missingBasicFoods.map(\.ingredient))
        for entry in dishes.omitted {
            XCTAssertFalse(entry.missing.isEmpty, entry.id)
            for id in entry.missing {
                XCTAssertTrue(missing.contains(id), id)
                let fdc: Int = try XCTUnwrap(ingredientFdc[id], id)
                XCTAssertFalse(usable.contains(fdc), "\(id) gibt es doch in BasicFoods")
            }
        }
        XCTAssertEqual(missing, ["beans", "cocoa", "nuts", "peas", "pesto", "puddingrice", "quark", "spaetzle", "turkey", "wraps"])
        // APP.md nennt die fehlenden Grundlebensmittel „für später“.
        let app = try String(contentsOf: root.appendingPathComponent("APP.md"), encoding: .utf8)
        for id in missing { XCTAssertTrue(app.contains("- `\(id)`: "), id) }
    }

    func testNamesComeFromTheAppTexts() throws {
        let dishes = try load("Resources/Dishes.json", as: DishFile.self)
        let de = try String(contentsOf: root.appendingPathComponent("Resources/de.lproj/Localizable.strings"), encoding: .utf8)
        let en = try String(contentsOf: root.appendingPathComponent("Resources/en.lproj/Localizable.strings"), encoding: .utf8)
        for dish in dishes.dishes {
            XCTAssertTrue(de.contains("\"dish.\(dish.id)\" = \"\(dish.de)\";"), dish.id)
            XCTAssertTrue(en.contains("\"dish.\(dish.id)\" = \"\(dish.en)\";"), dish.id)
        }
    }

    func testAppDecoderReadsTheSameFile() throws {
        let data = try Data(contentsOf: root.appendingPathComponent("Resources/Dishes.json"))
        let decoded = Z2Dishes.decode(data)
        XCTAssertEqual(decoded.count, 71)
        XCTAssertEqual(Set(decoded.map(\.id)).count, decoded.count, "jede Kennung einmal")
        XCTAssertTrue(decoded.allSatisfy { $0.kcal > 0 && !$0.de.isEmpty && !$0.en.isEmpty })
        XCTAssertEqual(Z2Dishes.decode(Data("{}".utf8)), [], "kaputte Datei: keine Gerichte statt geschätzter")
    }
}
