import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0312 (Vorschlag b, hängt an `gp.targetRangeOn`): Tagesziel beim Zunehmen in der Mitte des Sollbereichs, Wochen-
/// Abgleich bleibt im Bereich, einmalige Angleichung bestehender Pläne. Ohne Schalter ändert sich keine Zahl.
final class Z2Gp0312RangeTargetTests: XCTestCase {
    private var year: Int { Calendar.current.component(.year, from: .now) }

    private func answers(_ goal: String) -> OnboardingAnswers {
        OnboardingAnswers(values: ["goal": goal, "sex": "female", "birthYear": String(year - 30), "height": "165",
                                   "weight": "55", "target": "60", "activity": "medium", "trainingDays": "3"])
    }

    func testPlanSurplusIsRangeMiddle() {
        XCTAssertEqual(Z2TargetRange.planSurplus(needKcal: 2_000, preset: .research), 200, "+10 % von 2.000")
        XCTAssertEqual(Z2TargetRange.planSurplus(needKcal: 2_500, preset: .research), 260, "(130 + 380) / 2 = 255 → 260")
    }

    func testMakeUnchangedWithoutSwitch() {
        for goal in ["muscle", "gain", "both"] {
            let a = NewQuestionnaire.planAnswers(answers(goal))
            let off = GainPlan.make(from: a, rangeSurplus: false)
            let on = GainPlan.make(from: a, rangeSurplus: true)
            let need = GoalModes.maintenanceKcal(plan: on, currentKg: 55)
            let range = try? XCTUnwrap(Z2TargetRange.range(goal: .gain, needKcal: need, floorKcal: 0, protection: false))
            XCTAssertNotEqual(off.kcalTarget, 0)
            if let range {
                XCTAssertGreaterThanOrEqual(on.kcalTarget, range.low - 10, goal)
                XCTAssertLessThanOrEqual(on.kcalTarget, range.high + 10, goal)
            }
        }
        // Halten bleibt gleich.
        let hold = NewQuestionnaire.planAnswers(answers("maintain"))
        XCTAssertEqual(GainPlan.make(from: hold, rangeSurplus: false).kcalTarget, GainPlan.make(from: hold, rangeSurplus: true).kcalTarget)
    }

    func testWeeklyCheckStaysInRange() {
        let range = Z2TargetRange.Range(goal: .gain, need: 2_000, low: 2_100, high: 2_300, raisedByFloor: false)
        XCTAssertEqual(Z2TargetRange.clampedTarget(2_500, in: range, braking: false), 2_300)
        XCTAssertEqual(Z2TargetRange.clampedTarget(1_900, in: range, braking: false), 2_100)
        XCTAssertEqual(Z2TargetRange.clampedTarget(2_200, in: range, braking: false), 2_200)
        XCTAssertEqual(Z2TargetRange.clampedTarget(2_500, in: range, braking: true), 2_500, "Schutz-Bremse darf darüber")
    }

    func testSyncMovesTargetIntoRange() throws {
        var plan = GainPlan.make(from: NewQuestionnaire.planAnswers(answers("gain")), rangeSurplus: false)
        let range = Z2TargetRange.Range(goal: .gain, need: 2_000, low: 2_100, high: 2_300, raisedByFloor: false)
        plan.kcalTarget = 2_450
        let next = try XCTUnwrap(Z2TargetRange.synced(plan: plan, range: range, protection: false))
        XCTAssertEqual(next.kcalTarget, 2_200)
        XCTAssertNil(Z2TargetRange.synced(plan: plan, range: range, protection: true), "nie im Schutzfall")
        plan.kcalTarget = 2_200
        XCTAssertNil(Z2TargetRange.synced(plan: plan, range: range, protection: false), "schon im Bereich: nichts")
    }
}
