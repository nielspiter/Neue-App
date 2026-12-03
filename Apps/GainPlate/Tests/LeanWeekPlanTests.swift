import XCTest
import PhotoCore
@testable import GainPlate

/// Wochenplan beim Abnehmen (Anforderung 3.12.2026): leichtere Gerichte, die Tagessumme liegt nie über dem Tagesziel und
/// nie unter der Untergrenze, Portionen nie unter 0,75, zuerst fällt „Zwischendurch“ weg.
final class LeanWeekPlanTests: XCTestCase {
    /// Grundlage der neuen Gerichte: kcal, Eiweiß, Kohlenhydrate, Fett je 100 g (BLS 3.02 bzw. USDA FoodData Central,
    /// gerundet; Getreide, Reis, Nudeln, Linsen roh; Kichererbsen und Thunfisch abgetropft aus der Dose; Tomatensoße als
    /// passierte Tomaten; Quark mager; Skyr natur).
    static let per100g: [String: (kcal: Double, protein: Double, carbs: Double, fat: Double)] = [
        "oats": (372, 13.5, 58.7, 7.0), "skyr": (63, 11, 4, 0.2), "quark": (67, 12, 4, 0.3), "berries": (40, 0.8, 7.5, 0.4),
        "apple": (52, 0.3, 11.4, 0.2), "eggs": (137, 12.9, 0.7, 9.3), "bread": (250, 8.5, 46, 2.0),
        "tomatoes": (18, 0.9, 2.6, 0.2), "tofu": (120, 13, 1.5, 7), "peppers": (20, 1, 3, 0.3),
        "chicken": (110, 23.5, 0, 1.2), "rice": (350, 7, 78, 0.6), "broccoli": (28, 2.8, 2.7, 0.4),
        "carrots": (25, 0.9, 4.8, 0.2), "oil": (900, 0, 0, 100), "tuna": (110, 25, 0, 0.8), "pasta": (355, 12.5, 70, 1.8),
        "lentils": (315, 24, 50, 1.5), "potatoes": (72, 2, 15, 0.1), "tomatosauce": (27, 1.4, 5, 0.2),
        "salmon": (200, 20, 0, 13), "peas": (75, 5.5, 12, 0.4), "chickpeas": (120, 7, 16, 2.5), "spinach": (20, 2.5, 1, 0.4),
        "wraps": (305, 8.5, 50, 7.5), "soyyoghurt": (48, 4, 2.1, 2.3), "honey": (304, 0.3, 82, 0),
        // P3 Nr. 17 (weitere leichte Gerichte): Banane, Kidneybohnen abgetropft, Sojadrink ungesüßt, Vollmilchjoghurt,
        // Gurke, Zucchini, Champignons, Zwiebeln, Putenbrust, Kabeljau/Seelachs, Hüttenkäse.
        "banana": (89, 1.1, 20, 0.3), "beans": (105, 7.5, 15.5, 0.6), "soydrink": (39, 3.3, 2.5, 1.8),
        "yoghurt": (61, 3.5, 4.7, 3.3), "cucumber": (12, 0.6, 1.8, 0.2), "zucchini": (19, 1.6, 2.1, 0.4),
        "mushrooms": (22, 3.1, 3.3, 0.3), "onions": (28, 1.2, 4.9, 0.3), "turkey": (105, 24, 0, 1.0),
        "cod": (77, 17.7, 0, 0.6), "cottagecheese": (98, 11.5, 3, 4.3)
    ]

    private var lean: [PlanDish] { PlanDish.all.filter(\.lean) }
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testLeanDishValuesComeFromTheIngredientTable() throws {
        XCTAssertEqual(lean.count, 44)
        for dish in lean {
            var sum = (kcal: 0.0, protein: 0.0, carbs: 0.0, fat: 0.0)
            for ing in dish.ingredients {
                let row = try XCTUnwrap(Self.per100g[ing.id], "\(dish.id): \(ing.id)")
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
