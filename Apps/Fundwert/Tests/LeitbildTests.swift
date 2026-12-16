import XCTest
@testable import Fundwert

/// Leitbild-Umbau 14.12.2026: Sprachauswahl mit 8 Sprachen, neue Texte vorhanden.
final class LeitbildTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: FundLanguage.key)
        super.tearDown()
    }

    func testEightLanguagesOffered() {
        XCTAssertEqual(FundLanguage.options.map(\.id), ["de", "en", "fr", "es", "it", "pt", "nl", "pl"])
    }

    func testEveryLanguageIsBundled() {
        for option in FundLanguage.options {
            XCTAssertNotNil(Bundle.main.path(forResource: option.id, ofType: "lproj"), "fehlt: \(option.id).lproj")
        }
    }

    func testChosenLanguageWinsAndSwitchesText() {
        UserDefaults.standard.set("de", forKey: FundLanguage.key)
        XCTAssertEqual(FundLanguage.effective, "de")
        XCTAssertEqual(T("tab.questions"), "Fragen")
        UserDefaults.standard.set("en", forKey: FundLanguage.key)
        XCTAssertEqual(T("tab.questions"), "Questions")
    }

    func testNewKeysExistInAllLanguages() {
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            for key in ["tab.start", "tab.questions", "questions.new", "profile.language", "home.tools", "home.tool.condition"] {
                let text = FundLanguage.bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(text, "__fehlt__", "\(option.id): \(key)")
            }
        }
    }

    /// Rückfrage zur Spanne: Texte in allen Sprachen; die Antwort ist ein lokales Feld ohne Vorgabe.
    func testPlausibilityTextsInAllLanguages() {
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            for key in ["plaus.question", "plaus.yes", "plaus.no", "plaus.yes.done", "plaus.no.done", "plaus.compare"] {
                let text = FundLanguage.bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(text, "__fehlt__", "\(option.id): \(key)")
            }
        }
    }

    /// Beispieldaten je Sprache (für Bildschirmfotos): Datei vorhanden und als Ergebnis lesbar.
    func testDemoDataPerLanguageDecodes() throws {
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            let find = try XCTUnwrap(FundLanguage.resource("DemoFind", "json"), option.id)
            XCTAssertTrue(find.path.contains("\(option.id).lproj"), "\(option.id): \(find.path)")
            XCTAssertNoThrow(try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: find)), option.id)
            let piece = try XCTUnwrap(FundLanguage.resource("DemoPiece", "json"), option.id)
            XCTAssertNoThrow(try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: piece)), option.id)
        }
    }
}
