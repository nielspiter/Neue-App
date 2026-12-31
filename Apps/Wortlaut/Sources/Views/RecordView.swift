import SwiftUI
import UIKit
import PhotoCore

/// Ergebnis einer Aufnahme für das Speichern: der letzte Zwischenstand mit den fertigen Absätzen.
struct RecordingResult {
    var draft: RecordingDraft
    var duration: Double
}

/// Aufnahme: oben „Nimmt auf“ mit rotem Punkt, darunter die Zeit und das Einverständnis. Die Spur wandert unter dem festen Schreibpunkt
/// nach links; vom Punkt läuft der Faden zum Satz, der gerade entsteht. Unten Markieren, Stopp, Pause.
struct RecordView: View {
    /// Vor dieser Aufnahme wurde „Ja, aufnehmen“ getippt.
    var isConsentConfirmed = true
    let onFinish: (RecordingResult?) -> Void
    /// Statt aufzunehmen eine vorhandene Tonaufnahme übernehmen (gesperrtes Mikrofon, neue Gestaltung).
    var onImport: () -> Void = {}
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Kann das iPhone die Sprache ohne Internet abschreiben? Nur dann verspricht `audioOnly`, dass der Text danach kommt.
    @State private var speechPack = SpeechPack()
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
            if isBold, recorder.phase == .failed(.microphone) {
                MicrophoneBlocked(onSettings: openSettings, onImport: onImport) { onFinish(nil) }
            } else {
                header
                if isFailed {
                    failure
                } else {
                    bigTime
                    consentLine
                    if recorder.phase == .interrupted {
                        interruption
                    } else if showsAudioOnly {
                        audioOnly
                    } else {
                        running
                    }
                }
            }
        }
        .padding(.horizontal, AppRecipe.margin)
        .padding(.top, 4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .task { await recorder.start() }
        .task(id: recorder.transcription) { await checkLanguage() }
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
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            // „Stopp“ auf dem Sperrbildschirm geht denselben Weg wie der Knopf hier.
            RecordingRemote.stop = { if claimEnd() { await save() } }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            RecordingRemote.stop = nil
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { recorder.appBecameActive() }
        }
    }

    private var isEnding: Bool { hasEnded || recorder.phase == .finishing || recorder.phase == .finished }

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    private var showsAudioOnly: Bool { isBold && recorder.transcription == .notAllowed && speechPack.worksOffline }

    private func checkLanguage() async {
        guard isBold, recorder.transcription == .notAllowed, !recorder.isDemo else { return }
        #if DEBUG
        // Der Simulator der Bilder hat keine Spracherkennung auf dem Gerät.
        if PhotoMode.isOn { return }
        #endif
        await speechPack.check(recorder.languageCode)
    }

    private var isFailed: Bool {
        if case .failed = recorder.phase { return true }
        return false
    }

    // MARK: Kopf

    /// Links der Zustand, rechts Sprache und Verwerfen im Menü.
    private var header: some View {
        HStack(alignment: .center, spacing: 8) {
            statusLine
            Spacer(minLength: 8)
            // Ohne Aufnahme gibt es nichts zu verwerfen: Dann gibt es den Knopf nicht, auch nicht unsichtbar für VoiceOver.
            if !isFailed {
                Menu {
                    Section(languageLine) {
                        Button(T("rec.discard"), systemImage: "trash", role: .destructive) { confirmDiscard = true }
                            .disabled(isEnding)
                    }
                } label: {
                    HeadIcon(symbol: "ellipsis")
                }
                .accessibilityLabel(T("common.more"))
                .opacity(isEnding ? 0.4 : 1)
                .disabled(isEnding)
            }
        }
        .frame(minHeight: 44)
    }

    /// Punkt und „Nimmt auf“. Der Punkt ist nur dann rot, wenn wirklich aufgenommen wird.
    private var statusLine: some View {
        HStack(spacing: 10) {
            if recorder.phase == .interrupted || recorder.phase == .paused {
                Image(systemName: "pause.fill").font(.footnote).foregroundStyle(P.ink).iconSize()
            } else {
                Circle().fill(isRunning ? P.recording : P.voice3).frame(width: 13, height: 13)
            }
            Text(statusText)
                .typo(23, .semibold, relativeTo: .title2)
                .foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var isRunning: Bool { recorder.phase == .recording }

    /// Bestätigt steht es fest da. Ist die Frage im Profil abgeschaltet, bleibt sie als Frage stehen und behauptet nichts.
    private var consentLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            if isConsentConfirmed { Image(systemName: "checkmark").fontWeight(.semibold).accessibilityHidden(true) }
            Text(isConsentConfirmed ? T("rec.consentDone") : T("consent.title"))
        }
        .font(.subheadline)
        .foregroundStyle(P.muted)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 4)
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
            .typo(showsAudioOnly && SmallScreen.isSmall ? 50 : 60, .light, relativeTo: .largeTitle)
            .monospacedDigit()
            .tracking(-1.5)
            .foregroundStyle(recorder.phase == .interrupted || recorder.phase == .paused ? P.muted : P.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            // Schon in der Grundgröße groß; weiter wachsen würde nur den Text darunter verdrängen.
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityLabel(T("rec.elapsed.a11y", TimeText.clock(recorder.elapsed)))
    }

    /// Ältere Sätze, Spur, Faden und der Satz, der entsteht. Nichts wird mitten in einer Zeile abgeschnitten: Was nicht passt,
    /// fehlt ganz.
    @ViewBuilder private var running: some View {
        if notice == nil { olderText }
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(height: RecordingTrack.height)
            Group {
                if notice != nil {
                    // Ein Hinweis kann bei großer Schrift länger sein als der Platz.
                    ViewThatFits(in: .vertical) {
                        noticeText
                        ScrollView { noticeText }
                    }
                } else {
                    liveText
                }
            }
            .padding(.leading, ThreadPath.indent)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background { track(reduceMotion ? 1 : drop) }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.top, notice == nil ? 14 : 30)
        .padding(.bottom, 20)
        controls
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.bottom, ScreenEdge.gap(42))
    }

    // MARK: Nur Ton (neue Gestaltung)

    /// Spracherkennung nicht erlaubt: Statt auf Text zu warten, der nicht kommt, zeigt die Spur den Ton. Darunter der Weg zum Text danach, in
    /// Schritten und ohne Knopf: Ändert man jetzt die Erlaubnis, beendet iOS die App und mit ihr die Aufnahme.
    @ViewBuilder private var audioOnly: some View {
        let isSmall: Bool = SmallScreen.isSmall
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                LevelTrack(levels: recorder.levels, isRunning: isRunning, reduceMotion: reduceMotion)
                    .frame(height: isSmall ? 56 : 84)
                    .padding(.top, isSmall ? 18 : 34)
                if !recorder.marks.isEmpty {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Image(systemName: "flag.fill").font(.caption).accessibilityHidden(true)
                        Text(marksText)
                    }
                    .font(.subheadline)
                    .foregroundStyle(P.muted)
                    .padding(.top, 8)
                }
                Text(audioOnlyTitle)
                    .typo(isSmall ? 23 : 28, .semibold, relativeTo: .title)
                    .foregroundStyle(P.ink)
                    .bigTitle()
                    .padding(.top, isSmall ? 14 : 32)
                VStack(spacing: 0) {
                    ForEach(Array(Self.audioOnlySteps.enumerated()), id: \.offset) { index, text in
                        ThreadStep(number: index + 1, count: Self.audioOnlySteps.count, gap: isSmall ? 10 : 18, isCentered: true) {
                            StepLine(text: text, size: isSmall ? 16 : 18)
                        }
                    }
                }
                .padding(.top, isSmall ? 8 : 14)
            }
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(maxHeight: .infinity)
        controls
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 8)
            .padding(.bottom, ScreenEdge.gap(42))
    }

    /// „Der Ton läuft“ nur, solange er wirklich läuft.
    private var audioOnlyTitle: String { isRunning ? T("only.audio") + "\n" + T("only.text") : T("only.text") }

    static var audioOnlySteps: [String] {
        [T("only.step.stop", T("rec.stop")), T("only.step.allow"), T("only.step.redo", T("transcript.redo"))]
    }

    /// Die letzten fertigen Sätze, blasser, unten verankert: so viele, wie ganz hineinpassen.
    @ViewBuilder private var olderText: some View {
        let texts = olderLines
        if !texts.isEmpty, !typeSize.isAccessibilitySize {
            ViewThatFits(in: .vertical) {
                olderBlock(texts.suffix(3))
                olderBlock(texts.suffix(2))
                olderBlock(texts.suffix(1))
                Color.clear.frame(height: 1)
            }
            .frame(maxWidth: .infinity, minHeight: 0, idealHeight: 150, maxHeight: 150, alignment: .bottomLeading)
            .padding(.top, 14)
        }
    }

    private func olderBlock(_ texts: ArraySlice<String>) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(Array(texts.enumerated()), id: \.offset) { _, text in
                Text(text)
                    .typo(18, .regular, relativeTo: .body)
                    .foregroundStyle(P.faded)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func track(_ drop: Double) -> some View {
        let level = Double(recorder.levels.last ?? 0)
        return RecordingTrack(band: trackBand, elapsed: recorder.elapsed, level: level, drop: drop,
                              mode: recorder.phase == .interrupted ? .halted : isRunning ? .running : .waiting, reduceMotion: reduceMotion)
            .animation(.linear(duration: 0.12), value: level)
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

    /// Der Satz, der gerade entsteht. Wird er länger als der Platz, fällt vorn ein ganzes Stück weg.
    @ViewBuilder
    private var liveText: some View {
        if let current = currentLine {
            ViewThatFits(in: .vertical) {
                Text(Self.tail(current, max: 110)).liveStyle(P.ink)
                Text(Self.tail(current, max: 80)).liveStyle(P.ink)
                Text(Self.tail(current, max: 56)).liveStyle(P.ink)
                Text(Self.tail(current, max: 34)).liveStyle(P.ink)
            }
            .accessibilityLabel(current)
        } else {
            Text(T("rec.waiting")).liveStyle(P.muted)
        }
    }

    @ViewBuilder private var noticeText: some View {
        if let notice {
            // Kein Weg in die Einstellungen, solange aufgenommen wird: Ändert man dort eine Erlaubnis, beendet iOS die App.
            Text(notice).noticeStyle(P.ink)
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    // MARK: Unterbrochen und nicht möglich

    /// Mikrofon belegt oder Speicher voll: kein Punkt, kein Faden, der letzte Satz bleibt als Beleg stehen.
    @ViewBuilder private var interruption: some View {
        let isFull = recorder.storageFull
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                track(1).frame(height: RecordingTrack.axis + 16).padding(.top, 22)
                Text(isFull ? T("rec.halt.full.title") : T("rec.halt.mic.title"))
                    .typo(28, .semibold, relativeTo: .title).foregroundStyle(P.ink)
                    .bigTitle()
                    .padding(.top, 28)
                Text(isFull ? T("rec.halt.full.body") : recorder.offersResume ? T("rec.halt.mic.retry") : T("rec.halt.mic.body"))
                    .font(.body).foregroundStyle(P.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "checkmark").font(.body.weight(.semibold)).foregroundStyle(P.ink).iconSize()
                    Text(T("rec.halt.saved", TimeText.clock(recorder.elapsed))).font(.body).monospacedDigit().foregroundStyle(P.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                .padding(.top, 22)
                if let last = currentLine {
                    Text(Self.tail(last, max: 260)).noticeStyle(P.faded)
                        .padding(.leading, ThreadPath.indent)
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
        .padding(.top, typeSize.isAccessibilitySize ? 16 : 0)
        .padding(.bottom, ScreenEdge.gap(46))
        // Bei großer Schrift blättert der Text darunter weg; die Linie trennt ihn vom Knopf.
        .background { P.paper.padding(.horizontal, -AppRecipe.margin) }
        .overlay(alignment: .top) {
            if typeSize.isAccessibilitySize { Rectangle().fill(P.line).frame(height: 1).padding(.horizontal, -AppRecipe.margin) }
        }
    }

    /// Es wird gar nicht aufgenommen: der Grund, und als großer Knopf das, was hilft. Fehlt das Mikrofon, führt er in die Einstellungen.
    @ViewBuilder private var failure: some View {
        ScrollView { noticeText.padding(.top, 34) }.scrollBounceBehavior(.basedOnSize)
        VStack(spacing: 6) {
            if recorder.phase == .failed(.microphone) {
                Button(T("rec.openSettings"), action: openSettings)
                    .buttonStyle(PillButtonStyle())
                    .accessibilityIdentifier("rec.openSettings")
                closeKey
            } else {
                Button(T("common.retry"), action: startAgain)
                    .buttonStyle(PillButtonStyle())
                    .accessibilityIdentifier("rec.retry")
                closeKey
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.top, 8)
        .padding(.bottom, ScreenEdge.gap(38))
    }

    private var closeKey: some View {
        Button { onFinish(nil) } label: {
            Text(T("rec.close"))
                .typo(17, .semibold, relativeTo: .headline).foregroundStyle(P.ink)
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("rec.close")
    }

    /// Nach zu wenig Speicher oder einem gescheiterten Start: mit einer frischen Aufnahme noch einmal, ohne die Seite zu verlassen.
    private func startAgain() {
        let next = Recorder.forScreen()
        recorder = next
        Task { await next.start() }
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

    private var live: String { recorder.liveText.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Der Satz am Faden: was gerade erkannt wird, sonst der letzte fertige.
    private var currentLine: String? { live.isEmpty ? recorder.segments.last?.text : live }

    private var olderLines: [String] {
        (live.isEmpty ? recorder.segments.dropLast() : recorder.segments[...]).suffix(3).map(\.text)
    }

    /// Ende eines langen Textes, an einer Wortgrenze, mit „…“ vorn. Vorn fällt immer gleich ein halbes Stück weg: So steht der Rest
    /// ruhig, statt bei jedem neuen Wort umzubrechen.
    static func tail(_ text: String, max count: Int) -> String {
        guard count > 1, text.count > count else { return text }
        let step = count / 2
        let dropped = ((text.count - count - 1) / step + 1) * step
        let cut = String(text.dropFirst(dropped))
        guard let space = cut.firstIndex(of: " ") else { return "… " + cut }
        return "… " + String(cut[cut.index(after: space)...])
    }

    // MARK: Knöpfe

    private var controls: some View {
        HStack(alignment: .top, spacing: 0) {
            RoundKey(title: T("rec.mark"), symbol: "flag", size: 64, peers: keyTitles, action: mark)
                .disabled(!recorder.isActive)
                .accessibilityValue(marksText)
            Spacer(minLength: 0)
            stopKey
            Spacer(minLength: 0)
            RoundKey(title: recorder.phase == .paused ? T("rec.resume") : T("rec.pause"),
                     symbol: recorder.phase == .paused ? "play.fill" : "pause.fill", size: 64, peers: keyTitles) {
                if recorder.phase == .paused { recorder.resume() } else { recorder.pause() }
            }
            .disabled(!recorder.isActive)
        }
        .padding(.horizontal, typeSize.isAccessibilitySize ? 0 : 14)
    }

    /// Die drei Wörter stehen gleich groß unter ihren Knöpfen.
    private var keyTitles: [String] { [T("rec.mark"), T("rec.stop"), T("rec.pause")] }

    /// Beendet und sichert.
    private var stopKey: some View {
        RoundKey(title: recorder.phase == .finishing ? T("rec.state.finishing") : T("rec.stop"), symbol: "stop.fill", size: 84, peers: keyTitles,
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
        if claimEnd() { Task { await save() } }
    }

    /// `false`: Die Aufnahme endet schon (Stopp oder Verwerfen).
    private func claimEnd() -> Bool {
        guard !recorder.isDemo, !isEnding else { return false }
        hasEnded = true
        confirmDiscard = false
        return true
    }

    private func save() async {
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

private extension Text {
    /// Der Satz, der gerade entsteht (34/42).
    func liveStyle(_ color: Color) -> some View {
        typo(34, .regular, relativeTo: .title)
            .foregroundStyle(color)
            .lineSpacing(1)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Hinweise und der letzte Satz vor einer Unterbrechung (23/31).
    func noticeStyle(_ color: Color) -> some View {
        typo(23, .regular, relativeTo: .title3)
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
    var peers: [String] = []
    var isMain = false
    var isBusy = false
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled
    private typealias P = AppRecipe.Palette
    private static let width: CGFloat = 96

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle().fill(isMain ? P.ink : P.card)
                    if !isMain { Circle().stroke(P.line, lineWidth: 1) }
                    if isBusy {
                        ProgressView().tint(P.paper)
                    } else if isMain {
                        RoundedRectangle(cornerRadius: 4, style: .continuous).fill(P.paper).frame(width: 21, height: 21)
                    } else {
                        if symbol == "flag" {
                            FlagKey().frame(width: 15, height: 24).foregroundStyle(P.ink)
                        } else {
                            Image(systemName: symbol).font(.system(size: 23, weight: .medium)).foregroundStyle(P.ink)
                        }
                    }
                }
                .frame(width: size, height: size)
                .frame(height: 84)
                Text(title)
                    .modifier(KeyTitle(peers: peers.isEmpty ? [title] : peers))
                    .foregroundStyle(P.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(width: Self.width)
            .contentShape(Rectangle())
            .opacity(isEnabled || isBusy ? 1 : 0.45)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(title)
    }

    /// In sehr großer Schrift so groß, dass das längste der drei Wörter gerade passt.
    private struct KeyTitle: ViewModifier {
        let peers: [String]
        @Environment(\.dynamicTypeSize) private var typeSize

        func body(content: Content) -> some View {
            if typeSize.isAccessibilitySize {
                content.font(.system(size: WordFit.size(of: peers.joined(separator: " "), size: 16, weight: .semibold, style: .callout,
                                                        isStyleSize: false, typeSize: typeSize, width: RoundKey.width), weight: .semibold))
            } else {
                content.typo(16, .semibold, relativeTo: .callout)
            }
        }
    }
}
