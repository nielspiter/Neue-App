import XCTest
@testable import GainPlate

/// GP-0178 (GainPlate · Masterplan Nr. 1, E10): verbrannte Kalorien werden nicht aufs Tagesziel gerechnet.
@MainActor
final class Z2Gp0178BurnedSeparateTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    func testNeverAddsToGoalByDefault() {
        XCTAssertFalse(Z2Activity.addsToGoal)
        let d = UserDefaults(suiteName: "z2gp0178-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        let store = Z2ActivityStore()
        store.optedIn = true
        store.setForTesting(day: now, steps: 9000, burned: 700)
        XCTAssertEqual(Z2Activity.goalBonus(day: now, gate: .normal, store: store, defaults: d), 0)
    }

    func testSeparateLineInBothLanguages() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            let value = table.localizedString(forKey: "gp178.bonus.separate", value: "__fehlt__", table: nil)
            XCTAssertNotEqual(value, "__fehlt__", lang)
            XCTAssertFalse(value.lowercased().contains("profil") || value.lowercased().contains("profile"), lang)
        }
    }
}
