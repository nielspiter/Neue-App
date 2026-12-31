import XCTest
import SwiftUI
import PhotoCore
@testable import Rotstift

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der Schalter und welche Zeilen aus dem Foto geschnitten werden.
@MainActor
final class LookVariantTests: XCTestCase {
    private func load(_ name: String) throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"), name)
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    private func marks(_ count: Int, gap: Double = 0.057, kind: PhotoMark.Kind = .cross) -> [PhotoMark] {
        (0..<count).map { index in
            let y: Double = 0.1 + gap * Double(index)
            return PhotoMark(task: index, page: 0, x: 0.4, xEnd: 0.44, y: y, kind: kind, order: index)
        }
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic)
    }

    func testResetForgetsTheLook() throws {
        let name = "look.test"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        LookVariant.reset(defaults: defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Zeilen

    func testDemoSheetIsCutIntoRows() throws {
        let analysis = try load("DemoRechnen")
        let source = SheetSource(images: [UIImage()], marks: PhotoMark.from(analysis.tasks, pageCount: 1))
        let first = try XCTUnwrap(RowPlan.make(analysis, source: source, focus: 0))
        XCTAssertEqual(first.focus.task, 0)
        XCTAssertEqual(first.rest.map { $0.map(\.task) }, [[1, 2, 3, 4, 5]], "wie im Entwurf: a groß, b bis f darunter")
        let unclear = try XCTUnwrap(RowPlan.make(analysis, source: source, focus: 4))
        XCTAssertEqual(unclear.rest.map { $0.map(\.task) }, [[0, 1, 2, 3], [5]])
        XCTAssertEqual(unclear.hidden, 0)
    }

    func testUnsafeRowsKeepTheOldLook() throws {
        XCTAssertNotNil(RowPlan.make(marks(3), expected: 3, focus: 1))
        XCTAssertNil(RowPlan.make(marks(3), expected: 4, focus: 1), "eine Aufgabe ohne Stelle")
        XCTAssertNil(RowPlan.make(marks(1), expected: 1, focus: 0))
        XCTAssertNil(RowPlan.make([], expected: 0, focus: 0))
        XCTAssertNil(RowPlan.make(marks(3), expected: 3, focus: 7), "die Frage steht nicht auf dem Foto")
        XCTAssertNil(RowPlan.make(marks(4, gap: 0.03), expected: 4, focus: 0), "zu eng")
        var beside = marks(4)
        beside.append(PhotoMark(task: 4, page: 0, x: 0.8, xEnd: 0.84, y: 0.102, kind: .check, order: 4))
        XCTAssertNil(RowPlan.make(beside, expected: 5, focus: 0), "zwei Aufgaben nebeneinander")
        var open = marks(3)
        open[2] = PhotoMark(task: 2, page: 0, x: 0.4, y: open[2].y, kind: .check, order: 2)
        XCTAssertNil(RowPlan.make(open, expected: 3, focus: 0), "rechter Rand unbekannt")
        var turned = marks(3)
        turned[2] = PhotoMark(task: 2, page: 1, x: 0.4, xEnd: 0.44, y: 0.4, kind: .check, order: 2)
        XCTAssertNil(RowPlan.make(turned, expected: 3, focus: 0), "zweite Seite")
    }

    func testTwoPagesAndFreeTextsKeepTheOldLook() throws {
        var analysis = try load("DemoRechnen")
        let found = PhotoMark.from(analysis.tasks, pageCount: 1)
        XCTAssertNil(RowPlan.make(analysis, source: SheetSource(images: [UIImage(), UIImage()], marks: found), focus: 0))
        analysis.workType = "open"
        XCTAssertNil(RowPlan.make(analysis, source: SheetSource(images: [UIImage()], marks: found), focus: 0))
    }

    func testManyRowsAreShortenedAroundTheQuestion() throws {
        XCTAssertEqual(RowPlan.window(count: 7, focus: 6), 0..<7)
        for count in 8...20 {
            for focus in 0..<count {
                let window = RowPlan.window(count: count, focus: focus)
                XCTAssertEqual(window.count, RowPlan.shortened)
                XCTAssertTrue(window.contains(focus), "\(count), \(focus)")
                XCTAssertTrue(window.lowerBound >= 0 && window.upperBound <= count)
            }
        }
        let plan = try XCTUnwrap(RowPlan.make(marks(12, gap: 0.06), expected: 12, focus: 9))
        XCTAssertEqual(plan.hidden, 6, "der Rest steht hinter „Rest der Arbeit ansehen“")
        XCTAssertTrue(plan.rows.contains(plan.focus))
    }

    /// Kein Block zeigt die Mitte einer Zeile, die nicht zu ihm gehört, und alle sind gleich groß geschrieben.
    func testBlocksNeverShowForeignRows() throws {
        let all = marks(6)
        for focus in 0..<6 {
            let plan = try XCTUnwrap(RowPlan.make(all, expected: 6, focus: focus))
            for block in plan.rest {
                let area = RowPlan.area(of: block, among: all, left: 0.1)
                let inside = all.filter { $0.y >= Double(area.minY) && $0.y <= Double(area.maxY) }
                XCTAssertEqual(inside.map(\.task), block.map(\.task))
                XCTAssertEqual(area.width, SheetCrop.area(of: all, left: 0.1).width, accuracy: 0.0001)
                XCTAssertGreaterThanOrEqual(area.minY, 0)
                XCTAssertLessThanOrEqual(area.maxY, 1.0001)
            }
        }
    }

    func testCloseUpShowsTheWholeAnswer() throws {
        let all = marks(3, kind: .question)
        let area = try XCTUnwrap(RowPlan.closeUp(all[1], among: all))
        XCTAssertLessThan(Double(area.minX), 0.36)
        XCTAssertGreaterThan(Double(area.maxX), 0.44)
        XCTAssertTrue(area.minY < 0.157 && area.maxY > 0.157)
        XCTAssertGreaterThanOrEqual(Double(area.width), 0.12, "eine einzelne Ziffer wird nicht verzerrt")
        let long = PhotoMark(task: 0, page: 0, x: 0.5, xEnd: 0.9, y: 0.2, kind: .question, order: 0)
        XCTAssertNil(RowPlan.closeUp(long, among: [long]), "ein ganzer Satz: die Heftzeile statt der Nahaufnahme")
        let edge = PhotoMark(task: 0, page: 0, x: 0.985, xEnd: 0.99, y: 0.99, kind: .question, order: 0)
        let last = try XCTUnwrap(RowPlan.closeUp(edge, among: [edge]))
        XCTAssertTrue(last.maxX <= 1.0001 && last.maxY <= 1.0001)
    }

    // MARK: Entscheidung

    /// Beide Lesarten stehen gleich da, die Reihenfolge verrät nichts; die Wahl entscheidet die Aufgabe.
    func testBothReadingsCanBeChosen() throws {
        let task = try load("DemoRechnen").tasks[4]
        XCTAssertEqual(ReadingChoice.options(for: task), ["124", "144"])
        var right = task
        right.decide(reading: "144")
        XCTAssertFalse(right.needsCheck)
        XCTAssertEqual(right.verdict, .correct)
        var wrong = task
        wrong.decide(reading: "124")
        XCTAssertFalse(wrong.needsCheck)
        XCTAssertEqual(wrong.verdict, .wrong)
    }

    func testQuestionRowShowsTheSumWithoutTheSolution() throws {
        let task = try load("DemoRechnen").tasks[0]
        XCTAssertNotNil(AnswerCheck.expected(for: task))
        XCTAssertFalse(task.question.contains(task.correctAnswer), "vor dem leeren Feld steht nur die Rechnung")
        XCTAssertFalse(HomeView.question(task).contains(task.correctAnswer))
        XCTAssertEqual(HomeView.index(of: .clarify(3)), 3)
        XCTAssertEqual(HomeView.index(of: .decide(4)), 4)
    }
}
