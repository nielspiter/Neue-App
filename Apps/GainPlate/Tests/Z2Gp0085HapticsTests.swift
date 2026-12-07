import XCTest
@testable import GainPlate

/// GP-0085 (D255, Stufe 2): Zuordnung Aktion → Haptik. Reine Funktionen, ohne Gerät. Stufe 1 bekommt keine Haptik.
final class Z2Gp0085HapticsTests: XCTestCase {
    private func defaults(stage2: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0085-" + UUID().uuidString)!
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    func testSaveUndoDeleteAreLightInStage2() {
        XCTAssertEqual(Z2Haptics.feedback(for: .save, stage2: true), .light)
        XCTAssertEqual(Z2Haptics.feedback(for: .undo, stage2: true), .light)
        XCTAssertEqual(Z2Haptics.feedback(for: .delete, stage2: true), .light)
    }

    func testNoHapticInStage1() {
        XCTAssertNil(Z2Haptics.feedback(for: .save, stage2: false))
        XCTAssertNil(Z2Haptics.feedback(for: .undo, stage2: false))
        XCTAssertNil(Z2Haptics.feedback(for: .delete, stage2: false))
    }

    func testSwitchOnAndOffThroughDefaults() {
        XCTAssertEqual(Z2Haptics.haptic(for: .save, defaults: defaults(stage2: true)), .light)
        XCTAssertNil(Z2Haptics.haptic(for: .save, defaults: defaults(stage2: false)))
    }

    func testWithoutChoiceFallbackDecides() {
        XCTAssertEqual(Z2Haptics.haptic(for: .delete, defaults: defaults(stage2: nil), fallback: true), .light)
        XCTAssertNil(Z2Haptics.haptic(for: .delete, defaults: defaults(stage2: nil), fallback: false))
    }
}
