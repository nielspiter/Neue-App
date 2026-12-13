import XCTest
import SwiftUI
import UIKit
@testable import GainPlate

/// GP-0079 (D249): Alle Text-/Hintergrund-Paare aus `SurfaceStyle.stage2` erreichen hell und dunkel mindestens 4,5:1
/// (Text) bzw. 3:1 (große Zahlen und Flächen/Linien). Die Farben werden hier wirklich über `UITraitCollection` aufgelöst
/// (nicht nur aus den Hex-Werten gelesen), damit auch die Hell/Dunkel-Umschaltung der Farbe geprüft ist.
final class Z2Gp0079ContrastTests: XCTestCase {
    private func linear(_ value: CGFloat) -> Double {
        let v = Double(value)
        return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }

    private func luminance(_ color: UIColor, dark: Bool) -> Double {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        let resolved = color.resolvedColor(with: traits)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    private func ratio(_ first: SurfaceColor, _ second: SurfaceColor, dark: Bool) -> Double {
        let a = luminance(UIColor(first.color), dark: dark)
        let b = luminance(UIColor(second.color), dark: dark)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    private struct Pair { let name: String; let text: SurfaceColor; let fill: SurfaceColor; let minimum: Double }

    private var pairs: [Pair] {
        let s = SurfaceStyle.stage2
        var list: [Pair] = []
        let fills: [(String, SurfaceColor)] = [("Karte", s.card), ("Hintergrund", s.background), ("Kapselgrau", s.cardBorder)]
        let texts: [(String, SurfaceColor)] = [("primaryText", s.primaryText), ("secondaryText", s.secondaryText),
                                               ("secondaryTextOnTint", s.secondaryTextOnTint), ("kcalAccent", s.kcalAccent)]
        for (tn, t) in texts { for (fn, f) in fills { list.append(Pair(name: "\(tn) auf \(fn)", text: t, fill: f, minimum: 4.5)) } }
        list.append(Pair(name: "primaryButtonText auf primaryButtonFill", text: s.primaryButtonText, fill: s.primaryButtonFill, minimum: 4.5))
        list.append(Pair(name: "secondaryButtonText auf secondaryButtonFill", text: s.secondaryButtonText, fill: s.secondaryButtonFill, minimum: 4.5))
        list.append(Pair(name: "secondaryText auf secondaryButtonFill", text: s.secondaryText, fill: s.secondaryButtonFill, minimum: 4.5))
        // Nährwert-Farben: Ringe/Punkte/Balken und große Zahlen, mindestens 3:1.
        for macro in SurfaceMacro.allCases {
            for (fn, f) in [("Karte", s.card), ("Hintergrund", s.background)] {
                list.append(Pair(name: "\(macro.rawValue)Accent auf \(fn)", text: s.accent(for: macro), fill: f, minimum: 3.0))
            }
        }
        return list
    }

    func testAllStage2PairsReachMinimumLightAndDark() {
        XCTAssertGreaterThanOrEqual(pairs.count, 20)
        for pair in pairs {
            XCTAssertGreaterThanOrEqual(ratio(pair.text, pair.fill, dark: false), pair.minimum, "\(pair.name) hell")
            XCTAssertGreaterThanOrEqual(ratio(pair.text, pair.fill, dark: true), pair.minimum, "\(pair.name) dunkel")
        }
    }

    /// Die Auflösung über UITraitCollection liefert dieselben Werte wie die Hex-Paare (Hell und Dunkel nicht vertauscht).
    func testResolvedColorsMatchHex() {
        let c = SurfaceStyle.stage2.background
        func hex(dark: Bool) -> UInt32 {
            let resolved = UIColor(c.color).resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
            return (UInt32((r * 255).rounded()) << 16) | (UInt32((g * 255).rounded()) << 8) | UInt32((b * 255).rounded())
        }
        XCTAssertEqual(hex(dark: false), c.light)
        XCTAssertEqual(hex(dark: true), c.dark)
    }

    /// Schaltung nur über `isStage2(defaults:)`; Stufe 1 bleibt, wie sie war.
    func testStage2GatedByIsStage2AndStage1Unchanged() {
        let suite = "gp0079-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        defer { d.removePersistentDomain(forName: suite) }
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: d))
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage2Chalk, "GP-0356: ab Werk Kreide und Kobalt")
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: d))
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage1)
        XCTAssertEqual(SurfaceStyle.stage1.secondaryText, SurfaceColor(light: 0x6B6B70, dark: 0xA1A1A6))
    }
}
