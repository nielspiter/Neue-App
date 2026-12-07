import XCTest
@testable import GainPlate

/// GP-0041 (D212): „Funktion vorschlagen“ bleibt ohne Adresse ausgeblendet; mit Adresse nur in Stufe 2 sichtbar.
final class Z2Gp0041FeatureSuggestionTests: XCTestCase {
    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "gp41-" + UUID().uuidString)!
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testAddressIsEmptyToday() {
        XCTAssertEqual(FeatureSuggestion.address, "")
        XCTAssertFalse(FeatureSuggestion.isVisible(defaults: defaults(stage2: true)))
        XCTAssertNil(FeatureSuggestion.mailURL())
    }

    /// D270: kein eigener Adressen-Eintrag, sondern die Support-Adresse der App.
    func testAddressIsTheAppSupportAddress() {
        XCTAssertEqual(FeatureSuggestion.address, HelpCenter.supportEmail ?? "")
    }

    /// D270: der Entwurf enthält nur den Betreff mit App-Name und Version, keinen Text und keine weiteren Felder.
    func testDraftHasOnlySubjectWithVersion() throws {
        let url = try XCTUnwrap(FeatureSuggestion.mailURL(address: "hilfe@example.com", appName: "GainPlate", version: "2.3"))
        let comps = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(comps.path, "hilfe@example.com")
        XCTAssertEqual(comps.queryItems?.count, 1)
        XCTAssertEqual(comps.queryItems?.first?.name, "subject")
        XCTAssertNil(comps.queryItems?.first { $0.name == "body" })
        XCTAssertTrue(comps.queryItems?.first?.value?.contains("2.3") == true)
    }

    func testHiddenWithoutValidAddressEvenInStage2() {
        let on = defaults(stage2: true)
        XCTAssertFalse(FeatureSuggestion.isVisible(address: "", defaults: on))
        XCTAssertFalse(FeatureSuggestion.isVisible(address: "   ", defaults: on))
        XCTAssertFalse(FeatureSuggestion.isVisible(address: "keine-adresse", defaults: on))
        XCTAssertNil(FeatureSuggestion.mailURL(address: ""))
    }

    func testVisibleWithInjectedAddressInStage2Only() {
        XCTAssertTrue(FeatureSuggestion.isVisible(address: "ideen@example.com", defaults: defaults(stage2: true)))
        XCTAssertFalse(FeatureSuggestion.isVisible(address: "ideen@example.com", defaults: defaults(stage2: false)))
    }

    func testSubjectHasOnlyAppNameAndVersion() throws {
        let url = try XCTUnwrap(FeatureSuggestion.mailURL(address: "ideen@example.com", appName: "GainPlate", version: "1.2"))
        XCTAssertEqual(url.scheme, "mailto")
        let comps = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(comps.path, "ideen@example.com")
        XCTAssertEqual(comps.queryItems?.map(\.name), ["subject"], "kein Text, keine Daten im Link")
        let subject = try XCTUnwrap(comps.queryItems?.first?.value)
        XCTAssertTrue(subject.contains("GainPlate"))
        XCTAssertTrue(subject.contains("1.2"))
        XCTAssertEqual(subject, FeatureSuggestion.subject(appName: "GainPlate", version: "1.2"))
    }

    func testTextsExistInBothLanguages() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in ["gp41.suggest", "gp41.suggest.footer", "gp41.mail.subject"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, language + " " + key)
            }
        }
    }
}
