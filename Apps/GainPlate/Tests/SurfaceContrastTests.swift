import XCTest
@testable import GainPlate

/// Paket GP-0003: Nebentexte der neuen Oberfläche erreichen hell und dunkel mindestens 4,5:1 (WCAG AA).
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

    func testSecondaryTextOnCardBackgroundAndTint() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            let text = style.secondaryText
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.card.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.card.dark), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.background.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.background.dark), minimum)
        }
    }

    func testDeltaCapsuleTextOnGreyTint() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            let text = style.secondaryTextOnTint
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.cardBorder.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.cardBorder.dark), minimum)
            // Auch auf Karte und Grund weiterhin lesbar.
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.card.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.card.dark), minimum)
        }
    }

    func testPrimaryTextContrast() {
        let style = SurfaceStyle.stage1
        XCTAssertGreaterThanOrEqual(ratio(style.primaryText.light, style.card.light), minimum)
        XCTAssertGreaterThanOrEqual(ratio(style.primaryText.dark, style.card.dark), minimum)
    }
}
