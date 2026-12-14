import XCTest
import UIKit
import SwiftUI
@testable import Kartenwert

/// Tests für den Grundstil „Grading-Etikett“ (Style.swift): Schriften im Bundle, Wertband-Skala, Seltenheitsfelder,
/// Fächer der letzten Seite, Sprach-Kürzel und Kontrast der Handlungsfarbe.
@MainActor
final class StyleTests: XCTestCase {
    /// Die Schriften liegen im Bundle und sind über `UIAppFonts` angemeldet (PostScript-Namen wie in `KWStyle`).
    func testFontsAreBundledAndRegistered() {
        for name in [KWStyle.headFont, KWStyle.headBoldFont, KWStyle.textRegular, KWStyle.textMedium, KWStyle.textBold] {
            XCTAssertNotNil(Bundle.main.url(forResource: name, withExtension: "ttf"), "\(name).ttf fehlt im Bundle")
            XCTAssertNotNil(UIFont(name: name, size: 14), "\(name) ist nicht angemeldet")
        }
        XCTAssertNotNil(Bundle.main.url(forResource: "OFL", withExtension: "txt"), "Lizenztext fehlt")
    }

    func testValueBandScaleIsRoundAndAboveTheRange() {
        XCTAssertEqual(ValueBand.scaleTop(for: 1_640), 3_000)
        XCTAssertEqual(ValueBand.scaleTop(for: 550), 1_000)
        XCTAssertEqual(ValueBand.scaleTop(for: 0), 1)
        for value in [0.4, 3, 18, 35, 99, 250, 12_345] {
            XCTAssertGreaterThanOrEqual(ValueBand.scaleTop(for: value), value * 1.5)
        }
    }

    func testRarityUsesOneToFiveCells() {
        XCTAssertEqual(RarityMeter.filledCells(0), 1)
        XCTAssertEqual(RarityMeter.filledCells(0.1), 1)
        XCTAssertEqual(RarityMeter.filledCells(0.55), 3)
        XCTAssertEqual(RarityMeter.filledCells(0.95), 5)
        XCTAssertEqual(RarityMeter.filledCells(2), 5)
    }

    func testLastPageCountMatchesFillLegend() {
        XCTAssertEqual(FolderGrid.lastPageCount(0), 0)
        XCTAssertEqual(FolderGrid.lastPageCount(7), 7)
        XCTAssertEqual(FolderGrid.lastPageCount(9), 9)
        XCTAssertEqual(FolderGrid.lastPageCount(16), 7)
    }

    func testLanguageCodes() {
        XCTAssertEqual(KWStyle.languageCode("Deutsch"), "DE")
        XCTAssertEqual(KWStyle.languageCode("English"), "EN")
        XCTAssertEqual(KWStyle.languageCode("Japanisch"), "JP")
        XCTAssertEqual(KWStyle.languageCode(""), "")
    }

    /// Schrift auf der Handlungsfarbe bleibt hell und dunkel gut lesbar (mindestens 4,5:1).
    func testActionColourContrast() {
        let light = UITraitCollection(userInterfaceStyle: .light)
        let dark = UITraitCollection(userInterfaceStyle: .dark)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.onAc, KWStyle.ac, light), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.onAc, KWStyle.ac, dark), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.fg, KWStyle.card, light), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.mute, KWStyle.bg, light), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.mute, KWStyle.bg, dark), 4.5)
    }

    private func contrast(_ first: Color, _ second: Color, _ traits: UITraitCollection) -> Double {
        func luminance(_ color: Color) -> Double {
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            UIColor(color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            func linear(_ value: CGFloat) -> Double {
                let v = Double(value)
                return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        }
        let a = luminance(first), b = luminance(second)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
