import XCTest
import SwiftUI
import UIKit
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
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2, SurfaceStyle.priceTag, SurfaceStyle.orchid, SurfaceStyle.showcase] {
            XCTAssertGreaterThanOrEqual(style.textPairs.count, 13)
            for pair in style.textPairs {
                XCTAssertGreaterThanOrEqual(ratio(pair.text.light, pair.on.light), minimum, "\(pair.name) hell")
                XCTAssertGreaterThanOrEqual(ratio(pair.text.dark, pair.on.dark), minimum, "\(pair.name) dunkel")
            }
        }
    }

    /// Stufe 1: Violett als Akzent (Farbe des App-Symbols), kein Grün oder Türkis der Plattformen.
    /// Seit 14.12.2026 ist „Preisauszeichner“ aktiv (`testPriceTagIsCurrent`); Stufe 1 bleibt als austauschbarer Entwurf.
    func testAccentIsWiederwertViolet() {
        let style = SurfaceStyle.stage1
        XCTAssertEqual(style.accent.light, 0x5B3DF5)
        XCTAssertEqual(style.primaryButtonFill, style.accent)
        for hex in [style.accent.light, style.accent.dark] {
            let red = (hex >> 16) & 0xFF, green = (hex >> 8) & 0xFF, blue = hex & 0xFF
            XCTAssertGreaterThan(blue, green)
            XCTAssertGreaterThan(red, green)
        }
    }

    /// Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026): aktiv, weißer Grund, Karten ohne Rand und Schatten, Hauptknopf tiefschwarz,
    /// Orchidee als Akzent (Rot über Blau über Grün, also weder Kleinanzeigen-Grün noch Vinted-Türkis), Systemschrift.
    func testShowcaseIsCurrent() {
        let style = SurfaceStyle.current
        XCTAssertEqual(style, SurfaceStyle.showcase)
        XCTAssertEqual(style.primaryButtonFill.light, 0x111216)
        XCTAssertNotEqual(style.primaryButtonFill, style.accent, "breite Hauptknöpfe nie in Orchidee")
        XCTAssertEqual(style.accentFill.light, 0xB5179F, "Kamera bleibt Orchidee")
        for hex in [style.accent.light, style.accent.dark] {
            let red = (hex >> 16) & 0xFF, green = (hex >> 8) & 0xFF, blue = hex & 0xFF
            XCTAssertGreaterThan(red, blue)
            XCTAssertGreaterThan(blue, green)
        }
        XCTAssertEqual(style.background.light, 0xFFFFFF)
        XCTAssertNotEqual(style.background.dark, 0x000000, "dunkel eigens gewählt")
        XCTAssertEqual(style.buttonShape, .capsule)
        XCTAssertEqual(style.cardStyle, SurfaceCardStyle(shadow: false, border: false))
        XCTAssertNil(style.line)
        XCTAssertFalse(style.ownFonts)
    }

    func testShapesAndSpacing() {
        let style = SurfaceStyle.stage1
        XCTAssertEqual(style.cardRadius, 16)
        XCTAssertEqual(style.buttonShape, .rounded)
        XCTAssertGreaterThanOrEqual(style.buttonHeight, 44)
        XCTAssertEqual(style.spacing.scale, style.spacing.scale.sorted())
        XCTAssertEqual(Set(style.spacing.scale).count, 5)
        XCTAssertEqual(SurfaceStyle.stage2, SurfaceStyle.stage1)
    }

    // MARK: WW-0051 Dunkelmodus: echte Auflösung über UITraitCollection

    private func resolved(_ color: Color, dark: Bool) -> UInt32 {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(color).resolvedColor(with: traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func byte(_ value: CGFloat) -> UInt32 { UInt32((value * 255).rounded()) }
        return byte(red) << 16 | byte(green) << 8 | byte(blue)
    }

    private func darkValue(_ color: SurfaceColor) -> UInt32 { resolved(color.color, dark: true) }

    /// Die aufgelöste Dunkel-Fassung ist genau der hinterlegte Dunkel-Wert (und die helle der helle).
    func testResolvedColorsMatchHex() {
        let style = SurfaceStyle.current
        for pair in style.textPairs {
            XCTAssertEqual(resolved(pair.text.color, dark: true), pair.text.dark, "\(pair.name) Schrift dunkel")
            XCTAssertEqual(resolved(pair.on.color, dark: true), pair.on.dark, "\(pair.name) Fläche dunkel")
            XCTAssertEqual(resolved(pair.text.color, dark: false), pair.text.light, "\(pair.name) Schrift hell")
        }
    }

    /// Schrift im Dunkelmodus (aufgelöst): mindestens 4,5:1.
    func testDarkTextPairsResolvedReachAA() {
        for pair in SurfaceStyle.current.textPairs {
            XCTAssertGreaterThanOrEqual(ratio(darkValue(pair.text), darkValue(pair.on)), 4.5, "\(pair.name) dunkel aufgelöst")
        }
    }

    /// Bedienelemente und große Schrift (Knopffüllung, Auswahl, Fortschritt) im Dunkelmodus: mindestens 3:1 gegen Grund und Karte.
    func testDarkControlsReach3to1() {
        let style = SurfaceStyle.current
        for (name, fill) in [("accent", style.accent), ("primaryButtonFill", style.primaryButtonFill),
                             ("secondaryButtonText", style.secondaryButtonText)] {
            for (surfaceName, surface) in [("background", style.background), ("card", style.card)] {
                XCTAssertGreaterThanOrEqual(ratio(darkValue(fill), darkValue(surface)), 3, "\(name)/\(surfaceName) dunkel")
            }
        }
        XCTAssertGreaterThanOrEqual(ratio(darkValue(style.accent), darkValue(style.cardBorder)), 3, "accent/cardBorder dunkel")
        XCTAssertGreaterThanOrEqual(ratio(darkValue(style.accent), darkValue(style.accentTint)), 3, "accent/accentTint dunkel")
    }

    /// Ränder (Karte, Nebenknopf, Trennlinie) heben sich im Dunkelmodus von Karte und Grund sichtbar ab (mindestens 1,3:1).
    func testDarkBordersAreVisible() {
        let style = SurfaceStyle.current
        let border = darkValue(style.cardBorder)
        XCTAssertGreaterThanOrEqual(ratio(border, darkValue(style.card)), 1.3, "Rand/Karte")
        XCTAssertGreaterThanOrEqual(ratio(border, darkValue(style.background)), 1.3, "Rand/Grund")
        XCTAssertGreaterThan(darkValue(style.card), darkValue(style.background), "Karte heller als Grund")
    }

    /// Profil: Erklärzeile der neuen Oberfläche steht auf der Karte (`listRowBackground`) und erreicht dunkel 4,5:1.
    func testProfileNoteColorOnCardDark() {
        let note = resolved(ProfileSurface.noteColor(on: true), dark: true)
        XCTAssertGreaterThanOrEqual(ratio(note, darkValue(SurfaceStyle.current.card)), 4.5)
    }
}
