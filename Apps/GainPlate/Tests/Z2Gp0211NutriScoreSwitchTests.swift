import XCTest
@testable import GainPlate

/// GP-0211 (E10, zurückgehalten bis zur Antwort des Inhabers): Schalter für den Nutri-Score. Ab Werk sichtbar wie bisher;
/// eingeschaltet nur in Stufe 2 weg. Beide Stellungen bleiben getestet.
final class Z2Gp0211NutriScoreSwitchTests: XCTestCase {

    func testDefaultLeavesEverythingAsBefore() {
        XCTAssertFalse(Z2NoFoodGrades.enabled, "ab Werk unverändert")
        XCTAssertFalse(Z2NoFoodGrades.hides(stage2: true))
        XCTAssertFalse(Z2NoFoodGrades.hides(stage2: false))
        XCTAssertEqual(Z2NoFoodGrades.shown("b", hidden: Z2NoFoodGrades.hides(stage2: true)), "b")
    }

    func testSwitchedOnHidesOnlyInStage2() {
        XCTAssertTrue(Z2NoFoodGrades.hides(stage2: true, enabled: true))
        XCTAssertFalse(Z2NoFoodGrades.hides(stage2: false, enabled: true))
        XCTAssertNil(Z2NoFoodGrades.shown("a", hidden: Z2NoFoodGrades.hides(stage2: true, enabled: true)))
        XCTAssertEqual(Z2NoFoodGrades.shown("a", hidden: Z2NoFoodGrades.hides(stage2: false, enabled: true)), "a")
        XCTAssertNil(Z2NoFoodGrades.shown(nil, hidden: false))
    }

    func testStage2OnlyViaSurfaceStyle() {
        let d = UserDefaults(suiteName: "z2gp0211-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(Z2NoFoodGrades.hidesNow(defaults: d), Z2NoFoodGrades.enabled)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2NoFoodGrades.hidesNow(defaults: d))
    }

    /// Jede Stelle, die den Nutri-Score zeigt, fragt die Regel ab.
    func testEveryDisplaySiteAsksTheRule() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        guard let walker = FileManager.default.enumerator(at: views, includingPropertiesForKeys: nil) else { return XCTFail() }
        var sites = 0
        for case let url as URL in walker where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            for line in text.split(separator: "\n") where line.contains("product.nutriScore") {
                sites += 1
                XCTAssertTrue(line.contains("Z2NoFoodGrades.shown("), "\(url.lastPathComponent): \(line)")
            }
        }
        XCTAssertGreaterThanOrEqual(sites, 3, "Mengen-Blatt, Fußtext, Trefferzeile")
    }
}
