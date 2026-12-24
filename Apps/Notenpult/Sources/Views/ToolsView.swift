import SwiftUI
import UIKit
import PhotoCore

/// Werkzeuge: Metronom und Stimmgerät, jederzeit gratis und ohne Stück.
struct ToolsView: View {
    enum Tool: String, Hashable { case metronome, tuner }

    @State private var tool: Tool = UserDefaults.standard.string(forKey: "shotOpen") == "tuner" ? .tuner : .metronome

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            page
            // Bei sehr großer Schrift bleibt „Start“ fest über der Menüleiste.
            if tool == .metronome, typeSize.isAccessibilitySize {
                MetronomeButtons().pultMargins().padding(.vertical, 8)
            }
        }
        .pultBackground()
    }

    private var page: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ToolSwitch(tool: $tool).padding(.top, 16)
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
    }
}

/// „Metronom | Stimmgerät“: immer in einer Zeile. Bei sehr großer Schrift teilen sich beide die Breite.
private struct ToolSwitch: View {
    @Binding var tool: ToolsView.Tool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            HStack(spacing: 6) {
                item(.metronome, T("tool.metronome"))
                item(.tuner, T("tool.tuner"))
            }
        } else {
            WordChoice(options: [(value: ToolsView.Tool.metronome, title: T("tool.metronome")), (value: ToolsView.Tool.tuner, title: T("tool.tuner"))],
                       selection: $tool)
        }
    }

    private func item(_ value: ToolsView.Tool, _ title: String) -> some View {
        let on = value == tool
        return Button { tool = value } label: {
            Text(title)
                .font(.custom(NotenpultStyle.face(.regular), fixedSize: 21))
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(on ? Stil.onAccent : Stil.ink)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(on ? Stil.accentFill : Stil.paperShade, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// „Tippen“ und „Start“. Bei sehr großer Schrift untereinander, je eine Zeile.
struct MetronomeButtons: View {
    @Environment(Metronome.self) private var metronome
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 10) {
                start
                tap
            }
            .pultLargeLabel()
        } else {
            HStack(spacing: 12) {
                tap
                start
            }
        }
    }

    private var tap: some View {
        Button {
            metronome.tap()
            Haptics.tick()
        } label: { Text(T("metronome.tap")) }
            .buttonStyle(.pultSecondary)
            .accessibilityHint(T("a11y.tap"))
    }

    private var start: some View {
        Button { metronome.toggle() } label: {
            Label(T(metronome.isRunning ? "metronome.stop" : "metronome.start"), systemImage: metronome.isRunning ? "stop.fill" : "play.fill")
        }
        .buttonStyle(.pult)
        .accessibilityIdentifier("metronome")
    }
}

// MARK: - Metronom

/// Große Zahl, darunter die Schläge, Regler 30–240, Start, Tempo tippen.
struct MetronomePanel: View {
    @Environment(Metronome.self) private var metronome
    @Environment(\.dynamicTypeSize) private var typeSize
    let height: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 6) {
                Text(verbatim: "\(metronome.bpm)")
                    .font(typeSize.isAccessibilitySize ? Stil.figure(fixed: 88) : Stil.figure(size: height < 600 ? 100 : 128))
                    .foregroundStyle(Stil.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText())
                Text(T("metronome.unit")).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                BeatStairs().padding(.top, 6)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, max(4, height * 0.02))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("a11y.bpm", metronome.bpm))

            HStack(spacing: 14) {
                RoundButton(symbol: "minus", label: T("a11y.slower"), size: 48) { metronome.setBpm(metronome.bpm - 1) }
                Slider(value: Binding(get: { Double(metronome.bpm) }, set: { metronome.setBpm(Int($0.rounded())) }), in: 30...240, step: 1)
                    .tint(Stil.accentFill)
                    .accessibilityLabel(T("metronome.unit"))
                RoundButton(symbol: "plus", label: T("a11y.faster"), size: 48) { metronome.setBpm(metronome.bpm + 1) }
            }
            .padding(.top, typeSize.isAccessibilitySize ? 14 : 24)

            if metronome.hasFailed {
                Text(T("metronome.failed")).font(Stil.text(.subheadline)).foregroundStyle(Stil.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }

            if !typeSize.isAccessibilitySize { MetronomeButtons().padding(.top, 26) }

            StepRow(title: T("metronome.beats"), value: "\(metronome.beatsPerBar)") { metronome.setBeats(metronome.beatsPerBar + $0) }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, typeSize.isAccessibilitySize ? 10 : 22)
        }
        .onAppear {
            #if DEBUG
            let beat = UserDefaults.standard.integer(forKey: "shotBeat")
            if beat > 0 { metronome.freeze(onBeat: beat) }
            #endif
        }
        .onDisappear { metronome.stop() }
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
            Text(hint(reading)).font(Stil.text(.title3)).foregroundStyle(isRight(reading) ? Stil.accent : Stil.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            CentScale(cents: reading?.cents).padding(.top, 26)
            Text(reading.map(detail) ?? " ")
                .font(Stil.text(.footnote)).monospacedDigit().foregroundStyle(Stil.muted)
                .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func isRight(_ reading: NoteReading?) -> Bool { reading.map { CentScale.isRight($0.cents) } ?? false }

    /// „441,0 Hz“; daneben erst, wenn es nicht stimmt, wie weit es fehlt.
    private func detail(_ reading: NoteReading) -> String {
        let hertz = T("tuner.hz", reading.frequency.formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale)))
        guard !isRight(reading) else { return hertz }
        let cents = Int(reading.cents.rounded())
        return hertz + ", " + (cents > 0 ? T("tuner.high", cents) : T("tuner.low", -cents))
    }

    private func hint(_ reading: NoteReading?) -> String {
        guard let reading else { return T("tuner.listen") }
        return CentScale.word(reading.cents)
    }

    private func notice(_ text: String) -> some View {
        Text(text).font(Stil.text(.body)).foregroundStyle(Stil.ink).fixedSize(horizontal: false, vertical: true)
    }
}

/// Skala −50 bis +50 Cent. Stimmt der Ton, sitzt der Punkt genau auf der Mitte; sonst zeigt er, wohin es fehlt.
struct CentScale: View {
    let cents: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Bis hierher sagt die App „Stimmt.“; Wort und Punkt nehmen dieselbe Grenze.
    static func isRight(_ cents: Double) -> Bool { abs(cents.rounded()) <= 5 }

    static func word(_ cents: Double) -> String {
        if isRight(cents) { return T("tuner.inTune") }
        let near = abs(cents) <= 20
        return T(cents > 0 ? (near ? "tuner.bitHigh" : "tuner.tooHigh") : (near ? "tuner.bitLow" : "tuner.tooLow"))
    }

    /// Lage des Punkts von −1 bis 1.
    static func share(_ cents: Double) -> Double { isRight(cents) ? 0 : min(max(cents, -50), 50) / 50 }

    var body: some View {
        GeometryReader { geo in
            let mid = geo.size.width / 2
            ZStack(alignment: .topLeading) {
                ForEach(-5...5, id: \.self) { step in
                    Capsule().fill(step == 0 ? Stil.accent : Stil.staff)
                        .frame(width: step == 0 ? 4 : 3, height: step == 0 ? 56 : 22)
                        .position(x: mid + CGFloat(step) / 5 * (mid - 10), y: 30)
                }
                if let cents {
                    Circle().fill(Self.isRight(cents) ? Stil.accent : Stil.ink).frame(width: 20, height: 20)
                        .position(x: mid + CGFloat(Self.share(cents)) * (mid - 10), y: 30)
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: Self.share(cents))
                }
            }
        }
        .frame(height: 60)
        .accessibilityHidden(true)
    }
}
