import XCTest
@testable import Haltungscheck

/// Sprachauswahl in der App (SOLL.md Nachtrag 04:40): jede der 8 Sprachen liegt bei und wirkt sofort.
final class LanguageTests: XCTestCase {
    override func tearDown() {
        AppLanguage.chosen = ""
        super.tearDown()
    }

    func testAllEightLanguagesAreBundled() {
        XCTAssertEqual(AppLanguage.all.map(\.code), ["de", "en", "fr", "es", "it", "pt", "nl", "pl"])
        for item in AppLanguage.all {
            XCTAssertNotNil(Bundle.main.path(forResource: item.code, ofType: "lproj"), "fehlt: \(item.code).lproj")
        }
    }

    func testSwitchingLanguageChangesTextsImmediately() {
        var seen = Set<String>()
        for item in AppLanguage.all {
            AppLanguage.chosen = item.code
            XCTAssertEqual(AppLanguage.effective, item.code)
            let text = T("me.language")
            XCTAssertNotEqual(text, "me.language", "kein Text für \(item.code)")
            seen.insert(text)
        }
        XCTAssertGreaterThanOrEqual(seen.count, 6, "Sprachen zeigen kaum unterschiedliche Texte")
    }

    func testExerciseNamesFollowLanguage() {
        AppLanguage.chosen = "de"
        XCTAssertEqual(LibraryText.pick(de: "Brust", en: "Chest"), "Brust")
        AppLanguage.chosen = "en"
        XCTAssertEqual(LibraryText.pick(de: "Brust", en: "Chest"), "Chest")
        AppLanguage.chosen = "fr"
        XCTAssertFalse(LibraryText.pick(de: "Brust", en: "Chest").isEmpty)
    }

    func testSystemChoiceFallsBackToBundledLanguage() {
        AppLanguage.chosen = ""
        XCTAssertFalse(AppLanguage.effective.isEmpty)
        AppLanguage.chosen = "xx"
        XCTAssertNotEqual(AppLanguage.effective, "xx")
    }
}
