import AVFoundation

/// Liest Aufgabe und Schritte vor (Vorlesen ohne Bildschirm, z. B. mit vollen Händen im Schrank).
final class StepReader {
    private let synthesizer = AVSpeechSynthesizer()

    var isSpeaking: Bool { synthesizer.isSpeaking }

    func read(title: String, steps: [String]) {
        stop()
        let text = ([title] + steps.enumerated().map { "\($0.offset + 1). \($0.element)" }).joined(separator: ". ")
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: AppText.voice(language: AppText.language, preferred: Locale.preferredLanguages))
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }
}
