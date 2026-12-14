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
        // `object(forKey:)` sähe auch die Systemsprachen (globaler Bereich); geprüft wird nur, was die App selbst speichert.
        XCTAssertNil(defaults.persistentDomain(forName: "zk.lang.choice")?["AppleLanguages"])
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

/// Zutaten-Tabelle in den weiteren Sprachen: jede Datei deckt alle Einträge ab, E-Nummern bleiben Sache der Tabelle.
final class LexiconTranslationTests: XCTestCase {
    func testEveryExtraLanguageCoversAllEntries() {
        let ids = Set(Lexicon.shared.entries.map(\.id))
        for code in ["fr", "es", "it", "pt", "nl", "pl"] {
            let table = LexiconTranslations.table(code)
            XCTAssertEqual(Set(table.keys), ids, code)
            XCTAssertTrue(table.values.allSatisfy { !$0.name.isEmpty && !$0.why.isEmpty }, code)
        }
    }

    func testGermanAndEnglishUseTheTableItself() {
        XCTAssertNil(LexiconTranslations.entry("e120", language: "de"))
        XCTAssertNil(LexiconTranslations.entry("e120", language: "en"))
        XCTAssertNotNil(LexiconTranslations.entry("e120", language: "fr"))
    }
}
