import XCTest
@testable import Zutatenklar

/// Grundstil „Zutatenverzeichnis“ (SOLL.md Abschnitt 16): Schriften liegen im App-Paket, Linien in drei Stärken, keine Rundungen.
final class ZKStyleTests: XCTestCase {
    func testFontFilesAreBundled() {
        for name in ZKStyle.fontFiles {
            XCTAssertNotNil(Bundle(for: AppBundleMarker.self).url(forResource: name, withExtension: "ttf")
                            ?? Bundle.main.url(forResource: name, withExtension: "ttf"), "Schrift fehlt: \(name)")
        }
    }

    func testRulesHaveThreeDistinctWeights() {
        XCTAssertGreaterThan(ZKStyle.ruleHeavy, ZKStyle.ruleMedium)
        XCTAssertGreaterThan(ZKStyle.ruleMedium, ZKStyle.ruleHair)
        XCTAssertEqual(ZKStyle.corner, 0)
    }

    func testThemeUsesStyleValues() {
        let theme = AppRecipe.makeTheme(shell: .dock)
        XCTAssertEqual(theme.cornerRadius, ZKStyle.corner)
        XCTAssertEqual(theme.buttonShape, .block)
        XCTAssertEqual(theme.buttonFill, .solid)
    }
}

private final class AppBundleMarker {}
