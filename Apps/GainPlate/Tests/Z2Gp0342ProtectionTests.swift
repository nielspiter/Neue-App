import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0342 Schutz-Bündel: (1) „Ziel neu berechnen“ speichert ohne Freigabe nie einen Abnehm-Plan (H1); (2) eigene
/// Grenzen nie zu weit unter dem Bedarf: Zunehmen nicht darunter, Halten höchstens 200 kcal darunter, auch für ältere
/// gespeicherte Werte und im Wochen-Abgleich.
@MainActor
final class Z2Gp0342ProtectionTests: XCTestCase {
    private var year: Int { Calendar.current.component(.year, from: .now) }

    /// BMI 75/1,8² ≈ 23,1: ohne Sperre wäre Abnehmen nach `LoseRules.allowed` möglich (genau der Fall aus H1).
    private func answers(goal: String = "muscle") -> OnboardingAnswers {
        OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year - 30), "height": "180",
            "weight": "75", "target": "80", "activity": "medium", "trainingDays": "3"
        ])
    }

    private func plan(_ a: OnboardingAnswers) -> GainPlan {
        GainPlan.make(from: NewQuestionnaire.planAnswers(a), now: Date(timeIntervalSince1970: 1_760_000_000))
    }

    private func defaults() -> UserDefaults {
        let suite = "gp342-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    // MARK: H1

    func testRecalculationNeverBuildsALosePlanWithoutRelease() throws {
        let a = answers()
        let old = plan(a)
        var input = Z2Recalculate.current(plan: old, answers: a, latestKg: nil)
        input.goal = .lose
        let preview = Z2Recalculate.preview(input, plan: old, answers: a, protection: false, loseOffered: false)
        let next = try XCTUnwrap(preview.plan)
        XCTAssertEqual(next.goal, .maintain, "ohne Freigabe wird aus Abnehmen Halten, nie ein Abnehm-Plan")
        XCTAssertFalse(next.isLosing)
        XCTAssertEqual(preview.answers["goal"], GainPlan.Goal.maintain.rawValue, "gespeicherte Antworten ohne „lose“")
        let need: Double = preview.needKcal
        XCTAssertGreaterThanOrEqual(next.kcalTarget, need - Z2TargetRange.holdMaxBelowNeed - 10,
                                    "Tagesziel nicht unter dem Bedarf wie beim Abnehmen")
        XCTAssertTrue(preview.loseBlocked)
        XCTAssertEqual(Z2Recalculate.questionnaireGoal(.lose, old: old, loseOffered: false), GainPlan.Goal.maintain.rawValue)
        XCTAssertEqual(Z2Recalculate.questionnaireGoal(.lose, old: old, loseOffered: true), GainPlan.Goal.lose.rawValue)
    }

    func testBlockedPreviewIsNeverSaved() throws {
        let a = answers()
        let old = plan(a)
        var input = Z2Recalculate.current(plan: old, answers: a, latestKg: nil)
        input.goal = .lose
        let preview = Z2Recalculate.preview(input, plan: old, answers: a, protection: false, loseOffered: false)
        let store = PlanStore()
        let before: GainPlan? = store.plan
        let d = defaults()
        XCTAssertFalse(Z2Recalculate.save(preview, planStore: store, oldRange: nil, defaults: d), "Speichern gesperrt")
        XCTAssertEqual(store.plan, before, "gespeicherter Plan unverändert")
        XCTAssertNil(d.object(forKey: WeeklyCheck.storageKey))
    }

    func testOldLosePlanShowsHoldInTheChoice() {
        var old = plan(answers())
        old.goal = .lose
        old.currentPhase = .lose
        let input = Z2Recalculate.current(plan: old, answers: answers(), latestKg: nil)
        if !LoseRules.offered { XCTAssertEqual(input.goal, .hold, "keine Auswahl „Abnehmen“ ohne Freigabe") }
    }

    // MARK: Untergrenze der eigenen Abstände

    func testLowerLimitPerGoal() {
        XCTAssertEqual(Z2TargetRange.maxBelowNeed(.gain), 0)
        XCTAssertEqual(Z2TargetRange.maxBelowNeed(.hold), 200)
        XCTAssertEqual(Z2TargetRange.maxBelowNeed(.lose), Z2TargetRange.maxDeficit)
        let gain = Z2TargetRange.range(goal: .gain, needKcal: 2_500, custom: .init(lower: -900, upper: -100), floorKcal: 1_500,
                                       protection: false)
        XCTAssertEqual(gain?.low, 2_500, "Zunehmen: untere Grenze nie unter dem Bedarf")
        XCTAssertEqual(gain?.high, 2_500)
        let hold = Z2TargetRange.range(goal: .hold, needKcal: 2_500, custom: .init(lower: -900, upper: 100), floorKcal: 1_500,
                                       protection: false)
        XCTAssertEqual(hold?.low, 2_300, "Halten: höchstens 200 kcal darunter")
        XCTAssertEqual(hold?.high, 2_600)
        let lose = Z2TargetRange.range(goal: .lose, needKcal: 2_500, custom: .init(lower: -900, upper: -400), floorKcal: 1_500,
                                       protection: false, loseOffered: true)
        XCTAssertEqual(lose?.low, 1_600, "nur Abnehmen (freigegeben) weiter nach unten")
        let blocked = Z2TargetRange.range(goal: .lose, needKcal: 2_500, custom: .init(lower: -900, upper: -400),
                                          floorKcal: 1_500, protection: false, loseOffered: false)
        XCTAssertEqual(blocked?.goal, .hold)
        XCTAssertEqual(blocked?.low, 2_300, "gesperrtes Abnehmen bekommt die Grenze von Halten")
        XCTAssertEqual(Z2TargetRange.hardLowerOffset(goal: .gain, needKcal: 2_500, floorKcal: 1_500, protection: false), 0)
        XCTAssertEqual(Z2TargetRange.hardLowerOffset(goal: .hold, needKcal: 2_500, floorKcal: 1_500, protection: false), -200)
        XCTAssertEqual(Z2TargetRange.hardLowerOffset(goal: .hold, needKcal: 1_600, floorKcal: 1_500, protection: false), -100,
                       "die Kalorien-Untergrenze greift zuerst")
    }

    func testStoredOffsetsAreLimitedOnLoad() {
        let d = defaults()
        d.set(-800.0, forKey: Z2TargetRange.lowerKey(.gain))
        d.set(-300.0, forKey: Z2TargetRange.upperKey(.gain))
        XCTAssertEqual(Z2TargetRange.customOffsets(for: .gain, defaults: d), .init(lower: 0, upper: 0))
        d.set(-800.0, forKey: Z2TargetRange.lowerKey(.hold))
        d.set(150.0, forKey: Z2TargetRange.upperKey(.hold))
        XCTAssertEqual(Z2TargetRange.customOffsets(for: .hold, defaults: d), .init(lower: -200, upper: 150))
        Z2TargetRange.saveCustom(.init(lower: -600, upper: 300), for: .hold, defaults: d)
        XCTAssertEqual(d.double(forKey: Z2TargetRange.lowerKey(.hold)), -200, "auch beim Speichern begrenzt")
    }

    func testWeeklyCheckNeverGoesBelowTheLimit() throws {
        let gain = try XCTUnwrap(Z2TargetRange.range(goal: .gain, needKcal: 2_500, custom: .init(lower: -900, upper: 300),
                                                     floorKcal: 1_500, protection: false))
        XCTAssertGreaterThanOrEqual(Z2TargetRange.clampedTarget(1_800, in: gain, braking: false), 2_500)
        let hold = try XCTUnwrap(Z2TargetRange.range(goal: .hold, needKcal: 2_500, custom: .init(lower: -900, upper: 200),
                                                     floorKcal: 1_500, protection: false))
        XCTAssertGreaterThanOrEqual(Z2TargetRange.clampedTarget(1_800, in: hold, braking: false), 2_300)
        XCTAssertGreaterThanOrEqual(Z2TargetRange.clampedTarget(1_800, in: hold, braking: true), 2_300)
    }

    // MARK: Prüfbefunde A–C

    func testOldLosePlanBecomesHoldOnLoad() throws {
        var old = plan(answers())
        old.goal = .lose
        old.currentPhase = .lose
        old.weeklyGainKg = 0.4
        let loaded = try XCTUnwrap(GoalModes.leavingLoseIfNotReleased(old, released: false))
        XCTAssertFalse(loaded.isLosing)
        XCTAssertEqual(loaded.goal, .maintain)
        XCTAssertGreaterThanOrEqual(loaded.kcalTarget, old.kcalTarget, "Tagesziel nie niedriger als vorher")
        XCTAssertEqual(GoalModes.leavingLoseIfNotReleased(old, released: true), old, "mit Freigabe unverändert")
        let gain = plan(answers())
        XCTAssertEqual(GoalModes.leavingLoseIfNotReleased(gain, released: false), gain, "Aufbau-Pläne unberührt")
    }

    func testRecalculationEndsARunningLosePhase() throws {
        var old = plan(answers(goal: "maintain"))
        old.currentPhase = .lose
        var input = Z2Recalculate.current(plan: old, answers: answers(goal: "maintain"), latestKg: nil)
        input.goal = .hold
        let preview = Z2Recalculate.preview(input, plan: old, answers: answers(goal: "maintain"), protection: false,
                                            loseOffered: false)
        XCTAssertEqual(preview.plan?.isLosing, false)
    }

    func testDefaultHoldStaysRecommended() {
        let suggestion = Z2TargetRange.goalLimited(Z2TargetRange.suggestion(for: .hold, needKcal: 2_500, preset: .owner),
                                                   goal: .hold)
        XCTAssertEqual(suggestion, .init(lower: -200, upper: 300))
        XCTAssertEqual(Z2Recalculate.badge(offsets: .init(lower: -200, upper: 200), suggestion: .init(lower: -200, upper: 200),
                                           hardLower: -200, upperWarning: false), .recommended)
        XCTAssertEqual(Z2Recalculate.badge(offsets: .init(lower: -200, upper: 100), suggestion: .init(lower: -200, upper: 200),
                                           hardLower: -200, upperWarning: false), .atLimit)
    }
}
