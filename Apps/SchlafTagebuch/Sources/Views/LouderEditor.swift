import SwiftUI
import AVFoundation
import PhotoCore

/// Maße des Griffs und der Tonringe: Die Ringe der Sonne reichen immer bis zum Griff.
struct LouderGeometry: Equatable {
    static let sun: CGFloat = 30
    static let knob: CGFloat = 36

    let width: CGFloat

    /// Mitte der Sonne, rechts bündig.
    var sunX: CGFloat { width - Self.sun }
    /// Der Griff bleibt ganz auf der Linie und vor der Sonne.
    private var left: CGFloat { Self.knob / 2 }
    private var right: CGFloat { sunX - Self.sun - Self.knob / 2 - 4 }

    func handleX(window: Int) -> CGFloat {
        right - (right - left) * CGFloat(window) / CGFloat(AlarmSettings.maxWindow)
    }

    func window(atX x: CGFloat) -> Int { WindowScale.window(atShare: Double((x - left) / max(1, right - left))) }

    struct Arc: Equatable {
        let radius: CGFloat
        let width: CGFloat
        /// Bogenlänge in Grad, vom Horizont aufwärts.
        let angle: Double
    }

    /// Je vier Minuten ein Bogen, höchstens fünf; ohne Vorlauf keiner.
    func arcs(window: Int) -> [Arc] {
        guard window > 0 else { return [] }
        let count = SunScene.rings(window: window)
        let room = sunX - handleX(window: window) - Self.knob / 2 - 6 - Self.sun
        let widths: [CGFloat] = [11, 8.5, 6.5, 4.5, 2.5], angles: [Double] = [80, 64, 50, 37, 26]
        let thin = min(1, max(0.45, room / 104))
        return (0..<count).map { index in
            let share = count == 1 ? 1 : 0.16 + 0.84 * CGFloat(index) / CGFloat(count - 1)
            let radius = Self.sun + max(6, room * share)
            // Weite Bögen bleiben flach genug für die Zeichenfläche.
            let limit = Double(asin(min(1, 96 / radius))) * 180 / Double.pi
            return Arc(radius: radius, width: widths[index] * thin, angle: min(angles[index], limit))
        }
    }
}

/// Langsam lauter: Sonne am rechten Ende, ihre Ringe reichen bis zum Griff. Weiter gezogen heißt, der Ton beginnt früher (0 bis 40 Minuten).
struct LouderEditor: View {
    let alarmMinutes: Int
    @Binding var window: Int

    @State private var dragStart: CGFloat?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.pageGround) private var pageGround

    private static let height: CGFloat = 110
    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var quiet: String { T("window.quiet", SleepMath.clockLabel(minutesOfDay: alarmMinutes - window)) }
    private var loud: String { T("window.loud", SleepMath.clockLabel(minutesOfDay: alarmMinutes)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(window > 0 ? T("window.louder", window) : T("window.none"))
                .font(Typo.scaled(21, weight: .semibold, limit: isBig ? 28 : nil)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            GeometryReader { proxy in
                let geometry = LouderGeometry(width: proxy.size.width)
                drawing(geometry)
                handle
                    .accessibilityElement()
                    .accessibilityLabel(T("ramp.handle"))
                    .accessibilityValue(window > 0 ? quiet : T("window.none"))
                    .accessibilityAdjustableAction { direction in
                        // Höher = länger sanft.
                        choose(window + (direction == .increment ? WindowScale.step : -WindowScale.step))
                    }
                    .position(x: geometry.handleX(window: window), y: Self.height)
                    .gesture(drag(geometry))
            }
            .frame(height: Self.height + 22)
            .environment(\.layoutDirection, .leftToRight)
            labels
        }
    }

    private func drawing(_ geometry: LouderGeometry) -> some View {
        let arcs = geometry.arcs(window: window)
        return ZStack(alignment: .topLeading) {
            ZStack(alignment: .topLeading) {
                ForEach(arcs.indices, id: \.self) { index in
                    Path { path in
                        path.addRelativeArc(center: CGPoint(x: geometry.sunX, y: Self.height), radius: arcs[index].radius,
                                            startAngle: .degrees(180), delta: .degrees(arcs[index].angle))
                    }
                    .stroke(Palette.accent, style: StrokeStyle(lineWidth: arcs[index].width, lineCap: .round))
                }
                SunDisc(visible: 0.5, radius: LouderGeometry.sun)
                    .position(x: geometry.sunX, y: Self.height - LouderGeometry.sun)
            }
            .frame(width: geometry.width, height: Self.height)
            .clipped()
            Capsule().fill(Palette.ink).frame(width: geometry.width, height: 2).position(x: geometry.width / 2, y: Self.height)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Kreis mit Pfeilen nach beiden Seiten; die Tippfläche ist größer.
    private var handle: some View {
        ZStack {
            Circle().fill(pageGround)
            Circle().strokeBorder(Palette.ink, lineWidth: 2)
            HStack(spacing: 6) {
                Image(systemName: "chevron.left")
                Image(systemName: "chevron.right")
            }
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Palette.ink)
        }
        .frame(width: LouderGeometry.knob, height: LouderGeometry.knob)
        .padding(10)
        .contentShape(Rectangle())
    }

    /// „6:40 leise“ unter dem Griff, „7:00 laut“ unter der Sonne; bei sehr großer Schrift links und rechts außen, wenn das nicht passt, untereinander.
    private var labels: some View {
        Group {
            if isBig {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) {
                        if window > 0 { Text(quiet).fixedSize() }
                        Spacer(minLength: 0)
                        Text(loud).fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        if window > 0 { Text(quiet) }
                        Text(loud)
                    }
                }
            } else {
                UnderHandle(window: window) {
                    Text(window > 0 ? quiet : "")
                    Text(loud)
                }
            }
        }
        .font(Typo.scaled(16, weight: .regular, limit: isBig ? 26 : 22)).monospacedDigit()
        .foregroundStyle(Palette.ink)
        .lineLimit(1).minimumScaleFactor(0.6)
        .accessibilityHidden(true)
    }

    private func drag(_ geometry: LouderGeometry) -> some Gesture {
        DragGesture(minimumDistance: 2, coordinateSpace: .global)
            .onChanged { value in
                let start = dragStart ?? geometry.handleX(window: window)
                if dragStart == nil { dragStart = start }
                choose(geometry.window(atX: start + value.translation.width))
            }
            .onEnded { _ in dragStart = nil }
    }

    private func choose(_ value: Int) {
        let next = min(AlarmSettings.maxWindow, max(0, value))
        guard next != window else { return }
        window = next
        SliderTick.shared.play(level: Double(next) / Double(AlarmSettings.maxWindow))
    }
}

/// Erster Text mittig unter dem Griff, zweiter rechts bündig. Stoßen sie zusammen, rückt der erste nach links.
struct UnderHandle: Layout {
    let window: Int

    private func width(_ proposal: ProposedViewSize) -> CGFloat {
        guard let width = proposal.width, width.isFinite else { return 353 }
        return width
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: width(proposal), height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let first = subviews[0].sizeThatFits(.unspecified), last = subviews[1].sizeThatFits(.unspecified)
        let right = bounds.width - last.width
        let middle = LouderGeometry(width: bounds.width).handleX(window: window)
        let left = max(0, min(middle - first.width / 2, right - 12 - first.width))
        subviews[0].place(at: CGPoint(x: bounds.minX + left, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(first))
        subviews[1].place(at: CGPoint(x: bounds.minX + right, y: bounds.minY), anchor: .topLeading, proposal: ProposedViewSize(last))
    }
}

/// Je Schritt ein leiser Ton und ein Tasten-Ruck. Folgt dem Stummschalter.
@MainActor
final class SliderTick {
    static let shared = SliderTick()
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
