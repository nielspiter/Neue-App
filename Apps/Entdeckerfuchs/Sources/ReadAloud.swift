import AVFoundation
import Observation

/// Vorlesen mit der Sprachausgabe des iPhones (auf dem Gerät, nichts wird übertragen).
/// Jeder Teil wird mit der Stimme seiner Sprache gelesen: Schutzsätze in der Sprache der App, Erklärungen in der Sprache,
/// in der der Fuchs sie geschrieben hat.
@Observable
final class ReadAloud: NSObject, AVSpeechSynthesizerDelegate {
    struct Part: Equatable {
        let text: String
        let language: String

        /// - Parameter language: Kennung wie "de"; ohne Angabe die Sprache der App.
        init(_ text: String, language: String = AppLang.effective) {
            self.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
            self.language = language
        }
    }

    @ObservationIgnored private let synthesizer = AVSpeechSynthesizer()
    /// Letzter Teil der laufenden Vorlesung: Erst wenn er fertig ist, ist Ruhe.
    @ObservationIgnored private var last: AVSpeechUtterance?
    private(set) var isSpeaking = false
    /// Etwas langsamer für Kinder.
    @ObservationIgnored var rate: Float = 0.42

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ parts: [Part]) {
        stop()
        let spoken = parts.filter { !$0.text.isEmpty }
        guard !spoken.isEmpty else { return }
        // Im Bildschirmfoto-Modus nichts abspielen.
        guard !ShotArgs.flag("seedDemo"), !ShotArgs.flag("shotScan") else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
        isSpeaking = true
        for part in spoken {
            let utterance = AVSpeechUtterance(string: part.text)
            utterance.voice = AVSpeechSynthesisVoice(language: AppLang.speechCode(for: part.language))
            utterance.rate = rate
            utterance.pitchMultiplier = 1.1
            utterance.postUtteranceDelay = 0.15
            last = utterance
            synthesizer.speak(utterance)
        }
    }

    func toggle(_ parts: [Part]) {
        if isSpeaking { stop() } else { speak(parts) }
    }

    func stop() {
        guard last != nil else { return }
        last = nil
        synthesizer.stopSpeaking(at: .immediate)
        isSpeaking = false
        Self.releaseAudio()
    }

    /// Andere Musik darf wieder normal laut werden.
    private static func releaseAudio() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            guard utterance === self.last else { return }
            self.last = nil
            self.isSpeaking = false
            Self.releaseAudio()
        }
    }
}
