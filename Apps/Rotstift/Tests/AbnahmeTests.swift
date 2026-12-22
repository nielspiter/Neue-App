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

    // MARK: P4b: Umzug eines alten Speichers (ohne pagesData, asksUsed, lastQuestion, ohne Zeichen-Positionen)

    @MainActor
    func testStoreFromBeforePagesOpensWithCurrentModel() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("rotstift-alt-\(UUID().uuidString).store")
        defer {
            for suffix in ["", "-shm", "-wal"] { try? FileManager.default.removeItem(atPath: url.path + suffix) }
        }
        // Gespeicherte Auswertung wie früher: ohne `mark` an den Aufgaben.
        let demoURL = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        var json = try XCTUnwrap(try JSONSerialization.jsonObject(with: Data(contentsOf: demoURL)) as? [String: Any])
        let tasks = try XCTUnwrap(json["tasks"] as? [[String: Any]])
        json["tasks"] = tasks.map { task -> [String: Any] in
            var old = task
            old.removeValue(forKey: "mark")
            return old
        }
        let analysisData = try JSONSerialization.data(withJSONObject: json)
        let id = UUID()
        do {
            let old = try ModelContainer(for: Schema([AlterSpeicher.Correction.self]),
                                         configurations: ModelConfiguration(url: url, cloudKitDatabase: .none))
            let work = AlterSpeicher.Correction(id: id, analysisData: analysisData, photo: Data([7, 7]))
            old.mainContext.insert(work)
            try old.mainContext.save()
        }
        let current = try ModelContainer(for: Correction.self,
                                         configurations: ModelConfiguration(url: url, cloudKitDatabase: .none))
        let loaded = try XCTUnwrap(try current.mainContext.fetch(FetchDescriptor<Correction>()).first { $0.id == id })
        let analysis = try XCTUnwrap(loaded.analysis, "Alte Arbeit bleibt lesbar")
        XCTAssertEqual(analysis.tasks.count, 6)
        XCTAssertTrue(analysis.tasks.allSatisfy { $0.mark == nil }, "Ohne Position keine Zeichen auf dem Foto")
        XCTAssertTrue(PhotoMark.from(analysis.tasks, pageCount: 1).isEmpty)
        XCTAssertTrue(loaded.pages.isEmpty)
        XCTAssertFalse(loaded.hasStoredPages, "Blatt ansehen sagt ehrlich: nur die Vorschau")
        XCTAssertEqual(loaded.sheetPages, [Data([7, 7])])
        XCTAssertEqual(loaded.asksUsed, 0)
        XCTAssertEqual(loaded.lastQuestion, "")
    }

    // MARK: Ehrliche Texte und Einzahl (Prüfrunde 22.12., Lauf 4)

    private func strings(_ language: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String], language)
    }

    func testSingularKeysAndHonestCloseAndAskTexts() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let table = try strings(language)
            for key in ["ask.left.one", "result.practice.title.one", "text.count.one"] {
                let text = try XCTUnwrap(table[key], "\(language): \(key) fehlt")
                XCTAssertTrue(text.contains("1"), "\(language): \(key)")
                XCTAssertFalse(text.contains("%"), "\(language): \(key) ohne Platzhalter")
            }
            XCTAssertNotNil(table["ask.none.unsaved"], language)
            XCTAssertNotEqual(table["ask.none.unsaved"], table["ask.none"], language)
        }
        let de = try strings("de")
        let en = try strings("en")
        XCTAssertFalse(de["close.body"]?.contains("gezählt") ?? true, "keine Zähler-Aussage beim Schließen")
        XCTAssertFalse(en["close.body"]?.contains("counted") ?? true)
        XCTAssertFalse(de["ask.none.unsaved"]?.contains("gespeichert") ?? true, "vor dem Speichern keine Zusage „bleibt gespeichert“")
        XCTAssertFalse(en["ask.none.unsaved"]?.contains("saved") ?? true)
        XCTAssertEqual(en["text.count.one"], "1 mistake")
    }

    // MARK: Risiko: Speichern → in der Mappe löschen → erneut Speichern im selben Ergebnis

    @MainActor
    func testSaveDeleteSaveGivesExactlyOneCorrectionWithoutCrash() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let draft = ResultDraft()
        let capture = UUID()
        let base = try rechnen()
        draft.begin(captureID: capture, analysis: base)
        let first = draft.save(base, pages: [Data([1])], thumbnail: nil, learner: .hare, asksUsed: 0, question: nil, in: context)
        XCTAssertTrue(first.isNew)
        XCTAssertNotNil(draft.savedCorrection)

        // In der Nachbereitung (Mappe) gelöscht, wie FollowUp.delete es tut: löschen und sichern.
        FollowUp.delete([first.correction], in: context) { _ in }
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Correction>()), 0)
        XCTAssertNil(draft.savedCorrection, "gelöschte Arbeit gilt nicht mehr als gespeichert")

        // Im selben Ergebnis noch einmal speichern: neu angelegt, genau eine Arbeit, kein Absturz.
        let again = draft.save(base, pages: [Data([1])], thumbnail: nil, learner: .hare, asksUsed: 1, question: "Noch mal?", in: context)
        XCTAssertTrue(again.isNew)
        let all = try context.fetch(FetchDescriptor<Correction>())
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.asksUsed, 1)
        XCTAssertEqual(all.first?.lastQuestion, "Noch mal?")
        XCTAssertNotNil(draft.savedCorrection)

        // Und ein drittes Mal: dieselbe Arbeit, keine zweite.
        let third = draft.save(base, pages: [], thumbnail: nil, learner: .hare, asksUsed: 2, question: nil, in: context)
        XCTAssertFalse(third.isNew)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Correction>()), 1)

        // Gelöscht ohne Sichern (noch ungesichert in der Mappe): ebenfalls genau eine neue Arbeit.
        context.delete(third.correction)
        XCTAssertNil(draft.savedCorrection)
        let fourth = draft.save(base, pages: [], thumbnail: nil, learner: .hare, asksUsed: 2, question: nil, in: context)
        XCTAssertTrue(fourth.isNew)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Correction>()), 1)
    }

    // MARK: D1: Korrekturzeichen auf dem Foto

    func testMarksFollowTheSheetAndTheDecisions() throws {
        var analysis = try rechnen()
        let marks = PhotoMark.from(analysis.tasks, pageCount: 1)
        XCTAssertEqual(marks.count, 6)
        XCTAssertEqual(marks.first { analysis.tasks[$0.task].number == "a" }?.kind, .cross)
        XCTAssertEqual(marks.first { analysis.tasks[$0.task].number == "e" }?.kind, .question)
        XCTAssertEqual(marks.filter { $0.kind == .check }.count, 4)
        XCTAssertEqual(marks.map(\.order), Array(0..<6))
        // Entschieden: aus „?“ wird Haken; nicht gewertet: kein Zeichen; Seite fehlt: kein Zeichen.
        let e = try XCTUnwrap(analysis.tasks.firstIndex { $0.number == "e" })
        analysis.tasks[e].decide(correct: true)
        XCTAssertEqual(PhotoMark.from(analysis.tasks, pageCount: 1).first { $0.task == e }?.kind, .check)
        analysis.tasks[e].exclude()
        XCTAssertNil(PhotoMark.from(analysis.tasks, pageCount: 1).first { $0.task == e })
        XCTAssertTrue(PhotoMark.from(analysis.tasks, pageCount: 0).isEmpty)
    }

    // MARK: D7: Zeichen in eigener Spalte rechts neben den Antworten, nie auf einer Antwort, nie aufeinander

    /// Eine Antwort als waagerechte Strecke in der Ansicht (Bild füllend, oben bündig, waagerecht mittig).
    private struct AnswerSpan {
        let from: CGFloat
        let to: CGFloat
        let y: CGFloat
    }

    private func spans(_ marks: [PhotoMark], imageSize: CGSize, view: CGSize) -> [AnswerSpan] {
        let scale = max(view.width / imageSize.width, view.height / imageSize.height)
        let shownWidth = imageSize.width * scale
        let shownHeight = imageSize.height * scale
        let left = (view.width - shownWidth) / 2
        return marks.map {
            AnswerSpan(from: left + CGFloat($0.x) * shownWidth, to: left + CGFloat($0.xEnd) * shownWidth, y: CGFloat($0.y) * shownHeight)
        }
    }

    /// Prüft die drei Regeln: alle Zeichen da und im Bild, kein Zeichenrahmen schneidet eine Antwort-Strecke
    /// (nur wenn `answersFree`), alle Paare mindestens `minGap` senkrecht auseinander.
    private func assertLayout(_ marks: [PhotoMark], imageSize: CGSize, view: CGSize, answersFree: Bool = true,
                              file: StaticString = #filePath, line: UInt = #line) {
        let placed = PhotoMarkLayout.positions(marks, imageSize: imageSize, view: view)
        XCTAssertEqual(placed.count, marks.count, "kein Zeichen fällt weg", file: file, line: line)
        XCTAssertEqual(Set(placed.map { $0.mark.task }), Set(marks.map { $0.task }), file: file, line: line)
        let half = PhotoMarkLayout.size / 2
        for item in placed {
            XCTAssertGreaterThanOrEqual(item.point.x - half, -0.001, "nie über den linken Rand", file: file, line: line)
            XCTAssertLessThanOrEqual(item.point.x + half, view.width + 0.001, "nie über den rechten Rand", file: file, line: line)
            XCTAssertGreaterThanOrEqual(item.point.y - half, -0.001, "nie über den oberen Rand", file: file, line: line)
            XCTAssertLessThanOrEqual(item.point.y + half, view.height + 0.001, "nie unter den sichtbaren Ausschnitt", file: file, line: line)
            if answersFree {
                let frame = CGRect(x: item.point.x - half, y: item.point.y - half, width: PhotoMarkLayout.size, height: PhotoMarkLayout.size)
                for span in spans(marks, imageSize: imageSize, view: view) {
                    let crosses = span.y >= frame.minY && span.y <= frame.maxY && span.to >= frame.minX && span.from <= frame.maxX
                    XCTAssertFalse(crosses, "Zeichen \(item.mark.task) liegt auf einer Antwort", file: file, line: line)
                }
            }
        }
        for (i, a) in placed.enumerated() {
            for b in placed[(i + 1)...] {
                XCTAssertGreaterThanOrEqual(abs(a.point.y - b.point.y), PhotoMarkLayout.minGap - 0.001,
                                            "Zeichen \(a.mark.task) und \(b.mark.task) zu nah", file: file, line: line)
            }
        }
    }

    func testPhotoMarksSitInAMarginColumnAndNeverTouch() throws {
        let view = CGSize(width: 350, height: 300)
        let image = CGSize(width: 1000, height: 1400)   // gezeigt 350 × 490, oben bündig
        // Antworten als Strecken; zwei Paare fast auf gleicher Höhe (wie b/d und d/e auf dem Bild 4-ergebnis),
        // eine Antwort unterhalb des sichtbaren Ausschnitts (y 0,9 → 441 pt bei 300 pt Höhe).
        let spots: [(Double, Double, Double)] = [(0.20, 0.60, 0.20), (0.25, 0.55, 0.21), (0.10, 0.40, 0.40), (0.30, 0.62, 0.41), (0.2, 0.5, 0.9)]
        let marks = spots.enumerated().map { index, spot in
            PhotoMark(task: index, page: 0, x: spot.0, xEnd: spot.1, y: spot.2, kind: .check, order: index)
        }
        assertLayout(marks, imageSize: image, view: view)
        // Spalte rechts neben dem rechten Rand der breitesten Antwort (0,62 · 350 pt), alle in derselben Spalte.
        let placed = PhotoMarkLayout.positions(marks, imageSize: image, view: view)
        for item in placed {
            XCTAssertGreaterThan(item.point.x - PhotoMarkLayout.size / 2, 0.62 * view.width, "rechts neben den Antworten")
        }
        XCTAssertEqual(Set(placed.map { $0.point.x }).count, 1, "eine Spalte")
        XCTAssertTrue(placed.contains { $0.mark.task == 4 }, "Zeichen unterhalb des Ausschnitts wird hineingeklemmt, nicht verworfen")

        // Echte Demo-Arbeit mit x_end: dieselben Regeln, Bild wie in der App (960 × 1280).
        let demo = PhotoMark.from(try rechnen().tasks, pageCount: 1)
        XCTAssertEqual(demo.count, 6)
        XCTAssertTrue(demo.allSatisfy { $0.xEnd > $0.x }, "Demo-Arbeit hat x_end")
        assertLayout(demo, imageSize: CGSize(width: 960, height: 1280), view: CGSize(width: 350, height: 300))
        assertLayout(demo, imageSize: image, view: CGSize(width: 350, height: 700))
        XCTAssertTrue(PhotoMarkLayout.positions([], imageSize: image, view: view).isEmpty)
    }

    func testPhotoMarksWithoutRoomStayAtTheOuterEdgeAndAreNeverDropped() {
        let view = CGSize(width: 350, height: 300)
        let image = CGSize(width: 1000, height: 1400)
        // Antwort reicht fast bis an den Rand: Spalte am äußeren rechten Rand, nie nach innen auf den Text.
        let wide = [
            PhotoMark(task: 0, page: 0, x: 0.2, xEnd: 0.4, y: 0.1, kind: .check, order: 0),
            PhotoMark(task: 1, page: 0, x: 0.5, xEnd: 0.99, y: 0.2, kind: .cross, order: 1),
        ]
        let edge = view.width - PhotoMarkLayout.size / 2 - PhotoMarkLayout.edge
        let placed = PhotoMarkLayout.positions(wide, imageSize: image, view: view)
        XCTAssertEqual(placed.count, 2)
        for item in placed {
            XCTAssertEqual(item.point.x, edge, accuracy: 0.001, "am äußeren Rand geklemmt")
        }
        assertLayout(wide, imageSize: image, view: view, answersFree: false)
        // Viele Zeichen dicht untereinander und weit unten: alle da, alle im Ausschnitt, alle mit Abstand.
        let many = (0..<12).map { index in
            PhotoMark(task: index, page: 0, x: 0.2, xEnd: 0.45, y: 0.5 + Double(index) * 0.01, kind: .check, order: index)
        }
        assertLayout(many, imageSize: image, view: view)
        // Mehr Zeichen, als mit vollem Abstand in den Ausschnitt passen: keins fällt weg, alle im Bild.
        let tooMany = (0..<30).map { index in
            PhotoMark(task: index, page: 0, x: 0.2, xEnd: 0.45, y: Double(index) / 30, kind: .check, order: index)
        }
        let crowded = PhotoMarkLayout.positions(tooMany, imageSize: image, view: view)
        XCTAssertEqual(crowded.count, 30)
        XCTAssertTrue(crowded.allSatisfy { $0.point.y >= PhotoMarkLayout.size / 2 - 0.001 && $0.point.y <= view.height - PhotoMarkLayout.size / 2 + 0.001 })
    }

    func testMarkRightEdgeIsReadTolerantly() throws {
        func decode(_ json: String) throws -> TaskMark? {
            try JSONDecoder().decode(TaskResult.self, from: Data(json.utf8)).mark
        }
        let full = try XCTUnwrap(try decode(#"{"number": "1", "question": "q", "mark": {"page": 1, "x": 0.2, "x_end": 0.6, "y": 0.3}}"#))
        XCTAssertEqual(full.xEnd, 0.6, accuracy: 0.0001)
        // Fehlt, kein Zahlwert, außerhalb 0…1 oder links von x: gleich x, die Marke bleibt gültig.
        for broken in [#""#, #", "x_end": "0.6""#, #", "x_end": 1.4"#, #", "x_end": 0.1"#, #", "x_end": null"#] {
            let mark = try XCTUnwrap(try decode(#"{"number": "1", "question": "q", "mark": {"page": 1, "x": 0.2, "y": 0.3"# + broken + "}}"), broken)
            XCTAssertEqual(mark.xEnd, 0.2, accuracy: 0.0001, broken)
        }
        // Gespeichert und wieder gelesen: x_end bleibt.
        let again = try JSONDecoder().decode(TaskMark.self, from: JSONEncoder().encode(full))
        XCTAssertEqual(again, full)
        XCTAssertEqual(PhotoMark(task: 0, page: 0, x: 0.3, y: 0.2, kind: .check, order: 0).xEnd, 0.3, accuracy: 0.0001)
    }

    // MARK: Leseprüfung zeigt die Seite der offenen Aufgabe; Blatt-Höhe je Seite

    @MainActor
    func testOpenCheckPreviewShowsThePageOfTheOpenTask() throws {
        var task = try XCTUnwrap(try rechnen().tasks.first)
        task.mark = TaskMark(page: 3, x: 0.2, y: 0.4)
        XCTAssertEqual(OpenCheckCard.previewIndex(for: task, pageCount: 4), 2)
        XCTAssertEqual(OpenCheckCard.previewIndex(for: task, pageCount: 2), 0, "Seite fehlt: erste Seite")
        task.mark = nil
        XCTAssertEqual(OpenCheckCard.previewIndex(for: task, pageCount: 4), 0, "ohne Position: erste Seite")
        task.mark = TaskMark(page: 0, x: 0.2, y: 0.4)
        XCTAssertEqual(OpenCheckCard.previewIndex(for: task, pageCount: 4), 0, "ungültige Position: erste Seite")
    }

    @MainActor
    func testStripHeightFollowsTheShownPage() {
        // Seite 1 hoch (Zeichen weit unten), Seite 2 quer (Zeichen oben): jede Seite bekommt ihre eigene Höhe.
        let sizes = [CGSize(width: 1000, height: 1400), CGSize(width: 1400, height: 1000)]
        let marks = [
            PhotoMark(task: 0, page: 0, x: 0.2, xEnd: 0.4, y: 0.5, kind: .check, order: 0),
            PhotoMark(task: 1, page: 1, x: 0.2, xEnd: 0.4, y: 0.1, kind: .cross, order: 1),
        ]
        let first = SheetPhotoStrip.pageHeight(forPage: 0, images: sizes, marks: marks, width: 350, height: 300, minHeight: 120)
        let second = SheetPhotoStrip.pageHeight(forPage: 1, images: sizes, marks: marks, width: 350, height: 300, minHeight: 120)
        // Seite 1: 0,5 · 490 pt = 245 pt, darunter Platz für das Zeichen → 279 pt.
        XCTAssertEqual(first, 0.5 * 490 + PhotoMarkLayout.size + 16, accuracy: 0.5)
        // Seite 2: Zeichen bei 0,1 · 250 pt = 25 pt → Mindesthöhe 120 pt, nicht die Höhe von Seite 1.
        XCTAssertEqual(second, 120, accuracy: 0.001)
        // Ohne Zeichen auf der Seite: Mindesthöhe; ohne minHeight: feste Höhe; Seite fehlt: Mindesthöhe.
        XCTAssertEqual(SheetPhotoStrip.pageHeight(forPage: 1, images: sizes, marks: [marks[0]], width: 350, height: 300, minHeight: 120), 120, accuracy: 0.001)
        XCTAssertEqual(SheetPhotoStrip.pageHeight(forPage: 0, images: sizes, marks: marks, width: 350, height: 300, minHeight: nil), 300, accuracy: 0.001)
        XCTAssertEqual(SheetPhotoStrip.pageHeight(forPage: 5, images: sizes, marks: marks, width: 350, height: 300, minHeight: 120), 120, accuracy: 0.001)
    }

    func testInvalidMarkIsIgnored() throws {
        let json = #"{"number": "1", "question": "q", "mark": {"page": 0, "x": 0, "y": 0}}"#
        XCTAssertNil(try JSONDecoder().decode(TaskResult.self, from: Data(json.utf8)).mark)
        let outside = #"{"number": "1", "question": "q", "mark": {"page": 1, "x": 1.4, "y": 0.2}}"#
        XCTAssertNil(try JSONDecoder().decode(TaskResult.self, from: Data(outside.utf8)).mark)
        let broken = #"{"number": "1", "question": "q", "mark": "oben"}"#
        XCTAssertNil(try JSONDecoder().decode(TaskResult.self, from: Data(broken.utf8)).mark)
        let good = #"{"number": "1", "question": "q", "mark": {"page": 2, "x": 0.5, "y": 0.25}}"#
        XCTAssertEqual(try JSONDecoder().decode(TaskResult.self, from: Data(good.utf8)).mark, TaskMark(page: 2, x: 0.5, y: 0.25))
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

    /// P6b: über die austauschbare Hülle des Mitteilungs-Centers – genau die Kennung der gelöschten Arbeit geht an
    /// `removePendingNotificationRequests`, die der behaltenen nicht.
    @MainActor
    func testDeletingSendsExactlyTheDeletedIDsToTheNotificationCenter() throws {
        let container = try memoryContainer()
        let context = container.mainContext
        let keep = Correction(analysis: try rechnen(), photo: nil, learner: .hare)
        let gone = Correction(analysis: try rechnen(), photo: nil, learner: .hare)
        let alsoGone = Correction(analysis: try rechnen(), photo: nil, learner: .cat)
        [keep, gone, alsoGone].forEach(context.insert)
        try context.save()
        let center = FakeReminderCenter()
        FollowUp.delete([gone, alsoGone], in: context, center: center)
        XCTAssertEqual(center.removed, [[FollowUp.repeatReminderID(for: gone), FollowUp.repeatReminderID(for: alsoGone)]])
        XCTAssertFalse(center.removed.joined().contains(FollowUp.repeatReminderID(for: keep)))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Correction>()), 1)
    }

    /// P6b: „Alle Daten löschen“ – der asynchrone Teil fragt das Center und bestellt nur Margino-Wiederholungen ab.
    @MainActor
    func testDeleteAllRemovesEveryPendingRepeatReminderFromTheCenter() async {
        let center = FakeReminderCenter()
        center.pending = ["rotstift.repeat.A", "core.trial", "rotstift.repeat.B", "hare|math|ie"]
        let ids = await FollowUp.cancelPendingRepeatReminders(in: center)
        XCTAssertEqual(ids, ["rotstift.repeat.A", "rotstift.repeat.B"])
        XCTAssertEqual(center.removed, [["rotstift.repeat.A", "rotstift.repeat.B"]])

        let empty = FakeReminderCenter()
        empty.pending = ["core.trial"]
        let none = await FollowUp.cancelPendingRepeatReminders(in: empty)
        XCTAssertTrue(none.isEmpty)
        XCTAssertTrue(empty.removed.isEmpty, "nichts abbestellen, wenn nichts von Margino geplant ist")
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

/// Datenmodell der Arbeit, wie es vor Rotstift-P4 gespeichert wurde (ohne `pagesData`, `asksUsed`, `lastQuestion`).
/// Nur für den Umzugstest: Gleicher Name wie heute, damit der Speicher dieselbe Tabelle hat.
enum AlterSpeicher {
    @Model
    final class Correction {
        var id: UUID = UUID()
        var createdAt: Date = Date()
        var subjectRaw: String = "other"
        var topic: String = ""
        var learnerRaw: String = "hare"
        var analysisData: Data?
        @Attribute(.externalStorage) var photo: Data?
        var pointsAwarded: Double = 0
        var pointsMax: Double = 0
        var openTasks: Int = 0
        var excludedTasks: Int = 0
        var practiceDoneRaw: String = ""
        var discussedAt: Date?
        var understoodAt: Date?
        var repeatedAt: Date?

        init(id: UUID, analysisData: Data, photo: Data) {
            self.id = id
            self.subjectRaw = "math"
            self.topic = "Rechnen"
            self.analysisData = analysisData
            self.photo = photo
            self.pointsAwarded = 4
            self.pointsMax = 5
            self.openTasks = 1
        }
    }
}

/// Attrappe des Mitteilungs-Centers (Rotstift-P6b): schreibt mit, was abbestellt wird.
private final class FakeReminderCenter: RepeatReminderCenter {
    var pending: [String] = []
    var removed: [[String]] = []

    func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        removed.append(identifiers)
    }

    func pendingReminderIDs() async -> [String] { pending }
}
