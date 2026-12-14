import SwiftUI
import UIKit

/// Blatt mit einem Werkzeug (vom Pult aus, ein Tipp).
struct ToolSheet: View {
    @Environment(\.dismiss) private var dismiss
    let tool: PultTool

    var body: some View {
        NavigationStack {
            ScrollView {
                Group {
                    switch tool {
                    case .metronome: MetronomePanel(showsBeatsPicker: true)
                    case .tuner: TunerPanel()
                    }
                }
                .pultMargins()
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .pultBackground()
            .navigationTitle(tool == .metronome ? T("tool.metronome") : T("tool.tuner"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
        }
    }
}

// MARK: - Metronom

/// Metronom: große Zahl, −/+, Regler 30–240, Start/Stopp, Tap-Tempo, Schlag-Anzeige mit Betonung auf 1.
struct MetronomePanel: View {
    @Environment(Metronome.self) private var metronome
    var showsBeatsPicker = false
    var compact = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 10 : 16) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(metronome.bpm)")
                    .font(Stil.figure(compact ? .title : .largeTitle))
                    .foregroundStyle(Stil.ink)
                    .contentTransition(.numericText())
                Text(T("metronome.unit"))
                    .font(Stil.text(.subheadline))
                    .foregroundStyle(Stil.muted)
                Spacer()
                BeatDots(count: metronome.beatsPerBar, current: metronome.isRunning ? metronome.beat : nil)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(T("a11y.bpm", metronome.bpm))

            HStack(spacing: 8) {
                stepButton("minus", delta: -1, label: T("a11y.slower"))
                Slider(value: Binding(get: { Double(metronome.bpm) }, set: { metronome.setBpm(Int($0.rounded())) }),
                       in: 30...240, step: 1)
                    .tint(Stil.accent)
                    .accessibilityLabel(T("metronome.unit"))
                stepButton("plus", delta: 1, label: T("a11y.faster"))
            }

            HStack(spacing: 8) {
                Button { metronome.toggle() } label: {
                    Label(metronome.isRunning ? T("metronome.stop") : T("metronome.start"),
                          systemImage: metronome.isRunning ? "stop.fill" : "play.fill")
                }
                .buttonStyle(.pult)
                Button {
                    metronome.tap()
                    UISelectionFeedbackGenerator().selectionChanged()
                } label: {
                    Text(T("metronome.tap"))
                }
                .buttonStyle(.pultSecondary)
                .accessibilityHint(T("a11y.tap"))
            }

            if showsBeatsPicker {
                Stepper(value: Binding(get: { metronome.beatsPerBar }, set: { metronome.setBeats($0) }), in: 1...12) {
                    Text(T("metronome.beats", metronome.beatsPerBar))
                        .font(Stil.text(.body))
                        .foregroundStyle(Stil.ink)
                }
            }
        }
    }

    private func stepButton(_ symbol: String, delta: Int, label: String) -> some View {
        Button { metronome.setBpm(metronome.bpm + delta) } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Stil.ink)
                .frame(width: 44, height: 44)
                .background(Stil.filledFrames ? Stil.paperShade : Color.clear, in: Circle())
                .overlay(Circle().stroke(Stil.filledFrames ? Color.clear : Stil.ink, lineWidth: Stil.staffLineWidth))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Schläge eines Takts als kleine Quadrate; Schlag 1 etwas größer.
struct BeatDots: View {
    let count: Int
    let current: Int?

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<max(count, 1), id: \.self) { index in
                let size: CGFloat = index == 0 ? 12 : 8
                Rectangle()
                    .fill(index == current ? Stil.accent : Color.clear)
                    .overlay(Rectangle().stroke(index == current ? Stil.accent : Stil.ink, lineWidth: 1))
                    .frame(width: size, height: size)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Stimmgerät

/// Stimmgerät: Notenname mit Oktave, Cent-Skala, Frequenz, Kammerton einstellbar.
struct TunerPanel: View {
    @Environment(TunerEngine.self) private var tuner
    @Environment(Metronome.self) private var metronome
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            switch tuner.status {
            case .denied:
                notice(T("tuner.denied"))
                Button(T("common.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.pultSecondary)
            case .unavailable:
                notice(T("tuner.unavailable"))
            default:
                display
            }

            VStack(alignment: .leading, spacing: 6) {
                PultLabel(T("tuner.a4"))
                Stepper(value: Binding(get: { tuner.a4 }, set: { tuner.setA4($0) }), in: NoteMath.a4Range, step: 1) {
                    Text(T("tuner.a4.value", Int(tuner.a4.rounded())))
                        .font(Stil.text(.body))
                        .monospacedDigit()
                        .foregroundStyle(Stil.ink)
                }
            }
            Text(T("tuner.private"))
                .font(Stil.text(.footnote))
                .foregroundStyle(Stil.muted)
        }
        .onAppear {
            metronome.stop()
            tuner.start()
        }
        .onDisappear { tuner.stop() }
    }

    private var display: some View {
        let reading = tuner.reading
        let system = NoteMath.system(for: AppSprache.code)
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(reading.map { NoteMath.name(midi: $0.midi, system: system) } ?? "–")
                    .font(Stil.title(.largeTitle))
                    .foregroundStyle(Stil.ink)
                if let reading {
                    Text("\(NoteMath.octave(midi: reading.midi))")
                        .font(Stil.title(.title3))
                        .foregroundStyle(Stil.muted)
                }
                Spacer()
                if let reading {
                    Text(T("tuner.hz", String(format: "%.1f", reading.frequency)))
                        .font(Stil.text(.subheadline))
                        .monospacedDigit()
                        .foregroundStyle(Stil.muted)
                }
            }
            CentScale(cents: reading?.cents)
            Text(hint(reading))
                .font(Stil.text(.body, weight: .medium))
                .foregroundStyle((reading.map { abs($0.cents) <= 5 } ?? false) ? Stil.ink : Stil.muted)
        }
        .accessibilityElement(children: .combine)
    }

    private func hint(_ reading: NoteReading?) -> String {
        guard let reading else { return T("tuner.listen") }
        let cents = Int(reading.cents.rounded())
        if abs(cents) <= 5 { return T("tuner.inTune") }
        return cents > 0 ? T("tuner.high", cents) : T("tuner.low", -cents)
    }

    private func notice(_ text: String) -> some View {
        Text(text)
            .font(Stil.text(.body))
            .foregroundStyle(Stil.ink)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Waagerechte Skala −50 … +50 Cent mit Nadel (Strich), Mitte betont.
struct CentScale: View {
    let cents: Double?

    var body: some View {
        Canvas { context, size in
            let mid = size.width / 2
            for step in stride(from: -50, through: 50, by: 10) {
                let x = mid + CGFloat(step) / 50 * (mid - 2)
                let tall: CGFloat = step == 0 ? size.height : (step % 50 == 0 ? size.height * 0.6 : size.height * 0.35)
                var tick = Path()
                tick.move(to: CGPoint(x: x, y: size.height))
                tick.addLine(to: CGPoint(x: x, y: size.height - tall))
                context.stroke(tick, with: .color(step == 0 ? Stil.ink : Stil.hairline), lineWidth: step == 0 ? 1.5 : 1)
            }
            if let cents {
                let clamped = min(max(cents, -50), 50)
                let x = mid + CGFloat(clamped) / 50 * (mid - 2)
                let needle = CGRect(x: x - 1.5, y: 0, width: 3, height: size.height)
                context.fill(Path(needle), with: .color(abs(cents) <= 5 ? Stil.ink : Stil.accent))
            }
        }
        .frame(height: 44)
        .accessibilityHidden(true)
    }
}
