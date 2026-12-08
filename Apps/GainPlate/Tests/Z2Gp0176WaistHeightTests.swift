import XCTest
@testable import GainPlate

/// GP-0176: Taille geteilt durch Körpergröße in der Karte „Körper“ (Stufe 2). Nur mit Taille und gültiger Größe,
/// nie im Schutzfall oder zahlenarm, keine Grenzwerte oder Wertungswörter im Text.
final class Z2Gp0176WaistHeightTests: XCTestCase {
    private let day0 = Date(timeIntervalSince1970: 1_800_000_000)

    func testRatioRoundedToTwoDecimals() {
        XCTAssertEqual(Z2BodyValues.waistToHeight(waistCm: 84, heightCm: 180), 0.47)
        XCTAssertEqual(Z2BodyValues.waistToHeight(waistCm: 90, heightCm: 180), 0.5)
    }

    func testNoRatioWithoutValidValues() {
        XCTAssertNil(Z2BodyValues.waistToHeight(waistCm: nil, heightCm: 180))
        XCTAssertNil(Z2BodyValues.waistToHeight(waistCm: 0, heightCm: 180))
        XCTAssertNil(Z2BodyValues.waistToHeight(waistCm: 84, heightCm: nil))
        XCTAssertNil(Z2BodyValues.waistToHeight(waistCm: 84, heightCm: 40))
        XCTAssertNil(Z2BodyValues.waistToHeight(waistCm: 84, heightCm: 300))
    }

    func testModelCarriesRatioOnlyWithNumbers() {
        let waists: [(date: Date, cm: Double)] = [(day0, 86)]
        let m = Z2BodyValues.model(waists: waists, fats: [], gate: .normal, showsChanges: true, heightCm: 172)
        XCTAssertEqual(m.waistToHeight, 0.5)
        let noHeight = Z2BodyValues.model(waists: waists, fats: [], gate: .normal, showsChanges: true)
        XCTAssertNil(noHeight.waistToHeight)
        for state in GateState.allCombinations where state.protection || state.fewNumbersChosen {
            let hidden = Z2BodyValues.model(waists: waists, fats: [], gate: state, showsChanges: true, heightCm: 172)
            XCTAssertNil(hidden.waistToHeight, state.refreshKey)
        }
    }

    func testTextsNeutralInBothLanguages() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in ["gp176.ratio", "gp176.ratio.d"] {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(key) \(lang)")
                let lower = value.lowercased()
                for word in ["0,5", "0.5", "risiko", "risk", "gesund", "healthy", "zu hoch", "too high", "gut", "good"] {
                    XCTAssertFalse(lower.contains(word), "\(key) \(lang): \(word)")
                }
            }
        }
    }
}
