import XCTest
import SwiftUI
import UIKit
@testable import Wiederwert

/// WW-0105: Ton-Farben (offen, Zweittext, geschafft) hell und dunkel mit mindestens 4,5:1 auf allen Flächen der neuen
/// Oberfläche, auf denen sie stehen. Gerechnet mit genau den Farben der App (`ToneUI`), nicht mit Abschriften.
final class WW0105ToneContrastTests: XCTestCase {
    private typealias RGB = (r: Double, g: Double, b: Double)

    private func rgb(_ hex: UInt32) -> RGB {
        (Double((hex >> 16) & 0xFF) / 255, Double((hex >> 8) & 0xFF) / 255, Double(hex & 0xFF) / 255)
    }

    /// Farbe im Erscheinungsbild auflösen und mit ihrer Deckkraft über die Fläche legen.
    private func resolved(_ color: UIColor, dark: Bool, over surface: RGB) -> RGB {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a)
        let alpha = Double(a)
        return (Double(r) * alpha + surface.r * (1 - alpha), Double(g) * alpha + surface.g * (1 - alpha),
                Double(b) * alpha + surface.b * (1 - alpha))
    }

    private func luminance(_ c: RGB) -> Double {
        func lin(_ v: Double) -> Double { v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
    }

    private func ratio(_ a: RGB, _ b: RGB) -> Double {
        let high = max(luminance(a), luminance(b)), low = min(luminance(a), luminance(b))
        return (high + 0.05) / (low + 0.05)
    }

    func testTonFarbenAufAllenFlaechen() {
        let style = SurfaceStyle.current
        let surfaces: [(String, SurfaceColor)] = [("background", style.background), ("card", style.card),
                                                  ("accentTint", style.accentTint)]
        let tones: [(String, UIColor)] = [("openText", ToneUI.open), ("quietText", ToneUI.quiet), ("goodText", ToneUI.good)]
        for (toneName, tone) in tones {
            for (surfaceName, surface) in surfaces {
                for dark in [false, true] {
                    let ground = rgb(dark ? surface.dark : surface.light)
                    let value = ratio(resolved(tone, dark: dark, over: ground), ground)
                    XCTAssertGreaterThanOrEqual(value, 4.5, "\(toneName)/\(surfaceName) \(dark ? "dunkel" : "hell"): \(value)")
                }
            }
        }
    }

    func testGewaehlterFilterUndLeiste() {
        XCTAssertTrue(ToneContrast.labelOnFilter(selected: false, surfaceOn: true) == Color.quietText)
        XCTAssertTrue(ToneContrast.labelOnFilter(selected: true, surfaceOn: false) == Color.quietText, "ohne Schalter wie bisher")
        XCTAssertFalse(ToneContrast.labelOnFilter(selected: true, surfaceOn: true) == Color.quietText)
        XCTAssertTrue(ToneContrast.barBackground(surfaceOn: false) == Color(uiColor: .systemBackground))
    }

    func testStellenImQuelltext() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        for name in ["StackCountFilters.swift", "StackFilterBar.swift"] {
            let text = try String(contentsOf: views.appendingPathComponent(name), encoding: .utf8)
            XCTAssertFalse(text.contains("theme.accent.opacity(0.18)"), "\(name): deckende Tönung nutzen")
        }
        let crop = try String(contentsOf: views.appendingPathComponent("PhotoCropView.swift"), encoding: .utf8)
        XCTAssertTrue(crop.contains("Color.quietText"), "Zuschnitt-Hinweis mit 4,5:1")
        let result = try String(contentsOf: views.appendingPathComponent("ItemResultView.swift"), encoding: .utf8)
        XCTAssertTrue(result.contains("ToneContrast.barBackground(surfaceOn: newSurface)"))
    }
}
