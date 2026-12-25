import SwiftUI

/// Wo Fernseher und Formen auf dem Weg vom Zeichen zum Pult gerade stehen. 0: der Fernseher mitten im Bild, die drei Formen darin.
/// 1: alles genau dort, wo das Pult es zeigt. Reine Rechnung, damit Tests sie prüfen.
struct ArrivalFrames: Equatable {
    let tv: CGRect
    let channel: CGRect
    let volume: CGRect
    /// Mitte von Scheibe und Ring, dazu beide Halbmesser.
    let mid: CGPoint
    let disc: CGFloat
    let ring: CGFloat

    init(_ way: Double, layout: PultLayout) {
        let p = CGFloat(min(max(way, 0), 1)), rest = 1 - p
        // Der Fernseher und die Mitten der Formen ziehen schnell los, die Größe kommt nach: So ist jede Form schon draußen,
        // bevor sie wächst, und verdeckt den Fernseher nicht.
        let glide = 1 - rest * rest * rest, dash = 1 - rest * rest * rest * rest
        let grow = p < 0.5 ? 2 * p * p : 1 - 2 * rest * rest
        let first = layout.small ? CGSize(width: 162, height: 99) : CGSize(width: 216, height: 132)
        let start = CGRect(x: (layout.width - first.width) / 2, y: layout.height * 0.458 - first.height / 2, width: first.width, height: first.height)
        let screen = Self.mix(start, layout.tv, glide)
        let mark = screen.height * 0.455, heart = CGPoint(x: screen.midX, y: screen.midY)

        // Maße wie `RestMark`: Säulen 0,4 breit, Scheibe 0,8, dazwischen 0,13.
        func pillar(_ side: CGFloat, _ goal: CGRect) -> CGRect {
            let from = CGPoint(x: heart.x + side * 0.73 * mark, y: heart.y)
            let now = Self.mix(from, CGPoint(x: goal.midX, y: goal.midY), dash)
            let w = Self.mix(0.4 * mark, goal.width, grow), h = Self.mix(mark, goal.height, grow)
            return CGRect(x: now.x - w / 2, y: now.y - h / 2, width: w, height: h)
        }
        tv = screen
        channel = pillar(-1, layout.channel)
        volume = pillar(1, layout.volume)
        mid = Self.mix(heart, layout.ringMid, dash)
        disc = Self.mix(0.4 * mark, layout.ok, grow)
        ring = Self.mix(0.4 * mark, layout.ring, grow)
    }

    private static func mix(_ a: CGFloat, _ b: CGFloat, _ q: CGFloat) -> CGFloat { a + (b - a) * q }
    private static func mix(_ a: CGPoint, _ b: CGPoint, _ q: CGFloat) -> CGPoint { CGPoint(x: mix(a.x, b.x, q), y: mix(a.y, b.y, q)) }
    private static func mix(_ a: CGRect, _ b: CGRect, _ q: CGFloat) -> CGRect {
        CGRect(x: mix(a.minX, b.minX, q), y: mix(a.minY, b.minY, q), width: mix(a.width, b.width, q), height: mix(a.height, b.height, q))
    }
}

/// Eine der Formen an ihrem Platz auf dem Weg.
private struct ArrivalShape: Shape {
    enum Part { case tv, channel, volume, ring, disc }
    let part: Part
    let layout: PultLayout
    var way: Double
    var animatableData: Double {
        get { way }
        set { way = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let f = ArrivalFrames(way, layout: layout)
        switch part {
        case .tv: return TVOutline().path(in: f.tv)
        case .channel: return Pillar(side: .left).path(in: f.channel)
        case .volume: return Pillar(side: .right).path(in: f.volume)
        case .ring: return circle(f.mid, f.ring)
        case .disc: return circle(f.mid, f.disc)
        }
    }

    private func circle(_ mid: CGPoint, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: mid.x - radius, y: mid.y - radius, width: 2 * radius, height: 2 * radius))
    }
}

/// Der Fernseher und seine drei Formen, noch ohne Beschriftung.
private struct ArrivalStage: View {
    @Environment(\.colorScheme) private var scheme
    let layout: PultLayout
    let way: Double

    var body: some View {
        ZStack {
            shape(.tv).stroke(Palette.tvEdge, style: StrokeStyle(lineWidth: scheme == .dark ? 2 : 2.5, lineCap: .round))
            // Erst auf der zweiten Hälfte wird aus der Farbe des Zeichens die der Taste: Unterwegs bleibt sie klar.
            let near = max(0, 2 * way - 1)
            shape(.channel).fill(Palette.markChannel)
            shape(.channel).fill(Palette.channel).opacity(near)
            shape(.volume).fill(Palette.markTone)
            shape(.volume).fill(Palette.tone).opacity(near)
            shape(.ring).fill(Palette.pad)
            shape(.disc).fill(Palette.blue)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func shape(_ part: ArrivalShape.Part) -> ArrivalShape { ArrivalShape(part: part, layout: layout, way: way) }
}

/// Nach der ersten gelungenen Verbindung mit einem Fernseher, auch dem Beispiel: Sein Zeichen wird zum Pult. Einmal je Fernseher
/// (`AppNav.arrival`), nie beim normalen Öffnen. Jede Berührung beendet es sofort; mit VoiceOver steht gleich das Pult da.
struct Arrival: ViewModifier {
    static let seconds = 0.7

    @Environment(AppNav.self) private var nav
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var still
    let layout: PultLayout
    @State private var way = ShotArgs.arrival ?? 0
    /// Die Formen sind da: Beschriftungen und Fernseher blenden ein, ab jetzt gehen die Tasten.
    @State private var hasLanded = false

    private var isOn: Bool { nav.arrival != nil && nav.arrival == store.current?.id }

    func body(content: Content) -> some View {
        ZStack {
            // „Bewegung reduzieren“: nur überblenden. Sonst liegen die Formen schon genau unter ihren Tasten.
            if isOn { ArrivalStage(layout: layout, way: way).opacity(hasLanded && still ? 0 : 1) }
            content.opacity(isOn && !hasLanded ? 0 : 1)
            if isOn && !hasLanded { touch }
        }
        .task(id: nav.arrival) { await play() }
    }

    private var touch: some View {
        Color.clear.contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { _ in end() })
            .accessibilityHidden(true)
    }

    private func play() async {
        guard isOn, ShotArgs.arrival == nil else { return }
        guard !UIAccessibility.isVoiceOverRunning else { end(); return }
        // Erst muss die Seite vom Verbinden weg sein.
        guard await rest(0.3) else { return }
        if !still {
            withAnimation(.linear(duration: Self.seconds)) { way = 1 }
            guard await rest(Self.seconds) else { return }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
        withAnimation(.easeOut(duration: 0.25)) { hasLanded = true }
        guard await rest(0.25) else { return }
        end()
    }

    /// `false`: inzwischen beendet.
    private func rest(_ seconds: Double) async -> Bool {
        try? await Task.sleep(for: .seconds(seconds))
        return !Task.isCancelled
    }

    private func end() {
        nav.arrival = nil
        way = 0
        hasLanded = false
    }
}
