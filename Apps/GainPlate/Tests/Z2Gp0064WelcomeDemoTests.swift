import XCTest
import PhotoCore
@testable import GainPlate

final class Z2Gp0064WelcomeDemoTests: XCTestCase {
    private func suite() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "test.gp64.\(UUID().uuidString)"))
    }

    func testOnlyNewSurfaceAndStage2() throws {
        let d = try suite()
        d.set("YES", forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(WelcomeDemo.isOn(defaults: d), "Stufe 1: keine Vorführung")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(WelcomeDemo.isOn(defaults: d))
        d.set("NO", forKey: NewSurface.defaultsKey)
        XCTAssertFalse(WelcomeDemo.isOn(defaults: d), "alte Oberfläche: keine Vorführung")
    }

    func testReduceMotionShowsFinalImageWithoutMotion() {
        XCTAssertFalse(WelcomeDemo.animates(reduceMotion: true))
        XCTAssertEqual(WelcomeDemo.initialStep(reduceMotion: true), .number)
        XCTAssertTrue(WelcomeDemo.delays(reduceMotion: true).isEmpty)
        for part in WelcomeDemo.Step.allCases {
            XCTAssertTrue(WelcomeDemo.isVisible(part, at: .number))
        }
    }

    func testMotionIsShortAndEndsOnce() {
        XCTAssertEqual(WelcomeDemo.initialStep(reduceMotion: false), .photo)
        let d = WelcomeDemo.delays(reduceMotion: false)
        XCTAssertEqual(d.map(\.step), [.arrow, .number], "einmal von vorn nach hinten, keine Wiederholung")
        XCTAssertLessThan(d.reduce(0) { $0 + $1.after }, 3.0)
        XCTAssertFalse(WelcomeDemo.isVisible(.number, at: .photo))
    }
}
