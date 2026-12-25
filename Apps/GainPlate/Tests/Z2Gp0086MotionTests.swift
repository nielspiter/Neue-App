import XCTest
@testable import GainPlate

/// GP-0086 (D256): Ringe und Balken füllen sich in Stufe 2 weich; mit „Bewegung reduzieren“ ohne Animation.
final class Z2Gp0086MotionTests: XCTestCase {
    private func defaults(stage2: Bool?, newSurface: Bool = true) -> UserDefaults {
        let name = "z2gp0086-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        return d
    }

    func testReduceMotionGivesNoAnimation() {
        XCTAssertNil(Z2Motion.fill(reduceMotion: true, stage2: true))
    }

    func testStage2WithoutReduceMotionAnimates() {
        XCTAssertNotNil(Z2Motion.fill(reduceMotion: false, stage2: true))
    }

    func testStage1NeverAnimates() {
        XCTAssertNil(Z2Motion.fill(reduceMotion: false, stage2: false))
        XCTAssertNil(Z2Motion.fill(reduceMotion: true, stage2: false))
    }

    func testStageComesFromSurfaceStyleAndNewSurface() {
        let on = defaults(stage2: true)
        XCTAssertNotNil(Z2Motion.fill(reduceMotion: false, defaults: on))
        XCTAssertNil(Z2Motion.fill(reduceMotion: true, defaults: on))
        XCTAssertNil(Z2Motion.fill(reduceMotion: false, defaults: defaults(stage2: false)))
        XCTAssertEqual(Z2Motion.isStage2(defaults: on), NewSurface.isOn(defaults: on) && SurfaceStyle.isStage2(defaults: on))
    }
}
