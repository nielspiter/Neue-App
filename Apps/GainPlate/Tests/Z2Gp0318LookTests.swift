import XCTest
import SwiftUI
import UIKit
@testable import GainPlate

/// GP-0317/GP-0318: Vorschau nur in Test-Fassungen; zwei weitere Aussehen (Tiefgrün und Salbei, Hafer und Tanne) mit
/// denselben Kontrast-Grenzen wie Stufe 2 (4,5:1 Text), hell und dunkel, dazu die 8 Stufenfarben gegen den Text.
final class Z2Gp0318LookTests: XCTestCase {
    private func linear(_ value: CGFloat) -> Double {
        let v = Double(value)
        return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }

    private func luminance(_ color: UIColor, dark: Bool) -> Double {
        let resolved = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    private func ratio(_ first: SurfaceColor, _ second: SurfaceColor, dark: Bool) -> Double {
        let a = luminance(UIColor(first.color), dark: dark)
        let b = luminance(UIColor(second.color), dark: dark)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    private func check(_ s: SurfaceStyle, _ name: String) {
        let fills: [(String, SurfaceColor)] = [("Karte", s.card), ("Grund", s.background), ("Linie", s.cardBorder)]
        let texts: [(String, SurfaceColor)] = [("primaryText", s.primaryText), ("secondaryText", s.secondaryText),
                                               ("secondaryTextOnTint", s.secondaryTextOnTint), ("kcalAccent", s.kcalAccent)]
        for dark in [false, true] {
            for (tn, t) in texts {
                for (fn, f) in fills {
                    XCTAssertGreaterThanOrEqual(ratio(t, f, dark: dark), 4.5, "\(name) \(tn) auf \(fn) dunkel=\(dark)")
                }
            }
            XCTAssertGreaterThanOrEqual(ratio(s.primaryButtonText, s.primaryButtonFill, dark: dark), 4.5, "\(name) Knopf")
            XCTAssertGreaterThanOrEqual(ratio(s.secondaryButtonText, s.secondaryButtonFill, dark: dark), 4.5, "\(name) Nebenknopf")
            XCTAssertGreaterThanOrEqual(ratio(s.balanceGood, s.card, dark: dark), 4.5, "\(name) balanceGood")
            XCTAssertGreaterThanOrEqual(ratio(s.destructiveText, s.card, dark: dark), 4.5, "\(name) Warnung")
            for (index, level) in s.levelColors.enumerated() {
                XCTAssertGreaterThanOrEqual(ratio(s.primaryText, level, dark: dark), 4.5, "\(name) Stufe \(index + 1) dunkel=\(dark)")
            }
        }
    }

    func testOatAndFirContrast() { check(SurfaceStyle.stage2Oat, "Hafer und Tanne") }

    func testDeepGreenContrast() { check(SurfaceStyle.stage2Deep, "Tiefgrün und Salbei") }

    func testLookChoice() {
        let suite = "gp318-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        // GP-0356 (Auswahl 13.12., Punkt 8): ab Werk „Kreide und Kobalt“; das bisherige Aussehen bleibt wählbar.
        XCTAssertEqual(Z2Look.current(defaults: d), .chalkCobalt, "ab Werk Kreide und Kobalt")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage2Chalk)
        d.set(Z2Look.standard.rawValue, forKey: Z2Look.key)
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage2)
        d.set(Z2Look.oatAndFir.rawValue, forKey: Z2Look.key)
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage2Oat)
        d.set(Z2Look.deepGreen.rawValue, forKey: Z2Look.key)
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage2Deep)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage1, "Stufe 1 bleibt Stufe 1")
    }

    func testPreviewOnlyInTestBuilds() {
        XCTAssertFalse(Z2Preview.isShown(receiptName: "receipt", debug: false), "App Store: nie")
        XCTAssertFalse(Z2Preview.isShown(receiptName: nil, debug: false))
        XCTAssertTrue(Z2Preview.isShown(receiptName: "sandboxReceipt", debug: false, enabled: true), "TestFlight")
        XCTAssertTrue(Z2Preview.isShown(receiptName: nil, debug: true, enabled: true), "Entwickler-Build")
    }
}

/// GP-0320: zweite Sperre der Test-Seiten (Konstante im Quelltext), unabhängig vom Beleg.
final class Z2Gp0320TestLockTests: XCTestCase {
    func testConstantBlocksEverything() {
        XCTAssertFalse(Z2Preview.isShown(receiptName: "sandboxReceipt", debug: false, enabled: false))
        XCTAssertFalse(Z2Preview.isShown(receiptName: nil, debug: true, enabled: false))
        XCTAssertTrue(Z2Preview.isShown(receiptName: "sandboxReceipt", debug: false, enabled: true))
    }

    func testDepthTestLogUsesConstant() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let depth = try String(contentsOf: root.appendingPathComponent("Sources/DepthTestLog.swift"), encoding: .utf8)
        XCTAssertTrue(depth.contains("guard TestFeatures.inThisBuild else { return false }"))
        let store = try String(contentsOf: root.appendingPathComponent("STORE.md"), encoding: .utf8)
        XCTAssertTrue(store.contains("TestFeatures.inThisBuild = false"), "Zeile in der Freigabe-Liste")
    }
}
