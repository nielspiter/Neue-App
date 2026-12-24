import SwiftUI
import UIKit
import PhotoCore

/// Werkzeuge: Metronom und Stimmgerät, jederzeit gratis und ohne Stück.
struct ToolsView: View {
    enum Tool: String, Hashable { case metronome, tuner }

    @State private var tool: Tool = UserDefaults.standard.string(forKey: "shotOpen") == "tuner" ? .tuner : .metronome

    var body: some View {
        VStack(spacing: 0) {
            ToolSwitch(tool: $tool).pultMargins()
            switch tool {
            case .metronome: MetronomePanel()
            case .tuner: TunerPanel()
            }
        }
        .pultBackground()
    }
}

/// „Metronom | Stimmgerät“: immer in einer Zeile. Bei sehr großer Schrift teilen sich beide die Breite.
private struct ToolSwitch: View {
    @Binding var tool: ToolsView.Tool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        HStack(spacing: 8) {
            ChoicePill(title: T("tool.metronome"), isOn: tool == .metronome, height: large ? 56 : 44, fills: large) { tool = .metronome }
            ChoicePill(title: T("tool.tuner"), isOn: tool == .tuner, height: large ? 56 : 44, fills: large) { tool = .tuner }
            if !large { Spacer(minLength: 0) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .contain)
    }
}

/// „Tempo tippen“ und „Start“. Bei sehr großer Schrift untereinander, je eine Zeile.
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
            ButtonRow() {
                tap
                start
            }
            .dynamicTypeSize(...DynamicTypeSize.large)
        }
    }

    private var tap: some View {
        Button {
            metronome.tap()
            Haptics.tick()
        } label: { Text(T("metronome.tap")).lineLimit(1) }
            .buttonStyle(.pultSecondary)
            .accessibilityHint(T("a11y.tap"))
    }

    private var start: some View {
        Button { metronome.toggle() } label: {
            IconText(title: T(metronome.isRunning ? "metronome.stop" : "metronome.start"), symbol: metronome.isRunning ? "stop.fill" : "play.fill")
        }
        .buttonStyle(.pult)
        .accessibilityIdentifier("metronome")
    }
}

// MARK: - Metronom

/// Große Zahl, die Taktlinie, Regler 30–240, „Tempo tippen“ und „Start“. Von unten gemessen; die Taktlinie nimmt den Rest.
struct MetronomePanel: View {
    @Environment(Metronome.self) private var metronome
    @Environment(\.dynamicTypeSize) private var typeSize
    private var large: Bool { typeSize.isAccessibilitySize }
    private var small: Bool { Stil.isSmall }

    var body: some View {
        Group {
            if large {
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(spacing: 0) {
                            number(96).padding(.top, 14)
                            BeatLine(thickness: 6, digits: 26, tallest: 84).frame(height: 140).padding(.top, 12)
                            slider.padding(.top, 14)
                            failure.padding(.top, 14)
                            beats.padding(.top, 8)
                        }
                        .pultMargins()
                        .padding(.bottom, 16)
                    }
                    MetronomeButtons().pultMargins().padding(.vertical, 8)
                }
            } else {
                VStack(spacing: 0) {
                    number(small ? 96 : 128).padding(.top, small ? 8 : 22)
                    BeatLine(thickness: 6, tallest: small ? 141 : 150)
                        .frame(maxHeight: .infinity)
                        .overlay(alignment: .top) { failure }
                        .padding(.top, small ? 8 : 24)
                        .padding(.bottom, small ? 10 : 24)
                    slider
                    MetronomeButtons().padding(.top, small ? 16 : 24)
                    beats.padding(.top, small ? 12 : 20).padding(.bottom, small ? 8 : 24)
                }
                .pultMargins()
            }
        }
        .onAppear {
            #if DEBUG
            let values = UserDefaults.standard
            if values.integer(forKey: "shotBeats") > 0 { metronome.setBeats(values.integer(forKey: "shotBeats")) }
            if values.integer(forKey: "shotBpm") > 0 { metronome.setBpm(values.integer(forKey: "shotBpm")) }
            if values.integer(forKey: "shotBeat") > 0 { metronome.freeze(onBeat: values.integer(forKey: "shotBeat")) }
            #endif
        }
        .onDisappear { metronome.stop() }
    }

    private func number(_ size: CGFloat) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: "\(metronome.bpm)").font(Stil.figure(size)).tracking(-0.02 * size).foregroundStyle(Stil.ink)
                .lineLimit(1)
                .fixedSize()
                .frame(height: (size * 0.95).rounded())
                .contentTransition(.numericText())
            Text(T("metronome.unit")).stil(large ? .subheadline : .body, .regular, Stil.muted)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.bpm", metronome.bpm))
    }

    private var slider: some View {
        HStack(spacing: 14) {
            RoundButton(symbol: "minus", label: T("a11y.slower")) { metronome.setBpm(metronome.bpm - 1) }
            Slider(value: Binding(get: { Double(metronome.bpm) }, set: { metronome.setBpm(Int($0.rounded())) }), in: 30...240, step: 1)
                .tint(Stil.accentFill)
                .accessibilityLabel(T("metronome.unit"))
            RoundButton(symbol: "plus", label: T("a11y.faster")) { metronome.setBpm(metronome.bpm + 1) }
        }
    }

    @ViewBuilder
    private var failure: some View {
        if metronome.hasFailed { Text(T("metronome.failed")).stil(.subheadline).multilineTextAlignment(.center) }
    }

    private var beats: some View {
        StepRow(title: T("metronome.beats"), value: "\(metronome.beatsPerBar)") { metronome.setBeats(metronome.beatsPerBar + $0) }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

// MARK: - Stimmgerät

/// Stimmgerät: Notenname groß, ein Wort, die Skala; Kammerton und Datenschutz-Satz stehen unten.
struct TunerPanel: View {
    @Environment(TunerEngine.self) private var tuner
    @Environment(Metronome.self) private var metronome
    @Environment(\.openURL) private var openURL
    private var small: Bool { Stil.isSmall }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    switch tuner.status {
                    case .denied:
                        Text(T("tuner.denied")).stil().padding(.top, 40)
                        Button(T("common.settings")) {
                            if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                        }
                        .buttonStyle(.pultSecondary)
                        .padding(.top, 18)
                    case .unavailable:
                        Text(T("tuner.unavailable")).stil().padding(.top, 40)
                    default:
                        display.padding(.top, small ? 8 : 24)
                    }
                    Spacer(minLength: 24)
                    StepRow(title: T("tuner.a4"), value: "\(Int(tuner.a4.rounded()))") { tuner.setA4(tuner.a4 + Double($0)) }
                    Hairline()
                    Text(T("tuner.private")).stil(.subheadline, .regular, Stil.muted).padding(.top, 12).padding(.bottom, small ? 12 : 34)
                }
                .pultMargins()
                .frame(minHeight: geo.size.height, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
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
        let size: CGFloat = small ? 112 : 152
        return VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(reading.map { NoteMath.name(midi: $0.midi, system: NoteMath.system(for: AppSprache.code)) } ?? "–")
                    .font(Stil.figure(size))
                    .foregroundStyle(reading == nil ? Stil.staff : Stil.ink)
                    .lineLimit(1)
                    .fixedSize()
                if let reading {
                    Text(verbatim: "\(NoteMath.octave(midi: reading.midi))").font(.custom(NotenpultStyle.face(.regular), fixedSize: 28)).foregroundStyle(Stil.muted)
                }
            }
            .frame(height: size)
            Text(reading.map { CentScale.word($0.cents) } ?? T("tuner.listen"))
                .stil(.title, .medium, reading.map { CentScale.isRight($0.cents) ? Stil.accent : Stil.ink } ?? Stil.muted)
                .multilineTextAlignment(.center)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, 4)
            CentScale(cents: reading?.cents).frame(height: small ? 80 : 112).padding(.top, small ? 16 : 36)
            scaleWords(reading).padding(.top, 10)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(reading))
    }

    /// „zu tief“ links, „zu hoch“ rechts, dazwischen „+4 Cent · 441,0 Hz“.
    private func scaleWords(_ reading: NoteReading?) -> some View {
        ZStack {
            HStack {
                Text(T("tuner.tooLow")).stil(.subheadline, .regular, Stil.muted)
                Spacer(minLength: 0)
                Text(T("tuner.tooHigh")).stil(.subheadline, .regular, Stil.muted)
            }
            Text(reading.map(detail) ?? " ").stil(.subheadline, .medium)
        }
        .lineLimit(1)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func detail(_ reading: NoteReading) -> String {
        T("tuner.cents", CentScale.signed(reading.cents), reading.frequency.formatted(.number.precision(.fractionLength(1)).locale(AppSprache.locale)))
    }

    /// „A4. 4 Cent zu hoch, stimmt.“
    private func spoken(_ reading: NoteReading?) -> String {
        guard let reading else { return T("tuner.listen") }
        let cents = Int(reading.cents.rounded())
        let name = NoteMath.name(midi: reading.midi, system: NoteMath.system(for: AppSprache.code)) + "\(NoteMath.octave(midi: reading.midi))"
        return [name, cents == 0 ? "" : T(cents > 0 ? "tuner.high" : "tuner.low", abs(cents)), CentScale.word(reading.cents)].filter { !$0.isEmpty }.joined(separator: ", ")
    }
}

/// Skala −50 bis +50 Cent. Der Punkt steht immer an der echten Stelle; liegt er ganz in der zarten Fläche in der Mitte, stimmt der Ton.
struct CentScale: View {
    let cents: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Bis hierher sagt die App „Stimmt.“; Wort und Zielfläche nehmen dieselbe Grenze.
    static func isRight(_ cents: Double) -> Bool { abs(cents.rounded()) <= 5 }

    /// „Stimmt.“, „Etwas zu hoch“, „Zu tief“.
    static func word(_ cents: Double) -> String {
        if isRight(cents) { return T("tuner.inTune") }
        let near = abs(cents) <= 20
        let word = T(cents > 0 ? (near ? "tuner.bitHigh" : "tuner.tooHigh") : (near ? "tuner.bitLow" : "tuner.tooLow"))
        return word.prefix(1).uppercased() + word.dropFirst()
    }

    /// „+4“, „−34“, „0“.
    static func signed(_ cents: Double) -> String {
        let value = Int(cents.rounded())
        return (value > 0 ? "+" : value < 0 ? "\u{2212}" : "") + "\(abs(value))"
    }

    /// Punkte je Cent bei dieser Breite: ±50 Cent liegen am Rand.
    static func scale(_ width: CGFloat) -> CGFloat { (width / 2 - 14) / 50 }
    static let point: CGFloat = 18
    /// Halbe Breite der Zielfläche: Bei 5 Cent liegt der Punkt gerade noch ganz darin.
    static func goal(_ width: CGFloat) -> CGFloat { 5 * scale(width) + point / 2 }
    /// Stelle des Punkts, gemessen von der Mitte.
    static func offset(_ cents: Double, width: CGFloat) -> CGFloat { CGFloat(min(max(cents, -50), 50)) * scale(width) }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height, right = cents.map(Self.isRight) ?? false
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Stil.tint).frame(width: 2 * Self.goal(w))
                ForEach(-5...5, id: \.self) { step in
                    if step != 0 { Capsule().fill(Stil.staff).frame(width: 3, height: 28).offset(x: CGFloat(step) * 10 * Self.scale(w)) }
                }
                Capsule().fill(right ? Stil.accent : Stil.muted).frame(width: 2, height: h - 20)
                if let cents {
                    Circle().fill(right ? Stil.accent : Stil.ink).frame(width: Self.point, height: Self.point)
                        .offset(x: Self.offset(cents, width: w))
                        .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: cents)
                }
            }
            .frame(width: w, height: h)
        }
        .accessibilityHidden(true)
    }
}
