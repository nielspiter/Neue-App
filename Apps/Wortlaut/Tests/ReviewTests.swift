import PDFKit
import PhotoCore
import SwiftData
import XCTest
@testable import Wortlaut

/// Funktionsprüfung vom 24.12.2026: je Mangel ein Test.
@MainActor
final class ReviewTests: XCTestCase {
    private var input: FakeInput!
    private var speech: FakeSpeech!
    private var store: RescueStore!
    private var root: URL!
    private var container: ModelContainer!
    private var savedLanguage: String?

    /// Hält das Zusammensetzen an, bis der Test es freigibt.
    private final class Gate: @unchecked Sendable {
        private let lock = NSLock()
        private let door = DispatchSemaphore(value: 0)
        private var started = false
        var hasStarted: Bool { lock.withLock { started } }
        func pass() {
            lock.withLock { started = true }
            _ = door.wait(timeout: .now() + 10)
        }
        func open() { for _ in 0..<10 { door.signal() } }
    }

    override func setUp() async throws {
        savedLanguage = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        use("de")
        input = FakeInput()
        speech = FakeSpeech()
        root = FileManager.default.temporaryDirectory.appendingPathComponent("review-" + UUID().uuidString)
        store = RescueStore(base: root.appendingPathComponent("Rescue"), recordings: root.appendingPathComponent("Recordings"))
        try FileManager.default.createDirectory(at: store.recordings, withIntermediateDirectories: true)
        container = try ModelContainer(for: Conversation.self, Folder.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() async throws {
        UserDefaults.standard.set(savedLanguage, forKey: AppLanguageChoice.storageKey)
        try? FileManager.default.removeItem(at: root)
        container = nil
    }

    private func use(_ language: String) { UserDefaults.standard.set(language, forKey: AppLanguageChoice.storageKey) }

    private func wait(_ what: String, until condition: () -> Bool, line: UInt = #line) async {
        let end = Date.now.addingTimeInterval(8)
        while !condition(), Date.now < end { try? await Task.sleep(for: .milliseconds(10)) }
        XCTAssertTrue(condition(), what, line: line)
    }

    /// Eine beendete Aufnahme mit Text, die Teilstücke liegen noch da.
    private func recorded(_ seconds: Double) async -> RecordingDraft {
        let timing = Recorder.Timing(final: 0.3, resumeDelays: [0], quietBase: 0.01, quietMax: 0.05, draftEvery: 0.1, tick: 0.05,
                                     silenceOfInput: 600, settle: 0.02)
        let recorder = Recorder(languageCode: "de-DE", input: input, speech: speech, store: store, alerts: FakeAlerts(), timing: timing)
        await recorder.start()
        input.play(seconds)
        speech.sessions.last?.say("Der Vertrag endet im März", at: 1)
        await wait("Text") { !recorder.liveText.isEmpty }
        await recorder.stop()
        var draft = recorder.draft
        draft.segments = recorder.segments
        _ = store.pending()
        return draft
    }

    private func conversations() throws -> [Conversation] { try container.mainContext.fetch(FetchDescriptor<Conversation>()) }

    private func deleteEverything() -> Bool {
        let defaults = UserDefaults(suiteName: "wortlaut.tests.review")!
        return Removal.deleteEverything(store: store, context: container.mainContext, defaults: defaults, temporary: root.appendingPathComponent("tmp"))
    }

    // MARK: M1 – kurze Sätze

    private func untimed(_ text: String) -> [Word] { text.split(separator: " ").map { Word(text: String($0), start: 0, end: 0) } }

    private func transcript(_ parts: [(text: String, now: Double)], isLive: Bool = true) -> String {
        var assembler = TranscriptAssembler()
        assembler.beginTask()
        for part in parts { assembler.update(untimed(part.text), now: part.now, isLive: isLive) }
        assembler.commitPending()
        return assembler.segments.map(\.text).joined(separator: " ")
    }

    func testShortAnswersSurviveARestart() {
        XCTAssertEqual(transcript([("Nein danke", 2), ("Und wann ist der Termin", 5)]), "Nein danke Und wann ist der Termin")
        XCTAssertEqual(transcript([("Zehn Milligramm morgens nüchtern", 3), ("Bitte nicht mit Milch", 3.4)]),
                       "Zehn Milligramm morgens nüchtern Bitte nicht mit Milch")
        XCTAssertEqual(transcript([("Ja", 1), ("Die Werte sind gut", 4)]), "Ja Die Werte sind gut")
        // Zwei ähnliche Sätze nacheinander, beim Aufnehmen und beim Lesen einer Datei: Keiner ersetzt den anderen.
        for (first, second) in [("Am Montag um zehn", "Am Dienstag um elf"), ("Ich nehme die Tabletten", "Ich nehme sie abends")] {
            XCTAssertEqual(transcript([(first, 2), (second, 5)]), first + " " + second)
            XCTAssertEqual(transcript([(first, 50), (second, 50)], isLive: false), first + " " + second)
        }
        for (first, second) in [("Am Montag um zehn", "Am Montag um elf"), ("Das ist möglich", "Das ist unmöglich"), ("Das ist kein Problem", "Das ist ein Problem"),
                                ("Raum 12", "Raum 13"), ("Nein danke", "Nein"), ("Am Montag um zehn", "Am")] {
            XCTAssertEqual(transcript([(first, 2), (second, 5)]), first + " " + second)
        }
        // Der zweite Satz wächst Wort für Wort.
        for isLive in [true, false] {
            XCTAssertEqual(transcript([("Am Montag um zehn", 2), ("Am", 5), ("Am Dienstag", 5.3), ("Am Dienstag um", 5.6), ("Am Dienstag um elf", 5.9)], isLive: isLive),
                           "Am Montag um zehn Am Dienstag um elf")
        }
    }

    func testCorrectionsAreStillReplaced() {
        XCTAssertEqual(transcript([("und", 1), ("Hund", 1.2), ("Hunde bellen", 1.6)]), "Hunde bellen")
        XCTAssertEqual(transcript([("Die Blut", 2), ("Die Blutwerte sind", 3.5)]), "Die Blutwerte sind")
        // Dieselben Sätze nach einer Pause in besserer Fassung: länger, zusammengeschrieben, mit Satzzeichen, ein Schreibfehler weniger.
        XCTAssertEqual(transcript([("Am Montag um zehn", 2), ("Am Montag um zehn Uhr.", 5)]), "Am Montag um zehn Uhr.")
        XCTAssertEqual(transcript([("Die Blut werte", 2), ("Die Blutwerte sind gut", 5)]), "Die Blutwerte sind gut")
        XCTAssertEqual(transcript([("Guten Tag Frau Meier", 2), ("Guten Tag, Frau Meyer.", 5)]), "Guten Tag, Frau Meyer.")
        XCTAssertEqual(transcript([("und dann nehmen Sie bitte morgens eine Tablette mit viel Wasser an", 4), ("und dann nehmen Sie bitte morgens eine Tablette mit viel Wasser ein", 6)]),
                       "und dann nehmen Sie bitte morgens eine Tablette mit viel Wasser ein")
        // Mitten im Satz oder beim Lesen einer Datei wird ein Wort berichtigt.
        XCTAssertEqual(transcript([("Wir sehen ein", 2), ("Wir sehen uns", 2.3), ("Wir sehen uns im Mai", 2.6)]), "Wir sehen uns im Mai")
        XCTAssertEqual(transcript([("Wir sehen ein", 50), ("Wir sehen uns", 50), ("Wir sehen uns im Mai", 50)], isLive: false), "Wir sehen uns im Mai")
    }

    /// Wörter mit echten Zeiten, alle 0,3 Sekunden eines.
    private func spoken(_ text: String, from start: Double) -> [Word] {
        text.split(separator: " ").enumerated().map { (index, part) -> Word in
            let begin: Double = start + Double(index) * 0.3
            return Word(text: String(part), start: begin, end: begin + 0.25)
        }
    }

    /// Ein fertiger Satz mit Zeiten, gleich danach der nächste mit demselben ersten Wort: Der fertige bleibt stehen.
    func testFinishedSentenceSurvivesTheSameFirstWord() {
        let first = "Nehmen Sie morgens eine halbe Tablette.", second = "Nehmen Sie abends keine"
        var assembler = TranscriptAssembler()
        assembler.beginTask()
        assembler.update(untimed("Nehmen Sie morgens eine halbe Tablette"), now: 3)
        assembler.update(spoken(first, from: 1), now: 3.4)
        var now = 3.8
        for count in 1...4 {
            assembler.update(untimed(second.split(separator: " ").prefix(count).joined(separator: " ")), now: now)
            now += 0.3
        }
        assembler.commitPending()
        XCTAssertEqual(assembler.segments.map(\.text).joined(separator: " "), first + " " + second)
    }

    /// Das Endergebnis nennt Zeiten. Lag es ganz vor der letzten Meldung, ist es derselbe Satz, auch wenn ein Wort anders ist; beginnt es danach,
    /// ist es ein neuer, auch wenn er fast gleich klingt.
    func testTimesOfTheFinalResultDecide() {
        func result(_ text: String, from start: Double) -> String {
            var assembler = TranscriptAssembler()
            assembler.beginTask()
            assembler.update(untimed("Wir sehen ein"), now: 2)
            assembler.update(spoken(text, from: start), now: 5)
            assembler.commitPending()
            return assembler.segments.map(\.text).joined(separator: " ")
        }
        XCTAssertEqual(result("Wir sehen uns", from: 1), "Wir sehen uns")
        XCTAssertEqual(result("Wir sehen ein Problem", from: 3.5), "Wir sehen ein Wir sehen ein Problem")
    }

    /// Beim Lesen einer Datei kommt das ganze Ergebnis am Ende noch einmal: Es darf nicht doppelt dastehen.
    func testFinalResultOfAFileIsNotDoubled() {
        var assembler = TranscriptAssembler()
        assembler.beginTask()
        assembler.update(untimed("Guten Morgen"), now: 50, isLive: false)
        let complete = [Word(text: "Guten", start: 0.2, end: 0.6), Word(text: "Morgen", start: 0.7, end: 1.1)]
        assembler.update(complete, now: 50, isLive: false)
        assembler.commitPending()
        XCTAssertEqual(assembler.segments.map(\.text), ["Guten Morgen"])
        XCTAssertEqual(assembler.segments.first?.end ?? 0, 1.1, accuracy: 0.01)
    }

    // MARK: M2 – Löschen während der Rettung

    func testDeletingDuringRescueLeavesNothing() async throws {
        for count in [1, 2] {
            for _ in 0..<count {
                let draft = await recorded(12)
                try Data("kaputt".utf8).write(to: store.audioURL(draft))
            }
            let gate = Gate()
            var slow = store!
            slow.join = { parts, target in
                gate.pass()
                return RescueStore.joinParts(parts, into: target)
            }
            let context = container.mainContext
            let blocked = slow
            let rescue = Task { await Rescue.run(store: blocked, context: context) }
            await wait("setzt zusammen") { gate.hasStarted }
            XCTAssertTrue(deleteEverything())
            gate.open()
            let report = await rescue.value
            XCTAssertEqual(report.rescued, 0)
            XCTAssertEqual(try conversations().count, 0, "\(count) wartende Aufnahmen")
            XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: store.recordings.path), [])
            XCTAssertTrue(store.pending().isEmpty)
        }
    }

    /// „Erneut versuchen“ in der Abschrift, und während der Ton zusammengesetzt wird, löscht man das Gespräch: Die Ansicht muss es
    /// erfahren, sonst liest sie ein gelöschtes Objekt.
    func testDeletingDuringRetryIsReported() async throws {
        let draft = await recorded(12)
        try Data("kaputt".utf8).write(to: store.audioURL(draft))
        let conversation = Conversation.make(from: draft, duration: 12)
        let context = container.mainContext
        context.insert(conversation)
        try context.save()
        let gate = Gate()
        var slow = store!
        slow.join = { parts, target in
            gate.pass()
            return RescueStore.joinParts(parts, into: target)
        }
        let blocked = slow
        let first = Task { await Rescue.retry(conversation, store: blocked, context: context) }
        await wait("setzt zusammen") { gate.hasStarted }
        // Ein zweiter Versuch gleichzeitig: Der Ton ist noch nicht fertig, also wird das auch nicht behauptet.
        let second = await Rescue.retry(conversation, store: store, context: context)
        XCTAssertEqual(second, false)
        XCTAssertTrue(Removal.delete([conversation], store: store, context: context, shared: root.appendingPathComponent("share")))
        gate.open()
        let result = await first.value
        XCTAssertNil(result, "Gelöscht ist nicht „fertig“")
        XCTAssertEqual(try conversations().count, 0)
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.audioURL(draft).path))
    }

    // MARK: M3, M12 – Bezahlseite

    func testReminderComesOnTheDayThePageNames() throws {
        XCTAssertEqual(PlusPlan.reminderDay(trialDays: 7), 5)
        XCTAssertNil(PlusPlan.reminderDay(trialDays: 0))
        let now = Date(timeIntervalSince1970: 1_798_138_800)
        XCTAssertEqual(try XCTUnwrap(PlusPlan.reminderDate(trialDays: 7, from: now)).timeIntervalSince(now), 5 * 86_400)
        // Satz und Mitteilung nennen denselben Kalendertag, zwei Tage vor der Abbuchung.
        let date = try XCTUnwrap(PlusPlan.reminderDate(trialDays: 7, from: now))
        XCTAssertEqual(date, PlusPlan.chargeDay(after: 5, from: now))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: date, to: PlusPlan.chargeDay(after: 7, from: now)).day, 2)
        let day = String(Calendar.current.component(.day, from: date))
        for code in AppLanguageChoice.codes {
            use(code)
            for promise in [Reminders.Promise.sure, .ifAllowed] {
                let text = try XCTUnwrap(PlusPlan.reminderText(trialDays: 7, promise: promise, today: now))
                XCTAssertTrue(text.contains(day), "\(code): \(text)")
                XCTAssertFalse(text.contains("%"), "\(code): \(text)")
            }
            XCTAssertNil(PlusPlan.reminderText(trialDays: 7, promise: .none))
        }
    }

    func testRestoringSaysWhatHappened() {
        XCTAssertEqual(PlusPlan.restoreMessage(.restored), T("me.restore.ok"))
        XCTAssertEqual(PlusPlan.restoreMessage(.notFound), T("me.restore.none"))
        XCTAssertEqual(PlusPlan.restoreMessage(.unreachable), T("me.restore.unreachable"))
        XCTAssertNotEqual(PlusPlan.restoreMessage(.unreachable), PlusPlan.restoreMessage(.notFound))
        XCTAssertNil(PlusPlan.restoreMessage(.cancelled))
    }

    // MARK: M5 – erst gespeichert, dann aufgeräumt

    func testFailedSavingKeepsTheParts() async throws {
        let draft = await recorded(12)
        let conversation = Conversation.make(from: draft, duration: 12)
        container.mainContext.insert(conversation)
        let failed = await Rescue.settle(draft, conversation: conversation, store: store, context: container.mainContext,
                                         save: { _ in throw CocoaError(.fileWriteOutOfSpace) })
        XCTAssertFalse(failed)
        XCTAssertTrue(store.hasParts(draft.id), "Ungespeichert bleibt der Absturzschutz")
        let done = await Rescue.settle(draft, conversation: conversation, store: store, context: container.mainContext)
        XCTAssertTrue(done)
        XCTAssertFalse(store.hasParts(draft.id))
    }

    func testOneRecordingCountsOnce() throws {
        let suite = "wortlaut.tests.once"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let start = Date(timeIntervalSince1970: 1_798_138_800)
        Allowance.note(start, defaults: defaults)
        Allowance.note(start, defaults: defaults)
        XCTAssertEqual(Allowance.logged(defaults: defaults).count, 1)
    }

    // MARK: M6 – geteilte Kopien

    func testSharedCopyGoesWithTheConversation() throws {
        let share = root.appendingPathComponent("share")
        let conversation = Conversation(title: "Arzttermin", segments: [Segment(start: 0, end: 2, text: "Guten Morgen")])
        container.mainContext.insert(conversation)
        try container.mainContext.save()
        let file = try XCTUnwrap(Exporter.file(.txt, conversation: conversation, options: ExportOptions(), base: share))
        XCTAssertEqual(file.lastPathComponent, "Arzttermin.txt")
        XCTAssertTrue(FileManager.default.fileExists(atPath: file.path))
        XCTAssertTrue(Removal.delete([conversation], store: store, context: container.mainContext, shared: share))
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: share.path), [])
    }

    // MARK: M7, K3 – Fassungen und Zusammenfassung

    func testHandCorrectedVersionSurvivesRewriting() {
        func version(_ text: String) -> TranscriptVersion {
            TranscriptVersion(segments: [Segment(start: 0, end: 1, text: text)], gaps: [], languageCode: "de-DE")
        }
        let conversation = Conversation(title: "T", segments: [Segment(start: 0, end: 1, text: "Von Hand korrigiert")])
        conversation.isHandEdited = true
        for number in 1...6 { conversation.replaceTranscript(with: version("Neu \(number)")) }
        XCTAssertEqual(conversation.fullText, "Neu 6")
        XCTAssertNotEqual(conversation.isHandEdited, true)
        XCTAssertLessThanOrEqual(conversation.previousVersions.count, TranscriptVersion.limit)
        XCTAssertEqual(conversation.previousVersions.first?.segments.first?.text, "Neu 5")
        let corrected = conversation.previousVersions.first { $0.isHandEdited == true }
        XCTAssertEqual(corrected?.segments.first?.text, "Von Hand korrigiert")
        if let corrected {
            conversation.replaceTranscript(with: corrected)
            XCTAssertEqual(conversation.fullText, "Von Hand korrigiert")
            XCTAssertEqual(conversation.isHandEdited, true)
        }
    }

    func testVersionOfOlderAppIsStillReadable() throws {
        let conversation = Conversation(title: "T")
        let old = #"{"segments":[{"id":"6B29FC40-CA47-1067-B31D-00DD010662DA","start":0,"end":1,"text":"Früher","marked":false}],"gaps":[],"languageCode":"de-DE"}"#
        conversation.previousData = Data(old.utf8)
        XCTAssertEqual(conversation.previousVersions.map { $0.segments.first?.text }, ["Früher"])
        XCTAssertEqual(TranscriptView.versionTitle(conversation.previousVersions[0], now: .now), T("transcript.version.older"))
    }

    func testSummaryKnowsWhenTheTextChanged() {
        let conversation = Conversation(title: "T", segments: [Segment(start: 0, end: 1, text: "Alt")])
        conversation.summary = "Kurz"
        var named = conversation.segments
        named[0].speaker = "Frau Weber"
        conversation.segments = named
        XCTAssertNotEqual(conversation.isSummaryOutdated, true, "Ein Name ändert den Inhalt nicht")
        named[0].text = "Neu"
        conversation.segments = named
        XCTAssertEqual(conversation.isSummaryOutdated, true)
    }

    // MARK: M8 – Sprachpaket

    func testPackIsOfferedOnlyWhileItIsMissing() {
        XCTAssertTrue(SpeechPack(state: .available).isOffered)
        XCTAssertTrue(SpeechPack(state: .failed).isOffered)
        XCTAssertFalse(SpeechPack(state: .ready).isOffered)
        XCTAssertFalse(SpeechPack().isOffered)
    }

    // MARK: M9 – viele Teilstücke

    func testManyPartsDoNotDoubtAGoodFile() throws {
        let id = UUID()
        var draft = RecordingDraft(id: id, startedAt: .now, languageCode: "de-DE")
        try store.open(draft)
        XCTAssertEqual(store.pending().count, 1)
        let tap = try AudioTap(url: store.audioURL(draft), partsFolder: store.folder(id), partSeconds: 0.1, onLevel: { _, _ in })
        for _ in 0..<400 { tap.handle(FakeInput.tone(0.1, sampleRate: 44_100, channels: 1)) }
        tap.finish()
        draft.elapsed = 40
        draft.isFinished = true
        var strict = store!
        strict.join = { _, _ in XCTFail("Die fertige Datei ist gut, nichts wird neu zusammengesetzt"); return nil }
        guard case .ready(let length, _) = strict.restoreAudio(draft) else { return XCTFail("Die Datei ist vollständig") }
        XCTAssertEqual(length, 40, accuracy: 0.3)

        // Fehlen am Ende wirklich 5 Sekunden, wird der Datei nicht geglaubt.
        try FileManager.default.removeItem(at: store.audioURL(draft))
        let short = try AudioTap(url: store.audioURL(draft), partsFolder: root, onLevel: { _, _ in })
        for _ in 0..<350 { short.handle(FakeInput.tone(0.1, sampleRate: 44_100, channels: 1)) }
        short.finish()
        var failing = store!
        failing.join = { _, _ in nil }
        XCTAssertEqual(failing.restoreAudio(draft), .blocked)
    }

    // MARK: M10 – „Ich“ in jeder Sprache

    func testMeStaysMeAfterChangingTheLanguage() {
        let conversation = Conversation(title: "T", segments: [
            Segment(start: 0, end: 5, text: "a", speaker: "Dr. Brandt"), Segment(start: 5, end: 9, text: "b", speaker: "Ich")])
        let before = Band.make(segments: conversation.segments, duration: 9)
        for code in AppLanguageChoice.codes {
            use(code)
            XCTAssertEqual(Band.make(segments: conversation.segments, duration: 9), before, code)
            XCTAssertEqual(SearchSuggestions.people(in: [conversation.segments]).map(\.name), ["Dr. Brandt"], code)
            XCTAssertEqual(Speaker.display(conversation.segments[1].speaker ?? ""), T("speaker.me"))
            XCTAssertTrue(Speaker.isMe(T("speaker.me")), "\(code): früher gespeicherte Namen werden erkannt")
        }
        use("en")
        XCTAssertTrue(Exporter.plainText(title: "T", date: "", segments: conversation.segments, options: ExportOptions()).contains("Me: b"))
    }

    // MARK: M11 – Tage und Jahre

    func testDaysNameTheYearWhenItIsAnother() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        func day(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
            try XCTUnwrap(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
        }
        let now = try day(2027, 1, 1)
        XCTAssertEqual(DayText.row(now, now: now, calendar: calendar), "Heute")
        XCTAssertEqual(DayText.row(try day(2026, 12, 31), now: now, calendar: calendar), "Gestern")
        let old = DayText.row(try day(2026, 12, 22), now: now, calendar: calendar)
        XCTAssertTrue(old.contains("22. Dezember") && old.contains("2026"), old)
        XCTAssertTrue(DayText.short(try day(2026, 12, 22), now: now, calendar: calendar).contains("2026"))
        let same = DayText.row(try day(2026, 12, 22), now: try day(2026, 12, 28), calendar: calendar)
        XCTAssertFalse(same.contains("2026"), same)
        XCTAssertEqual(same, "Dienstag", "Vor 2 bis 6 Tagen genügt der Wochentag")
        let week = DayText.row(try day(2026, 12, 21), now: try day(2026, 12, 28), calendar: calendar)
        XCTAssertTrue(week.contains("21. Dezember"), "Vor 7 Tagen wäre der Wochentag zweideutig: \(week)")
        XCTAssertEqual(DayText.inline(try day(2026, 12, 31), now: now, calendar: calendar), "gestern")
    }

    // MARK: M13 – kein Geheimnis im Paket

    func testNoProxySecretInTheApp() {
        for key in ["AppSharedSecret", "ProxyBaseURL"] { XCTAssertNil(Bundle.main.object(forInfoDictionaryKey: key), key) }
    }

    // MARK: K1 – Abschreiben im Hintergrund

    private func savedConversation() throws -> Conversation {
        let conversation = Conversation(title: "T", duration: 9, audioFile: UUID().uuidString + ".m4a", segments: [Segment(start: 0, end: 9, text: "Alt")])
        container.mainContext.insert(conversation)
        try container.mainContext.save()
        return conversation
    }

    func testRewritingRunsOnAndReplacesTheText() async throws {
        let conversation = try savedConversation()
        let work = TranscriptWork(transcribe: { _, _, _, progress in
            progress(0.5)
            return Rewrite(segments: [Segment(start: 0, end: 9, text: "Neu")], pieces: [Rewrite.Piece(start: 0, end: 9, state: .text)])
        })
        XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: container.mainContext))
        XCTAssertTrue(work.isRewriting(conversation.id))
        XCTAssertFalse(work.rewrite(conversation, languageCode: "de-DE", context: container.mainContext), "Nur ein Auftrag zur gleichen Zeit")
        await work.finished()
        XCTAssertNil(work.job)
        XCTAssertEqual(conversation.fullText, "Neu")
        XCTAssertEqual(conversation.previousVersions.first?.segments.first?.text, "Alt")
        XCTAssertNil(work.takeMessage(for: conversation.id))
    }

    func testRecordingStopsRewritingAndSaysSo() async throws {
        let conversation = try savedConversation()
        let work = TranscriptWork(transcribe: { _, _, _, _ in
            try await Task.sleep(for: .seconds(30))
            return Rewrite()
        })
        XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: container.mainContext))
        work.recorder(isOpen: true)
        await work.finished()
        XCTAssertNil(work.job)
        XCTAssertFalse(work.rewrite(conversation, languageCode: "de-DE", context: container.mainContext), "Nicht während der Aufnahme")
        work.recorder(isOpen: false)
        XCTAssertEqual(conversation.fullText, "Alt")
        XCTAssertEqual(work.takeMessage(for: conversation.id), T("transcript.redo.stopped"))
        XCTAssertNil(work.takeMessage(for: conversation.id), "Nur einmal")
    }

    func testRewritingIgnoresADeletedConversation() async throws {
        let conversation = try savedConversation()
        let id = conversation.id
        let work = TranscriptWork(transcribe: { _, _, _, _ in
            try await Task.sleep(for: .milliseconds(300))
            return Rewrite(segments: [Segment(start: 0, end: 9, text: "Neu")], pieces: [Rewrite.Piece(start: 0, end: 9, state: .text)])
        })
        XCTAssertTrue(work.rewrite(conversation, languageCode: "de-DE", context: container.mainContext))
        XCTAssertTrue(Removal.delete([conversation], store: store, context: container.mainContext, shared: root.appendingPathComponent("share")))
        await work.finished()
        XCTAssertNil(work.takeMessage(for: id))
        XCTAssertEqual(try conversations().count, 0)
    }

    // MARK: K5, K6 – PDF und Untertitel

    func testPageNumbersFollowTheAppLanguage() throws {
        use("fr")
        let data = Exporter.pdf(title: "T", date: "", summary: nil, segments: [Segment(start: 0, end: 1, text: "Bonjour")], options: ExportOptions())
        let text = try XCTUnwrap(PDFDocument(data: data)?.string)
        XCTAssertTrue(text.contains("Page 1 sur 1"), text)
    }

    /// Das Kennzeichen der Aufgaben ist nur für die App da; im PDF steht die Überschrift.
    func testSharedSummaryShowsNoSign() throws {
        let data = Exporter.pdf(title: "T", date: "", summary: "• Eisen niedrig\nTODO: Termin machen", segments: [Segment(start: 0, end: 1, text: "Hallo")],
                                gaps: [Gap(kind: .text, start: 2, end: 9)], options: ExportOptions())
        let text = try XCTUnwrap(PDFDocument(data: data)?.string)
        XCTAssertFalse(text.contains("TODO"), text)
        for part in ["Eisen niedrig", T("summary.todo"), "Termin machen", "Ein Teil des Gesprächs fehlt"] { XCTAssertTrue(text.contains(part), "\(part): \(text)") }
    }

    func testSubtitlesNameGapsWithoutOverlapping() {
        let segments = [Segment(start: 0, end: 5, text: "Eins"), Segment(start: 5, end: 9, text: "Zwei"), Segment(start: 20, end: 24, text: "Drei")]
        let gaps = [Gap(kind: .interruption, start: 5, missing: 90), Gap(kind: .pause, start: 10, missing: 60), Gap(kind: .crash, start: 24, missing: 10)]
        let captions = Exporter.captions(segments: segments, gaps: gaps, options: ExportOptions())
        XCTAssertEqual(captions.map(\.text), ["Eins", "[\(GapText.title(gaps[0]))]\nZwei", "[\(GapText.title(gaps[1]))]", "Drei", "[\(GapText.title(gaps[2]))]"])
        XCTAssertTrue(zip(captions, captions.dropFirst()).allSatisfy { $0.end <= $1.start + 0.001 })
        XCTAssertTrue(captions.allSatisfy { $0.end > $0.start })
    }

    // MARK: K8, K9 – Mitteilung und Markierungen

    func testStopAlertNamesTheReason() {
        for code in AppLanguageChoice.codes {
            use(code)
            XCTAssertNotEqual(StopReason.storage.body, StopReason.interruption.body)
            XCTAssertFalse(StopReason.storage.body.hasPrefix("rec."), code)
        }
    }

    func testMarksByHandSurviveRewriting() {
        let segments = [Segment(start: 0, end: 5, text: "a", marked: true), Segment(start: 6, end: 9, text: "b")]
        let removed = Marks.toggle(segments[0].id, in: segments, times: [2])
        XCTAssertEqual(removed.times, [])
        XCTAssertFalse(removed.segments[0].marked)
        let added = Marks.toggle(segments[1].id, in: removed.segments, times: removed.times)
        let rewritten = Marks.apply(added.times, to: [Segment(start: 0, end: 5, text: "x"), Segment(start: 6, end: 9, text: "y")])
        XCTAssertEqual(rewritten.map(\.marked), [false, true])
    }
}
