import XCTest
@testable import GainPlate

/// GP-0330/GP-0331: Bilanz-Karte Formen E (Zonen) und F (Rechenzeile) in der Vorschau; ab Werk Form A.
final class Z2Gp0330BalanceFormsTests: XCTestCase {
    private func values(eaten: Double, goal: Double = 2_000, budget: Bool = false) -> Z2Balance.Values {
        Z2Balance.Values(goal: goal, eaten: eaten, protein: 0, carbs: 0, fat: 0, proteinGoal: nil, carbsGoal: nil,
                         fatGoal: nil, burned: nil, steps: nil, activities: [], isBudget: budget, hasEstimates: false)
    }

    func testZoneFollowsStateRule() {
        let zone = Z2Balance.targetZone(values(eaten: 0))
        XCTAssertEqual(zone?.low ?? 0, 1_900, accuracy: 0.01, "95 %")
        XCTAssertEqual(zone?.high ?? 0, 2_300, accuracy: 0.01, "115 % beim Aufbau")
        XCTAssertEqual(Z2Balance.targetZone(values(eaten: 0, budget: true))?.high ?? 0, 2_100, accuracy: 0.01, "105 %")
        XCTAssertNil(Z2Balance.targetZone(values(eaten: 0, goal: 0)))
    }

    func testToZone() {
        let toGo = Z2Balance.toZone(values(eaten: 900))
        XCTAssertEqual(toGo?.low ?? 0, 1_000, accuracy: 0.01)
        XCTAssertEqual(toGo?.high ?? 0, 1_400, accuracy: 0.01)
        XCTAssertNil(Z2Balance.toZone(values(eaten: 2_000)), "schon im Ziel")
        // Zone und Zustand passen zusammen.
        XCTAssertEqual(Z2Balance.state(eaten: 1_899, goal: 2_000, isBudget: false), .under)
        XCTAssertEqual(Z2Balance.state(eaten: 1_900, goal: 2_000, isBudget: false), .inTarget)
    }

    func testFormsSelectable() {
        XCTAssertEqual(Z2Balance.Variant(rawValue: "e"), .e)
        XCTAssertEqual(Z2Balance.Variant(rawValue: "f"), .f)
        XCTAssertEqual(Z2Balance.Variant.allCases.count, 6)
    }
}
