import XCTest
@testable import Zutatenklar

/// Grundstil „Leicht“ nach dem Projektstandard Design (koordination/DESIGN_STANDARD.md): runde Karten, feine Linien, Pillen-Knöpfe.
final class ZKStyleTests: XCTestCase {
    func testCardsAreRoundedWithinStandard() {
        XCTAssertGreaterThanOrEqual(ZKStyle.corner, 16)
        XCTAssertLessThanOrEqual(ZKStyle.corner, 24)
    }

    func testLinesAreFine() {
        XCTAssertLessThanOrEqual(ZKStyle.ruleHeavy, 1)
        XCTAssertLessThanOrEqual(ZKStyle.ruleMedium, 1)
        XCTAssertLessThanOrEqual(ZKStyle.ruleHair, ZKStyle.ruleMedium)
    }

    func testThemeUsesStyleValues() {
        let theme = AppRecipe.makeTheme(shell: .dock)
        XCTAssertEqual(theme.cornerRadius, ZKStyle.corner)
        XCTAssertEqual(theme.buttonShape, .capsule)
        XCTAssertEqual(theme.buttonFill, .solid)
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: 500, free: [1]).tops, [0, 300], "Langer Text darf angeschnitten sein")
    }
}
