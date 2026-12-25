import XCTest
import PhotoCore
@testable import GainPlate

final class Z2PlateTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        let name = "test.z2Plate.\(UUID().uuidString)"
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    private func total(_ s: [Z2Plate.Slice]) -> Double { s.reduce(0) { $0 + $1.fraction } }

    func testOffByDefault() throws {
        let d = try suite()
        XCTAssertFalse(Z2Plate.isOn(defaults: d, fallback: false))
        XCTAssertFalse(Z2Plate.isOn(defaults: d, fallback: true), "auch bei Stufe 2 ab Werk: Ring")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2Plate.isOn(defaults: d, fallback: false), "Stufe 2 ohne Argument: Ring")
    }

    func testNeedsStage2AndArgument() throws {
        let d = try suite()
        d.set("YES", forKey: Z2Plate.defaultsKey)
        XCTAssertFalse(Z2Plate.isOn(defaults: d, fallback: false), "Stufe 1: nie")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2Plate.isOn(defaults: d, fallback: false), "Argument + Stufe 2: Teller")
    }

    func testSlicesSumEqualsRingProgress() {
        let s = Z2Plate.slices(entries: [(.breakfast, 500), (.lunch, 700), (.snack, 300)], targetKcal: 3000)
        XCTAssertEqual(total(s), 1500.0 / 3000.0, accuracy: 0.0001, "Summe = Tagesstand wie der Ring")
        XCTAssertEqual(s.map(\.kind), [.breakfast, .lunch, .snack])
    }

    func testSameSlotIsAddedUp() {
        let s = Z2Plate.slices(entries: [(.lunch, 300), (.lunch, 200)], targetKcal: 1000)
        XCTAssertEqual(s, [Z2Plate.Slice(kind: .lunch, fraction: 0.5)])
    }

    func testEmptyDay() {
        XCTAssertTrue(Z2Plate.slices(entries: [], targetKcal: 2500).isEmpty)
        XCTAssertTrue(Z2Plate.slices(entries: [(.lunch, 0)], targetKcal: 2500).isEmpty)
    }

    func testOverTargetIsFullPlate() {
        let s = Z2Plate.slices(entries: [(.breakfast, 1000), (.dinner, 3000)], targetKcal: 2000)
        XCTAssertEqual(total(s), 1, accuracy: 0.0001)
        XCTAssertEqual(s[0].fraction, 0.25, accuracy: 0.0001)
        XCTAssertEqual(s[1].fraction, 0.75, accuracy: 0.0001)
    }

    func testClockwiseOrderIgnoresInputOrder() {
        let s = Z2Plate.slices(entries: [(.snack, 100), (.dinner, 100), (.breakfast, 100), (.lunch, 100)], targetKcal: 1000)
        XCTAssertEqual(s.map(\.kind), [.breakfast, .lunch, .dinner, .snack])
    }

    func testInvalidValuesDoNotCrash() {
        XCTAssertTrue(Z2Plate.slices(entries: [(.lunch, .nan), (.dinner, -50), (.snack, .infinity)], targetKcal: 2000).isEmpty)
        let zeroTarget = Z2Plate.slices(entries: [(.lunch, 100)], targetKcal: 0)
        XCTAssertEqual(total(zeroTarget), 1, accuracy: 0.0001, "Ziel 0 zählt als 1: Teller voll")
        let nanTarget = Z2Plate.slices(entries: [(.lunch, 100)], targetKcal: .nan)
        XCTAssertEqual(total(nanTarget), 1, accuracy: 0.0001)
        let mixed = Z2Plate.slices(entries: [(.lunch, .nan), (.dinner, 500)], targetKcal: 1000)
        XCTAssertEqual(mixed, [Z2Plate.Slice(kind: .dinner, fraction: 0.5)])
    }

    func testSpokenText() {
        let slices = Z2Plate.slices(entries: [(.breakfast, 500), (.lunch, 700)], targetKcal: 2000)
        let text = Z2Plate.spoken(eatenKcal: 1200, targetKcal: 2000, slices: slices)
        XCTAssertTrue(text.contains(Z2Units.energyNumber(1200)))
        XCTAssertTrue(text.contains(Z2Units.energyNumber(2000)))
        XCTAssertTrue(text.contains(T("z2.group.breakfast") + " " + Z2Units.energyNumber(500)))
        XCTAssertTrue(text.contains(T("z2.group.lunch") + " " + Z2Units.energyNumber(700)))
        let empty = Z2Plate.spoken(eatenKcal: 0, targetKcal: 2000, slices: [])
        XCTAssertTrue(empty.contains(T("s2.plate.empty")))
        XCTAssertFalse(Z2Plate.spoken(eatenKcal: .nan, targetKcal: .nan, slices: []).isEmpty)
    }

    /// Schutzfall: Der Teller sitzt nur in `kcalContent` (Karte mit Zahlen); im Schutzfall baut `kcalCard` die ruhige Karte.
    func testStringsExist() {
        XCTAssertNotEqual(T("s2.plate.a11y"), "s2.plate.a11y")
        XCTAssertNotEqual(T("s2.rings.plate"), "s2.rings.plate")
    }
}
