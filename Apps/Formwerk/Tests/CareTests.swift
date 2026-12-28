import XCTest
import PhotoCore
@testable import Formwerk

/// Schwangerschaft, Zeit nach der Geburt, niedriges Gewicht, Minderjährige: keine Schätzung, kein Vergleich, überall derselbe Hinweis (F6, F7).
final class CareTests: XCTestCase {
    private func plan(_ values: [String: String] = [:]) -> BodyPlan {
        BodyPlan.make(from: OnboardingAnswers(values: values), now: Date(timeIntervalSince1970: 1_800_000_000))
    }

    private func analysis(low: Double = 24, high: Double = 28, flag: Bool = false) -> PhysiqueAnalysis {
        PhysiqueAnalysis(usable: true, issue: "none", bodyFat: BodyFatRange(low: low, high: high), confidence: "low", summary: "",
                         regions: [], strengths: [], focus: [], posture: "", changeVsPrevious: "", wellbeingFlag: flag, note: "")
    }

    private let expecting = ["sex": "female", "expecting": "yes", "goal": "defined", "height": "168", "weight": "70", "trainingDays": "5", "rhythm": "1"]
    private let light = ["sex": "female", "goal": "muscle", "height": "175", "weight": "52", "trainingDays": "5", "rhythm": "1"]

    func testPregnancyPausesEverything() throws {
        let p = plan(expecting)
        XCTAssertTrue(p.pausesAssessment)
        XCTAssertTrue(p.hidesNumbers)
        XCTAssertEqual(p.effectiveGoal, .health)
        let care = try XCTUnwrap(Care.needed(plan: p, analysis: nil))
        XCTAssertTrue(care.pauses)
        XCTAssertEqual(care.text, T("care.expecting"))
        // Eine frühere Auswertung ändert daran nichts.
        XCTAssertEqual(Care.needed(plan: p, analysis: analysis()), care)
    }

    func testLowWeightPausesEverything() throws {
        let p = plan(light)
        XCTAssertTrue(p.lowBMI)
        XCTAssertTrue(p.pausesAssessment)
        XCTAssertTrue(p.hidesNumbers)
        let care = try XCTUnwrap(Care.needed(plan: p, analysis: nil))
        XCTAssertTrue(care.pauses)
        XCTAssertEqual(care.text, T("care.lowbmi"))
    }

    func testVeryLeanOrFlaggedHidesChanges() throws {
        let p = plan(["sex": "female", "height": "168", "weight": "60"])
        XCTAssertNil(Care.needed(plan: p, analysis: nil))
        XCTAssertNil(Care.needed(plan: p, analysis: analysis()))
        for found in [analysis(low: 14, high: 18), analysis(flag: true)] {
            let care = try XCTUnwrap(Care.needed(plan: p, analysis: found))
            XCTAssertEqual(care.text, T("care.home"))
            XCTAssertFalse(care.pauses)
        }
        XCTAssertFalse(try XCTUnwrap(Care.needed(plan: nil, analysis: analysis(flag: true))).pauses)
    }

    /// In dieser Zeit plant die App ruhiger, die eigene Wahl bleibt für später erhalten.
    func testGentlePlanWhilePaused() {
        for values in [expecting, light] {
            var p = plan(values)
            XCTAssertEqual(p.trainingDays, 4)
            XCTAssertEqual(p.rhythmWeeks, 2)
            XCTAssertEqual(p.trainingChoices, [1, 2, 3, 4])
            XCTAssertEqual(p.rhythmChoices, [2, 4])
            p.isExpecting = false
            p.weightKg = 70
            XCTAssertFalse(p.pausesAssessment)
            XCTAssertEqual(p.trainingDays, 5)
            XCTAssertEqual(p.rhythmWeeks, 1)
            XCTAssertEqual(p.trainingChoices.count, 7)
            XCTAssertEqual(p.rhythmChoices, [1, 2, 4])
        }
    }

    func testAnswerCountsOnlyWhereItWasAsked() {
        XCTAssertEqual(plan(["sex": "female", "expecting": "no"]).isExpecting, false)
        XCTAssertEqual(plan(["sex": "other", "expecting": "yes"]).isExpecting, true)
        // Wer seine Antwort zum Geschlecht ändert, behält keine alte Angabe.
        XCTAssertEqual(plan(["sex": "male", "expecting": "yes"]).isExpecting, false)
    }

    /// Pläne aus früheren Fassungen kennen die Frage nicht und behalten ihre Werte.
    func testOldPlanKeepsItsValues() throws {
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(plan(["trainingDays": "5", "rhythm": "4"]))) as? [String: Any])
        XCTAssertNotNil(fields["trainingDays"])
        XCTAssertNotNil(fields["rhythmWeeks"])
        fields["isExpecting"] = nil
        let old = try JSONDecoder().decode(BodyPlan.self, from: JSONSerialization.data(withJSONObject: fields))
        XCTAssertNil(old.isExpecting)
        XCTAssertFalse(old.pausesAssessment)
        XCTAssertEqual(old.trainingDays, 5)
        XCTAssertEqual(old.rhythmWeeks, 4)
    }

    func testPhotosFromBefore18AreRefused() throws {
        let year = 2000
        let p = plan(["birthYear": String(year)])
        func date(_ year: Int) throws -> Date { try XCTUnwrap(Calendar.current.date(from: DateComponents(year: year, month: 6, day: 1))) }
        XCTAssertTrue(p.mayBeMinor(on: try date(year + 16)))
        XCTAssertTrue(p.mayBeMinor(on: try date(year + 18)), "Der Geburtstag kann später im Jahr liegen")
        XCTAssertFalse(p.mayBeMinor(on: try date(year + 19)))
        var old = p
        old.birthYear = nil
        XCTAssertTrue(old.mayBeMinor(on: try date(year + 16)))
    }
}
