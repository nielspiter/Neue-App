import XCTest
@testable import GainPlate

/// GP-0031 (D203): Foto-Ergebnis Stufe 2, Kontrast der drei Texte (mind. 4,5:1, hell und dunkel) und Abstände.
final class Z2PhotoContrastTests: XCTestCase {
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

    private let style = SurfaceStyle.stage2

    func testHeaderFigureAndHintReachMinimumOnBackgroundAndCard() {
        let texts: [(String, SurfaceColor)] = [
            ("Kopfzeile", Z2PhotoContrast.headerColor(style)),
            ("kcal-Zahl", Z2PhotoContrast.figureColor(style)),
            ("Erklärtext", Z2PhotoContrast.hintColor(style))
        ]
        for (name, color) in texts {
            for fill in [style.background, style.card] {
                XCTAssertGreaterThanOrEqual(ratio(color.light, fill.light), 4.5, "\(name) hell")
                XCTAssertGreaterThanOrEqual(ratio(color.dark, fill.dark), 4.5, "\(name) dunkel")
            }
        }
    }

    func testFigureIsStrongestText() {
        let figure = Z2PhotoContrast.figureColor(style), header = Z2PhotoContrast.headerColor(style)
        XCTAssertGreaterThan(ratio(figure.light, style.background.light), ratio(header.light, style.background.light))
        XCTAssertGreaterThan(ratio(figure.dark, style.background.dark), ratio(header.dark, style.background.dark))
    }

    func testFigureNotDimmedInStage2ButStillDimmedBefore() {
        XCTAssertEqual(Z2PhotoContrast.figureOpacity(questionOpen: true, stage2: true), 1)
        XCTAssertEqual(Z2PhotoContrast.figureOpacity(questionOpen: true, stage2: false), 0.5)
        XCTAssertEqual(Z2PhotoContrast.figureOpacity(questionOpen: false, stage2: false), 1)
    }

    func testBottomClearanceAndChipSpacingOnlyInStage2() {
        XCTAssertEqual(Z2PhotoContrast.bottomPadding(base: 24, stage2: false), 24)
        XCTAssertGreaterThanOrEqual(Z2PhotoContrast.bottomPadding(base: 24, stage2: true), 24 + 32)
        XCTAssertEqual(Z2PhotoContrast.chipSpacing(stage2: false), 8)
        XCTAssertGreaterThanOrEqual(Z2PhotoContrast.chipSpacing(stage2: true), 12)
        XCTAssertGreaterThan(Z2PhotoContrast.chipRowSpacing(stage2: true), Z2PhotoContrast.chipRowSpacing(stage2: false))
    }
}
