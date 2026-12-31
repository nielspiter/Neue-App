import SwiftData
import XCTest
@testable import Wortlaut

/// Nachprüfung vom 27.12.2026: Namen, Korrekturen, nachgeholte Lücken, neue Abschriften und Zusammenfassungen dürfen einander nie
/// still überschreiben. Ein offenes Blatt arbeitet mit einer Kopie; gesichert wird immer auf dem jetzigen Stand.
@MainActor
final class EditsTests: XCTestCase {
    private var container: ModelContainer!
    private var savedLanguage: String?
    private var context: ModelContext { container.mainContext }

    override func setUp() async throws {
        savedLanguage = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        UserDefaults.standard.set("de", forKey: AppLanguageChoice.storageKey)
        container = try ModelContainer(for: Conversation.self, Folder.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        UserDefaults.standard.set(savedLanguage, forKey: AppLanguageChoice.storageKey)
        container = nil
    }

    private let gap = Gap(kind: .text, start: 10, end: 60)

    private func saved(_ segments: [Segment], gaps: [Gap] = []) throws -> Conversation {
        let conversation = Conversation(title: "T", duration: 70, audioFile: UUID().uuidString + ".m4a", segments: segments)
        conversation.gaps = gaps
        context.insert(conversation)
        try context.save()
        return conversation
    }

    private func visit() throws -> Conversation {
        try saved([Segment(start: 0, end: 10, text: "Guten Morgen."), Segment(start: 60, end: 70, text: "Bis bald.")], gaps: [gap])
    }

    /// Antwortet auf jeden Auftrag mit diesem Text an dieser Stelle.
    private func work(_ text: String, from start: Double, to end: Double) -> TranscriptWork {
        TranscriptWork(transcribe: { _, _, _, _ in
            try await Task.sleep(for: .milliseconds(20))
            return Rewrite(segments: [Segment(start: start, end: end, text: text)], pieces: [Rewrite.Piece(start: start, end: end, state: .text)])
        })
    }

    // MARK: Spitzenplan (30.12.2026)

    func testDeletedParagraphComesBackToItsPlace() throws {
        let conversation = try visit()
        let all = conversation.segments
        for removed in all {
            XCTAssertTrue(conversation.removeParagraph(removed.id))
            XCTAssertEqual(conversation.segments.count, all.count - 1)
            XCTAssertTrue(conversation.restoreParagraph(removed))
            XCTAssertEqual(conversation.segments, all, "Derselbe Absatz an derselben Stelle, mit Namen und Markierung")
            XCTAssertFalse(conversation.restoreParagraph(removed), "Zwei schnelle Tipps verdoppeln nichts")
        }
    }

    /// Voller Speicher: Der Absatz steht wieder da, sonst käme er nach dem nächsten Start überraschend zurück.
    func testChangeThatCannotBeSavedIsTakenBack() throws {
        let conversation = try visit()
        conversation.summary = "Kurz"
        try context.save()
        let before = conversation.segments
        let first = try XCTUnwrap(before.first)
        func full() throws { throw CocoaError(.fileWriteOutOfSpace) }
        XCTAssertEqual(conversation.change(save: full) { $0.removeParagraph(first.id) }, .notSaved)
        XCTAssertEqual(conversation.change(save: full) { $0.correct(first.id, text: "Gute Nacht.") }, .notSaved)
        XCTAssertEqual(conversation.segments, before)
        XCTAssertNil(conversation.isHandEdited)
        XCTAssertNil(conversation.isSummaryOutdated)
        XCTAssertEqual(conversation.change(save: context.save) { $0.removeParagraph(first.id) }, .saved)
        XCTAssertEqual(conversation.segments.count, before.count - 1)
        XCTAssertEqual(conversation.change(save: context.save) { $0.removeParagraph(first.id) }, .outdated)
    }

    func testOnlyRealChangesAreAskedAbout() {
        XCTAssertFalse(Edits.hasUnsaved("Guten Morgen.", original: "Guten Morgen."))
        XCTAssertFalse(Edits.hasUnsaved("Guten Morgen. \n", original: "Guten Morgen."), "Nur Leerraum: nichts zu verlieren")
        XCTAssertTrue(Edits.hasUnsaved("Guten Abend.", original: "Guten Morgen."))
        XCTAssertTrue(Edits.hasUnsaved("", original: "Guten Morgen."))
    }

    // MARK: N1 – „Wer spricht?“

    func testNamesDoNotEraseARecoveredGap() async throws {
        let conversation = try visit()
        let sheet = conversation.segments
        let work = work("Der Vertrag endet am dritten März.", from: 12, to: 55)
        XCTAssertTrue(work.fill(gap, in: conversation, context: context))
        await work.finished()
        // Jetzt erst vergibt das offene Blatt den Namen, auf seinem alten Stand.
        let named = SpeakerScope.assign("Frau Weber", to: sheet[0].id, scope: .one, in: sheet)
        XCTAssertTrue(conversation.rename(Edits.names(from: sheet, to: named)))
        XCTAssertEqual(conversation.segments.map(\.text), ["Guten Morgen.", "Der Vertrag endet am dritten März.", "Bis bald."])
        XCTAssertEqual(conversation.segments.map(\.speaker), ["Frau Weber", nil, nil])
        XCTAssertEqual(conversation.gaps, [])
        // Das Blatt zeigt den nachgeholten Absatz mit, und „Rückgängig“ nimmt nur den Namen zurück.
        XCTAssertEqual(Edits.refreshed(named, with: conversation.segments)?.count, 3)
        XCTAssertTrue(conversation.rename(Edits.names(from: named, to: sheet)))
        XCTAssertEqual(conversation.segments.count, 3)
        XCTAssertEqual(conversation.segments.compactMap(\.speaker), [])
    }

    func testNamesDoNotBringBackTheOldTranscript() async throws {
        let conversation = try visit()
        let sheet = conversation.segments
        let work = work("Neu geschrieben.", from: 0, to: 70)
        XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: context))
        await work.finished()
        let named = SpeakerScope.assign("Frau Weber", to: sheet[0].id, scope: .one, in: sheet)
        XCTAssertFalse(conversation.rename(Edits.names(from: sheet, to: named)), "Das Blatt muss erfahren, dass es diese Absätze nicht mehr gibt")
        XCTAssertEqual(conversation.fullText, "Neu geschrieben.")
        XCTAssertNil(Edits.refreshed(sheet, with: conversation.segments), "Das Blatt schließt")
    }

    /// Eine Korrektur, die gesichert wurde, während das Blatt offen war, bleibt; ebenso eine Markierung.
    func testNamesTouchNothingElse() throws {
        let conversation = try visit()
        let sheet = conversation.segments
        XCTAssertTrue(conversation.correct(sheet[1].id, text: "Bis Montag."))
        XCTAssertTrue(conversation.toggleMark(sheet[0].id))
        let named = SpeakerScope.assign("Ich", to: sheet.map(\.id), in: sheet)
        XCTAssertTrue(conversation.rename(Edits.names(from: sheet, to: named)))
        XCTAssertEqual(conversation.segments.map(\.text), ["Guten Morgen.", "Bis Montag."])
        XCTAssertEqual(conversation.segments.map(\.marked), [true, false])
        XCTAssertEqual(conversation.segments.map(\.speaker), [Speaker.me, Speaker.me])
    }

    // MARK: K1, K6 – Korrekturen

    func testCorrectionAfterRewritingIsNotLostSilently() async throws {
        let conversation = try visit()
        let open = conversation.segments[0]
        let work = work("Neu geschrieben.", from: 0, to: 70)
        XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: context))
        await work.finished()
        XCTAssertFalse(conversation.correct(open.id, text: "Guten Abend."), "Das Blatt bleibt offen und meldet es")
        XCTAssertFalse(conversation.removeParagraph(open.id))
        XCTAssertFalse(conversation.toggleMark(open.id))
        XCTAssertNotEqual(conversation.isHandEdited, true, "Der Vermerk kommt erst nach Erfolg")
        XCTAssertEqual(conversation.fullText, "Neu geschrieben.")
        XCTAssertEqual(conversation.markTimes, [])
    }

    func testCorrectionAndRecoveredGapBothStay() async throws {
        let conversation = try visit()
        let open = conversation.segments[0]
        let work = work("Dazwischen.", from: 12, to: 55)
        XCTAssertTrue(work.fill(gap, in: conversation, context: context))
        await work.finished()
        XCTAssertTrue(conversation.correct(open.id, text: "Guten Abend."))
        XCTAssertEqual(conversation.segments.map(\.text), ["Guten Abend.", "Dazwischen.", "Bis bald."])
        XCTAssertEqual(conversation.isHandEdited, true)
    }

    func testCorrectionDuringRewritingIsMentioned() async throws {
        let conversation = try visit()
        let open = conversation.segments[0]
        let work = work("Neu geschrieben.", from: 0, to: 70)
        XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: context))
        XCTAssertTrue(conversation.correct(open.id, text: "Guten Abend."))
        await work.finished()
        XCTAssertEqual(work.takeMessage(for: conversation.id), T("transcript.redo.edited"))
        XCTAssertEqual(conversation.previousVersions.first?.segments.first?.text, "Guten Abend.")
        XCTAssertEqual(conversation.previousVersions.first?.isHandEdited, true)
        XCTAssertTrue(T("transcript.redo.edited").contains(T("transcript.previous")), "Der Weg dorthin heißt wie im Menü")
    }

    /// Bleibt beim Neuschreiben ein Absatz stehen, kann es der korrigierte sein: Der Vermerk bleibt, sonst verdrängt ihn später eine neue Fassung.
    func testKeptCorrectionKeepsItsNote() async throws {
        let conversation = try visit()
        XCTAssertTrue(conversation.correct(conversation.segments[1].id, text: "Bis Montag."))
        let work = TranscriptWork(transcribe: { _, _, _, _ in
            Rewrite(segments: [Segment(start: 0, end: 10, text: "Neu.")],
                    pieces: [Rewrite.Piece(start: 0, end: 50, state: .text), Rewrite.Piece(start: 50, end: 70, state: .failed)])
        })
        XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: context))
        await work.finished()
        XCTAssertEqual(conversation.segments.map(\.text), ["Neu.", "Bis Montag."])
        XCTAssertEqual(conversation.isHandEdited, true)
    }

    /// Die Korrektur bleibt zurückholbar, auch nach vielen neuen Fassungen, in denen nur ein anderer Absatz stehen blieb.
    func testCorrectionSurvivesManyRewrites() async throws {
        let conversation = try visit()
        XCTAssertTrue(conversation.correct(conversation.segments[0].id, text: "Guten Abend."))
        for round in 1...4 {
            let work = TranscriptWork(transcribe: { _, _, _, _ in
                Rewrite(segments: [Segment(start: 0, end: 10, text: "Neu \(round).")],
                        pieces: [Rewrite.Piece(start: 0, end: 50, state: .text), Rewrite.Piece(start: 50, end: 70, state: .silent)])
            })
            XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: context))
            await work.finished()
            XCTAssertEqual(conversation.segments.map(\.text), ["Neu \(round).", "Bis bald."])
            XCTAssertNotEqual(conversation.isHandEdited, true, "Der korrigierte Absatz ist ersetzt")
        }
        XCTAssertTrue(conversation.previousVersions.contains { $0.isHandEdited == true && $0.segments.first?.text == "Guten Abend." })
    }

    // MARK: K2 – Zusammenfassung

    /// Beginnt eine Aufnahme, hält das Zusammenfassen an und fängt danach von vorn an.
    func testRecordingPausesTheSummary() async throws {
        let conversation = try visit()
        let work = summaryWork("• Eisen niedrig")
        XCTAssertTrue(work.start(conversation, context: context))
        work.recorder(isOpen: true)
        XCTAssertNil(work.job)
        XCTAssertFalse(work.start(conversation, context: context), "Nicht während der Aufnahme")
        await work.finished()
        XCTAssertNil(conversation.summary)
        work.recorder(isOpen: false)
        XCTAssertEqual(work.job?.id, conversation.id)
        await work.finished()
        XCTAssertEqual(conversation.summary, "• Eisen niedrig")
        XCTAssertNil(work.job)
        // Währenddessen gelöscht: nicht wieder anfangen.
        XCTAssertTrue(work.start(conversation, context: context))
        work.recorder(isOpen: true)
        work.forget(conversation.id)
        work.recorder(isOpen: false)
        XCTAssertNil(work.job)
        await work.finished()
    }

    /// Antwortet das Modell nicht, gibt es eine Meldung, und das nächste Gespräch ist nicht blockiert.
    func testHangingModelDoesNotBlock() async throws {
        let conversation = try visit()
        let work = SummaryWork(ask: { _, _ in
            await withCheckedContinuation { done in DispatchQueue.global().asyncAfter(deadline: .now() + 1) { done.resume() } }
            return "• Zu spät"
        }, limit: 0.1)
        XCTAssertTrue(work.start(conversation, context: context))
        let end = Date.now.addingTimeInterval(0.9)
        while work.job != nil, Date.now < end { try await Task.sleep(for: .milliseconds(10)) }
        XCTAssertNil(work.job)
        XCTAssertEqual(work.takeMessage(for: conversation.id), T("summary.error.failed"))
        await work.finished()
        XCTAssertNil(conversation.summary, "Eine verspätete Antwort zählt nicht")
    }

    private func summaryWork(_ answer: String) -> SummaryWork {
        SummaryWork(ask: { _, _ in
            // Wie das Modell: Es hört auf einen Abbruch nicht sofort.
            await withCheckedContinuation { done in DispatchQueue.global().asyncAfter(deadline: .now() + 0.2) { done.resume() } }
            return answer
        })
    }

    func testSummaryIsSavedWithoutTheView() async throws {
        let conversation = try visit()
        conversation.doneTasks = ["Termin machen", "Alte Aufgabe"]
        let work = summaryWork("• Eisen niedrig\nTODO: Termin machen\nTODO: Anrufen")
        XCTAssertTrue(work.start(conversation, context: context))
        XCTAssertEqual(work.job?.id, conversation.id)
        XCTAssertFalse(work.start(conversation, context: context), "Nur ein Auftrag zur gleichen Zeit")
        await work.finished()
        XCTAssertNil(work.job)
        XCTAssertEqual(SummaryLine.parse(conversation.summary ?? "").map(\.isTask), [false, true, true])
        XCTAssertEqual(conversation.doneTasks, ["Termin machen"], "Abgehakt bleibt, was wieder dasteht")
        XCTAssertNotEqual(conversation.isSummaryOutdated, true)
        XCTAssertNil(work.takeMessage(for: conversation.id))
    }

    func testSummaryIgnoresADeletedConversation() async throws {
        let conversation = try visit()
        let id = conversation.id
        let work = summaryWork("• Eisen niedrig")
        XCTAssertTrue(work.start(conversation, context: context))
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("edits-" + UUID().uuidString)
        let store = RescueStore(base: root.appendingPathComponent("Rescue"), recordings: root.appendingPathComponent("Recordings"))
        XCTAssertTrue(Removal.delete([conversation], store: store, context: context, shared: root))
        await work.finished()
        XCTAssertNil(work.takeMessage(for: id))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Conversation>()), 0)
    }

    func testCancelledSummaryIsNotSaved() async throws {
        let conversation = try visit()
        let work = summaryWork("• Eisen niedrig")
        XCTAssertTrue(work.start(conversation, context: context))
        work.forget(conversation.id)
        await work.finished()
        XCTAssertNil(conversation.summary)
        XCTAssertNil(work.takeMessage(for: conversation.id))
    }

    func testTextChangedDuringTheSummaryMakesItOutdated() async throws {
        let conversation = try visit()
        let work = summaryWork("• Eisen niedrig")
        XCTAssertTrue(work.start(conversation, context: context))
        XCTAssertTrue(conversation.correct(conversation.segments[0].id, text: "Guten Abend."))
        await work.finished()
        XCTAssertEqual(conversation.summary, "• Eisen niedrig")
        XCTAssertEqual(conversation.isSummaryOutdated, true)
        XCTAssertEqual(conversation.segments[0].text, "Guten Abend.")
    }

    func testDeclinedSummaryLeavesAMessage() async throws {
        let conversation = try visit()
        let work = SummaryWork(ask: { _, _ in throw OnDeviceSummary.Failure.declined })
        XCTAssertTrue(work.start(conversation, context: context))
        await work.finished()
        XCTAssertNil(conversation.summary)
        XCTAssertEqual(work.takeMessage(for: conversation.id), T("summary.error.declined"))
    }
}

/// Die Schranken der Gratisfassung und die Frage nach dem Einverständnis, als Regeln ohne Oberfläche.
final class FreePlanTests: XCTestCase {
    func testTextAndSoundAreAlwaysFree() {
        for format in ExportFormat.allCases {
            XCTAssertTrue(FreePlan.allows(format, hasAccess: true), format.rawValue)
            XCTAssertEqual(FreePlan.allows(format, hasAccess: false), format == .txt || format == .audio, format.rawValue)
        }
    }

    func testFoldersAndSummary() {
        XCTAssertEqual((0...3).map { FreePlan.allowsFolder(existing: $0, hasAccess: false) }, [true, true, false, false])
        XCTAssertTrue(FreePlan.allowsFolder(existing: 40, hasAccess: true))
        XCTAssertFalse(FreePlan.allowsSummary(hasAccess: false))
        XCTAssertTrue(FreePlan.allowsSummary(hasAccess: true))
        XCTAssertEqual(FoldersView.freeFolders, FreePlan.folders, "Die Bezahlseite nennt dieselbe Zahl")
    }

    /// Abschalten lässt sich die Frage, aber vor der allerersten Aufnahme kommt sie immer. Löschen macht keine erste daraus.
    func testConsentIsAskedBeforeTheFirstRecording() {
        XCTAssertTrue(ConsentNote.asks(isOn: true, conversations: 9, recorded: 9))
        XCTAssertTrue(ConsentNote.asks(isOn: false, conversations: 0, recorded: 0))
        XCTAssertFalse(ConsentNote.asks(isOn: false, conversations: 1, recorded: 0))
        XCTAssertFalse(ConsentNote.asks(isOn: false, conversations: 0, recorded: 1))
    }
}
