import AVFoundation
import Observation
import UserNotifications

/// Nimmt den Ton auf und schreibt gleichzeitig **auf dem Gerät** ab. Ist die Sprache nicht ohne Internet verfügbar,
/// wird trotzdem aufgenommen, aber nicht abgeschrieben (ehrlicher Hinweis).
///
/// Lange Gespräche: Anruf, Siri oder ein Kopfhörer-Wechsel halten nur kurz an, danach geht es von selbst weiter.
/// Stille beendet die Abschrift nicht. Alle paar Sekunden wird der Zwischenstand gesichert (`RescueStore`).
@MainActor
@Observable
final class Recorder {
    enum Phase: Equatable { case idle, preparing, recording, paused, interrupted, finishing, finished, failed(Failure) }
    enum Failure: Equatable { case microphone, start, space }
    enum Transcription: Equatable {
        case on
        /// Das iPhone kann diese Sprache nicht ohne Internet abschreiben.
        case unsupported
        /// Spracherkennung in den Einstellungen nicht erlaubt.
        case notAllowed
        /// Die Erkennung meldet wiederholt Fehler; es wird weiter versucht.
        case stalled
    }

    /// Wartezeiten; in Tests verkürzt.
    struct Timing {
        /// So lange wartet Stopp auf die letzten Wörter.
        var final: Double = 3
        var resumeDelays: [Double] = [0, 0.5, 1, 2, 4]
        var quietBase: Double = 0.5
        var quietMax: Double = 8
        var draftEvery: Double = 10
        var tick: Double = 2
        /// Kommt so lange kein Ton an, wird das Mikrofon neu gestartet.
        var silenceOfInput: Double = 5
        var settle: Double = 0.2
        /// So lange nach einer Unterbrechung wird „Weiter aufnehmen“ angeboten, falls das System deren Ende nicht meldet.
        var offerResume: Double = 20
        /// Neustart der Erkennung: ab hier in der nächsten Sprechpause, spätestens am zweiten Wert.
        var rotateAfter: Double = 55
        var rotateLatest: Double = 240
        /// Weniger freier Speicher (Bytes): anhalten, solange sich die Tondatei noch ordentlich abschließen lässt.
        var reserve: Int64 = 20_000_000
    }

    private(set) var phase: Phase = .idle
    /// Aufgenommene Sekunden (ohne Pausen).
    private(set) var elapsed: Double = 0
    /// Pegel 0…1 der letzten Sekunden (für die Anzeige).
    private(set) var levels: [Float] = Array(repeating: 0, count: 40)
    /// Fertige Absätze und der Satz, der gerade erkannt wird.
    private(set) var segments: [Segment] = []
    private(set) var liveText = ""
    /// Zeitpunkte der Markierungen (Sekunden).
    private(set) var marks: [Double] = []
    /// Stellen, an denen Ton oder Text fehlt.
    private(set) var gaps: [Gap] = []
    private(set) var transcription: Transcription = .on
    /// Der Speicher ist voll: Die Aufnahme hält an, alles bis hierher ist gesichert.
    private(set) var storageFull = false
    /// Von selbst ging es nicht weiter: „Weiter aufnehmen“ anbieten.
    private(set) var offersResume = false
    private(set) var draft: RecordingDraft
    let languageCode: String

    @ObservationIgnored private let input: any AudioInput
    @ObservationIgnored private let speech: any SpeechEngine
    @ObservationIgnored private let store: RescueStore
    @ObservationIgnored private let alerts: any StopAlerts
    /// Anzeige außerhalb der App (Sperrbildschirm); `nil` = keine.
    @ObservationIgnored private let display: (any RecordingDisplay)?
    @ObservationIgnored private let timing: Timing
    @ObservationIgnored private var tap: AudioTap?
    @ObservationIgnored private var assembler = TranscriptAssembler()
    @ObservationIgnored private var session: (any SpeechSession)?
    /// Kennung der laufenden Erkennung; verspätete Meldungen älterer werden verworfen.
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var sessionStart: Double = 0
    @ObservationIgnored private var isEnding = false
    @ObservationIgnored private var quietRounds = 0
    @ObservationIgnored private var failures = 0
    @ObservationIgnored private var restartTask: Task<Void, Never>?
    @ObservationIgnored private var resumeTask: Task<Void, Never>?
    @ObservationIgnored private var offerTask: Task<Void, Never>?
    @ObservationIgnored private var settleTask: Task<Void, Never>?
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var lastSound = Date.now
    @ObservationIgnored private var coverage = TextCoverage()
    /// Seit wann und warum gerade kein Ton aufgenommen wird.
    @ObservationIgnored private var halted: (kind: Gap.Kind, since: Date)?
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let freeBytes: () -> Int64?
    @ObservationIgnored private let write: AudioTap.Write

    init(languageCode: String = Recorder.preferredLanguage, input: (any AudioInput)? = nil, speech: (any SpeechEngine)? = nil,
         store: RescueStore = .standard, alerts: (any StopAlerts)? = nil, display: (any RecordingDisplay)? = nil, timing: Timing = Timing(),
         now: @escaping () -> Date = { .now }, freeBytes: @escaping () -> Int64? = { Storage.freeBytes() },
         write: @escaping AudioTap.Write = { try $0.write(from: $1) }) {
        self.languageCode = languageCode
        self.input = input ?? MicrophoneInput()
        self.speech = speech ?? SystemSpeech()
        self.store = store
        self.alerts = alerts ?? SystemStopAlerts()
        self.display = display
        self.timing = timing
        self.now = now
        self.freeBytes = freeBytes
        self.write = write
        draft = RecordingDraft(id: UUID(), startedAt: .now, languageCode: languageCode)
    }

    /// Sprache der Erkennung: Einstellung „Ich“ oder Sprache des iPhones.
    nonisolated static var preferredLanguage: String {
        language(saved: UserDefaults.standard.string(forKey: "wortlaut.language"), device: Locale.current.identifier)
    }

    nonisolated static func language(saved: String?, device: String) -> String {
        if let saved, !saved.isEmpty { return saved }
        let id = device.replacingOccurrences(of: "_", with: "-")
        let fallback = ["en": "en-GB", "fr": "fr-FR", "es": "es-ES", "it": "it-IT", "pt": "pt-PT", "nl": "nl-NL", "pl": "pl-PL", "tr": "tr-TR"]
        if id.hasPrefix("de") { return id.hasPrefix("de-AT") ? "de-AT" : id.hasPrefix("de-CH") ? "de-CH" : "de-DE" }
        if id.hasPrefix("en-US") { return "en-US" }
        return fallback[String(id.prefix(2))] ?? "de-DE"
    }

    var isActive: Bool { phase == .recording || phase == .paused || phase == .interrupted }

    /// Nur für Bildschirmfotos (`-shotRecord YES`): zeigt eine laufende Beispiel-Aufnahme ohne Mikrofon.
    /// `-shotState full|call` zeigt sie angehalten.
    static func demo() -> Recorder {
        let recorder = Recorder()
        recorder.isDemo = true
        recorder.phase = .recording
        recorder.elapsed = 374
        // In Schritten: Als eine Zeile ist es dem Übersetzer auf langsamen Macs zu viel.
        recorder.levels = (0..<40).map { (index: Int) -> Float in
            let step = Double(index)
            let wave: Double = sin(step * 0.9) * cos(step * 0.23)
            return Float(0.2 + 0.7 * abs(wave))
        }
        let spoken = DemoData.appointment().filter { $0.start < 374 }
        recorder.segments = spoken.dropLast().map { Segment(start: $0.start, end: $0.end, text: $0.text) }
        // Der letzte Satz entsteht gerade.
        recorder.liveText = (spoken.last?.text ?? "").split(separator: " ").dropLast(4).joined(separator: " ")
        recorder.marks = [126]
        switch UserDefaults.standard.string(forKey: "shotState") {
        case "full": recorder.phase = .interrupted; recorder.storageFull = true; recorder.offersResume = true
        case "call": recorder.phase = .interrupted
        #if DEBUG
        case "noSpeech":
            // Spracherkennung nicht erlaubt: nur Ton.
            recorder.transcription = .notAllowed
            recorder.segments = []
            recorder.liveText = ""
            recorder.marks = []
        #endif
        default: break
        }
        return recorder
    }

    @ObservationIgnored private(set) var isDemo = false

    // MARK: Ablauf

    func start() async {
        guard phase == .idle, !isDemo else { return }
        phase = .preparing
        let micAllowed = await input.requestPermission()
        // Wurde in der Zwischenzeit Stopp oder Verwerfen getippt, nicht mehr starten.
        guard phase == .preparing else { return }
        guard micAllowed else { phase = .failed(.microphone); return }
        let speechAllowed = await speech.authorize()
        guard phase == .preparing else { return }
        if speechAllowed {
            transcription = await speech.prepare(languageCode: languageCode) ? .on : .unsupported
            guard phase == .preparing else { return }
        } else {
            transcription = .notAllowed
        }
        if let free = freeBytes(), free > 0, free < 50_000_000 { phase = .failed(.space); return }
        do {
            draft.startedAt = .now
            try input.activate()
            try store.open(draft)
            let tap = try AudioTap(url: store.audioURL(draft), partsFolder: store.folder(draft.id), write: write, onLevel: { [weak self] level, seconds in
                onMain { self?.update(level: level, seconds: seconds) }
            }, onFailure: { [weak self] in
                onMain { self?.handleFullStorage() }
            })
            self.tap = tap
            input.onConfigurationChange = { [weak self] in self?.inputMayHaveChanged() }
            try input.start { tap.handle($0) }
            lastSound = now()
            phase = .recording
            updateDisplay()
            observeSystem()
            startTicker()
            startSession()
        } catch {
            tearDown()
            store.clear(draft.id)
            try? FileManager.default.removeItem(at: store.audioURL(draft))
            phase = .failed(.start)
        }
    }

    func pause() {
        guard phase == .recording else { return }
        phase = .paused
        halt(.pause)
        updateDisplay()
    }

    /// Weiter nach Pause oder Unterbrechung. Ist das Mikrofon noch belegt, bleibt es angehalten.
    func resume() {
        guard phase == .paused || phase == .interrupted else { return }
        resumeTask?.cancel()
        if !tryToContinue() {
            phase = .interrupted
            offersResume = true
            updateDisplay()
        }
    }

    /// Sperrbildschirm und Dynamic Island zeigen denselben Zustand wie die Aufnahme-Seite. Hier und nicht in der Ansicht, weil
    /// iOS Ansichten im Hintergrund nicht neu zeichnet.
    private func updateDisplay() {
        switch phase {
        case .recording: display?.show(.running, elapsed: elapsed)
        case .paused: display?.show(.paused, elapsed: elapsed)
        case .interrupted: display?.show(.interrupted, elapsed: elapsed)
        default: display?.end()
        }
    }

    func mark() {
        guard isActive else { return }
        marks.append(elapsed)
        if !isDemo { saveDraft() }
    }

    /// Beendet die Aufnahme, wartet kurz auf die letzten Wörter und liefert die fertigen Absätze.
    @discardableResult
    func stop(waitsForWords: Bool = true) async -> [Segment] {
        guard isActive || phase == .preparing else { return segments }
        guard phase != .preparing, !isDemo else { phase = .finished; return segments }
        phase = .finishing
        updateDisplay()
        input.stop()
        restartTask?.cancel()
        if waitsForWords { await transcribeRest() }
        closeSession()
        tearDown()
        assembler.commitPending()
        // Hört die Aufnahme während einer Unterbrechung auf, fehlt der Rest bis jetzt. Eine eigene Pause am Ende nicht.
        if halted?.kind == .pause { halted = nil }
        closeHalt()
        noteMissingText(before: elapsed)
        segments = Marks.apply(marks, to: assembler.segments)
        liveText = ""
        draft.isFinished = true
        saveDraft()
        phase = .finished
        return segments
    }

    /// Lässt am Ende auch den Ton abschreiben, der gerade nur aufgehoben ist: nach Stille, beim Wechsel der Erkennung, oder wenn vor
    /// ihrem Neustart eine Pause oder ein Anruf kam. Höchstens zwei Runden: die laufende Erkennung und eine für den Rest.
    private func transcribeRest() async {
        for _ in 0..<2 {
            if session == nil {
                guard tap?.hasBacklog == true else { return }
                startSession(isLast: true)
            }
            guard session != nil else { return }
            endSession()
            let limit = Date.now.addingTimeInterval(timing.final + 0.2)
            while session != nil, Date.now < limit { try? await Task.sleep(for: .milliseconds(30)) }
            closeSession()
        }
    }

    /// Aufnahme verwerfen (Ton und Zwischenstand löschen).
    func discard() async {
        await stop(waitsForWords: false)
        try? FileManager.default.removeItem(at: store.audioURL(draft))
        store.clear(draft.id)
    }

    /// Die App ist wieder vorn: Eine angehaltene Aufnahme sofort fortsetzen.
    func appBecameActive() {
        guard phase == .interrupted, !storageFull else { return }
        continueWhenPossible()
    }

    private func tearDown() {
        [restartTask, resumeTask, offerTask, settleTask, ticker].forEach { $0?.cancel() }
        observers.forEach { NotificationCenter.default.removeObserver($0) }
        observers = []
        input.onConfigurationChange = nil
        input.stop()
        tap?.finish()
        input.deactivate()
        alerts.cancel()
    }

    /// Hält Ton und Erkennung an; alles bis hierher wird gesichert.
    private func halt(_ kind: Gap.Kind, since: Date? = nil) {
        if halted == nil { halted = (kind, since ?? now()) }
        input.stop()
        restartTask?.cancel()
        endSession()
        tap?.closePart()
        saveDraft()
    }

    /// Es geht weiter: Was in der Zwischenzeit nicht aufgenommen wurde, steht als Lücke im Gespräch.
    private func closeHalt() {
        guard let halted else { return }
        self.halted = nil
        noteMissingAudio(halted.kind, since: halted.since)
    }

    private func noteMissingAudio(_ kind: Gap.Kind, since: Date) {
        let missing = now().timeIntervalSince(since)
        guard missing >= (kind == .pause ? 5 : 1.5) else { return }
        Gap.add(Gap(kind: kind, start: elapsed, missing: missing), to: &gaps)
    }

    /// Hörbarer Ton ohne Text: Diese Stelle lässt sich später nachholen.
    private func noteMissingText(before seconds: Double) {
        guard transcription == .on || transcription == .stalled else { return }
        if let gap = coverage.gap(before: seconds) { Gap.add(gap, to: &gaps) }
        coverage.cover(until: seconds)
    }

    @discardableResult
    private func tryToContinue() -> Bool {
        guard let tap else { return false }
        do {
            try input.activate()
            try input.start { tap.handle($0) }
        } catch {
            input.stop()
            return false
        }
        storageFull = false
        offersResume = false
        offerTask?.cancel()
        tap.forgetFailure()
        closeHalt()
        lastSound = now()
        phase = .recording
        updateDisplay()
        alerts.cancel()
        startSession()
        return true
    }

    // MARK: Unterbrechungen

    private func observeSystem() {
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: nil) { [weak self] note in
                let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                let type = raw.flatMap(AVAudioSession.InterruptionType.init(rawValue:))
                onMain {
                    switch type {
                    case .began: self?.interruptionBegan()
                    case .ended: self?.interruptionEnded()
                    default: break
                    }
                }
            },
            center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: nil) { [weak self] note in
                let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                let reason = raw.flatMap(AVAudioSession.RouteChangeReason.init(rawValue:))
                guard reason == .newDeviceAvailable || reason == .oldDeviceUnavailable || reason == .routeConfigurationChange else { return }
                onMain { self?.inputMayHaveChanged() }
            },
            center.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: nil) { [weak self] _ in
                onMain { self?.interruptionBegan(); self?.interruptionEnded() }
            }
        ]
    }

    /// Anruf, Siri, Wecker: anhalten und sichern. Die Mitteilung kommt nur, wenn es nicht von selbst weitergeht.
    private func interruptionBegan(since: Date? = nil) {
        guard phase == .recording else { return }
        phase = .interrupted
        halt(.interruption, since: since)
        updateDisplay()
        offersResume = false
        offerTask?.cancel()
        offerTask = Task { [weak self, timing] in
            try? await Task.sleep(for: .seconds(timing.offerResume))
            guard !Task.isCancelled, let self, self.phase == .interrupted else { return }
            self.offersResume = true
        }
        alerts.schedule(after: 60, reason: .interruption)
    }

    /// Steht die Aufnahme, weil der Speicher voll ist, setzt auch ein beendeter Anruf sie nicht von selbst fort.
    private func interruptionEnded() {
        guard phase == .interrupted, !storageFull else { return }
        continueWhenPossible()
    }

    private func continueWhenPossible() {
        resumeTask?.cancel()
        resumeTask = Task { [weak self, timing] in
            for delay in timing.resumeDelays {
                if delay > 0 { try? await Task.sleep(for: .seconds(delay)) }
                guard !Task.isCancelled, let self, self.phase == .interrupted else { return }
                if self.tryToContinue() { return }
            }
            guard !Task.isCancelled, let self, self.phase == .interrupted else { return }
            self.offersResume = true
            self.alerts.schedule(after: 1, reason: .interruption)
        }
    }

    /// Kopfhörer an oder ab: kurz abwarten (meist kommen mehrere Meldungen) und das Mikrofon neu starten, wenn es steht.
    private func inputMayHaveChanged() {
        settleTask?.cancel()
        settleTask = Task { [weak self, timing] in
            try? await Task.sleep(for: .seconds(timing.settle))
            guard !Task.isCancelled, let self, self.phase == .recording, !self.input.isHealthy else { return }
            self.restartInput()
        }
    }

    private func restartInput() {
        guard phase == .recording, let tap else { return }
        let silentSince = lastSound
        do {
            try input.start { tap.handle($0) }
            noteMissingAudio(.interruption, since: silentSince)
            lastSound = now()
        } catch {
            interruptionBegan(since: silentSince)
            continueWhenPossible()
        }
    }

    private func handleFullStorage() {
        guard phase == .recording else { return }
        storageFull = true
        phase = .interrupted
        halt(.storage)
        updateDisplay()
        offersResume = true
        alerts.schedule(after: 1, reason: .storage)
    }

    // MARK: Zwischenstand

    private func startTicker() {
        ticker = Task { [weak self, timing] in
            var lastDraft = Date.now
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(timing.tick))
                guard !Task.isCancelled, let self else { return }
                guard self.phase == .recording else { continue }
                self.updateDisplay()
                if Date.now.timeIntervalSince(lastDraft) >= timing.draftEvery {
                    lastDraft = .now
                    self.saveDraft()
                }
                if let free = self.freeBytes(), free > 0, free < timing.reserve { self.handleFullStorage(); continue }
                if self.now().timeIntervalSince(self.lastSound) >= timing.silenceOfInput { self.restartInput() }
            }
        }
    }

    private func saveDraft() {
        draft.elapsed = elapsed
        draft.segments = assembler.snapshot
        draft.marks = marks
        // Auch was gerade noch ohne Text ist, soll nach einem Absturz sichtbar sein.
        draft.gaps = gaps + [phase == .recording ? coverage.gap(before: elapsed) : nil].compactMap { $0 }
        store.save(draft)
    }

    // MARK: Erkennung

    /// `isLast`: Die Aufnahme ist zu Ende, nur der aufgehobene Ton fehlt noch.
    private func startSession(isLast: Bool = false) {
        guard transcription == .on || transcription == .stalled, phase == .recording || isLast, session == nil, let tap else { return }
        restartTask?.cancel()
        generation += 1
        let mine = generation
        assembler.beginTask()
        let offset = tap.beginHandover()
        guard let new = speech.makeSession(offset: offset, onUpdate: { [weak self] update in
            onMain { self?.handle(update, from: mine) }
        }) else {
            tap.detach()
            transcription = .stalled
            startSession(after: timing.quietMax)
            return
        }
        noteMissingText(before: offset)
        session = new
        sessionStart = offset
        isEnding = false
        tap.attach(new)
    }

    private func startSession(after delay: Double) {
        restartTask?.cancel()
        guard delay > 0 else { startSession(); return }
        restartTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(delay))
            guard !Task.isCancelled else { return }
            self?.startSession()
        }
    }

    private func handle(_ update: RecognitionUpdate, from sender: Int) {
        guard sender == generation, let session else { return }
        if !update.words.isEmpty {
            quietRounds = 0
            failures = 0
            transcription = .on
            if update.kind == .chunk {
                assembler.commitChunk(update.words, now: elapsed)
            } else {
                assembler.update(update.words, now: elapsed, detectsReset: session.needsRotation)
            }
            let end = assembler.pending.last?.end ?? update.words.last?.end ?? 0
            coverage.cover(until: min(end, elapsed))
        }
        let wasEnding = isEnding
        switch update.kind {
        case .partial, .chunk:
            break
        case .final:
            closeSession()
            coverage.cover(until: tap?.deliveredSeconds ?? 0)
            // Lange Gespräche: Die Erkennung endet nach Pausen von selbst; dann gleich weiter.
            startSession(after: update.words.isEmpty && !wasEnding ? nextQuietDelay() : 0)
        case .noSpeech:
            coverage.cover(until: tap?.deliveredSeconds ?? 0)
            // Stille ist kein Fehler: mit wachsendem Abstand weiter versuchen. Der Ton dazwischen wird nachgeholt.
            closeSession()
            startSession(after: nextQuietDelay())
        case .failed:
            closeSession()
            failures += 1
            if failures >= 4 { transcription = .stalled }
            startSession(after: min(timing.quietBase * pow(2, Double(failures - 1)), timing.quietMax * 3))
        }
        publish()
    }

    private func nextQuietDelay() -> Double {
        quietRounds += 1
        return min(timing.quietBase * pow(2, Double(quietRounds - 1)), timing.quietMax)
    }

    /// Bittet die Erkennung um ihr Endergebnis; kommt keins, wird nach kurzer Zeit das Zwischenergebnis übernommen.
    /// Ton, der inzwischen eintrifft, hebt `AudioTap` für die nächste Erkennung auf.
    private func endSession() {
        guard let session, !isEnding else { return }
        isEnding = true
        tap?.detach()
        session.endAudio()
        let mine = generation
        Task { [weak self, timing] in
            try? await Task.sleep(for: .seconds(timing.final))
            guard let self, self.generation == mine, self.session != nil else { return }
            self.closeSession()
            self.publish()
            self.startSession()
        }
    }

    private func closeSession() {
        guard let session else { return }
        self.session = nil
        generation += 1
        isEnding = false
        tap?.detach()
        session.cancel()
        assembler.commitPending()
    }

    private func publish() {
        segments = assembler.segments
        liveText = assembler.liveText
    }

    private func update(level: Float, seconds: Double) {
        lastSound = now()
        elapsed = seconds
        coverage.heard(level: level, at: seconds)
        levels.removeFirst()
        levels.append(level)
        rotateIfUseful(level: level)
    }

    /// Startet die bisherige Erkennung etwa jede Minute in einer Sprechpause neu, sonst wird sie mit der Zeit langsam.
    private func rotateIfUseful(level: Float) {
        guard let session, session.needsRotation, !isEnding, phase == .recording else { return }
        let age = elapsed - sessionStart
        let average = levels.reduce(0, +) / Float(levels.count)
        let isQuiet = level < max(0.12, average * 0.5)
        if age > timing.rotateLatest || (age > timing.rotateAfter && isQuiet) { endSession() }
    }
}

/// Mitteilung, wenn eine Aufnahme angehalten hat und nicht von selbst weiterläuft.
@MainActor
protocol StopAlerts: AnyObject {
    func schedule(after seconds: Double, reason: StopReason)
    func cancel()
}

enum StopReason: Equatable {
    case interruption, storage

    /// Bei vollem Speicher hilft Antippen allein nicht, dann steht dort, was zu tun ist.
    var body: String {
        switch self {
        case .interruption: return T("rec.stopped.body")
        case .storage: return T("rec.stopped.full")
        }
    }
}

@MainActor
final class SystemStopAlerts: StopAlerts {
    private static let id = "wortlaut.recording.stopped"

    func schedule(after seconds: Double, reason: StopReason) {
        let content = UNMutableNotificationContent()
        content.title = T("rec.stopped.title")
        content.body = reason.body
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, seconds), repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: Self.id, content: content, trigger: trigger))
    }

    func cancel() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [Self.id])
        center.removeDeliveredNotifications(withIdentifiers: [Self.id])
    }
}
