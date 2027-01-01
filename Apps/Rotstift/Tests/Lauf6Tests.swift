import UIKit
import XCTest
import SwiftData
import PhotoCore
@testable import Rotstift

/// Prüfung vom 24.12.2026: Noten je Land, freie Texte, Wiederholen, Löschen, PDF-Seiten, Sprache.
@MainActor
final class Lauf6Tests: XCTestCase {
    private func load(_ name: String) throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    private var store: ModelContainer!

    override func setUp() async throws {
        store = try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        GoalLog.clear()
    }

    private func work(_ analysis: CorrectionAnalysis) -> Correction {
        let correction = Correction(analysis: analysis, photo: nil, learner: .hare)
        store.mainContext.insert(correction)
        return correction
    }

    private func settled() throws -> CorrectionAnalysis {
        var analysis = try load("DemoRechnen")
        for index in analysis.tasksToCheck { analysis.tasks[index].decide(correct: true) }
        return analysis
    }

    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("rotstift-test-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    override func tearDown() async throws {
        GoalLog.clear()
    }

    // MARK: Alles aus der Wertung genommen

    func testExcludingEverythingKeepsTheWorkAndGivesNoGrade() throws {
        var analysis = try settled()
        analysis.pointsConfirmed = true
        for index in analysis.tasks.indices { analysis.tasks[index].exclude() }
        XCTAssertTrue(analysis.isUsable, "bleibt eine erkannte Schularbeit")
        XCTAssertEqual(analysis.gradeHold, .nothingGraded, "keine schlechteste Note aus null Punkten")
        let correction = work(analysis)
        XCTAssertFalse(correction.countsForProgress)
        XCTAssertNil(correction.grade)
    }

    // MARK: Freie Texte

    func testOpenWorkDoesNotCountInProgressOrTrend() throws {
        var text = try load("DemoText")
        for index in text.tasksToCheck { text.tasks[index].decide(correct: true) }
        XCTAssertTrue(text.isOpenWork)
        let essay = work(text)
        let math = try work(settled())
        XCTAssertFalse(essay.countsForProgress)
        XCTAssertTrue(math.countsForProgress)
        XCTAssertEqual(Insights.subjects([essay, math]).map(\.subject), [.math])
        XCTAssertNil(HomeView.trend(of: essay, in: [essay, math]))
        XCTAssertEqual(WorkState(essay).line, T("text.count", 6), "Fehlerzahl statt Punkten")
    }

    // MARK: Noten je Land

    func testSuggestedScaleFitsTheCountry() {
        XCTAssertEqual(GradingScale.suggested(region: "DE", level: "primary"), .germany)
        XCTAssertEqual(GradingScale.suggested(region: "AT", level: "upper"), .austria, "0 bis 15 Punkte gibt es nur in Deutschland")
        XCTAssertEqual(GradingScale.suggested(region: "CH", level: nil), .swiss)
        XCTAssertEqual(GradingScale.suggested(region: "FR", level: "secondary"), .twenty)
        XCTAssertEqual(GradingScale.suggested(region: "FR", level: "primary"), .ten)
        XCTAssertEqual(GradingScale.suggested(region: "PT", level: "primary"), .portugal)
        XCTAssertEqual(GradingScale.suggested(region: "PT", level: "upper"), .twenty)
        XCTAssertEqual(GradingScale.suggested(region: "ES", level: nil), .ten)
        XCTAssertEqual(GradingScale.suggested(region: "IT", level: nil), .italy)
        XCTAssertEqual(GradingScale.suggested(region: "NL", level: nil), .dutch)
        XCTAssertEqual(GradingScale.suggested(region: "PL", level: nil), .percent, "keine erfundene Note")
        XCTAssertEqual(GradingScale.suggested(region: "US", level: "upper"), .percent)
    }

    func testLinearScales() {
        XCTAssertEqual(GradingScale.swiss.linearValue(percent: 0), 1, accuracy: 0.001)
        XCTAssertEqual(GradingScale.swiss.linearValue(percent: 60), 4, accuracy: 0.001)
        XCTAssertEqual(GradingScale.swiss.linearValue(percent: 100), 6, accuracy: 0.001)
        XCTAssertEqual(GradingScale.dutch.linearValue(percent: 50), 5.5, accuracy: 0.001)
        XCTAssertEqual(GradingScale.twenty.linearValue(percent: 72), 14.5, accuracy: 0.001)
        XCTAssertEqual(GradingScale.italy.linearValue(percent: 60), 6, accuracy: 0.001)
        XCTAssertTrue(GradingScale.ten.grade(percent: 50).isPassing)
        XCTAssertFalse(GradingScale.italy.grade(percent: 55).isPassing)
        XCTAssertTrue(GradingScale.swiss.grade(percent: 60).isPassing)
        XCTAssertEqual(GradingScale.percent.grade(percent: 72).short, 72.0.percentText)
    }

    func testPortugueseLevels() {
        let values = [95.0, 90, 89, 70, 69, 50, 49, 20, 19].map { GradingScale.portugal.grade(percent: $0).value }
        XCTAssertEqual(values, [5, 5, 4, 4, 3, 3, 2, 2, 1])
        XCTAssertEqual(GradingScale.portugal.passLine(), 50, accuracy: 0.001)
    }

    func testLinearScalesNeverTakeCustomLimits() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "rotstift.tests.linear"))
        defaults.removePersistentDomain(forName: "rotstift.tests.linear")
        for scale in GradingScale.allCases where scale.isLinear {
            GradingScale.setCustomLimits([], for: scale, defaults: defaults)
            XCTAssertNil(GradingScale.customLimits(for: scale, defaults: defaults))
        }
    }

    // MARK: Wiederholen und Lernziel

    func testRepeatStepOpensAtTheStartOfTheSeventhDay() throws {
        let correction = try work(settled())
        let calendar = Calendar.current
        correction.createdAt = try XCTUnwrap(calendar.date(bySettingHour: 21, minute: 30, second: 0, of: .now))
        correction.discussedAt = .now
        correction.understoodAt = .now
        correction.practiceDone = Set(0..<correction.practiceCount)
        let day = try XCTUnwrap(calendar.date(byAdding: .day, value: 7, to: correction.createdAt))
        let reminder = try XCTUnwrap(calendar.date(bySettingHour: 17, minute: 0, second: 0, of: day))
        XCTAssertTrue(FollowUp.isActionable(correction, now: reminder), "wenn die Erinnerung kommt, ist der Schritt offen")
        XCTAssertFalse(FollowUp.isActionable(correction, now: calendar.startOfDay(for: day).addingTimeInterval(-60)))
    }

    func testWorkWithoutExercisesHasNothingToRepeat() throws {
        var analysis = try settled()
        analysis.practice = []
        let correction = work(analysis)
        correction.discussedAt = .now
        correction.understoodAt = .now
        XCTAssertTrue(FollowUp.isComplete(correction))
    }

    func testPracticedGoalOpensAgainWithANewerWork() {
        var goal = LearningGoal(learner: .hare, subject: .math, text: "Siebener-Reihe", works: 1)
        let practiced = Date.now
        goal.latest = practiced.addingTimeInterval(-3600)
        GoalLog.markPracticed(goal, at: practiced)
        XCTAssertNotNil(GoalLog.practicedAt(goal))
        goal.latest = practiced.addingTimeInterval(3600)
        XCTAssertNil(GoalLog.practicedAt(goal), "kam danach wieder vor")
    }

    func testDeletingTheLastWorkCancelsItsGoalReminder() throws {
        let last = try work(settled())
        try store.mainContext.save()
        let goal = try XCTUnwrap(Insights.goals([last]).first)
        XCTAssertTrue(Insights.goalIDs([last]).contains(goal.id))
        GoalLog.markPracticed(goal)
        var cancelled: [String] = []
        FollowUp.delete([last], in: store.mainContext) { cancelled += $0 }
        XCTAssertTrue(cancelled.contains(goal.id))
        XCTAssertTrue(GoalLog.ids.isEmpty)
    }

    // MARK: Löschen räumt Nebendateien auf

    func testResultCacheAndSheetsAreRemoved() throws {
        let cache = try folder()
        try Data("{}".utf8).write(to: cache.appendingPathComponent("a.json"))
        LocalTraces.clearResultCache(in: cache)
        XCTAssertFalse(FileManager.default.fileExists(atPath: cache.path))
        XCTAssertEqual(LocalTraces.resultFolder?.lastPathComponent, "PhotoCoreResults", "gleicher Ordner wie im Kern")

        let sheets = try folder()
        let pdf = sheets.appendingPathComponent("Bogen.pdf")
        let other = sheets.appendingPathComponent("bleibt.txt")
        try Data([1]).write(to: pdf)
        try Data([1]).write(to: other)
        LocalTraces.clearSheets(in: sheets)
        XCTAssertFalse(FileManager.default.fileExists(atPath: pdf.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: other.path))
        try FileManager.default.removeItem(at: sheets)
    }

    // MARK: PDF auf A4-Seiten

    func testPagesBreakOnlyBetweenBlocks() {
        XCTAssertEqual(SheetPager.split(heights: [100, 100, 100], spacing: 10, available: 210), [[0, 1], [2]])
        XCTAssertEqual(SheetPager.split(heights: [50, 900, 50], spacing: 10, available: 700), [[0], [1], [2]], "zu hoher Abschnitt steht allein")
        XCTAssertEqual(SheetPager.split(heights: [], spacing: 10, available: 700), [])
    }

    func testLongCorrectionSheetHasSeveralA4Pages() throws {
        var analysis = try settled()
        let tasks = analysis.tasks
        for _ in 0..<6 { analysis.tasks += tasks }
        let url = try XCTUnwrap(CorrectionSheet.makePDF(analysis: analysis, date: .now))
        defer { try? FileManager.default.removeItem(at: url) }
        let document = try XCTUnwrap(CGPDFDocument(url as CFURL))
        XCTAssertGreaterThan(document.numberOfPages, 1)
        let box = try XCTUnwrap(document.page(at: 1)).getBoxRect(.mediaBox)
        XCTAssertEqual(box.width, CorrectionSheet.pageWidth, accuracy: 1)
        XCTAssertEqual(box.height, CorrectionSheet.pageHeight, accuracy: 1)
    }

    /// Eine abgeschnittene oder fehlende Datei gilt nicht als fertiger Bogen.
    func testBrokenSheetIsNotReportedAsDone() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".pdf")
        defer { try? FileManager.default.removeItem(at: url) }
        XCTAssertFalse(SheetPager.isComplete(url, pages: 1))
        try Data("kein PDF".utf8).write(to: url)
        XCTAssertFalse(SheetPager.isComplete(url, pages: 1))
        let items = [PracticeSheet.Item(question: "7 · 7 =", hint: "", answer: "49")]
        XCTAssertTrue(SheetPager.render(PracticeSheet.pages(items: items, date: .now), to: url))
        XCTAssertTrue(SheetPager.isComplete(url, pages: 2))
        XCTAssertFalse(SheetPager.isComplete(url, pages: 3))
    }

    func testPracticeSheetStartsSolutionsOnTheirOwnPage() throws {
        let items = [PracticeSheet.Item(question: "7 · 7 =", hint: "", answer: "49")]
        XCTAssertEqual(PracticeSheet.pages(items: items, date: .now).count, 2)
    }

    // MARK: Lernprofil, Sprache, Schwärzen, Vergrößern

    func testLearnerFilterEndsWhenTheProfileIsGone() {
        XCTAssertEqual(Learner.effectiveFilter(.tortoise, count: 2), .tortoise)
        XCTAssertNil(Learner.effectiveFilter(.tortoise, count: 1))
        XCTAssertNil(Learner.effectiveFilter(.bird, count: 2))
        XCTAssertNil(Learner.effectiveFilter(nil, count: 3))
    }

    func testChosenLearnerSurvivesUntilTheNextPhoto() throws {
        let draft = ResultDraft()
        let analysis = try settled()
        let capture = UUID()
        draft.begin(captureID: capture, analysis: analysis)
        draft.learner = .cat
        draft.begin(captureID: capture, analysis: analysis)
        XCTAssertEqual(draft.learner, .cat, "Rückfrage zur selben Aufnahme")
        draft.begin(captureID: UUID(), analysis: analysis)
        XCTAssertNil(draft.learner)
    }

    func testLanguageFallsBackToEnglish() {
        XCTAssertEqual(AppSprache.resolve(chosen: "", preferred: ["ja-JP"]), "en")
        XCTAssertEqual(AppSprache.resolve(chosen: "", preferred: ["ja-JP", "fr-CA"]), "fr")
        XCTAssertEqual(AppSprache.resolve(chosen: "pl", preferred: ["de-DE"]), "pl")
        XCTAssertEqual(AppSprache.resolve(chosen: "xx", preferred: ["de-AT"]), "de")
    }

    func testRedactionKnowsNameFieldsInEveryLanguage() {
        func hit(_ line: String) -> Bool { AppRecipe.redactionKeywords.contains { line.lowercased().contains($0) } }
        for line in ["Name: Mia", "Klasse 4b", "Student: Tom", "Nom : Léa", "Prénom", "Nombre: Ana", "Apellidos", "Cognome", "Nome: Rita",
                     "Turma 5", "Naam: Daan", "Klas: 6", "Imię i nazwisko", "Klasa 3"] {
            XCTAssertTrue(hit(line), line)
        }
        XCTAssertFalse(hit("Les nombres décimaux"), "Überschrift bleibt lesbar")
    }

    func testZoomContinuesWhereTheLastGestureEnded() {
        XCTAssertEqual(SourceCompareSheet.zoom(base: 2, gesture: 1.5), 3, accuracy: 0.001)
        XCTAssertEqual(SourceCompareSheet.zoom(base: 2, gesture: 0.1), 1, accuracy: 0.001)
        XCTAssertEqual(SourceCompareSheet.zoom(base: 3, gesture: 3), 4, accuracy: 0.001)
    }
}
