import XCTest
import SwiftUI
import PhotoCore
@testable import Rotstift

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der Schalter und wie Blatt und Karte sich den Platz teilen.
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

    // MARK: Platz

    private let page: CGFloat = 4.0 / 3.0

    private func bounds(_ marks: [PhotoMark], end: CGFloat = 0.62) -> SheetBounds {
        SheetBounds(marks: marks, written: CGRect(x: 0.085, y: 0.1, width: end - 0.085, height: 0.4))
    }

    /// Höhe einer Stelle im Bild.
    private func height(_ y: Double, _ fit: SheetFit) -> CGFloat { CGFloat(y) * fit.page.height - fit.origin.y }

    /// iPhone wie im Entwurf: Das Blatt reicht von Rand zu Rand, alle sechs Zeilen sind ganz zu sehen, links bleibt Platz für die Zeichen.
    func testWholeSheetFillsTheScreenAsInTheDraft() throws {
        let analysis = try load("DemoRechnen")
        let found = PhotoMark.from(analysis.tasks, pageCount: 1)
        XCTAssertEqual(found.count, 6)
        let size = CGSize(width: 374, height: 340)
        let fit = SheetFit.make(bounds(found, end: 0.645), ratio: page, size: size, focus: found[0].y)
        XCTAssertEqual(fit.hidden, 0)
        XCTAssertLessThanOrEqual(fit.origin.x, 2, "links kein abgeschnittenes Papier")
        XCTAssertGreaterThanOrEqual(fit.page.width - fit.origin.x, 374, "rechts bis an den Rand")
        XCTAssertEqual(0.085 * fit.page.width - fit.origin.x, SheetFit.lead, accuracy: 0.01)
        XCTAssertLessThanOrEqual(CGFloat(found.map(\.xEnd).max() ?? 1) * fit.page.width - fit.origin.x, 374)
        XCTAssertGreaterThanOrEqual(height(found[0].y, fit), SheetFit.topAir + 15, "Luft unter dem Kopf")
        XCTAssertLessThanOrEqual(height(found[5].y, fit), 340 - SheetFit.cover)
        XCTAssertGreaterThan(height(found[1].y, fit) - height(found[0].y, fit), 30)
    }

    /// Kleines iPhone: Die Zeilen werden kleiner, keine fällt weg.
    func testSmallScreenStillShowsAllSixRows() {
        let all = marks(6)
        for height in [CGFloat(190), 230, 300] {
            let fit = SheetFit.make(bounds(all), ratio: page, size: CGSize(width: 375, height: height))
            XCTAssertEqual(fit.hidden, 0, "\(height)")
            XCTAssertLessThanOrEqual(self.height(all[5].y, fit), height - SheetFit.cover)
        }
    }

    func testManyRowsKeepTheWaitingQuestion() {
        let all = marks(16, gap: 0.05)
        for focus in 0..<16 {
            let fit = SheetFit.make(bounds(all, end: 0.95), ratio: page, size: CGSize(width: 375, height: 200), focus: all[focus].y)
            XCTAssertGreaterThan(fit.hidden, 0, "der Rest steht hinter „Rest der Arbeit ansehen“")
            XCTAssertLessThan(fit.hidden, 16)
            let y = height(all[focus].y, fit)
            XCTAssertGreaterThan(y, SheetFit.topAir, "\(focus)")
            XCTAssertLessThan(y, 200 - SheetFit.cover, "\(focus)")
        }
        let whole = SheetFit.make(bounds(all, end: 0.95), ratio: page, size: CGSize(width: 390, height: 520))
        XCTAssertEqual(whole.hidden, 0)
    }

    func testWindowMovesOnlyAsFarAsNeeded() {
        let all = bounds(marks(12, gap: 0.06))
        XCTAssertEqual(SheetFit.window(all, focus: nil, capacity: 0.31), 0...4)
        XCTAssertEqual(SheetFit.window(all, focus: all.lines[2], capacity: 0.31), 0...4)
        XCTAssertEqual(SheetFit.window(all, focus: all.lines[9], capacity: 0.31), 6...10)
        XCTAssertEqual(SheetFit.window(all, focus: all.lines[11], capacity: 0.31), 7...11)
        XCTAssertEqual(SheetFit.window(all, focus: all.lines[5], capacity: 0), 5...5, "kein Platz: wenigstens die eine Zeile")
    }

    /// Zwei Aufgaben nebeneinander sind eine Zeile; Antippen führt zu der, die noch offen ist.
    func testTasksSideBySideShareOneLine() {
        var all = marks(2, kind: .check)
        all.append(PhotoMark(task: 2, page: 0, x: 0.8, xEnd: 0.84, y: 0.102, kind: .cross, order: 2))
        let lines = SheetBounds.groups(all)
        XCTAssertEqual(lines.map { $0.map(\.task) }, [[0, 2], [1]])
        XCTAssertEqual(SheetStage.target(lines[0]), 2)
        XCTAssertEqual(SheetStage.target(lines[1]), 1)
        XCTAssertNil(SheetStage.target([]))
    }

    /// Freier Text ohne Stellen und leere Maße: immer gültige Zahlen.
    func testSheetWithoutMarksAndWithoutRoom() {
        let text = SheetBounds(marks: [], written: CGRect(x: 0.08, y: 0.1, width: 0.88, height: 0.5))
        XCTAssertTrue(text.lines.isEmpty)
        for size in [CGSize(width: 375, height: 260), CGSize(width: 0, height: 0), CGSize(width: 440, height: 900)] {
            let fit = SheetFit.make(text, ratio: page, size: size)
            XCTAssertTrue(fit.page.width > 0 && fit.page.width.isFinite && fit.page.height.isFinite)
            XCTAssertTrue(fit.origin.x.isFinite && fit.origin.y.isFinite)
            XCTAssertEqual(fit.hidden, 0)
        }
        XCTAssertEqual(UIImage().sheetRatio, page, accuracy: 0.001)
    }

    func testSecondPageOpensWhenTheQuestionIsThere() {
        let second = PhotoMark(task: 3, page: 1, x: 0.4, xEnd: 0.44, y: 0.4, kind: .cross, order: 3)
        let source = SheetSource(images: [UIImage(), UIImage()], marks: marks(3) + [second])
        XCTAssertEqual(TodayPhoto.startPage(source, focus: 3), 1)
        XCTAssertEqual(TodayPhoto.startPage(source, focus: 0), 0)
        XCTAssertEqual(TodayPhoto.startPage(source, focus: nil), 0)
        XCTAssertEqual(TodayPhoto.startPage(SheetSource(), focus: 2), 0)
    }

    /// Kopf, Blatt und Karte füllen die Seite genau bis zum Hauptknopf; das Blatt gibt nach, nie die Karte.
    func testPageEndsExactlyAboveTheButton() {
        for viewport in [CGFloat(470), 590, 660] {
            let parts = TodayStack.heights(viewport: viewport, head: 86, card: 176, tallest: 620, flows: false)
            XCTAssertEqual(86 + parts.photo - SheetFit.cover + parts.card, viewport, accuracy: 0.01)
            XCTAssertEqual(parts.card, 176, accuracy: 0.01)
        }
        let short = TodayStack.heights(viewport: 660, head: 86, card: 176, tallest: 200, flows: false)
        XCTAssertEqual(short.photo, 200, accuracy: 0.01, "das Papier ist zu Ende")
        XCTAssertEqual(86 + short.photo - SheetFit.cover + short.card, 660, accuracy: 0.01)
        let long = TodayStack.heights(viewport: 470, head: 86, card: 420, tallest: 620, flows: false)
        XCTAssertEqual(long.photo, TodayStack.smallest, accuracy: 0.01, "sehr lange Frage: Die Seite rollt")
        XCTAssertEqual(long.card, 420, accuracy: 0.01)
        let none = TodayStack.heights(viewport: 470, head: 86, card: 176, tallest: 0, flows: false)
        XCTAssertEqual(86 + none.photo - SheetFit.cover + none.card, 470, accuracy: 0.01)
        let large = TodayStack.heights(viewport: 700, head: 120, card: 900, tallest: 400, flows: true)
        XCTAssertEqual(large.photo, 315, accuracy: 0.01)
        XCTAssertEqual(large.card, 900, accuracy: 0.01)
    }

    func testLastInkColumnIgnoresTheEdge() {
        let width = InkEdge.width
        var pixels = [UInt8](repeating: 250, count: width * 10)
        XCTAssertNil(InkEdge.lastColumn(pixels: pixels, rows: 0..<10))
        for row in 2..<6 {
            pixels[row * width + 150] = 40
            pixels[row * width + width - 1] = 10
        }
        XCTAssertEqual(InkEdge.lastColumn(pixels: pixels, rows: 0..<10), 150)
    }

    /// Was gratis bleibt, steht für sich, nie im Hinweis zur KI.
    func testFreeNoteStandsAlone() {
        XCTAssertNil(HomeView.freeNote(nil))
        XCTAssertEqual(HomeView.freeNote(0), T("home.free.none"))
        XCTAssertEqual(HomeView.freeNote(2), T("home.free", 2))
    }

    /// Leere Seite: Der kurze Hinweis nennt den Dienst; der volle Wortlaut ist länger und nennt ihn auch.
    func testShortPrivacyNoteNamesTheService() {
        let short: String = T("home.privacy.short", "OpenAI")
        XCTAssertTrue(short.contains("OpenAI"))
        XCTAssertTrue(T("home.privacy", "OpenAI").contains("OpenAI"))
        XCTAssertLessThan(short.count, T("home.privacy", "OpenAI").count)
    }

    /// Passen nicht alle Zeilen, endet das Blatt nach der letzten ganzen; passt alles, wird nichts verdeckt.
    func testSheetEndsAfterAWholeRow() throws {
        let all = marks(16, gap: 0.05)
        let fit = SheetFit.make(bounds(all, end: 0.95), ratio: page, size: CGSize(width: 375, height: 200), focus: all[0].y)
        let cut: CGFloat = try XCTUnwrap(fit.cut)
        XCTAssertLessThanOrEqual(cut, 200 - SheetFit.cover)
        let shown: [PhotoMark] = all.filter { height($0.y, fit) < cut }
        let last: PhotoMark = try XCTUnwrap(shown.last)
        XCTAssertEqual(cut - height(last.y, fit), CGFloat(0.05 * SheetBounds.below) * fit.page.height, accuracy: 0.5)
        XCTAssertEqual(shown.count + fit.hidden, 16)
        let end = SheetFit.make(bounds(all, end: 0.95), ratio: page, size: CGSize(width: 375, height: 200), focus: all[15].y)
        XCTAssertNil(end.cut, "die letzte Zeile ist da, darunter kommt nichts")
        XCTAssertNil(SheetFit.make(bounds(marks(6)), ratio: page, size: CGSize(width: 375, height: 300)).cut)
    }

    /// Kleines iPhone, leere Seite: Mit dem Schild „Beispiel“ sind trotzdem alle sechs Zeilen zu sehen.
    func testExampleSheetFitsTheSmallPhone() {
        let fit = SheetFit.make(bounds(ExampleWork.marks), ratio: page, size: CGSize(width: 375, height: 270), extra: SheetFit.label)
        XCTAssertEqual(fit.hidden, 0)
        XCTAssertNil(fit.cut)
    }

    func testCloseUpShowsTheWholeAnswer() throws {
        let all = marks(3, kind: .question)
        let area = try XCTUnwrap(SheetFit.closeUp(all[1], among: all))
        XCTAssertLessThan(Double(area.minX), 0.36)
        XCTAssertGreaterThan(Double(area.maxX), 0.44)
        XCTAssertTrue(area.minY < 0.157 && area.maxY > 0.157)
        XCTAssertGreaterThanOrEqual(Double(area.width), 0.12, "eine einzelne Ziffer wird nicht verzerrt")
        let long = PhotoMark(task: 0, page: 0, x: 0.5, xEnd: 0.9, y: 0.2, kind: .question, order: 0)
        XCTAssertNil(SheetFit.closeUp(long, among: [long]), "ein ganzer Satz: die Heftzeile statt der Nahaufnahme")
        let edge = PhotoMark(task: 0, page: 0, x: 0.985, xEnd: 0.99, y: 0.99, kind: .question, order: 0)
        let last = try XCTUnwrap(SheetFit.closeUp(edge, among: [edge]))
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

    /// Die Rückfrage nennt nur, was gelesen wurde; die Lösung und die andere Lesart stehen nirgends, auch nicht nach der Wahl.
    func testReadingQuestionNeverTellsTheSolution() throws {
        let analysis = try load("DemoRechnen")
        let task = analysis.tasks[4]
        XCTAssertEqual(ReadingChoice.read(for: task), "124")
        for text in [OpenCheckCard.neutral(task).title, OpenCheckCard.neutral(task).detail, HomeView.openTitle(analysis, 4, neutral: true)] {
            XCTAssertFalse(text.contains("144"), text)
            XCTAssertFalse(text.contains("4 sein"), text)
        }
        XCTAssertTrue(OpenCheckCard.neutral(task).title.contains("124"))
        var chosen = task
        chosen.chosenReading = "124"
        XCTAssertNil(ReadingChoice.read(for: chosen))
        XCTAssertFalse(OpenCheckCard.neutral(chosen).title.contains("144"))
    }

    /// „Nein“: Es zählt, was eingetippt wird, auch eine dritte Zahl.
    func testTypedAnswerDecidesTheTask() throws {
        let task = try load("DemoRechnen").tasks[4]
        XCTAssertEqual(WrittenEntry.cleaned(" 144 "), "144")
        XCTAssertNil(WrittenEntry.cleaned("  "))
        for (written, verdict) in [("144", Verdict.correct), ("184", Verdict.wrong)] {
            var typed = task
            typed.decide(reading: written)
            XCTAssertFalse(typed.needsCheck)
            XCTAssertEqual(typed.studentAnswer, written)
            XCTAssertEqual(typed.verdict, verdict)
        }
    }
}
