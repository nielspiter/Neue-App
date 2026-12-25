import XCTest
import SwiftUI
import SwiftData
import PhotoCore
@testable import Rotstift

/// „Der Rand“: Ausschnitt des eigenen Blatts, Heftzeilen, Kinderansicht ohne Beschämung, stimmige Beispieldaten.
final class RandTests: XCTestCase {
    private func mark(_ task: Int, y: Double, x: Double = 0.4, end: Double = 0.45, page: Int = 0,
                      kind: PhotoMark.Kind = .cross) -> PhotoMark {
        PhotoMark(task: task, page: page, x: x, xEnd: end, y: y, kind: kind, order: task)
    }

    @MainActor
    func testCropShowsEveryAnswerAndStaysOnThePage() {
        let marks = [mark(0, y: 0.2), mark(1, y: 0.5, end: 0.6)]
        let area = SheetCrop.area(of: marks)
        XCTAssertEqual(SheetCrop.transform(marks, into: area).count, 2, "kein Zeichen fällt weg")
        XCTAssertGreaterThan(area.maxX, 0.6)
        // Einzelne Antwort ganz unten: genug Blatt, nie über den Rand hinaus.
        let low = SheetCrop.area(of: [mark(0, y: 0.99)])
        XCTAssertGreaterThanOrEqual(low.height, 0.199)
        XCTAssertLessThanOrEqual(low.maxY, 1.0001)
        XCTAssertEqual(SheetCrop.area(of: []).width, 1, "ohne Zeichen volle Breite")
    }

    @MainActor
    func testMarksOutsideTheCropAreDroppedNotMoved() {
        let area = CGRect(x: 0, y: 0.4, width: 1, height: 0.2)
        let shown = SheetCrop.transform([mark(0, y: 0.1), mark(1, y: 0.5)], into: area)
        XCTAssertEqual(shown.map(\.task), [1])
        XCTAssertEqual(shown.first?.y ?? 0, 0.5, accuracy: 0.001)
    }

    @MainActor
    func testLineShowsOnlyItsOwnAnswer() {
        let marks = [mark(0, y: 0.2), mark(1, y: 0.257), mark(2, y: 0.315)]
        let line = SheetCrop.line(of: marks[1], among: marks)
        XCTAssertTrue(line.minY < 0.257 && line.maxY > 0.257)
        XCTAssertGreaterThan(line.minY, 0.2)
        XCTAssertLessThan(line.maxY, 0.315)
    }

    @MainActor
    func testOnlyWrongAnswersAreUnderlined() {
        XCTAssertNotNil(SheetCrop.underline(for: mark(0, y: 0.2)))
        XCTAssertNil(SheetCrop.underline(for: mark(0, y: 0.2, kind: .check)))
        XCTAssertNil(SheetCrop.underline(for: mark(0, y: 0.2, kind: .question)), "offen ist nicht falsch")
        XCTAssertNil(SheetCrop.underline(for: mark(0, y: 0.2, x: 0.4, end: 0.4)), "ohne rechten Rand keine Linie")
    }

    @MainActor
    func testChildHeadlineNamesWhatIsRight() {
        XCTAssertEqual(CorrectionResultView.childHeadline(correct: 0, graded: 5), T("child.head.none"))
        XCTAssertEqual(CorrectionResultView.childHeadline(correct: 1, graded: 5), T("child.head.one"))
        XCTAssertEqual(CorrectionResultView.childHeadline(correct: 4, graded: 6), T("child.head.many", 4))
        XCTAssertEqual(CorrectionResultView.childHeadline(correct: 6, graded: 6), T("child.head.all"))
        XCTAssertEqual(CorrectionResultView.childHeadline(correct: 0, graded: 0), T("child.head.none"))
    }

    @MainActor
    func testRightTasksShareOneLine() throws {
        let analysis = try load("DemoRechnen")
        let right = analysis.tasks.filter(RightTasks.isRight).map(\.number)
        XCTAssertEqual(right, ["b", "c", "d", "f"], "offene und falsche Aufgaben stehen einzeln")
        let line = RightTasks.line(analysis.tasks)
        for number in right { XCTAssertTrue(line.contains(number)) }
    }

    @MainActor
    func testReadingIsSplitIntoQuestionAndReason() throws {
        let task = try XCTUnwrap(try load("DemoRechnen").tasks.first { $0.number == "e" })
        let reading = OpenCheckCard.reading(task)
        XCTAssertEqual(reading.title, "124 oder 144?")
        XCTAssertEqual(reading.detail, "Die 2 könnte auch eine 4 sein.")
    }

    @MainActor
    func testSampleWorksAddUpAndNeverGiveTheAnswerAwayInAHint() throws {
        for name in ["DemoRechnen", "DemoReihe", "DemoAddition", "DemoDiktat"] {
            let analysis = try load(name)
            for task in analysis.tasks where !task.needsCheck {
                XCTAssertEqual(task.verdict == .correct, task.studentAnswer == task.correctAnswer, "\(name) \(task.number)")
                XCTAssertNotNil(task.mark, "\(name) \(task.number)")
            }
            for task in analysis.mistakes {
                XCTAssertFalse(task.thinkQuestion.isEmpty, "\(name) \(task.number)")
                XCTAssertFalse(PracticeSheet.safeHint(task.hintChild, answer: task.correctAnswer).isEmpty, "\(name) \(task.number)")
            }
        }
        for sample in ScreenshotSupport.samples(language: "de") {
            XCTAssertNotNil(Bundle.main.url(forResource: sample.photo, withExtension: "jpg"), sample.photo)
            XCTAssertNotNil(Bundle.main.url(forResource: sample.analysis, withExtension: "json"), sample.analysis)
        }
    }

    @MainActor
    func testPaywallKeepsThreeBenefitsAndSaysTermsOnce() {
        let content = AppRecipe.paywall
        XCTAssertLessThanOrEqual(content.benefits.count, 3)
        XCTAssertFalse(content.repeatsTerms, "Abbuchung und Kündigung nur im Kleingedruckten")
        XCTAssertTrue(content.monthlyPriceFormat?.contains("%@") ?? false)
        XCTAssertNotNil(content.freeNote)
    }

    private func load(_ name: String) throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"), name)
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }
}
