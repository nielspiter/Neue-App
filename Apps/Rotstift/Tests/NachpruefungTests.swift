import UIKit
import XCTest
import SwiftData
import PhotoCore
@testable import Rotstift

/// Nachprüfung vom 27.12.2026: je Punkt (N1 bis N7, K1 bis K4) mindestens eine Prüfung.
@MainActor
final class NachpruefungTests: XCTestCase {
    private func task(_ question: String, read: String, right: String, verdict: String, note: String = "") throws -> TaskResult {
        let values: [String: Any] = [
            "number": "a", "question": question, "student_answer": read, "correct_answer": right, "verdict": verdict,
            "points_awarded": verdict == "correct" ? 1 : 0, "points_max": 1, "error_type": "calculation",
            "explanation_child": "Alte Erklärung", "note_adult": "Alter Hinweis", "reading_note": note
        ]
        return try JSONDecoder().decode(TaskResult.self, from: JSONSerialization.data(withJSONObject: values))
    }

    private func load(_ name: String) throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    private func analysis(_ tasks: [TaskResult]) throws -> CorrectionAnalysis {
        var result = try load("DemoRechnen")
        result.tasks = tasks
        return result
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language))
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    private func review(_ original: String, _ corrected: String, _ fixes: [(String, String)]) -> TextReview {
        TextReview(present: true, language: "", originalText: original, correctedText: corrected, improvedText: "",
                   corrections: fixes.map { TextCorrection(original: $0.0, corrected: $0.1, kind: "grammar", explanation: "", rule: "") },
                   levelFeedback: "")
    }

    // MARK: N1 – Das Urteil der KI wird nachgerechnet

    func testContradictingVerdictIsLeftOpen() throws {
        let fresh = try analysis([
            task("7 · 8 =", read: "56", right: "56", verdict: "wrong"),
            task("7 · 8 =", read: "54", right: "56", verdict: "correct"),
            task("7 · 8 =", read: "56", right: "54", verdict: "wrong"),
            task("Die Hälfte von 5", read: "2,5", right: "2.5", verdict: "wrong"),
            task("7 · 8 =", read: "54", right: "56", verdict: "wrong"),
            task("7 · 8 =", read: "56", right: "56", verdict: "correct"),
            task("7 : 2 =", read: "3 Rest 1", right: "3 Rest 1", verdict: "correct")
        ])
        let shown = ResultDraft().shownAnalysis(for: fresh, question: nil, captureID: UUID())
        XCTAssertEqual(shown.tasksToCheck, [0, 1, 2, 3])
        XCTAssertEqual(shown.tasks.prefix(4).map { MarginSign.of($0) }, [.open, .open, .open, .open], "kein Fehlerzeichen an einer richtigen Lösung")
        XCTAssertEqual(shown.tasks.map(\.verdictRaw), fresh.tasks.map(\.verdictRaw), "nur offen gestellt, nichts still umgedreht")
        XCTAssertEqual(shown.gradeHold, .needsCheck(4))
        // „Nachgerechnet“ heißt nur, was die App wirklich gerechnet hat.
        XCTAssertEqual(shown.tasks.map(\.doubt), [.computed, .computed, .computed, .same, .none, .none, .none])
        XCTAssertEqual(shown.tasks[0].doubtText, T("open.doubt.computed"))
        XCTAssertEqual(shown.tasks[3].doubtText, T("open.doubt.same"))
        // Bleibt beim Speichern offen; ältere Arbeiten ohne das Feld laden unverändert.
        let again = try JSONDecoder().decode(CorrectionAnalysis.self, from: JSONEncoder().encode(shown))
        XCTAssertEqual(again, shown)
        XCTAssertEqual(try task("7 · 8 =", read: "54", right: "56", verdict: "wrong").doubt, .none)
    }

    func testGoodResultsStayUntouched() throws {
        for name in ["DemoRechnen", "DemoReihe", "DemoAddition", "DemoDiktat", "DemoText", "DemoCorrection"] {
            let base = try load(name)
            XCTAssertEqual(base.rechecked(), base, name)
        }
    }

    // MARK: N2 – Nach der Auswahl folgt alles aus derselben Angabe

    func testChosenReadingBecomesTheAnswer() throws {
        var chosen = try load("DemoRechnen")
        let e = try XCTUnwrap(chosen.tasks.firstIndex { $0.number == "e" })
        chosen.tasks[e].decide(reading: "144")
        XCTAssertEqual(chosen.tasks[e].studentAnswer, "144")
        XCTAssertEqual(chosen.tasks[e].verdict, .correct)
        XCTAssertEqual(chosen.tasks[e].pointsAwarded, chosen.tasks[e].pointsMax)
        XCTAssertEqual(chosen.tasks[e].explanationChild, "", "die Erklärung galt der falschen Lesart")
        XCTAssertTrue(chosen.hasDecidedReading)
        // Mappe: dieselbe Angabe nach dem Speichern.
        let container = try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let saved = Correction(analysis: chosen, photo: nil, learner: .hare)
        container.mainContext.insert(saved)
        XCTAssertEqual(saved.analysis?.tasks[e].studentAnswer, "144")
        XCTAssertEqual(saved.pointsAwarded, chosen.pointsAwarded)

        var other = try load("DemoRechnen").tasks[e]
        other.decide(reading: "124")
        XCTAssertEqual(other.studentAnswer, "124")
        XCTAssertEqual(other.verdict, .wrong)
        XCTAssertFalse(other.explanationChild.isEmpty, "passt weiter zur gelesenen Antwort")
    }

    func testBothReadingsAreOfferedWhenTheRightOneWasRead() throws {
        let open = try task("12 · 12 =", read: "144", right: "144", verdict: "correct", note: "124 oder 144?")
        XCTAssertEqual(ReadingChoice.options(for: open), ["124", "144"])
        var wrong = open
        wrong.decide(reading: "124")
        XCTAssertEqual(wrong.studentAnswer, "124")
        XCTAssertEqual(wrong.verdict, .wrong)
        XCTAssertEqual(wrong.pointsAwarded, 0)
        XCTAssertEqual(wrong.noteAdult, "")
        // Über „Ist falsch“ und „Ist richtig“ dasselbe: Text und Zeichen widersprechen sich nie.
        var judged = open
        judged.decide(correct: false)
        XCTAssertEqual(judged.studentAnswer, "124")
        var right = try task("7 · 8 =", read: "56", right: "54", verdict: "wrong")
        right.decide(correct: true)
        XCTAssertEqual(right.studentAnswer, "56")
        XCTAssertEqual(right.correctAnswer, "54", "nie durch eine selbst gerechnete Zahl ersetzt (28.12., P1)")
        XCTAssertTrue(right.isSolutionDoubtful, "gilt aber nirgends als richtig")
        var unknown = try task("7 · 8 =", read: "56", right: "56", verdict: "wrong")
        unknown.decide(correct: false)
        XCTAssertEqual(unknown.studentAnswer, "56", "die gelesene Zahl geht nie verloren (28.12., P4)")
        XCTAssertEqual(unknown.remarks, [T("remark.wrong")], "nie „7 · 8 = 56“ ohne Vermerk als falsch")
    }

    // MARK: N3 – Ohne Adresse des KI-Dienstes kein Beispiel

    func testNoExampleWithoutServiceAddress() async throws {
        XCTAssertNil(ScreenshotSupport.demoResult, "ein Beispiel gibt es nur für Bildschirmfotos")
        let gate = AccessGate(purchases: Purchases(config: AppRecipe.config.subscriptions), freeScans: 3)
        let before = gate.freeScansUsed
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: ScreenshotSupport.demoResult)
        do {
            _ = try await client.analyze(CorrectionAnalysis.self, imagesJPEG: [Data([1])])
            XCTFail("ohne Adresse darf es kein Ergebnis geben")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .notConfigured)
            AppSprache.syncCore()
            XCTAssertEqual(error.localizedDescription, T("error.unavailable"))
        }
        XCTAssertEqual(gate.freeScansUsed, before)
        XCTAssertFalse(client.isDemo)
    }

    // MARK: N4 – Lösungen auf dem Übungsblatt

    func testPracticeSheetSolutionsFixEveryMistakeInPlace() throws {
        func items(_ review: TextReview) throws -> [PracticeSheet.Item] {
            var text = try load("DemoText")
            text.textReview = review
            text.practice = []
            return PracticeSheet.items(from: [text])
        }
        let two = try items(review("Yesterday I go to school and he dont like it.", "Yesterday I went to school and he doesn't like it.",
                                   [("go", "went"), ("dont", "doesn't")]))
        XCTAssertEqual(two.map(\.answer), ["Yesterday I went to school and he doesn't like it."])
        let good = try items(review("A good day: yesterday I go to school.", "A good day: yesterday I went to school.", [("go", "went")]))
        XCTAssertEqual(good.map(\.answer), ["A good day: yesterday I went to school."])
        let twice = try items(review("Ich weiß, das das stimmt.", "Ich weiß, dass das stimmt.", [("das", "dass")]))
        XCTAssertEqual(twice.map(\.answer), ["Ich weiß, dass das stimmt."])
        // Die zweite Stelle ist gemeint: Der berichtigte Text entscheidet.
        let second = try items(review("Das Haus, das ich sehe, das sagt er oft, das es groß ist.", "Das Haus, das ich sehe, das sagt er oft, dass es groß ist.",
                                      [("das", "dass")]))
        XCTAssertEqual(second.map(\.answer), ["Das Haus, das ich sehe, das sagt er oft, dass es groß ist."])
        // Nur als Teil eines Worts gefunden: keine Teilstück-Ersetzung, sondern eine eigene kurze Aufgabe.
        let part = try items(review("Meine freinde sind da.", "Meine Freunde sind da.", [("freind", "Freund")]))
        XCTAssertEqual(part.map(\.answer), ["Freund"])
    }

    // MARK: N5 – Kinderansicht freier Texte

    func testChildSeesMarksButNoSolutionAtFirst() throws {
        let analysis = try load("DemoText")
        let review = try XCTUnwrap(analysis.shownTextReview)
        let child = TextReviewCard(review: review, forChild: true)
        XCTAssertTrue(child.versions.isEmpty)
        let start = String(child.marked.characters).replacingOccurrences(of: "\u{00A0}", with: " ")
        XCTAssertEqual(start, review.originalText, "das Original, ohne eine Verbesserung")
        let hints = review.corrections.enumerated().map { child.hint($0.element, index: $0.offset) }
        XCTAssertTrue(hints[0].hasPrefix(TextCorrection.Kind.tense.title))
        let shown = [start, child.feedback] + hints + review.childSafe([analysis.summaryChild] + analysis.strengths + analysis.practiceFocus)
        for text in shown {
            XCTAssertFalse(text.contains(review.correctedText) || text.contains(review.improvedText))
            XCTAssertFalse(text.contains("went") || text.contains("too"), text)
        }
        let adult = TextReviewCard(review: review)
        XCTAssertEqual(adult.versions.map(\.text), [review.correctedText, review.improvedText])
        XCTAssertTrue(String(adult.marked.characters).contains("went"))
    }

    // MARK: N6 – Antwort auf „Frag nach“

    func testParentsStartAtTheAnswer() {
        XCTAssertEqual(CorrectionResultView.startAudience(role: "parent", openCount: 0, hasAnswer: true), .adult)
        XCTAssertEqual(CorrectionResultView.startAudience(role: "parent", openCount: 0, hasAnswer: false), .child)
    }

    // MARK: N7 – Datenschutz-Angaben im gebauten Paket

    func testPrivacyManifestNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any]
        let types = try XCTUnwrap(plist?["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func reasons(_ type: String) -> [String] {
            types.first { $0["NSPrivacyAccessedAPIType"] as? String == type }?["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []
        }
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryUserDefaults"), ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryFileTimestamp"), ["C617.1"])
    }

    // MARK: Kleine Punkte

    /// K1
    func testLeadingPointOrCommaCounts() throws {
        let half = try task("1 : 2 =", read: "", right: "0.5", verdict: "wrong")
        XCTAssertTrue(AnswerCheck.isRight(".5", for: half))
        XCTAssertTrue(AnswerCheck.isRight(",5", for: half))
        XCTAssertFalse(AnswerCheck.isRight(".", for: half))
        XCTAssertFalse(AnswerCheck.isRight("5", for: half))
    }

    /// K2
    func testReadingsInAnotherNotationAreOffered() throws {
        let open = try task("3 : 2 =", read: "7.5", right: "1.5", verdict: "wrong", note: "Könnte 1,5 heißen, gelesen 7,5.")
        XCTAssertEqual(ReadingChoice.options(for: open), ["1.5", "7.5"])
    }

    /// K3
    func testLastChosenLearnerIsSuggested() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "rotstift.tests.learner"))
        defaults.removePersistentDomain(forName: "rotstift.tests.learner")
        let three: [Learner] = [.hare, .tortoise, .bird]
        XCTAssertEqual(Learner.suggested(active: three, defaults: defaults), .hare)
        Learner.remember(.bird, defaults: defaults)
        XCTAssertEqual(Learner.suggested(active: three, defaults: defaults), .bird)
        XCTAssertEqual(Learner.suggested(active: [.hare, .tortoise], defaults: defaults), .hare, "Profil gibt es nicht mehr")
        Learner.remember(nil, defaults: defaults)
        XCTAssertEqual(Learner.suggested(active: three, defaults: defaults), .hare)
    }

    /// K4: Hinweis vor dem Senden, in jeder Sprache.
    func testFacesAndNamesAreMentionedBeforeSending() throws {
        XCTAssertEqual(AppRecipe.scanConfig(answers: OnboardingAnswers(values: [:])).redaction?.hint, T("scan.redact.hint"))
        let words = ["de": ("Gesichter", "Namen"), "en": ("faces", "names"), "fr": ("visages", "nom"), "es": ("caras", "nombres"),
                     "it": ("volti", "nomi"), "pt": ("rostos", "nomes"), "nl": ("gezichten", "namen"), "pl": ("twarzy", "imion")]
        XCTAssertEqual(Set(words.keys), Set(AppSprache.supported))
        for (language, word) in words {
            let texts = try table(language)
            XCTAssertTrue(texts["scan.redact.hint"]?.contains(word.0) ?? false, language)
            XCTAssertTrue(texts["scan.describe"]?.contains(word.1) ?? false, language)
            XCTAssertTrue(texts["ask.resend"]?.contains(word.1) ?? false, language)
        }
    }

    // MARK: Zwei weggefallene Prüfungen, am heutigen Verhalten

    /// Früher `testOpenCheckPreviewShowsThePageOfTheOpenTask`: Die offene Stelle zeigt ihre eigene Seite.
    func testOpenCheckShowsThePageOfTheOpenTask() throws {
        let four = [UIImage](repeating: UIImage(), count: 4)
        func mark(_ place: TaskMark?, images: [UIImage]) throws -> PhotoMark? {
            var open = try task("12 · 12 =", read: "124", right: "144", verdict: "wrong", note: "124 oder 144?")
            open.mark = place
            return SheetSource(images: images, marks: PhotoMark.from([open], pageCount: images.count)).mark(for: 0)
        }
        XCTAssertEqual(try mark(TaskMark(page: 3, x: 0.2, y: 0.4), images: four)?.page, 2)
        XCTAssertNil(try mark(TaskMark(page: 3, x: 0.2, y: 0.4), images: Array(four.prefix(2))), "Seite fehlt: Aufgabe getippt, nie eine fremde Seite")
        XCTAssertNil(try mark(nil, images: four), "ohne Stelle: Aufgabe getippt")
        XCTAssertNil(try mark(TaskMark(page: 0, x: 0.2, y: 0.4), images: four), "ungültige Stelle: Aufgabe getippt")
    }

    /// Früher `testStripHeightFollowsTheShownPage`: Jede Seite hat ihre eigene Höhe.
    func testStripHeightFollowsTheShownPage() {
        func blank(_ size: CGSize) -> UIImage {
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            return UIGraphicsImageRenderer(size: size, format: format).image { UIColor.white.setFill(); $0.fill(CGRect(origin: .zero, size: size)) }
        }
        let marks = [
            PhotoMark(task: 0, page: 0, x: 0.2, xEnd: 0.4, y: 0.1, kind: .check, order: 0),
            PhotoMark(task: 1, page: 0, x: 0.2, xEnd: 0.4, y: 0.8, kind: .check, order: 1),
            PhotoMark(task: 2, page: 1, x: 0.2, xEnd: 0.4, y: 0.1, kind: .cross, order: 2)
        ]
        let source = SheetSource(images: [blank(CGSize(width: 100, height: 140)), blank(CGSize(width: 140, height: 100))], marks: marks)
        let first = SheetPhotoStrip.pageHeight(source, page: 0, width: 393)
        let second = SheetPhotoStrip.pageHeight(source, page: 1, width: 393)
        XCTAssertGreaterThan(first, second * 2, "hohes Blatt mit Stellen bis unten, daneben nur eine Zeile")
        for page in 0...1 {
            let ratio = SheetPage.ratio(area: SheetPhotoStrip.area(source, page: page), imageSize: source.images[page].size)
            XCTAssertEqual(SheetPhotoStrip.pageHeight(source, page: page, width: 393), (393 - Raster.margin) * ratio, accuracy: 0.001)
        }
        XCTAssertEqual(SheetPhotoStrip.pageHeight(source, page: 5, width: 393), 300, accuracy: 0.001, "Seite fehlt: feste Höhe")
    }
}
