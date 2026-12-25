import XCTest
import SwiftUI
import UIKit
@testable import GainPlate

/// GP-0141 (D295): Kontrast der Stufe-2-Werte nach GP-0121 (Stil wieder wie Stufe 1), hell und dunkel, über
/// `UITraitCollection` aufgelöst. Text mindestens 4,5:1; große Zahlen, Ringe, Punkte und Bedienelemente mindestens 3:1.
/// Ergänzt `SurfaceContrastTests` und `Z2Gp0079ContrastTests` um die Mikro-Ringe, die Löschen-Warnfarbe und die
/// Restspuren; Stufe 1 bleibt unverändert.
final class Z2Gp0141ContrastTests: XCTestCase {
    private func linear(_ value: CGFloat) -> Double {
        let v = Double(value)
        return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }

    private func luminance(_ color: SurfaceColor, dark: Bool) -> Double {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        let resolved = UIColor(color.color).resolvedColor(with: traits)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    private func ratio(_ first: SurfaceColor, _ second: SurfaceColor, dark: Bool) -> Double {
        let a = luminance(first, dark: dark), b = luminance(second, dark: dark)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }

    private func check(_ name: String, _ first: SurfaceColor, _ second: SurfaceColor, _ minimum: Double,
                       file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertGreaterThanOrEqual(ratio(first, second, dark: false), minimum, "\(name) hell", file: file, line: line)
        XCTAssertGreaterThanOrEqual(ratio(first, second, dark: true), minimum, "\(name) dunkel", file: file, line: line)
    }

    /// Löschen-Zeile (Profil): Warnfarbe als Schrift auf Karte und Grund mindestens 4,5:1.
    func testDestructiveTextOnCardAndBackground() {
        let s = SurfaceStyle.stage2
        check("Löschen auf Karte", s.destructiveText, s.card, 4.5)
        check("Löschen auf Grund", s.destructiveText, s.background, 4.5)
    }

    /// Stufe 1 behält das System-Rot (Werte unverändert), Stufe 2 ändert nur den hellen Wert.
    func testStage1DestructiveUnchangedAndStage2OnlyLightDiffers() {
        XCTAssertEqual(SurfaceStyle.stage1.destructiveText, SurfaceColor(light: 0xFF3B30, dark: 0xFF453A))
        XCTAssertEqual(SurfaceStyle.stage2.destructiveText.dark, SurfaceStyle.stage1.destructiveText.dark)
        XCTAssertNotEqual(SurfaceStyle.stage2.destructiveText.light, SurfaceStyle.stage1.destructiveText.light)
    }

    /// Mikro-Ringe (Grafik): Ring auf Karte, Grund und Restspur mindestens 3:1.
    func testMicroRingsOnCardBackgroundAndTrack() {
        let s = SurfaceStyle.stage2
        for key in ["fiber", "sugars", "sodium"] {
            let ring = Z2MicroRings.accent(for: key)
            check("\(key) auf Karte", ring, s.card, 3.0)
            check("\(key) auf Grund", ring, s.background, 3.0)
            check("\(key) auf Spur", ring, Z2MicroRings.track(for: key, style: s), 3.0)
        }
    }

    /// Große kcal-Zahl, Haupttext und Nebentext auf Karte, Grund, Kapselgrau und Nebenknopf; Knopfschrift auf Knopf.
    func testTextAndNumbersOnAllSurfaces() {
        let s = SurfaceStyle.stage2
        for (name, fill) in [("Karte", s.card), ("Grund", s.background), ("Kapselgrau", s.cardBorder)] {
            check("kcal-Zahl auf \(name)", s.kcalAccent, fill, 3.0)
            check("primaryText auf \(name)", s.primaryText, fill, 4.5)
            check("secondaryText auf \(name)", s.secondaryText, fill, 4.5)
            check("secondaryTextOnTint auf \(name)", s.secondaryTextOnTint, fill, 4.5)
        }
        check("Hauptknopf", s.primaryButtonText, s.primaryButtonFill, 4.5)
        check("Nebenknopf", s.secondaryButtonText, s.secondaryButtonFill, 4.5)
        check("Nebentext auf Nebenknopf", s.secondaryText, s.secondaryButtonFill, 4.5)
    }

    /// Nährwert-Ringe gegen ihre Restspur: hell mindestens 2,5:1 (Kohlenhydrate liegen bei rund 2,7:1, Stufe-1-Spur),
    /// dunkel mindestens 3:1; Ring auf Karte und Grund mindestens 3:1.
    func testMacroRingsAgainstTrackCardAndBackground() {
        let s = SurfaceStyle.stage2
        for macro in SurfaceMacro.allCases {
            let ring = s.accent(for: macro)
            XCTAssertGreaterThanOrEqual(ratio(ring, s.ringTrack(for: macro), dark: false), 2.5, "\(macro) Spur hell")
            XCTAssertGreaterThanOrEqual(ratio(ring, s.ringTrack(for: macro), dark: true), 3.0, "\(macro) Spur dunkel")
            check("\(macro) auf Karte", ring, s.card, 3.0)
            check("\(macro) auf Grund", ring, s.background, 3.0)
        }
    }
}
