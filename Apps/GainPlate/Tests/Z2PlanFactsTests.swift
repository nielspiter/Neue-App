import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0066 (D236, Stufe 2 Nr. 30): Karte „Deine Angaben“ unter den Zielwerten, nur Anzeige, im Schutzfall ohne Zeilen.
final class Z2PlanFactsTests: XCTestCase {
    private func answers(_ goal: String, ed: String = "no") -> OnboardingAnswers {
        let year = Calendar.current.component(.year, from: .now) - 30
        let values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": "90",
            "activity": "medium", "trainingDays": "4", "edHistory": ed, "target": "95"
        ]
        return OnboardingAnswers(values: values)
    }

    private func plan(_ goal: String = NewQuestionnaire.buildRaw) -> GainPlan {
        let input = answers(goal)
        let normalized: OnboardingAnswers = NewQuestionnaire.planAnswers(input)
        return P8Questionnaire.adjust(GainPlan.make(from: normalized, now: Date(timeIntervalSince1970: 1_800_000_000)), answers: input)
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private func defaults(newSurface: Bool, stage2: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2planfacts-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    // MARK: Zeilen

    func testRowsShowSavedAnswersInOrder() {
        let p = plan()
        let rows = Z2PlanFacts.rows(plan: p)
        XCTAssertEqual(rows.map(\.labelKey), ["s2.plan.facts.goal", "s2.plan.facts.start",
                                              "s2.plan.facts.target", "s2.plan.facts.height"])
        XCTAssertEqual(rows[0].value, T(Z2PlanFacts.goalKey(p.goal)))
        XCTAssertEqual(rows[1].value, Units.massText(p.startWeight))
        XCTAssertEqual(rows[2].value, Units.massText(p.targetWeight))
        XCTAssertEqual(rows[3].value, Units.lengthText(p.heightCm))
    }

    func testMaintainGoalUsesItsOwnLabel() {
        let p = plan("maintain")
        XCTAssertEqual(p.goal, .maintain)
        XCTAssertEqual(Z2PlanFacts.rows(plan: p).first?.value, T("all1.q.goal.maintain"))
    }

    func testNoPlanNoRows() {
        XCTAssertTrue(Z2PlanFacts.rows(plan: nil).isEmpty)
    }

    func testMissingMeasureIsLeftOut() {
        var p = plan()
        p.heightCm = 0
        p.targetWeight = 0
        let labels = Z2PlanFacts.rows(plan: p).map(\.labelKey)
        XCTAssertEqual(labels, ["s2.plan.facts.goal", "s2.plan.facts.start"])
    }

    // MARK: Schutzfall

    func testProtectionShowsNoRows() {
        var p = plan()
        p.edCaution = true
        XCTAssertTrue(Z2PlanFacts.rows(plan: p).isEmpty)
        var low = plan("maintain")
        low.lowBMI = true
        XCTAssertTrue(Z2PlanFacts.rows(plan: low).isEmpty)
    }

    // MARK: Schalter

    func testShownOnlyWithStage2AndNewSurface() {
        XCTAssertTrue(Z2PlanFacts.isShown(defaults: defaults(newSurface: true, stage2: true)))
        XCTAssertFalse(Z2PlanFacts.isShown(defaults: defaults(newSurface: true, stage2: false)))
        XCTAssertFalse(Z2PlanFacts.isShown(defaults: defaults(newSurface: false, stage2: true)))
    }

    // MARK: Texte

    func testAllKeysExistInBothLanguagesWithoutPlaceholders() throws {
        for language in ["de", "en"] {
            let t = try table(language)
            for key in Z2PlanFacts.allKeys {
                let s = try XCTUnwrap(t[key], "\(language) \(key)")
                XCTAssertFalse(s.contains("%"), "\(language) \(key): \(s)")
            }
        }
    }
}
