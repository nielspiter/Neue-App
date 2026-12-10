import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0314: Mit Sollbereich kommen Trainingstag-Zuschlag, Wochenbudget und Übertrag nicht aufs Tagesziel (Bewegung
/// verschiebt Bedarf und Bereich nicht); ohne Schalter unverändert. Schutz-Bremse über dem Bereich wird neutral gezeigt.
final class Z2Gp0314TrainingCapTests: XCTestCase {
    private var year: Int { Calendar.current.component(.year, from: .now) }

    private func plan() -> GainPlan {
        var p = GainPlan.make(from: NewQuestionnaire.planAnswers(OnboardingAnswers(values: [
            "goal": "muscle", "sex": "male", "birthYear": String(year - 30), "height": "180", "weight": "70",
            "target": "76", "activity": "medium", "trainingDays": "3"])), rangeSurplus: false)
        let weekday = Calendar.current.component(.weekday, from: .now)
        p.trainingWeekdays = [weekday]
        p.trainingExtraKcal = 300
        p.trainingSince = Calendar.current.date(byAdding: .day, value: -7, to: .now)
        return p
    }

    func testTrainingExtraOnlyWithoutRange() {
        let p = plan()
        XCTAssertEqual(p.targets(on: .now, rangeOn: false).kcal, p.kcalTarget + 300, "ohne Schalter wie bisher")
        XCTAssertEqual(p.targets(on: .now, rangeOn: true).kcal, p.kcalTarget, "mit Sollbereich kein Zuschlag")
    }

    func testRaisedForSafetyIsNeutral() {
        let range = Z2TargetRange.Range(goal: .hold, need: 2_400, low: 2_200, high: 2_600, raisedByFloor: false)
        XCTAssertTrue(Z2TargetRange.raisedForSafety(eaten: 2_700, target: 2_800, in: range, braked: true))
        XCTAssertFalse(Z2TargetRange.raisedForSafety(eaten: 2_900, target: 2_800, in: range, braked: true), "über dem Schutz-Ziel")
        XCTAssertFalse(Z2TargetRange.raisedForSafety(eaten: 2_700, target: 2_500, in: range, braked: true), "Ziel im Bereich")
        XCTAssertFalse(Z2TargetRange.raisedForSafety(eaten: 2_400, target: 2_800, in: range, braked: true), "im Bereich")
        // GP-0343 (H4): ohne echte Bremse nie „zum Schutz“, aber weiterhin kein Tadel.
        XCTAssertFalse(Z2TargetRange.raisedForSafety(eaten: 2_700, target: 2_800, in: range, braked: false))
        XCTAssertTrue(Z2TargetRange.targetAbove(eaten: 2_700, target: 2_800, in: range))
    }
}
