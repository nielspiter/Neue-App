import XCTest
import PhotoCore
@testable import GainPlate

/// Nachprüfung 28.12.2026, N3 und K5: Wochenplan und „Passt zu mir“ treffen das eigene Ziel (höchstens 10 % daneben), sonst
/// steht es da; „Kein Soja“ gilt überall.
final class Nachpruefung28WochenplanTests: XCTestCase {
    /// Zufallszahlen mit festem Startwert: jeder Lauf prüft dieselben Ziele.
    private struct Seeded: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return state ^ (state >> 29)
        }
    }

    private let start = Date(timeIntervalSince1970: 1_798_700_000)

    func testRandomGoalsWithEveryExclusionStayWithinTenPercent() {
        var random = Seeded(state: 28_12_2026)
        let all: [FoodExclusion] = FoodExclusion.allCases
        let setups: [PlanSetup] = [PlanSetup(), PlanSetup(maxMinutes: 15), PlanSetup(cheapOnly: true), PlanSetup(sameEveryDay: true)]
        var days = 0
        for mask in 0..<(1 << all.count) {
            let excluded = Set(all.enumerated().filter { mask & (1 << $0.offset) != 0 }.map(\.element))
            for setup in setups {
                let target: Double = Double.random(in: 1_300...4_500, using: &random).rounded()
                let appetite: String? = mask % 2 == 0 ? nil : "hard"
                let week = WeekPlan.make(kcalTarget: target, appetite: appetite, start: start, setup: setup, excluding: excluded)
                for day in week.days {
                    days += 1
                    XCTAssertEqual(day.dishes.count, 4, "\(excluded)")
                    XCTAssertLessThanOrEqual(abs(day.kcal - target), target * 0.10 + 0.001, "\(target) kcal, \(excluded)")
                    XCTAssertFalse(day.missesTarget)
                    XCTAssertFalse(day.dishes.contains { $0.isExcluded(by: excluded) })
                }
            }
        }
        XCTAssertGreaterThan(days, 3_000)
    }

    func testLowGoalNoLongerGetsTheDoubleAmount() {
        let week = WeekPlan.make(kcalTarget: 1_500, appetite: nil, start: start, excluding: [])
        for day in week.days { XCTAssertLessThanOrEqual(day.kcal, 1_650) }
    }

    func testAMissIsToldInsteadOfHidden() throws {
        let dish = try XCTUnwrap(PlanDish.all.first { $0.id == "berryquark" })
        let small = WeekPlan.Day(date: start, dishes: [dish], factor: WeekPlan.factor(target: 3_000, base: dish.kcal), target: 3_000)
        XCTAssertTrue(small.missesTarget)
        // 220 kcal, Anteil „Zwischendurch“ bei 4.000 kcal: 600. Auch die doppelte Portion reicht nicht.
        XCTAssertEqual(try XCTUnwrap(RecipeFilter.missedShare(for: dish, kcalTarget: 4_000)), 600, accuracy: 0.001)
        XCTAssertNil(RecipeFilter.missedShare(for: dish, kcalTarget: 2_000))
        XCTAssertNotEqual(T("week.missesTarget", "1", "2"), "week.missesTarget")
        XCTAssertNotEqual(T("recipe.missesGoal", "600"), "recipe.missesGoal")
    }

    func testFitsMeHitsTheShareOrSaysSo() {
        for dish in PlanDish.all where !dish.lean {
            for target in stride(from: 1_300.0, through: 4_500, by: 100) {
                let wanted: Double = target * RecipeFilter.share(dish.slot)
                let shown: Double = dish.kcal * RecipeFilter.goalFactor(for: dish, kcalTarget: target)
                let near: Bool = abs(shown - wanted) <= wanted * 0.10
                XCTAssertEqual(near, RecipeFilter.missedShare(for: dish, kcalTarget: target) == nil, "\(dish.id) \(target)")
            }
        }
    }

    func testSoyCanBeExcluded() throws {
        XCTAssertEqual(FoodExclusion.decode("soy"), [.soy])
        XCTAssertNotEqual(FoodExclusion.soy.title, "exclude.soy")
        let soy: Set<String> = ["tofu", "soydrink", "soyyoghurt"]
        let week = WeekPlan.make(kcalTarget: 2_600, appetite: nil, start: start, excluding: [.soy, .dairy, .eggs])
        for day in week.days {
            for dish in day.dishes { XCTAssertTrue(soy.isDisjoint(with: dish.ingredients.map(\.id)), dish.id) }
        }
        XCTAssertTrue(RecipeFilter().apply(excluding: [.soy]).allSatisfy { soy.isDisjoint(with: $0.ingredients.map(\.id)) })
        let curry = try XCTUnwrap(PlanDish.all.first { $0.id == "tofucurry" })
        XCTAssertTrue(curry.tags.contains(.soy), "steht auch im Rezept")
        XCTAssertFalse(RecipeFilter(excluded: [.soy]).apply().contains { $0.id == "tofucurry" })
        XCTAssertTrue(WeekPlan.missingSlots(appetite: nil, excluding: Set(FoodExclusion.allCases)).isEmpty)
    }
}
