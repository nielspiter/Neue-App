import AVFoundation
import Speech
import Observation

/// Nimmt den Ton auf (Datei m4a) und schreibt gleichzeitig mit Apples Spracherkennung **auf dem Gerät** ab.
/// Ist die Sprache nicht ohne Internet verfügbar, wird trotzdem aufgenommen, aber nicht abgeschrieben (ehrlicher Hinweis).
@MainActor
@Observable
final class Recorder {
    enum Phase: Equatable { case idle, preparing, recording, paused, finished, failed(String) }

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
    /// `false`, wenn das iPhone diese Sprache nicht ohne Internet abschreiben kann.
    private(set) var transcribes = true
    private(set) var fileURL: URL?
    let languageCode: String

    private let engine = AVAudioEngine()
    private var tap: AudioTap?
    private var recognizer: SFSpeechRecognizer?
    private var task: SFSpeechRecognitionTask?
    private var committed: [Word] = []
    private var pending: [Word] = []
    private var taskOffset: Double = 0
    /// Fehler ohne erkannte Wörter hintereinander; ab drei wird nicht mehr neu gestartet (sonst Endlosschleife).
    private var failuresInRow = 0

    init(languageCode: String = Recorder.preferredLanguage) {
        self.languageCode = languageCode
    }

    /// Sprache der Erkennung: Einstellung „Ich“ oder Sprache des iPhones.
    nonisolated static var preferredLanguage: String {
        if let saved = UserDefaults.standard.string(forKey: "wortlaut.language"), !saved.isEmpty { return saved }
        let id = Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
        let fallback = ["en": "en-GB", "fr": "fr-FR", "es": "es-ES", "it": "it-IT", "pt": "pt-PT", "nl": "nl-NL", "pl": "pl-PL", "tr": "tr-TR"]
        if id.hasPrefix("de") { return id.hasPrefix("de-AT") ? "de-AT" : id.hasPrefix("de-CH") ? "de-CH" : "de-DE" }
        if id.hasPrefix("en-US") { return "en-US" }
        return fallback[String(id.prefix(2))] ?? "de-DE"
    }

    var isActive: Bool { phase == .recording || phase == .paused }

    /// Nur für Bildschirmfotos (`-shotRecord YES`): zeigt eine laufende Beispiel-Aufnahme ohne Mikrofon.
    static func demo() -> Recorder {
        let recorder = Recorder(languageCode: "de-DE")
        let lines = T("demo.1.lines").split(separator: "|").map { line in
            String(line.split(separator: "#", maxSplits: 1).last ?? "")
        }
        recorder.isDemo = true
        recorder.phase = .recording
        recorder.elapsed = 768
        recorder.levels = (0..<40).map { Float(0.25 + 0.6 * abs(sin(Double($0) * 0.7))) }
        recorder.segments = lines.dropLast().enumerated().map { index, text in
            Segment(start: Double(index) * 120, end: Double(index) * 120 + 100, text: text)
        }
        recorder.liveText = lines.last ?? ""
        return recorder
    }

    private(set) var isDemo = false

    // MARK: Ablauf

    func start() async {
        guard phase == .idle, !isDemo else { return }
        phase = .preparing
        let micAllowed = await AVAudioApplication.requestRecordPermission()
        // Wurde in der Zwischenzeit Stopp oder Verwerfen getippt, nicht mehr starten.
        guard phase == .preparing else { return }
        guard micAllowed else {
            phase = .failed(T("rec.error.mic"))
            return
        }
        let speechStatus = await Self.requestSpeechAuthorization()
        guard phase == .preparing else { return }
        let recognizer = SFSpeechRecognizer(locale: Locale(identifier: languageCode))
        transcribes = speechStatus == .authorized && (recognizer?.supportsOnDeviceRecognition ?? false)
        self.recognizer = transcribes ? recognizer : nil
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else { throw RecorderError.noInput }
            let url = Storage.newRecordingURL()
            let settings: [String: Any] = [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: format.sampleRate,
                AVNumberOfChannelsKey: Int(format.channelCount),
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            let file = try AVAudioFile(forWriting: url, settings: settings, commonFormat: format.commonFormat, interleaved: format.isInterleaved)
            let tap = AudioTap(file: file, sampleRate: format.sampleRate) { [weak self] level, seconds in
                Task { @MainActor in self?.update(level: level, seconds: seconds) }
            }
            self.tap = tap
            fileURL = url
            if transcribes { startRecognitionTask() }
            Self.install(tap: tap, on: input, format: format)
            engine.prepare()
            try engine.start()
            phase = .recording
        } catch {
            phase = .failed(T("rec.error.start"))
            cleanUpEngine()
        }
    }

    func pause() {
        guard phase == .recording else { return }
        tap?.setPaused(true)
        engine.pause()
        phase = .paused
    }

    func resume() {
        guard phase == .paused else { return }
        do {
            try engine.start()
            tap?.setPaused(false)
            phase = .recording
        } catch {
            phase = .failed(T("rec.error.start"))
        }
    }

    func mark() {
        guard isActive else { return }
        marks.append(elapsed)
    }

    /// Beendet die Aufnahme und liefert die fertigen Absätze (markierte Stellen sind gesetzt).
    func stop() -> [Segment] {
        guard isActive || phase == .preparing else { return segments }
        cleanUpEngine()
        task?.finish()
        task = nil
        commitPending()
        var result = Paragraphs.build(committed)
        for index in result.indices where marks.contains(where: { $0 >= result[index].start - 1 && $0 <= result[index].end + 1 }) {
            result[index].marked = true
        }
        segments = result
        liveText = ""
        phase = .finished
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        return result
    }

    /// Aufnahme verwerfen (Tondatei löschen).
    func discard() {
        _ = stop()
        if let fileURL { try? FileManager.default.removeItem(at: fileURL) }
        fileURL = nil
    }

    // MARK: Erkennung

    private func startRecognitionTask() {
        guard let recognizer, let tap else { return }
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = true
        request.shouldReportPartialResults = true
        request.addsPunctuation = true
        request.taskHint = .dictation
        taskOffset = tap.swap(request: request)
        task = Self.recognize(with: recognizer, request: request, offset: taskOffset) { [weak self] words, isFinal, failed in
            Task { @MainActor in self?.handle(words: words, isFinal: isFinal, failed: failed) }
        }
    }

    /// Außerhalb des Haupt-Threads anlegen: Die Erkennung meldet sich auf einem eigenen Thread.
    nonisolated private static func recognize(
        with recognizer: SFSpeechRecognizer, request: SFSpeechAudioBufferRecognitionRequest, offset: Double,
        handler: @escaping @Sendable ([Word], Bool, Bool) -> Void
    ) -> SFSpeechRecognitionTask {
        recognizer.recognitionTask(with: request) { result, error in
            let words = result?.bestTranscription.segments.map {
                Word(text: $0.substring, start: offset + $0.timestamp, end: offset + $0.timestamp + $0.duration)
            } ?? []
            handler(words, result?.isFinal ?? false, error != nil)
        }
    }

    private func handle(words: [Word], isFinal: Bool, failed: Bool) {
        if !words.isEmpty { pending = words; failuresInRow = 0 }
        if isFinal || failed {
            commitPending()
            if failed && words.isEmpty { failuresInRow += 1 }
            if failuresInRow >= 3 { transcribes = false; return }
            // Lange Gespräche: Die Erkennung endet nach Pausen von selbst; dann mit neuem Versatz weiter.
            if phase == .recording || phase == .paused { startRecognitionTask() }
        }
        segments = Paragraphs.build(committed)
        liveText = pending.map(\.text).joined(separator: " ")
    }

    private func commitPending() {
        committed.append(contentsOf: pending)
        pending = []
    }

    private func update(level: Float, seconds: Double) {
        elapsed = seconds
        levels.removeFirst()
        levels.append(level)
    }

    private func cleanUpEngine() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        tap?.finish()
    }

    /// Außerhalb des Haupt-Threads: Der Ton-Rückruf läuft auf einem eigenen Thread.
    nonisolated private static func install(tap: AudioTap, on node: AVAudioInputNode, format: AVAudioFormat) {
        node.installTap(onBus: 0, bufferSize: 4096, format: format) { buffer, _ in
            tap.handle(buffer)
        }
    }

    nonisolated private static func requestSpeechAuthorization() async -> SFSpeechRecognizerAuthorizationStatus {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
    }

    enum RecorderError: Error { case noInput }
}

/// Nimmt die Ton-Puffer entgegen: schreibt sie in die Datei, gibt sie an die Erkennung und misst den Pegel.
/// Thread-sicher über eine Sperre, weil der Ton-Thread und der Haupt-Thread beide zugreifen.
final class AudioTap: @unchecked Sendable {
    private let lock = NSLock()
    private var file: AVAudioFile?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var paused = false
    private var frames: AVAudioFramePosition = 0
    private let sampleRate: Double
    private let onLevel: @Sendable (Float, Double) -> Void
    private var lastReport: Double = -1

    init(file: AVAudioFile, sampleRate: Double, onLevel: @escaping @Sendable (Float, Double) -> Void) {
        self.file = file
        self.sampleRate = sampleRate
        self.onLevel = onLevel
    }

    func handle(_ buffer: AVAudioPCMBuffer) {
        lock.lock()
        guard !paused, let file else { lock.unlock(); return }
        try? file.write(from: buffer)
        request?.append(buffer)
        frames += AVAudioFramePosition(buffer.frameLength)
        let seconds = Double(frames) / sampleRate
        let report = seconds - lastReport >= 0.1
        if report { lastReport = seconds }
        lock.unlock()
        guard report else { return }
        onLevel(Self.level(of: buffer), seconds)
    }

    /// Neue Erkennungs-Anfrage einsetzen; liefert die bisher aufgenommenen Sekunden (Versatz der Zeitmarken).
    func swap(request new: SFSpeechAudioBufferRecognitionRequest) -> Double {
        lock.lock(); defer { lock.unlock() }
        request?.endAudio()
        request = new
        return Double(frames) / sampleRate
    }

    func setPaused(_ value: Bool) {
        lock.lock(); paused = value; lock.unlock()
    }

    func finish() {
        lock.lock(); defer { lock.unlock() }
        request?.endAudio()
        request = nil
        file = nil
    }

    static func level(of buffer: AVAudioPCMBuffer) -> Float {
        guard let data = buffer.floatChannelData, buffer.frameLength > 0 else { return 0 }
        let samples = data[0]
        var sum: Float = 0
        for index in 0..<Int(buffer.frameLength) { sum += samples[index] * samples[index] }
        let rms = (sum / Float(buffer.frameLength)).squareRoot()
        // Etwa -50 dB … 0 dB auf 0 … 1.
        let db = 20 * log10(max(rms, 0.000_01))
        return max(0, min(1, (db + 50) / 50))
    }
}
