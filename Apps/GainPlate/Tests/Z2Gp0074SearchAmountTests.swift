import XCTest
@testable import GainPlate

/// GP-0074 (D244): Mengen-Blatt im Lebensmittel-Detail der Suche, Summenzeile und Schnellwahl als reine Funktion.
final class Z2Gp0074SearchAmountTests: XCTestCase {
    private func product() -> FoodProduct {
        FoodProduct(id: "4006381333931", name: "Müsli", brand: "Hof", kcal100: 400, protein100: 10, carbs100: 60, fat100: 8,
                    servingGrams: 50)
    }

    func testSumForGivenGrams() {
        let sum = Z2SearchAmount.sum(product: product(), amount: 150)
        XCTAssertEqual(sum.grams, 150)
        XCTAssertEqual(sum.kcal, 600, accuracy: 0.001)
        XCTAssertEqual(sum.protein, 15, accuracy: 0.001)
        XCTAssertEqual(sum.carbs, 90, accuracy: 0.001)
        XCTAssertEqual(sum.fat, 12, accuracy: 0.001)
    }

    func testSumMatchesProductAmount() {
        let p = product()
        let sum = Z2SearchAmount.sum(product: p, amount: 37)
        let a = p.amount(grams: 37)
        XCTAssertEqual(sum.kcal, a.kcal)
        XCTAssertEqual(sum.fat, a.fat)
    }

    func testSumAfterLessAndMore() {
        let p = product()
        let less = Z2SearchAmount.amount(base: 100, step: .less)
        let more = Z2SearchAmount.amount(base: 100, step: .more)
        XCTAssertEqual(less, 75)
        XCTAssertEqual(more, 125)
        XCTAssertEqual(Z2SearchAmount.sum(product: p, amount: less).kcal, 300, accuracy: 0.001)
        XCTAssertEqual(Z2SearchAmount.sum(product: p, amount: more).kcal, 500, accuracy: 0.001)
        XCTAssertEqual(Z2SearchAmount.sum(product: p, amount: more).grams, 125)
    }

    func testNudgesAreRelativeToBaseAndFitsResets() {
        XCTAssertEqual(Z2SearchAmount.amount(base: 50, step: .more), 65)   // 62,5 -> 65
        XCTAssertEqual(Z2SearchAmount.amount(base: 50, step: .less), 40)   // 37,5 -> 40
        XCTAssertEqual(Z2SearchAmount.amount(base: 50, step: .fits), 50)
        XCTAssertEqual(Z2SearchAmount.amount(base: 0, step: .more), 0)
    }

    func testSelection() {
        XCTAssertEqual(Z2SearchAmount.selection(base: 100, amount: 100), .fits)
        XCTAssertEqual(Z2SearchAmount.selection(base: 100, amount: 75), .less)
        XCTAssertEqual(Z2SearchAmount.selection(base: 100, amount: 125), .more)
        XCTAssertNil(Z2SearchAmount.selection(base: 100, amount: 90))
        XCTAssertNil(Z2SearchAmount.selection(base: 100, amount: nil))
    }

    func testEmptyOrInvalidAmountGivesZeroSum() {
        XCTAssertEqual(Z2SearchAmount.sum(product: product(), amount: nil), .zero)
        XCTAssertEqual(Z2SearchAmount.sum(product: product(), amount: 0), .zero)
        XCTAssertEqual(Z2SearchAmount.sum(product: product(), amount: -5), .zero)
    }

    func testStage2OnlyThroughSurfaceStyle() {
        let on = UserDefaults(suiteName: "gp0074.on")!, off = UserDefaults(suiteName: "gp0074.off")!
        on.removePersistentDomain(forName: "gp0074.on"); off.removePersistentDomain(forName: "gp0074.off")
        on.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        off.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(Z2SearchAmount.isOn(defaults: on), NewSurface.isOn(defaults: on))
        XCTAssertFalse(Z2SearchAmount.isOn(defaults: off))
    }
}
