import XCTest
@testable import Wandklar

/// Sprachwahl in der App: jede der 8 Sprachen ist im Bundle und liefert eigene Texte.
final class LanguageTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: AppLanguage.key)
        super.tearDown()
    }

    func testEveryLanguageIsBundled() {
        for code in AppLanguage.codes {
            XCTAssertNotNil(Bundle.main.path(forResource: code, ofType: "lproj"), "fehlt: \(code).lproj")
        }
    }

    func testSwitchingChangesTextsRightAway() {
        UserDefaults.standard.set("de", forKey: AppLanguage.key)
        XCTAssertEqual(T("lang.title"), "Sprache")
        UserDefaults.standard.set("en", forKey: AppLanguage.key)
        XCTAssertEqual(T("lang.title"), "Language")
        UserDefaults.standard.set("fr", forKey: AppLanguage.key)
        XCTAssertNotEqual(T("lang.title"), "lang.title")
        XCTAssertNotEqual(T("lang.title"), "Language")
    }

    func testUnknownChoiceFallsBackToIPhone() {
        UserDefaults.standard.set("xx", forKey: AppLanguage.key)
        XCTAssertNil(AppLanguage.selected())
        XCTAssertEqual(AppLanguage.nativeName("fr"), "Français")
        XCTAssertEqual(AppLanguage.nativeName("de"), "Deutsch")
    }
}
