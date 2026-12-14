import XCTest
import UIKit
@testable import Fundwert

/// Grundstil „Inventarkarte“ (14.12.2026): Schriften eingebunden, Texte vorhanden.
final class InventarTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: FundLanguage.key)
        super.tearDown()
    }

    func testFontsAreRegistered() {
        // Fehlt eine Schrift in UIAppFonts, fiele die App still auf die Systemschrift zurück.
        XCTAssertNotNil(UIFont(name: "IBMPlexMono-Regular", size: 12))
        XCTAssertNotNil(UIFont(name: "IBMPlexMono-SemiBold", size: 12))
        XCTAssertFalse(UIFont.fontNames(forFamilyName: "Archivo").isEmpty)
    }

    func testInventarKeysExistInAllLanguages() {
        let keys = ["inv.box.count", "inv.latest", "inv.capture", "inv.capture.d", "inv.free", "inv.tool.flea.d",
                    "inv.tool.furniture.d", "inv.tool.mark.d", "inv.tool.condition.d", "inv.stamp.estimated",
                    "inv.ruler.asking", "inv.ruler.a11y", "inv.ruler.a11y.asking", "questions.count", "inv.market.quick", "inv.market.patient", "inv.market.dealer", "inv.market.dealer.d", "inv.market.around",
                    "inv.start.title", "inv.start.capture", "inv.start.flea", "inv.start.all", "inv.basis.private", "inv.section.why",
                    "inv.section.age", "inv.section.sell", "inv.result.addphoto", "inv.result.period", "inv.ask.field", "inv.ask.other", "inv.first.label"]
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            for key in keys {
                let text = FundLanguage.bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(text, "__fehlt__", "\(option.id): \(key)")
            }
        }
    }
}
