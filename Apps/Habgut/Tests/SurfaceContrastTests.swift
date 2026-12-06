import XCTest
@testable import Habgut

/// Paket HG-0003: Gestaltungswerte der nahen Fassung. Alle Schrift-Flächen-Paare hell und dunkel mindestens 4,5:1 (WCAG AA).
final class SurfaceContrastTests: XCTestCase {
    private func linear(_ channel: UInt32) -> Double {
        let value = Double(channel) / 255
        return value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
    }

    private func luminance(_ hex: UInt32) -> Double {
        0.2126 * linear((hex >> 16) & 0xFF) + 0.7152 * linear((hex >> 8) & 0xFF) + 0.0722 * linear(hex & 0xFF)
    }

    private func ratio(_ first: UInt32, _ second: UInt32) -> Double {
        let high = max(luminance(first), luminance(second))
        let low = min(luminance(first), luminance(second))
        return (high + 0.05) / (low + 0.05)
    }

    private let minimum = 4.5

    func testRatioFormula() {
        XCTAssertEqual(ratio(0x000000, 0xFFFFFF), 21, accuracy: 0.01)
        XCTAssertEqual(ratio(0x2B4C7E, 0xFFFFFF), 8.61, accuracy: 0.01)
    }

    func testAllTextColorsReachAA() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            XCTAssertGreaterThanOrEqual(style.textPairs.count, 20)
            for pair in style.textPairs {
                XCTAssertGreaterThanOrEqual(ratio(pair.text.light, pair.on.light), minimum, "\(pair.name) hell")
                XCTAssertGreaterThanOrEqual(ratio(pair.text.dark, pair.on.dark), minimum, "\(pair.name) dunkel")
            }
        }
    }

    /// Eigene Farben aus App-Symbol und Theme: Tintenblau für den Hauptknopf, Messing für „Hinzufügen“.
    /// Nie-Liste: Blau nicht als einzige Handlungsfarbe.
    func testAccentIsHabgutInkAndBrass() {
        let style = SurfaceStyle.current
        XCTAssertEqual(style.accent.light, 0x2B4C7E)
        XCTAssertEqual(style.brass.light, 0xB8893B)
        XCTAssertEqual(style.primaryButtonFill, style.accent)
        XCTAssertEqual(style.addButtonFill, style.brass)
        XCTAssertNotEqual(style.addButtonFill, style.accent)
    }

    /// Nie-Liste: Ablauf-Warnung nicht rot. Warnfarbe ist Ocker (Rot vor Grün vor Blau, deutlich Grün-Anteil).
    func testWarningIsNotRed() {
        let style = SurfaceStyle.current
        for hex in [style.warningText.light, style.warningText.dark, style.warningTextOnTint.light, style.warningTextOnTint.dark] {
            let red = (hex >> 16) & 0xFF, green = (hex >> 8) & 0xFF, blue = hex & 0xFF
            XCTAssertGreaterThan(red, green)
            XCTAssertGreaterThan(green, blue)
            XCTAssertGreaterThan(Double(green), Double(red) * 0.45, String(format: "%06X zu rot", hex))
        }
    }

    func testShapesAndSpacing() {
        let style = SurfaceStyle.current
        XCTAssertEqual(style.cardRadius, 14)
        XCTAssertEqual(style.buttonShape, .capsule)
        XCTAssertGreaterThanOrEqual(style.buttonHeight, 44)
        XCTAssertEqual(style.spacing.scale, style.spacing.scale.sorted())
        XCTAssertEqual(Set(style.spacing.scale).count, 5)
        XCTAssertEqual(SurfaceStyle.stage2, SurfaceStyle.stage1)
    }
}
