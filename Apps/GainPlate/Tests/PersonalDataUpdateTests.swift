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

    /// GP-0346b: Das Rad bietet nur erlaubte Jahre an; wer im laufenden Jahr 18 wird, ist dabei, wer 17 wird, nicht.
    func testAllowedBirthYearsStopAtMinimumAge() throws {
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 1, day: 2, hour: 12)))
        let years = PersonalDataUpdate.allowedBirthYears(now: now)
        XCTAssertEqual(years.first, 2026 - PersonalDataUpdate.oldestAge, "ältestes Jahr wie bisher")
        XCTAssertEqual(years.last, 2008, "18 in diesem Jahr: erlaubt")
        XCTAssertFalse(years.contains(2009), "17 in diesem Jahr: nicht im Rad")
        XCTAssertEqual(years.count, PersonalDataUpdate.oldestAge - PersonalDataUpdate.minimumAge + 1)
        XCTAssertEqual(years, years.sorted())
        for y in years {
            XCTAssertNil(PersonalDataUpdate.rejection(for: .init(sex: .male, birthYear: y, heightCm: 170), now: now), "\(y)")
        }
        XCTAssertEqual(PersonalDataUpdate.rejection(for: .init(sex: .male, birthYear: 2009, heightCm: 170), now: now),
                       .underAge, "zweites Schloss beim Speichern bleibt")
        let end = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        XCTAssertEqual(PersonalDataUpdate.allowedBirthYears(now: end).last, 2008, "ganzes Jahr gleich")
    }

    func testStoredBirthYearIsClampedIntoWheel() throws {
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 12)))
        XCTAssertEqual(PersonalDataUpdate.clampedBirthYear(1990, now: now), 1990)
        XCTAssertEqual(PersonalDataUpdate.clampedBirthYear(2008, now: now), 2008)
        XCTAssertEqual(PersonalDataUpdate.clampedBirthYear(2015, now: now), 2008, "zu jung: jüngstes erlaubtes Jahr")
        XCTAssertEqual(PersonalDataUpdate.clampedBirthYear(1900, now: now), 2026 - PersonalDataUpdate.oldestAge)
        XCTAssertTrue(PersonalDataUpdate.isTooYoung(2015, now: now), "wird auf der Seite gemeldet")
        XCTAssertFalse(PersonalDataUpdate.isTooYoung(2008, now: now))
    }

    func testBirthYearWheelsUseAllowedYears() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for path in ["Sources/Views/NewPersonalDataView.swift", "Sources/Views/Z2RecalculateView.swift"] {
            let text = try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
            XCTAssertTrue(text.contains("PersonalDataUpdate.allowedBirthYears()"), path)
            XCTAssertTrue(text.contains("PersonalDataUpdate.clampedBirthYear("), path)
            XCTAssertTrue(text.contains("PersonalDataUpdate.isTooYoung("), path)
        }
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
