import AVFoundation
import SwiftData
import XCTest
@testable import Wortlaut

/// Tonaufnahmen übernehmen (FM1), Kurzbefehl und Live-Anzeige (FM2), kurzer Einstieg (FM3).
@MainActor
final class FunktionTests: XCTestCase {
    private var root: URL!
    private var store: RescueStore!
    private var container: ModelContainer!
    private var working: URL { root.appendingPathComponent("working") }

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent("funktion-" + UUID().uuidString)
        store = RescueStore(base: root.appendingPathComponent("Rescue"), recordings: root.appendingPathComponent("Recordings"))
        try FileManager.default.createDirectory(at: store.recordings, withIntermediateDirectories: true)
        container = try ModelContainer(for: Conversation.self, Folder.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
        container = nil
        RecordRequest.shared.take()
    }

    /// „Rückgängig“ nach dem Löschen eines Ordners: derselbe Ordner mit seinen Gesprächen; inzwischen woanders Abgelegtes bleibt dort.
    func testDeletedFolderComesBackWithItsConversations() throws {
        let context = container.mainContext
        let folder = Folder(name: "Gesundheit", colorIndex: 1, createdAt: Date(timeIntervalSince1970: 1_000)), other = Folder(name: "Arbeit", colorIndex: 0)
        let first = Conversation(title: "a", segments: []), second = Conversation(title: "b", segments: []), loose = Conversation(title: "c", segments: [])
        for item in [folder, other] { context.insert(item) }
        for item in [first, second, loose] { context.insert(item) }
        first.folder = folder
        second.folder = folder
        try context.save()
        let id = folder.id
        let copy = DeletedFolder(folder)
        context.delete(folder)
        try context.save()
        XCTAssertNil(first.folder)
        second.folder = other
        copy.restore(into: context, conversations: [first, second, loose])
        let back = try XCTUnwrap(context.fetch(FetchDescriptor<Folder>()).first { $0.name == "Gesundheit" })
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.createdAt, Date(timeIntervalSince1970: 1_000))
        XCTAssertEqual(first.folder?.id, id)
        XCTAssertEqual(second.folder?.name, "Arbeit")
        XCTAssertNil(loose.folder)
    }

    private func soundFile(_ name: String = "Neue Aufnahme 7.wav", seconds: Double = 12) throws -> URL {
        let url = root.appendingPathComponent(name)
        let settings: [String: Any] = [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 48_000.0, AVNumberOfChannelsKey: 2,
                                       AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false]
        let file = try AVAudioFile(forWriting: url, settings: settings, commonFormat: .pcmFormatFloat32, interleaved: false)
        for _ in 0..<Int(seconds * 10) { try file.write(from: FakeInput.tone(0.1, sampleRate: 48_000, channels: 2)) }
        return url
    }

    /// Abschrift mit der echten Zerlegung der Datei, aber nachgebauter Erkennung.
    private func transcriber(_ speech: FakeSpeech) -> TranscriptWork.Run {
        { url, code, range, progress in
            try await FileTranscriber.run(url: url, languageCode: code, range: range, speech: speech, finalTimeout: 2, progress: progress)
        }
    }

    private func speaking(_ text: String) -> FakeSpeech {
        let speech = FakeSpeech()
        speech.onEnd = { session in session.say(text, at: 1, kind: .final) }
        return speech
    }

    private func files(in folder: URL) -> [String] { (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? [] }

    // MARK: FM1 – Tonaufnahmen übernehmen

    func testImportedFileBecomesAConversationWithTextTimesAndSound() async throws {
        let source = try soundFile()
        let job = ImportJob(store: store, transcribe: transcriber(speaking("Der Vertrag endet im März")), working: working, freeBytes: { nil })
        let now = Date.now
        let finished = await job.run(source, languageCode: "de-DE", now: now)
        let done = try XCTUnwrap(finished)
        XCTAssertNil(done.note)
        let conversation = Conversation.make(from: done.result.draft, duration: done.result.duration)
        container.mainContext.insert(conversation)
        let settled = await Rescue.settle(done.result.draft, conversation: conversation, store: store, context: container.mainContext)
        XCTAssertTrue(settled)
        XCTAssertEqual(conversation.fullText, "Der Vertrag endet im März")
        XCTAssertEqual(conversation.segments.first?.start ?? 0, 1, accuracy: 0.1, "Die Zeit im Text passt zum Ton")
        XCTAssertEqual(conversation.duration, 12, accuracy: 0.3)
        XCTAssertEqual(RescueStore.readableLength(of: store.audioURL(done.result.draft)) ?? 0, 12, accuracy: 0.3, "Der Ton ist da und lesbar")
        XCTAssertEqual(conversation.countedAt, now)
        XCTAssertTrue(store.pending().isEmpty)
        XCTAssertTrue(files(in: working).isEmpty, "Die Zwischenablage ist leer")
        XCTAssertTrue(FileManager.default.fileExists(atPath: source.path), "Das Original bleibt unberührt")
    }

    /// Abbruch mitten im Abschreiben: kein Ton, kein Zwischenstand, keine Zwischendatei.
    func testCancellingLeavesNothingBehind() async throws {
        let source = try soundFile()
        let started = expectation(description: "Abschrift läuft")
        let job = ImportJob(store: store, transcribe: { _, _, _, _ in
            started.fulfill()
            try await Task.sleep(for: .seconds(30))
            return Rewrite()
        }, working: working, freeBytes: { nil })
        let task = Task { @MainActor in await job.run(source, languageCode: "de-DE") }
        await fulfillment(of: [started], timeout: 20)
        task.cancel()
        let result = await task.value
        XCTAssertNil(result)
        if case .failed = job.phase { XCTFail("Ein Abbruch ist kein Fehler") }
        XCTAssertTrue(files(in: store.recordings).isEmpty)
        XCTAssertTrue(store.pending().isEmpty)
        XCTAssertTrue(files(in: working).isEmpty)
        XCTAssertTrue(FileManager.default.fileExists(atPath: source.path))
    }

    func testBrokenShortOrTooBigFilesAreRefusedWithoutATrace() async throws {
        let broken = root.appendingPathComponent("kaputt.m4a")
        try Data("kein Ton".utf8).write(to: broken)
        let cases: [(URL, Int64?, AudioImport.Failure)] = [
            (broken, nil, .unreadable), (try soundFile("kurz.wav", seconds: 0.4), nil, .short), (try soundFile("voll.wav"), 10_000_000, .space)
        ]
        for (source, free, expected) in cases {
            let job = ImportJob(store: store, transcribe: transcriber(speaking("x")), working: working, freeBytes: { free })
            let result = await job.run(source, languageCode: "de-DE")
            XCTAssertNil(result)
            XCTAssertEqual(job.phase, .failed(expected), source.lastPathComponent)
            XCTAssertTrue(files(in: store.recordings).isEmpty)
            XCTAssertTrue(files(in: working).isEmpty)
        }
    }

    /// Keine Erkennung möglich: Der Ton kommt trotzdem, die Stelle ohne Text steht sichtbar da, und der Name der Datei wird der Titel.
    func testWithoutSpeechTheSoundStaysAndTheGapShows() async throws {
        let speech = FakeSpeech()
        speech.allowed = false
        let job = ImportJob(store: store, transcribe: transcriber(speech), working: working, freeBytes: { nil })
        let finished = await job.run(try soundFile("Elternabend.wav"), languageCode: "de-DE")
        let done = try XCTUnwrap(finished)
        XCTAssertEqual(done.note, ImportJob.note(for: FileTranscriber.Failure.notAllowed))
        let conversation = Conversation.make(from: done.result.draft, duration: done.result.duration)
        XCTAssertEqual(conversation.title, "Elternabend")
        XCTAssertEqual(conversation.gaps.map(\.kind), [.text])
        XCTAssertEqual(conversation.gaps.first?.end ?? 0, 12, accuracy: 0.3)
        XCTAssertNotNil(RescueStore.readableLength(of: store.audioURL(done.result.draft)))
    }

    /// Wird die App genau nach dem Ablegen beendet, holt der nächste Start das ganze Gespräch, ohne eine Lücke zu erfinden.
    func testKilledRightAfterImportIsRescuedWhole() async throws {
        let job = ImportJob(store: store, transcribe: transcriber(speaking("Alles da")), working: working, freeBytes: { nil })
        let finished = await job.run(try soundFile(), languageCode: "de-DE")
        XCTAssertNotNil(finished)
        let report = await Rescue.run(store: store, context: container.mainContext)
        XCTAssertEqual(report, Rescue.Report(rescued: 1, waiting: 0, lost: 0))
        let conversation = try XCTUnwrap(container.mainContext.fetch(FetchDescriptor<Conversation>()).first)
        XCTAssertEqual(conversation.fullText, "Alles da")
        XCTAssertTrue(conversation.gaps.isEmpty)
        XCTAssertNotNil(conversation.importedAt)
    }

    /// Eine Aufnahme von vor drei Wochen, heute übernommen, zählt heute, und nur einmal.
    func testImportCountsLikeAConversationToday() throws {
        let now = Date(timeIntervalSince1970: 1_797_940_800)
        let old = Conversation.make(from: RecordingDraft(id: UUID(), startedAt: now.addingTimeInterval(-21 * 86_400), languageCode: "de-DE", importedAt: now), duration: 5)
        XCTAssertEqual(old.createdAt, now.addingTimeInterval(-21 * 86_400), "In der Liste steht der Tag der Aufnahme")
        let counted = Allowance.counted([old.countedAt], logged: [now])
        XCTAssertEqual(counted.count, 1)
        XCTAssertEqual(Allowance.leftThisWeek(dates: counted, now: now), 2)
        XCTAssertEqual(RecordPath.next(counted: Array(repeating: now, count: 3), hasAccess: false, asksConsent: false, now: now), .plus)
    }

    /// Zwischenstände und Gespräche älterer Fassungen kennen die neuen Angaben nicht.
    func testOldDraftsStillLoad() throws {
        let json = #"{"id":"6B29FC40-CA47-1067-B31D-00DD010662DA","startedAt":0,"languageCode":"de-DE","elapsed":3,"segments":[],"marks":[]}"#
        let draft = try JSONDecoder().decode(RecordingDraft.self, from: Data(json.utf8))
        XCTAssertNil(draft.importedAt)
        XCTAssertEqual(draft.countedAt, draft.startedAt)
        let own = Conversation(title: "T")
        XCTAssertEqual(own.countedAt, own.createdAt)
    }

    func testOnlyCopiesInTheInboxAreDeleted() throws {
        let inbox = root.appendingPathComponent("Inbox")
        try FileManager.default.createDirectory(at: inbox, withIntermediateDirectories: true)
        let copy = inbox.appendingPathComponent("a.m4a"), own = root.appendingPathComponent("b.m4a")
        for url in [copy, own] { try Data("x".utf8).write(to: url) }
        ImportInbox.discard(copy, inbox: inbox)
        ImportInbox.discard(own, inbox: inbox)
        XCTAssertFalse(FileManager.default.fileExists(atPath: copy.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: own.path), "Eine gewählte Datei gehört dem Nutzer")
        // Beim Start geht nur Halbfertiges. Was im Eingang liegt, verschwindet erst nach der Rückfrage, nie still.
        try Data("x".utf8).write(to: copy)
        try FileManager.default.createDirectory(at: working, withIntermediateDirectories: true)
        ImportInbox.clearLeftovers(working: working)
        XCTAssertTrue(FileManager.default.fileExists(atPath: copy.path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: working.path))
    }

    private func resumeDefaults() throws -> UserDefaults {
        let name = "wortlaut.tests.resume"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    /// App während der Übernahme beendet: Der nächste Start (neuer `ImportInbox`) bietet die geteilte und die gewählte Datei wieder an.
    func testInterruptedImportIsOfferedAgain() async throws {
        let folder = root.appendingPathComponent("Inbox"), defaults = try resumeDefaults()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let shared = folder.appendingPathComponent("Memo.wav"), chosen = try soundFile("Auswahl.wav")
        try FileManager.default.copyItem(at: chosen, to: shared)
        let before = ImportInbox(inbox: folder, defaults: defaults)
        before.add(shared)
        before.add(chosen)
        before.add(chosen)
        XCTAssertEqual(before.files.count, 2, "nicht doppelt")
        let running = try XCTUnwrap(before.takeFirst())
        before.findInterrupted(importing: running)
        XCTAssertTrue(before.interrupted.isEmpty, "Was gerade läuft oder ansteht, ist nicht unterbrochen")

        let after = ImportInbox(inbox: folder, defaults: defaults)
        after.findInterrupted()
        XCTAssertEqual(after.interrupted.map(\.lastPathComponent), ["Memo.wav", "Auswahl.wav"])
        XCTAssertTrue(after.files.isEmpty, "Erst fragen, dann beginnen")
        after.resumeInterrupted()
        XCTAssertTrue(after.interrupted.isEmpty)
        while let next = after.takeFirst() {
            let job = ImportJob(store: store, transcribe: transcriber(speaking("Wieder da")), working: working, inbox: after, freeBytes: { nil })
            let done = await job.run(next, languageCode: "de-DE")
            XCTAssertNotNil(done, next.lastPathComponent)
        }
        after.findInterrupted()
        XCTAssertTrue(after.interrupted.isEmpty, "Fertiges kommt nicht wieder")
        XCTAssertFalse(FileManager.default.fileExists(atPath: shared.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: chosen.path), "Das Original bleibt")
    }

    func testDiscardedInterruptedImportDoesNotComeBack() throws {
        let folder = root.appendingPathComponent("Inbox"), defaults = try resumeDefaults()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let shared = folder.appendingPathComponent("a.m4a"), chosen = root.appendingPathComponent("b.m4a")
        for url in [shared, chosen] { try Data("x".utf8).write(to: url) }
        ImportInbox(inbox: folder, defaults: defaults).add(chosen)
        let next = ImportInbox(inbox: folder, defaults: defaults)
        next.findInterrupted()
        XCTAssertEqual(next.interrupted.count, 2)
        // Dieselbe Datei wird gerade noch einmal geteilt: Sie steht dann nur einmal an.
        next.add(shared)
        XCTAssertEqual(next.interrupted.map(\.lastPathComponent), ["b.m4a"])
        next.dropInterrupted()
        next.clear()
        next.findInterrupted()
        XCTAssertTrue(next.interrupted.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: shared.path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: chosen.path))
        XCTAssertTrue(T("import.resume.body", "Memo").contains("Memo"))
    }

    func testDeleteEverythingAlsoEmptiesTheInbox() throws {
        let inbox = root.appendingPathComponent("Inbox"), temporary = root.appendingPathComponent("tmp")
        for folder in [inbox, temporary] { try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true) }
        try Data("x".utf8).write(to: inbox.appendingPathComponent("a.m4a"))
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "wortlaut.tests.inbox"))
        XCTAssertTrue(Removal.deleteEverything(store: store, context: container.mainContext, defaults: defaults, temporary: temporary, inbox: inbox))
        XCTAssertTrue(files(in: inbox).isEmpty)
    }

    func testImplausibleDatesAreIgnored() {
        let now = Date(timeIntervalSince1970: 1_797_940_800)
        XCTAssertNil(AudioImport.plausible(Date(timeIntervalSince1970: -2_082_844_800), now: now), "1904")
        XCTAssertNil(AudioImport.plausible(now.addingTimeInterval(60), now: now))
        XCTAssertEqual(AudioImport.plausible(now.addingTimeInterval(-60), now: now), now.addingTimeInterval(-60))
    }

    /// Während des Übernehmens läuft kein zweiter Auftrag, und die Meldung nennt den wahren Grund.
    func testImportHoldsBackOtherTranscribing() {
        let work = TranscriptWork(transcribe: { _, _, _, _ in Rewrite() })
        work.recorder(isOpen: true, reason: "Übernahme")
        let conversation = Conversation(title: "T", audioFile: UUID().uuidString + ".m4a")
        XCTAssertFalse(work.rewrite(conversation, languageCode: "de-DE", context: container.mainContext))
        work.recorder(isOpen: false)
        work.tell("Text fehlt", for: conversation.id)
        XCTAssertEqual(work.takeMessage(for: conversation.id), "Text fehlt")
    }

    // MARK: FM2 – Kurzbefehl und Live-Anzeige

    /// Der Kurzbefehl startet nichts selbst: Er meldet den Wunsch, und der geht durch dieselbe Prüfung wie der Knopf.
    func testShortcutTakesTheSamePathAsTheButton() async throws {
        _ = try await StartRecordingIntent().perform()
        XCTAssertNotNil(RecordRequest.shared.askedAt)
        XCTAssertTrue(RecordRequest.shared.take())
        XCTAssertFalse(RecordRequest.shared.take(), "Jeder Wunsch gilt nur einmal")

        let now = Date(timeIntervalSince1970: 1_797_940_800)
        let three = [now, now.addingTimeInterval(-60), now.addingTimeInterval(-120)]
        XCTAssertEqual(RecordPath.next(counted: three, hasAccess: false, asksConsent: true, now: now), .plus, "Die Gratis-Grenze gilt auch hier")
        XCTAssertEqual(RecordPath.next(counted: three, hasAccess: true, asksConsent: true, now: now), .consent)
        XCTAssertEqual(RecordPath.next(counted: [], hasAccess: false, asksConsent: true, now: now), .consent)
        XCTAssertEqual(RecordPath.next(counted: [now], hasAccess: false, asksConsent: false, now: now), .record)
    }

    func testOldRequestDoesNotStartARecording() {
        let now = Date.now
        RecordRequest.shared.ask(now: now)
        XCTAssertFalse(RecordRequest.shared.take(now: now.addingTimeInterval(RecordRequest.lifetime + 1)))
        XCTAssertNil(RecordRequest.shared.askedAt)
    }

    func testOnlyTheWidgetLinkCounts() throws {
        XCTAssertTrue(RecordLink.matches(RecordLink.url))
        XCTAssertFalse(RecordLink.matches(try XCTUnwrap(URL(string: "https://example.com/record"))))
        // Nicht angemeldet: Sonst könnte eine Webseite die Aufnahme anstoßen.
        XCTAssertNil(Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes"))
        XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "NSSupportsLiveActivities") as? Bool, true)
    }

    private final class FakeDisplay: RecordingDisplay {
        private(set) var states: [String] = []
        private(set) var elapsed: Double = 0
        func show(_ status: RecordingAttributes.ContentState.Status, elapsed: Double) {
            self.elapsed = elapsed
            if states.last != status.rawValue { states.append(status.rawValue) }
        }
        func end() { if states.last != "end" { states.append("end") } }
    }

    /// Der Sperrbildschirm zeigt, was wirklich geschieht: läuft, Pause, läuft, unterbrochen, Ende.
    func testDisplayFollowsTheRecording() async {
        let input = FakeInput(), display = FakeDisplay()
        let timing = Recorder.Timing(final: 0.2, resumeDelays: [0, 0.05], quietBase: 0.01, quietMax: 0.05, draftEvery: 0.1, tick: 0.05,
                                     silenceOfInput: 600, settle: 0.02)
        let recorder = Recorder(languageCode: "de-DE", input: input, speech: FakeSpeech(), store: store, alerts: FakeAlerts(), display: display,
                                timing: timing, freeBytes: { nil })
        await recorder.start()
        input.play(3)
        let end = Date.now.addingTimeInterval(5)
        while display.elapsed < 2.5, Date.now < end { try? await Task.sleep(for: .milliseconds(20)) }
        XCTAssertEqual(display.elapsed, 3, accuracy: 0.3, "Die Zeit kommt an")
        recorder.pause()
        recorder.resume()
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                                        userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        while recorder.phase != .interrupted, Date.now < end { try? await Task.sleep(for: .milliseconds(20)) }
        await recorder.stop()
        XCTAssertEqual(display.states, ["running", "paused", "running", "interrupted", "end"])
    }

    /// Gemeldet wird nur, was sich sichtbar ändert, aber so oft, dass „Nimmt auf“ nie von selbst abläuft.
    func testDisplayIsOnlyUpdatedWhenNeeded() {
        let start = Date(timeIntervalSince1970: 1_797_940_800)
        let last = (state: RecordingAttributes.ContentState(status: .running, elapsed: 10, clockStart: start.addingTimeInterval(-10)), sent: start)
        XCTAssertTrue(LiveRecording.isWorthSending(.running, elapsed: 0, last: nil, now: start))
        XCTAssertFalse(LiveRecording.isWorthSending(.running, elapsed: 20, last: last, now: start.addingTimeInterval(10)), "Die Uhr zählt allein")
        XCTAssertTrue(LiveRecording.isWorthSending(.running, elapsed: 14, last: last, now: start.addingTimeInterval(10)), "Sechs Sekunden kam kein Ton")
        XCTAssertTrue(LiveRecording.isWorthSending(.paused, elapsed: 20, last: last, now: start.addingTimeInterval(10)))
        XCTAssertTrue(LiveRecording.isWorthSending(.running, elapsed: 80, last: last, now: start.addingTimeInterval(70)))
    }

    /// „Stopp“ auf dem Sperrbildschirm ruft denselben Weg wie der Knopf; ohne laufende Aufnahme geschieht nichts.
    func testStopIntentReachesTheRecording() async throws {
        var stops = 0
        RecordingRemote.stop = { stops += 1 }
        _ = try await StopRecordingIntent().perform()
        XCTAssertEqual(stops, 1)
        RecordingRemote.stop = nil
        _ = try await StopRecordingIntent().perform()
        XCTAssertEqual(stops, 1)
    }

    // MARK: FM3 – kurzer Einstieg

    /// Die Ordner hängen an keiner Antwort mehr und passen in die Gratisfassung.
    func testStarterFoldersAreNeutral() {
        let saved = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(saved, forKey: AppLanguageChoice.storageKey) }
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            XCTAssertEqual(AppRecipe.starterFolders, [T("folder.private"), T("folder.work")])
            XCTAssertEqual(Set(AppRecipe.starterFolders).count, FreePlan.folders)
            XCTAssertFalse(AppRecipe.starterFolders.contains { $0.hasPrefix("folder.") }, code)
        }
        XCTAssertTrue(ConsentNote.asks(isOn: false, conversations: 0, recorded: 0), "Das Einverständnis vor der ersten Aufnahme bleibt")
    }
}
