import XCTest
@testable import GainPlate

/// D56: Plakette am Kopf des Mengen-Blatts.
final class NewMealSummaryHeaderTests: XCTestCase {
    func testDeltaLabel() {
        XCTAssertNil(NewMealSummaryHeader.deltaLabel(nil))
        XCTAssertNil(NewMealSummaryHeader.deltaLabel(0.4))
        XCTAssertEqual(NewMealSummaryHeader.deltaLabel(38.2), "+38")
        XCTAssertEqual(NewMealSummaryHeader.deltaLabel(-37.6), "\u{2212}38")
    }
}
