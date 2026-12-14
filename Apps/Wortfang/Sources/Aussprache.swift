import AVFoundation

/// Aussprache mit der iOS-Stimme auf dem iPhone (funktioniert ohne Netz, nichts wird übertragen).
@MainActor
final class Aussprache {
    static let shared = Aussprache()
    private let synthesizer = AVSpeechSynthesizer()

    /// Text in der angegebenen Sprache vorlesen; `langsam` für die Wiederholung beim Hören.
    func sprich(_ text: String, sprache: String, langsam: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = AVSpeechSynthesisVoice(language: Lernsprache.voiceCode(sprache))
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (langsam ? 0.7 : 0.92)
        synthesizer.speak(utterance)
    }

    func stopp() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }
}
