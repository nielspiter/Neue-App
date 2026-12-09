import XCTest
import UIKit
@testable import Wiederwert

/// WW-0112: „Erhöhter Kontrast“ (Bedienungshilfen) gibt dem Zweittext der neuen Oberfläche kräftigere Werte.
final class WW0112HighContrastTests: XCTestCase {
    private func luminance(_ hex: UInt32) -> Double {
        func lin(_ c: UInt32) -> Double {
            let v = Double(c) / 255
            return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * lin((hex >> 16) & 0xFF) + 0.7152 * lin((hex >> 8) & 0xFF) + 0.0722 * lin(hex & 0xFF)
    }

    private func ratio(_ a: UInt32, _ b: UInt32) -> Double {
        let high = max(luminance(a), luminance(b)), low = min(luminance(a), luminance(b))
        return (high + 0.05) / (low + 0.05)
    }

    func testOhneEinstellungUnveraendert() {
        let color = SurfaceColor(light: 0x111111, dark: 0xEEEEEE)
        for high in [false, true] {
            XCTAssertEqual(color.resolved(dark: false, highContrast: high), 0x111111)
            XCTAssertEqual(color.resolved(dark: true, highContrast: high), 0xEEEEEE)
        }
        let style = SurfaceStyle.current
        XCTAssertEqual(style.secondaryText.resolved(dark: false, highContrast: false), style.secondaryText.light)
    }

    /// Jedes Paar aus `textPairs` bleibt bei erhöhtem Kontrast mindestens 4,5:1; Zweittext erreicht 7:1.
    func testErhoehterKontrastAlleFlaechen() {
        let style = SurfaceStyle.current
        for pair in style.textPairs {
            for dark in [false, true] {
                let text = pair.text.resolved(dark: dark, highContrast: true)
                let ground = pair.on.resolved(dark: dark, highContrast: true)
                let value = ratio(text, ground)
                XCTAssertGreaterThanOrEqual(value, 4.5, "\(pair.name) \(dark ? "dunkel" : "hell")")
                if pair.text == style.secondaryText || pair.text == style.secondaryTextOnTint {
                    XCTAssertGreaterThanOrEqual(value, 7, "\(pair.name) \(dark ? "dunkel" : "hell"): \(value)")
                    XCTAssertGreaterThan(value, ratio(pair.text.resolved(dark: dark, highContrast: false),
                                                      pair.on.resolved(dark: dark, highContrast: false)), "kräftiger als sonst")
                }
            }
        }
    }

    func testFarbeFolgtDerEinstellung() {
        let color = SurfaceStyle.current.secondaryText.color
        let normal = UIColor(color).resolvedColor(with: UITraitCollection(traitsFrom: [
            UITraitCollection(userInterfaceStyle: .light), UITraitCollection(accessibilityContrast: .normal)]))
        let high = UIColor(color).resolvedColor(with: UITraitCollection(traitsFrom: [
            UITraitCollection(userInterfaceStyle: .light), UITraitCollection(accessibilityContrast: .high)]))
        XCTAssertNotEqual(normal, high)
    }

    func testGrauerHinweistextBeiErhoehtemKontrast() {
        let traits = UITraitCollection(traitsFrom: [UITraitCollection(userInterfaceStyle: .light),
                                                    UITraitCollection(accessibilityContrast: .high)])
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ToneUI.quiet.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a)
        let hex = (UInt32((r * 255).rounded()) << 16) | (UInt32((g * 255).rounded()) << 8) | UInt32((b * 255).rounded())
        let style = SurfaceStyle.current
        for ground in [style.background.light, style.card.light, style.accentTint.light] {
            XCTAssertGreaterThanOrEqual(ratio(hex, ground), 7, String(ground, radix: 16))
        }
    }
}

/// WW-0187 (Bewertung 11:07): Der seit WW-0185 feste dunkle Zweittext erreicht auch bei „Erhöhter Kontrast“ ≥ 7:1 und
/// normal ≥ 4,5:1 auf den dunklen Flächen der neuen Oberfläche.
final class WW0187DarkQuietContrastTests: XCTestCase {
    private func hex(_ color: UIColor, high: Bool) -> UInt32 {
        let traits = UITraitCollection(traitsFrom: [UITraitCollection(userInterfaceStyle: .dark),
                                                    UITraitCollection(accessibilityContrast: high ? .high : .normal)])
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a)
        XCTAssertEqual(a, 1, "deckend")
        return (UInt32((r * 255).rounded()) << 16) | (UInt32((g * 255).rounded()) << 8) | UInt32((b * 255).rounded())
    }

    private func luminance(_ hex: UInt32) -> Double {
        func channel(_ v: UInt32) -> Double {
            let c = Double(v) / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channel((hex >> 16) & 0xFF) + 0.7152 * channel((hex >> 8) & 0xFF) + 0.0722 * channel(hex & 0xFF)
    }

    private func ratio(_ a: UInt32, _ b: UInt32) -> Double {
        let (l1, l2) = (luminance(a), luminance(b))
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }

    func testDunkelNormalUndErhoeht() {
        let style = SurfaceStyle.current
        let grounds = [style.background.dark, style.card.dark]
        for ground in grounds {
            XCTAssertGreaterThanOrEqual(ratio(hex(ToneUI.quiet, high: false), ground), 4.5, String(ground, radix: 16))
            XCTAssertGreaterThanOrEqual(ratio(hex(ToneUI.quiet, high: true), ground), 7, String(ground, radix: 16))
        }
    }
}
