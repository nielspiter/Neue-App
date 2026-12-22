import XCTest
import SwiftData
import PhotoCore
@testable import Rotstift

/// Abnahme der Funktionsprüfung (Rotstift-P2, P3, P4, P5, P6, P8): geprüft wird die Wirkung im Datenmodell, ohne Bildschirm.
final class AbnahmeTests: XCTestCase {
    private func rechnen() throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    private func memoryContainer() throws -> ModelContainer {
        try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    // MARK: P2: Rückfrage führt zusammen statt zu ersetzen, Speichern legt nie doppelt an

    func testReplyOnlyAddsTheAnswer() throws {
        var mine = try rechnen()
        let e = try XCTUnwrap(mine.tasks.firstIndex { $0.number == "e" })
        mine.tasks[e].decide(correct: false)
        mine.pointsConfirmed = true
        var reply = try rechnen()
        reply.answer = "Weil 7 · 8 = 56 ist."
        let merged = mine.merging(reply: reply)
        XCTAssertEqual(merged.answer, "Weil 7 · 8 = 56 ist.")
        XCTAssertFalse(merged.tasks[e].needsCheck, "Entscheidung bleibt nach der Rückfrage")
        XCTAssertEqual(merged.tasks[e].verdict, .wrong)
        XCTAssertTrue(merged.pointsConfirmed)
        XCTAssertEqual(merged.tasks, mine.tasks)
    }

    @MainActor
    func testSaveAskSaveGivesExactlyOneCorrection() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let draft = ResultDraft()
        let capture = UUID()
        let base = try rechnen()
        let e = try XCTUnwrap(base.tasks.firstIndex { $0.number == "e" })

        // Erstes Ergebnis: Lesung entscheiden, speichern.
        var shown = draft.shownAnalysis(for: base, question: nil, captureID: capture)
        draft.begin(captureID: capture, analysis: shown)
        shown.tasks[e].decide(correct: true)
        draft.update(shown)
        let first = draft.save(shown, pages: [Data([1]), Data([2])], thumbnail: nil, learner: .hare,
                               asksUsed: 0, question: nil, in: context)
        XCTAssertTrue(first.isNew)

        // Rückfrage: Die KI schickt eine frische Auswertung mit offener Lesung und einer Antwort.
        var reply = base
        reply.answer = "Die 4 ist schwer zu lesen."
        let afterAsk = draft.shownAnalysis(for: reply, question: "Warum offen?", captureID: capture)
        draft.begin(captureID: capture, analysis: afterAsk)
        XCTAssertFalse(afterAsk.tasks[e].needsCheck, "Entscheidung bleibt")
        XCTAssertEqual(afterAsk.answer, "Die 4 ist schwer zu lesen.")
        XCTAssertNotNil(draft.savedCorrection, "Gespeicherte Arbeit bleibt über die Rückfrage hinweg bekannt")

        // Noch einmal speichern: dieselbe Arbeit, keine zweite.
        let second = draft.save(afterAsk, pages: [], thumbnail: nil, learner: .hare, asksUsed: 1, question: "Warum offen?", in: context)
        XCTAssertFalse(second.isNew)
        let all = try context.fetch(FetchDescriptor<Correction>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.analysis?.answer, "Die 4 ist schwer zu lesen.")
        XCTAssertEqual(all.first?.openTasks, 0)
        XCTAssertEqual(all.first?.asksUsed, 1)
        XCTAssertEqual(all.first?.lastQuestion, "Warum offen?")

        // Neue Aufnahme: eigenes Ergebnis, eigene Arbeit.
        let next = UUID()
        XCTAssertEqual(draft.shownAnalysis(for: base, question: nil, captureID: next), base)
        draft.begin(captureID: next, analysis: base)
        XCTAssertNil(draft.savedCorrection)
    }

    // MARK: P3: Frag nach aus der Mappe

    @MainActor
    func testFolderAskCountsAndKeepsDecisions() throws {
        let container = try memoryContainer()
        var analysis = try rechnen()
        let e = try XCTUnwrap(analysis.tasks.firstIndex { $0.number == "e" })
        analysis.tasks[e].decide(correct: false)
        let correction = Correction(analysis: analysis, photo: nil, learner: .hare, pages: [Data([1])])
        container.mainContext.insert(correction)
        XCTAssertEqual(correction.asksLeft, FolderAsk.perWork)
        correction.asksUsed = FolderAsk.perWork
        XCTAssertEqual(correction.asksLeft, 0)

        var reply = try rechnen()
        reply.answer = "Antwort"
        correction.update(try XCTUnwrap(correction.analysis).merging(reply: reply))
        XCTAssertEqual(correction.analysis?.answer, "Antwort")
        XCTAssertEqual(correction.analysis?.tasks[e].verdict, .wrong)
        XCTAssertTrue(correction.isSettled)

        let sent = FolderAsk.context(question: "  Warum ist e falsch?  ", answers: OnboardingAnswers(values: ["role": "parent", "name": "Lena"]))
        XCTAssertEqual(sent["user_question"], "Warum ist e falsch?")
        XCTAssertTrue(Set(sent.keys).isSubset(of: ["role", "level", "user_question"]))
    }

    // MARK: P4: alle Seiten gespeichert, auch nach dem Neuladen

    @MainActor
    func testAllPagesSurviveReload() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("rotstift-\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: url) }
        let pageOne = Data((0..<4_000).map { UInt8($0 % 251) })
        let pageTwo = Data((0..<6_000).map { UInt8($0 % 241) })
        let id: UUID
        do {
            let container = try ModelContainer(for: Correction.self,
                                               configurations: ModelConfiguration(url: url, cloudKitDatabase: .none))
            let correction = Correction(analysis: try rechnen(), photo: Data([9]), learner: .hare, pages: [pageOne, pageTwo])
            container.mainContext.insert(correction)
            try container.mainContext.save()
            id = correction.id
        }
        let reopened = try ModelContainer(for: Correction.self,
                                          configurations: ModelConfiguration(url: url, cloudKitDatabase: .none))
        let loaded = try XCTUnwrap(try reopened.mainContext.fetch(FetchDescriptor<Correction>()).first { $0.id == id })
        XCTAssertEqual(loaded.pages, [pageOne, pageTwo])
        XCTAssertEqual(loaded.sheetPages.count, 2)
    }

    @MainActor
    func testOldWorkWithoutPagesShowsPreview() throws {
        let container = try memoryContainer()
        let old = Correction(analysis: try rechnen(), photo: Data([7]), learner: .hare)
        container.mainContext.insert(old)
        XCTAssertTrue(old.pages.isEmpty)
        XCTAssertEqual(old.sheetPages, [Data([7])])
    }

    // MARK: P5: vier Plätze, der vierte heißt Seite 4 oder Lösungsblatt

    func testFourthSlotIsPageFourOrAnswerKey() {
        let shots = AppRecipe.scanConfig(answers: OnboardingAnswers()).extraShots
        XCTAssertEqual(shots.count, 3, "Hauptfoto + 3 = bis zu 4 Seiten")
        XCTAssertTrue(shots[2].title.contains("4"), "4. Platz nennt Seite 4: \(shots[2].title)")
    }

    // MARK: P6: Erinnerung wird beim Löschen abbestellt

    @MainActor
    func testDeletingCancelsTheRepeatReminder() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let keep = Correction(analysis: try rechnen(), photo: nil, learner: .hare)
        let gone = Correction(analysis: try rechnen(), photo: nil, learner: .hare)
        [keep, gone].forEach(context.insert)
        try context.save()
        var cancelled: [String] = []
        FollowUp.delete([gone], in: context) { cancelled += $0 }
        XCTAssertEqual(cancelled, [FollowUp.repeatReminderID(for: gone)])
        XCTAssertFalse(cancelled.contains(FollowUp.repeatReminderID(for: keep)))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Correction>()), 1)
    }

    @MainActor
    func testDeleteAllFindsEveryRepeatReminderAndClearsGoalLog() {
        let pending = ["rotstift.repeat.A", "core.trial", "rotstift.repeat.B", "hare|math|ie"]
        XCTAssertEqual(FollowUp.repeatReminderIDs(in: pending), ["rotstift.repeat.A", "rotstift.repeat.B"])
        let goal = LearningGoal(learner: .hare, subject: .german, text: "Wörter mit ie", works: 2)
        GoalLog.markPracticed(goal)
        XCTAssertTrue(GoalLog.ids.contains(goal.id))
        var cancelled: [String] = []
        FollowUp.cancelAllReminders { cancelled += $0 }
        XCTAssertTrue(cancelled.contains(goal.id), "Lernziel-Erinnerung abbestellt")
        XCTAssertTrue(GoalLog.ids.isEmpty)
        XCTAssertNil(GoalLog.practicedAt(goal))
    }

    // MARK: P8: eigener Schlüssel, Bestehensgrenze ohne Wirkung, Linie aus dem Schlüssel

    func testCustomKeyIgnoresPassMarkAndDrivesThePassLine() throws {
        let name = "rotstift.tests.passline"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        defer { defaults.removePersistentDomain(forName: name) }

        // Ohne eigenen Schlüssel verschiebt die Bestehensgrenze die Note und die Linie.
        XCTAssertTrue(GradingScale.germany.usesPassMark(defaults: defaults))
        XCTAssertNotEqual(GradingScale.germany.grade(percent: 45, passMark: 40, defaults: defaults).value,
                          GradingScale.germany.grade(percent: 45, passMark: 50, defaults: defaults).value)
        XCTAssertEqual(GradingScale.germany.passLine(passMark: 40, defaults: defaults), 40, accuracy: 0.001)

        // Eigener Schlüssel: Grenze ändert die Note nicht, Linie kommt aus dem Schlüssel.
        GradingScale.setCustomLimits([90, 80, 65, 51], for: .austria, defaults: defaults)
        XCTAssertFalse(GradingScale.austria.usesPassMark(defaults: defaults))
        let grades = [40.0, 50, 60].map { GradingScale.austria.grade(percent: 55, passMark: $0, defaults: defaults).value }
        XCTAssertEqual(Set(grades).count, 1, "Bestehensgrenze ändert die Note nicht: \(grades)")
        XCTAssertEqual(grades.first, 4)
        XCTAssertEqual(GradingScale.austria.passLine(passMark: 60, defaults: defaults), 51, accuracy: 0.001)

        // 0 bis 15 Punkte: 5 Punkte (ab 45 %) ist die schwächste bestandene Note.
        XCTAssertFalse(GradingScale.points.usesPassMark(defaults: defaults))
        XCTAssertEqual(GradingScale.points.passLine(defaults: defaults), 45, accuracy: 0.001)
    }
}
