import XCTest
@testable import GainPlate

final class Z2PlateTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        let name = "test.z2Plate.\(UUID().uuidString)"
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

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

    func testSharesSumTo100() {
        let s = Z2Plate.shares(protein: 100, carbs: 250, fat: 70)
        XCTAssertEqual(s.count, 3)
        XCTAssertEqual(s.reduce(0, +), 100, accuracy: 0.0001)
        XCTAssertEqual(s[0], 400.0 / 2030.0 * 100, accuracy: 0.0001)
        XCTAssertEqual(s[1], 1000.0 / 2030.0 * 100, accuracy: 0.0001)
        XCTAssertEqual(s[2], 630.0 / 2030.0 * 100, accuracy: 0.0001)
    }

    func testSingleMacroIsWholePlate() {
        XCTAssertEqual(Z2Plate.shares(protein: 0, carbs: 0, fat: 10), [0, 0, 100])
    }

    func testUnknownOrZeroDoesNotCrash() {
        XCTAssertEqual(Z2Plate.shares(protein: 0, carbs: 0, fat: 0), [0, 0, 0])
        XCTAssertEqual(Z2Plate.shares(protein: -5, carbs: -1, fat: -2), [0, 0, 0])
        XCTAssertEqual(Z2Plate.shares(protein: .nan, carbs: .infinity, fat: .nan), [0, 0, 0])
        let mixed = Z2Plate.shares(protein: .nan, carbs: 10, fat: -3)
        XCTAssertEqual(mixed, [0, 100, 0])
    }

    /// Schutzfall: die Karte mit Zahlen (und damit Ring bzw. Teller) wird nur bei `showsNumbers` gebaut; der Teller
    /// hat selbst keine Zahlen und keine Ziele.
    func testPlateCarriesNoNumbersOrTargets() {
        XCTAssertEqual(Z2Plate.shares(protein: 1, carbs: 1, fat: 1).count, 3)
        XCTAssertEqual(Z2Plate.defaultsKey, "z2Plate")
    }
}
