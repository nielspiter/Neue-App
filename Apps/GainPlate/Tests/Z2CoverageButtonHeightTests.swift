import XCTest
@testable import GainPlate

/// GP-0010 (D188): Schnellwahl-Knöpfe sind auf der neuen Oberfläche mindestens 44 pt hoch.
final class Z2CoverageButtonHeightTests: XCTestCase {
    func testQuickPickMinHeightIsAtLeast44() {
        XCTAssertGreaterThanOrEqual(QuickPickMetrics.minHeight, 44)
    }
}
