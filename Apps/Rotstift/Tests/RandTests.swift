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
        // Einzelne Antwort ganz unten: mindestens die Antwortzeile (0,05), nie über den Rand hinaus.
        let low = SheetCrop.area(of: [mark(0, y: 0.99)])
        XCTAssertGreaterThanOrEqual(low.height, 0.0499)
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
    func testMarkerCoversTheAnswerAndSkipsRightOnes() throws {
        let marks = [mark(0, y: 0.2), mark(1, y: 0.257, kind: .check), mark(2, y: 0.315, kind: .question)]
        let marker = try XCTUnwrap(SheetCrop.marker(for: marks[0], among: marks))
        XCTAssertLessThan(marker.minX, 0.35, "ab dem linken Rand der Antwort (2 · 0,40 − 0,45)")
        XCTAssertGreaterThan(marker.maxX, 0.45)
        XCTAssertLessThan(marker.height, 0.057, "höchstens eine Zeile")
        XCTAssertNil(SheetCrop.marker(for: marks[1], among: marks), "richtig bleibt ohne Farbe")
        XCTAssertNotNil(SheetCrop.marker(for: marks[2], among: marks), "offen bekommt den gestrichelten Rahmen")
        XCTAssertNil(SheetCrop.marker(for: mark(0, y: 0.2, x: 0.4, end: 0.4), among: marks), "ohne rechten Rand keine Fläche")
    }

    @MainActor
    func testCropStartsAtTheHandwriting() {
        let marks = [mark(0, y: 0.2), mark(1, y: 0.257)]
        XCTAssertEqual(Double(SheetCrop.area(of: marks, left: 0.095).minX), 0.095, accuracy: 0.0001)
        XCTAssertEqual(Double(SheetCrop.line(of: marks[0], among: marks, left: 0.095).minX), 0.095, accuracy: 0.0001)
        XCTAssertLessThanOrEqual(SheetCrop.area(of: marks, left: 0.9).minX, 0.4, "ein falscher Fund schneidet nie die halbe Zeile ab")
        XCTAssertEqual(SheetCrop.rows(2, of: [mark(2, y: 0.5), mark(1, y: 0.3), mark(0, y: 0.1)]).map(\.task), [0, 1])
    }

    func testInkEdgeFindsTheFirstWrittenColumn() {
        let width = InkEdge.width
        var pixels = [UInt8](repeating: 240, count: width * 10)
        for row in 2..<6 { pixels[row * width + 30] = 40 }
        pixels[8 * width + 5] = 40 // ein einzelner Fleck zählt nicht
        XCTAssertEqual(InkEdge.column(pixels: pixels, rows: 0..<10), 30)
        XCTAssertNil(InkEdge.column(pixels: [UInt8](repeating: 240, count: width * 10), rows: 0..<10), "leeres Papier")
    }

    /// Gelb heißt „hier wartet eine Frage“: Die Mappe zählt genau das, und geklärt ist erst geklärt.
    @MainActor
    func testFolderCountsWaitingQuestions() throws {
        var analysis = try load("DemoRechnen")
        let fresh = WorkState(Correction(analysis: analysis, photo: nil, learner: .hare))
        XCTAssertFalse(fresh.isDone)
        XCTAssertEqual(fresh.questions, 2, "ein Fehler und eine unsichere Stelle")
        XCTAssertEqual(fresh.line, T("folder.questions", 2))

        for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: true) }
        let one = Correction(analysis: analysis, photo: nil, learner: .hare)
        XCTAssertEqual(WorkState(one).line, T("folder.questions.one"), "Einzahl")
        one.understoodAt = .now
        XCTAssertTrue(WorkState(one).isDone)
        XCTAssertEqual(WorkState(one).line, T("folder.cleared.one"))

        for index in analysis.tasks.indices { analysis.tasks[index].decide(correct: true) }
        XCTAssertEqual(WorkState(Correction(analysis: analysis, photo: nil, learner: .hare)).line, T("child.head.all"), "ohne Fehler sofort fertig")
    }

    /// Durchgestrichen wird nur, was geklärt ist; daneben steht die Lösung nur bei Rechnungen.
    @MainActor
    func testStruckAnswersOnlyAfterTheQuestion() throws {
        let sums = try load("DemoAddition")
        XCTAssertTrue(Solved.shown(sums, understood: false).isEmpty, "vorher bleibt die Stelle gelb")
        XCTAssertEqual(Solved.shown(sums, understood: true), [0: "623"])
        let words = Solved.shown(try load("DemoDiktat"), understood: true)
        XCTAssertFalse(words.isEmpty)
        XCTAssertTrue(words.values.allSatisfy(\.isEmpty), "Wörter: nur der Strich")
        XCTAssertEqual(Solved.shown(try load("DemoText"), understood: true).count, 6)
    }

    @MainActor
    func testCheckNeedsAnAnswerAndTheButtonNamesTheNextTask() throws {
        XCTAssertFalse(ThinkPage.canCheck(""))
        XCTAssertFalse(ThinkPage.canCheck("  "))
        XCTAssertTrue(ThinkPage.canCheck("5"))
        var analysis = try load("DemoRechnen")
        for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: false) }
        let order = ThinkFlow.order(analysis.tasks)
        XCTAssertEqual(ThinkPage.next(after: 0, in: order, tasks: analysis.tasks), ThinkPage.Next(index: 4, number: "e"))
        XCTAssertNil(ThinkPage.next(after: 1, in: order, tasks: analysis.tasks), "nach der letzten Frage: Fertig")
    }

    @MainActor
    func testUnsureReadingsComeOneByOne() throws {
        var analysis = try load("DemoRechnen")
        XCTAssertEqual(ReadingFlow.order(analysis), [4])
        analysis.tasks[4].markUnreadable()
        XCTAssertEqual(ReadingFlow.order(analysis), [4], "nicht lesbar: später doch noch entscheiden")
        XCTAssertTrue(OpenCheckCard.comparesDigits(["124", "144"]))
        XCTAssertFalse(OpenCheckCard.comparesDigits(["Stein", "Stain"]), "Buchstaben sind keine Ziffern")
        XCTAssertFalse(OpenCheckCard.comparesDigits(nil))
    }

    @MainActor
    func testSuccessShowsTheRightSum() throws {
        let sum = SolvedSum(task: try task("7 · 8 =", right: "56"), index: 0)
        XCTAssertEqual(sum.spoken, "7 · 8 = 56")
        XCTAssertEqual(SolvedSum(task: try task("Dort liegt ein Stain.", right: "Dort liegt ein Stein."), index: 1).spoken, "Dort liegt ein Stein.")
    }

    /// Das Punktfeld zeigt den Schritt von der Quadratzahl; ohne kleine Malaufgabe gibt es kein Bild.
    func testDotFieldOnlyForSmallTimesTables() throws {
        let less = try XCTUnwrap(DotSum("7 · 8 ="))
        XCTAssertEqual([less.rows, less.columns, less.drawnRows], [7, 8, 8])
        XCTAssertEqual(less.step, .less, "8 · 8 ohne eine Reihe")
        let more = try XCTUnwrap(DotSum("8 · 7 ="))
        XCTAssertEqual([more.rows, more.columns, more.drawnRows], [8, 7, 8])
        XCTAssertEqual(more.step, .more, "7 · 7 und eine Reihe dazu")
        XCTAssertEqual(DotSum("3 · 7 =")?.step, DotSum.Step.none)
        for other in ["12 · 12 =", "125 + 37 =", "81 : 9 =", "2 · 3 · 4 =", "Rechne 7 · 8."] { XCTAssertNil(DotSum(other), other) }
    }

    /// Die Nahaufnahme zeigt die ganze alte Antwort und daneben Platz für die Lösung.
    @MainActor
    func testCloseUpHoldsOldAndNewAnswer() throws {
        let marks = PhotoMark.from(try load("DemoAddition").tasks, pageCount: 1)
        let old = try XCTUnwrap(marks.first { $0.task == 0 })
        let width = SheetCrop.closeWidth(of: old, answer: "623")
        let area = SheetCrop.closeUp(of: old, among: marks, width: width)
        XCTAssertLessThan(Double(area.minX), 2 * old.x - old.xEnd)
        XCTAssertGreaterThanOrEqual(Double(area.maxX) + 0.0001, old.xEnd + SheetCrop.lineAir("623"))
        XCTAssertLessThan(width, 0.35, "mindestens doppelt so groß wie die ganze Zeile")
        XCTAssertLessThan(Double(area.minY), old.y)
        XCTAssertGreaterThan(Double(area.maxY), old.y)
        let edge = PhotoMark(task: 0, page: 0, x: 0.93, xEnd: 0.97, y: 0.2, kind: .cross, order: 0)
        XCTAssertLessThanOrEqual(Double(SheetCrop.closeUp(of: edge, among: [edge], width: 0.3).maxX), 1.0001)
    }

    /// Im Text ist nie eine Lücke gelb, an der die Zeile umbrechen kann.
    @MainActor
    func testMarkerLeavesNoYellowRest() {
        XCTAssertEqual(String(TextReviewCard.highlighted("to long", together: true).characters), "to\u{00A0}long")
        let apart = TextReviewCard.highlighted("The film were", together: false)
        XCTAssertEqual(String(apart.characters), "The film were")
        XCTAssertEqual(apart.runs.filter { $0.attributes != AttributeContainer() }.count, 3)
        for run in apart.runs where run.attributes != AttributeContainer() {
            XCTAssertFalse(String(apart[run.range].characters).contains(" "))
        }
    }

    /// Solange eine Lesung offen ist, klingt der Stand nicht endgültig.
    @MainActor
    func testHeadlineNamesOpenReadings() throws {
        XCTAssertEqual(HomeView.headline(try load("DemoRechnen")), [T("home.count.right", 4), T("home.count.question.one"), T("home.count.unclear.one")].joined(separator: ", ").capitalizedStart)
    }

    /// Der Stand verschweigt keine Aufgabe: Die Summe ist immer die Zahl der Aufgaben.
    @MainActor
    func testHeadlineCountsEveryTask() throws {
        for name in ["DemoRechnen", "DemoReihe", "DemoAddition", "DemoDiktat"] {
            let original = try load(name)
            for index in original.tasks.indices {
                var changed: [CorrectionAnalysis] = [original, original, original, original]
                changed[0].tasks[index].markUnreadable()
                changed[1].tasks[index].exclude()
                changed[2].tasks[index].decide(correct: true)
                changed[3].tasks[index].decide(correct: false)
                for analysis in changed {
                    for understood in [false, true] {
                        let sum = HomeView.tallies(analysis, understood: understood).map(\.count).reduce(0, +)
                        XCTAssertEqual(sum, analysis.tasks.count, "\(name) \(index)")
                    }
                }
            }
        }
        let keys = HomeView.tallies(try load("DemoRechnen"), understood: true).map(\.key)
        XCTAssertEqual(keys, ["home.count.right", "home.count.cleared", "home.count.unclear"], "besprochen ist keine Frage mehr")
    }

    /// Einzahl und Mehrzahl stehen in jeder Sprache.
    func testCountsExistInEveryLanguage() throws {
        for language in AppSprache.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for name in ["right", "question", "cleared", "unclear", "excluded"] {
                let key = "home.count." + name
                XCTAssertTrue(bundle.localizedString(forKey: key, value: nil, table: nil).contains("%d"), language + key)
                XCTAssertTrue(bundle.localizedString(forKey: key + ".one", value: nil, table: nil).contains("1"), language + key)
            }
        }
    }

    /// Neben die alte Antwort kommt die Lösung nur, wenn auf dem Foto Platz ist.
    func testAnswerBesideTheLineOnlyWhenItFits() {
        let mark = PhotoMark(task: 0, page: 0, x: 0.40, xEnd: 0.44, y: 0.2, kind: .cross, order: 0)
        XCTAssertTrue(SheetCrop.fits("56", beside: mark))
        XCTAssertFalse(SheetCrop.fits("", beside: mark))
        let edge = PhotoMark(task: 0, page: 0, x: 0.90, xEnd: 0.95, y: 0.2, kind: .cross, order: 0)
        XCTAssertFalse(SheetCrop.fits("56", beside: edge))
    }

    func testDayWords() {
        let now = Date(timeIntervalSince1970: 1_794_182_400)
        let old = now.addingTimeInterval(-10 * 86_400)
        XCTAssertEqual(old.dayWord(now: now), old.longDay)
        XCTAssertNotEqual(now.dayWord(now: now), now.longDay)
        XCTAssertNotEqual(now.addingTimeInterval(-86_400).dayWord(now: now), now.dayWord(now: now))
        XCTAssertEqual("heute".capitalizedStart, "Heute")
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
    }

    /// Die Beispielarbeiten erzählen eine Geschichte: 15 von 22, sieben Fehler, davon fünf beim Rechnen.
    @MainActor
    func testSampleStoryAddsUp() throws {
        var right = 0, all = 0, calculation = 0, spelling = 0
        for sample in ScreenshotSupport.samples {
            XCTAssertNotNil(Bundle.main.url(forResource: sample.photo, withExtension: "jpg"), sample.photo)
            var analysis = try load(sample.analysis)
            for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: false) }
            guard !analysis.isOpenWork else { continue }
            right += analysis.correctCount
            all += analysis.gradedCount
            calculation += analysis.mistakes.filter { $0.errorKind == .calculation }.count
            spelling += analysis.mistakes.filter { $0.errorKind == .spelling }.count
        }
        XCTAssertEqual([right, all, calculation, spelling], [15, 22, 5, 2])
        let days = ScreenshotSupport.samples.map(\.daysAgo)
        XCTAssertEqual(days, days.sorted())
        XCTAssertEqual(Set(days).count, 5)
    }

    /// Jede Sprache hat alle Erklärungen der Beispielarbeiten.
    func testSampleTextsAreTranslatedInEveryLanguage() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSprachen", withExtension: "json"))
        let tables = try JSONDecoder().decode([String: [String: String]].self, from: Data(contentsOf: url))
        XCTAssertEqual(Set(tables.keys), Set(AppSprache.supported).subtracting(["de"]))
        let german = Set(try XCTUnwrap(tables["en"]).keys)
        for (language, table) in tables { XCTAssertEqual(Set(table.keys), german, language) }
        for name in ["DemoRechnen", "DemoReihe", "DemoAddition", "DemoDiktat"] {
            for task in try load(name).mistakes {
                for text in [task.thinkQuestion, task.hintChild, task.explanationChild] {
                    XCTAssertTrue(german.contains(text), text)
                    for (language, table) in tables {
                        let hint = table[task.hintChild] ?? ""
                        XCTAssertFalse(PracticeSheet.safeHint(hint, answer: task.correctAnswer).isEmpty, "\(language) \(task.number)")
                    }
                }
            }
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

    // MARK: Antwort prüfen (nur eindeutig rechenbare Aufgaben)

    private func task(_ question: String, right: String, read: String = "", note: String = "") throws -> TaskResult {
        var task = try XCTUnwrap(try load("DemoRechnen").tasks.first)
        task.question = question
        task.correctAnswer = right
        task.studentAnswer = read
        task.readingNote = note
        return task
    }

    func testAnswerFieldOnlyForSumsTheAppCanWorkOutItself() throws {
        XCTAssertEqual(AnswerCheck.expected(for: try task("7 · 8 =", right: "56")), 56)
        XCTAssertEqual(AnswerCheck.expected(for: try task("300 − 145 =", right: "155")), 155)
        XCTAssertEqual(AnswerCheck.expected(for: try task("2 + 3 · 4 =", right: "14")), 14, "Punkt vor Strich")
        XCTAssertEqual(AnswerCheck.expected(for: try task("81 : 9 =", right: "9")), 9)
        XCTAssertNil(AnswerCheck.expected(for: try task("7 · 8 =", right: "57")), "Antwort des Dienstes passt nicht zur Rechnung")
        XCTAssertNil(AnswerCheck.expected(for: try task("7 : 2 =", right: "3 Rest 1")))
        XCTAssertNil(AnswerCheck.expected(for: try task("x + 3 =", right: "7")))
        XCTAssertNil(AnswerCheck.expected(for: try task("Dort liegt ein Stein.", right: "Dort liegt ein Stein.")))
        XCTAssertNil(AnswerCheck.expected(for: try task("Rechne 7 · 8.", right: "56")))
    }

    func testAnswerIsReadTolerantly() throws {
        let sum = try task("7 · 8 =", right: "56")
        XCTAssertTrue(AnswerCheck.isRight(" 56 ", for: sum))
        XCTAssertFalse(AnswerCheck.isRight("54", for: sum))
        XCTAssertFalse(AnswerCheck.isRight("", for: sum))
        XCTAssertTrue(AnswerCheck.isRight("1.200", for: try task("600 · 2 =", right: "1200")), "Tausenderpunkt")
        XCTAssertTrue(AnswerCheck.isRight("0,5", for: try task("1 : 2 =", right: "0.5")))
        XCTAssertTrue(AnswerCheck.isPlainNumber(56))
        XCTAssertFalse(AnswerCheck.isPlainNumber(0.5))
    }

    func testReadingChoiceShowsTwoEqualOptions() throws {
        let open = try task("12 · 12 =", right: "144", read: "124", note: "124 oder 144? Die 2 könnte auch eine 4 sein.")
        XCTAssertEqual(ReadingChoice.options(for: open), ["124", "144"])
        XCTAssertTrue(ReadingChoice.isRight("144", for: open))
        XCTAssertFalse(ReadingChoice.isRight("124", for: open))
        XCTAssertNil(ReadingChoice.options(for: try task("12 · 12 =", right: "144", read: "124", note: "Undeutlich.")))
    }

    func testThinkPageNeverOpensTheSolutionByItself() {
        var sum = ThinkState(hasField: true, hasHint: true)
        XCTAssertEqual(sum.main, .check)
        XCTAssertEqual(sum.side, .hint)
        sum.answered(right: false)
        XCTAssertTrue(sum.hintShown)
        XCTAssertFalse(sum.isFinished)
        XCTAssertEqual(sum.side, .way)
        sum.answered(right: true)
        XCTAssertTrue(sum.solved)
        XCTAssertEqual(sum.main, .next)

        var words = ThinkState(hasField: false, hasHint: true)
        XCTAssertEqual(words.main, .hint, "ohne Rechnung kein Feld, der Tipp ist der Hauptknopf")
        words.hintShown = true
        XCTAssertEqual(words.main, .way)
        XCTAssertNil(ThinkState(hasField: true, hasHint: false).side, "ohne Tipp erst selbst versuchen")
    }

    // MARK: Profil und Bezahlseite

    @MainActor
    func testGradeFieldsFollowTheScale() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "RandTests"))
        defaults.removePersistentDomain(forName: "RandTests")
        let germany = GradeFields.fields(.germany, passMark: 50, defaults: defaults)
        XCTAssertEqual(germany.map(\.value), ["1", "2", "3", "4", "5", "6"])
        XCTAssertEqual(germany.map { Int($0.from.rounded()) }, [92, 81, 67, 50, 30, 0])
        XCTAssertEqual(GradeFields.fields(.portugal, passMark: 50, defaults: defaults).map(\.value), ["5", "4", "3", "2", "1"])
        XCTAssertTrue(GradeFields.fields(.swiss, passMark: 50, defaults: defaults).isEmpty)
        XCTAssertTrue(GradeFields.fields(.points, passMark: 50, defaults: defaults).isEmpty, "16 Felder wären unlesbar")
    }

    @MainActor
    func testChargeNamesDayPriceAndPeriod() {
        let plans = PremiumPlan.samples(AppRecipe.config.subscriptions)
        XCTAssertEqual(plans.map(\.isYearly), [true, false])
        let start = Date(timeIntervalSince1970: 1_794_182_400)
        let trial = plans[0].charge(now: start)
        XCTAssertEqual(plans.map(\.renewal), [T("pay.then.year"), T("pay.then.month")])
        XCTAssertEqual(plans.map(\.trialNote), [T("pay.days", 7), T("pay.days.none")])
        XCTAssertTrue(trial.contains(plans[0].price))
        XCTAssertTrue(trial.contains(start.addingTimeInterval(7 * 86_400).longDay))
        XCTAssertEqual(plans[0].button, T("pay.trial", 7))
        XCTAssertEqual(plans[1].charge(now: start), T("pay.charge.today", plans[1].price), "Monat ohne Probezeit: Abbuchung heute")
        XCTAssertEqual(plans[1].button, T("pay.start.month"))
    }

    func testPremiumLineNamesPriceAndPeriod() throws {
        let day = Date(timeIntervalSince1970: 1_794_182_400)
        let line = try XCTUnwrap(PremiumStatus.trial(until: day, price: "29,99 €", yearly: true).line)
        XCTAssertEqual(line, T("premium.trial.year", day.longDay, "29,99 €"))
        XCTAssertNil(PremiumStatus.none.line)
    }

    // MARK: Geräteprüfung 1

    func testMainButtonClearsTheTabBarExactlyOnce() {
        XCTAssertEqual(ShellBar.missing(needed: 106, received: 34), 72, "Platz der Leiste kommt nicht an: ganz ergänzen")
        XCTAssertEqual(ShellBar.missing(needed: 106, received: 106), 0, "kommt er an: nichts doppelt")
        XCTAssertEqual(ShellBar.missing(needed: 0, received: 34), 0, "Fenster ohne Leiste")
        XCTAssertEqual(ShellBar.missing(needed: 106, received: nil), 0)
    }

    func testSumsStayInOneLine() {
        XCTAssertEqual("8 · 8 = 64. Wie viele Achter hat 7 · 8 weniger?".keepingSums,
                       "8\u{00A0}·\u{00A0}8 =\u{00A0}64. Wie viele Achter hat 7\u{00A0}·\u{00A0}8 weniger?")
        XCTAssertEqual("12. Nov. · 4 von 6".keepingSums, "12. Nov. · 4 von 6")
        XCTAssertEqual("7 · 8 =".keepingSums, "7\u{00A0}·\u{00A0}8\u{00A0}=")
    }

    func testHyphensNeverChangeTheWords() {
        for text in ["Nutzungsbedingungen", "Hilfe, Rechtliches, Daten löschen", ""] {
            XCTAssertEqual(text.softHyphenated.replacingOccurrences(of: "\u{00AD}", with: ""), text)
        }
    }

    func testNightPaperDisappearsIntoThePage() {
        for channel in 0..<3 {
            XCTAssertEqual(NightPaper.value([0.97, 0.98, 0.99], channel: channel), NightPaper.ground[channel], accuracy: 0.001, "Papier = Seite")
            XCTAssertGreaterThan(NightPaper.value([0.2, 0.25, 0.55], channel: channel), 0.6, "blaue Tinte wird hell")
        }
        let ink = (0..<3).map { NightPaper.value([0.2, 0.25, 0.55], channel: $0) }
        XCTAssertGreaterThan(ink[2], ink[0], "Tintenblau bleibt blau")
    }

    // MARK: Geräteprüfung 2

    func testFinishedSheetIsDrawnStepByStep() {
        XCTAssertEqual([SolveStep.before] + SolveStep.timeline.map(\.step), SolveStep.allCases, "jeder Augenblick genau einmal")
        XCTAssertLessThan(SolveStep.timeline.map(\.wait).reduce(0, +), 2000, "der Moment hält nicht auf")
        XCTAssertLessThan(SolveStep.wiped, .struck)
    }

    @MainActor
    func testSolvedSheetLeavesOnlyTheRoomItNeeds() {
        XCTAssertEqual(SheetCrop.solvedAir([:]), 0.035, accuracy: 0.0001)
        XCTAssertEqual(SheetCrop.solvedAir([0: ""]), 0.035, accuracy: 0.0001)
        XCTAssertLessThan(SheetCrop.solvedAir([0: "623"]), 0.2, "größer als vorher")
        XCTAssertGreaterThan(SheetCrop.solvedAir([0: "623", 1: "12345678"]), SheetCrop.solvedAir([0: "623"]))
    }

    @MainActor
    func testFolderPreviewFillsItsFrameAndCutsNothing() {
        let page = CGSize(width: 1200, height: 1600)
        let size = SheetThumb.small(screen: 393)
        XCTAssertEqual(size.width, 170, accuracy: 0.01)
        let frame = size.height / size.width
        let areas = [CGRect(x: 0.07, y: 0.166, width: 0.9, height: 0.232), CGRect(x: 0.1, y: 0.16, width: 0.5, height: 0.18),
                     CGRect(x: 0, y: 0, width: 1, height: 0.05), CGRect(x: 0.3, y: 0.95, width: 0.4, height: 0.05)]
        for area in areas {
            let shown = SheetThumb.filled(area, imageSize: page, size: size)
            XCTAssertEqual((shown.height * page.height) / (shown.width * page.width), frame, accuracy: 0.001, "keine Fotokante im Rahmen")
            XCTAssertTrue(CGRect(x: -0.001, y: -0.001, width: 1.002, height: 1.002).contains(shown), "nie über das Blatt hinaus")
            XCTAssertTrue(shown.insetBy(dx: -0.001, dy: -0.001).contains(area), "der Ausschnitt bleibt ganz zu sehen")
        }
    }

    @MainActor
    func testMarginDigitsGrowWithLargeType() {
        XCTAssertEqual(MarginGlyph.labelSize(26), 15, accuracy: 0.01)
        XCTAssertGreaterThanOrEqual(MarginGlyph.labelSize(20), 13)
        XCTAssertGreaterThan(MarginGlyph.labelSize(38), 30)
    }

    @MainActor
    func testWorkPageReadsFromDoneToNextToLater() throws {
        var analysis = try load("DemoRechnen")
        for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: false) }
        let work = Correction(analysis: analysis, photo: nil, learner: .hare)
        work.discussedAt = .now
        XCTAssertEqual(FollowUp.nextStep(work), .understand)
        XCTAssertEqual(FollowUp.doneSteps(work), [.discuss])
        XCTAssertEqual(FollowUp.laterSteps(work), [.practice, .repeatLater])
        work.understoodAt = .now
        XCTAssertEqual(FollowUp.doneSteps(work), [.discuss, .understand])
        XCTAssertEqual(FollowUp.laterSteps(work), [.repeatLater])
    }

    func testPractisedComesOnlyAfterPractising() {
        GoalLog.clear()
        defer { GoalLog.clear() }
        var goal = LearningGoal(learner: .hare, subject: .math, text: "Siebener-Reihe", works: 2)
        XCTAssertFalse(GoalLog.hasStarted(goal))
        GoalLog.markStarted(goal)
        XCTAssertTrue(GoalLog.hasStarted(goal))
        XCTAssertNil(GoalLog.practicedAt(goal), "geöffnet ist noch nicht geübt")
        goal.latest = Date.now.addingTimeInterval(3600)
        XCTAssertFalse(GoalLog.hasStarted(goal), "neue Arbeit, neu üben")
        goal.latest = .distantPast
        _ = GoalLog.prune(keeping: [])
        XCTAssertFalse(GoalLog.hasStarted(goal), "beim Löschen verschwindet auch dieser Eintrag")
    }

    @MainActor
    func testConsentSheetCoversNameAndClass() {
        XCTAssertNotNil(ExampleWork.named)
        for bar in RedactedHead.bars { XCTAssertTrue(RedactedHead.area.contains(bar)) }
        XCTAssertEqual(RedactedHead.barKeys.count, RedactedHead.bars.count, "jeder Balken ist beschriftet")
        for key in RedactedHead.barKeys { XCTAssertNotEqual(T(key), key) }
        // Gemessen an demo-name.jpg: oberste und unterste Tinte beider Zeilen; die Aufgabe darunter beginnt bei 0,2938.
        let ink = [(0.1793, 0.2180), (0.2344, 0.2738)]
        for (bar, line) in zip(RedactedHead.bars, ink) {
            XCTAssertLessThan(Double(bar.minY), line.0 - 0.0015)
            XCTAssertGreaterThan(Double(bar.maxY), line.1 + 0.0015)
            XCTAssertLessThan(Double(bar.maxY), 0.2938)
        }
        XCTAssertFalse(Date(timeIntervalSince1970: 1_794_182_400).longDay.contains(" "), "Datum bricht nicht um")
    }

    @MainActor
    func testPaywallExampleShowsAllThreeSteps() throws {
        let example = try XCTUnwrap(PayExample(try load("DemoRechnen")))
        XCTAssertEqual(example.think, try load("DemoRechnen").tasks[0].thinkQuestion, "eine Frage, keine Lösung")
        XCTAssertFalse(example.think.contains("56"))
        XCTAssertFalse(example.hint.contains("56"), "der Tipp verrät die Lösung nicht")
        XCTAssertTrue(example.way.contains("56"))
        XCTAssertNil(PayExample(nil))
        XCTAssertEqual(example.task, 0, "das Blatt zeigt genau diese Zeile")
        XCTAssertNotNil(PayExample.shown(nil), "auch ohne eigene Arbeit steht zu jedem Schritt ein echtes Beispiel")
    }

    // MARK: Geräteprüfung 3

    @MainActor
    func testHomeButtonLeadsToWhatIsStillOpen() throws {
        var analysis = try load("DemoRechnen")
        XCTAssertEqual(HomeView.job(analysis, understood: false), .decide(4), "zuerst die unsichere Stelle")
        XCTAssertEqual(HomeView.legend(analysis, understood: false), T("sign.legend.dashed"))
        var unreadable = analysis
        unreadable.tasks[4].markUnreadable()
        XCTAssertEqual(HomeView.job(unreadable, understood: false), .clarify(0), "nicht lesbar hält die Fragen nicht auf")
        XCTAssertEqual(HomeView.job(unreadable, understood: true), .decide(4), "bleibt aber offen")
        var wrong = analysis
        wrong.tasks[4].decide(correct: false)
        XCTAssertEqual(HomeView.job(wrong, understood: false), .clarify(0), "dann der erste Fehler")
        XCTAssertEqual(HomeView.legend(wrong, understood: false), T("sign.legend.yellow"))
        XCTAssertEqual(HomeView.headline(wrong), T("home.right", 4, 6))
        for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: true) }
        XCTAssertNil(HomeView.job(analysis, understood: true), "nichts offen: Fotografieren ist der Hauptknopf")
        XCTAssertNil(HomeView.job(nil, understood: false))
        XCTAssertTrue(HomeView.clarifyTitle(analysis, 0).contains("a"))
    }

    @MainActor
    func testFinishedWorkShowsOnlyTheImprovedLine() {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 40)).image { _ in }
        let source = SheetSource(images: [image], marks: [mark(0, y: 0.2), mark(1, y: 0.257, kind: .check), mark(2, y: 0.315)])
        XCTAssertEqual(SolvedLines.marks(source, solved: [0: "623"])?.map(\.task), [0])
        XCTAssertEqual(SolvedLines.marks(source, solved: [2: "9", 0: "623"])?.map(\.task), [0, 2])
        XCTAssertNil(SolvedLines.marks(source, solved: [:]), "ohne Fehler das ganze Blatt")
        XCTAssertNil(SolvedLines.marks(source, solved: [7: "1"]), "Stelle fehlt auf dem Foto: das ganze Blatt")
    }

    @MainActor
    func testWrongWordsAreMarkedOnlyWhereTheyAreCertain() throws {
        let review = try XCTUnwrap(try load("DemoText").shownTextReview)
        let texts = review.originalText.split(separator: "\n").map(String.init)
        let lines = texts.enumerated().map { index, text in
            WordFinder.Line(text: text) { range in
                let from = Double(text.distance(from: text.startIndex, to: range.lowerBound)) / 60
                let length = Double(text.distance(from: range.lowerBound, to: range.upperBound)) / 60
                return CGRect(x: from, y: 0.2 + 0.06 * Double(index), width: length, height: 0.04)
            }
        }
        let marks = WordFinder.marks(lines: lines, review: review, page: 0)
        XCTAssertEqual(marks.count, review.markedRanges().count, "jede Stelle steht genau einmal in ihrer Zeile")
        XCTAssertEqual(WordFinder.onePerLine(marks).count, 3, "ein Zeichen je Zeile mit Fehlern")
        XCTAssertTrue(WordFinder.marks(lines: [], review: review, page: 0).isEmpty, "nichts erkannt, nichts markiert")
        XCTAssertEqual(WordFinder.wholeWords("go", in: "good go").count, 1)
    }

    /// Farbe und Strich enden an der Tinte des Worts, nicht im Nachbarwort.
    func testWordEdgesMoveToTheGapsBesideTheWord() {
        var ink = [Bool](repeating: false, count: 1000)
        for x in 100..<200 { ink[x] = true }  // Nachbarwort
        for x in 215..<300 { ink[x] = true }  // das Wort
        for x in 312..<400 { ink[x] = true }  // Nachbarwort
        let cut = WordFinder.edges(from: 0.198, to: 0.318, ink: ink)
        XCTAssertEqual(cut.from, 0.215, accuracy: 0.0001)
        XCTAssertEqual(cut.to, 0.3, accuracy: 0.0001)
        let loose = WordFinder.edges(from: 0.202, to: 0.311, ink: ink)
        XCTAssertEqual(loose.from, 0.2075, accuracy: 0.0001, "in der Lücke höchstens bis zur Mitte")
        XCTAssertEqual(loose.to, 0.306, accuracy: 0.0001)
        let solid = WordFinder.edges(from: 0.2, to: 0.3, ink: [Bool](repeating: true, count: 1000))
        XCTAssertEqual(solid.from, 0.2, accuracy: 0.0001)
    }

    /// Geschafft: eine lange Rechnung bricht vor der Antwort um, beide Zeilen gleich groß; eine kurze steht in einer.
    @MainActor
    func testSolvedEquationShowsTheWholeSum() throws {
        let marks = PhotoMark.from(try load("DemoAddition").tasks, pageCount: 1)
        let old = try XCTUnwrap(marks.first { $0.task == 0 })
        let long = SheetCrop.equation(of: old, among: marks, left: 0.087, answer: "623", minWidth: 0.35)
        let sum = try XCTUnwrap(long.sum)
        XCTAssertEqual(Double(sum.width), Double(long.answer.width), accuracy: 0.0001)
        XCTAssertLessThanOrEqual(Double(sum.minX), 0.0871, "die Rechnung ist ganz zu sehen")
        XCTAssertLessThan(Double(sum.maxX), 2 * old.x - old.xEnd, "ohne die alte Antwort")
        XCTAssertGreaterThanOrEqual(Double(long.answer.maxX) + 0.0001, old.xEnd + SheetCrop.lineAir("623"))
        let short = PhotoMark(task: 0, page: 0, x: 0.4005, xEnd: 0.4366, y: 0.2, kind: .cross, order: 0)
        XCTAssertNil(SheetCrop.equation(of: short, among: [short], left: 0.1, answer: "56", minWidth: 0.35).sum)
    }

    // MARK: Ausschnitte

    func testLinesAreNeverEnlargedUntilTheyAreSoft() {
        XCTAssertEqual(SheetCrop.sharpWidth(pixels: 1920), 0.35, accuracy: 0.0001)
        XCTAssertGreaterThan(SheetCrop.sharpWidth(pixels: 960), 0.5, "kleines Foto: mehr vom Blatt statt weicher Schrift")
        XCTAssertEqual(SheetCrop.sharpWidth(pixels: 100), 1, accuracy: 0.0001)
        let area = CGRect(x: 0.4, y: 0.1, width: 0.3, height: 0.06)
        XCTAssertEqual(Double(SheetCrop.sharpPoints(area: area, pixels: 1000)), 200, accuracy: 0.01)
    }

    /// Reste von Nachbarzeichen verschwinden, die eigene Schrift bleibt.
    func testNeighbourInkIsCoveredAndOwnInkIsNot() throws {
        let width = 60, height = 40
        var pixels = [UInt8](repeating: 250, count: width * height)
        func ink(_ columns: Range<Int>, _ rows: Range<Int>) {
            for y in rows { for x in columns { pixels[y * width + x] = 40 } }
        }
        ink(30..<33, 0..<5)     // Fuß der Klammer aus der Zeile darüber
        ink(0..<4, 18..<20)     // halbes Gleichheitszeichen
        ink(20..<24, 10..<30)   // eigene Ziffer
        ink(40..<43, 0..<30)    // eigene Ziffer, die oben anstößt
        let mask = try XCTUnwrap(StrayInk.mask(pixels: pixels, width: width, height: height, answerLeft: 12))
        XCTAssertTrue(mask[2 * width + 31])
        XCTAssertTrue(mask[18 * width + 1])
        XCTAssertFalse(mask[20 * width + 21])
        XCTAssertFalse(mask[1 * width + 41])
        let whole = try XCTUnwrap(StrayInk.mask(pixels: pixels, width: width, height: height, answerLeft: nil))
        XCTAssertFalse(whole[18 * width + 1], "ganze Zeile: links steht nichts Fremdes")
        XCTAssertNil(StrayInk.mask(pixels: [UInt8](repeating: 250, count: 100), width: 10, height: 10, answerLeft: nil))
    }

    func testFreeTextShowsOnlyTheWrittenPart() throws {
        let width = InkEdge.width, height = 320
        var pixels = [UInt8](repeating: 250, count: width * height)
        for y in 0..<height { pixels[y * width + 16] = 120 }
        for y in 60..<110 { for x in 30..<60 { pixels[y * width + x] = 60 } }
        let area = try XCTUnwrap(InkEdge.block(pixels: pixels))
        XCTAssertEqual(Double(area.minY), 60.0 / 320 - 0.018, accuracy: 0.001)
        XCTAssertLessThan(Double(area.maxY), 0.4)
        XCTAssertNil(InkEdge.block(pixels: [UInt8](repeating: 250, count: width * height)), "leeres Papier")
    }

    @MainActor
    func testTextShowsOneSignPerMistake() {
        let marks = [mark(0, y: 0.2), mark(1, y: 0.2), mark(2, y: 0.26)]
        let lines = WordFinder.onePerLine(marks)
        XCTAssertEqual(lines.map { SheetPage.signCount($0, among: marks) }, [2, 1])
        XCTAssertLessThanOrEqual(SheetPage.groupSize(count: 2, wanted: 26) * 2 + 2, Raster.margin)
    }

    /// Das Beispielblatt und seine Auswertung gehören zusammen.
    @MainActor
    func testExampleSheetMatchesItsQuestion() throws {
        let example = try XCTUnwrap(PayExample.shown(nil))
        XCTAssertTrue(ExampleWork.marks.contains { $0.task == example.task })
        XCTAssertEqual(ExampleWork.marks.count, 6)
        XCTAssertEqual(ExampleWork.marks.filter { $0.kind == .cross }.count, 2)
    }

    private func load(_ name: String) throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"), name)
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }
}
