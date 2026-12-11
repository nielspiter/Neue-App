import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0341 (Vorschau „Ein einziges Zunehmen“, Entscheidung offen): ab Werk aus; an rechnet „Aufbauen“ wie
/// „Muskeln aufbauen“ und alle Aufbau-Wege heißen „Zunehmen“. Halten, Körperumbau und Abnehmen bleiben.
final class Z2Gp0341SingleGainTests: XCTestCase {
    private func answers(_ goal: String, pace: String? = nil) -> OnboardingAnswers {
        var a = OnboardingAnswers()
        a["goal"] = goal
        a["sex"] = "male"
        a["birthYear"] = "1995"
        a["height"] = "180"
        a["weight"] = "68"
        a["target"] = "74"
        a["activity"] = "medium"
        a["trainingDays"] = "2"
        a["edHistory"] = "no"
        if let pace { a[NewQuestionnaire.paceID] = pace }
        return a
    }

    func testOffByDefault() {
        let suite = "gp341-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertFalse(Z2PreviewFlags.singleGain(defaults: d))
        XCTAssertEqual(NewQuestionnaire.planAnswers(answers(NewQuestionnaire.buildRaw), singleGain: false)["goal"], "both",
                       "aus: wie bisher (Tempo standard)")
    }

    func testSingleGainMapsBuildToMuscle() {
        let fast = NewQuestionnaire.planAnswers(answers(NewQuestionnaire.buildRaw, pace: "fast"), singleGain: true)
        XCTAssertEqual(fast["goal"], GainPlan.Goal.muscle.rawValue, "auch eine alte Tempo-Antwort zählt nicht mehr")
        let plan = GainPlan.make(from: fast, rangeSurplus: false)
        XCTAssertEqual(plan.weeklyGainKg, GainPlan.make(from: answers("muscle"), rangeSurplus: false).weeklyGainKg, accuracy: 0.001)
        XCTAssertEqual(NewQuestionnaire.planAnswers(answers("maintain"), singleGain: true)["goal"], "maintain")
        XCTAssertEqual(NewQuestionnaire.planAnswers(answers(RecompGoal.raw), singleGain: true)["goal"], RecompGoal.raw)
    }

    func testGoalNameIsGainForAllBuildGoals() {
        for goal in [GainPlan.Goal.muscle, .gain, .both] {
            XCTAssertEqual(Z2PlanFacts.goalKey(goal, singleGain: true), "gp300.goal.gain")
        }
        XCTAssertEqual(Z2PlanFacts.goalKey(.both, singleGain: false), "q.goal.both")
        XCTAssertEqual(Z2PlanFacts.goalKey(.maintain, singleGain: true), "all1.q.goal.maintain")
    }
}
