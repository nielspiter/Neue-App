import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0092 (D262): Profil-Kopf in Stufe 2: Schalter nur über `SurfaceStyle.isStage2`, ca.-Werte höchstens einmal,
/// im Schutzfall und zahlenarm keine Zielwerte, Texte DE und EN vorhanden, kurz und ohne Versprechen.
final class Z2Gp0092ProfileHeaderTests: XCTestCase {
    private func defaults(newSurface: Bool = true, stage2: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0092-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    private func plan(lowBMI: Bool = false, ed: Bool = false) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        var p = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
        p.lowBMI = lowBMI
        p.edCaution = ed
        return p
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testSwitchOnlyViaSurfaceStyle() {
        XCTAssertTrue(Z2ProfileHeader.isOn(defaults: defaults(stage2: true), fallback: false))
        XCTAssertFalse(Z2ProfileHeader.isOn(defaults: defaults(stage2: false), fallback: true))
        XCTAssertTrue(Z2ProfileHeader.isOn(defaults: defaults(stage2: nil), fallback: true))
        XCTAssertFalse(Z2ProfileHeader.isOn(defaults: defaults(stage2: nil), fallback: false))
        XCTAssertFalse(Z2ProfileHeader.isOn(defaults: defaults(newSurface: false, stage2: true), fallback: true))
    }

    func testNoPlanNoHeader() {
        XCTAssertNil(Z2ProfileHeader.model(plan: nil, gate: GateState()))
    }

    func testHeaderShowsGoalAndRoundedValues() throws {
        let p = plan()
        let head = try XCTUnwrap(Z2ProfileHeader.model(plan: p, gate: GateState()))
        XCTAssertEqual(head.labelKey, Z2ProfileHeader.labelKey)
        XCTAssertEqual(head.goalKey, Z2PlanFacts.goalKey(p.goal))
        let summary = try XCTUnwrap(head.summary)
        XCTAssertEqual(summary.kcal, ApproxDisplay.kcal(p.kcalTarget).whole)
        XCTAssertEqual(summary.protein, ApproxDisplay.protein(p.proteinTarget).whole)
    }

    func testProtectionHasNoTargets() throws {
        for p in [plan(lowBMI: true), plan(ed: true)] {
            let head = try XCTUnwrap(Z2ProfileHeader.model(plan: p, gate: GateState()))
            XCTAssertNil(head.goalKey)
            XCTAssertNil(head.summary)
            XCTAssertEqual(head.labelKey, Z2ProfileHeader.protectedLabelKey)
        }
        let head = try XCTUnwrap(Z2ProfileHeader.model(plan: plan(), gate: GateState(protection: true)))
        XCTAssertNil(head.summary)
        XCTAssertNil(head.goalKey)
    }

    func testFewNumbersHasNoValues() throws {
        for state in GateState.allCombinations where !ProtectionGate.showsNumbers(.planHeader, state) && !state.protection {
            let head = try XCTUnwrap(Z2ProfileHeader.model(plan: plan(), gate: state))
            XCTAssertNil(head.summary, state.refreshKey)
        }
    }

    func testTextsDeAndEn() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in Z2ProfileHeader.allKeys {
                let text = try XCTUnwrap(t[key], "\(language) \(key)")
                XCTAssertFalse(text.isEmpty, key)
                XCTAssertLessThanOrEqual(text.count, 90, key)
                XCTAssertFalse(text.lowercased().contains("garantiert"), key)
                XCTAssertFalse(text.lowercased().contains("guaranteed"), key)
            }
            // „ca.“ genau einmal: nur in der Zusammenfassung, nicht im Vorlesetext.
            let summary = String(format: try XCTUnwrap(t[Z2ProfileHeader.summaryKey]), "2.800", "140")
            XCTAssertEqual(NewSurfaceWording.approxCount(summary), 1, language)
            let spoken = String(format: try XCTUnwrap(t[Z2ProfileHeader.spokenKey]), "2.800", "140")
            XCTAssertEqual(NewSurfaceWording.approxCount(spoken), 0, language)
        }
    }
}
