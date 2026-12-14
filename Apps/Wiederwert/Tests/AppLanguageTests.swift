import XCTest
import PhotoCore
@testable import Wiederwert

/// Sprachauswahl in der App (SOLL.md Nachtrag 14.12.2026 04:40): acht Sprachen, „Wie das iPhone“ ab Werk, Wechsel ohne Neustart.
final class AppLanguageTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: AppLanguage.key)
        super.tearDown()
    }

    /// Jede angebotene Sprache hat ihr Sprachpaket in der App und einen eigenen Namen.
    func testEveryLanguageIsBundled() {
        XCTAssertEqual(AppLanguage.codes, ["de", "en", "fr", "es", "it", "pt", "nl", "pl"])
        for code in AppLanguage.codes {
            XCTAssertNotNil(Bundle.main.path(forResource: code, ofType: "lproj"), "Sprachpaket fehlt: \(code)")
            XCTAssertNotNil(AppLanguage.names[code], "Name fehlt: \(code)")
        }
    }

    /// Ab Werk keine Wahl; unbekannte Werte zählen wie keine Wahl.
    func testDefaultIsSystem() {
        UserDefaults.standard.removeObject(forKey: AppLanguage.key)
        XCTAssertNil(AppLanguage.choice())
        UserDefaults.standard.set("xx", forKey: AppLanguage.key)
        XCTAssertNil(AppLanguage.choice())
        XCTAssertTrue(AppLanguage.codes.contains(AppLanguage.current()))
    }

    /// Die Wahl wirkt sofort auf `T()`, ohne Neustart.
    func testChoiceSwitchesTextsImmediately() {
        UserDefaults.standard.set("de", forKey: AppLanguage.key)
        XCTAssertEqual(T("language.title"), "Sprache")
        UserDefaults.standard.set("en", forKey: AppLanguage.key)
        XCTAssertEqual(T("language.title"), "Language")
        for code in AppLanguage.codes {
            UserDefaults.standard.set(code, forKey: AppLanguage.key)
            XCTAssertEqual(AppLanguage.current(), code)
            XCTAssertNotEqual(T("language.title"), "language.title", "Text fehlt: \(code)")
            // Neue Sprachen tragen den Namen des Bereichs ausgeschrieben, nie als Platzhalter.
            XCTAssertFalse(T("language.footer").contains("{"), code)
        }
    }
}
