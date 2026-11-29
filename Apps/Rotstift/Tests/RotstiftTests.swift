import XCTest
import SwiftData
import PhotoCore
@testable import Rotstift

final class RotstiftTests: XCTestCase {
    private func demo() throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCorrection", withExtension: "json"))
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.tasks.count, 7)
        XCTAssertEqual(analysis.pointsAwarded, 14)
        XCTAssertEqual(analysis.pointsMax, 20)
        XCTAssertEqual(analysis.percent, 70, accuracy: 0.001)
        XCTAssertEqual(analysis.correctCount, 4)
        XCTAssertEqual(analysis.practice.count, 3)
        XCTAssertEqual(analysis.subjectKind, .math)
        XCTAssertEqual(analysis.tasks[4].verdict, .partly)
    }

    func testUnusableWithoutTasks() throws {
        var analysis = try demo()
        analysis.tasks = []
        XCTAssertFalse(analysis.isUsable)
        analysis = try demo()
        analysis.isSchoolwork = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testPointsAreClampedPerTask() throws {
        var analysis = try demo()
        analysis.tasks[0].pointsAwarded = 99
        XCTAssertEqual(analysis.pointsAwarded, 14)
    }

    func testMainErrorType() throws {
        let analysis = try demo()
        // calculation, incomplete, understanding je einmal: bei Gleichstand gewinnt der alphabetisch erste Name.
        XCTAssertEqual(analysis.mainErrorType, .calculation)
    }

    func testGermanScale() {
        let scale = GradingScale.germany
        XCTAssertEqual(scale.grade(percent: 100).short, "1")
        XCTAssertEqual(scale.grade(percent: 92).value, 1)
        XCTAssertEqual(scale.grade(percent: 91.9).value, 2)
        XCTAssertEqual(scale.grade(percent: 70).short, "3−")
        XCTAssertEqual(scale.grade(percent: 79).short, "3+")
        XCTAssertEqual(scale.grade(percent: 50).value, 4)
        XCTAssertEqual(scale.grade(percent: 49).value, 5)
        XCTAssertEqual(scale.grade(percent: 10).short, "6")
        XCTAssertTrue(scale.grade(percent: 50).isPassing)
        XCTAssertFalse(scale.grade(percent: 40).isPassing)
    }

    func testPassMarkShiftsLimits() {
        let limits = GradingScale.germany.thresholds(passMark: 40)
        XCTAssertEqual(limits[3], 40, accuracy: 0.001)
        XCTAssertEqual(limits[0], 40 + 0.84 * 60, accuracy: 0.001)
        XCTAssertEqual(limits[4], 24, accuracy: 0.001)
        XCTAssertEqual(GradingScale.germany.grade(percent: 45, passMark: 40).value, 4)
        XCTAssertEqual(GradingScale.germany.grade(percent: 45, passMark: 50).value, 5)
    }

    func testAustrianAndPointsScale() {
        XCTAssertEqual(GradingScale.austria.grade(percent: 90).value, 1)
        XCTAssertEqual(GradingScale.austria.grade(percent: 49).value, 5)
        XCTAssertEqual(GradingScale.points.grade(percent: 100).value, 15)
        XCTAssertEqual(GradingScale.points.grade(percent: 70).value, 10)
        XCTAssertEqual(GradingScale.points.grade(percent: 44).value, 4)
        XCTAssertEqual(GradingScale.points.grade(percent: 5).value, 0)
        XCTAssertEqual(GradingScale.suggested(region: "AT", level: "primary"), .austria)
        XCTAssertEqual(GradingScale.suggested(region: "DE", level: "upper"), .points)
        XCTAssertEqual(GradingScale.suggested(region: nil, level: nil), .germany)
    }

    @MainActor
    func testFollowUpOrder() throws {
        let analysis = try demo()
        let container = try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let correction = Correction(analysis: analysis, photo: nil, learner: .hare)
        container.mainContext.insert(correction)
        XCTAssertEqual(FollowUp.nextStep(correction), .discuss)
        correction.discussedAt = .now
        correction.understoodAt = .now
        XCTAssertEqual(FollowUp.nextStep(correction), .practice)
        correction.practiceDone = [0, 1, 2]
        XCTAssertEqual(correction.practiceOpen, 0)
        XCTAssertEqual(FollowUp.nextStep(correction), .repeatLater)
        // Wiederholen ist erst nach einer Woche dran.
        XCTAssertFalse(FollowUp.isActionable(correction))
        XCTAssertTrue(FollowUp.isActionable(correction, now: .now.addingTimeInterval(8 * 86_400)))
        correction.repeatedAt = .now
        XCTAssertTrue(FollowUp.isComplete(correction))
    }

    func testContextHasNoPersonalData() {
        let context = AppRecipe.context(answers: OnboardingAnswers(values: ["role": "parent", "level": "primary"]))
        XCTAssertEqual(Set(context.keys), ["role", "level"])
    }

    // MARK: Runde 1: Note nur, wenn sie trägt

    func testDemoHasGrade() throws {
        XCTAssertNil(try demo().gradeHold)
    }

    func testOpenWorkHasNoGrade() throws {
        var analysis = try demo()
        analysis.workType = "open"
        XCTAssertEqual(analysis.gradeHold, .openWork)
    }

    func testUnsureTasksHoldGradeUntilConfirmed() throws {
        var analysis = try demo()
        analysis.tasks[1].certainty = "check"
        analysis.tasks[3].readingNote = "426 oder 428?"
        XCTAssertEqual(analysis.gradeHold, .needsCheck(2))
        analysis.tasks[1].confirmed = true
        analysis.tasks[3].setPoints(2)
        XCTAssertNil(analysis.gradeHold)
        XCTAssertEqual(analysis.tasks[3].verdict, .partly)
    }

    func testEstimatedPointsNeedConfirmation() throws {
        var analysis = try demo()
        analysis.pointsPrinted = false
        XCTAssertEqual(analysis.gradeHold, .estimatedPoints)
        analysis.pointsConfirmed = true
        XCTAssertNil(analysis.gradeHold)
    }

    func testSetPointsClampsAndUpdatesVerdict() throws {
        var task = try demo().tasks[1]
        task.setPoints(5)
        XCTAssertEqual(task.pointsAwarded, task.pointsMax)
        XCTAssertEqual(task.verdict, .correct)
        task.setPoints(-1)
        XCTAssertEqual(task.pointsAwarded, 0)
        XCTAssertEqual(task.verdict, .wrong)
    }

    func testOldSavedDataStillDecodes() throws {
        let json = #"{"is_schoolwork": true, "subject": "math", "tasks": [{"number": "1", "question": "1+1", "points_awarded": 1, "points_max": 1, "verdict": "correct"}], "points_printed": true}"#
        let analysis = try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(analysis.tasks.first?.certainty, "sure")
        XCTAssertNil(analysis.gradeHold)
    }

    func testRoundTripKeepsConfirmation() throws {
        var analysis = try demo()
        analysis.tasks[0].confirmed = true
        analysis.pointsConfirmed = true
        let back = try JSONDecoder().decode(CorrectionAnalysis.self, from: JSONEncoder().encode(analysis))
        XCTAssertEqual(back, analysis)
    }

    func testCustomLimitsAreValidatedAndUsed() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "rotstift.tests.limits"))
        defaults.removePersistentDomain(forName: "rotstift.tests.limits")
        XCTAssertNil(GradingScale.customLimits(for: .austria, defaults: defaults))
        GradingScale.setCustomLimits([90, 80, 65, 51], for: .austria, defaults: defaults)
        XCTAssertEqual(GradingScale.customLimits(for: .austria, defaults: defaults), [90, 80, 65, 51])
        GradingScale.setCustomLimits([90, 95, 65, 51], for: .austria, defaults: defaults)
        XCTAssertNil(GradingScale.customLimits(for: .austria, defaults: defaults))
        XCTAssertFalse(GradingScale.isValid([90, 80], for: .germany))
    }

    /// Ein englischer Satz mit Fehlern: Fehler werden im Original gefunden, alte Arbeiten ohne Textteil bleiben lesbar.
    func testTextReviewMarksErrors() throws {
        let json = """
        {"present": true, "language": "en", "original_text": "A good day: yesterday I go to school and he dont like it.",
         "corrected_text": "A good day: yesterday I went to school and he doesn't like it.", "improved_text": "",
         "corrections": [
           {"original": "go", "corrected": "went", "kind": "tense", "explanation": "Yesterday = past.", "rule": "simple past"},
           {"original": "dont", "corrected": "doesn't", "kind": "grammar", "explanation": "he = 3rd person.", "rule": "he doesn't"}
         ], "level_feedback": ""}
        """
        let review = try JSONDecoder().decode(TextReview.self, from: Data(json.utf8))
        let marks = review.markedRanges()
        XCTAssertEqual(marks.count, 2)
        XCTAssertEqual(String(review.originalText[marks[0].range]), "go")
        XCTAssertEqual(String(review.originalText[marks[1].range]), "dont")
        XCTAssertEqual(review.kindCounts.count, 2)
        XCTAssertNil(try demo().shownTextReview)
    }
}
