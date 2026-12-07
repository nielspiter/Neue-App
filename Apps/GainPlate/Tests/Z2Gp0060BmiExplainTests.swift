import XCTest
@testable import GainPlate

/// GP-0060 (D230): BMI-Erklärseite. Bereiche, Markierung, Zugang nur Stufe 2, im Schutzfall ganz aus.
final class Z2Gp0060BmiExplainTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "test.z2Bmi.\(UUID().uuidString)"))
    }

    func testBandBoundaries() {
        XCTAssertEqual(Z2BmiExplain.band(18.4), 0)
        XCTAssertEqual(Z2BmiExplain.band(18.5), 1)
        XCTAssertEqual(Z2BmiExplain.band(24.9), 1)
        XCTAssertEqual(Z2BmiExplain.band(25.0), 2)
        XCTAssertEqual(Z2BmiExplain.band(29.9), 2)
        XCTAssertEqual(Z2BmiExplain.band(30.0), 3)
        XCTAssertEqual(Z2BmiExplain.band(45.0), 3)
        XCTAssertEqual(Z2BmiExplain.band(12.0), 0)
    }

    func testMarkerStaysInsideItsBand() {
        for bmi in [10.0, 15, 17, 18.5, 22, 24.9, 25, 28, 30, 35, 40, 60] {
            let pos = Z2BmiExplain.markerPosition(bmi)
            let b = Z2BmiExplain.band(bmi)
            XCTAssertGreaterThanOrEqual(pos, Double(b) * 0.25, "\(bmi)")
            XCTAssertLessThanOrEqual(pos, Double(b + 1) * 0.25, "\(bmi)")
            XCTAssertTrue((0.0...1.0).contains(pos))
        }
        XCTAssertLessThan(Z2BmiExplain.markerPosition(22), Z2BmiExplain.markerPosition(27))
    }

    func testFourTextsPerRangeAndLimit() {
        XCTAssertEqual(Z2BmiExplain.bandNameKeys.count, 4)
        XCTAssertEqual(Z2BmiExplain.rangeKeys.count, 4)
        XCTAssertEqual(Z2BmiExplain.limitKeys.count, 4)
    }

    func testGatingStage1Stage2AndOld() throws {
        let d = try suite()
        let gate = GateState.normal
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2BmiExplain.isAvailable(gate: gate, defaults: d, fallback: false), "Stufe 1: aus")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2BmiExplain.isAvailable(gate: gate, defaults: d, fallback: false), "Stufe 2: an")
        d.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2BmiExplain.isAvailable(gate: gate, defaults: d, fallback: false), "alte Oberfläche: aus")
    }

    func testFactoryValueCountsWithoutStoredChoice() throws {
        let d = try suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(Z2BmiExplain.isAvailable(gate: .normal, defaults: d, fallback: true))
        XCTAssertFalse(Z2BmiExplain.isAvailable(gate: .normal, defaults: d, fallback: false))
    }

    func testOffInProtectionAndFewNumbers() throws {
        let d = try suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(Z2BmiExplain.isAvailable(gate: state, defaults: d, fallback: false), state.refreshKey)
            XCTAssertFalse(Z2BmiExplain.opensAtStart(gate: state, defaults: d, fallback: false), state.refreshKey)
        }
        XCTAssertFalse(Z2BmiExplain.isAvailable(gate: .fewNumbersOnly, defaults: d, fallback: false))
        XCTAssertTrue(Z2BmiExplain.isAvailable(gate: .littleAppetiteOnly, defaults: d, fallback: false))
    }

    func testStartArgumentNeedsAvailability() throws {
        let d = try suite()
        d.set("YES", forKey: Z2BmiExplain.screenshotKey)
        d.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2BmiExplain.opensAtStart(gate: .normal, defaults: d, fallback: false))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2BmiExplain.opensAtStart(gate: .normal, defaults: d, fallback: false))
    }
}
