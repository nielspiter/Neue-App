import XCTest
import UIKit
@testable import Wiederwert

/// Grundstil „Preisauszeichner“ (14.12.2026): die eigenen Schriften sind im Paket und unter ihrem Namen ladbar.
final class WWFontTests: XCTestCase {
    func testOwnFontsAreBundledAndLoadable() {
        XCTAssertTrue(WWFont.isAvailable(WWFont.headName), "Titelschrift fehlt (UIAppFonts in project.yml?)")
        XCTAssertTrue(WWFont.isAvailable(WWFont.figureName), "Zahlenschrift fehlt (UIAppFonts in project.yml?)")
    }
}
