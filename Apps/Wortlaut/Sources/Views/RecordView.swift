import SwiftUI
import PhotoCore

/// Ergebnis einer Aufnahme für das Speichern.
struct RecordingResult {
    var fileName: String
    var duration: Double
    var segments: [Segment]
    var languageCode: String
}

/// Aufnahme nach Aufnahme-B1: große Zeit, Pegel, Live-Abschrift in einer Karte, Markieren · Pause · Stopp,
/// feste Zeile „Nur auf diesem iPhone · Alle Beteiligten einverstanden?“.
struct RecordView: View {
    let onFinish: (RecordingResult?) -> Void
    @State private var recorder = UserDefaults.standard.bool(forKey: "shotRecord") ? Recorder.demo() : Recorder()
    @State private var confirmDiscard = false
    @Environment(\.scenePhase) private var scenePhase

    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(spacing: 16) {
            header
            Text(TimeText.clock(recorder.elapsed))
                .font(.system(size: 64, weight: .bold, design: .serif))
                .monospacedDigit()
                .foregroundStyle(P.ink)
                .accessibilityLabel(T("rec.elapsed.a11y", TimeText.clock(recorder.elapsed)))
            LevelBars(levels: recorder.levels, active: recorder.phase == .recording)
                .frame(height: 44)
            liveCard
            controls
            consentLine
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

    private var header: some View {
        HStack {
            Button(T("rec.discard")) { confirmDiscard = true }
                .foregroundStyle(P.muted)
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(P.brick).frame(width: 8, height: 8)
                    .opacity(recorder.phase == .recording ? 1 : 0.35)
                Text(statusText).font(.footnote.weight(.bold)).tracking(0.6)
            }
            .foregroundStyle(P.brick)
            Spacer()
            // Platzhalter, damit der Status mittig steht.
            Text(T("rec.discard")).hidden()
        }
    }

    private var statusText: String {
        switch recorder.phase {
        case .recording: return T("rec.status.running")
        case .paused: return T("rec.status.paused")
        case .preparing, .idle: return T("rec.status.preparing")
        case .finished: return T("rec.status.done")
        case .failed: return T("rec.status.failed")
        }
    }

    private var liveCard: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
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
                        Text(recorder.liveText).fontWeight(.semibold).foregroundStyle(P.ink)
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
        HStack(alignment: .top) {
            RoundControl(title: T("rec.mark"), symbol: "flag.fill", fill: P.marker, ink: P.brick, size: 60) {
                recorder.mark()
            }
            .disabled(!recorder.isActive)
            Spacer()
            RoundControl(title: recorder.phase == .paused ? T("rec.resume") : T("rec.pause"),
                         symbol: recorder.phase == .paused ? "mic.fill" : "pause.fill",
                         fill: P.brick, ink: .white, size: 76) {
                recorder.phase == .paused ? recorder.resume() : recorder.pause()
            }
            .disabled(!recorder.isActive)
            Spacer()
            RoundControl(title: T("rec.stop"), symbol: "stop.fill", fill: P.ink, ink: P.paper, size: 60) {
                finish()
            }
        }
        .padding(.horizontal, 8)
    }

    private var consentLine: some View {
        Label(T("rec.consentLine"), systemImage: "lock.fill")
            .font(.footnote.weight(.medium))
            .foregroundStyle(P.ink)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(P.marker.opacity(0.6), in: Capsule())
            .accessibilityElement(children: .combine)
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

/// Runder Knopf mit Beschriftung darunter.
struct RoundControl: View {
    let title: String
    let symbol: String
    let fill: Color
    let ink: Color
    let size: CGFloat
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            VStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: size * 0.32, weight: .bold))
                    .foregroundStyle(ink)
                    .frame(width: size, height: size)
                    .background(fill, in: Circle())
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
