import XCTest
@testable import GainPlate

/// GP-0082 (D252): Strichcode-Ergebnis in Stufe 2 als dieselbe Karte wie das Foto-Ergebnis; Rechnung und Schalter.
final class Z2Gp0082BarcodeCardTests: XCTestCase {
    private let per100 = NewBarcodeLogic.Per100(kcal: 400, protein: 10, carbs: 60, fat: 8)

    func testStage2OnlyThroughSurfaceStyle() {
        let on = UserDefaults(suiteName: "gp0082.on")!, off = UserDefaults(suiteName: "gp0082.off")!
        on.removePersistentDomain(forName: "gp0082.on"); off.removePersistentDomain(forName: "gp0082.off")
        on.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        off.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(Z2BarcodeResult.isOn(defaults: on), NewSurface.isOn(defaults: on))
        XCTAssertFalse(Z2BarcodeResult.isOn(defaults: off))
    }

    func testBaseIsServingElseHundred() {
        XCTAssertEqual(Z2BarcodeResult.baseGrams(servingGrams: 30), 30)
        XCTAssertEqual(Z2BarcodeResult.baseGrams(servingGrams: nil), 100)
    }

    func testNudgesRelativeToBase() {
        XCTAssertEqual(Z2BarcodeResult.amount(base: 100, step: .less), 75)
        XCTAssertEqual(Z2BarcodeResult.amount(base: 100, step: .fits), 100)
        XCTAssertEqual(Z2BarcodeResult.amount(base: 100, step: .more), 125)
        XCTAssertEqual(Z2BarcodeResult.selection(base: 100, amount: 125), .more)
        XCTAssertNil(Z2BarcodeResult.selection(base: 100, amount: 90))
    }

    func testSumMatchesHeaderValues() {
        let values = NewBarcodeLogic.scaled(per100, grams: 125)
        let sum = Z2BarcodeResult.sum(grams: 125, values: values)
        XCTAssertEqual(sum.grams, 125)
        XCTAssertEqual(sum.kcal, 500, accuracy: 0.001)
        XCTAssertEqual(sum.protein, values.protein)
        XCTAssertEqual(Z2BarcodeResult.sum(grams: nil, values: values), .zero)
        XCTAssertEqual(Z2BarcodeResult.sum(grams: 0, values: values), .zero)
    }

    func testKcalDeltaAgainstBase() {
        let base = NewBarcodeLogic.scaled(per100, grams: 100)
        let more = NewBarcodeLogic.scaled(per100, grams: 125)
        XCTAssertEqual(Z2BarcodeResult.kcalDelta(grams: 125, values: more, baseValues: base) ?? 0, 100, accuracy: 0.001)
        XCTAssertNil(Z2BarcodeResult.kcalDelta(grams: nil, values: more, baseValues: base))
        XCTAssertEqual(Z2BarcodeResult.kcalDelta(grams: 100, values: base, baseValues: base) ?? 1, 0, accuracy: 0.001)
    }
}
