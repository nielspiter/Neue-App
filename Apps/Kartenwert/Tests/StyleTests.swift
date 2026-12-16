import XCTest
import UIKit
import SwiftUI
@testable import Kartenwert

/// Tests für den leichten Grundstil (Style.swift): keine eigenen Schriften, Achse des Wertverlaufs, Seltenheitsfelder,
/// Fächer der letzten Seite, Sprach-Kürzel und Kontrast der Handlungsfarben.
@MainActor
final class StyleTests: XCTestCase {
    /// Leichter Grundstil: nur Systemschrift, keine eigenen Schriftdateien mehr im Bundle.
    func testNoCustomFontsBundled() {
        XCTAssertNil(Bundle.main.url(forResource: "EncodeSans-Regular", withExtension: "ttf"))
        XCTAssertNil(Bundle.main.object(forInfoDictionaryKey: "UIAppFonts"))
    }

    /// Wertachse des Verlaufs (Blindtest Claude Runde 5 Nr. 4): beginnt bei 0 (Säulen ab null, nichts übertrieben), reicht
    /// 10 % über den größten Wert und enthält jeden gezeigten Wert.
    func testHistoryAxisStartsAtZeroAndContainsAllValues() {
        let values: [Double] = [980, 1_040, 1_120]
        let domain = ValueHistoryCard.yDomain(values)
        XCTAssertEqual(domain.lowerBound, 0)
        for value in values { XCTAssertTrue(domain.contains(value)) }
        XCTAssertEqual(domain.upperBound, 1_232, accuracy: 0.001)
        XCTAssertEqual(ValueHistoryCard.yDomain([50, 50]).lowerBound, 0)
        XCTAssertTrue(ValueHistoryCard.yDomain([0.4, 2]).contains(2))
        XCTAssertGreaterThan(ValueHistoryCard.yDomain([]).upperBound, 0)
    }

    /// Monatsnamen im Verlauf einheitlich: höchstens drei Buchstaben, ohne Punkt (Blindtest Claude Runde 6, Wert Nr. 4).
    func testHistoryMonthLabelsAreShortWithoutDot() {
        for month in 1...12 {
            let date = Valuation.MonthValue(month: String(format: "2026-%02d", month), value: 0).date
            let label = ValueHistoryCard.monthShort(date)
            XCTAssertFalse(label.contains("."))
            XCTAssertLessThanOrEqual(label.count, 3)
            XCTAssertFalse(label.isEmpty)
        }
    }

    /// Grading-Kosten im Profil als Auswahl (Blindtest Claude Runde 6, Profil Nr. 2): 10 bis 200 € in 5-€-Schritten, der
    /// Richtwert ist dabei.
    func testGradingCostSteps() {
        XCTAssertEqual(ProfileScreen.gradingSteps.first, 10)
        XCTAssertEqual(ProfileScreen.gradingSteps.last, 200)
        XCTAssertEqual(ProfileScreen.gradingSteps.count, 39)
        XCTAssertTrue(ProfileScreen.gradingSteps.contains(Valuation.gradingCost))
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
        // Hauptknöpfe: fast schwarz mit weißer Schrift, im Dunkeln hell mit dunkler Schrift.
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.onFg, KWStyle.fg, light), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.onFg, KWStyle.fg, dark), 4.5)
        // Akzent als Link-Schrift und Zuwachs-Grün als große Zahl bleiben auf dem Grund lesbar.
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.ac, KWStyle.bg, light), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.ac, KWStyle.bg, dark), 4.5)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.gain, KWStyle.card, light), 3)
        XCTAssertGreaterThanOrEqual(contrast(KWStyle.gain, KWStyle.card, dark), 3)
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
