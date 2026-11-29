import SwiftUI
import AVFoundation
import PhotoCore

/// Bestell-Karte zum Zeigen am Tisch: der Satz für das Personal groß in der Sprache der Speisekarte,
/// darunter klein die Übersetzung. Auf Wunsch liest das iPhone den Satz vor.
struct WaiterCardView: View {
    @Environment(\.theme) private var theme
    let dish: TopDish
    let language: String
    /// Nachfrage zu den Allergien in der Sprache der Karte (von der KI); leer, wenn keine Allergie eingestellt ist.
    var allergyQuestion: String = ""
    var allergyQuestionTranslation: String = ""
    /// Eingestellte Allergien. Fehlt die übersetzte Nachfrage, zeigt die Karte sie trotzdem auf der eigenen Sprache.
    var allergies: [Restriction] = []
    let onClose: () -> Void

    /// Der Satz zum Vorlesen: Bestellung und, bei Allergien, immer die Nachfrage dazu.
    private var spokenText: String {
        allergyQuestion.isEmpty ? dish.orderPhrase : dish.orderPhrase + " " + allergyQuestion
    }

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
                if !allergies.isEmpty { allergyBox }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            Spacer()

            VStack(spacing: 10) {
                Button {
                    speaker.say(spokenText, language: language)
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

extension WaiterCardView {
    /// Fest eingebaute Allergie-Nachfrage: steht immer auf der Karte, sobald eine Allergie eingestellt ist.
    fileprivate var allergyBox: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(T("waiter.allergy.title"), systemImage: "exclamationmark.shield.fill")
                .font(theme.font(.footnote, weight: .semibold))
                .opacity(0.85)
            Text(allergyQuestion.isEmpty
                 ? T("waiter.allergy.fallback", allergies.map(\.title).joined(separator: ", "))
                 : allergyQuestion)
                .font(theme.font(.title3, weight: .semibold))
                .fixedSize(horizontal: false, vertical: true)
            if !allergyQuestionTranslation.isEmpty && allergyQuestionTranslation != allergyQuestion {
                Text(allergyQuestionTranslation).font(theme.font(.footnote)).opacity(0.75)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white.opacity(0.16)))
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
