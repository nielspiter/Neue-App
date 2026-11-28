import SwiftUI
import AVFoundation
import PhotoCore

/// Bestell-Karte zum Zeigen am Tisch: der Satz für das Personal groß in der Sprache der Speisekarte,
/// darunter klein die Übersetzung. Auf Wunsch liest das iPhone den Satz vor.
struct WaiterCardView: View {
    @Environment(\.theme) private var theme
    let dish: TopDish
    let language: String
    let onClose: () -> Void

    @State private var speaker = Speaker()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .padding(12)
                        .background(Circle().fill(Color.white.opacity(0.18)))
                }
                .accessibilityLabel(T("common.close"))
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Spacer()
            VStack(alignment: .leading, spacing: 22) {
                Text(dish.showsOriginal ? dish.originalName : dish.dish)
                    .font(theme.font(.title3, weight: .semibold))
                    .opacity(0.8)
                Text(dish.orderPhrase)
                    .font(.system(size: 38, weight: .bold, design: theme.fontDesign))
                    .minimumScaleFactor(0.5)
                    .fixedSize(horizontal: false, vertical: true)
                if !dish.orderPhraseTranslation.isEmpty && dish.orderPhraseTranslation != dish.orderPhrase {
                    Text(dish.orderPhraseTranslation)
                        .font(theme.font(.body))
                        .opacity(0.75)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            Spacer()

            VStack(spacing: 10) {
                Button {
                    speaker.say(dish.orderPhrase, language: language)
                } label: {
                    Label(T("waiter.speak"), systemImage: "speaker.wave.2.fill")
                        .font(theme.font(.headline, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Capsule().fill(Color.white))
                        .foregroundStyle(theme.accent)
                }
                Text(T("waiter.hint")).font(theme.font(.footnote)).opacity(0.7)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 28)
        }
        .foregroundStyle(.white)
        .background(theme.accent.ignoresSafeArea())
        .onAppear { Haptics.tap() }
        .onDisappear { speaker.stop() }
    }
}

/// Vorlesen über die Sprachausgabe des Systems (läuft auf dem Gerät, nichts wird verschickt).
final class Speaker {
    private let synthesizer = AVSpeechSynthesizer()

    func say(_ text: String, language: String) {
        synthesizer.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        let code = language.isEmpty ? (Locale.current.language.languageCode?.identifier ?? "de") : language
        utterance.voice = AVSpeechSynthesisVoice(language: code)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        synthesizer.speak(utterance)
    }

    func stop() { synthesizer.stopSpeaking(at: .immediate) }
}
