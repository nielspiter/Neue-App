import XCTest
import SwiftUI
import PhotoCore
@testable import GainPlate

/// GP-0357 (Inhaber 14.12.2026): Sprache in der App wählen.
final class Gp0357AppLanguageTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        super.setUp()
        suite = "gp0357.language.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    func testOnlyShippedLanguagesAreOfferedInFixedOrder() {
        XCTAssertEqual(AppLanguage.available(localizations: ["en", "de", "Base"]), ["de", "en"])
        XCTAssertEqual(AppLanguage.available(localizations: ["pl", "fr", "de", "en", "it"]), ["de", "en", "fr", "it", "pl"])
        XCTAssertEqual(AppLanguage.available(localizations: ["pt-PT", "nl"]), ["pt", "nl"])
        XCTAssertTrue(AppLanguage.available().contains("de"))
        XCTAssertTrue(AppLanguage.available().contains("en"))
    }

    func testDefaultIsSameAsIPhone() {
        XCTAssertNil(AppLanguage.chosen(defaults: defaults, available: ["de", "en"]))
        XCTAssertEqual(AppLanguage.effectiveCode(defaults: defaults, preferred: ["de-DE"]), "de")
    }

    func testChoiceIsStoredLocallyAndCanBeReset() {
        AppLanguage.set("en", defaults: defaults)
        XCTAssertEqual(AppLanguage.chosen(defaults: defaults, available: ["de", "en"]), "en")
        XCTAssertEqual(AppLanguage.effectiveCode(defaults: defaults, preferred: ["de"]), "en")
        AppLanguage.set(nil, defaults: defaults)
        XCTAssertNil(AppLanguage.chosen(defaults: defaults, available: ["de", "en"]))
    }

    func testMissingLanguageCountsAsIPhone() {
        defaults.set("xx", forKey: AppLanguage.defaultsKey)
        XCTAssertNil(AppLanguage.chosen(defaults: defaults, available: ["de", "en"]))
        defaults.set("", forKey: AppLanguage.defaultsKey)
        XCTAssertNil(AppLanguage.chosen(defaults: defaults, available: ["de", "en"]))
    }

    func testOwnNames() {
        XCTAssertEqual(AppLanguage.ownName("de"), "Deutsch")
        XCTAssertEqual(AppLanguage.ownName("en"), "English")
        XCTAssertEqual(AppLanguage.ownName("fr"), "Français")
        XCTAssertEqual(AppLanguage.ownName("pl"), "Polski")
    }

    func testTextsExistInGermanAndEnglish() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in ["gp357.language.system", "gp357.language.hint"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language) fehlt: \(key)")
            }
        }
    }
}

/// GP-0358 (Annahme 14.12.2026): Sollbereich ab Werk an, eigene Wahl bleibt, Test-Wirt unberührt.
final class Gp0358RangeFactoryTests: XCTestCase {
    func testSeedsOnlyWhenNeverSet() {
        let suite = "gp358-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        defer { d.removePersistentDomain(forName: suite) }
        Z2TargetRange.seedFactoryOn(defaults: d, testHost: true)
        XCTAssertNil(d.object(forKey: Z2TargetRange.switchKey), "im Test-Wirt nichts setzen")
        Z2TargetRange.seedFactoryOn(defaults: d, testHost: false)
        XCTAssertTrue(d.bool(forKey: Z2TargetRange.switchKey))
        d.set(false, forKey: Z2TargetRange.switchKey)
        Z2TargetRange.seedFactoryOn(defaults: d, testHost: false)
        XCTAssertFalse(d.bool(forKey: Z2TargetRange.switchKey), "eigene Wahl bleibt")
    }
}

/// GP-0360 (Design-Prüfung 16.12.): „Kreide und Kobalt“ färbt auch den Kern (Foto-Knopf) kobaltblau, sonst bleibt Orange.
final class Gp0360CobaltAccentTests: XCTestCase {
    func testCobaltReadableAndOnlyWithChalk() {
        XCTAssertGreaterThanOrEqual(Theme.contrast(Color(hex: GPColor.cobaltHex), .white), 4.5)
        let suite = "gp360-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        defer { d.removePersistentDomain(forName: suite) }
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Recipe.chalkCobaltActive(defaults: d), "ab Werk Kreide und Kobalt")
        d.set(Z2Look.standard.rawValue, forKey: Z2Look.key)
        XCTAssertFalse(Recipe.chalkCobaltActive(defaults: d))
    }
}
