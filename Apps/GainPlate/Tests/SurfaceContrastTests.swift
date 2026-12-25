import XCTest
@testable import GainPlate

/// Paket GP-0003: Nebentexte der neuen Oberfläche erreichen hell und dunkel mindestens 4,5:1 (WCAG AA).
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

    func testSecondaryTextOnCardBackgroundAndTint() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            let text = style.secondaryText
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.card.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.card.dark), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.background.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.background.dark), minimum)
        }
    }

    func testDeltaCapsuleTextOnGreyTint() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            let text = style.secondaryTextOnTint
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.cardBorder.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.cardBorder.dark), minimum)
            // Auch auf Karte und Grund weiterhin lesbar.
            XCTAssertGreaterThanOrEqual(ratio(text.light, style.card.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(text.dark, style.card.dark), minimum)
        }
    }

    func testPrimaryTextContrast() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            XCTAssertGreaterThanOrEqual(ratio(style.primaryText.light, style.card.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(style.primaryText.dark, style.card.dark), minimum)
            XCTAssertGreaterThanOrEqual(ratio(style.primaryText.light, style.background.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(style.primaryText.dark, style.background.dark), minimum)
        }
    }

    /// D191: Stufe 2, alle Textfarben hell und dunkel mindestens 4,5:1 auf ihrer Fläche.
    func testStage2AllTextColorsReachMinimum() {
        let style = SurfaceStyle.stage2
        // Haupt- und Nebenknopf: Schrift auf Knopffläche.
        XCTAssertGreaterThanOrEqual(ratio(style.primaryButtonText.light, style.primaryButtonFill.light), minimum)
        XCTAssertGreaterThanOrEqual(ratio(style.primaryButtonText.dark, style.primaryButtonFill.dark), minimum)
        XCTAssertGreaterThanOrEqual(ratio(style.secondaryButtonText.light, style.secondaryButtonFill.light), minimum)
        XCTAssertGreaterThanOrEqual(ratio(style.secondaryButtonText.dark, style.secondaryButtonFill.dark), minimum)
        // Nebentext auf Rand-Grau (Kapseln), Karte und Grund.
        XCTAssertGreaterThanOrEqual(ratio(style.secondaryText.light, style.cardBorder.light), minimum)
        XCTAssertGreaterThanOrEqual(ratio(style.secondaryText.dark, style.cardBorder.dark), minimum)
        // Kalorienfarbe wird auch als Schrift benutzt.
        for fill in [style.card, style.background] {
            XCTAssertGreaterThanOrEqual(ratio(style.kcalAccent.light, fill.light), minimum)
            XCTAssertGreaterThanOrEqual(ratio(style.kcalAccent.dark, fill.dark), minimum)
        }
    }

    /// D191: Nährwert-Farben sind Flächen/Linien (WCAG 1.4.11): mindestens 3:1 auf der Karte.
    func testStage2MacroAccentsVisibleOnCard() {
        let style = SurfaceStyle.stage2
        for macro in SurfaceMacro.allCases {
            let accent = style.accent(for: macro)
            XCTAssertGreaterThanOrEqual(ratio(accent.light, style.card.light), 3.0)
            XCTAssertGreaterThanOrEqual(ratio(accent.dark, style.card.dark), 3.0)
        }
    }

    /// D204: Fett-Ring gegen seine Restspur mindestens 3:1 (Grafik, WCAG 1.4.11), hell und dunkel; Ring auf Karte und
    /// Grund ebenso. GP-0121: Stufe 2 nutzt wieder die Stufe-1-Farben und die Stufe-1-Spur (0,2); die frühere Bedingung
    /// „Spur deutlicher als Stufe 1“ (für Oliv) gilt nicht mehr, die Spur ist mindestens so sichtbar wie in Stufe 1.
    func testStage2FatRingAgainstTrack() {
        let style = SurfaceStyle.stage2
        let ring = style.accent(for: .fat)
        let track = style.ringTrack(for: .fat)
        XCTAssertGreaterThanOrEqual(ratio(ring.light, track.light), 3.0)
        XCTAssertGreaterThanOrEqual(ratio(ring.dark, track.dark), 3.0)
        for fill in [style.card, style.background] {
            XCTAssertGreaterThanOrEqual(ratio(ring.light, fill.light), 3.0)
            XCTAssertGreaterThanOrEqual(ratio(ring.dark, fill.dark), 3.0)
        }
        // Spur gegen Karte: mindestens so sichtbar wie in Stufe 1 und klar von der Karte zu unterscheiden.
        let stage1 = SurfaceStyle.stage1
        let stage1Track = stage1.ringTrack(for: .fat)
        XCTAssertGreaterThanOrEqual(ratio(track.light, style.card.light), ratio(stage1Track.light, stage1.card.light) - 0.001)
        XCTAssertGreaterThanOrEqual(ratio(track.dark, style.card.dark), ratio(stage1Track.dark, stage1.card.dark) - 0.001)
        XCTAssertGreaterThanOrEqual(ratio(track.light, style.card.light), 1.2)
        XCTAssertGreaterThanOrEqual(ratio(track.dark, style.card.dark), 1.2)
    }

    /// D204: Eiweiß- und Kohlenhydrat-Ring bleiben unverändert (Spur 0,2); Schutz vor Verschlechterung:
    /// Spur-Kontrast mindestens 3:1 (dunkel) bzw. 2,5:1 (hell; Kohlenhydrate liegen unverändert bei rund 2,96:1).
    func testStage2AllRingsAgainstTrack() {
        let style = SurfaceStyle.stage2
        for macro in SurfaceMacro.allCases {
            let ring = style.accent(for: macro)
            let track = style.ringTrack(for: macro)
            XCTAssertGreaterThanOrEqual(ratio(ring.light, track.light), 2.5, "\(macro) hell")
            XCTAssertGreaterThanOrEqual(ratio(ring.dark, track.dark), 3.0, "\(macro) dunkel")
        }
    }

    /// Stufe 1 bleibt unverändert (Spur 0,2).
    func testStage1TrackOpacityUnchanged() {
        XCTAssertEqual(SurfaceStyle.stage1.fatRingTrackOpacity, 0.2)
    }
}
