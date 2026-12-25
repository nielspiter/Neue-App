import XCTest
@testable import GainPlate

/// GP-0173: „Weitere Auswertungen“ auf „Fortschritt“ der Stufe 2. Gleiche Bereiche wie die alte Seite ohne „Körper“
/// (eigene Karte) und ohne „Gewicht“ (steht oben), im Schutzfall ohne Verbrauch; Zugang nur Stufe 2 (D237).
final class Z2Gp0173MoreAreasTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0173-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2MoreAreas.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2MoreAreas.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2MoreAreas.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testSameAreasAsOldPageWithoutBodyAndWeight() {
        XCTAssertEqual(Z2MoreAreas.areas(gate: .normal), [.energy, .everyday, .review, .journey])
        for state in GateState.allCombinations {
            let old = ProgressArea.groups(for: state)
            let new = Z2MoreAreas.areas(gate: state)
            XCTAssertEqual(new, old.filter { $0 != .body }, state.refreshKey)
        }
    }

    func testNoEnergyInProtection() {
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(Z2MoreAreas.areas(gate: state).contains(.energy), state.refreshKey)
            XCTAssertTrue(Z2MoreAreas.areas(gate: state).contains(.journey), state.refreshKey)
        }
    }

    func testEveryRowHasTitleAndPurpose() {
        for area in Z2MoreAreas.areas(gate: .normal) {
            XCTAssertFalse(area.title.hasPrefix("casc3."), area.rawValue)
            XCTAssertFalse(area.purpose.hasPrefix("casc3."), area.rawValue)
        }
        XCTAssertFalse(T("casc3.prog.more").hasPrefix("casc3."))
    }
}
