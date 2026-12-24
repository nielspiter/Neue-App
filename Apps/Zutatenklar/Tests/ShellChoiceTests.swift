import SwiftUI
import XCTest
import PhotoCore
@testable import Zutatenklar

/// Menüleiste: nur die vier Bereiche. Die Kamera ist der große Knopf auf „Start“ (Gestaltungsbericht D3),
/// damit nichts Lexikon, Verlauf oder Profil verdeckt und es keinen zweiten Kamera-Knopf gibt.
@MainActor
final class ShellChoiceTests: XCTestCase {
    func testPlainBarWithoutScanButton() {
        XCTAssertEqual(AppRecipe.shell, .classic)
        XCTAssertEqual(AppRecipe.theme.layout.shell, .classic)
        XCTAssertEqual(RootView.tabIDs, ["check", "shelf", "lexicon", "profile"])
    }

    func testThemeHasNoGradientAndCalmPaywall() {
        XCTAssertEqual(AppRecipe.theme.accent, AppRecipe.theme.accentSecondary, "gleiche Farbe = kein Verlauf")
        XCTAssertEqual(AppRecipe.theme.layout.paywall, .calm)
        XCTAssertEqual(AppRecipe.makeTheme(shell: .dock).layout.shell, .dock)
    }
}
