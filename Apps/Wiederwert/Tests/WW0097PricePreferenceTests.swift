import XCTest
@testable import Wiederwert

/// WW-0097: Preis-Vorliebe in der Einrichtung. Reine Regeln, eigener Speicher je Test, keine Uhr beteiligt.
final class WW0097PricePreferenceTests: XCTestCase {
    private func freshDefaults() -> UserDefaults {
        let name = "WW0097Tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testStandardMarktwertUndSpeichern() {
        let defaults = freshDefaults()
        XCTAssertEqual(PricePreference.load(defaults: defaults), .same)
        defaults.set("lower", forKey: PricePreference.key)
        XCTAssertEqual(PricePreference.load(defaults: defaults), .lower)
        BoerseSetup.reset(defaults: defaults)
        XCTAssertEqual(PricePreference.load(defaults: defaults), .same, "„Alle Daten löschen“ vergisst die Vorliebe")
    }

    func testAnwendenFreundlichGerundet() {
        XCTAssertEqual(PricePreference.same.applied(to: 27), 27)
        XCTAssertEqual(PricePreference.lower.applied(to: 30), 25, "27 → 25 (5er-Schritte ab 20)")
        XCTAssertEqual(PricePreference.higher.applied(to: 30), 35, "33 → 35")
        XCTAssertEqual(PricePreference.lower.applied(to: 10), 9)
        XCTAssertEqual(PricePreference.lower.applied(to: 1), 1, "nie unter 1")
    }

    func testVorgewaehlterPreisFolgtDerVorliebe() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let mid = try XCTUnwrap(PriceStep.chooseOrientation(analysis)).askingPrice
        let same = try XCTUnwrap(ResultPreselect.price(decision: nil, analysis: analysis, showPrice: true, surfaceOn: true))
        XCTAssertEqual(same.askingPrice, mid)
        let lower = try XCTUnwrap(ResultPreselect.price(decision: nil, analysis: analysis, showPrice: true, surfaceOn: true,
                                                        preference: .lower))
        XCTAssertEqual(lower.askingPrice, PricePreference.lower.applied(to: mid))
        XCTAssertLessThanOrEqual(lower.askingPrice, mid)
        let own = PriceDecision(askingPrice: 12, origin: .own)
        XCTAssertEqual(ResultPreselect.price(decision: own, analysis: analysis, showPrice: true, surfaceOn: true, preference: .higher),
                       own, "eigene Wahl bleibt")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["pricePref.title", "pricePref.lower", "pricePref.same", "pricePref.higher"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
