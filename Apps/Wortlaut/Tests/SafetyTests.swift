import AVFoundation
import SwiftData
import XCTest
@testable import Wortlaut

/// Grundregel: Ton und Text werden nie gelöscht oder ersetzt, bevor das Neue nachweislich lesbar gespeichert ist, und jede
/// Lücke steht sichtbar in der Abschrift.
@MainActor
final class SafetyTests: XCTestCase {
    private var input: FakeInput!
    private var speech: FakeSpeech!
    private var alerts: FakeAlerts!
    private var store: RescueStore!
    private var root: URL!
    private var container: ModelContainer!
    private let clock = Clock()

    private final class Clock { var now = Date(timeIntervalSince1970: 1_800_000_000) }

    override func setUp() async throws {
        input = FakeInput()
        speech = FakeSpeech()
        alerts = FakeAlerts()
        root = FileManager.default.temporaryDirectory.appendingPathComponent("safe-" + UUID().uuidString)
        store = RescueStore(base: root.appendingPathComponent("Rescue"), recordings: root.appendingPathComponent("Recordings"))
        try FileManager.default.createDirectory(at: store.recordings, withIntermediateDirectories: true)
        container = try ModelContainer(for: Conversation.self, Folder.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
        container = nil
    }

    private func recorder(offerResume: Double = 20, freeBytes: @escaping () -> Int64? = { nil },
                          write: @escaping AudioTap.Write = { try $0.write(from: $1) }) -> Recorder {
        let timing = Recorder.Timing(final: 0.3, resumeDelays: [0, 0.05], quietBase: 0.01, quietMax: 0.05, draftEvery: 0.1, tick: 0.05,
                                     silenceOfInput: 600, settle: 0.02, offerResume: offerResume)
        let clock = clock
        return Recorder(languageCode: "de-DE", input: input, speech: speech, store: store, alerts: alerts, timing: timing,
                        now: { clock.now }, freeBytes: freeBytes, write: write)
    }

    private func wait(_ what: String, until condition: () -> Bool, line: UInt = #line) async {
        let end = Date.now.addingTimeInterval(5)
        while !condition(), Date.now < end { try? await Task.sleep(for: .milliseconds(10)) }
        XCTAssertTrue(condition(), what, line: line)
    }

    private func parts(_ id: UUID) -> [URL] {
        ((try? FileManager.default.contentsOfDirectory(at: store.folder(id), includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.lastPathComponent.hasPrefix("part-") }.sorted { $0.path < $1.path }
    }

    /// Eine fertige Aufnahme mit Text, die Teilstücke liegen noch da.
    private func recorded(_ seconds: Double, text: String = "Der Vertrag endet im März") async -> RecordingDraft {
        let recorder = recorder()
        await recorder.start()
        input.play(seconds)
        speech.sessions.last?.say(text, at: 1)
        await wait("Text") { !recorder.liveText.isEmpty }
        await recorder.stop()
        var draft = recorder.draft
        draft.segments = recorder.segments
        await wait("Zwischenstand") { self.store.pending().first?.segments.isEmpty == false }
        return draft
    }

    private func conversations() throws -> [Conversation] { try container.mainContext.fetch(FetchDescriptor<Conversation>()) }

    // MARK: Fehler 1 – Rettung

    func testFailedJoiningKeepsEveryPart() async throws {
        let draft = await recorded(25)
        // Wie nach einem Absturz bei vollem Speicher: Hauptdatei unlesbar, Zusammensetzen scheitert.
        try Data("kaputt".utf8).write(to: store.audioURL(draft))
        let before = parts(draft.id)
        XCTAssertGreaterThanOrEqual(before.count, 2)
        var full = store!
        full.join = { _, _ in nil }

        let report = await Rescue.run(store: full, context: container.mainContext)
        XCTAssertEqual(report, Rescue.Report(rescued: 0, waiting: 1, lost: 0), "Die App sagt, dass der Ton noch wartet")
        XCTAssertEqual(parts(draft.id), before, "Kein Teilstück ist weg")
        let conversation = try XCTUnwrap(conversations().first)
        XCTAssertEqual(conversation.fullText, "Der Vertrag endet im März", "Der Text ist sofort lesbar")
        XCTAssertEqual(conversation.audioFile, draft.fileName)

        // Platz geschaffen: Beim nächsten Versuch ist der Ton da, und erst dann wird aufgeräumt.
        let done = await Rescue.retry(conversation, store: store, context: container.mainContext)
        XCTAssertEqual(done, true)
        XCTAssertEqual(RescueStore.readableLength(of: store.audioURL(draft)) ?? 0, 25, accuracy: 0.6)
        XCTAssertTrue(store.pending().isEmpty)
        XCTAssertEqual(try conversations().count, 1)
    }

    /// Nach einem Absturz ließ sich der Ton erst später zusammensetzen: Der Hinweis auf das fehlende Ende steht dann am wirklichen Ende, und
    /// die Sekunden nach dem letzten Zwischenstand lassen sich nachholen.
    func testLateJoiningMovesTheEndAndOffersTheMissingText() async throws {
        let draft = await recorded(25)
        // Der Zwischenstand endet bei Sekunde 18, die App ist danach abgestürzt.
        var crashed = draft
        crashed.isFinished = nil
        crashed.elapsed = 18
        crashed.gaps = nil
        store.save(crashed)
        await wait("Zwischenstand") { self.store.pending().first?.elapsed == 18 }
        try Data("kaputt".utf8).write(to: store.audioURL(draft))
        var full = store!
        full.join = { _, _ in nil }
        _ = await Rescue.run(store: full, context: container.mainContext)
        let conversation = try XCTUnwrap(conversations().first)
        XCTAssertEqual(conversation.gaps.last?.kind, .crash)
        XCTAssertEqual(conversation.gaps.last?.start ?? 0, 18, accuracy: 0.1)

        let done = await Rescue.retry(conversation, store: store, context: container.mainContext)
        XCTAssertEqual(done, true)
        XCTAssertEqual(conversation.duration, 25, accuracy: 0.6)
        XCTAssertEqual(conversation.gaps.filter { $0.kind == .crash }.count, 1)
        XCTAssertEqual(conversation.gaps.last?.kind, .crash)
        XCTAssertEqual(conversation.gaps.last?.start ?? 0, conversation.duration, accuracy: 0.1)
        let text = try XCTUnwrap(conversation.gaps.first { $0.kind == .text })
        XCTAssertLessThanOrEqual(text.start, 18.1)
        XCTAssertEqual(text.end, conversation.duration, accuracy: 0.1)
    }

    func testLateLengthChangesNothingWithoutACrash() {
        let call = Gap(kind: .interruption, start: 5, missing: 60)
        XCTAssertEqual(Rescue.gaps([call], length: 40, found: [], hasText: true), [call], "Ordentlich beendet: Am Ende fehlt nichts")
        let crash = Gap(kind: .crash, start: 30, missing: 10)
        XCTAssertEqual(Rescue.gaps([crash], length: 31, found: [], hasText: true).map(\.kind), [.crash], "Eine Sekunde ist keine Lücke")
        XCTAssertEqual(Rescue.gaps([crash], length: 38, found: [], hasText: false).map(\.kind), [.crash], "Ganz ohne Text wird alles neu geschrieben")
    }

    func testDamagedMainFileIsNeverTrusted() async throws {
        let draft = await recorded(25)
        let conversation = Conversation.make(from: draft, duration: 25)
        container.mainContext.insert(conversation)
        try container.mainContext.save()
        try Data(count: 4_000).write(to: store.audioURL(draft))

        var full = store!
        full.join = { _, _ in nil }
        let kept = await Rescue.settle(draft, conversation: conversation, store: full, context: container.mainContext)
        XCTAssertFalse(kept)
        XCTAssertFalse(parts(draft.id).isEmpty, "Ohne lesbare Hauptdatei bleiben die Teilstücke")

        let repaired = await Rescue.settle(draft, conversation: conversation, store: store, context: container.mainContext)
        XCTAssertTrue(repaired)
        XCTAssertEqual(RescueStore.readableLength(of: store.audioURL(draft)) ?? 0, 25, accuracy: 0.6)
        XCTAssertTrue(parts(draft.id).isEmpty)
    }

    func testTooShortJoinIsRejected() async throws {
        let draft = await recorded(25)
        try FileManager.default.removeItem(at: store.audioURL(draft))
        var half = store!
        half.join = { parts, target in RescueStore.joinParts(Array(parts.prefix(1)), into: target) }
        XCTAssertEqual(half.restoreAudio(draft), .blocked)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.audioURL(draft).path))
    }

    func testUnreadablePartLeavesGapAndKeepsTimes() async throws {
        let draft = await recorded(35)
        try FileManager.default.removeItem(at: store.audioURL(draft))
        let all = parts(draft.id)
        XCTAssertGreaterThanOrEqual(all.count, 3)
        try Data("kaputt".utf8).write(to: all[1])
        guard case .ready(let length, let gaps) = store.restoreAudio(draft) else { return XCTFail("Ton erwartet") }
        XCTAssertEqual(length, 35, accuracy: 0.8, "Die Zeiten danach stimmen weiter")
        XCTAssertEqual(gaps.map(\.kind), [.damaged])
        XCTAssertEqual(gaps.first?.start ?? 0, 10, accuracy: 0.5)
    }

    func testDraftOfOlderVersionIsStillReadable() throws {
        let json = #"{"id":"6B29FC40-CA47-1067-B31D-00DD010662DA","startedAt":0,"languageCode":"de-DE","elapsed":12,"segments":[],"marks":[3]}"#
        let draft = try JSONDecoder().decode(RecordingDraft.self, from: Data(json.utf8))
        XCTAssertNil(draft.gaps)
        XCTAssertEqual(draft.marks, [3])
    }

    /// Eine ungültige Zeit ließ sonst die ganze Abschrift beim Speichern verschwinden.
    func testBrokenTimesDoNotEraseTheTranscript() {
        let conversation = Conversation(title: "T", segments: [Segment(start: .nan, end: .infinity, text: "Wichtig")])
        XCTAssertEqual(conversation.fullText, "Wichtig")
        conversation.segments = [Segment(start: 1, end: .nan, text: "Auch wichtig")]
        XCTAssertEqual(conversation.fullText, "Auch wichtig")
    }

    // MARK: Fehler 2 – Abschrift neu erstellen

    /// Datei aus 34 s Ton; die Stücke sind je etwa 11 s lang. Das Stück ab etwa 11 s scheitert immer.
    private func rewriteWithFailingPiece() async throws -> Rewrite {
        let recorder = recorder()
        await recorder.start()
        input.play(34)
        await recorder.stop()
        speech = FakeSpeech()
        speech.onEnd = { session in
            if (9...14).contains(session.offset) {
                session.send(RecognitionUpdate(words: [], kind: .failed))
            } else {
                session.say("Neu ab \(Int(session.offset.rounded()))", kind: .final)
            }
        }
        return try await FileTranscriber.run(url: store.audioURL(recorder.draft), languageCode: "de-DE", speech: speech, pieceSeconds: 1, finalTimeout: 2)
    }

    func testFailedPieceKeepsOldText() async throws {
        let result = try await rewriteWithFailingPiece()
        XCTAssertEqual(result.pieces.filter { $0.state == .failed }.count, 1)
        let old = [Segment(start: 0, end: 4, text: "Alt eins", speaker: "Ich"), Segment(start: 14, end: 18, text: "Die Dosis ist zehn Milligramm", speaker: "Dr. Brandt")]
        let merged = result.merge(into: old, gaps: [])
        XCTAssertTrue(merged.segments.contains { $0.text == "Die Dosis ist zehn Milligramm" && $0.speaker == "Dr. Brandt" }, "Alter Text bleibt")
        XCTAssertFalse(merged.segments.contains { $0.text == "Alt eins" }, "Gelungene Stücke sind neu")
        XCTAssertEqual(merged.kept, 1)
        XCTAssertEqual(merged.segments.map(\.start), merged.segments.map(\.start).sorted())
    }

    func testFailedPieceWithoutOldTextLeavesGap() async throws {
        let merged = try await rewriteWithFailingPiece().merge(into: [], gaps: [Gap(kind: .interruption, start: 5, missing: 60)])
        XCTAssertEqual(merged.gaps.map(\.kind), [.interruption, .text], "Bekannte Lücken im Ton bleiben, die neue kommt dazu")
        XCTAssertEqual(merged.gaps.last?.start ?? 0, 11, accuracy: 0.6)
        XCTAssertEqual(merged.gaps.last?.missing ?? 0, 11, accuracy: 0.6)
    }

    func testSilentPieceDoesNotEraseOldText() {
        let rewrite = Rewrite(segments: [Segment(start: 0, end: 5, text: "Neu")],
                              pieces: [Rewrite.Piece(start: 0, end: 10, state: .text), Rewrite.Piece(start: 10, end: 20, state: .silent)])
        let merged = rewrite.merge(into: [Segment(start: 12, end: 15, text: "Leise, aber wichtig")], gaps: [])
        XCTAssertEqual(merged.segments.map(\.text), ["Neu", "Leise, aber wichtig"])
        XCTAssertTrue(merged.gaps.isEmpty)
    }

    /// Ein Versuch, der nach ein paar Wörtern scheitert, darf beim zweiten Mal nichts verdoppeln.
    func testRetriedPieceIsNotDoubled() async throws {
        let recorder = recorder()
        await recorder.start()
        input.play(8)
        await recorder.stop()
        speech = FakeSpeech()
        speech.onStart = { session, number in
            guard number == 1 else { return }
            session.say("Guten Morgen", kind: .chunk)
            session.send(RecognitionUpdate(words: [], kind: .failed))
        }
        speech.onEnd = { session in session.say("Guten Morgen zusammen", kind: .final) }
        let result = try await FileTranscriber.run(url: store.audioURL(recorder.draft), languageCode: "de-DE", speech: speech, finalTimeout: 2)
        XCTAssertEqual(result.segments.map(\.text), ["Guten Morgen zusammen"])
    }

    func testPreviousTranscriptComesBack() {
        let conversation = Conversation(title: "T", segments: [Segment(start: 0, end: 1, text: "Von Hand korrigiert")], languageCode: "de-DE")
        conversation.replaceTranscript(with: TranscriptVersion(segments: [Segment(start: 0, end: 1, text: "Written again")], gaps: [], languageCode: "en-GB"))
        XCTAssertEqual(conversation.languageCode, "en-GB")
        XCTAssertEqual(conversation.previousVersions.first?.segments.first?.text, "Von Hand korrigiert")
        conversation.replaceTranscript(with: conversation.previousVersions[0])
        XCTAssertEqual(conversation.fullText, "Von Hand korrigiert")
        XCTAssertEqual(conversation.languageCode, "de-DE")
    }

    /// Eine Lücke nachholen liest nur diese Stelle der Datei.
    func testOnlyTheGapIsRead() async throws {
        let recorder = recorder()
        await recorder.start()
        input.play(20)
        await recorder.stop()
        speech = FakeSpeech()
        speech.onEnd = { session in session.say("Nachgeholt", kind: .final) }
        let result = try await FileTranscriber.run(url: store.audioURL(recorder.draft), languageCode: "de-DE", range: 8...13, speech: speech, finalTimeout: 2)
        XCTAssertEqual(speech.sessions.map(\.offset), [8])
        XCTAssertEqual(speech.sessions.first?.seconds ?? 0, 5, accuracy: 0.05)
        XCTAssertEqual(result.segments.first?.start ?? 0, 8, accuracy: 0.05)
    }

    // MARK: Fehler 3 – Alles löschen

    func testDeleteEverythingLeavesNothing() async throws {
        let context = container.mainContext
        let draft = await recorded(12)
        let folder = Folder(name: "Gesundheit", colorIndex: 0)
        let conversation = Conversation.make(from: draft, duration: 12)
        conversation.folder = folder
        context.insert(folder)
        context.insert(conversation)
        try context.save()
        // Eine zweite, noch nicht gerettete Aufnahme, Suchbegriffe und eine geteilte Datei.
        try store.open(RecordingDraft(id: UUID(), startedAt: .now, languageCode: "de-DE"))
        let suite = "wortlaut.tests.delete"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        _ = RecentSearches.add("Schilddrüse", to: [], defaults: defaults)
        defaults.set("health", forKey: "wortlaut.use")
        let temporary = root.appendingPathComponent("tmp")
        try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
        try Data("PDF".utf8).write(to: temporary.appendingPathComponent("Arzttermin.pdf"))
        XCTAssertEqual(store.pending().count, 2)

        XCTAssertTrue(Removal.deleteEverything(store: store, context: context, defaults: defaults, temporary: temporary))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Conversation>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Folder>()), 0)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: store.recordings.path), [])
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: temporary.path), [])
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.base.path))
        XCTAssertTrue(store.pending().isEmpty)
        XCTAssertTrue(RecentSearches.load(defaults: defaults).isEmpty)
        XCTAssertNil(defaults.string(forKey: "wortlaut.use"))
        let report = await Rescue.run(store: store, context: context)
        XCTAssertEqual(report, Rescue.Report(), "Beim nächsten Start kommt nichts zurück")
    }

    /// Ein gelöschtes Gespräch darf nicht aus dem Absturzschutz wieder auftauchen.
    func testDeletedConversationDoesNotComeBack() async throws {
        let draft = await recorded(12)
        let conversation = Conversation.make(from: draft, duration: 12)
        container.mainContext.insert(conversation)
        try container.mainContext.save()
        XCTAssertTrue(Removal.delete([conversation], store: store, context: container.mainContext))
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.audioURL(draft).path))
        let report = await Rescue.run(store: store, context: container.mainContext)
        XCTAssertEqual(report, Rescue.Report())
        XCTAssertEqual(try conversations().count, 0)
    }

    // MARK: Fehler 4 – Lücken

    func testCallLeavesVisibleGap() async {
        let recorder = recorder()
        await recorder.start()
        input.play(2)
        await wait("läuft") { recorder.elapsed > 1.8 }
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                                        userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        await wait("unterbrochen") { recorder.phase == .interrupted }
        clock.now += 134
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                                        userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.ended.rawValue])
        await wait("läuft wieder") { recorder.phase == .recording }
        input.play(2)
        await wait("Zeit läuft") { recorder.elapsed > 3.8 }
        await recorder.stop()
        let gap = recorder.gaps.first { $0.kind == .interruption }
        XCTAssertEqual(gap?.start ?? 0, 2, accuracy: 0.2)
        XCTAssertEqual(gap?.missing ?? 0, 134, accuracy: 0.1)
        XCTAssertEqual(recorder.draft.gaps?.contains { $0.kind == .interruption }, true)
        XCTAssertTrue(Conversation.make(from: recorder.draft, duration: 4).gaps.contains { $0.kind == .interruption })
    }

    func testStoppingDuringACallLeavesGapAtTheEnd() async {
        let recorder = recorder()
        await recorder.start()
        input.play(2)
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                                        userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        await wait("unterbrochen") { recorder.phase == .interrupted }
        clock.now += 300
        await recorder.stop()
        XCTAssertEqual(recorder.gaps.first { $0.kind == .interruption }?.missing ?? 0, 300, accuracy: 0.1)
    }

    /// Meldet das iPhone das Ende eines Anrufs nicht, gibt es nach einer Weile einen Knopf zum Weitermachen.
    func testResumeIsOfferedWhenTheCallNeverEnds() async {
        let recorder = recorder(offerResume: 0.3)
        await recorder.start()
        input.play(2)
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                                        userInfo: [AVAudioSessionInterruptionTypeKey: AVAudioSession.InterruptionType.began.rawValue])
        await wait("unterbrochen") { recorder.phase == .interrupted }
        await wait("Knopf angeboten") { recorder.offersResume }
        recorder.resume()
        XCTAssertEqual(recorder.phase, .recording)
        XCTAssertFalse(recorder.offersResume)
        await recorder.stop()
    }

    func testOutageOfRecognitionLeavesTextGap() async {
        let recorder = recorder()
        await recorder.start()
        speech.sessions[0].say("Zuerst geht alles", at: 0)
        input.play(6)
        speech.sessions[0].send(RecognitionUpdate(words: [], kind: .failed))
        await wait("neue Erkennung") { self.speech.sessions.count == 2 }
        speech.sessions[1].say("Danach geht es weiter", at: 0)
        input.play(2)
        speech.sessions[1].say("Danach geht es weiter wie gewohnt", at: 0, kind: .final)
        await wait("dritte Erkennung") { self.speech.sessions.count == 3 }
        await recorder.stop()
        let gaps = recorder.gaps.filter { $0.kind == .text }
        XCTAssertEqual(gaps.count, 1)
        XCTAssertLessThan(gaps.first?.start ?? 99, 1.5)
        XCTAssertEqual(gaps.first?.end ?? 0, 6, accuracy: 0.3)
    }

    /// Eine stille Pause ist keine Lücke, auch wenn die Erkennung dabei einen Fehler meldet.
    func testSilenceIsNoGap() async {
        let recorder = recorder()
        await recorder.start()
        input.play(6, loudness: 0.0005)
        speech.sessions[0].send(RecognitionUpdate(words: [], kind: .failed))
        await wait("neue Erkennung") { self.speech.sessions.count == 2 }
        await recorder.stop()
        XCTAssertTrue(recorder.gaps.isEmpty)
    }

    func testGapsAppearInOrderAndInSharedText() {
        let segments = [Segment(start: 0, end: 5, text: "Eins"), Segment(start: 5, end: 9, text: "Zwei")]
        let gaps = [Gap(kind: .interruption, start: 5, missing: 180)]
        XCTAssertEqual(TranscriptEntry.list(segments, gaps: gaps), [.paragraph(segments[0]), .gap(gaps[0]), .paragraph(segments[1])])
        let text = Exporter.plainText(title: "T", date: "D", segments: segments, gaps: gaps, options: ExportOptions(speakers: false, timestamps: false))
        XCTAssertTrue(text.contains(GapText.line(gaps[0])))
        XCTAssertTrue(GapText.title(gaps[0]).contains("3"))
        XCTAssertEqual(Band.make(segments: segments, duration: 9, gaps: gaps).holes, [Band.Hole(start: 5, end: 5)])
    }

    // MARK: Speicher voll (P7)

    func testNoSpaceIsReportedBeforeRecording() async {
        let recorder = recorder(freeBytes: { 10_000_000 })
        await recorder.start()
        XCTAssertEqual(recorder.phase, .failed(.space))
        XCTAssertTrue(store.pending().isEmpty)
    }

    func testFullStorageStopsInTimeAndContinues() async {
        final class Disk: @unchecked Sendable { var isFull = false }
        let disk = Disk()
        let recorder = recorder(write: { file, buffer in
            if disk.isFull { throw CocoaError(.fileWriteOutOfSpace) }
            try file.write(from: buffer)
        })
        await recorder.start()
        input.play(12)
        await wait("Zeit läuft") { recorder.elapsed > 11.8 }
        disk.isFull = true
        input.play(3)
        await wait("angehalten") { recorder.phase == .interrupted }
        XCTAssertTrue(recorder.storageFull)
        XCTAssertTrue(recorder.offersResume)
        XCTAssertEqual(alerts.reasons.last, .storage, "Die Mitteilung nennt den vollen Speicher")
        XCTAssertEqual(recorder.elapsed, 12, accuracy: 0.2, "Die Uhr zählt nur, was gesichert ist")
        disk.isFull = false
        clock.now += 45
        recorder.resume()
        XCTAssertEqual(recorder.phase, .recording)
        input.play(2)
        await wait("Zeit läuft weiter") { recorder.elapsed > 13.8 }
        await recorder.stop()
        XCTAssertEqual(recorder.gaps.first { $0.kind == .storage }?.missing ?? 0, 45, accuracy: 0.1)
        XCTAssertEqual(RescueStore.readableLength(of: store.audioURL(recorder.draft)) ?? 0, 14, accuracy: 0.3)
    }

    func testRecordingStopsWhileThereIsStillRoomToCloseTheFile() async {
        final class Disk { var free: Int64 = 900_000_000 }
        let disk = Disk()
        let recorder = recorder(freeBytes: { disk.free })
        await recorder.start()
        input.play(3)
        disk.free = 5_000_000
        await wait("angehalten") { recorder.phase == .interrupted && recorder.storageFull }
        await recorder.stop()
        XCTAssertEqual(RescueStore.readableLength(of: store.audioURL(recorder.draft)) ?? 0, 3, accuracy: 0.3)
    }

    /// Speicher voll, danach ein Anruf: Sein Ende startet die Aufnahme nicht von selbst wieder, der Hinweis bleibt stehen.
    func testEndOfACallDoesNotRestartARecordingStoppedByFullStorage() async {
        final class Disk { var free: Int64 = 900_000_000 }
        let disk = Disk()
        let recorder = recorder(freeBytes: { disk.free })
        await recorder.start()
        input.play(3)
        disk.free = 5_000_000
        await wait("angehalten") { recorder.phase == .interrupted && recorder.storageFull }
        disk.free = 900_000_000
        let ended = AVAudioSession.InterruptionType.ended.rawValue
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                                        userInfo: [AVAudioSessionInterruptionTypeKey: ended])
        try? await Task.sleep(for: .milliseconds(300))
        XCTAssertEqual(recorder.phase, .interrupted)
        XCTAssertTrue(recorder.storageFull)
        XCTAssertTrue(recorder.offersResume)
        recorder.resume()
        XCTAssertEqual(recorder.phase, .recording, "Von Hand geht es weiter")
        await recorder.stop()
    }
}

/// Sprache, Preise und Kleinigkeiten, die ein Nutzer sofort merkt.
final class LanguageAndPlusTests: XCTestCase {
    private var savedLanguage: String?

    override func setUp() { savedLanguage = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey) }
    override func tearDown() { UserDefaults.standard.set(savedLanguage, forKey: AppLanguageChoice.storageKey) }

    /// Fehler 5: Nach dem Wechsel auf Französisch ist die Bezahlseite sofort ganz französisch, auch das Datum.
    func testPlusPageFollowsTheChosenLanguage() {
        UserDefaults.standard.set("de", forKey: AppLanguageChoice.storageKey)
        XCTAssertEqual(T("plus.title"), "Unbegrenzt mitschreiben")
        UserDefaults.standard.set("fr", forKey: AppLanguageChoice.storageKey)
        XCTAssertEqual(T("plus.title"), "Transcrire sans limite")
        let today = Date(timeIntervalSince1970: 1_797_940_800) // 22.12.2026
        let fine = PlusPlan.due(isYearly: true, price: "29,99 €", trialDays: 7, today: today)
        XCTAssertTrue(fine.replacingOccurrences(of: "\u{00A0}", with: " ").contains("29 décembre"), fine)
        XCTAssertTrue(fine.contains("29,99 €"), fine)
        let monthly = PlusPlan.due(isYearly: false, price: "4,99 €", trialDays: 0, today: today)
        XCTAssertTrue(monthly.contains("4,99 €"), monthly)
        XCTAssertFalse(monthly.contains("7") || monthly.contains("décembre"), "Ohne Anspruch keine Gratis-Tage")
    }

    /// Betrag, Tag und Zeitraum stehen in jeder Sprache in der Zeile am Kaufknopf; Jahr und Monat sind unterschiedliche Sätze.
    func testDueLineNamesDayAndPriceInEveryLanguage() {
        let today = Date(timeIntervalSince1970: 1_797_940_800)
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            // 5 Tage: Der Tag der Abbuchung (27.) kommt im Betrag nicht vor.
            let yearly = PlusPlan.due(isYearly: true, price: "4,99", trialDays: 5, today: today)
            let monthly = PlusPlan.due(isYearly: false, price: "4,99", trialDays: 5, today: today)
            let short = PlusPlan.dueShort(isYearly: true, price: "4,99", trialDays: 5, today: today)
            XCTAssertNotEqual(yearly, monthly, code)
            for text in [yearly, monthly, short] {
                XCTAssertTrue(text.contains("4,99") && text.contains("27"), "\(code): \(text)")
                XCTAssertFalse(text.contains("%") || text.contains("plus."), "\(code): \(text)")
            }
            // Große Schrift: Auch die Verlängerung steht fest am Knopf, mit und ohne Gratis-Tage.
            for days in [0, 5] {
                let fixed = PlusPlan.dueFixed(isYearly: true, price: "4,99", trialDays: days, today: today)
                XCTAssertTrue(fixed.contains("4,99") && fixed.hasSuffix(T("paywall.renewsLine", "")), "\(code): \(fixed)")
                XCTAssertFalse(fixed.contains("%"), "\(code): \(fixed)")
            }
        }
    }

    /// Die Zeile unter dem Knopf nennt in jeder Sprache Betrag und Zeitraum; den Tag der ersten Abbuchung nennt der Zeitstrahl, nur dort.
    func testLineBelowTheButtonNamesTheWholePrice() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            // Vom 22. Dezember fünf Tage weiter.
            let today = Date(timeIntervalSince1970: 1_797_940_800)
            let yearly = PlusPlan.dueBelowLine(isYearly: true, price: "29,99", trialDays: 5)
            let day = PlusPlan.shortDay(after: 5, from: today)
            XCTAssertTrue(day.contains("27"), "\(code): \(day)")
            XCTAssertFalse(yearly.contains("27"), "\(code): \(yearly)")
            XCTAssertFalse(yearly.contains("%") || yearly.contains("plus."), "\(code): \(yearly)")
            XCTAssertTrue(yearly.contains(T("plus.perYear", "29,99")), "\(code): \(yearly)")
            XCTAssertTrue(PlusPlan.dueBelowLine(isYearly: false, price: "4,99", trialDays: 7).contains(T("plus.perMonth", "4,99")), code)
            XCTAssertEqual(PlusPlan.dueBelowLine(isYearly: false, price: "4,99", trialDays: 0),
                           PlusPlan.due(isYearly: false, price: "4,99", trialDays: 0), "Ohne Gratis-Tage die ganze Pflichtzeile")
        }
    }

    /// Ohne Gratis-Tage steht der Betrag von heute da; das Kleingedruckte sagt in jeder Sprache Zeitraum und Kündigung.
    func testDueLineWithoutTrialAndRenewal() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let yearly = PlusPlan.due(isYearly: true, price: "29,99", trialDays: 0), monthly = PlusPlan.due(isYearly: false, price: "29,99", trialDays: 0)
            XCTAssertNotEqual(yearly, monthly, code)
            XCTAssertTrue(yearly.contains("29,99") && monthly.contains("29,99"), code)
            let renewals = [(true, 7), (false, 7), (true, 0), (false, 0)].map { PlusPlan.renewal(isYearly: $0.0, trialDays: $0.1) }
            XCTAssertEqual(Set(renewals).count, 4, code)
            for text in renewals { XCTAssertTrue(text.contains("24") && text.contains("Apple") && !text.contains("plus."), "\(code): \(text)") }
        }
    }

    /// Hinweise über der Liste: eine Zeile Titel, höchstens zwei Zeilen Text (bei normaler Schrift passen gut 45 Zeichen in eine Zeile).
    func testNotesAboveTheListStayShort() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            for title in [T("home.waiting.title"), T("home.pack.title"), T("home.rescued.one")] {
                XCTAssertLessThanOrEqual(title.count, 32, "\(code): \(title)")
                XCTAssertFalse(title.contains("home."), "\(code): \(title)")
            }
            for body in [T("home.waiting.body"), T("home.pack.body"), T("home.rescued.body"), T("rescue.lost.body")] {
                XCTAssertLessThanOrEqual(body.count, 84, "\(code): \(body)")
                XCTAssertFalse(body.contains("home.") || body.contains("rescue."), "\(code): \(body)")
            }
        }
    }

    /// Beim Übernehmen: jeder Zustand und jeder Fehler hat in jeder Sprache eigene Worte, und der Name des Menüpunkts darin stimmt.
    @MainActor
    func testImportHasWordsInEveryLanguage() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let reasons = [AudioImport.Failure.unreadable, .short, .space].map { ImportSheet.reason($0) }
            XCTAssertEqual(Set(reasons).count, 3, code)
            let notes = [FileTranscriber.Failure.notAllowed, .unsupported, .failed].map { ImportJob.note(for: $0) }
            XCTAssertEqual(Set(notes).count, 3, code)
            for text in reasons + notes + [T("import.title"), T("import.body"), T("home.import"), T("live.stale"), T("transcript.redo.import")] {
                XCTAssertFalse(text.contains("import.") || text.contains("live.") || text.contains("redo.") || text.contains("REDO"), "\(code): \(text)")
            }
            XCTAssertTrue(notes[0].contains(T("transcript.redo")) && notes[2].contains(T("transcript.redo")), code)
        }
    }

    /// Die nächste Abbuchung ist ein Monat oder ein Jahr nach heute.
    func testNextChargeDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        let today = Date(timeIntervalSince1970: 1_797_940_800) // 22.12.2026
        let month = calendar.dateComponents([.year, .month, .day], from: PlusPlan.renewalDay(isYearly: false, from: today, calendar: calendar))
        XCTAssertEqual([month.year, month.month, month.day], [2027, 1, 22])
        let year = calendar.dateComponents([.year, .month, .day], from: PlusPlan.renewalDay(isYearly: true, from: today, calendar: calendar))
        XCTAssertEqual([year.year, year.month, year.day], [2027, 12, 22])
        XCTAssertTrue(PlusPlan.nextDay(isYearly: true, from: today).contains("2027"), "Sonst sähe der Tag aus wie heute")
    }

    /// Die Erinnerung steht nur im Zeitstrahl, wenn sie neben der Abbuchung Platz hat.
    @MainActor
    func testReminderLeavesTheLineWhenItIsTooWide() {
        let charge = ChargeLine.Moment(day: "24", text: "x", start: ChargeLine.free)
        let short = ChargeLine.Moment(day: "22", text: "x", start: ChargeLine.free * 5 / 7)
        let long = ChargeLine.Moment(day: "22", text: String(repeating: "Erinnerung ", count: 4), start: ChargeLine.free * 5 / 7)
        XCTAssertTrue(ChargeLine.hasRoom(for: short, before: charge, width: 353))
        XCTAssertFalse(ChargeLine.hasRoom(for: long, before: charge, width: 353))
    }

    /// Region Saudi-Arabien: Der Tag der Abbuchung und jeder andere bleiben gregorianisch.
    func testDatesStayGregorian() {
        let before = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        UserDefaults.standard.set("de", forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(before, forKey: AppLanguageChoice.storageKey) }
        var device = Calendar(identifier: .islamicUmmAlQura)
        device.timeZone = TimeZone(secondsFromGMT: 0)!
        let day = Date(timeIntervalSince1970: 1_797_681_600) // 19.12.2026
        let text = day.text(Date.FormatStyle().day().month(.wide).year(), device: device)
        XCTAssertTrue(text.contains("19. Dezember 2026"), text)
    }

    func testDatesUseTheHabitsOfTheLanguage() {
        let german = Locale(identifier: "de_DE")
        XCTAssertEqual(AppLanguageChoice.resolve(chosen: "en", device: german).identifier, "en_GB")
        XCTAssertEqual(AppLanguageChoice.resolve(chosen: "de", device: Locale(identifier: "de_AT")).identifier, "de_AT")
        XCTAssertEqual(AppLanguageChoice.resolve(chosen: "", device: german).identifier, "de_DE")
        let day = Date(timeIntervalSince1970: 1_797_681_600) // Samstag, 19.12.2026
        let text = day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLanguageChoice.resolve(chosen: "en", device: german)))
        XCTAssertFalse(text.contains("19."), text)
        XCTAssertTrue(text.contains("19 December"), text)
    }

    func testEveryGapHasWordsInEveryLanguage() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            for kind in [Gap.Kind.pause, .interruption, .storage, .crash, .damaged, .text] {
                let line = GapText.line(Gap(kind: kind, start: 10, end: 100, missing: 90))
                XCTAssertFalse(line.contains("gap."), "\(code): \(line)")
                XCTAssertFalse(line.contains("%"), "\(code): \(line)")
            }
        }
    }

    func testSummaryErrorsAreExplained() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            // Lehnt das Modell den Inhalt ab, hilft ein neuer Versuch nicht: Dafür gibt es einen eigenen Satz.
            let texts = [OnDeviceSummary.Failure.language, .unavailable, .declined, .failed].map { OnDeviceSummary.message(for: $0) }
            XCTAssertEqual(Set(texts).count, 4, code)
            XCTAssertFalse(texts.contains { $0.hasPrefix("summary.") }, code)
        }
    }

    /// Der Satz zum Vorlesen fragt nach beidem: aufnehmen und mitschreiben.
    func testConsentPhraseAsksForRecordingAndTranscript() {
        let words = ["de": ("aufnehmen", "mitschreiben"), "en": ("record", "transcribed"), "fr": ("enregistrer", "transcrire"), "es": ("grabo", "transcribo"),
                     "it": ("registro", "trascrivere"), "pt": ("grave", "transcreva"), "nl": ("opnemen", "uitschrijven"), "pl": ("nagrać", "na tekst")]
        XCTAssertEqual(Set(words.keys), Set(AppLanguageChoice.codes))
        for (code, (record, write)) in words {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let phrase = T("q.consent.phrase")
            XCTAssertTrue(phrase.contains(record) && phrase.contains(write), "\(code): \(phrase)")
            XCTAssertTrue(phrase.hasSuffix("?"), code)
        }
    }

    /// Das Datenblatt nennt auch die gespeicherte Zusammenfassung und die abgehakten Aufgaben.
    func testDataSheetNamesTheSummary() {
        let words = ["de": ("Zusammenfassungen", "Aufgaben"), "en": ("summaries", "tasks"), "fr": ("résumés", "tâches"), "es": ("resúmenes", "tareas"),
                     "it": ("riepiloghi", "attività"), "pt": ("resumos", "tarefas"), "nl": ("samenvattingen", "taken"), "pl": ("podsumowania", "zadania")]
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let text = T("data.stored.text")
            XCTAssertTrue(words[code].map { text.contains($0.0) && text.contains($0.1) } ?? false, "\(code): \(text)")
        }
    }

    /// Fehler 8: Löschen gibt das Gratis-Kontingent nicht zurück.
    func testDeletingDoesNotRefillTheFreeWeek() throws {
        let suite = "wortlaut.tests.allowance"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let now = Date(timeIntervalSince1970: 1_797_940_800)
        for minutes in [0.0, 10, 20] { Allowance.note(now.addingTimeInterval(minutes * 60), defaults: defaults) }
        let logged = Allowance.logged(defaults: defaults)
        XCTAssertFalse(Allowance.canRecord(dates: Allowance.counted([], logged: logged), hasAccess: false, now: now))
        XCTAssertEqual(Allowance.counted([now], logged: logged).count, 3, "Vorhandene Gespräche zählen nicht doppelt")
        Allowance.note(now.addingTimeInterval(20 * 86_400), defaults: defaults)
        XCTAssertEqual(Allowance.logged(defaults: defaults).count, 1, "Alte Zeitpunkte werden vergessen")
    }

    /// Beim Neu-Schreiben läuft keine Aufnahme: Der Hinweis darf nicht behaupten, dass Ton aufgenommen wird.
    @MainActor func testRedoWithoutPermissionHasItsOwnMessage() {
        let message = TranscriptWork.message(for: FileTranscriber.Failure.notAllowed)
        XCTAssertEqual(message, T("transcript.redo.notAllowed"))
        XCTAssertNotEqual(message, T("rec.speechNotAllowed"))
        XCTAssertNotEqual(message, "transcript.redo.notAllowed", "Der Text ist übersetzt")
    }

    func testBandIsGreyUntilNamesAreGiven() {
        var segments = [Segment(start: 0, end: 5, text: "a"), Segment(start: 5, end: 9, text: "b")]
        XCTAssertEqual(Band.make(segments: segments, duration: 9).spans.map(\.voice), [.unknown, .unknown])
        segments[0].speaker = "Ich"
        XCTAssertEqual(Band.make(segments: segments, duration: 9).spans.map(\.voice), [.me, .unknown])
    }

    func testSearchSuggestsPeople() {
        let one = [Segment(start: 0, end: 1, text: "a", speaker: "Frau Köhler"), Segment(start: 1, end: 2, text: "b", speaker: "Ich")]
        let two = [Segment(start: 0, end: 1, text: "a", speaker: "Dr. Brandt")]
        XCTAssertEqual(SearchSuggestions.people(in: [one, one, two]),
                       [SearchSuggestions.Person(name: "Frau Köhler", count: 2), SearchSuggestions.Person(name: "Dr. Brandt", count: 1)])
    }
}
