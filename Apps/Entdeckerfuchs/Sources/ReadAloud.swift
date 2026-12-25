import AVFoundation
import Observation

/// Vorlesen mit der Sprachausgabe des iPhones (auf dem Gerät, nichts wird übertragen).
@Observable
final class ReadAloud: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    private(set) var isSpeaking = false
    /// Etwas langsamer für Kinder.
    var rate: Float = 0.42

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(_ parts: [String]) {
        stop()
        let text = parts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.joined(separator: " ")
        guard !text.isEmpty else { return }
        // Im Bildschirmfoto-Modus nichts abspielen.
        guard !UserDefaults.standard.bool(forKey: "seedDemo"), !UserDefaults.standard.bool(forKey: "shotScan") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        let utterance = AVSpeechUtterance(string: text)
        let language = Locale.preferredLanguages.first ?? "de-DE"
        utterance.voice = AVSpeechSynthesisVoice(language: language) ?? AVSpeechSynthesisVoice(language: "de-DE")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.1
        isSpeaking = true
        synthesizer.speak(utterance)
    }

    func toggle(_ parts: [String]) {
        if isSpeaking { stop() } else { speak(parts) }
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        isSpeaking = false
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { self.isSpeaking = false }
    }
}
