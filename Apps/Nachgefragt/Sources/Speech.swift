import Foundation
import AVFoundation
import Speech
import Observation

/// Gesprochene Frage → Text, nur auf diesem iPhone (`requiresOnDeviceRecognition`). Kann das iPhone die Sprache
/// nicht selbst erkennen, wird nichts an Apple geschickt; dann bittet die App ums Schreiben (SOLL.md Abschnitt 8).
@MainActor
@Observable
final class SpeechInput {
    enum Status: Equatable {
        case idle
        case listening
        /// Keine Erlaubnis für Mikrofon oder Spracherkennung.
        case denied
        /// Diese Sprache kann das iPhone nicht ohne Internet erkennen.
        case unavailable
    }

    private(set) var status: Status = .idle
    private(set) var transcript = ""

    private let engine = AVAudioEngine()
    @ObservationIgnored private var request: SFSpeechAudioBufferRecognitionRequest? = nil
    @ObservationIgnored private var task: SFSpeechRecognitionTask? = nil
    /// Wird mit dem fertigen Text aufgerufen, sobald der Nutzer „Fertig“ tippt.
    @ObservationIgnored private var onFinish: ((String) -> Void)? = nil

    var isListening: Bool { status == .listening }

    /// Zuhören beginnen. `onFinish` bekommt den erkannten Text (leer, wenn nichts verstanden wurde).
    func start(languageCode: String, onFinish: @escaping (String) -> Void) {
        guard status != .listening else { return }
        self.onFinish = onFinish
        transcript = ""
        Task { await begin(languageCode) }
    }

    /// Zuhören beenden und den Text weitergeben.
    func stop() {
        guard status == .listening else { return }
        request?.endAudio()
        let text = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        tearDown()
        status = .idle
        let finish = onFinish
        onFinish = nil
        finish?(text)
    }

    /// Abbrechen ohne Weitergabe (z. B. beim Verlassen der Seite).
    func cancel() {
        guard status == .listening else { return }
        onFinish = nil
        tearDown()
        status = .idle
    }

    func resetStatus() {
        if status != .listening { status = .idle }
    }

    private func begin(_ code: String) async {
        let allowed = await SpeechBridge.requestPermissions()
        guard allowed else {
            status = .denied
            return
        }
        guard let recognizer = SFSpeechRecognizer(locale: SpeechBridge.locale(for: code)),
              recognizer.supportsOnDeviceRecognition, recognizer.isAvailable else {
            status = .unavailable
            return
        }
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = true
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            SpeechBridge.installTap(on: engine.inputNode, feeding: request)
            engine.prepare()
            try engine.start()
        } catch {
            tearDown()
            status = .unavailable
            return
        }
        self.request = request
        status = .listening
        task = SpeechBridge.recognize(with: recognizer, request: request) { [weak self] text, isDone in
            Task { @MainActor in
                guard let self, self.status == .listening else { return }
                if let text { self.transcript = text }
                if isDone { self.stop() }
            }
        }
    }

    private func tearDown() {
        if engine.isRunning { engine.stop() }
        engine.inputNode.removeTap(onBus: 0)
        task?.cancel()
        task = nil
        request = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}

/// Aufrufe an Apple-Schnittstellen, deren Rückrufe nicht auf dem Haupt-Thread kommen.
/// Bewusst außerhalb von `@MainActor`, damit die Rückrufe keine Haupt-Thread-Prüfung auslösen.
enum SpeechBridge {
    /// Wurde nach Spracherkennung oder Mikrofon noch nie gefragt? Dann zeigt die App zuerst ihre eigene Erklärseite.
    static var needsAsking: Bool {
        SFSpeechRecognizer.authorizationStatus() == .notDetermined
            || AVAudioApplication.shared.recordPermission == .undetermined
    }

    /// Erst Spracherkennung, dann Mikrofon erfragen.
    static func requestPermissions() async -> Bool {
        let speech = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        guard speech else { return false }
        return await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    static func installTap(on input: AVAudioInputNode, feeding request: SFSpeechAudioBufferRecognitionRequest) {
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }
    }

    static func recognize(
        with recognizer: SFSpeechRecognizer,
        request: SFSpeechAudioBufferRecognitionRequest,
        handler: @escaping @Sendable (String?, Bool) -> Void
    ) -> SFSpeechRecognitionTask {
        recognizer.recognitionTask(with: request) { result, error in
            handler(result?.bestTranscription.formattedString, error != nil || (result?.isFinal ?? false))
        }
    }

    /// Sprache und Land für die Erkennung: Land des iPhones, wenn die Sprache passt, sonst ein übliches Land.
    static func locale(for code: String) -> Locale {
        let fallback = ["de": "de-DE", "en": "en-GB", "fr": "fr-FR", "es": "es-ES", "it": "it-IT",
                        "pt": "pt-PT", "nl": "nl-NL", "pl": "pl-PL"]
        if let region = Locale.current.region?.identifier {
            let candidate = Locale(identifier: "\(code)-\(region)")
            if SFSpeechRecognizer.supportedLocales().contains(where: { $0.identifier.replacingOccurrences(of: "_", with: "-") == "\(code)-\(region)" }) {
                return candidate
            }
        }
        return Locale(identifier: fallback[code] ?? "en-GB")
    }

    /// Stimme zum Vorlesen in der App-Sprache.
    static func voice(for code: String) -> AVSpeechSynthesisVoice? {
        if let region = Locale.current.region?.identifier, let voice = AVSpeechSynthesisVoice(language: "\(code)-\(region)") {
            return voice
        }
        return AVSpeechSynthesisVoice.speechVoices().first { $0.language.hasPrefix(code) }
            ?? AVSpeechSynthesisVoice(language: code)
    }
}

/// Liest Zettel vor (Stimme des iPhones, ohne Internet).
@MainActor
@Observable
final class Reader {
    private(set) var isSpeaking = false

    private let synthesizer = AVSpeechSynthesizer()
    @ObservationIgnored private var relay: ReaderRelay? = nil

    init() {
        let relay = ReaderRelay { [weak self] speaking in
            Task { @MainActor in self?.isSpeaking = speaking }
        }
        self.relay = relay
        synthesizer.delegate = relay
    }

    func speak(_ text: String, languageCode: String, rate: ReadingRate) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        stop()
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: .duckOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        let utterance = AVSpeechUtterance(string: clean)
        utterance.voice = SpeechBridge.voice(for: languageCode)
        let base = AVSpeechUtteranceDefaultSpeechRate
        utterance.rate = min(AVSpeechUtteranceMaximumSpeechRate, max(AVSpeechUtteranceMinimumSpeechRate, base * rate.factor))
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        isSpeaking = false
    }
}

/// Meldet Anfang und Ende des Vorlesens an den `Reader`.
final class ReaderRelay: NSObject, AVSpeechSynthesizerDelegate {
    private let onChange: @Sendable (Bool) -> Void

    init(onChange: @escaping @Sendable (Bool) -> Void) {
        self.onChange = onChange
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) { onChange(true) }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) { onChange(false) }
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) { onChange(false) }
}
