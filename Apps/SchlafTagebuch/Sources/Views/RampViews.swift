import SwiftUI
import AVFoundation
import PhotoCore

/// Maße der Weckrampe, für Zeichnung, Griff und Beschriftung dieselben.
enum RampGeometry {
    static let bar: CGFloat = 8

    static func x(_ index: CGFloat, width: CGFloat) -> CGFloat {
        bar / 2 + (width - bar) / CGFloat(RampScale.bars - 1) * index
    }

    /// Mitte des Griffs: vor dem ersten klingenden Strich, nie über dem letzten und nie über den Rand hinaus.
    static func handleX(window: Int, width: CGFloat) -> CGFloat {
        let first = CGFloat(RampScale.bars - RampScale.activeBars(window: window))
        return max(15, x(min(first - 0.25, 17.7), width: width))
    }

    /// Diese Striche verdeckt der Griff; sie werden nicht gezeichnet.
    static func covered(window: Int, width: CGFloat) -> Set<Int> {
        let handle = handleX(window: window, width: width)
        return Set((0..<RampScale.bars).filter { abs(x(CGFloat($0), width: width) - handle) < 19.5 })
    }
}

/// Weckrampe: 20 Striche, die zur Weckzeit hin ansteigen. Grauer Umriss = geplant, gefüllt in Orange = gestellt.
struct StepRamp: View {
    /// Höhe je Strich, 0…1 (0 = noch still, ein Punkt).
    let levels: [Double]
    /// So viele Striche von links sind gefüllt, der Rest ist Umriss.
    var filled = 0
    var hidden: Set<Int> = []
    var color: Color = Palette.accent
    /// Geplante Striche und stille Punkte.
    var plan: Color = Palette.horizon

    /// Ohne Anlauf klingt nur der letzte Strich.
    static func levels(window: Int) -> [Double] {
        (0..<RampScale.bars).map { bar in
            window == 0 ? (bar == RampScale.bars - 1 ? 1 : 0) : RampScale.level(bar: bar, window: window)
        }
    }

    static func height(_ level: Double) -> Double { level <= 0 ? 0 : 0.06 + 0.94 * pow(level, 1.15) }

    var body: some View {
        GeometryReader { proxy in
            ForEach(levels.indices, id: \.self) { index in
                if !hidden.contains(index) {
                    let x = RampGeometry.x(CGFloat(index), width: proxy.size.width)
                    if levels[index] <= 0 {
                        Circle().fill(plan).frame(width: 3, height: 3).position(x: x, y: proxy.size.height - 1.5)
                    } else {
                        let tall = max(RampGeometry.bar, proxy.size.height * CGFloat(Self.height(levels[index])))
                        SoundStroke(color: color, plan: plan, filled: index < filled)
                            .frame(width: RampGeometry.bar, height: tall)
                            .position(x: x, y: proxy.size.height - tall / 2)
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Ein Strich des Wecktons.
struct SoundStroke: View {
    let color: Color
    let plan: Color
    let filled: Bool

    var body: some View {
        ZStack {
            Capsule().fill(color).opacity(filled ? 1 : 0)
            Capsule().strokeBorder(filled ? color : plan, lineWidth: 1.8)
        }
    }
}

/// Es klingelt: Die Sonne steigt mit der Lautstärke über den Horizont. Ganz oben steht sie erst, wenn der Ton voll laut ist.
struct ToneSun: View {
    /// 0…1, 1 = volle Lautstärke.
    let share: Double
    var radius: CGFloat = 112

    /// Sichtbarer Anteil der Sonne; beim ersten leisen Ton schon ein schmaler Rand.
    static func visible(share: Double) -> Double { min(1, max(0.12, share)) }

    var body: some View {
        VStack(spacing: 6) {
            SunShape(visible: Self.visible(share: share)).fill(Palette.nightAccent)
                .frame(width: radius * 2, height: radius * 2)
            Capsule().fill(Palette.nightInk).frame(maxWidth: .infinity).frame(height: 2.5)
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

/// Text mittig unter dem Griff, zweiter Text rechts bündig. Ist daneben kein Platz, entfällt der zweite; mit `stacks`
/// (sehr große Schrift) steht er stattdessen immer in einer eigenen Zeile darunter.
struct UnderHandle: Layout {
    let window: Int
    var stacks = false

    private func width(_ proposal: ProposedViewSize) -> CGFloat {
        guard let width = proposal.width, width.isFinite else { return 353 }
        return width
    }

    /// Eine Zeile, wenn sie passt, sonst umbrochen.
    private func size(_ view: LayoutSubview, width: CGFloat) -> CGSize {
        let natural = view.sizeThatFits(.unspecified)
        return natural.width <= width ? natural : view.sizeThatFits(ProposedViewSize(width: width, height: nil))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let total = width(proposal)
        let heights = subviews.map { size($0, width: total).height }
        return CGSize(width: total, height: stacks ? heights.reduce(0, +) : (heights.max() ?? 0))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let first = subviews.first else { return }
        let own = size(first, width: bounds.width)
        let middle = RampGeometry.handleX(window: window, width: bounds.width)
        let left = max(0, min(middle - own.width / 2, bounds.width - own.width))
        first.place(at: CGPoint(x: bounds.minX + left, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(own))
        guard subviews.count > 1 else { return }
        let other = size(subviews[1], width: bounds.width)
        let x = bounds.width - other.width
        // Ohne eigene Zeile und ohne Platz daneben: außerhalb des Bildschirms statt übereinander.
        let fits = stacks || left + own.width + 12 <= x
        subviews[1].place(at: CGPoint(x: bounds.minX + (fits ? x : 5000), y: bounds.minY + (stacks ? own.height : 0)),
                          anchor: .topLeading, proposal: ProposedViewSize(other))
    }
}

/// „leise ab 6:40“ unter dem Beginn der Rampe, „voll laut“ rechts. Bei sehr großer Schrift in zwei Zeilen.
struct RampLabels: View {
    let window: Int
    let start: String
    var ink: Color = Palette.ink
    var muted: Color = Palette.muted
    @Environment(\.dynamicTypeSize) private var typeSize

    private var first: String { window > 0 ? T("ramp.from", start) : T("ramp.none") }

    var body: some View {
        let isBig = typeSize.isAccessibilitySize
        UnderHandle(window: window, stacks: isBig) {
            Text(first).foregroundStyle(ink)
            // „ohne Anlauf, sofort laut“ sagt schon alles.
            if window > 0 { Text(T("ramp.full")).foregroundStyle(muted) }
        }
        .font(isBig ? Typo.text(15) : Typo.scaled(15, weight: .regular, limit: 22)).monospacedDigit()
        .lineLimit(isBig ? 3 : 1)
    }
}

/// Die bedienbare Weckrampe, grau umrandet, weil hier nur geplant wird. Der Griff stellt, ab wann der Ton leise beginnt (0 bis 40 Minuten).
struct RampEditor: View {
    let alarmMinutes: Int
    @Binding var window: Int

    @State private var dragStart: Int?
    @Environment(\.pageGround) private var pageGround
    @Environment(\.dynamicTypeSize) private var typeSize

    private var height: CGFloat { typeSize.isAccessibilitySize ? 86 : 130 }
    private var startLabel: String { SleepMath.clockLabel(minutesOfDay: alarmMinutes - window) }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                let width = proxy.size.width
                StepRamp(levels: StepRamp.levels(window: window), hidden: RampGeometry.covered(window: window, width: width))
                    .frame(height: height)
                handle
                    .position(x: RampGeometry.handleX(window: window, width: width), y: height / 2)
                    .gesture(drag(width: width))
                    .accessibilityElement()
                    .accessibilityLabel(T("ramp.handle"))
                    .accessibilityValue(window > 0 ? startLabel : T("ramp.none"))
                    .accessibilityAdjustableAction { direction in
                        setWindow(window + (direction == .increment ? 2 : -2))
                    }
            }
            .frame(height: height + 16)
            .environment(\.layoutDirection, .leftToRight)
            RampLabels(window: window, start: startLabel).accessibilityHidden(true)
        }
    }

    /// Kreis mit zwei Pfeilen auf der Grundlinie; die Tippfläche reicht über die ganze Höhe.
    private var handle: some View {
        ZStack(alignment: .bottom) {
            Color.clear
            ZStack {
                Circle().fill(pageGround)
                Circle().strokeBorder(Palette.ink, lineWidth: 1.75)
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Image(systemName: "chevron.right")
                }
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Palette.ink)
            }
            .frame(width: 31, height: 31)
            .offset(y: 13)
        }
        .frame(width: 44, height: height)
        .contentShape(Rectangle().inset(by: -13))
    }

    private func drag(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 3, coordinateSpace: .global)
            .onChanged { value in
                let from = dragStart ?? window
                if dragStart == nil { dragStart = window }
                let origin = 1 - Double(from) / Double(AlarmSettings.maxWindow)
                setWindow(RampScale.window(atShare: origin + Double(value.translation.width / max(1, width))))
            }
            .onEnded { _ in dragStart = nil }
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
