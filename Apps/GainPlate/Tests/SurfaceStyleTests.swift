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
        XCTAssertEqual(SurfaceStyle.current(defaults: defaults, fallback: false), SurfaceStyle.stage1)
        XCTAssertEqual(SurfaceStyle.current(defaults: defaults, fallback: true), SurfaceStyle.stage2)
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(SurfaceStyle.current(defaults: defaults, fallback: true), SurfaceStyle.stage1)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(SurfaceStyle.current(defaults: defaults), SurfaceStyle.stage2)
        defaults.removePersistentDomain(forName: "SurfaceStage2Test")
    }

    /// D191: Stufe 1 bleibt unverändert (Fassung 3 gesichert); hier mit festen Werten festgehalten.
    func testStage1ValuesPinned() {
        let style = SurfaceStyle.stage1
        XCTAssertEqual(style.background, SurfaceColor(light: 0xF4F4F6, dark: 0x000000))
        XCTAssertEqual(style.card, SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E))
        XCTAssertEqual(style.cardBorder, SurfaceColor(light: 0xE5E5EA, dark: 0x38383A))
        XCTAssertEqual(style.primaryButtonFill, SurfaceColor(light: 0x111111, dark: 0xFFFFFF))
        XCTAssertEqual(style.primaryButtonText, SurfaceColor(light: 0xFFFFFF, dark: 0x111111))
        XCTAssertEqual(style.secondaryButtonFill, SurfaceColor(light: 0xFFFFFF, dark: 0x2C2C2E))
        XCTAssertEqual(style.secondaryButtonText, SurfaceColor(light: 0x111111, dark: 0xFFFFFF))
        XCTAssertEqual(style.primaryText, SurfaceColor(light: 0x111111, dark: 0xFFFFFF))
        XCTAssertEqual(style.secondaryText, SurfaceColor(light: 0x6B6B70, dark: 0xA1A1A6))
        XCTAssertEqual(style.secondaryTextOnTint, SurfaceColor(light: 0x5C5C61, dark: 0xB0B0B5))
        XCTAssertEqual(style.kcalAccent, SurfaceColor(light: 0x111111, dark: 0xFFFFFF))
        XCTAssertEqual(style.proteinAccent, SurfaceColor(light: 0xD9534F, dark: 0xFF7A75))
        XCTAssertEqual(style.carbsAccent, SurfaceColor(light: 0xE0A030, dark: 0xF2B94E))
        XCTAssertEqual(style.fatAccent, SurfaceColor(light: 0x4F7FD9, dark: 0x7FA3F0))
        XCTAssertEqual(style.cardRadius, 20)
        XCTAssertEqual(style.buttonRadius, 28)
        XCTAssertEqual(style.buttonShape, .capsule)
        XCTAssertEqual(style.cardStyle, CardStyle(shadow: true, border: false))
        XCTAssertEqual(style.buttonHeight, 56)
        XCTAssertEqual(style.tileArrangement, .horizontal)
        XCTAssertEqual(style.macroOrder, [.protein, .carbs, .fat])
    }

    /// D191: Stufe 2 hat eigene Werte (Papier, Tiefgrün, Anthrazit, abgerundet-eckig mit Rand), Abstände wie Stufe 1.
    func testStage2ValuesDifferFromStage1() {
        let s1 = SurfaceStyle.stage1
        let s2 = SurfaceStyle.stage2
        XCTAssertEqual(s2.background.light, 0xF6F4EF)
        XCTAssertEqual(s2.background.dark, 0x1C1D20)
        XCTAssertEqual(s2.primaryButtonFill.light, 0x1E4D3A)
        XCTAssertEqual(s2.buttonShape, .rounded)
        XCTAssertEqual(s2.cardStyle, CardStyle(shadow: false, border: true))
        XCTAssertNotEqual(s2.proteinAccent, s1.proteinAccent)
        XCTAssertNotEqual(s2.carbsAccent, s1.carbsAccent)
        XCTAssertNotEqual(s2.fatAccent, s1.fatAccent)
        XCTAssertEqual(Set(SurfaceMacro.allCases.map { s2.accent(for: $0).light }).count, 3)
        XCTAssertEqual(s2.spacing, s1.spacing)
    }

    /// Befund B (6.12.2026): ohne gespeicherte Wahl gilt der Ab-Werk-Wert, gespeichertes „aus“ gewinnt.
    func testIsStage2UsesFallbackOnlyWithoutStoredChoice() {
        let defaults = UserDefaults(suiteName: "IsStage2Test")!
        defaults.removePersistentDomain(forName: "IsStage2Test")
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: defaults, fallback: true))
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: defaults, fallback: false))
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: defaults, fallback: true))
        defaults.removePersistentDomain(forName: "IsStage2Test")
    }
}
