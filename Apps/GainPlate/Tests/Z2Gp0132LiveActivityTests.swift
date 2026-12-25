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

/// GP-0155 (D307): Live-Aktivität und Widgets im Schutzfall und in der zahlenarmen Ansicht: keine Zielzahlen, keine
/// Wertung. Prüft alle Zustände; Stufe 2 nur über `SurfaceStyle.isStage2`.
final class Z2Gp0155WidgetProtectionTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        super.setUp()
        suite = "gp0155.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    /// Die App schreibt für die Widgets genau diese zwei Merker (`ProtectionRefresh.apply`).
    private func written(_ gate: GateState, lockStored: Bool) -> (numberFree: Bool, lock: Bool) {
        (!ProtectionGate.showsNumbers(.homeWidget, gate), ProtectionGate.lockScreenNumbers(stored: lockStored, gate))
    }

    func testWidgetsShowNoNumbersInProtectionOrFewNumbers() {
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: defaults))
        for gate in GateState.allCombinations {
            for lockStored in [false, true] {
                for isLockScreen in [false, true] {
                    let w = written(gate, lockStored: lockStored)
                    let hides = GainWidget.hidesNumbers(numberFree: w.numberFree, lockNumbers: w.lock, isLockScreen: isLockScreen)
                    if gate.protection || gate.numberFree {
                        XCTAssertTrue(hides, "\(gate) lock=\(lockStored) lockScreen=\(isLockScreen)")
                    }
                    if isLockScreen && !lockStored { XCTAssertTrue(hides, "\(gate)") }
                    if !isLockScreen && !gate.protection && !gate.numberFree { XCTAssertFalse(hides, "\(gate)") }
                }
            }
        }
    }

    func testLiveActivityNeverRunsWithoutNumbersInAnyState() {
        defaults.set(true, forKey: Z2LiveActivity.defaultsKey)
        for gate in GateState.allCombinations {
            let allowed = Z2LiveActivity.isAllowed(gate: gate, defaults: defaults)
            if gate.protection || gate.numberFree {
                XCTAssertFalse(allowed, "\(gate)")
                XCTAssertFalse(Z2LiveActivity.isWanted(gate: gate, hasPlan: true, defaults: defaults), "\(gate)")
            }
            // Gleiche Regel wie das Sperrbildschirm-Widget: nie Live-Aktivität, wo dessen Zahlen ausgeblendet sind.
            if !ProtectionGate.showsNumbers(.lockWidget, gate) { XCTAssertFalse(allowed, "\(gate)") }
        }
    }

    func testNeutralWidgetTextsHaveNoNumbersAndNoJudgement() throws {
        let widgetDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Widget")
        for lang in ["de", "en"] {
            let url = widgetDir.appendingPathComponent("\(lang).lproj/Localizable.strings")
            guard let table = NSDictionary(contentsOf: url) as? [String: String] else { continue }
            for key in ["prot4.widget.neutral", "prot4.widget.neutral.short"] {
                let text = try XCTUnwrap(table[key], "\(lang): \(key)")
                XCTAssertFalse(text.isEmpty)
                XCTAssertNil(text.rangeOfCharacter(from: .decimalDigits), "\(lang): \(key)")
                XCTAssertFalse(text.lowercased().contains("kcal"), "\(lang): \(key)")
            }
        }
    }
}
