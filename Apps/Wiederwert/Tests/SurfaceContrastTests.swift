import XCTest
@testable import Wiederwert

/// Paket WW-0002: Gestaltungswerte der nahen Fassung. Alle Textfarben hell und dunkel mindestens 4,5:1 (WCAG AA).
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
        XCTAssertEqual(ratio(0x5B3DF5, 0xFFFFFF), 6.12, accuracy: 0.01)
    }

    func testAllTextColorsReachAA() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            XCTAssertGreaterThanOrEqual(style.textPairs.count, 13)
            for pair in style.textPairs {
                XCTAssertGreaterThanOrEqual(ratio(pair.text.light, pair.on.light), minimum, "\(pair.name) hell")
                XCTAssertGreaterThanOrEqual(ratio(pair.text.dark, pair.on.dark), minimum, "\(pair.name) dunkel")
            }
        }
    }

    /// Violett als Akzent (Farbe des App-Symbols), kein Grün oder Türkis der Plattformen.
    func testAccentIsWiederwertViolet() {
        let style = SurfaceStyle.current
        XCTAssertEqual(style.accent.light, 0x5B3DF5)
        XCTAssertEqual(style.primaryButtonFill, style.accent)
        for hex in [style.accent.light, style.accent.dark] {
            let red = (hex >> 16) & 0xFF, green = (hex >> 8) & 0xFF, blue = hex & 0xFF
            XCTAssertGreaterThan(blue, green)
            XCTAssertGreaterThan(red, green)
        }
    }

    func testShapesAndSpacing() {
        let style = SurfaceStyle.current
        XCTAssertEqual(style.cardRadius, 16)
        XCTAssertEqual(style.buttonShape, .rounded)
        XCTAssertGreaterThanOrEqual(style.buttonHeight, 44)
        XCTAssertEqual(style.spacing.scale, style.spacing.scale.sorted())
        XCTAssertEqual(Set(style.spacing.scale).count, 5)
        XCTAssertEqual(SurfaceStyle.stage2, SurfaceStyle.stage1)
    }
}
