import XCTest
import PhotoCore
@testable import GainPlate

/// Auflage Prüfer „Angaben“: Angaben ändern, Plan mit denselben Regeln wie nach dem Fragebogen neu rechnen.
@MainActor
final class PersonalDataUpdateTests: XCTestCase {
    private var year: Int { Calendar.current.component(.year, from: .now) }

    private func answers(height: String = "170", weight: String = "65", goal: String = "muscle",
                         target: String = "72") -> OnboardingAnswers {
        OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year - 25), "height": height,
            "weight": weight, "target": target, "activity": "medium", "trainingDays": "4"
        ])
    }

    private func plan(_ a: OnboardingAnswers) -> GainPlan { GainPlan.make(from: NewQuestionnaire.planAnswers(a)) }

    func testHeightChangeChangesKcalTarget() {
        let a = answers()
        let old = plan(a)
        let input = PersonalDataUpdate.Input(sex: .male, birthYear: year - 25, heightCm: 190)
        let result = PersonalDataUpdate.apply(input, plan: old, answers: a, currentKg: 65)
        XCTAssertNotNil(result.plan)
        XCTAssertGreaterThan(result.plan?.kcalTarget ?? 0, old.kcalTarget)
        XCTAssertEqual(result.plan?.heightCm, 190)
        XCTAssertEqual(result.answers["height"], "190")
    }

    func testUnderageBirthYearIsRejected() {
        let a = answers()
        let old = plan(a)
        let input = PersonalDataUpdate.Input(sex: .male, birthYear: year - 17, heightCm: 170)
        let result = PersonalDataUpdate.apply(input, plan: old, answers: a, currentKg: 65)
        XCTAssertNil(result.plan)
        XCTAssertEqual(result.rejection, .underAge)
        XCTAssertEqual(result.answers, a)
        // Genau 18 ist wie im Fragebogen erlaubt.
        let ok = PersonalDataUpdate.apply(PersonalDataUpdate.Input(sex: .male, birthYear: year - 18, heightCm: 170),
                                          plan: old, answers: a, currentKg: 65)
        XCTAssertNotNil(ok.plan)
    }

    func testHeightOutOfRangeIsRejected() {
        let a = answers()
        let result = PersonalDataUpdate.apply(PersonalDataUpdate.Input(sex: .male, birthYear: year - 25, heightCm: 120),
                                              plan: plan(a), answers: a, currentKg: 65)
        XCTAssertEqual(result.rejection, .heightOutOfRange)
    }

    func testChangeIntoLowBMITriggersProtection() {
        let a = answers(height: "160", weight: "50", target: "55")
        let old = plan(a)
        XCTAssertFalse(old.lowBMI)
        let input = PersonalDataUpdate.Input(sex: .male, birthYear: year - 25, heightCm: 190)
        let result = PersonalDataUpdate.apply(input, plan: old, answers: a, currentKg: 50)
        XCTAssertEqual(result.plan?.lowBMI, true)
        XCTAssertEqual(result.notice, .lowBMI)
        XCTAssertTrue(Protection(plan: result.plan).isActive)
        // Zielgewicht nie unter BMI 18,5 bei der neuen Größe.
        XCTAssertGreaterThanOrEqual(result.plan?.targetWeight ?? 0, LoseRules.minTarget(heightCm: 190) - 0.01)
    }

    func testGoalPaceAndTargetArePreserved() {
        let a = answers()
        var old = plan(a)
        old.weeklyGainKg = 0.35
        let input = PersonalDataUpdate.Input(sex: .female, birthYear: year - 30, heightCm: 175)
        let result = PersonalDataUpdate.apply(input, plan: old, answers: a, currentKg: 65)
        XCTAssertEqual(result.plan?.goal, old.goal)
        XCTAssertEqual(result.plan?.weeklyGainKg, 0.35)
        XCTAssertEqual(result.plan?.targetWeight, old.targetWeight)
        XCTAssertEqual(result.plan?.startWeight, old.startWeight)
        XCTAssertEqual(result.plan?.sex, .female)
        XCTAssertEqual(result.plan?.age, 30)
    }

    func testCurrentUsesStoredBirthYear() {
        let a = answers()
        XCTAssertEqual(PersonalDataUpdate.current(plan: plan(a), answers: a).birthYear, year - 25)
        XCTAssertEqual(PersonalDataUpdate.current(plan: plan(a), answers: OnboardingAnswers()).birthYear, year - 25)
    }

    func testEstimateMarkerOnlyForPhotoAndText() {
        func meal(_ origin: Meal.Origin) -> Meal {
            Meal(name: "x", kcal: 100, protein: 5, origin: origin)
        }
        XCTAssertTrue(NewTodayRows.isEstimated(meal(.photo)))
        XCTAssertTrue(NewTodayRows.isEstimated(meal(.text)))
        XCTAssertFalse(NewTodayRows.isEstimated(meal(.own)))
        XCTAssertFalse(NewTodayRows.isEstimated(meal(.package)))
        XCTAssertFalse(NewTodayRows.isEstimated(meal(.list)))
    }
}
