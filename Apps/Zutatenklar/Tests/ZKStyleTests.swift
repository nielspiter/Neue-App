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
}
