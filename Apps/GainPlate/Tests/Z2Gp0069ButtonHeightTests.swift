import XCTest
@testable import GainPlate

/// GP-0069 (D239): Haupt- und Nebenknöpfe der neuen Oberfläche haben eine gemeinsame Mindesthöhe von 44 pt.
final class Z2Gp0069ButtonHeightTests: XCTestCase {
    func testMinButtonHeightIsAtLeast44() {
        XCTAssertGreaterThanOrEqual(SurfaceStyle.minButtonHeight, 44)
    }

    func testEffectiveHeightOfBothStylesIsAtLeastMinimum() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            XCTAssertGreaterThanOrEqual(style.effectiveButtonHeight, SurfaceStyle.minButtonHeight)
            XCTAssertGreaterThanOrEqual(style.effectiveButtonHeight, 44)
        }
    }

    func testEffectiveHeightLiftsTooSmallValue() {
        var style = SurfaceStyle.stage2
        style.buttonHeight = 30
        XCTAssertEqual(style.effectiveButtonHeight, SurfaceStyle.minButtonHeight)
        style.buttonHeight = 60
        XCTAssertEqual(style.effectiveButtonHeight, 60)
    }
}
