import AVFoundation

/// Liest Aufgabe und Schritte vor (Vorlesen ohne Bildschirm, z. B. mit vollen Händen im Schrank).
final class StepReader {
    private let synthesizer = AVSpeechSynthesizer()

    var isSpeaking: Bool { synthesizer.isSpeaking }

    func read(title: String, steps: [String]) {
        stop()
        let text = ([title] + steps.enumerated().map { "\($0.offset + 1). \($0.element)" }).joined(separator: ". ")
        let utterance = AVSpeechUtterance(string: text)
        let language = Locale.preferredLanguages.first ?? "de-DE"
        utterance.voice = AVSpeechSynthesisVoice(language: language)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
        synthesizer.speak(utterance)
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
    }
}
