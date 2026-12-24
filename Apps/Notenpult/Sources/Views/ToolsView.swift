import SwiftUI
import UIKit
import PhotoCore

/// Werkzeuge: Metronom und Stimmgerät, jederzeit gratis und ohne Stück.
struct ToolsView: View {
    enum Tool: String, Hashable { case metronome, tuner }

    @State private var tool: Tool = UserDefaults.standard.string(forKey: "shotOpen") == "tuner" ? .tuner : .metronome

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    WordChoice(options: [(value: Tool.metronome, title: T("tool.metronome")), (value: Tool.tuner, title: T("tool.tuner"))], selection: $tool)
                        .padding(.top, 16)
                    switch tool {
                    case .metronome: MetronomePanel(height: geo.size.height)
                    case .tuner: TunerPanel(height: geo.size.height)
                    }
                }
                .pultMargins()
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .pultBackground()
    }
}

// MARK: - Metronom

/// Große Zahl, darunter die Schläge, Regler 30–240, Start, Tempo tippen.
struct MetronomePanel: View {
    @Environment(Metronome.self) private var metronome
    let height: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 6) {
                Text(verbatim: "\(metronome.bpm)")
                    .font(Stil.figure(size: 128))
                    .foregroundStyle(Stil.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
                Text(T("metronome.unit")).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                BeatDots(count: metronome.beatsPerBar, current: metronome.isRunning ? metronome.beat : nil, size: 12)
                    .padding(.top, 14)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, max(12, height * 0.05))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("a11y.bpm", metronome.bpm))

            HStack(spacing: 14) {
                RoundButton(symbol: "minus", label: T("a11y.slower"), size: 48) { metronome.setBpm(metronome.bpm - 1) }
                Slider(value: Binding(get: { Double(metronome.bpm) }, set: { metronome.setBpm(Int($0.rounded())) }), in: 30...240, step: 1)
                    .tint(Stil.accentFill)
                    .accessibilityLabel(T("metronome.unit"))
                RoundButton(symbol: "plus", label: T("a11y.faster"), size: 48) { metronome.setBpm(metronome.bpm + 1) }
            }
            .padding(.top, 34)

            if metronome.hasFailed {
                Text(T("metronome.failed")).font(Stil.text(.subheadline)).foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }

            HStack(spacing: 12) {
                Button {
                    metronome.tap()
                    Haptics.tick()
                } label: { Text(T("metronome.tap")) }
                    .buttonStyle(.pultSecondary)
                    .accessibilityHint(T("a11y.tap"))
                Button { metronome.toggle() } label: {
                    Label(T(metronome.isRunning ? "metronome.stop" : "metronome.start"), systemImage: metronome.isRunning ? "stop.fill" : "play.fill")
                }
                .buttonStyle(.pult)
                .accessibilityIdentifier("metronome")
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.top, 26)

            StepRow(title: T("metronome.beats"), value: "\(metronome.beatsPerBar)") { metronome.setBeats(metronome.beatsPerBar + $0) }
                .padding(.top, 22)
        }
        .onDisappear { metronome.stop() }
    }
}

/// Schläge eines Takts als Punkte; Schlag 1 etwas größer.
struct BeatDots: View {
    let count: Int
    let current: Int?
    var size: CGFloat = 9

    var body: some View {
        HStack(spacing: size * 0.7) {
            ForEach(0..<max(count, 1), id: \.self) { index in
                let side = index == 0 ? size * 1.35 : size
                Circle().fill(index == current ? Stil.accent : Stil.staff).frame(width: side, height: side)
            }
        }
        .frame(height: size * 1.4)
        .accessibilityHidden(true)
    }
}

// MARK: - Stimmgerät

/// Stimmgerät: Notenname groß, Skala mit Notenkopf, Kammerton einstellbar.
struct TunerPanel: View {
    @Environment(TunerEngine.self) private var tuner
    @Environment(Metronome.self) private var metronome
    @Environment(\.openURL) private var openURL
    let height: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            switch tuner.status {
            case .denied:
                notice(T("tuner.denied")).padding(.top, 40)
                Button(T("common.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
                .buttonStyle(.pultSecondary)
                .padding(.top, 18)
            case .unavailable:
                notice(T("tuner.unavailable")).padding(.top, 40)
            default:
                display.padding(.top, max(12, height * 0.05))
            }
            StepRow(title: T("tuner.a4"), value: "\(Int(tuner.a4.rounded()))") { tuner.setA4(tuner.a4 + Double($0)) }
                .padding(.top, 34)
            Hairline()
            Text(T("tuner.private")).font(Stil.text(.footnote)).foregroundStyle(Stil.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
        .onAppear {
            metronome.stop()
            tuner.start()
        }
        .onDisappear { tuner.stop() }
        // Mikrofon in den Einstellungen erlaubt: beim Zurückkommen gleich zuhören.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in tuner.start() }
    }

    private var display: some View {
        let reading = tuner.reading
        let system = NoteMath.system(for: AppSprache.code)
        return VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(reading.map { NoteMath.name(midi: $0.midi, system: system) } ?? "–")
                    .font(Stil.figure(size: 128))
                    .foregroundStyle(reading == nil ? Stil.staff : Stil.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                if let reading {
                    Text(verbatim: "\(NoteMath.octave(midi: reading.midi))").font(Stil.figure(.title)).foregroundStyle(Stil.muted)
                }
            }
            Text(hint(reading)).font(Stil.text(.body)).foregroundStyle(isRight(reading) ? Stil.accent : Stil.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            CentScale(cents: reading?.cents).padding(.top, 26)
            Text(reading.map { T("tuner.hz", $0.frequency.formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale))) } ?? " ")
                .font(Stil.text(.footnote)).monospacedDigit().foregroundStyle(Stil.muted)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func isRight(_ reading: NoteReading?) -> Bool { reading.map { abs($0.cents) <= 5 } ?? false }

    private func hint(_ reading: NoteReading?) -> String {
        guard let reading else { return T("tuner.listen") }
        let cents = Int(reading.cents.rounded())
        if abs(cents) <= 5 { return T("tuner.inTune") }
        return cents > 0 ? T("tuner.high", cents) : T("tuner.low", -cents)
    }

    private func notice(_ text: String) -> some View {
        Text(text).font(Stil.text(.body)).foregroundStyle(Stil.ink).fixedSize(horizontal: false, vertical: true)
    }
}

/// Skala −50 bis +50 Cent. Die Mitte ist hervorgehoben, ein Punkt zeigt die Abweichung.
struct CentScale: View {
    let cents: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let mid = geo.size.width / 2
            ZStack(alignment: .topLeading) {
                ForEach(-5...5, id: \.self) { step in
                    Capsule().fill(step == 0 ? Stil.accent : Stil.staff)
                        .frame(width: 3, height: step == 0 ? 44 : 22)
                        .position(x: mid + CGFloat(step) / 5 * (mid - 10), y: 24)
                }
                if let cents {
                    let clamped = min(max(cents, -50), 50)
                    Circle().fill(abs(cents) <= 5 ? Stil.accent : Stil.ink).frame(width: 20, height: 20)
                        .position(x: mid + CGFloat(clamped) / 50 * (mid - 10), y: 24)
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: clamped)
                }
            }
        }
        .frame(height: 48)
        .accessibilityHidden(true)
    }
}
