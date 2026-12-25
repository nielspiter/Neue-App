import SwiftUI
import UIKit
import PhotoCore

/// Ergebnis einer Aufnahme für das Speichern: der letzte Zwischenstand mit den fertigen Absätzen.
struct RecordingResult {
    var draft: RecordingDraft
    var duration: Double
}

/// Aufnahme: oben Status, Sprache und die Frage nach der Einwilligung, dann die große Zeit. Die Live-Abschrift läuft
/// unten direkt über dem Pegel mit, ältere Zeilen wandern nach oben und werden blasser. Darunter Markieren, Pause, Stopp.
struct RecordView: View {
    let onFinish: (RecordingResult?) -> Void
    @State private var recorder = Recorder.forScreen()
    @State private var confirmDiscard = false
    /// „Stopp“ oder „Verwerfen“ wurde getippt; das jeweils andere gilt dann nicht mehr.
    @State private var hasEnded = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            if typeSize.isAccessibilitySize { languageLabel }
            Text(T("rec.consentAsk"))
                .font(.subheadline)
                .foregroundStyle(P.muted)
                .fixedSize(horizontal: false, vertical: true)
            bigTime
                .padding(.top, 10)
            // Nimmt genau den freien Platz; längerer Text läuft oben hinaus und blendet dort aus.
            Color.clear
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .bottomLeading) { liveText }
                .clipped()
                .mask(VStack(spacing: 0) {
                    LinearGradient(colors: [.clear, .clear, .black], startPoint: .top, endPoint: .bottom).frame(height: 44)
                    Color.black
                })
                .padding(.top, 8)
                .padding(.bottom, 24)
            levelBlock
            if isFailed {
                failureKeys.padding(.top, 16)
            } else {
                controls.padding(.top, 16).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                stopField.padding(.top, 10).dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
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

    /// Links „▎Läuft“ in Kopiertinte, rechts Sprache und „auf dem Gerät“, ganz rechts Verwerfen im Menü.
    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(P.brick)
                    .frame(width: 3, height: 16)
                    .opacity(recorder.phase == .recording ? 1 : 0.35)
                Text(statusText)
                    .font(AppRecipe.Typo.gantari(16, .semibold, relativeTo: .headline))
                    .foregroundStyle(P.brick)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 8)
            // Bei sehr großer Schrift steht die Sprache in der Zeile darunter.
            if !typeSize.isAccessibilitySize { languageLabel }
            Menu {
                Button(T("rec.discard"), systemImage: "trash", role: .destructive) { confirmDiscard = true }
                    .disabled(isEnding)
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(P.ink)
                    .iconSize()
                    .frame(width: 36, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("common.more"))
            .opacity(isEnding ? 0.4 : 1)
            .disabled(isEnding)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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
        Text(Self.bigClock(recorder.elapsed))
            .font(AppRecipe.Typo.gantari(88, .light, relativeTo: .largeTitle))
            .monospacedDigit()
            .tracking(-2)
            .foregroundStyle(P.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            // Schon in der Grundgröße riesig; weiter wachsen würde nur den Text darunter verdrängen.
            .dynamicTypeSize(...DynamicTypeSize.large)
            .accessibilityLabel(T("rec.elapsed.a11y", TimeText.clock(recorder.elapsed)))
    }

    /// Große Zeit mit zweistelligen Minuten („07:42“), ab einer Stunde „1:07:42“.
    static func bigClock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    /// Mitlauftext, unten verankert: der Satz, der gerade entsteht, dunkel; ältere Absätze darüber blasser.
    @ViewBuilder
    private var liveText: some View {
        if let notice {
            VStack(alignment: .leading, spacing: 14) {
                Text(notice).liveStyle(P.ink)
                if recorder.phase == .failed(.microphone) || recorder.transcription == .notAllowed {
                    Button(T("rec.openSettings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(P.brick)
                    .frame(minHeight: 44)
                    .accessibilityIdentifier("rec.openSettings")
                }
            }
        } else if recorder.segments.isEmpty && recorder.liveText.isEmpty {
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

    /// Warum es gerade nicht wie erwartet läuft; hat Vorrang vor dem Mitlauftext.
    private var notice: String? {
        switch recorder.phase {
        case .failed(.microphone): return T("rec.error.mic")
        case .failed(.space): return T("rec.error.space")
        case .failed(.start): return T("rec.error.start")
        case .interrupted: return recorder.storageFull ? T("rec.storageFull") : T("rec.interrupted")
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

    // MARK: Pegel und Knöpfe

    /// Pegel als Striche in Kopiertinte; ab der ersten Markierung darunter ihre Anzahl.
    private var levelBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            LevelBars(levels: recorder.levels, active: recorder.phase == .recording)
                .frame(height: 34)
                .frame(maxWidth: .infinity)
            if !recorder.marks.isEmpty {
                Label(recorder.marks.count == 1 ? T("rec.marks.one") : T("rec.marks.n", recorder.marks.count),
                      systemImage: "flag.fill")
                    .font(.subheadline)
                    .foregroundStyle(P.muted)
                    .labelStyle(TintedIconLabel())
            }
        }
    }

    /// Statt Stopp, wenn gar nicht aufgenommen wird.
    private var failureKeys: some View {
        OutlineKey(title: T("rec.close"), symbol: "xmark") { onFinish(nil) }
    }

    private var controls: some View {
        HStack(spacing: 10) {
            OutlineKey(title: T("rec.mark"), symbol: "flag") { recorder.mark() }
                .disabled(!recorder.isActive)
            OutlineKey(title: isHalted ? T("rec.resume") : T("rec.pause"), symbol: isHalted ? "play.fill" : "pause") {
                if isHalted { recorder.resume() } else { recorder.pause() }
            }
            .disabled(!recorder.isActive)
        }
    }

    private var isHalted: Bool { recorder.phase == .paused || recorder.phase == .interrupted }

    /// Breites Stopp-Feld in Kopiertinte (beendet und sichert).
    private var stopField: some View {
        Button {
            Haptics.tap()
            finish()
        } label: {
            HStack(spacing: 14) {
                if recorder.phase == .finishing {
                    ProgressView().tint(P.onBrick)
                } else {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(P.onBrick)
                        .frame(width: 16, height: 16)
                }
                Text(recorder.phase == .finishing ? T("rec.state.finishing") : T("rec.stop"))
                    .font(AppRecipe.Typo.gantari(21, .semibold, relativeTo: .title3))
                    .foregroundStyle(P.onBrick)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(P.brick, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(isEnding)
        .accessibilityLabel(T("rec.stop"))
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
    /// Schrift des Mitlauftextes.
    func liveStyle(_ color: Color) -> some View {
        font(AppRecipe.Typo.gantari(22, .regular, relativeTo: .title3))
            .foregroundStyle(color)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Heller Knopf mit Haarlinie, Symbol und Wort nebeneinander (Markieren, Pause).
struct OutlineKey: View {
    let title: String
    let symbol: String
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 10) {
                if !typeSize.isAccessibilitySize { Image(systemName: symbol).font(.body.weight(.semibold)) }
                Text(title)
                    .font(AppRecipe.Typo.gantari(17, .semibold, relativeTo: .headline))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(AppRecipe.Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(AppRecipe.Palette.card, in: Capsule())
            .overlay(Capsule().stroke(AppRecipe.Palette.line, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(isEnabled ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

/// Pegel als senkrechte Striche (neueste rechts).
struct LevelBars: View {
    let levels: [Float]
    let active: Bool

    var body: some View {
        GeometryReader { geo in
            let count = levels.count
            let width = geo.size.width / CGFloat(max(count, 1))
            HStack(alignment: .center, spacing: 0) {
                ForEach(Array(levels.enumerated()), id: \.offset) { _, level in
                    Capsule()
                        .fill(AppRecipe.Palette.brick.opacity(active ? 1 : 0.3))
                        .frame(width: max(2, width * 0.55), height: max(4, geo.size.height * CGFloat(level)))
                        .frame(width: width)
                }
            }
            .frame(maxHeight: .infinity)
        }
        .accessibilityHidden(true)
    }
}
