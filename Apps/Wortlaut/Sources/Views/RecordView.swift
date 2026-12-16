import SwiftUI
import PhotoCore

/// Ergebnis einer Aufnahme für das Speichern.
struct RecordingResult {
    var fileName: String
    var duration: Double
    var segments: [Segment]
    var languageCode: String
}

/// Aufnahme nach Platz 1 (Aufnahme v4 „Hosentasche“, Hellzeile v10, Einigung Claude + Astra 15.12.):
/// oben Status mit Zeilen-Zeichen und Sprache, riesige Zeit, darunter die Live-Abschrift groß an der Zeitspalte
/// (Astra Runde 3: 2–3 Zeilen groß), unten Pegel, Markieren und Pause nebeneinander, darunter das breite Stopp-Feld
/// (weniger wuchtig als in früheren Entwürfen) und die Frage nach der Einwilligung.
struct RecordView: View {
    let onFinish: (RecordingResult?) -> Void
    @State private var recorder = UserDefaults.standard.bool(forKey: "shotRecord") ? Recorder.demo() : Recorder()
    @State private var confirmDiscard = false
    @Environment(\.scenePhase) private var scenePhase

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            bigTime
                .padding(.top, 14)
            liveText
                .padding(.top, 6)
            Spacer(minLength: 12)
            levelBlock
            controls
                .padding(.top, 16)
            stopField
                .padding(.top, 10)
            Text(T("rec.consentAsk"))
                .font(.subheadline)
                .foregroundStyle(P.muted)
                .padding(.top, 12)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(P.paper.ignoresSafeArea())
        .task { await recorder.start() }
        .confirmationDialog(T("rec.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
            Button(T("rec.discard.confirm"), role: .destructive) {
                recorder.discard()
                onFinish(nil)
            }
            Button(T("rec.discard.keep"), role: .cancel) {}
        }
        .interactiveDismissDisabled()
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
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
            Text(languageLine)
                .font(.subheadline)
                .foregroundStyle(P.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Menu {
                Button(T("rec.discard"), systemImage: "trash", role: .destructive) { confirmDiscard = true }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(P.ink)
                    .frame(width: 36, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(T("common.more"))
        }
    }

    private var statusText: String {
        switch recorder.phase {
        case .recording: return T("rec.state.running")
        case .paused: return T("rec.state.paused")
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
        return recorder.transcribes ? T("rec.lang.onDevice", name) : T("rec.lang.audioOnly", name)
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
            .accessibilityLabel(T("rec.elapsed.a11y", TimeText.clock(recorder.elapsed)))
    }

    /// Große Zeit mit zweistelligen Minuten („07:42“), ab einer Stunde „1:07:42“.
    static func bigClock(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded(.down)))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%02d:%02d", m, s)
    }

    /// Zeitspalte wie auf der Startseite: links Uhrzeit im Gespräch, rechts an der Linie in Kopiertinte der letzte
    /// fertige Satz (grau) und der Satz, der gerade erkannt wird (groß).
    @ViewBuilder
    private var liveText: some View {
        if case .failed(let message) = recorder.phase {
            liveLine(time: nil, text: message, current: true, color: P.brick)
        } else if !recorder.transcribes {
            liveLine(time: nil, text: T("rec.noTranscript"), current: false, color: P.muted)
        } else if recorder.segments.isEmpty && recorder.liveText.isEmpty {
            liveLine(time: nil, text: T("rec.waiting"), current: false, color: P.muted)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(liveEntries, id: \.id) { entry in
                    liveLine(time: entry.time, text: entry.text, current: entry.current,
                             color: entry.current ? P.ink : P.muted)
                }
            }
        }
    }

    private struct LiveEntry {
        let id: String
        let time: Double
        let text: String
        let current: Bool
    }

    /// Höchstens zwei Zeilen: der vorige Satz und der aktuelle (sonst die letzten beiden fertigen Absätze).
    private var liveEntries: [LiveEntry] {
        let segments = recorder.segments
        let live = recorder.liveText.trimmingCharacters(in: .whitespacesAndNewlines)
        var entries: [LiveEntry] = []
        if live.isEmpty {
            let lastTwo = Array(segments.suffix(2))
            for (index, segment) in lastTwo.enumerated() {
                entries.append(LiveEntry(id: segment.id.uuidString, time: segment.start,
                                         text: Self.tail(segment.text, max: index == lastTwo.count - 1 ? 180 : 90),
                                         current: index == lastTwo.count - 1))
            }
        } else {
            if let previous = segments.last {
                entries.append(LiveEntry(id: previous.id.uuidString, time: previous.start,
                                         text: Self.tail(previous.text, max: 90), current: false))
            }
            entries.append(LiveEntry(id: "live", time: segments.last?.end ?? 0,
                                     text: Self.tail(live, max: 180) + " …", current: true))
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

    private func liveLine(time: Double?, text: String, current: Bool, color: Color) -> some View {
        HStack(alignment: .top, spacing: 0) {
            Text(time.map { Self.bigClock($0) } ?? "")
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(P.ink)
                .frame(width: 58, alignment: .trailing)
                .padding(.trailing, 12)
                .padding(.top, 9)
            Text(text)
                .font(AppRecipe.Typo.gantari(current ? 21 : 19, .regular, relativeTo: .title3))
                .foregroundStyle(color)
                .lineLimit(current ? 5 : 2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 12)
                .padding(.top, 6)
                .padding(.bottom, 14)
                .overlay(alignment: .leading) { Rectangle().fill(P.brick).frame(width: 1.5) }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Pegel und Knöpfe

    /// Pegel als Striche in Kopiertinte, darunter die Zahl der markierten Stellen.
    private var levelBlock: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("rec.level"))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(P.muted)
            LevelBars(levels: Array(recorder.levels.suffix(40)), active: recorder.phase == .recording)
                .frame(height: 22)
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

    private var controls: some View {
        HStack(spacing: 10) {
            OutlineKey(title: T("rec.mark"), symbol: "flag") { recorder.mark() }
                .disabled(!recorder.isActive)
            OutlineKey(title: recorder.phase == .paused ? T("rec.resume") : T("rec.pause"),
                       symbol: recorder.phase == .paused ? "play.fill" : "pause") {
                if recorder.phase == .paused { recorder.resume() } else { recorder.pause() }
            }
            .disabled(!recorder.isActive)
        }
    }

    /// Breites Stopp-Feld in Kopiertinte (beendet und sichert).
    private var stopField: some View {
        Button {
            Haptics.tap()
            finish()
        } label: {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(Color.white)
                    .frame(width: 16, height: 16)
                Text(T("rec.stop"))
                    .font(AppRecipe.Typo.gantari(21, .semibold, relativeTo: .title3))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity, minHeight: 64)
            .background(P.brick, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("rec.stop"))
    }

    private func finish() {
        let segments = recorder.stop()
        guard let url = recorder.fileURL, recorder.elapsed >= 1 else {
            recorder.discard()
            onFinish(nil)
            return
        }
        onFinish(RecordingResult(fileName: url.lastPathComponent, duration: recorder.elapsed,
                                 segments: segments, languageCode: recorder.languageCode))
    }
}

/// Heller Knopf mit Haarlinie, Symbol und Wort nebeneinander (Markieren, Pause).
struct OutlineKey: View {
    let title: String
    let symbol: String
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: symbol).font(.body.weight(.semibold))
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
                ForEach(Array(levels.enumerated()), id: \.offset) { index, level in
                    Capsule()
                        .fill(AppRecipe.Palette.brick.opacity(active ? 0.35 + 0.65 * Double(index) / Double(max(count, 1)) : 0.25))
                        .frame(width: max(2, width * 0.55), height: max(4, geo.size.height * CGFloat(level)))
                        .frame(width: width)
                }
            }
            .frame(maxHeight: .infinity)
        }
        .accessibilityHidden(true)
    }
}
