import SwiftUI
import AVFoundation
import PhotoCore

/// Bestellkarte zum Hinlegen: Oben liest die Bedienung (auf dem Kopf), unten der Gast.
struct WaiterCardView: View {
    @Environment(\.dynamicTypeSize) private var schriftgrad
    @Environment(\.accessibilityReduceMotion) private var wenigBewegung
    /// Der obere Teil ist der Bedienung zugedreht. „Drehen“ merkt sich die Lage.
    @AppStorage("menuewahl.card.turned") private var zugedreht = true
    @State private var aufgeklappt = false
    @State private var speaker = Speaker()

    let card: OrderCard
    let onClose: () -> Void

    private var isLarge: Bool { schriftgrad.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            header
            GeometryReader { geo in
                ZStack {
                    Tischtuch()
                    tent(hoehe: max(geo.size.height - 48, 200))
                        .padding(.horizontal, 20)
                }
            }
            buttons
        }
        .seitengrund()
        .onAppear {
            Haptics.tap()
            // Solange die Karte auf dem Tisch liegt, bleibt der Bildschirm an.
            UIApplication.shared.isIdleTimerDisabled = true
            withAnimation(wenigBewegung ? nil : Animation.easeOut(duration: 0.45).delay(0.15)) { aufgeklappt = true }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            speaker.stop()
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("waiter.title")).font(.title3.weight(.semibold)).foregroundStyle(Farbe.tinte)
                    .accessibilityAddTraits(.isHeader)
                if !isLarge {
                    Text(T(zugedreht ? "waiter.hint" : "waiter.hint.straight")).font(.subheadline).foregroundStyle(Farbe.neben)
                }
            }
            // Bei größter Schrift gehört der Platz der Karte.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .minimumScaleFactor(0.7)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            SchliessenKnopf(action: onClose)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    // MARK: Karte mit Falz

    private func tent(hoehe: CGFloat) -> some View {
        let oben = hoehe * (isLarge ? 0.55 : 0.667)
        return VStack(spacing: 0) {
            staffText
                .rotationEffect(.degrees(zugedreht ? 180 : 0))
                .padding(.horizontal, 24)
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity)
                .frame(height: oben)
                .background {
                    LinearGradient(
                        stops: [
                            .init(color: .white, location: 0.6), .init(color: Color(hex: 0xF1F2F5), location: 0.99),
                            .init(color: Color(hex: 0xDADDE3), location: 1)
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                }
                .rotation3DEffect(.degrees(aufgeklappt || wenigBewegung ? 0 : 80), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.4)
                .opacity(aufgeklappt || wenigBewegung ? 1 : 0)
                .accessibilitySortPriority(1)
            ownText
                // Auch in größter Schrift ohne getrennte Wörter; was nicht passt, läuft weich aus und rollt.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .frame(height: hoehe - oben)
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [.white.opacity(0), .white], startPoint: .top, endPoint: .bottom)
                        .frame(height: 20).allowsHitTesting(false).accessibilityHidden(true)
                }
                .accessibilitySortPriority(2)
        }
        .foregroundStyle(Farbe.schwarz)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .tischkarte(.white)
        .accessibilityElement(children: .contain)
        // Die Karte bleibt auch in der dunklen Ansicht weiß, damit die Bedienung sie gut lesen kann.
        .environment(\.colorScheme, .light)
    }

    /// Für die Bedienung: so groß, wie es passt; sehr lange Sätze rollen.
    private var staffText: some View {
        ViewThatFits(in: .vertical) {
            sentence(40)
            sentence(35)
            sentence(30)
            sentence(24)
            ScrollView { sentence(24) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func sentence(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: size * 0.4) {
            Text(spokenAttributes(card.sentence))
                .font(.system(size: size, weight: .semibold))
                .tracking(-0.015 * size)
            if !card.question.isEmpty {
                Text(spokenAttributes(card.question)).font(.system(size: max(size * 0.53, 17), weight: .medium))
            }
            if let own = card.ownQuestion {
                Text(own).font(.system(size: max(size * 0.53, 17), weight: .medium))
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// VoiceOver liest den Satz mit der Aussprache der Karte.
    private func spokenAttributes(_ text: String) -> AttributedString {
        var result = AttributedString(text)
        if !card.language.isEmpty { result.languageIdentifier = card.language }
        return result
    }

    /// Für den Gast: was da steht, in der eigenen Sprache.
    private var ownText: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if let translation = card.translation {
                    Text(translation).font(.title3.weight(.semibold))
                } else if !card.dish.orderTips.isEmpty {
                    Text(T("dish.tips")).font(.body.weight(.semibold))
                    ForEach(card.dish.orderTips, id: \.self) { Text($0).font(.body) }
                }
                if !card.questionTranslation.isEmpty, card.questionTranslation != card.question {
                    Text(card.questionTranslation).font(.body).foregroundStyle(Farbe.grauAufWeiss)
                }
                if !card.uncovered.isEmpty {
                    Label(T("waiter.uncovered", Restriction.list(card.uncovered)), systemImage: "exclamationmark.triangle")
                        .font(.body.weight(.semibold))
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    // MARK: Knöpfe

    private var buttons: some View {
        VStack(spacing: 10) {
            if isLarge {
                VStack(spacing: 10) { speakButton; turnButton }
            } else {
                HStack(spacing: 10) {
                    speakButton
                    turnButton.frame(width: 130)
                }
            }
            if !isLarge { Text(T("waiter.saved")).font(.subheadline).foregroundStyle(Farbe.neben) }
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 14)
    }

    private var speakButton: some View {
        Button { speaker.say(card.spoken) } label: {
            HStack(spacing: 10) {
                Image(systemName: "speaker.wave.2").accessibilityHidden(true)
                Text(T("waiter.speak")).lineLimit(1).minimumScaleFactor(0.5)
            }
        }
        .buttonStyle(.primary)
    }

    private var turnButton: some View {
        Button {
            Haptics.tick()
            withAnimation(wenigBewegung ? nil : Animation.easeInOut(duration: 0.35)) { zugedreht.toggle() }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "arrow.counterclockwise").accessibilityHidden(true)
                Text(T("waiter.turn")).lineLimit(1).minimumScaleFactor(0.5)
            }
        }
        .buttonStyle(.secondary)
        .accessibilityHint(T("waiter.turn.hint"))
    }
}

/// Vorlesen über die Sprachausgabe des Systems (läuft auf dem Gerät, nichts wird verschickt).
final class Speaker {
    private let synthesizer = AVSpeechSynthesizer()

    /// Liest die Teile nacheinander; ohne Sprache gilt die des iPhones.
    func say(_ parts: [(text: String, language: String?)]) {
        synthesizer.stopSpeaking(at: .immediate)
        for part in parts {
            let utterance = AVSpeechUtterance(string: part.text)
            let code = part.language ?? Locale.current.language.languageCode?.identifier ?? "de"
            utterance.voice = AVSpeechSynthesisVoice(language: code)
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
            synthesizer.speak(utterance)
        }
    }

    func stop() { synthesizer.stopSpeaking(at: .immediate) }
}
