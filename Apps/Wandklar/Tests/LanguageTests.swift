import XCTest
@testable import Wandklar

/// Sprachwahl in der App: jede der 8 Sprachen ist im Bundle und liefert eigene Texte.
final class LanguageTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: AppLanguage.key)
        UserDefaults.standard.removeObject(forKey: "AppleLanguages")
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

    /// Die Wahl gilt auch für die gemeinsamen Seiten und die KI (ab dem nächsten Start); „Wie das iPhone“ nimmt sie zurück.
    func testChoiceReachesTheSharedPages() throws {
        let suite = "wandklar.tests.language"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        AppLanguage.choose("pl", defaults: defaults)
        XCTAssertEqual(AppLanguage.selected(defaults: defaults), "pl")
        XCTAssertEqual(defaults.persistentDomain(forName: suite)?["AppleLanguages"] as? [String], ["pl"])
        AppLanguage.choose("", defaults: defaults)
        XCTAssertNil(AppLanguage.selected(defaults: defaults))
        XCTAssertNil(defaults.persistentDomain(forName: suite)?["AppleLanguages"])
    }

    private func texts(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    /// Deutsch duzt durchgehend (Inhaber 23.12.2026, Frage wandklar-ansprache: „du“). Ausnahme: der Brief an den Vermieter
    /// (`letter.*`) bleibt höflich, und „sie“ als „die Stelle“ (`guide.none`) ist keine Anrede.
    func testGermanIsInformal() throws {
        for (key, text) in try texts("de") where !key.hasPrefix("letter.") && key != "guide.none" {
            XCTAssertNil(text.range(of: "\\b(Sie|Ihr|Ihre|Ihren|Ihrem|Ihrer|Ihres|Ihnen)\\b", options: .regularExpression), "\(key): \(text)")
        }
    }

    func testCoreTextsExistInEveryLanguage() throws {
        for code in AppLanguage.codes {
            let all = try texts(code)
            for key in AppRecipe.coreTextKeys {
                XCTAssertFalse((all["core.\(key)"] ?? "").isEmpty, "\(code): core.\(key)")
            }
        }
    }
}
