import XCTest
import PhotoCore
@testable import GainPlate

/// Wochenplan beim Abnehmen (Anforderung 3.12.2026): leichtere Gerichte, die Tagessumme liegt nie über dem Tagesziel und
/// nie unter der Untergrenze, Portionen nie unter 0,75, zuerst fällt „Zwischendurch“ weg.
final class LeanWeekPlanTests: XCTestCase {
    /// Erzeugte Zutaten-Tabelle (`Resources/Ingredients.json` aus `tools/basic_foods.py`, USDA FoodData Central, je 100 g:
    /// Getreide, Reis, Nudeln, Linsen roh; Kichererbsen, Bohnen und Thunfisch abgetropft aus der Dose). Ersetzt die
    /// frühere, von Hand getippte Tabelle (Messlatte Nr. 38).
    struct IngredientFile: Decodable {
        struct Row: Decodable {
            let id: String
            let kcal: Double
            let protein: Double
            let carbs: Double
            let fat: Double
            let fdcId: Int?
        }
        let source: String
        let ingredients: [Row]
    }

    static func ingredientFile() throws -> IngredientFile {
        let url = Bundle(for: PlanStore.self).url(forResource: "Ingredients", withExtension: "json")
            ?? Bundle.main.url(forResource: "Ingredients", withExtension: "json")
        let found = try XCTUnwrap(url, "Resources/Ingredients.json fehlt im App-Bündel")
        return try JSONDecoder().decode(IngredientFile.self, from: Data(contentsOf: found))
    }

    /// Werte je 100 g nach Kennung der Zutat.
    static func per100g() throws -> [String: IngredientFile.Row] {
        let rows = try ingredientFile().ingredients
        return Dictionary(rows.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private var lean: [PlanDish] { PlanDish.all.filter(\.lean) }
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testLeanDishValuesComeFromTheIngredientTable() throws {
        let table = try Self.per100g()
        XCTAssertEqual(lean.count, 44)
        for dish in lean {
            var sum = (kcal: 0.0, protein: 0.0, carbs: 0.0, fat: 0.0)
            for ing in dish.ingredients {
                let row = try XCTUnwrap(table[ing.id], "\(dish.id): \(ing.id)")
                sum.kcal += row.kcal * ing.grams / 100
                sum.protein += row.protein * ing.grams / 100
                sum.carbs += row.carbs * ing.grams / 100
                sum.fat += row.fat * ing.grams / 100
            }
            XCTAssertEqual(dish.kcal, sum.kcal, accuracy: 1, dish.id)
            XCTAssertEqual(dish.protein, sum.protein, accuracy: 1, dish.id)
            XCTAssertEqual(dish.carbs, sum.carbs, accuracy: 1, dish.id)
            XCTAssertEqual(dish.fat, sum.fat, accuracy: 1, dish.id)
        }
    }

    /// Messlatte Nr. 38: `Ingredients.json` ist aus der USDA-Quelldatei erzeugt (FDC-Nummern), und jedes Gericht
    /// (leicht und nicht leicht) ist aus dieser Tabelle nachrechenbar: kcal, Eiweiß, Kohlenhydrate und Fett je auf 2 %
    /// genau (mindestens 0,5, weil die Gerichte ganze Zahlen tragen). Nachrechnen und neu schreiben:
    /// `tools/dish_values.py`. Läuft immer (kein Überspringen mehr): fehlt die Datei, schlägt der Test fehl.
    func testEveryDishRecomputesFromTheUSDAIngredientFile() throws {
        let file = try Self.ingredientFile()
        XCTAssertTrue(file.source.hasPrefix("USDA FoodData Central"), file.source)
        XCTAssertFalse(file.ingredients.isEmpty)
        var table: [String: IngredientFile.Row] = [:]
        for row in file.ingredients {
            XCTAssertNotNil(row.fdcId, "\(row.id): FDC-Nummer fehlt")
            table[row.id] = row
        }
        for dish in PlanDish.all {
            var sum = (kcal: 0.0, protein: 0.0, carbs: 0.0, fat: 0.0)
            var complete = true
            for ing in dish.ingredients {
                guard let row = table[ing.id] else {
                    XCTFail("\(dish.id): Zutat \(ing.id) fehlt in Ingredients.json")
                    complete = false
                    continue
                }
                sum.kcal += row.kcal * ing.grams / 100
                sum.protein += row.protein * ing.grams / 100
                sum.carbs += row.carbs * ing.grams / 100
                sum.fat += row.fat * ing.grams / 100
            }
            guard complete else { continue }
            func near(_ value: Double, _ computed: Double) -> Bool { abs(value - computed) <= max(0.02 * computed, 0.5) }
            XCTAssertTrue(near(dish.kcal, sum.kcal), "\(dish.id): \(dish.kcal) kcal, USDA \(Int(sum.kcal.rounded()))")
            XCTAssertTrue(near(dish.protein, sum.protein), "\(dish.id): Eiweiß \(dish.protein), USDA \(sum.protein)")
            XCTAssertTrue(near(dish.carbs, sum.carbs), "\(dish.id): Kohlenhydrate \(dish.carbs), USDA \(sum.carbs)")
            XCTAssertTrue(near(dish.fat, sum.fat), "\(dish.id): Fett \(dish.fat), USDA \(sum.fat)")
        }
    }

    /// P3 Nr. 17: je Mahlzeit elf leichtere Gerichte (vorher drei), je Mahlzeit mehrere ohne Fleisch und Fisch.
    func testElevenLighterDishesPerMealEachWithSomeWithoutMeatOrFish() {
        for slot in PlanDish.Slot.allCases {
            let dishes = lean.filter { $0.slot == slot }
            XCTAssertEqual(dishes.count, 11, "\(slot)")
            XCTAssertTrue(dishes.contains { $0.tags.contains(.vegetarian) }, "\(slot)")
            for dish in dishes {
                XCTAssertTrue(dish.fitsLosing, dish.id)
                XCTAssertTrue((350...600).contains(dish.kcal), dish.id)
            }
        }
    }

    func testOtherGoalsNeverGetTheLighterDishes() {
        for target in stride(from: 1800.0, through: 4000, by: 200) {
            let week = WeekPlan.make(kcalTarget: target, appetite: nil, start: start, excluding: [])
            XCTAssertFalse(week.days.contains { $0.dishes.contains(where: \.lean) }, "\(target)")
        }
    }

    /// Kern der Anforderung: für jedes zulässige Abnehm-Tagesziel trifft der Plan das Ziel genau, nie darüber.
    func testLosingDayNeverAboveTheTargetAndPortionsNeverBelowThreeQuarters() {
        let setups: [PlanSetup] = [PlanSetup(), PlanSetup(maxMinutes: 15), PlanSetup(cheapOnly: true),
                                   PlanSetup(sameEveryDay: true), PlanSetup(seed: 1), PlanSetup(seed: 2)]
        for setup in setups {
            for target in stride(from: 1200.0, through: 3400, by: 10) {
                let week = WeekPlan.make(kcalTarget: target, appetite: nil, start: start, setup: setup, excluding: [],
                                         losing: true)
                for day in week.days {
                    XCTAssertLessThanOrEqual(day.kcal, target + 0.01, "\(target) \(setup)")
                    XCTAssertGreaterThanOrEqual(day.kcal, target - 0.01, "\(target) \(setup)")
                    XCTAssertGreaterThanOrEqual(day.factor, 0.75)
                    XCTAssertLessThanOrEqual(day.factor, WeekPlan.maxLoseFactor)
                    XCTAssertTrue(day.dishes.contains { $0.slot == .lunch } && day.dishes.contains { $0.slot == .dinner })
                }
            }
        }
    }

    func testSnackGoesFirstWhenTheDayIsSmall() throws {
        let week = WeekPlan.make(kcalTarget: 1200, appetite: nil, start: start, excluding: [], losing: true)
        XCTAssertTrue(week.days.allSatisfy { !$0.dishes.contains { $0.slot == .snack } })
        let roomy = WeekPlan.make(kcalTarget: 2200, appetite: nil, start: start, excluding: [], losing: true)
        XCTAssertTrue(roomy.days.allSatisfy { $0.dishes.contains { $0.slot == .snack } })
    }

    /// Echte Abnehm-Pläne über Größe, Gewicht und Geschlecht: Summe nie über dem Ziel, nie unter der Untergrenze.
    func testRealLosePlansStayBetweenFloorAndTarget() {
        let year = Calendar.current.component(.year, from: .now) - 35
        for sex in ["male", "female", "other"] {
            for (height, weight) in [(155.0, 62.0), (165.0, 75.0), (175.0, 95.0), (185.0, 120.0), (195.0, 140.0)] {
                let plan = GainPlan.make(from: OnboardingAnswers(values: [
                    "goal": "lose", "sex": sex, "birthYear": String(year), "height": String(height),
                    "weight": String(weight), "target": String(weight - 8), "activity": "medium", "trainingDays": "2",
                    "edHistory": "no", "loseHealth": LoseHealthCheck.none
                ]))
                guard plan.isLosing else { continue }
                let floor = KcalFloor.kcal(plan: plan, currentKg: weight)
                let week = WeekPlan.make(kcalTarget: plan.kcalTarget, appetite: plan.appetite, start: start,
                                         targetOn: { plan.kcalTarget(on: $0) }, excluding: [], losing: true)
                for day in week.days {
                    XCTAssertLessThanOrEqual(day.kcal, day.target + 0.01, "\(sex) \(height) \(weight)")
                    XCTAssertGreaterThanOrEqual(day.kcal, floor - 0.01, "\(sex) \(height) \(weight)")
                }
            }
        }
    }

    func testPlantOnlyLosingWeekStillHasLunchAndDinner() {
        let excluded: Set<FoodExclusion> = [.meat, .fish, .dairy, .eggs]
        let week = WeekPlan.make(kcalTarget: 1800, appetite: nil, start: start, excluding: excluded, losing: true)
        for day in week.days {
            XCTAssertTrue(day.dishes.allSatisfy { !$0.isExcluded(by: excluded) })
            XCTAssertLessThanOrEqual(day.kcal, 1800.01)
            XCTAssertTrue(day.dishes.contains { $0.slot == .lunch })
        }
    }
}
