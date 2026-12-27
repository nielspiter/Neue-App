import AVFoundation
import SwiftData
import XCTest
@testable import Wortlaut

/// Nachgebautes Mikrofon: Die Tests schicken Ton hinein, das echte Mikrofon wird nie berührt.
@MainActor
final class FakeInput: AudioInput {
    var onConfigurationChange: (@MainActor () -> Void)?
    var isHealthy = true
    var allowed = true
    /// So viele Startversuche schlagen noch fehl (Mikrofon belegt).
    var failingStarts = 0
    private(set) var starts = 0
    private var handler: (@Sendable (AVAudioPCMBuffer) -> Void)?
    var isRunning: Bool { handler != nil }

    func requestPermission() async -> Bool { allowed }
    func activate() throws {}
    func deactivate() {}
    func start(_ handler: @escaping @Sendable (AVAudioPCMBuffer) -> Void) throws {
        if failingStarts > 0 { failingStarts -= 1; throw CocoaError(.featureUnsupported) }
        starts += 1
        isHealthy = true
        self.handler = handler
    }
    func stop() { handler = nil }

    /// Schickt `seconds` Ton in Stücken von 0,1 s; kommt nichts an, wenn das Mikrofon steht.
    func play(_ seconds: Double, sampleRate: Double = 48_000, channels: AVAudioChannelCount = 1, loudness: Float = 0.3) {
        for _ in 0..<Int((seconds * 10).rounded()) { handler?(Self.tone(0.1, sampleRate: sampleRate, channels: channels, loudness: loudness)) }
    }

    static func tone(_ seconds: Double, sampleRate: Double, channels: AVAudioChannelCount, loudness: Float = 0.3) -> AVAudioPCMBuffer {
        let format = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: sampleRate, channels: channels, interleaved: false)!
        let frames = AVAudioFrameCount(seconds * sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames)!
        buffer.frameLength = frames
        let step: Float = 2 * Float.pi * 440 / Float(sampleRate)
        for channel in 0..<Int(channels) {
            for frame in 0..<Int(frames) { buffer.floatChannelData![channel][frame] = loudness * sin(Float(frame) * step) }
        }
        return buffer
    }
}

final class FakeSession: SpeechSession, @unchecked Sendable {
    let needsRotation = true
    let offset: Double
    let send: @Sendable (RecognitionUpdate) -> Void
    private let lock = NSLock()
    private var received: AVAudioFramePosition = 0
    private var ended = false
    /// Antwort auf `endAudio` (Endergebnis); `nil` = es kommt keins.
    private let onEnd: (@Sendable (FakeSession) -> Void)?
    var seconds: Double { lock.withLock { Double(received) / AudioTap.sampleRate } }

    init(offset: Double, send: @escaping @Sendable (RecognitionUpdate) -> Void, onEnd: (@Sendable (FakeSession) -> Void)?) {
        self.offset = offset
        self.send = send
        self.onEnd = onEnd
    }

    func append(_ buffer: AVAudioPCMBuffer) { lock.withLock { received += AVAudioFramePosition(buffer.frameLength) } }
    /// Die Erkennung wurde um ihr Endergebnis gebeten.
    var isEnded: Bool { lock.withLock { ended } }
    func endAudio() {
        lock.withLock { ended = true }
        onEnd?(self)
    }
    func cancel() {}

    func say(_ text: String, at start: Double = 0, kind: RecognitionUpdate.Kind = .partial) {
        let words = text.split(separator: " ").enumerated().map { index, part in
            Word(text: String(part), start: offset + start + Double(index) * 0.3, end: offset + start + Double(index) * 0.3 + 0.25)
        }
        send(RecognitionUpdate(words: words, kind: kind))
    }
}

@MainActor
final class FakeSpeech: SpeechEngine {
    var allowed = true
    var supported = true
    private(set) var sessions: [FakeSession] = []
    var onEnd: (@Sendable (FakeSession) -> Void)?
    var onStart: ((FakeSession, Int) -> Void)?

    func authorize() async -> Bool { allowed }
    func prepare(languageCode: String) async -> Bool { supported }
    func makeSession(offset: Double, onUpdate: @escaping @Sendable (RecognitionUpdate) -> Void) -> (any SpeechSession)? {
        let session = FakeSession(offset: offset, send: onUpdate, onEnd: onEnd)
        sessions.append(session)
        onStart?(session, sessions.count)
        return session
    }
}

@MainActor
final class FakeAlerts: StopAlerts {
    private(set) var scheduled: [Double] = []
    private(set) var cancels = 0
    private(set) var reasons: [StopReason] = []
    func schedule(after seconds: Double, reason: StopReason) { scheduled.append(seconds); reasons.append(reason) }
    func cancel() { cancels += 1 }
}

@MainActor
final class RecorderTests: XCTestCase {
    private var input: FakeInput!
    private var speech: FakeSpeech!
    private var alerts: FakeAlerts!
    private var store: RescueStore!
    private var root: URL!

    override func setUp() async throws {
        input = FakeInput()
        speech = FakeSpeech()
        alerts = FakeAlerts()
        root = FileManager.default.temporaryDirectory.appendingPathComponent("rec-" + UUID().uuidString)
        store = RescueStore(base: root.appendingPathComponent("Rescue"), recordings: root.appendingPathComponent("Recordings"))
        try FileManager.default.createDirectory(at: store.recordings, withIntermediateDirectories: true)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func recorder(_ change: (inout Recorder.Timing) -> Void = { _ in }) -> Recorder {
        var timing = Recorder.Timing(final: 0.4, resumeDelays: [0, 0.05, 0.05], quietBase: 0.01, quietMax: 0.05, draftEvery: 0.1, tick: 0.05,
                                     silenceOfInput: 60, settle: 0.02)
        change(&timing)
        return Recorder(languageCode: "de-DE", input: input, speech: speech, store: store, alerts: alerts, timing: timing)
    }

    private func wait(_ what: String, seconds: Double = 5, until condition: () -> Bool, line: UInt = #line) async {
        let end = Date.now.addingTimeInterval(seconds)
        while !condition(), Date.now < end { try? await Task.sleep(for: .milliseconds(10)) }
        XCTAssertTrue(condition(), what, line: line)
    }

    private func text(_ segments: [Segment]) -> String { segments.map(\.text).joined(separator: " ") }

    private func interrupt(_ type: AVAudioSession.InterruptionType) {
        NotificationCenter.default.post(name: AVAudioSession.interruptionNotification, object: nil,
                                        userInfo: [AVAudioSessionInterruptionTypeKey: type.rawValue])
    }

    // P1: Anruf → „Unterbrochen“, danach von selbst weiter; die Datei enthält auch den Ton danach.
    func testCallInterruptsAndContinues() async throws {
        let recorder = recorder()
        await recorder.start()
        XCTAssertEqual(recorder.phase, .recording)
        input.play(2)
        interrupt(.began)
        await wait("unterbrochen") { recorder.phase == .interrupted }
        XCTAssertFalse(input.isRunning)
        XCTAssertEqual(alerts.scheduled, [60])
        XCTAssertEqual(alerts.reasons, [.interruption])
        interrupt(.ended)
        await wait("läuft wieder") { recorder.phase == .recording }
        XCTAssertGreaterThan(alerts.cancels, 0)
        input.play(3)
        await wait("Zeit läuft") { recorder.elapsed > 4.8 }
        await recorder.stop()
        XCTAssertEqual(RescueStore.length(of: store.audioURL(recorder.draft)) ?? 0, 5, accuracy: 0.3)
    }

    // P1: Bleibt das Mikrofon belegt, kommt eine Mitteilung; zurück in der App geht es weiter.
    func testBlockedMicrophoneNotifiesAndResumesInFront() async {
        let recorder = recorder()
        await recorder.start()
        interrupt(.began)
        await wait("unterbrochen") { recorder.phase == .interrupted }
        input.failingStarts = 3
        interrupt(.ended)
        await wait("Mitteilung") { self.alerts.scheduled == [60, 1] }
        XCTAssertEqual(recorder.phase, .interrupted)
        recorder.appBecameActive()
        await wait("läuft wieder") { recorder.phase == .recording }
        await recorder.stop()
    }

    // P1: Kopfhörer an: anderes Tonformat, dieselbe Datei.
    func testHeadsetChangeRestartsMicrophone() async {
        let recorder = recorder()
        await recorder.start()
        input.play(1)
        input.isHealthy = false
        NotificationCenter.default.post(name: AVAudioSession.routeChangeNotification, object: nil,
                                        userInfo: [AVAudioSessionRouteChangeReasonKey: AVAudioSession.RouteChangeReason.newDeviceAvailable.rawValue])
        await wait("neu gestartet") { self.input.starts == 2 }
        XCTAssertEqual(recorder.phase, .recording)
        input.play(2, sampleRate: 16_000, channels: 2)
        await wait("Ton kommt an") { recorder.elapsed > 2.8 }
        await recorder.stop()
        XCTAssertEqual(RescueStore.length(of: store.audioURL(recorder.draft)) ?? 0, 3, accuracy: 0.3)
    }

    // P2: Fünfmal „keine Sprache“, dann Wörter → die Wörter erscheinen.
    func testSilenceDoesNotEndTheTranscript() async {
        speech.onStart = { session, number in
            if number <= 5 { session.send(RecognitionUpdate(words: [], kind: .noSpeech)) }
        }
        let recorder = recorder()
        await recorder.start()
        await wait("sechste Erkennung") { self.speech.sessions.count == 6 }
        XCTAssertEqual(recorder.transcription, .on)
        speech.sessions[5].say("Jetzt spricht jemand")
        await wait("Text da") { recorder.liveText == "Jetzt spricht jemand" }
        await recorder.stop()
        XCTAssertEqual(text(recorder.segments), "Jetzt spricht jemand")
    }

    // P2: In der Pause startet keine Erkennung.
    func testNoRecognitionWhilePaused() async {
        let recorder = recorder()
        await recorder.start()
        recorder.pause()
        let count = speech.sessions.count
        speech.sessions.last?.send(RecognitionUpdate(words: [], kind: .noSpeech))
        try? await Task.sleep(for: .milliseconds(600))
        XCTAssertEqual(speech.sessions.count, count)
        recorder.resume()
        await wait("wieder da") { self.speech.sessions.count == count + 1 }
        await recorder.stop()
    }

    // P2: Ton während der Wartezeit bekommt die nächste Erkennung nachgereicht.
    func testAudioBetweenRecognitionsIsNotLost() async {
        let recorder = recorder { $0.quietBase = 0.3; $0.quietMax = 0.3 }
        await recorder.start()
        input.play(1)
        speech.sessions[0].send(RecognitionUpdate(words: [], kind: .noSpeech))
        try? await Task.sleep(for: .milliseconds(50))
        input.play(2)
        await wait("zweite Erkennung") { self.speech.sessions.count == 2 }
        XCTAssertEqual(speech.sessions[1].seconds, 2, accuracy: 0.05)
        XCTAssertEqual(speech.sessions[1].offset, 1, accuracy: 0.05)
        await recorder.stop()
    }

    // P3: Stopp wartet auf das Endergebnis.
    func testStopWaitsForLastWords() async {
        speech.onEnd = { session in
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.15) { session.say("Der letzte Satz ist vollständig", kind: .final) }
        }
        let recorder = recorder()
        await recorder.start()
        input.play(1)
        speech.sessions[0].say("Der letzte")
        await recorder.stop()
        XCTAssertEqual(text(recorder.segments), "Der letzte Satz ist vollständig")
    }

    /// Nach Stille wartet die Erkennung kurz auf ihren Neustart. Kommt in dieser Zeit ein Wort, dann eine Pause oder ein Anruf und dann
    /// „Stopp“, ist der Ton nur aufgehoben: Er wird noch abgeschrieben.
    func testWordsBeforeAPauseAreNotLostAtStop() async {
        for isCall in [false, true] {
            input = FakeInput()
            speech = FakeSpeech()
            let recorder = recorder { $0.quietBase = 5; $0.quietMax = 5; $0.resumeDelays = [60] }
            await recorder.start()
            input.play(1)
            speech.sessions[0].send(RecognitionUpdate(words: [], kind: .noSpeech))
            try? await Task.sleep(for: .milliseconds(50))
            input.play(1)
            speech.onEnd = { session in session.say("Auf Wiedersehen", kind: .final) }
            if isCall { interrupt(.began) } else { recorder.pause() }
            await wait("angehalten") { recorder.phase == (isCall ? .interrupted : .paused) }
            await recorder.stop()
            XCTAssertEqual(text(recorder.segments), "Auf Wiedersehen", isCall ? "Anruf" : "Pause")
            XCTAssertEqual(speech.sessions.count, 2)
            XCTAssertEqual(speech.sessions.last?.seconds ?? 0, 1, accuracy: 0.05)
        }
    }

    /// Wechselt die Erkennung gerade, als „Stopp“ kommt, fehlt der Ton seit dem Wechsel nicht.
    func testWordsDuringAHandoverAreNotLostAtStop() async {
        let recorder = recorder { $0.rotateAfter = 0.5; $0.rotateLatest = 1.5; $0.final = 2 }
        // Die erste Erkennung antwortet nicht mehr; jede spätere mit Ton nennt den Abschied. So ist gleich, ob „Stopp“ noch in den
        // Wechsel fällt oder der Rechner so langsam ist, dass die nächste Erkennung schon läuft.
        speech.onEnd = { session in
            if session.offset > 0, session.seconds > 0.5 { session.say("Auf Wiedersehen", kind: .final) }
        }
        await recorder.start()
        let first = speech.sessions[0]
        input.play(2)
        first.say("Guten Morgen")
        await wait("Wechsel") { first.isEnded && (text(recorder.segments) + recorder.liveText).contains("Guten Morgen") }
        input.play(1)
        await recorder.stop()
        XCTAssertEqual(text(recorder.segments), "Guten Morgen Auf Wiedersehen")
    }

    // P3: Verspätete Meldungen einer alten Erkennung zählen nicht doppelt.
    func testLateUpdatesOfOldRecognitionAreIgnored() async {
        let recorder = recorder()
        await recorder.start()
        let old = speech.sessions[0]
        old.say("Guten Morgen", kind: .final)
        await wait("neue Erkennung") { self.speech.sessions.count == 2 }
        old.say("Guten Morgen noch einmal")
        speech.sessions[1].say("zusammen", at: 0.7)
        await wait("Text") { recorder.liveText == "zusammen" }
        await recorder.stop()
        XCTAssertEqual(text(recorder.segments), "Guten Morgen zusammen")
    }

    func testUnsupportedLanguageStillRecordsAudio() async {
        speech.supported = false
        let recorder = recorder()
        await recorder.start()
        XCTAssertEqual(recorder.transcription, .unsupported)
        input.play(2)
        await recorder.stop()
        XCTAssertEqual(speech.sessions.count, 0)
        XCTAssertEqual(RescueStore.length(of: store.audioURL(recorder.draft)) ?? 0, 2, accuracy: 0.3)
    }

    func testDeniedMicrophoneIsReported() async {
        input.allowed = false
        let recorder = recorder()
        await recorder.start()
        XCTAssertEqual(recorder.phase, .failed(.microphone))
        XCTAssertTrue(store.pending().isEmpty)
    }

    func testDiscardLeavesNothingBehind() async {
        let recorder = recorder()
        await recorder.start()
        input.play(1)
        await recorder.discard()
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.audioURL(recorder.draft).path))
        XCTAssertTrue(store.pending().isEmpty)
    }

    // P4: App stirbt mitten in der Aufnahme → nach dem Neustart ist das Gespräch mit Ton, Text und Markierung da.
    func testCrashedRecordingIsRescued() async throws {
        let recorder = recorder()
        await recorder.start()
        input.play(25)
        speech.sessions[0].say("Die Blutwerte sind gut", at: 3)
        await wait("Text") { !recorder.liveText.isEmpty && recorder.elapsed > 24 }
        recorder.mark()
        await wait("Zwischenstand") { self.store.pending().first?.marks.count == 1 }

        // Zustand auf der Platte wie bei einem Absturz: Kopie, während alle Dateien noch offen sind.
        let copy = root.appendingPathComponent("Absturz")
        try FileManager.default.createDirectory(at: copy, withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: store.base, to: copy.appendingPathComponent("Rescue"))
        try FileManager.default.copyItem(at: store.recordings, to: copy.appendingPathComponent("Recordings"))
        let crashed = RescueStore(base: copy.appendingPathComponent("Rescue"), recordings: copy.appendingPathComponent("Recordings"))
        XCTAssertNil(RescueStore.length(of: crashed.audioURL(recorder.draft)).flatMap { $0 > 1 ? $0 : nil }, "Die offene Datei ist unlesbar")

        let container = try ModelContainer(for: Conversation.self, Folder.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let report = await Rescue.run(store: crashed, context: container.mainContext)
        XCTAssertEqual(report, Rescue.Report(rescued: 1, waiting: 0, lost: 0))
        let rescued = try XCTUnwrap(container.mainContext.fetch(FetchDescriptor<Conversation>()).first)
        XCTAssertGreaterThanOrEqual(rescued.duration, 19.5)
        XCTAssertEqual(RescueStore.length(of: crashed.audioURL(recorder.draft)) ?? 0, rescued.duration, accuracy: 0.1)
        XCTAssertEqual(rescued.fullText, "Die Blutwerte sind gut")
        XCTAssertEqual(rescued.markedCount, 1)
        XCTAssertEqual(rescued.gaps.last?.kind, .crash, "Das offene Ende steht in der Abschrift")
        XCTAssertTrue(crashed.pending().isEmpty)
        let again = await Rescue.run(store: crashed, context: container.mainContext)
        XCTAssertEqual(again, Rescue.Report())
        await recorder.stop()
    }

    // P6: Aus der Tondatei entsteht eine neue Abschrift, Stück für Stück mit richtigen Zeiten.
    func testFileIsTranscribedAgain() async throws {
        let recorder = recorder()
        await recorder.start()
        input.play(12)
        await recorder.stop()
        speech = FakeSpeech()
        speech.onEnd = { session in session.say("Stück ab \(Int(session.offset.rounded()))", kind: .final) }
        var shares: [Double] = []
        let result = try await FileTranscriber.run(url: store.audioURL(recorder.draft), languageCode: "de-DE", speech: speech,
                                                     pieceSeconds: 1, finalTimeout: 2) { shares.append($0) }
        XCTAssertEqual(speech.sessions.count, 2)
        XCTAssertEqual(result.segments.map(\.text), ["Stück ab 0", "Stück ab 11"])
        XCTAssertTrue(result.isComplete)
        XCTAssertEqual(speech.sessions.reduce(0) { $0 + $1.seconds }, 12, accuracy: 0.4)
        XCTAssertEqual(shares.last ?? 0, 1, accuracy: 0.01)
    }

    func testFileTranscriptionReportsMissingLanguage() async {
        speech.supported = false
        do {
            _ = try await FileTranscriber.run(url: root, languageCode: "xx", speech: speech)
            XCTFail("Fehler erwartet")
        } catch {
            XCTAssertEqual(error as? FileTranscriber.Failure, .unsupported)
        }
    }
}
