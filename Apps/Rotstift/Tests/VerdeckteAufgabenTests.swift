import XCTest
import PhotoCore
@testable import Rotstift

/// S1: Eine Aufgabe unter einem schwarzen Balken gilt nie still als falsch oder nicht bearbeitet.
@MainActor
final class VerdeckteAufgabenTests: XCTestCase {
    private func task(_ number: String, answer: String, verdict: String, y: Double? = nil, x: Double = 0.3, covered: Bool? = nil) throws -> TaskResult {
        var json: [String: Any] = ["number": number, "question": "Frage " + number, "student_answer": answer, "correct_answer": "My name is Ben.", "verdict": verdict,
                                   "points_awarded": verdict == "correct" ? 1 : 0, "points_max": 1, "certainty": "sure", "reading_note": ""]
        if let y { json["mark"] = ["page": 1, "x": x, "x_end": x + 0.1, "y": y] }
        if let covered { json["covered"] = covered }
        return try JSONDecoder().decode(TaskResult.self, from: JSONSerialization.data(withJSONObject: json))
    }

    private let top = CGRect(x: 0.1, y: 0.1, width: 0.9, height: 0.05)
    private let middle = CGRect(x: 0.1, y: 0.3, width: 0.9, height: 0.05)

    func testCoveredAnswerIsAskedWhateverTheAiSays() throws {
        for verdict in ["wrong", "unanswered", "correct"] {
            for type in ["closed", "open"] {
                var analysis = try XCTUnwrap(ScreenshotSupport.load("DemoRechnen"))
                analysis.workType = type
                analysis.tasks = [try task("1", answer: "", verdict: verdict, covered: true), try task("2", answer: "", verdict: verdict, covered: false)]
                let shown = analysis.rechecked()
                XCTAssertEqual(shown.tasks[0].doubt, .covered, verdict)
                XCTAssertTrue(shown.tasks[0].needsCheck)
                XCTAssertEqual(shown.tasks[0].doubtText, T("open.doubt.covered"))
                XCTAssertFalse(shown.tasks[1].needsCheck, verdict)
            }
        }
    }

    func testBarOverOrBetweenTasksIsFound() throws {
        let sheet = [try task("1", answer: "a", verdict: "correct", y: 0.2), try task("2", answer: "", verdict: "unanswered"), try task("3", answer: "b", verdict: "wrong", y: 0.4)]
        XCTAssertEqual(CoveredTasks.find(sheet, bars: [[top, middle]]), [1], "Balken zwischen 1 und 3")
        XCTAssertEqual(CoveredTasks.find(sheet, bars: [[top]]), [], "nur der Kopf ist schwarz: wirklich leer gelassen")
        XCTAssertEqual(CoveredTasks.find(sheet, bars: [[]]), [])
        let under = [try task("1", answer: "a", verdict: "wrong", y: 0.32), try task("2", answer: "b", verdict: "wrong", y: 0.5), try task("3", answer: "c", verdict: "wrong", y: 0.32, x: 0.85)]
        XCTAssertEqual(CoveredTasks.find(under, bars: [[CGRect(x: 0.1, y: 0.3, width: 0.5, height: 0.05)]]), [0])
        // Gelesen, aber ohne Stelle: kein Grund für eine Rückfrage.
        XCTAssertEqual(CoveredTasks.find([try task("1", answer: "a", verdict: "wrong")], bars: [[top]]), [])
        // Erste Aufgabe unter dem Balken oben; Balken auf der zweiten Seite.
        XCTAssertEqual(CoveredTasks.find([try task("1", answer: "", verdict: "unanswered"), sheet[0]], bars: [[top]]), [0])
        XCTAssertEqual(CoveredTasks.find([sheet[0], try task("2", answer: "", verdict: "unanswered")], bars: [[], [top]]), [1])
    }

    /// Nur die Frage ist verdeckt, die Antwort darunter lesbar.
    func testBarRightAboveAWrongAnswerIsAsked() throws {
        let sheet = [try task("1", answer: "a", verdict: "wrong", y: 0.17), try task("2", answer: "b", verdict: "wrong", y: 0.37)]
        XCTAssertEqual(CoveredTasks.find(sheet, bars: [[top, middle]]), [1], "erste Aufgabe unter dem Kopf bleibt in Ruhe")
        let right = [sheet[0], try task("2", answer: "b", verdict: "correct", y: 0.37)]
        XCTAssertEqual(CoveredTasks.find(right, bars: [[top, middle]]), [])
        // Der Balken gehört zur Aufgabe davor.
        let before = [try task("1", answer: "a", verdict: "wrong", y: 0.31), sheet[1]]
        XCTAssertEqual(CoveredTasks.find(before, bars: [[middle]]), [0])
    }

    /// Von der KI ganz weggelassen: Hinweis nur, wenn die Nummer fehlt und dort ein Balken liegt.
    func testMissingNumberUnderBarIsMentioned() throws {
        func missed(_ numbers: [String], _ bars: [CGRect], ys: [Double] = [0.2, 0.4, 0.6]) throws -> [[String]] {
            let sheet = try zip(numbers, ys).map { try task($0, answer: "a", verdict: "correct", y: $1) }
            return CoveredTasks.missed(sheet, bars: [bars])
        }
        XCTAssertEqual(try missed(["1", "3", "4"], [top, middle]), [["1", "3"]])
        XCTAssertEqual(try missed(["1a)", "1c)"], [middle]), [["1a", "1c"]])
        XCTAssertEqual(try missed(["a", "c"], [middle]), [["a", "c"]])
        // Hausaufgabe „Nr. 3, 5, 7“, auch mit schwarzem Kopf; lückenlos; andere Zählung; Nummer steht anderswo; Balken über einer Antwort; zwei Spalten.
        XCTAssertEqual(try missed(["3", "5", "7"], []), [])
        XCTAssertEqual(try missed(["3", "5", "7"], [top]), [])
        XCTAssertEqual(try missed(["1", "2", "3"], [middle]), [])
        XCTAssertEqual(try missed(["1b", "3a"], [middle]), [])
        XCTAssertEqual(try missed(["", "Satz 3"], [middle]), [])
        XCTAssertEqual(try missed(["1", "3", "2"], [middle]), [])
        XCTAssertEqual(try missed(["1", "3", "2a"], [middle]), [])
        XCTAssertEqual(try missed(["1", "3"], [middle], ys: [0.2, 0.32]), [])
        XCTAssertEqual(try missed(["1", "3"], [middle], ys: [0.4, 0.2]), [])

        var analysis = try XCTUnwrap(ScreenshotSupport.load("DemoRechnen"))
        analysis.tasks = [try task("1", answer: "a", verdict: "correct", y: 0.2), try task("3", answer: "b", verdict: "correct", y: 0.4)]
        XCTAssertNil(analysis.rechecked(bars: [[top]]).sideNote)
        let shown = analysis.rechecked(bars: [[top, middle]])
        XCTAssertEqual(shown.sideNote, T("missed.between", "1", "3"))
        XCTAssertEqual(shown.tasksToCheck, [], "nur ein Hinweis, Punkte und Urteile bleiben")
        XCTAssertEqual(try JSONDecoder().decode(CorrectionAnalysis.self, from: JSONEncoder().encode(shown)).missed, [["1", "3"]])
        analysis.workType = "open"
        XCTAssertNil(analysis.rechecked(bars: [[top, middle]]).sideNote)
    }

    /// U4: Auch nach der Entscheidung steht da „Verdeckt“, in der App und auf dem Bogen.
    func testDecidedCoveredTaskIsNotCalledUnanswered() throws {
        var analysis = try XCTUnwrap(ScreenshotSupport.load("DemoRechnen"))
        for covered in [true, false] {
            analysis.tasks = [try task("1", answer: "a", verdict: "correct", y: 0.2), try task("2", answer: "", verdict: "unanswered", covered: covered)]
            for correct in [true, false] {
                var decided = analysis.rechecked(bars: [[top, middle]]).tasks[1]
                decided.decide(correct: correct)
                XCTAssertFalse(decided.needsCheck)
                XCTAssertEqual(decided.answerText, T("task.covered"))
                XCTAssertEqual(CorrectionSheetPage.lines(decided).first?.text, T("sheet.answer", T("task.covered")))
            }
        }
        XCTAssertEqual(try task("3", answer: "", verdict: "unanswered").answerText, T("task.noAnswer"))
        XCTAssertEqual(try task("4", answer: "7", verdict: "wrong", covered: true).answerText, "7")
    }

    func testBarsAreFoundInThePicture() throws {
        let width = 240, height = 320
        var pixels = [UInt8](repeating: 235, count: width * height)
        func fill(_ x: Range<Int>, _ y: Range<Int>, _ value: UInt8) { for row in y { for column in x { pixels[row * width + column] = value } } }
        fill(24..<240, 32..<48, 0)
        fill(24..<100, 60..<61, 0)
        fill(30..<34, 80..<120, 0)
        fill(24..<200, 140..<150, 40)
        fill(0..<240, 200..<320, 0)
        let found = CoveredTasks.bars(pixels: pixels, width: width)
        XCTAssertEqual(found.count, 1, "Strich, Buchstabe, Grau und dunkler Tisch zählen nicht")
        XCTAssertEqual(found.first?.minY ?? 0, 0.1, accuracy: 0.001)
        XCTAssertEqual(found.first?.maxY ?? 0, 0.15, accuracy: 0.001)
        XCTAssertEqual(found.first?.minX ?? 0, 0.1, accuracy: 0.001)
    }

    /// Mit einem echten Bild und der echten Ergebnis-Ansicht davor: einmal ohne, einmal mit Balken.
    func testResultAsksForTaskUnderBar() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        func page(_ bars: [CGRect]) -> UIImage {
            UIGraphicsImageRenderer(size: CGSize(width: 900, height: 1200), format: format).image { context in
                UIColor.white.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 900, height: 1200))
                UIColor.black.setFill()
                for bar in bars { context.fill(CGRect(x: bar.minX * 900, y: bar.minY * 1200, width: bar.width * 900, height: bar.height * 1200)) }
            }
        }
        var analysis = try XCTUnwrap(ScreenshotSupport.load("DemoRechnen"))
        analysis.tasks = [try task("1", answer: "a", verdict: "wrong", y: 0.2), try task("2", answer: "", verdict: "unanswered"), try task("3", answer: "b", verdict: "wrong", y: 0.4)]
        func open(_ image: UIImage) -> [Int] { ResultDraft().shownAnalysis(for: analysis, question: nil, captureID: UUID(), images: [image]).tasksToCheck }
        XCTAssertEqual(open(page([])), [])
        XCTAssertEqual(open(page([top])), [])
        XCTAssertEqual(open(page([top, middle])), [1])
    }

    func testHintTellsToRemoveBarsOverTasks() throws {
        let words = ["de": "tippe ihn weg", "en": "tap it away", "fr": "touchez-la", "es": "tócala", "it": "toccala", "pt": "toca nela", "nl": "tik hem dan weg", "pl": "stuknij go"]
        XCTAssertEqual(Set(words.keys), Set(AppSprache.supported))
        for (language, word) in words {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language))
            let texts = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            XCTAssertTrue(texts["scan.redact.hint"]?.contains(word) ?? false, language)
            for key in ["open.doubt.covered", "task.covered", "missed.between"] { XCTAssertFalse((texts[key] ?? "").isEmpty, language) }
        }
    }
}
