import XCTest
@testable import Wiederwert

/// WW-0119: Der Satz zum vorgewählten Preis passt zur Preis-Vorliebe (keine unbelegte Aussage „Mitte“).
final class WW0119PreselectLabelTests: XCTestCase {
    func testJeVorliebeEigenerSatz() throws {
        let keys = PricePreference.allCases.map(ResultPreselect.labelKey)
        XCTAssertEqual(Set(keys).count, 3)
        XCTAssertEqual(ResultPreselect.labelKey(.same), "result.price.preselected")
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            let texts = keys.map { bundle.localizedString(forKey: $0, value: "__fehlt__", table: nil) }
            XCTAssertFalse(texts.contains("__fehlt__"), lang)
            XCTAssertEqual(Set(texts).count, 3, "\(lang): drei verschiedene Sätze")
            XCTAssertTrue(texts[PricePreference.allCases.firstIndex(of: .lower)!].contains("10"), lang)
        }
    }

    func testFaktorPasstZumSatz() {
        XCTAssertEqual(PricePreference.lower.factor, 0.9, accuracy: 0.0001)
        XCTAssertEqual(PricePreference.higher.factor, 1.1, accuracy: 0.0001)
    }
}
