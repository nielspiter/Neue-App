import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0132 (Inventar Nr. 94): Live-Aktivität „Noch offen heute“. Ab Werk aus, nur Stufe 2, nie im Schutzfall,
/// nie zahlenarm; Werte gerundet, nie unter 0.
final class Z2Gp0132LiveActivityTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        super.setUp()
        suite = "gp0132.live.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    func testValuesAreRoundedAndNeverNegative() throws {
        let v = try XCTUnwrap(KcalActivityValues.make(eaten: 1_234.6, target: 2_500.4, protein: 80.5))
        XCTAssertEqual(v.eaten, 1_235)
        XCTAssertEqual(v.target, 2_500)
        XCTAssertEqual(v.remaining, 1_265)
        XCTAssertEqual(v.protein, 81)
        let over = try XCTUnwrap(KcalActivityValues.make(eaten: 3_000, target: 2_500, protein: 0))
        XCTAssertEqual(over.remaining, 0)
        XCTAssertNil(KcalActivityValues.make(eaten: 100, target: 0, protein: 0))
        XCTAssertNil(KcalActivityValues.make(eaten: .nan, target: 2_000, protein: 0))
    }

    func testOffByDefaultAndOnlyAfterOwnChoice() {
        XCTAssertFalse(Z2LiveActivity.isWanted(gate: .normal, hasPlan: true, defaults: defaults))
        defaults.set(true, forKey: Z2LiveActivity.defaultsKey)
        XCTAssertTrue(Z2LiveActivity.isWanted(gate: .normal, hasPlan: true, defaults: defaults))
        XCTAssertFalse(Z2LiveActivity.isWanted(gate: .normal, hasPlan: false, defaults: defaults))
    }

    func testNeverInProtectionOrFewNumbersOrStage1() {
        defaults.set(true, forKey: Z2LiveActivity.defaultsKey)
        XCTAssertTrue(Z2LiveActivity.isAllowed(gate: .normal, defaults: defaults))
        XCTAssertTrue(Z2LiveActivity.isAllowed(gate: .littleAppetiteOnly, defaults: defaults))
        XCTAssertFalse(Z2LiveActivity.isAllowed(gate: .protectionCase, defaults: defaults))
        XCTAssertFalse(Z2LiveActivity.isWanted(gate: .protectionCase, hasPlan: true, defaults: defaults))
        XCTAssertFalse(Z2LiveActivity.isAllowed(gate: .fewNumbersOnly, defaults: defaults))
        for gate in GateState.allCombinations where gate.protection {
            XCTAssertFalse(Z2LiveActivity.isAllowed(gate: gate, defaults: defaults), "\(gate)")
        }
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2LiveActivity.isAllowed(gate: .normal, defaults: defaults))
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2LiveActivity.isAllowed(gate: .normal, defaults: defaults))
    }

    func testTextsExistInBothLanguages() throws {
        for lang in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: lang))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in ["gp132.live.title", "gp132.live.toggle", "gp132.live.footer", "gp132.live.footer.off"] {
                XCTAssertFalse((table[key] ?? "").isEmpty, "\(lang): \(key)")
            }
        }
    }
}
