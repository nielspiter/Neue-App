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
    /// `false` = der Besuch ließ sich nicht sichern; dann steht das statt „Gemerkt“ da.
    var gemerkt = true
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
            .clipped()
            buttons
        }
        .seitengrund()
        // Der Tick kommt, wenn die Karte steht, nicht schon beim Aufklappen.
        .task {
            if !wenigBewegung {
                try? await Task.sleep(nanoseconds: 600_000_000)
                guard !Task.isCancelled else { return }
            }
            Haptics.tap()
        }
        .onAppear {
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

    /// Beide Hälften müssen ganz zu lesen sein, vor allem der Allergiesatz: Erst wird die Schrift kleiner und der Falz rückt,
    /// erst wenn auch die kleinste Stufe nicht passt, rollt die ganze Karte. Abgeschnitten oder ausgeblendet wird nichts.
    private func tent(hoehe: CGFloat) -> some View {
        ViewThatFits(in: .vertical) {
            if !isLarge {
                karte(40, eigene: .accessibility2, oben: hoehe * 0.667)
                karte(35, eigene: .accessibility2, oben: hoehe * 0.667)
                karte(30, eigene: .accessibility2, oben: hoehe * 0.6)
            }
            // Der Satz für die Bedienung ist nie kleiner als die Übersetzung darunter.
            karte(40, eigene: .accessibility1)
            karte(36, eigene: .accessibility1)
            karte(32, eigene: .xxxLarge)
            karte(28, eigene: .xxLarge)
            karte(25, eigene: .xLarge)
            karte(22, eigene: .large)
            karte(20, eigene: .large)
            ScrollView { karte(32, eigene: .xxxLarge) }
                .scrollBounceBehavior(.basedOnSize)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .frame(maxHeight: hoehe)
    }

    /// Die gefaltete Karte: `satz` ist die Schriftgröße für die Bedienung, `eigene` die größte Schrift für den Gast,
    /// `oben` die Mindesthöhe der oberen Hälfte.
    private func karte(_ satz: CGFloat, eigene: DynamicTypeSize, oben: CGFloat = 0) -> some View {
        VStack(spacing: 0) {
            sentence(satz)
                .frame(maxHeight: .infinity, alignment: .topLeading)
                .rotationEffect(.degrees(zugedreht ? 180 : 0))
                .padding(.horizontal, 24)
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity)
                .frame(minHeight: oben, maxHeight: .infinity)
                .background { falz }
                .rotation3DEffect(.degrees(aufgeklappt || wenigBewegung ? 0 : 80), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.4)
                .opacity(aufgeklappt || wenigBewegung ? 1 : 0)
                .accessibilitySortPriority(1)
            ownText
                .dynamicTypeSize(...eigene)
                .accessibilitySortPriority(2)
        }
        .foregroundStyle(Farbe.schwarz)
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        .tischkarte()
        .accessibilityElement(children: .contain)
        // Die Karte bleibt auch in der dunklen Ansicht weiß, damit die Bedienung sie gut lesen kann.
        .environment(\.colorScheme, .light)
    }

    private var falz: some View {
        LinearGradient(
            stops: [
                .init(color: .white, location: 0.6), .init(color: Color(hex: 0xF1F2F5), location: 0.99),
                .init(color: Color(hex: 0xDADDE3), location: 1)
            ],
            startPoint: .top, endPoint: .bottom
        )
    }

    private func sentence(_ size: CGFloat) -> some View {
        let frage = max(size * (isLarge ? 0.75 : 0.53), 17)
        return VStack(alignment: .leading, spacing: size * 0.4) {
            Text(spokenAttributes(card.sentence))
                .font(.system(size: size, weight: .semibold))
                .tracking(-0.015 * size)
            // Erst die Fassung, dann die Fragen dazu; der Satz des Dienstes meint das normale Gericht und steht dann zuletzt.
            if let fassung = card.fassung {
                Text(spokenAttributes(fassung.text)).font(.system(size: frage, weight: .medium))
            } else if !card.question.isEmpty {
                Text(spokenAttributes(card.question)).font(.system(size: frage, weight: .medium))
            }
            if let fixed = card.fixedQuestion {
                Text(spokenAttributes(fixed)).font(.system(size: frage, weight: .medium))
            } else if let own = card.ownQuestion {
                Text(own).font(.system(size: frage, weight: .medium))
            }
            ForEach(card.weitereFragen, id: \.self) { weitere in
                Text(spokenAttributes(weitere.text)).font(.system(size: frage, weight: .medium))
            }
            if card.fassung != nil, !card.question.isEmpty {
                Text(spokenAttributes(card.question)).font(.system(size: frage, weight: .medium))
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

    /// Für den Gast: was da steht, in der eigenen Sprache. Immer in voller Höhe.
    private var ownText: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let translation = card.translation {
                Text(translation).font(.title3.weight(.semibold))
            } else if !card.dish.orderTips.isEmpty {
                Text(T("dish.tips")).font(.body.weight(.semibold))
                ForEach(card.dish.orderTips, id: \.self) { Text($0).font(.body) }
            }
            if let fassung = card.fassung?.own { Text(fassung).font(.body) }
            if !card.questionTranslation.isEmpty, card.questionTranslation != card.question {
                Text(card.questionTranslation).font(.body)
            }
            if card.fixedQuestion != nil, let own = card.ownQuestion {
                Text(own).font(.body)
            }
            ForEach(card.weitereFragen.compactMap(\.own), id: \.self) { Text($0).font(.body) }
            // Ohne festen Satz in der Sprache der Karte bleibt alles Übrige unübersetzt; eigene Einträge nur, wenn die App die Zutat kennt.
            let offen = card.unuebersetzt
            if !offen.isEmpty {
                Label(T("waiter.uncovered", offen), systemImage: "exclamationmark.triangle")
                    .font(.body.weight(.semibold))
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Knöpfe

    private var buttons: some View {
        VStack(spacing: 10) {
            // Beide Knöpfe sind immer gleich hoch.
            if isLarge {
                // Der Platz gehört der Karte: „Drehen“ steht hier nur als Zeichen (VoiceOver nennt es).
                HStack(spacing: 10) {
                    speakButton
                    turnButton.frame(width: 84)
                }
                .fixedSize(horizontal: false, vertical: true)
            } else {
                HStack(spacing: 10) {
                    speakButton
                    turnButton.frame(width: 130)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            if !gemerkt {
                Warnzeile(text: T("waiter.notsaved")).dynamicTypeSize(...DynamicTypeSize.accessibility1)
            } else if !isLarge {
                Text(T("waiter.saved")).font(.subheadline).foregroundStyle(Farbe.neben)
            }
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
                // In größter Schrift fest, sonst wird der Knopf höher und breiter als sein Platz neben „Vorlesen“.
                Image(systemName: "arrow.counterclockwise")
                    .font(isLarge ? .system(size: 28, weight: .semibold) : nil)
                    .accessibilityHidden(true)
                if !isLarge { Text(T("waiter.turn")).lineLimit(1).minimumScaleFactor(0.5) }
            }
            .frame(minHeight: 56, maxHeight: .infinity)
        }
        .buttonStyle(.secondary)
        .accessibilityLabel(T("waiter.turn"))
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
            let code = part.language ?? AppLanguageChoice.current
            utterance.voice = AVSpeechSynthesisVoice(language: code)
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
            synthesizer.speak(utterance)
        }
    }

    func stop() { synthesizer.stopSpeaking(at: .immediate) }
}
