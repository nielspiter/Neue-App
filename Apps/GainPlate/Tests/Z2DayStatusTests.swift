import XCTest
@testable import GainPlate

final class Z2DayStatusTests: XCTestCase {
    func testReachedThreshold() {
        XCTAssertFalse(NewDayStatus.reached(eaten: 0, target: 2000))
        XCTAssertFalse(NewDayStatus.reached(eaten: 1898, target: 2000), "94,9 %")
        XCTAssertTrue(NewDayStatus.reached(eaten: 1900, target: 2000), "95 %")
        XCTAssertTrue(NewDayStatus.reached(eaten: 2000, target: 2000))
        XCTAssertTrue(NewDayStatus.reached(eaten: 3000, target: 2000), "150 %")
    }

    func testNoTargetNeverReached() {
        XCTAssertFalse(NewDayStatus.reached(eaten: 500, target: 0))
        XCTAssertFalse(NewDayStatus.reached(eaten: 0, target: 0))
        XCTAssertFalse(NewDayStatus.reached(eaten: 500, target: -10))
    }

    func testSymbolOnlyInStage2() {
        XCTAssertNil(NewDayStatus.symbol(reached: true, stage2: false))
        XCTAssertNil(NewDayStatus.symbol(reached: false, stage2: false))
        XCTAssertEqual(NewDayStatus.symbol(reached: true, stage2: true), "checkmark.circle.fill")
        XCTAssertEqual(NewDayStatus.symbol(reached: false, stage2: true), "circle")
    }

    func testProtectionHasNoOverview() {
        XCTAssertFalse(NewDayStatus.isAvailable(showsNumbers: false), "Schutzfall: keine Ziele")
        XCTAssertTrue(NewDayStatus.isAvailable(showsNumbers: true))
    }

    func testStage2OnlyViaCommonQuery() throws {
        let d = try XCTUnwrap(UserDefaults(suiteName: "test.z2DayStatus.\(UUID().uuidString)"))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(NewDayStatus.isStage2(defaults: d))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(NewDayStatus.isStage2(defaults: d))
    }
}
