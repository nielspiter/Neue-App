import XCTest
@testable import GainPlate

/// GP-0328: Bilanz-Karte Form D „Ein Tagesbalken“; GP-0329: Mahlzeiten-Fassungen in der Vorschau.
final class Z2Gp0328DayBarTests: XCTestCase {
    private func values(protein: Double, carbs: Double, fat: Double, goal: Double = 2_800) -> Z2Balance.Values {
        Z2Balance.Values(goal: goal, eaten: protein * 4 + carbs * 4 + fat * 9, protein: protein, carbs: carbs, fat: fat,
                         proteinGoal: nil, carbsGoal: nil, fatGoal: nil, burned: nil, steps: nil, activities: [],
                         isBudget: false, hasEstimates: false)
    }

    func testMacroSharesOfGoal() {
        let shares = Z2Balance.macroShares(values(protein: 70, carbs: 140, fat: 0))
        XCTAssertEqual(shares.map(\.0), [.protein, .carbs, .fat])
        XCTAssertEqual(shares[0].1, 280.0 / 2_800, accuracy: 0.0001)
        XCTAssertEqual(shares[1].1, 560.0 / 2_800, accuracy: 0.0001)
        XCTAssertEqual(shares[2].1, 0)
        let over = Z2Balance.macroShares(values(protein: 300, carbs: 500, fat: 100))
        XCTAssertEqual(over.map(\.1).reduce(0, +), 1, accuracy: 0.0001, "zusammen höchstens das ganze Ziel")
        XCTAssertTrue(Z2Balance.macroShares(values(protein: 10, carbs: 10, fat: 10, goal: 0)).isEmpty)
    }

    func testFormDSelectable() {
        XCTAssertEqual(Z2Balance.Variant(rawValue: "d"), .d)
        let suite = "gp328-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertEqual(Z2Balance.variant(defaults: d), .a, "ab Werk weiter Form A")
    }

    func testMealsVariants() {
        let suite = "gp329-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertEqual(Z2PreviewFlags.mealsVariant(defaults: d), .standard)
        XCTAssertFalse(Z2PreviewFlags.meals(defaults: d))
        d.set(true, forKey: Z2PreviewFlags.mealsKey)
        XCTAssertEqual(Z2PreviewFlags.mealsVariant(defaults: d), .rank1, "früherer Schalter zählt als Platz 1")
        d.set(Z2PreviewFlags.MealsVariant.rank2.rawValue, forKey: Z2PreviewFlags.mealsVariantKey)
        XCTAssertEqual(Z2PreviewFlags.mealsVariant(defaults: d), .rank2)
        XCTAssertTrue(Z2PreviewFlags.meals(defaults: d), "Balken auch in Platz 2")
    }
}
