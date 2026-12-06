import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// Etappe 2 (Gestaltung): Die Regeln aus `Sources/Design/GPStyle.swift` gelten an einer Stelle und widersprechen sich nicht.
/// Orange nur für die Hauptaktion, je Nährwert genau eine Farbe, vier Textrollen, Raster 16/8/12/24, Radien 16/12/8.
final class DesignSystemTests: XCTestCase {

    // MARK: Akzentfarbe und Thema

    func testThemeUsesStrictDesignWithCalmBar() {
        XCTAssertEqual(Recipe.theme.system, .premium)
        XCTAssertEqual(Recipe.theme.layout.shell, .quiet)
        XCTAssertEqual(Recipe.theme.layout.paywall, .calm)
        XCTAssertEqual(Recipe.theme.buttonFill, .solid, "Keine Verläufe auf Tasten")
        XCTAssertEqual(Recipe.theme.cornerRadius, GPRadius.card)
    }

    func testWhiteTextOnAccentIsReadable() {
        let contrast: Double = Theme.contrast(Recipe.theme.accent, Recipe.theme.onAccent)
        XCTAssertGreaterThanOrEqual(contrast, 4.5)
        XCTAssertGreaterThanOrEqual(Theme.contrast(Color(hex: GPColor.accentHex), .white), 4.5)
    }

    // MARK: Nährwert-Farben

    func testEachNutrientHasItsOwnColor() {
        let light: [UInt32] = GPNutrient.allCases.map(\.lightHex)
        let dark: [UInt32] = GPNutrient.allCases.map(\.darkHex)
        XCTAssertEqual(Set(light).count, GPNutrient.allCases.count)
        XCTAssertEqual(Set(dark).count, GPNutrient.allCases.count)
        // Untereinander klar verschieden im Farbton (kcal ist das ruhige Schiefergrau, darum nur die drei bunten).
        let colored: [GPNutrient] = [.protein, .carbs, .fat]
        for first in colored {
            for second in colored where first != second {
                XCTAssertGreaterThan(GPColor.hueDistance(first.lightHex, second.lightHex), 40, "\(first) und \(second)")
            }
        }
    }

    func testNoNutrientColorIsOrange() {
        for nutrient in GPNutrient.allCases {
            let farFromAccent: Bool = GPColor.hueDistance(nutrient.lightHex, GPColor.accentHex) >= 40
            let calmGrey: Bool = GPColor.saturation(nutrient.lightHex) < 0.5
            XCTAssertTrue(farFromAccent || calmGrey, "\(nutrient) darf nicht wie die Akzentfarbe aussehen")
        }
        XCTAssertGreaterThanOrEqual(GPColor.hueDistance(GPData.weightLightHex, GPColor.accentHex), 40)
    }

    func testNutrientColorsAreVisibleOnCardsInLightAndDark() {
        for nutrient in GPNutrient.allCases {
            XCTAssertGreaterThanOrEqual(Theme.contrast(Color(hex: nutrient.lightHex), .white), 3, "\(nutrient) hell")
            XCTAssertGreaterThanOrEqual(Theme.contrast(Color(hex: nutrient.darkHex), Color(hex: 0x1C1C1E)), 3, "\(nutrient) dunkel")
        }
    }

    func testNutrientMappingIsTheSameEverywhere() {
        for nutrient in InsightNutrient.allCases {
            XCTAssertEqual(GPNutrient(nutrient).rawValue, nutrient.rawValue)
        }
        XCTAssertEqual(GPNutrient(WeekBars.Nutrient.kcal), .kcal)
        XCTAssertEqual(GPNutrient(WeekBars.Nutrient.protein), .protein)
        XCTAssertEqual(GPNutrient(WeekBars.Nutrient.carbs), .carbs)
        XCTAssertEqual(GPNutrient(WeekBars.Nutrient.fat), .fat)
        XCTAssertEqual(WeekBars.Nutrient.allCases.count, GPNutrient.allCases.count)
        XCTAssertEqual(InsightNutrient.allCases.count, GPNutrient.allCases.count)
    }

    func testNutrientTitlesAreTheMacroTexts() {
        XCTAssertEqual(GPNutrient.kcal.title, T("macro.kcal"))
        XCTAssertEqual(GPNutrient.protein.title, T("macro.protein"))
        XCTAssertEqual(GPNutrient.carbs.title, T("macro.carbs"))
        XCTAssertEqual(GPNutrient.fat.title, T("macro.fat"))
    }

    // MARK: Raster und Textrollen

    func testSpacingAndRadiiFollowTheGuide() {
        XCTAssertEqual(GPSpace.outer, PremiumMetrics.outer)
        XCTAssertEqual(GPSpace.tight, PremiumMetrics.tight)
        XCTAssertEqual(GPSpace.row, PremiumMetrics.row)
        XCTAssertEqual(GPSpace.section, PremiumMetrics.section)
        XCTAssertEqual(GPSpace.unitGap, PremiumMetrics.unitGap)
        XCTAssertEqual(GPRadius.all, [PremiumMetrics.cardRadius, PremiumMetrics.buttonRadius, PremiumMetrics.tagRadius])
        XCTAssertEqual(Set(GPRadius.all).count, 3, "Höchstens drei Eckenradien")
    }

    func testExactlyFourTextRoles() {
        XCTAssertEqual(GPText.allCases.count, 4)
        XCTAssertEqual(GPText.allCases.filter(\.isSecondary), [.caption])
    }

    // MARK: Rechenhilfen

    func testHueMath() {
        XCTAssertEqual(GPColor.hue(0xFF0000), 0, accuracy: 0.5)
        XCTAssertEqual(GPColor.hue(0x00FF00), 120, accuracy: 0.5)
        XCTAssertEqual(GPColor.hue(0x0000FF), 240, accuracy: 0.5)
        XCTAssertEqual(GPColor.hue(0x808080), 0, accuracy: 0.5)
        XCTAssertEqual(GPColor.hueDistance(0xFF0000, 0xFF00FF), 60, accuracy: 0.5)
        XCTAssertEqual(GPColor.saturation(0x808080), 0, accuracy: 0.001)
    }
}
