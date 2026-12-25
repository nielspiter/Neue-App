import SwiftUI
import UIKit
import PhotoCore

/// Ergebnis einer Aufnahme für das Speichern: der letzte Zwischenstand mit den fertigen Absätzen.
struct RecordingResult {
    var draft: RecordingDraft
    var duration: Double
}

/// Aufnahme: oben Status, Sprache und das Einverständnis, dann die große Zeit. Darunter wächst die Spur der Aufnahme; von ihrem
/// Schreibpunkt läuft ein Faden zum Text, der gerade entsteht. Unten Markieren, Stopp, Pause.
struct RecordView: View {
    /// Vor dieser Aufnahme wurde „Ja, aufnehmen“ getippt.
    var isConsentConfirmed = true
    let onFinish: (RecordingResult?) -> Void
    @State private var recorder = Recorder.forScreen()
    @State private var confirmDiscard = false
    /// „Stopp“ oder „Verwerfen“ wurde getippt; das jeweils andere gilt dann nicht mehr.
    @State private var hasEnded = false
    /// Das neueste Fähnchen fällt ein.
    @State private var drop: Double = 1
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if typeSize.isAccessibilitySize { languageLabel }
            if !isFailed { consentLine }
            if isFailed {
                failure
            } else {
                bigTime.padding(.top, 2).padding(.bottom, 10)
                if recorder.phase == .interrupted { interruption } else { running }
            }
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .task { await recorder.start() }
        .confirmationDialog(T("rec.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("rec.discard.confirm"), role: .destructive) {
                // Wird schon gesichert, gewinnt das Sichern.
                guard !isEnding else { return }
                hasEnded = true
                Task {
                    await recorder.discard()
                    onFinish(nil)
                }
            }
            Button(T("rec.discard.keep"), role: .cancel) {}
        }
        .interactiveDismissDisabled()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { recorder.appBecameActive() }
        }
    }

    private var isEnding: Bool { hasEnded || recorder.phase == .finishing || recorder.phase == .finished }

    private var isFailed: Bool {
        if case .failed = recorder.phase { return true }
        return false
    }

    // MARK: Kopf

    /// Links Punkt und „Läuft“ in Kopiertinte, rechts Sprache und „auf dem Gerät“, ganz rechts Verwerfen im Menü.
    private var header: some View {
        HStack(alignment: .center, spacing: 8) {
            HStack(spacing: 8) {
                if recorder.phase == .interrupted || recorder.phase == .paused {
                    Image(systemName: "pause.fill").font(.footnote).foregroundStyle(P.ink).iconSize()
                } else {
                    Circle().fill(isRunning ? P.brick : P.voice3).frame(width: 10, height: 10)
                }
                Text(statusText)
                    .font(AppRecipe.Typo.gantari(18, .semibold, relativeTo: .headline))
                    .foregroundStyle(isRunning ? P.brick : P.ink)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 8)
            // Bei sehr großer Schrift steht die Sprache in der Zeile darunter.
            if !typeSize.isAccessibilitySize, !isFailed, recorder.phase != .interrupted { languageLabel }
            Menu {
                Button(T("rec.discard"), systemImage: "trash", role: .destructive) { confirmDiscard = true }
                    .disabled(isEnding)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(P.ink)
                    .iconSize()
                    .frame(width: 44, height: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("common.more"))
            .opacity(isEnding ? 0.4 : 1)
            .disabled(isEnding)
        }
        .frame(minHeight: 44)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var isRunning: Bool { recorder.phase == .recording }

    /// Bleibt während der ganzen Aufnahme sichtbar: bestätigt oder, wenn die Frage unter „Ich“ abgeschaltet ist, als Erinnerung.
    private var consentLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            if isConsentConfirmed { Image(systemName: "checkmark").font(.caption.weight(.semibold)).iconSize() }
            Text(isConsentConfirmed ? T("rec.consentDone") : T("consent.title"))
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.subheadline)
        .foregroundStyle(P.muted)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }

    private var languageLabel: some View {
        Text(languageLine)
            .font(.subheadline)
            .foregroundStyle(P.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }

    private var statusText: String {
        switch recorder.phase {
        case .recording: return T("rec.state.running")
        case .paused: return T("rec.state.paused")
        case .interrupted: return T("rec.state.interrupted")
        case .finishing: return T("rec.state.finishing")
        case .preparing, .idle: return T("rec.state.preparing")
        case .finished: return T("rec.state.done")
        case .failed: return T("rec.state.failed")
        }
    }

    /// „Deutsch · auf dem Gerät“ oder „Deutsch · nur Ton“, wenn das iPhone die Sprache nicht ohne Internet abschreibt.
    private var languageLine: String {
        let code = String(recorder.languageCode.prefix(2))
        let locale = AppLanguageChoice.locale
        let name = locale.localizedString(forLanguageCode: code)?.capitalized(with: locale) ?? recorder.languageCode
        switch recorder.transcription {
        case .on, .stalled: return T("rec.lang.onDevice", name)
        case .unsupported, .notAllowed: return T("rec.lang.audioOnly", name)
        }
    }

    // MARK: Zeit und Live-Abschrift

    private var bigTime: some View {
        Text(TimeText.clock(recorder.elapsed))
            .font(AppRecipe.Typo.gantari(96, .light, relativeTo: .largeTitle))
            .monospacedDigit()
            .tracking(-3)
            .foregroundStyle(recorder.phase == .interrupted || recorder.phase == .paused ? P.muted : P.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            // Schon in der Grundgröße riesig; weiter wachsen würde nur den Text darunter verdrängen.
            .dynamicTypeSize(...DynamicTypeSize.large)
            .accessibilityLabel(T("rec.elapsed.a11y", TimeText.clock(recorder.elapsed)))
    }

    /// Spur, Faden und Text. Der Text nimmt genau den freien Platz; längerer läuft oben hinaus und blendet dort aus.
    @ViewBuilder private var running: some View {
        VStack(alignment: .leading, spacing: 0) {
            scaleLabel.frame(height: RecordingTrack.height, alignment: .bottomTrailing)
            Group {
                if notice != nil {
                    // Ein Hinweis kann bei großer Schrift länger sein als der Platz.
                    ScrollView { noticeText.padding(.top, 14) }.scrollBounceBehavior(.basedOnSize)
                } else {
                    Color.clear
                        .overlay(alignment: .bottomLeading) { liveText }
                        .clipped()
                        .mask(VStack(spacing: 0) {
                            LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 30)
                            Color.black
                        })
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.leading, 20)
        }
        .background { track(reduceMotion ? 1 : drop) }
        .padding(.bottom, 24)
        controls
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.bottom, ScreenEdge.gap(42))
    }

    private func track(_ drop: Double) -> some View {
        let span = RecordingTrack.span(for: recorder.elapsed)
        let level = Double(recorder.levels.last ?? 0)
        return RecordingTrack(band: trackBand, elapsed: recorder.elapsed, span: span, level: level, drop: drop,
                              mode: recorder.phase == .interrupted ? .halted : isRunning ? .running : .waiting, reduceMotion: reduceMotion)
            .animation(.linear(duration: 0.12), value: level)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.4), value: span)
    }

    /// Alles grau: Wer spricht, vergibt man erst danach.
    private var trackBand: Band {
        var spans = recorder.segments.map { Band.Span(start: $0.start, end: $0.end, voice: .unknown) }
        // Was gerade gesprochen wird, hat noch keinen Absatz.
        let last = spans.last?.end ?? 0
        if !recorder.liveText.isEmpty, recorder.elapsed > last { spans.append(Band.Span(start: last, end: recorder.elapsed, voice: .unknown)) }
        return Band(spans: spans, marks: recorder.marks, duration: 1,
                    holes: recorder.gaps.filter(GapText.hasNoAudio).map { Band.Hole(start: $0.start, end: $0.start) })
    }

    /// Ende der Skala; weicht dem Punkt aus.
    private var scaleLabel: some View {
        let span = RecordingTrack.span(for: recorder.elapsed)
        return Text(T("folders.minutes", Int(span / 60)))
            .font(.footnote).foregroundStyle(P.muted)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .opacity(recorder.elapsed / span > 0.8 ? 0 : 1)
            .animation(.easeOut(duration: 0.3), value: recorder.elapsed / span > 0.8)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .accessibilityHidden(true)
    }

    /// Mitlauftext, unten verankert: der Satz, der gerade entsteht, dunkel; ältere Absätze darüber blasser.
    @ViewBuilder
    private var liveText: some View {
        if recorder.segments.isEmpty && recorder.liveText.isEmpty {
            Text(T("rec.waiting")).liveStyle(P.muted)
        } else {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(liveEntries, id: \.id) { entry in
                    Text(entry.text).liveStyle(entry.current ? P.ink : P.faded)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder private var noticeText: some View {
        if let notice {
            VStack(alignment: .leading, spacing: 14) {
                Text(notice).liveStyle(P.ink)
                if recorder.phase == .failed(.microphone) || recorder.transcription == .notAllowed {
                    Button(T("rec.openSettings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(.plain)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(P.brick)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("rec.openSettings")
                }
            }
        }
    }

    // MARK: Unterbrochen und nicht möglich

    /// Mikrofon belegt oder Speicher voll: kein Punkt, kein Faden, der letzte Satz bleibt als Beleg stehen.
    @ViewBuilder private var interruption: some View {
        let isFull = recorder.storageFull
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                scaleLabel
                    .frame(height: RecordingTrack.height, alignment: .bottomTrailing)
                    .background { track(1) }
                Text(isFull ? T("rec.halt.full.title") : T("rec.halt.mic.title"))
                    .font(AppRecipe.Typo.gantari(28, .semibold, relativeTo: .title)).foregroundStyle(P.ink)
                    .bigTitle()
                    .padding(.top, 36)
                Text(isFull ? T("rec.halt.full.body") : recorder.offersResume ? T("rec.halt.mic.retry") : T("rec.halt.mic.body"))
                    .font(.body).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(P.brick).iconSize()
                    Text(T("rec.halt.saved", TimeText.clock(recorder.elapsed))).font(.body).monospacedDigit().foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .padding(.top, 22)
                if let last = liveEntries.last {
                    Text(last.text).liveStyle(P.faded)
                        .padding(.leading, 20)
                        .overlay(alignment: .leading) { RoundedRectangle(cornerRadius: 1.5).fill(P.voice3).frame(width: 3).padding(.vertical, 4) }
                        .padding(.top, 26)
                }
            }
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        VStack(spacing: 10) {
            if recorder.offersResume {
                Button(T("rec.halt.resume")) { Haptics.tap(); recorder.resume() }
                    .buttonStyle(PillButtonStyle())
            }
            Button(T("rec.halt.stop")) { Haptics.tap(); finish() }
                .buttonStyle(PillButtonStyle(isOutline: true))
        }
        .disabled(isEnding)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.bottom, ScreenEdge.gap(46))
    }

    /// Es wird gar nicht aufgenommen: der Grund und ein Knopf zum Schließen.
    @ViewBuilder private var failure: some View {
        ScrollView { noticeText.padding(.top, 34) }.scrollBounceBehavior(.basedOnSize)
        Button(T("rec.close")) { onFinish(nil) }
            .buttonStyle(PillButtonStyle(isOutline: true))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 8)
            .padding(.bottom, ScreenEdge.gap(46))
    }

    /// Warum es gerade nicht wie erwartet läuft; hat Vorrang vor dem Mitlauftext.
    private var notice: String? {
        switch recorder.phase {
        case .failed(.microphone): return T("rec.error.mic")
        case .failed(.space): return T("rec.error.space")
        case .failed(.start): return T("rec.error.start")
        default: break
        }
        switch recorder.transcription {
        case .on: return nil
        case .unsupported: return T("rec.noTranscript")
        case .notAllowed: return T("rec.speechNotAllowed")
        case .stalled: return T("rec.stalled")
        }
    }

    private struct LiveEntry {
        let id: String
        let text: String
        let current: Bool
    }

    /// Die letzten Absätze und der Satz, der gerade erkannt wird. Was oben nicht mehr passt, wird abgeschnitten.
    private var liveEntries: [LiveEntry] {
        let live = recorder.liveText.trimmingCharacters(in: .whitespacesAndNewlines)
        var entries = recorder.segments.suffix(live.isEmpty ? 7 : 6).map {
            LiveEntry(id: $0.id.uuidString, text: $0.text, current: false)
        }
        if live.isEmpty {
            if let last = entries.popLast() { entries.append(LiveEntry(id: last.id, text: last.text, current: true)) }
        } else {
            entries.append(LiveEntry(id: "live", text: Self.tail(live, max: 260), current: true))
        }
        return entries
    }

    /// Ende eines langen Textes, an einer Wortgrenze gekürzt, mit „…“ vorn.
    static func tail(_ text: String, max count: Int) -> String {
        guard text.count > count else { return text }
        let cut = String(text.suffix(count))
        if let space = cut.firstIndex(of: " ") {
            return "… " + String(cut[cut.index(after: space)...])
        }
        return "… " + cut
    }

    // MARK: Knöpfe

    private var controls: some View {
        HStack(alignment: .top, spacing: 0) {
            RoundKey(title: T("rec.mark"), symbol: "flag", size: 64, action: mark)
                .disabled(!recorder.isActive)
                .accessibilityValue(marksText)
            Spacer(minLength: 0)
            stopKey
            Spacer(minLength: 0)
            RoundKey(title: recorder.phase == .paused ? T("rec.resume") : T("rec.pause"),
                     symbol: recorder.phase == .paused ? "play.fill" : "pause.fill", size: 64) {
                if recorder.phase == .paused { recorder.resume() } else { recorder.pause() }
            }
            .disabled(!recorder.isActive)
        }
        .padding(.horizontal, typeSize.isAccessibilitySize ? 0 : 14)
    }

    /// Beendet und sichert.
    private var stopKey: some View {
        RoundKey(title: recorder.phase == .finishing ? T("rec.state.finishing") : T("rec.stop"), symbol: "stop.fill", size: 84,
                 isMain: true, isBusy: recorder.phase == .finishing, action: finish)
            .disabled(isEnding)
            .accessibilityLabel(T("rec.stop"))
    }

    private var marksText: String {
        switch recorder.marks.count {
        case 0: return ""
        case 1: return T("rec.marks.one")
        default: return T("rec.marks.n", recorder.marks.count)
        }
    }

    /// Das Fähnchen fällt sofort am Schreibpunkt ein.
    private func mark() {
        var still = Transaction()
        still.disablesAnimations = true
        withTransaction(still) {
            drop = 0
            recorder.mark()
        }
        DispatchQueue.main.async { withAnimation(.easeIn(duration: 0.18)) { drop = 1 } }
        AccessibilityNotification.Announcement(marksText).post()
    }

    private func finish() {
        guard !recorder.isDemo else { onFinish(nil); return }
        guard !isEnding else { return }
        hasEnded = true
        confirmDiscard = false
        Task {
            await recorder.stop()
            guard recorder.elapsed >= 1 else {
                await recorder.discard()
                onFinish(nil)
                return
            }
            var draft = recorder.draft
            draft.segments = recorder.segments
            draft.gaps = recorder.gaps
            onFinish(RecordingResult(draft: draft, duration: recorder.elapsed))
        }
    }
}

private extension Text {
    /// Schrift des Mitlauftextes (23/31).
    func liveStyle(_ color: Color) -> some View {
        font(AppRecipe.Typo.gantari(23, .regular, relativeTo: .title3))
            .foregroundStyle(color)
            .lineSpacing(3.5)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Runder Knopf mit dem Wort darunter: Markieren, Stopp, Pause.
struct RoundKey: View {
    let title: String
    let symbol: String
    let size: CGFloat
    var isMain = false
    var isBusy = false
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled
    private typealias P = AppRecipe.Palette

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle().fill(isMain ? P.brick : P.card)
                    if !isMain { Circle().stroke(P.line, lineWidth: 1) }
                    if isBusy {
                        ProgressView().tint(P.onBrick)
                    } else if isMain {
                        RoundedRectangle(cornerRadius: 4, style: .continuous).fill(P.onBrick).frame(width: 21, height: 21)
                    } else {
                        Image(systemName: symbol).font(.system(size: 23, weight: .medium)).foregroundStyle(P.ink)
                    }
                }
                .frame(width: size, height: size)
                .frame(height: 84)
                Text(title)
                    .font(AppRecipe.Typo.gantari(16, .semibold, relativeTo: .callout))
                    .foregroundStyle(P.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: 96)
            .contentShape(Rectangle())
            .opacity(isEnabled || isBusy ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}
