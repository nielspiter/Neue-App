import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0099 (D269): Profil-Zeile „Sprache“ in Stufe 2 zeigt die aktuelle App-Sprache.
final class Z2Gp0099LanguageRowTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        super.setUp()
        suite = "gp0099.language.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    func testNamesForGermanAndEnglish() {
        XCTAssertEqual(Z2LanguageRow.currentName(preferred: ["de"]), "Deutsch")
        XCTAssertEqual(Z2LanguageRow.currentName(preferred: ["en"]), "English")
        XCTAssertEqual(Z2LanguageRow.currentName(preferred: ["de-DE"]), "Deutsch")
    }

    func testNoLanguageShowsDash() {
        XCTAssertEqual(Z2LanguageRow.currentName(preferred: []), "–")
    }

    func testShownOnlyOnNewSurfaceStage2() {
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2LanguageRow.isShown(defaults: defaults))
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2LanguageRow.isShown(defaults: defaults), "Stufe 1 bleibt ohne diese Zeile")
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2LanguageRow.isShown(defaults: defaults))
    }

    func testTextsExistInGermanAndEnglish() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in ["ns.language", "gp99.language.spoken", "gp99.language.hint"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(language) fehlt: \(key)")
            }
        }
    }
}
