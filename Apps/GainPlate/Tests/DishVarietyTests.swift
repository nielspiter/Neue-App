import XCTest
@testable import GainPlate

/// G-43 (2.12.2026): Nach üblichen Ausschlüssen bleiben je Mahlzeit genug verschiedene Gerichte für eine Woche.
/// Gemessen vorher: laktosefrei 1 Frühstück, glutenfrei 0 Frühstück, ohne Fleisch, Fisch, Milch und Ei je Platz höchstens 2.
final class DishVarietyTests: XCTestCase {
    private func count(_ excluded: Set<FoodExclusion>, _ slot: PlanDish.Slot) -> Int {
        PlanDish.all.filter { $0.slot == slot && !$0.isExcluded(by: excluded) }.count
    }

    func testCommonExclusionsKeepAtLeastFourDishesPerMeal() {
        let combos: [Set<FoodExclusion>] = [
            [], [.meat], [.meat, .fish], [.dairy], [.gluten], [.nuts], [.eggs],
            [.meat, .fish, .gluten], [.dairy, .gluten], [.meat, .fish, .dairy, .eggs]
        ]
        for combo in combos {
            for slot in PlanDish.Slot.allCases {
                XCTAssertGreaterThanOrEqual(count(combo, slot), 4, "\(combo.map(\.rawValue).sorted()) \(slot)")
            }
        }
    }

    func testPlantOnlyWeekVariesAndNeverRepeatsTheSameLunchAllWeek() {
        let excluded: Set<FoodExclusion> = [.meat, .fish, .dairy, .eggs]
        let week = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: Date(timeIntervalSince1970: 1_800_000_000),
                                 excluding: excluded)
        XCTAssertEqual(week.days.count, 7)
        XCTAssertTrue(week.days.allSatisfy { $0.dishes.count == 4 })
        let lunches = Set(week.days.compactMap { $0.dishes.first { $0.slot == .lunch }?.id })
        XCTAssertGreaterThanOrEqual(lunches.count, 4)
        XCTAssertTrue(week.days.allSatisfy { $0.dishes.allSatisfy { !$0.isExcluded(by: excluded) } })
    }
}
