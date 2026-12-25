import SwiftUI
import AVFoundation
import PhotoCore

/// Das Markenzeichen: 20 Striche, die zur Weckzeit hin ansteigen. Zeichnet nur.
struct StepRamp: View {
    /// Höhe je Strich, 0…1 (0 = stiller Strich).
    let levels: [Double]
    /// So viele Striche von links sind gefüllt (Nachtbildschirm); `nil` = alle klingenden Striche in Farbe.
    var filled: Int?
    var color: Color = Palette.accent
    var idle: Color = Palette.quiet
    var barWidth: CGFloat = 5

    static let full = (0..<RampScale.bars).map { Double($0 + 1) / Double(RampScale.bars) }

    static func levels(window: Int) -> [Double] {
        (0..<RampScale.bars).map { RampScale.level(bar: $0, window: window) }
    }

    /// Umrandet statt gefüllt: Der Wecker ist geplant, aber noch nicht gestellt.
    var hollow = false

    var body: some View {
        GeometryReader { proxy in
            // Erster und letzter Strich schließen bündig mit dem Rand ab.
            let step = (proxy.size.width - barWidth) / CGFloat(max(levels.count - 1, 1))
            ForEach(levels.indices, id: \.self) { index in
                let height = max(barWidth, proxy.size.height * CGFloat(levels[index]))
                NightStroke(color: isOn(index) ? color : idle, hollow: hollow && isOn(index))
                    .frame(width: barWidth, height: height)
                    .position(x: barWidth / 2 + step * CGFloat(index), y: proxy.size.height - height / 2)
            }
        }
        .accessibilityHidden(true)
    }

    private func isOn(_ index: Int) -> Bool {
        if let filled { return index < filled }
        return levels[index] > 0
    }
}

/// Die bedienbare Weckrampe, umrandet, weil hier nur geplant wird: linker Griff = Beginn des sanften Fensters (0 bis 40 Minuten), rechter Griff = Weckzeit.
struct RampEditor: View {
    @Binding var alarmMinutes: Int
    @Binding var window: Int
    var height: CGFloat = 160

    @State private var dragStart: Int?
    @State private var pull: CGFloat = 0
    private let barWidth: CGFloat = 6
    /// Platz rechts neben dem letzten Strich für den Griff der Weckzeit.
    private let grip: CGFloat = 16

    private var startLabel: String { SleepMath.clockLabel(minutesOfDay: alarmMinutes - window) }
    private var endLabel: String { SleepMath.clockLabel(minutesOfDay: alarmMinutes) }

    var body: some View {
        GeometryReader { proxy in
            let full = proxy.size.width
            let strokes = max(1, full - grip)
            let step = (strokes - barWidth) / CGFloat(RampScale.bars - 1)
            let silent = CGFloat(RampScale.bars - RampScale.activeBars(window: window))
            // Der linke Griff steht mittig in der Lücke vor dem ersten klingenden Strich, nie unter dem rechten.
            let startX = min(max(0, silent * step - (step - barWidth) / 2), full - 28)
            ZStack(alignment: .topLeading) {
                StepRamp(levels: StepRamp.levels(window: window), barWidth: barWidth, hollow: true)
                    .frame(width: strokes, height: height)
                    .animation(.easeOut(duration: 0.15), value: window)
                handle.position(x: startX, y: height / 2)
                    .gesture(startGesture(width: step * CGFloat(RampScale.bars)))
                    .accessibilityElement()
                    .accessibilityLabel(T("home.ramp.start"))
                    .accessibilityValue(startLabel)
                    .accessibilityAdjustableAction { direction in
                        setWindow(window + (direction == .increment ? 2 : -2))
                    }
                handle.position(x: full - grip / 2 + pull, y: height / 2)
                    .gesture(endGesture)
                    .accessibilityElement()
                    .accessibilityLabel(T("home.ramp.full"))
                    .accessibilityValue(endLabel)
                    .accessibilityAdjustableAction { direction in
                        alarmMinutes = RampScale.alarm(from: alarmMinutes, dragged: direction == .increment ? 9 : -9)
                    }
                // Die Zeiten stehen unter ihren Griffen; bei kurzem Fenster rücken sie auseinander.
                if window > 0 {
                    timeLabel(startLabel)
                        .position(x: min(max(startX, 20), full - 104), y: height + 20)
                }
                timeLabel(endLabel)
                    .frame(width: 90, alignment: .trailing)
                    .position(x: full - 45, y: height + 20)
            }
        }
        .frame(height: height + 36)
        // Uhrzeiten laufen immer von links nach rechts.
        .environment(\.layoutDirection, .leftToRight)
    }

    private func timeLabel(_ text: String) -> some View {
        // Gedeckelt: Beide Zeiten stehen in einer Zeile unter den Strichen und dürfen sich nie überdecken.
        Text(text).font(Typo.scaled(15, weight: .semibold, limit: 17)).monospacedDigit().foregroundStyle(Palette.ink)
            .lineLimit(1).fixedSize().accessibilityHidden(true)
    }

    private var handle: some View {
        ZStack {
            Rectangle().fill(Palette.ink).frame(width: 1.5, height: height)
            Capsule().fill(Palette.ground)
                .overlay(Capsule().strokeBorder(Palette.ink, lineWidth: 1.5))
                .frame(width: 16, height: 40)
            HStack(spacing: 3) {
                ForEach(0..<2, id: \.self) { _ in Rectangle().fill(Palette.ink).frame(width: 1, height: 12) }
            }
        }
        .frame(width: 44, height: height)
        .contentShape(Rectangle())
    }

    private func startGesture(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .global)
            .onChanged { value in
                let from = dragStart ?? window
                if dragStart == nil { dragStart = window }
                let origin = 1 - Double(from) / Double(AlarmSettings.maxWindow)
                setWindow(RampScale.window(atShare: origin + Double(value.translation.width / width)))
            }
            .onEnded { _ in dragStart = nil }
    }

    private var endGesture: some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .global)
            .onChanged { value in
                let from = dragStart ?? alarmMinutes
                if dragStart == nil { dragStart = alarmMinutes }
                // Der Griff gibt nur ein Stück nach, die Uhrzeit läuft weiter.
                pull = min(8, max(-24, value.translation.width / 6))
                let next = RampScale.alarm(from: from, dragged: Double(value.translation.width))
                guard next != alarmMinutes else { return }
                alarmMinutes = next
                RampTick.shared.play(level: 1)
            }
            .onEnded { _ in
                dragStart = nil
                withAnimation(.easeOut(duration: 0.2)) { pull = 0 }
            }
    }

    private func setWindow(_ value: Int) {
        let next = min(AlarmSettings.maxWindow, max(0, value))
        guard next != window else { return }
        window = next
        RampTick.shared.play(level: Double(next) / Double(AlarmSettings.maxWindow))
    }
}

/// Je Strich ein leiser Ton und ein Tasten-Ruck. Folgt dem Stummschalter.
@MainActor
final class RampTick {
    static let shared = RampTick()
    private let haptic = UISelectionFeedbackGenerator()
    private var player: AVAudioPlayer?

    func play(level: Double) {
        haptic.selectionChanged()
        guard !AlarmEngine.shared.isRunning else { return }
        if player == nil {
            try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            player = Bundle.main.url(forResource: "strich", withExtension: "wav").flatMap { try? AVAudioPlayer(contentsOf: $0) }
        }
        player?.volume = Float(0.08 + 0.3 * min(1, max(0, level)))
        player?.currentTime = 0
        player?.play()
    }
}
