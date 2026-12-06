import XCTest
@testable import GainPlate

/// GP-0045 (D215): Mengen-Blatt Stufe 2, Schnellwahl weniger/passt/mehr und Summe als reine Funktion.
final class Z2Gp0045ItemAmountsTests: XCTestCase {
    private func item(_ name: String, grams: Double, kcal: Double) -> MealItem {
        MealItem(name: name, grams: grams, kcal: kcal, protein: kcal / 20, carbs: kcal / 10, fat: kcal / 30)
    }

    func testNudgeFactorsAndRounding() {
        XCTAssertEqual(Z2ItemAmounts.nudged(100, step: .less), 75)
        XCTAssertEqual(Z2ItemAmounts.nudged(100, step: .fits), 100)
        XCTAssertEqual(Z2ItemAmounts.nudged(100, step: .more), 125)
        XCTAssertEqual(Z2ItemAmounts.nudged(122, step: .fits), 122, "passt rundet nicht")
        XCTAssertEqual(Z2ItemAmounts.nudged(122, step: .less), 90)   // 91,5 -> 90
        XCTAssertEqual(Z2ItemAmounts.nudged(122, step: .more), 155)  // 152,5 -> 155 (halbe Werte nach oben)
    }

    func testNudgeBounds() {
        XCTAssertEqual(Z2ItemAmounts.nudged(6, step: .less), 5, "nie unter 5 g")
        XCTAssertEqual(Z2ItemAmounts.nudged(5000, step: .more), 5000, "nie über 5000 g")
        XCTAssertEqual(Z2ItemAmounts.nudged(0, step: .more), 0)
        XCTAssertEqual(Z2ItemAmounts.nudged(-3, step: .less), -3)
        XCTAssertEqual(Z2ItemAmounts.nudged(.infinity, step: .more), .infinity)
    }

    func testEditIsRelativeToOriginalAndFitsResets() {
        XCTAssertEqual(Z2ItemAmounts.edit(original: 100, step: .more), 125)
        XCTAssertNil(Z2ItemAmounts.edit(original: 100, step: .fits))
        XCTAssertNil(Z2ItemAmounts.edit(original: 0, step: .more))
        XCTAssertNil(Z2ItemAmounts.edit(original: 5, step: .less), "5 g bleiben 5 g")
    }

    func testSelection() {
        XCTAssertEqual(Z2ItemAmounts.selection(original: 100, edit: nil), .fits)
        XCTAssertEqual(Z2ItemAmounts.selection(original: 100, edit: 75), .less)
        XCTAssertEqual(Z2ItemAmounts.selection(original: 100, edit: 125), .more)
        XCTAssertNil(Z2ItemAmounts.selection(original: 100, edit: 90), "eigene Gramm: keine Wahl markiert")
    }

    func testTotalWithoutChangesSumsAllItems() {
        let items = [item("Reis", grams: 150, kcal: 200), item("Huhn", grams: 100, kcal: 165)]
        let sum = Z2ItemAmounts.total(items: items, edits: [:], excluded: [], amount: 1)
        XCTAssertEqual(sum.grams, 250, accuracy: 0.001)
        XCTAssertEqual(sum.kcal, 365, accuracy: 0.001)
        XCTAssertEqual(sum.protein, 18.25, accuracy: 0.001)
    }

    func testTotalFollowsEditsExclusionAndAmount() {
        let items = [item("Reis", grams: 150, kcal: 200), item("Huhn", grams: 100, kcal: 160), item("Soße", grams: 50, kcal: 80)]
        let more = Z2ItemAmounts.edit(original: 100, step: .more)
        XCTAssertEqual(more, 125)
        let sum = Z2ItemAmounts.total(items: items, edits: [1: 125], excluded: [2], amount: 0.5)
        XCTAssertEqual(sum.grams, (150 + 125) * 0.5, accuracy: 0.001)
        XCTAssertEqual(sum.kcal, (200 + 200) * 0.5, accuracy: 0.001, "Huhn 160 kcal * 1,25 = 200")
    }

    func testTotalEqualsSumOfScaledItems() {
        let items = [item("A", grams: 80, kcal: 120), item("B", grams: 120, kcal: 90)]
        let edits: [Int: Double] = [0: Z2ItemAmounts.nudged(80, step: .less), 1: Z2ItemAmounts.nudged(120, step: .more)]
        let scaled = ItemGrams.apply(edits, to: items)
        let sum = Z2ItemAmounts.total(items: items, edits: edits, excluded: [], amount: 1)
        XCTAssertEqual(sum.kcal, scaled.reduce(0) { $0 + $1.kcal }, accuracy: 0.001)
        XCTAssertEqual(sum.grams, scaled.reduce(0) { $0 + $1.grams }, accuracy: 0.001)
    }

    func testTotalEdgeCases() {
        XCTAssertEqual(Z2ItemAmounts.total(items: [], edits: [:], excluded: [], amount: 1), .zero)
        let items = [item("A", grams: 100, kcal: 100)]
        XCTAssertEqual(Z2ItemAmounts.total(items: items, edits: [:], excluded: [0], amount: 1), .zero)
        XCTAssertEqual(Z2ItemAmounts.total(items: items, edits: [:], excluded: [], amount: 0), .zero)
    }

    func testStage2OnlyThroughSurfaceStyle() {
        let on = UserDefaults(suiteName: "gp0045.on")!, off = UserDefaults(suiteName: "gp0045.off")!
        on.removePersistentDomain(forName: "gp0045.on"); off.removePersistentDomain(forName: "gp0045.off")
        on.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        off.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(Z2ItemAmounts.isStage2(defaults: on), NewSurface.isOn(defaults: on))
        XCTAssertFalse(Z2ItemAmounts.isStage2(defaults: off))
    }

    func testTextsExistInBothLanguages() {
        for key in ["s2.items.less", "s2.items.fits", "s2.items.more", "s2.items.sum"] {
            XCTAssertNotEqual(T(key), key)
            XCTAssertFalse(T(key).localizedCaseInsensitiveContains("ca."))
        }
    }
}
