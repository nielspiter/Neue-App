import XCTest
@testable import GainPlate

/// GP-0175: Serie in Stufe 2 abschaltbar. Ab Werk sichtbar wie bisher; der Schutz geht immer vor (Schalter macht die
/// Serie nie sichtbar, wo `Z2Streak.shows` sie verbietet); Zugang nur über `SurfaceStyle.isStage2` (D237); DE und EN.
final class Z2Gp0175StreakSwitchTests: XCTestCase {
    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0175-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2StreakSwitch.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2StreakSwitch.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2StreakSwitch.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testVisibleByDefaultLikeBefore() {
        let d = defaults(stage2: true)
        XCTAssertFalse(Z2StreakSwitch.isHidden(defaults: d))
        XCTAssertTrue(Z2StreakSwitch.shows(streakAllowed: true, hidden: Z2StreakSwitch.isHidden(defaults: d)))
    }

    func testHidingHidesAndNeverOverridesProtection() {
        let d = defaults(stage2: true)
        d.set(true, forKey: Z2StreakSwitch.hiddenKey)
        XCTAssertTrue(Z2StreakSwitch.isHidden(defaults: d))
        XCTAssertFalse(Z2StreakSwitch.shows(streakAllowed: true, hidden: true))
        // Schutz/Pause/Stufe 1: nie sichtbar, egal wie der Schalter steht.
        XCTAssertFalse(Z2StreakSwitch.shows(streakAllowed: false, hidden: false))
        XCTAssertFalse(Z2StreakSwitch.shows(streakAllowed: false, hidden: true))
        for state in GateState.allCombinations where state.protection || state.paused {
            let allowed = Z2Streak.shows(stage2: true, plan: nil, gate: state)
            XCTAssertFalse(Z2StreakSwitch.shows(streakAllowed: allowed, hidden: false), state.refreshKey)
        }
    }

    func testTextsInBothLanguagesWithoutPressure() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in Z2StreakSwitch.keys {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(key) \(lang)")
                for word in ["verlier", "lose", "verpass", "miss"] {
                    XCTAssertFalse(value.lowercased().contains(word), "\(key) \(lang): \(word)")
                }
            }
        }
    }
}
