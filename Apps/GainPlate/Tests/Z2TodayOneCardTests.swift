import XCTest
@testable import GainPlate

final class Z2TodayOneCardTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        let name = "test.z2TodayOneCard.\(UUID().uuidString)"
        return try XCTUnwrap(UserDefaults(suiteName: name))
    }

    func testOffByDefault() throws {
        let d = try suite()
        XCTAssertFalse(Z2TodayOneCard.isOn(defaults: d, fallback: false))
        XCTAssertFalse(Z2TodayOneCard.isOn(defaults: d, fallback: true))
    }

    func testNeedsStage2AndArgument() throws {
        let d = try suite()
        d.set("YES", forKey: Z2TodayOneCard.defaultsKey)
        XCTAssertFalse(Z2TodayOneCard.isOn(defaults: d, fallback: false), "Stufe 1: nie")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2TodayOneCard.isOn(defaults: d, fallback: false))
        d.set(false, forKey: Z2TodayOneCard.defaultsKey)
        XCTAssertFalse(Z2TodayOneCard.isOn(defaults: d, fallback: false), "Stufe 2 ohne Argument: nie")
    }

    func testSections() {
        XCTAssertEqual(Z2TodayOneCard.sections(showsWater: true, open: false), [.first])
        XCTAssertEqual(Z2TodayOneCard.sections(showsWater: false, open: true), [.first, .micro])
        XCTAssertEqual(Z2TodayOneCard.sections(showsWater: true, open: true), [.first, .micro, .water])
    }

    func testOpenKeyIsCleared() {
        XCTAssertTrue(NewSurfacePrefs.allKeys.contains(Z2TodayOneCard.openKey))
    }
}
