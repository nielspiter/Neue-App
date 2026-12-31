import SwiftUI
import XCTest
import PhotoCore
@testable import Bauchgefuehl

/// Neue Gestaltung des Foto-Ergebnisses: Kopf mit Teller und die Seite, wenn das Foto kein Urteil hergibt.
@MainActor
final class PlateHeaderTests: XCTestCase {
    func testOnlyTheSmallestPhoneGetsTheSmallPlate() {
        XCTAssertTrue(PlateHeader.isSmall(647), "iPhone SE")
        XCTAssertFalse(PlateHeader.isSmall(728), "iPhone mini")
        XCTAssertFalse(PlateHeader.isSmall(0), "noch nicht gemessen")
        XCTAssertLessThan(PlateHeader.plate(isSmall: true), PlateHeader.plate(isSmall: false))
    }

    /// Der Teller liegt daneben und berührt den Bauch höchstens am Rand, auch auf 375 Punkt Breite.
    func testPlateStaysBesideTheBelly() {
        for (width, isSmall) in [(CGFloat(375), true), (375, false), (420, false)] {
            let row: CGFloat = PlateHeader.row(isSmall: isSmall)
            let line = BellyLine(girth: 0.53, apexY: 72 + row / 2, unit: row / 2 * 0.025, unitX: 4.12)
            let left: CGFloat = width - 24 - PlateHeader.plate(isSmall: isSmall)
            XCTAssertLessThan(line.apex.x - left, 45, "\(width)")
        }
    }

    func testUnreadablePhotoGivesNoVerdictAndCostsNothing() {
        let analysis = DemoCheck.unreadable()
        XCTAssertTrue(analysis.isFood)
        XCTAssertFalse(analysis.isUsable)
        XCTAssertFalse(analysis.isRemedy)
        XCTAssertFalse(analysis.countsAsCheck)
        XCTAssertEqual(SafetyRules.finalVerdict(analysis, caffeineToday: 0, answers: [:]), .unclear)
    }

    func testStepsHaveATextInEveryLanguage() throws {
        for code in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            for key in UnreadableHelp.steps + ["result.unusable.steps", "todo.ask", "home.lexicon.button"] {
                XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code): \(key)")
            }
        }
    }
}
