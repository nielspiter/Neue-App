import XCTest
@testable import Kartenwert

/// Sprachauswahl in der App (SOLL.md 14.12.2026 04:40): acht Sprachen, Wahl lokal, alle Sprachpakete vorhanden.
final class LanguageTests: XCTestCase {
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "LanguageTests")
        defaults.removePersistentDomain(forName: "LanguageTests")
    }

    func testEightLanguagesWithOwnNames() {
        XCTAssertEqual(AppLang.codes, ["de", "en", "fr", "es", "it", "pt", "nl", "pl"])
        for code in AppLang.codes { XCTAssertNotNil(AppLang.names[code]) }
    }

    func testEveryLanguageShipsAPackageWithTheSameTexts() throws {
        for code in AppLang.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), "fehlt: \(code).lproj")
            let bundle = try XCTUnwrap(Bundle(path: path))
            let text = bundle.localizedString(forKey: "profile.language", value: "FEHLT", table: nil)
            XCTAssertNotEqual(text, "FEHLT", code)
            XCTAssertNotEqual(text, "profile.language", code)
        }
    }

    func testChoiceIsStoredLocallyAndCanBeReset() {
        XCTAssertNil(AppLang.choice(defaults))
        AppLang.set("fr", defaults)
        XCTAssertEqual(AppLang.choice(defaults), "fr")
        XCTAssertEqual(AppLang.current(defaults), "fr")
        XCTAssertEqual(defaults.stringArray(forKey: "AppleLanguages"), ["fr"])
        AppLang.set(nil, defaults)
        XCTAssertNil(AppLang.choice(defaults))
        // Nur der eigene Eintrag ist weg; iOS liefert danach wieder die Sprachen des iPhones (globaler Wert).
        XCTAssertNil(defaults.persistentDomain(forName: "LanguageTests")?["AppleLanguages"])
    }

    func testUnknownCodeCountsAsSystem() {
        defaults.set("xx", forKey: AppLang.key)
        XCTAssertNil(AppLang.choice(defaults))
    }
}
