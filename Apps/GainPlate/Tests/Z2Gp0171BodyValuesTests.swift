import XCTest
@testable import GainPlate

/// GP-0171: Karte „Körper“ auf „Fortschritt“ der Stufe 2. Letzte Taille mit Veränderung, letztes Körperfett mit Messweg,
/// nie Zahlen im Schutzfall oder zahlenarm, Zugang nur über `SurfaceStyle.isStage2` (D237), Texte DE und EN.
final class Z2Gp0171BodyValuesTests: XCTestCase {
    private let base = Date(timeIntervalSince1970: 1_800_000_000)
    private func day(_ n: Int) -> Date { base.addingTimeInterval(86_400 * Double(n)) }

    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0171-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private let waists: [(date: Date, cm: Double)] = [
        (Date(timeIntervalSince1970: 1_800_000_000 + 86_400 * 10), 84.2),
        (Date(timeIntervalSince1970: 1_800_000_000), 86.0),
        (Date(timeIntervalSince1970: 1_800_000_000 + 86_400 * 5), 0)
    ]

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2BodyValues.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2BodyValues.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2BodyValues.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testLatestWaistAndChangeSinceFirst() {
        let m = Z2BodyValues.model(waists: waists, fats: [], gate: .normal, showsChanges: true)
        XCTAssertTrue(m.showsNumbers)
        XCTAssertEqual(m.waistCm, 84.2)
        XCTAssertEqual(m.waistChangeCm, -1.8)
        XCTAssertNil(m.fat)
        XCTAssertFalse(m.isEmpty)
    }

    func testNoChangeWithOneMeasurementOrWhenRuleSaysNo() {
        let one = Z2BodyValues.model(waists: [(day(0), 80)], fats: [], gate: .normal, showsChanges: true)
        XCTAssertEqual(one.waistCm, 80)
        XCTAssertNil(one.waistChangeCm)
        let noChanges = Z2BodyValues.model(waists: waists, fats: [], gate: .normal, showsChanges: false)
        XCTAssertEqual(noChanges.waistCm, 84.2)
        XCTAssertNil(noChanges.waistChangeCm)
    }

    func testLatestValidBodyFatWithMethod() {
        let fats: [(date: Date, percent: Double, method: String, source: String)] = [
            (day(1), 21.5, "scale", ""),
            (day(9), 19.8, "caliper", ""),
            (day(12), 80, "scale", "")          // außerhalb des Bereichs: zählt nicht
        ]
        let m = Z2BodyValues.model(waists: [], fats: fats, gate: .normal, showsChanges: true)
        XCTAssertEqual(m.fat, Z2BodyValues.Fat(percent: 19.8, method: "caliper", fromHealth: false))
        let health = Z2BodyValues.model(waists: [], fats: [(day(2), 18, "other", "health")], gate: .normal, showsChanges: true)
        XCTAssertEqual(health.fat?.fromHealth, true)
        XCTAssertEqual(Z2BodyValues.methodText(health.fat!), T("bodyx.fromHealth"))
    }

    func testEmptyWithoutValues() {
        let m = Z2BodyValues.model(waists: [(day(0), 0)], fats: [], gate: .normal, showsChanges: true)
        XCTAssertTrue(m.isEmpty)
        XCTAssertTrue(m.showsNumbers)
    }

    func testNoNumbersInProtectionOrFewNumbers() {
        let fats: [(date: Date, percent: Double, method: String, source: String)] = [(day(1), 20, "scale", "")]
        for state in GateState.allCombinations {
            let m = Z2BodyValues.model(waists: waists, fats: fats, gate: state, showsChanges: true)
            if state.protection || state.fewNumbersChosen {
                XCTAssertFalse(m.showsNumbers, state.refreshKey)
                XCTAssertNil(m.waistCm, state.refreshKey)
                XCTAssertNil(m.waistChangeCm, state.refreshKey)
                XCTAssertNil(m.fat, state.refreshKey)
            } else {
                XCTAssertTrue(m.showsNumbers, state.refreshKey)
                XCTAssertNotNil(m.fat, state.refreshKey)
            }
        }
    }

    func testTextsExistInBothLanguagesWithoutPressure() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in Z2BodyValues.keys {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(key) \(lang)")
                XCTAssertFalse(value.isEmpty, "\(key) \(lang)")
                let lower = value.lowercased()
                for word in ["ziel", "goal", "zu viel", "too much", "ca.", "≈"] {
                    XCTAssertFalse(lower.contains(word), "\(key) \(lang): \(word)")
                }
            }
            let since = String(format: table.localizedString(forKey: "gp171.since", value: "", table: nil), "-1,8 cm")
            XCTAssertTrue(since.contains("-1,8 cm"), lang)
        }
    }
}
