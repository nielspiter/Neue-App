import XCTest
@testable import Zutatenklar

/// Sprachauswahl in der App (SOLL.md Abschnitt 15, Inhaber 14.12.2026).
final class LanguageChoiceTests: XCTestCase {
    private func freshDefaults(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testSystemFollowsFirstSupportedIPhoneLanguage() throws {
        let defaults = try freshDefaults("zk.lang.system")
        XCTAssertEqual(AppLanguageChoice.stored(defaults), .system)
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["fr-FR", "de-DE"]), "fr")
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["tr-TR", "pl-PL"]), "pl")
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["tr-TR"]), "en")
    }

    func testChoiceWinsAndSystemClearsIt() throws {
        let defaults = try freshDefaults("zk.lang.choice")
        AppLanguageChoice.save(.it, defaults: defaults)
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["de-DE"]), "it")
        XCTAssertEqual(defaults.stringArray(forKey: "AppleLanguages"), ["it"])
        AppLanguageChoice.save(.system, defaults: defaults)
        XCTAssertEqual(AppLanguageChoice.code(defaults, preferred: ["de-DE"]), "de")
        XCTAssertNil(defaults.object(forKey: "AppleLanguages"))
    }

    func testEightLanguagesPlusSystem() {
        XCTAssertEqual(AppLanguageChoice.allCases.count, 9)
        XCTAssertEqual(AppLanguageChoice.supported, ["de", "en", "fr", "es", "it", "pt", "nl", "pl"])
    }

    /// Jede Sprache hat ihre Texte im App-Bündel, und die Sprachzeile ist übersetzt.
    func testEveryLanguageHasStrings() throws {
        for code in AppLanguageChoice.supported {
            let bundle = AppLanguageChoice.bundle(for: code)
            XCTAssertNotEqual(bundle, Bundle.main, code)
            XCTAssertNotEqual(bundle.localizedString(forKey: "language.title", value: nil, table: nil), "language.title", code)
        }
    }
}
