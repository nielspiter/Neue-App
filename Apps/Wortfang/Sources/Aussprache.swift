import AVFoundation

/// Aussprache mit der iOS-Stimme auf dem iPhone (funktioniert ohne Netz, nichts wird übertragen).
@MainActor
final class Aussprache {
    static let shared = Aussprache()
    private let synthesizer = AVSpeechSynthesizer()
    private let ende = SprechEnde()

    /// Meldet das Ende des Vorlesens, damit Musik oder Podcast danach wieder in voller Lautstärke laufen.
    private final class SprechEnde: NSObject, AVSpeechSynthesizerDelegate {
        func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
            Task { @MainActor in Aussprache.shared.freigeben() }
        }
    }

    /// Text in der angegebenen Sprache vorlesen; `langsam` für die Wiederholung beim Hören.
    func sprich(_ text: String, sprache: String, langsam: Bool = false) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if synthesizer.delegate == nil { synthesizer.delegate = ende }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        let utterance = AVSpeechUtterance(string: trimmed)
        utterance.voice = Self.stimme(sprache)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (langsam ? 0.7 : 0.92)
        synthesizer.speak(utterance)
    }

    func stopp() {
        guard synthesizer.isSpeaking else { return }
        synthesizer.stopSpeaking(at: .immediate)
        freigeben()
    }

    /// Stimme der Sprache; fehlt die bevorzugte Region (z. B. pt-PT), eine andere derselben Sprache.
    private static func stimme(_ sprache: String) -> AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: Lernsprache.voiceCode(sprache))
            ?? AVSpeechSynthesisVoice.speechVoices().first { $0.language.hasPrefix(sprache) }
    }

    private func freigeben() {
        // Nicht, solange die App gleich weiterspricht oder beim Nachsprechen zuhört.
        guard !synthesizer.isSpeaking, !Zuhoerer.hoertGerade else { return }
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
