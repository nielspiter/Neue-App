import XCTest
@testable import GainPlate

/// Paket P2 des Neuaufbaus: zentrale Gestaltungswerte.
@MainActor
final class SurfaceStyleTests: XCTestCase {
    private var styles: [SurfaceStyle] { [SurfaceStyle.stage1, SurfaceStyle.stage2] }

    func testEveryStyleHasEachMacroExactlyOnce() {
        for style in styles {
            XCTAssertEqual(style.macroOrder.count, 3)
            XCTAssertEqual(Set(style.macroOrder), Set(SurfaceMacro.allCases))
        }
    }

    func testRadiiArePositive() {
        for style in styles {
            XCTAssertGreaterThan(style.cardRadius, 0)
            XCTAssertGreaterThan(style.buttonRadius, 0)
        }
    }

    func testSpacingScaleIsIncreasing() {
        for style in styles {
            let scale = style.spacing.scale
            XCTAssertGreaterThan(scale[0], 0)
            for index in 1..<scale.count {
                XCTAssertGreaterThan(scale[index], scale[index - 1])
            }
        }
    }

    func testCurrentIsStage1ForNow() {
        XCTAssertEqual(SurfaceStyle.current, SurfaceStyle.stage1)
    }

    func testMacroAccentsAreDistinct() {
        let style = SurfaceStyle.stage1
        let accents = SurfaceMacro.allCases.map { style.accent(for: $0) }
        XCTAssertEqual(Set(accents.map { $0.light }).count, 3)
    }

    /// Stufe 2 (6.12.2026): ab Werk Stufe 1, mit Schalter Stufe 2.
    func testStage2SwitchSelectsStyle() {
        let defaults = UserDefaults(suiteName: "SurfaceStage2Test")!
        defaults.removePersistentDomain(forName: "SurfaceStage2Test")
        XCTAssertEqual(SurfaceStyle.current(defaults: defaults), SurfaceStyle.stage1)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(SurfaceStyle.current(defaults: defaults), SurfaceStyle.stage2)
        defaults.removePersistentDomain(forName: "SurfaceStage2Test")
    }
}
