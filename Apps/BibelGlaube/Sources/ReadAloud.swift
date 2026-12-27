import AVFoundation
import Observation

/// Sprachausgabe hinter einer schmalen Schnittstelle, damit die Reihenfolge der Verse ohne Ton getestet werden kann.
@MainActor
protocol SpeechEngine: AnyObject {
    /// Wird aufgerufen, wenn ein Text ganz gesprochen ist (nicht nach `stop`).
    var onFinished: (() -> Void)? { get set }
    func canSpeak(_ language: String) -> Bool
    func speak(_ text: String, language: String, rate: Double)
    func pause()
    func resume()
    func stop()
}

/// Liest ein Kapitel Vers für Vers mit der Stimme des iPhones vor. Nichts wird übertragen, es braucht kein Internet.
@MainActor
@Observable
final class ReadAloud {
    enum State: Equatable { case idle, playing, paused }

    private(set) var state: State = .idle
    private(set) var chapter: ChapterRef?
    private(set) var verse: Int?
    /// `true`, wenn das iPhone keine Stimme für die Sprache dieser Übersetzung hat.
    private(set) var missingVoice = false

    @ObservationIgnored private let given: SpeechEngine?
    /// Erst beim ersten Vorlesen anlegen: SwiftUI erzeugt dieses Objekt bei jedem Zeichnen neu und wirft es wieder weg.
    @ObservationIgnored private lazy var engine: SpeechEngine = {
        let engine = given ?? SystemSpeech()
        engine.onFinished = { [weak self] in self?.advance() }
        return engine
    }()
    @ObservationIgnored private var lines: [(Int, String)] = []
    @ObservationIgnored private var index = 0
    @ObservationIgnored private var language = "de-DE"
    @ObservationIgnored private var rate = 1.0
    /// iOS hat den Ton weggenommen (Anruf, Wecker, Kopfhörer gezogen): beim Weiterhören den Vers von vorn sprechen.
    @ObservationIgnored private var wasInterrupted = false
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    /// Wie viele Verse vom Anfang an ohne Lücke zu Ende gesprochen sind.
    @ObservationIgnored private var heardFromStart = 0
    /// Beim Ende des Kapitels: Waren alle Verse zu hören? Nicht, wenn das Vorlesen mittendrin begann oder Verse übersprungen wurden.
    @ObservationIgnored private(set) var heardWhole = false
    /// Das Vorlesen ist am letzten Vers angekommen.
    @ObservationIgnored var onChapterEnd: ((ChapterRef) -> Void)?

    init(engine: SpeechEngine? = nil) {
        given = engine
    }

    func start(_ ref: ChapterRef, lines: [(Int, String)], from verse: Int? = nil, language: String, rate: Double) {
        engine.stop()
        guard !lines.isEmpty else { return stop() }
        guard engine.canSpeak(language) else {
            stop()
            missingVoice = true
            return
        }
        missingVoice = false
        chapter = ref
        self.lines = lines
        self.language = language
        self.rate = rate
        index = lines.firstIndex { $0.0 == verse } ?? 0
        heardFromStart = 0
        heardWhole = false
        listenForInterruptions()
        speakCurrent()
    }

    /// Anruf, Wecker, andere App oder gezogene Kopfhörer: sofort auf Pause. Weiter geht es nur auf Wunsch.
    func interrupted() {
        guard state == .playing else { return }
        engine.pause()
        state = .paused
        wasInterrupted = true
    }

    private func listenForInterruptions() {
        guard observers.isEmpty else { return }
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: nil) { [weak self] note in
                let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                guard raw.flatMap(AVAudioSession.InterruptionType.init(rawValue:)) == .began else { return }
                Task { @MainActor [weak self] in self?.interrupted() }
            },
            center.addObserver(forName: AVAudioSession.routeChangeNotification, object: nil, queue: nil) { [weak self] note in
                let raw = note.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                guard raw.flatMap(AVAudioSession.RouteChangeReason.init(rawValue:)) == .oldDeviceUnavailable else { return }
                Task { @MainActor [weak self] in self?.interrupted() }
            },
        ]
    }

    func togglePause() {
        switch state {
        case .playing:
            engine.pause()
            state = .paused
        case .paused where wasInterrupted:
            engine.stop()
            speakCurrent()
        case .paused:
            engine.resume()
            state = .playing
        case .idle:
            break
        }
    }

    /// Einen Vers vor oder zurück.
    func skip(_ step: Int) {
        guard state != .idle, lines.indices.contains(index + step) else { return }
        engine.stop()
        index += step
        speakCurrent()
    }

    /// Neues Tempo gilt sofort ab dem laufenden Vers.
    func setRate(_ value: Double) {
        rate = value
        guard state == .playing else { return }
        engine.stop()
        speakCurrent()
    }

    func stop() {
        if state != .idle { engine.stop() }
        state = .idle
        missingVoice = false
        chapter = nil
        verse = nil
        lines = []
        index = 0
        wasInterrupted = false
        observers.forEach { NotificationCenter.default.removeObserver($0) }
        observers = []
    }

    private func speakCurrent() {
        verse = lines[index].0
        state = .playing
        wasInterrupted = false
        engine.speak(lines[index].1, language: language, rate: rate)
    }

    private func advance() {
        guard state != .idle, let ref = chapter else { return }
        if index == heardFromStart { heardFromStart += 1 }
        if index + 1 < lines.count {
            index += 1
            speakCurrent()
        } else {
            heardWhole = heardFromStart == lines.count
            stop()
            onChapterEnd?(ref)
        }
    }
}

/// Stimme von iOS. Bevorzugt die beste auf dem iPhone geladene Stimme der Sprache.
@MainActor
final class SystemSpeech: NSObject, SpeechEngine {
    var onFinished: (() -> Void)?
    private let synthesizer = AVSpeechSynthesizer()
    private var current: ObjectIdentifier?
    private var utterance: AVSpeechUtterance?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    static func voice(for language: String) -> AVSpeechSynthesisVoice? {
        let prefix = String(language.prefix(2))
        let same = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.hasPrefix(prefix) }
        let regional = same.filter { $0.language == language }
        let best = (regional.isEmpty ? same : regional).max { $0.quality.rawValue < $1.quality.rawValue }
        // Ohne geladene bessere Stimme die Standardstimme von iOS nehmen.
        if let best, best.quality != .default { return best }
        return AVSpeechSynthesisVoice(language: language) ?? best
    }

    func canSpeak(_ language: String) -> Bool { Self.voice(for: language) != nil }

    func speak(_ text: String, language: String, rate: Double) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
        let u = AVSpeechUtterance(string: text)
        u.voice = Self.voice(for: language)
        u.rate = min(AVSpeechUtteranceMaximumSpeechRate, AVSpeechUtteranceDefaultSpeechRate * Float(rate))
        u.postUtteranceDelay = 0.25
        utterance = u
        current = ObjectIdentifier(u)
        synthesizer.speak(u)
    }

    func pause() { synthesizer.pauseSpeaking(at: .word) }
    func resume() { synthesizer.continueSpeaking() }

    func stop() {
        guard current != nil else { return }
        current = nil
        utterance = nil
        synthesizer.stopSpeaking(at: .immediate)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    fileprivate func finished(_ id: ObjectIdentifier) {
        guard id == current else { return }
        onFinished?()
    }
}

extension SystemSpeech: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finished(id) }
    }
}
