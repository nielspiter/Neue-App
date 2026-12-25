import SwiftUI
import AVFoundation

extension View {
    /// Alles, was Sprechen auf einer Seite braucht: Erklärseite vor Apples Abfrage, Mikrofon aus beim Verlassen der Seite,
    /// beim Wechsel in eine andere App und bei einem Anruf.
    func speechSupport(_ speech: SpeechInput, asksFirst: Binding<Bool>, start: @escaping () -> Void) -> some View {
        modifier(SpeechSupportModifier(speech: speech, asksFirst: asksFirst, start: start))
    }
}

private struct SpeechSupportModifier: ViewModifier {
    let speech: SpeechInput
    @Binding var asksFirst: Bool
    let start: () -> Void
    @State private var startsAfterIntro = false
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onDisappear { speech.cancel() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .background { speech.interrupt() }
            }
            .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)) { note in
                let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                guard raw == AVAudioSession.InterruptionType.began.rawValue else { return }
                Task { @MainActor in speech.interrupt() }
            }
            .sheet(isPresented: $asksFirst, onDismiss: {
                guard startsAfterIntro else { return }
                startsAfterIntro = false
                start()
            }) {
                MicIntroSheet(
                    onContinue: { startsAfterIntro = true; asksFirst = false },
                    onCancel: { asksFirst = false }
                )
                .keepsTextSize()
            }
    }
}

/// Verständliche Hinweise, wenn Sprechen nicht geht. Mit `hint` steht hier auch die Mitschrift (Suche); „Fragen“ und „Betrug?“
/// zeigen das Zuhören als eigene Seite (`ListeningPage`).
struct SpeechStatusView: View {
    let speech: SpeechInput
    /// Aufforderung, solange noch nichts erkannt ist.
    var hint: String? = nil

    var body: some View {
        switch speech.status {
        case .listening, .finishing:
            if let hint {
                Text(speech.transcript.isEmpty ? hint : speech.transcript)
                    .font(Look.lead)
                    .foregroundStyle(Look.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .boxed()
            }
        case .denied:
            NoticeLine(text: T("ask.speak.denied"))
            SettingsButton()
        case .unavailable:
            NoticeLine(text: T("ask.speak.unavailable"))
        case .nothingHeard:
            NoticeLine(text: T("ask.speak.nothing"))
        case .idle, .starting:
            EmptyView()
        }
    }
}
