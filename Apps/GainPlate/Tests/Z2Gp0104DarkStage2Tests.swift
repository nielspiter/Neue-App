import XCTest
import SwiftUI
import UIKit
@testable import GainPlate

/// GP-0104 (D274): Dunkler Modus Stufe 2. Jede Farbe aus `SurfaceStyle.stage2` hat eine eigene Dunkel-Fassung
/// (über `UITraitCollection` aufgelöst, ohne Oberfläche), und der Kartenrand ist im Dunkeln sichtbar, aber ruhig
/// (seit GP-0121 Schatten statt Rand; siehe `testDarkBorderVisibleButCalm`).
final class Z2Gp0104DarkStage2Tests: XCTestCase {
    private func rgb(_ color: SurfaceColor, dark: Bool) -> [CGFloat] {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        let resolved = UIColor(color.color).resolvedColor(with: traits)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        return [r, g, b]
    }

    private func luminance(_ color: SurfaceColor) -> Double {
        let c = rgb(color, dark: true).map { v -> Double in
            let d = Double(v)
            return d <= 0.03928 ? d / 12.92 : pow((d + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
    }

    private func darkRatio(_ a: SurfaceColor, _ b: SurfaceColor) -> Double {
        let x = luminance(a), y = luminance(b)
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    private var allColors: [(String, SurfaceColor)] {
        let s = SurfaceStyle.stage2
        return [("background", s.background), ("card", s.card), ("cardBorder", s.cardBorder),
                ("primaryButtonFill", s.primaryButtonFill), ("primaryButtonText", s.primaryButtonText),
                ("secondaryButtonFill", s.secondaryButtonFill), ("secondaryButtonText", s.secondaryButtonText),
                ("primaryText", s.primaryText), ("secondaryText", s.secondaryText),
                ("secondaryTextOnTint", s.secondaryTextOnTint), ("kcalAccent", s.kcalAccent),
                ("proteinAccent", s.proteinAccent), ("carbsAccent", s.carbsAccent), ("fatAccent", s.fatAccent)]
    }

    func testEveryStage2ColorHasOwnDarkVersion() {
        XCTAssertEqual(allColors.count, 14)
        for (name, color) in allColors {
            XCTAssertNotEqual(color.light, color.dark, "\(name): Dunkel-Fassung gleich Hell-Fassung")
            XCTAssertNotEqual(rgb(color, dark: false), rgb(color, dark: true), "\(name): aufgelöst gleich")
        }
    }

    /// GP-0121 (Entscheidung Niels 6.12.2026, ersetzt D274): Karten haben in Stufe 2 wieder Schatten statt Rand, das Grau
    /// `cardBorder` ist wie in Stufe 1 (dient nur noch als Kapsel-Fläche und Nebenknopf-Linie). Geprüft wird: Ist ein Rand an,
    /// gilt weiter „sichtbar, aber ruhig“ (1,5 bis 2,5); ohne Rand muss das Grau von Karte und Grund unterscheidbar bleiben.
    func testDarkBorderVisibleButCalm() {
        let s = SurfaceStyle.stage2
        let onCard = darkRatio(s.cardBorder, s.card)
        let onBackground = darkRatio(s.cardBorder, s.background)
        if s.cardStyle.border {
            XCTAssertGreaterThanOrEqual(onCard, 1.5, "Rand auf Karte sichtbar")
            XCTAssertGreaterThanOrEqual(onBackground, 1.5, "Rand auf Grund sichtbar")
            XCTAssertLessThanOrEqual(onCard, 2.5, "Rand ruhig, nicht grell")
            XCTAssertLessThanOrEqual(onBackground, 2.5)
        } else {
            XCTAssertEqual(s.cardBorder, SurfaceStyle.stage1.cardBorder, "Grau wie Stufe 1")
            XCTAssertGreaterThanOrEqual(onCard, 1.3, "Kapselgrau auf Karte unterscheidbar")
            XCTAssertGreaterThanOrEqual(onBackground, 1.3, "Kapselgrau auf Grund unterscheidbar")
            XCTAssertLessThanOrEqual(onCard, 2.5, "ruhig, nicht grell")
            XCTAssertLessThanOrEqual(onBackground, 2.5)
        }
    }

    func testStage1DarkBorderUnchanged() {
        XCTAssertEqual(SurfaceStyle.stage1.cardBorder, SurfaceColor(light: 0xE5E5EA, dark: 0x38383A))
    }
}
