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

/// Weckrampe: 20 Striche, die zur Weckzeit hin ansteigen. Umriss = geplant, gefüllt = gestellt.
struct StepRamp: View {
    /// Höhe je Strich, 0…1 (0 = noch still, ein Punkt).
    let levels: [Double]
    /// So viele Striche von links sind gefüllt, der Rest ist Umriss.
    var filled = 0
    var hidden: Set<Int> = []
    var color: Color = Palette.accent
    var dot: Color = Palette.horizon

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
                        Circle().fill(dot).frame(width: 3, height: 3).position(x: x, y: proxy.size.height - 1.5)
                    } else {
                        let tall = max(RampGeometry.bar, proxy.size.height * CGFloat(Self.height(levels[index])))
                        SoundStroke(color: color, filled: index < filled)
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
    let filled: Bool

    var body: some View {
        ZStack {
            Capsule().fill(color).opacity(filled ? 1 : 0)
            Capsule().strokeBorder(color, lineWidth: 1.8)
        }
    }
}

/// Der klingende Weckton als aufgehende Sonne aus Strichen: So viele sind gefüllt, wie der Ton schon laut ist.
struct ToneSun: View {
    /// 0…1, 1 = volle Lautstärke.
    let share: Double
    static let radius: CGFloat = 121
    static let strokes = 17

    static func filled(share: Double) -> Int { min(strokes, max(1, Int((share * Double(strokes)).rounded()))) }

    var body: some View {
        let on = Self.filled(share: share)
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 6) {
                ForEach(0..<Self.strokes, id: \.self) { index in
                    let side = CGFloat(index - Self.strokes / 2) * 14
                    // Halbe Sehne des Kreises plus Höhe der Mitte über dem Horizont: Alle Striche stehen auf der Linie.
                    let tall = (Self.radius * Self.radius - side * side).squareRoot() + Self.radius / 2
                    SoundStroke(color: Palette.nightAccent, filled: index < on).frame(width: 8, height: tall)
                }
            }
            Capsule().fill(Palette.nightInk).frame(maxWidth: .infinity).frame(height: 2.5)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Text mittig unter dem Griff, zweiter Text rechts bündig. Ist kein Platz für beide, entfällt der zweite.
struct UnderHandle: Layout {
    let window: Int

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 353, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let first = subviews.first else { return }
        let size = first.sizeThatFits(.unspecified)
        let middle = RampGeometry.handleX(window: window, width: bounds.width)
        let left = max(0, min(middle - size.width / 2, bounds.width - size.width))
        first.place(at: CGPoint(x: bounds.minX + left, y: bounds.minY), anchor: .topLeading, proposal: .unspecified)
        guard subviews.count > 1 else { return }
        let other = subviews[1].sizeThatFits(.unspecified)
        let x = bounds.width - other.width
        let fits = left + size.width + 12 <= x
        // Außerhalb des Bildschirms statt übereinander.
        subviews[1].place(at: CGPoint(x: bounds.minX + (fits ? x : 5000), y: bounds.minY), anchor: .topLeading, proposal: .unspecified)
    }
}

/// „leise ab 6:40“ unter dem Beginn der Rampe, „voll laut“ rechts. Bei sehr großer Schrift eine Zeile links.
struct RampLabels: View {
    let window: Int
    let start: String
    var ink: Color = Palette.ink
    var muted: Color = Palette.muted
    @Environment(\.dynamicTypeSize) private var typeSize

    private var first: String { window > 0 ? T("ramp.from", start) : T("ramp.none") }

    var body: some View {
        if typeSize.isAccessibilitySize {
            Text(first).font(Typo.text(15)).monospacedDigit().foregroundStyle(ink)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            UnderHandle(window: window) {
                Text(first).foregroundStyle(ink)
                Text(T("ramp.full")).foregroundStyle(muted)
            }
            .font(Typo.scaled(15, weight: .regular, limit: 22)).monospacedDigit()
            .lineLimit(1)
        }
    }
}

/// Die bedienbare Weckrampe, umrandet, weil hier nur geplant wird. Der Griff stellt, ab wann der Ton leise beginnt (0 bis 40 Minuten).
struct RampEditor: View {
    let alarmMinutes: Int
    @Binding var window: Int

    @State private var dragStart: Int?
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
                Circle().fill(Palette.ground)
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
