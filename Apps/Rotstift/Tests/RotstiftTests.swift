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

    /// Denkfrage und Tipp kommen an; der Tipp verrät die Lösung nicht (Astra 2-b).
    func testThinkQuestionAndHintDecode() throws {
        let analysis = try demo()
        let withHint = analysis.tasks.filter { !$0.hintChild.isEmpty }
        XCTAssertFalse(withHint.isEmpty)
        for task in withHint {
            XCTAssertFalse(task.thinkQuestion.isEmpty)
            XCTAssertEqual(PracticeSheet.safeHint(task.hintChild, answer: task.correctAnswer), task.hintChild)
        }
        XCTAssertEqual(PracticeSheet.safeHint("Das Ergebnis ist 56.", answer: "56"), "")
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

    /// Astra-Abnahme: Eine unsicher gelesene Aufgabe ist „offen“, bis ein Mensch entscheidet.
    /// 144 bestätigt: überall richtig. 124 bestätigt: überall falsch. „Unlesbar“: Note bleibt gesperrt.
    @MainActor
    func testOpenTaskIsNeitherRightNorWrongUntilDecided() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        let base = try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
        let e = try XCTUnwrap(base.tasks.firstIndex { $0.number == "e" })
        XCTAssertTrue(base.tasks[e].needsCheck)
        XCTAssertEqual(base.openCount, 1)
        XCTAssertEqual(base.correctCount, 4)
        XCTAssertFalse(base.mistakes.contains { $0.number == "e" })
        XCTAssertEqual(base.pointsAwarded, 4)
        XCTAssertEqual(base.gradeHold, .needsCheck(1))

        var right = base
        right.tasks[e].decide(correct: true)
        XCTAssertFalse(right.tasks[e].needsCheck)
        XCTAssertEqual(right.openCount, 0)
        XCTAssertEqual(right.correctCount, 5)
        XCTAssertEqual(right.pointsAwarded, 5)
        XCTAssertFalse(right.mistakes.contains { $0.number == "e" })
        XCTAssertNotEqual(right.gradeHold, .needsCheck(1))

        var wrong = base
        wrong.tasks[e].decide(correct: false)
        XCTAssertEqual(wrong.openCount, 0)
        XCTAssertEqual(wrong.correctCount, 4)
        XCTAssertTrue(wrong.mistakes.contains { $0.number == "e" })
        XCTAssertEqual(wrong.pointsAwarded, 4)

        var unreadable = base
        unreadable.tasks[e].markUnreadable()
        XCTAssertTrue(unreadable.tasks[e].needsCheck)
        XCTAssertEqual(unreadable.gradeHold, .needsCheck(1))
        unreadable.tasks[e].setPoints(1)
        XCTAssertFalse(unreadable.tasks[e].needsCheck)

        let container = try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let saved = Correction(analysis: base, photo: nil, learner: .hare)
        container.mainContext.insert(saved)
        XCTAssertFalse(saved.isSettled)
        saved.update(right)
        XCTAssertTrue(saved.isSettled)
    }

    func testPracticeSheetHidesAnswersAndUsesWholeSentences() {
        // Tipp mit der Lösung fällt weg, Tipp ohne bleibt.
        XCTAssertEqual(PracticeSheet.safeHint("go → went", answer: "went"), "")
        XCTAssertEqual(PracticeSheet.safeHint("Unregelmäßiges Verb", answer: "went"), "Unregelmäßiges Verb")
        XCTAssertEqual(PracticeSheet.safeHint("Denk an 7 · 5 und dann noch 7", answer: "42"), "Denk an 7 · 5 und dann noch 7")
        XCTAssertEqual(PracticeSheet.safeHint("Ergebnis ist 42", answer: "42"), "")
        // Aus einem Wortschnipsel wird der ganze Satz aus dem Text.
        let text = "I like dogs. Yesterday I go to the park. It was fun."
        XCTAssertEqual(PracticeSheet.sentence(containing: "go", in: text), "Yesterday I go to the park.")
        XCTAssertNil(PracticeSheet.sentence(containing: "swim", in: text))
    }

    @MainActor
    func testLearningGoalIgnoresOpenWorkAndGroupsByLearnerAndSubject() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        var settled = try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
        let open = settled
        for i in settled.tasksToCheck { settled.tasks[i].decide(correct: false) }
        let container = try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let a = Correction(analysis: settled, photo: nil, learner: .hare)
        let b = Correction(analysis: settled, photo: nil, learner: .hare)
        let c = Correction(analysis: open, photo: nil, learner: .cat)
        [a, b, c].forEach(container.mainContext.insert)
        let goals = Insights.goals([a, b, c])
        XCTAssertEqual(goals.count, 1, "Arbeit mit offener Lesung zählt nicht")
        XCTAssertEqual(goals.first?.learner, .hare)
        XCTAssertEqual(goals.first?.works, 2)
        XCTAssertEqual(goals.first?.text, settled.practiceFocus.first)
    }

    func testDecidedReadingMarksSummaryAsOutdated() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        var analysis = try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
        // Vor der Entscheidung gilt der KI-Satz, danach ersetzt die App ihn (Kinderansicht).
        XCTAssertFalse(analysis.tasks.contains { $0.confirmed && !$0.readingNote.isEmpty })
        let e = try XCTUnwrap(analysis.tasks.firstIndex { $0.number == "e" })
        analysis.tasks[e].decide(correct: true)
        XCTAssertTrue(analysis.tasks.contains { $0.confirmed && !$0.readingNote.isEmpty })
    }

    func testUnreadableTaskCanBeLeftOutOfTheGrade() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        var analysis = try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
        let e = try XCTUnwrap(analysis.tasks.firstIndex { $0.number == "e" })
        let fullMax = analysis.pointsMax
        analysis.tasks[e].markUnreadable()
        XCTAssertEqual(analysis.gradeHold, .needsCheck(1))
        analysis.tasks[e].exclude()
        XCTAssertFalse(analysis.tasks[e].needsCheck)
        XCTAssertEqual(analysis.openCount, 0)
        XCTAssertEqual(analysis.excludedCount, 1)
        XCTAssertEqual(analysis.pointsMax, fullMax - analysis.tasks[e].pointsMax)
        XCTAssertFalse(analysis.mistakes.contains { $0.number == "e" })
        XCTAssertNotEqual(analysis.gradeHold, .needsCheck(1))
        XCTAssertNotNil(analysis.excludedNote)
        // Nr. 37: dieselbe Grundmenge in allen Ansichten (Punkte, Kinderansicht, Liste).
        XCTAssertEqual(analysis.gradedCount, analysis.tasks.count - 1)
        XCTAssertEqual(analysis.correctCount + analysis.mistakes.count, analysis.gradedCount)
        // Bleibt beim Speichern und Laden erhalten.
        let again = try JSONDecoder().decode(CorrectionAnalysis.self, from: JSONEncoder().encode(analysis))
        XCTAssertEqual(again.excludedCount, 1)
        // Doch noch entschieden: zählt wieder mit.
        analysis.tasks[e].decide(correct: true)
        XCTAssertEqual(analysis.excludedCount, 0)
        XCTAssertEqual(analysis.pointsMax, fullMax)
    }

    func testPracticeSheetIsUniformAndShort() {
        XCTAssertEqual(PracticeSheet.normalized("7 · 6 = ?"), "7 · 6 =")
        XCTAssertEqual(PracticeSheet.normalized("7 · 8 ="), "7 · 8 =")
        XCTAssertEqual(PracticeSheet.normalized("12 · 12 =?"), "12 · 12 =")
        XCTAssertEqual(PracticeSheet.normalized("was or were? They ___ at home."), "was or were? They ___ at home.")
    }
}
