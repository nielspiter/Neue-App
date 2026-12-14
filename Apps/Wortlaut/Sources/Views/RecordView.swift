import SwiftUI
import PhotoCore

/// Ergebnis einer Aufnahme für das Speichern.
struct RecordingResult {
    var fileName: String
    var duration: Double
    var segments: [Segment]
    var languageCode: String
}

/// Aufnahme nach Aufnahme-Empfehlung (Variante 4): Kopf mit Einklappen, „Neues Gespräch“ und Verwerfen,
/// großer Ring mit Zeit und Pegel, feste Zeile „Nur auf diesem iPhone · Alle einverstanden?“, Live-Abschrift
/// in einer Karte, unten wie bei der Kamera: Pause links, großer Stopp in der Mitte, Markieren rechts.
struct RecordView: View {
    let onFinish: (RecordingResult?) -> Void
    @State private var recorder = UserDefaults.standard.bool(forKey: "shotRecord") ? Recorder.demo() : Recorder()
    @State private var confirmDiscard = false
    @State private var startedAt = Date()
    @Environment(\.scenePhase) private var scenePhase

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 14) {
            header
            ring
            consentLine
            liveCard
            controls
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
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

    /// Einklappen (beendet und sichert), Titel mit Startzeit, Verwerfen.
    private var header: some View {
        HStack(alignment: .center, spacing: 8) {
            Button {
                Haptics.tap()
                finish()
            } label: {
                Image(systemName: "chevron.down")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(P.ink)
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("rec.close"))
            .frame(width: sideWidth, alignment: .leading)
            Spacer(minLength: 0)
            VStack(spacing: 1) {
                Text(T("rec.title")).font(.headline).foregroundStyle(P.ink)
                Text(startedAt.formatted(date: .omitted, time: .shortened))
                    .font(.caption).monospacedDigit().foregroundStyle(P.muted)
            }
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            Button { confirmDiscard = true } label: {
                Text(T("rec.discard"))
                    .font(.subheadline)
                    .foregroundStyle(P.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .frame(width: sideWidth, alignment: .trailing)
        }
    }

    /// Gleich breite Seiten im Kopf, damit der Titel genau in der Mitte steht.
    private var sideWidth: CGFloat { 96 }

    /// Großer Ring: Status, Zeit und ein kleiner Pegel.
    private var ring: some View {
        let running = recorder.phase == .recording
        return ZStack {
            Circle()
                .stroke(P.brick.opacity(0.16), lineWidth: 6)
            Circle()
                .trim(from: 0, to: ringProgress)
                .stroke(P.brick, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 4) {
                HStack(spacing: 5) {
                    Circle().fill(P.brick).frame(width: 7, height: 7)
                        .opacity(running ? 1 : 0.35)
                    Text(ringStatus)
                        .font(.caption2.weight(.bold))
                        .tracking(0.8)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .foregroundStyle(P.brick)
                Text(TimeText.clock(recorder.elapsed))
                    .font(.system(size: 36, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(P.ink)
                    .accessibilityLabel(T("rec.elapsed.a11y", TimeText.clock(recorder.elapsed)))
                LevelBars(levels: Array(recorder.levels.suffix(14)), active: running)
                    .frame(width: 76, height: 16)
            }
            .padding(.horizontal, 18)
        }
        .frame(width: 156, height: 156)
        .frame(maxWidth: .infinity)
    }

    /// Ring füllt sich je Minute einmal (wie ein Sekundenzeiger, nur ruhiger).
    private var ringProgress: CGFloat {
        let seconds = recorder.elapsed.truncatingRemainder(dividingBy: 60)
        return CGFloat(max(0.02, seconds / 60))
    }

    private var ringStatus: String {
        switch recorder.phase {
        case .recording: return T("rec.ring.running")
        case .paused: return T("rec.status.paused")
        case .preparing, .idle: return T("rec.status.preparing")
        case .finished: return T("rec.status.done")
        case .failed: return T("rec.status.failed")
        }
    }

    private var consentLine: some View {
        Label(T("rec.consentLine"), systemImage: "lock")
            .font(.footnote.weight(.medium))
            .foregroundStyle(P.muted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
    }

    private var liveCard: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("rec.live")).font(.caption).foregroundStyle(P.muted)
                    if case .failed(let message) = recorder.phase {
                        Text(message).foregroundStyle(P.brick)
                    } else if !recorder.transcribes {
                        Label(T("rec.noTranscript"), systemImage: "exclamationmark.bubble")
                            .font(.subheadline).foregroundStyle(P.muted)
                    } else if recorder.segments.isEmpty && recorder.liveText.isEmpty {
                        Text(T("rec.waiting")).foregroundStyle(P.muted)
                    }
                    ForEach(recorder.segments) { segment in
                        Text(segment.text).foregroundStyle(P.muted)
                    }
                    if !recorder.liveText.isEmpty {
                        Text(recorder.liveText)
                            .foregroundStyle(P.ink)
                            .padding(.horizontal, 4)
                            .background(P.marker, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    }
                    Color.clear.frame(height: 1).id("end")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .textRole(.body)
            }
            .onChange(of: recorder.liveText) { _, _ in
                withAnimation { proxy.scrollTo("end", anchor: .bottom) }
            }
        }
        .paperCard()
        .frame(maxHeight: .infinity)
    }

    private var controls: some View {
        HStack(alignment: .bottom) {
            RoundControl(title: recorder.phase == .paused ? T("rec.resume") : T("rec.pause"),
                         symbol: recorder.phase == .paused ? "mic.fill" : "pause.fill",
                         fill: P.card, ink: P.ink, size: 48, outlined: true) {
                if recorder.phase == .paused { recorder.resume() } else { recorder.pause() }
            }
            .disabled(!recorder.isActive)
            .frame(maxWidth: .infinity)
            StopControl(title: T("rec.stop")) { finish() }
                .frame(maxWidth: .infinity)
            RoundControl(title: T("rec.mark"), symbol: "bookmark.fill", fill: P.card, ink: P.brick, size: 48, outlined: true) {
                recorder.mark()
            }
            .disabled(!recorder.isActive)
            .frame(maxWidth: .infinity)
        }
        .padding(.bottom, 4)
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

/// Großer Stopp-Knopf: Koralle mit Ring drumherum.
struct StopControl: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: "stop.fill")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 68, height: 68)
                    .background(AppRecipe.Palette.brick, in: Circle())
                    .padding(4)
                    .overlay(Circle().stroke(AppRecipe.Palette.brick, lineWidth: 2))
                Text(title).font(.footnote.weight(.semibold)).foregroundStyle(AppRecipe.Palette.ink)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }
}

/// Runder Knopf mit Beschriftung darunter.
struct RoundControl: View {
    let title: String
    let symbol: String
    let fill: Color
    let ink: Color
    let size: CGFloat
    var outlined = false
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.36, weight: .semibold))
                    .foregroundStyle(ink)
                    .frame(width: size, height: size)
                    .background(fill, in: Circle())
                    .overlay(Circle().stroke(outlined ? AppRecipe.Palette.line : Color.clear, lineWidth: 1))
                Text(title).font(.footnote.weight(.semibold)).foregroundStyle(AppRecipe.Palette.ink)
            }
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
