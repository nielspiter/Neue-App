import XCTest
@testable import GainPlate

/// DA-0001: Tests für `BudgetFoods.swift` (leichte Ideen) und `WeekPlanDishesLight.swift` (weitere leichte Gerichte).
/// Nur Eigenschaften, keine Texte (der Testlauf ist englisch).
final class Z2CoverageBudgetFoodsTests: XCTestCase {
    func testBudgetRankedEmptyBelowEightyKcal() {
        XCTAssertTrue(FillUpFood.budgetRanked(remainingKcal: 79).isEmpty)
        XCTAssertTrue(FillUpFood.budgetRanked(remainingKcal: 0).isEmpty)
        XCTAssertTrue(FillUpFood.budgetRanked(remainingKcal: -50).isEmpty)
    }

    func testBudgetRankedAllFitIntoRemainder() {
        let ranked = FillUpFood.budgetRanked(remainingKcal: 200)
        for food in ranked { XCTAssertLessThanOrEqual(food.kcal, 200) }
    }

    func testBudgetRankedSortedByProteinDensity() {
        let ranked = FillUpFood.budgetRanked(remainingKcal: 2000)
        let densities = ranked.map { $0.protein / $0.kcal }
        XCTAssertEqual(densities, densities.sorted(by: >))
    }

    func testBudgetRankedRespectsExclusions() {
        let ranked = FillUpFood.budgetRanked(remainingKcal: 2000, excluding: [.dairy])
        let ids = Set(ranked.map(\.id))
        XCTAssertTrue(ids.isDisjoint(with: ["light.skyr", "light.quark", "light.cottage"]))
        let withoutEggs = FillUpFood.budgetRanked(remainingKcal: 2000, excluding: [.eggs]).map(\.id)
        XCTAssertFalse(withoutEggs.contains("light.eggs"))
    }

    func testLightFoodsComeFromKnownIDsAndAreUnique() {
        let known = Set(FillUpFood.lightIDs.map(\.id))
        XCTAssertEqual(Set(FillUpFood.light.map(\.id)).count, FillUpFood.light.count)
        XCTAssertTrue(Set(FillUpFood.light.map(\.id)).isSubset(of: known))
        XCTAssertTrue(Set(FillUpFood.lightExclusions.keys).isSubset(of: known))
    }

    func testFindResolvesOwnAndLightIDsAndRejectsUnknown() {
        XCTAssertEqual(FillUpFood.find("shake")?.id, "shake")
        if let first = FillUpFood.light.first { XCTAssertEqual(FillUpFood.find(first.id), first) }
        XCTAssertNil(FillUpFood.find("does.not.exist"))
    }

    func testLeanMoreDishesAreLeanWithUniqueIDs() {
        XCTAssertFalse(PlanDish.leanMore.isEmpty)
        let ids = PlanDish.leanMore.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
        for dish in PlanDish.leanMore {
            XCTAssertTrue(dish.lean, dish.id)
            XCTAssertGreaterThanOrEqual(dish.kcal, 350, dish.id)
            XCTAssertLessThanOrEqual(dish.kcal, 600, dish.id)
            XCTAssertFalse(dish.ingredients.isEmpty, dish.id)
        }
    }

    func testLeanMoreSideTablesMatchDishes() {
        let ids = Set(PlanDish.leanMore.map(\.id))
        XCTAssertTrue(PlanDish.leanMoreCheapIDs.isSubset(of: ids))
        XCTAssertEqual(Set(PlanDish.leanMoreMinutes.keys), ids)
        XCTAssertEqual(Set(PlanDish.leanMoreStepCounts.keys), ids)
        for steps in PlanDish.leanMoreStepCounts.values { XCTAssertTrue((3...5).contains(steps)) }
        for minutes in PlanDish.leanMoreMinutes.values { XCTAssertGreaterThan(minutes, 0) }
    }
}
