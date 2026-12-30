import SwiftUI

/// Zahl, die beim Erscheinen hochzählt.
public struct CountingNumber: View, Animatable {
    var value: Double
    let fractionDigits: Int
    let font: Font

    public init(value: Double, fractionDigits: Int = 0, font: Font) {
        self.value = value
        self.fractionDigits = fractionDigits
        self.font = font
    }

    public var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    public var body: some View {
        Text(value.formatted(.number.precision(.fractionLength(fractionDigits)).locale(TextLanguage.numbers)))
            .font(font)
            .monospacedDigit()
    }
}

/// Zählt beim ersten Erscheinen von 0 auf `target` hoch und vibriert am Ende.
public struct CountUp: View {
    let target: Double
    let fractionDigits: Int
    let font: Font
    let duration: Double
    @State private var shown: Double = 0

    public init(_ target: Double, fractionDigits: Int = 0, font: Font, duration: Double = 1.1) {
        self.target = target
        self.fractionDigits = fractionDigits
        self.font = font
        self.duration = duration
    }

    public var body: some View {
        CountingNumber(value: shown, fractionDigits: fractionDigits, font: font)
            .onAppear {
                withAnimation(.easeOut(duration: duration)) { shown = target }
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) { Haptics.success() }
            }
            .onChange(of: target) { _, newValue in
                withAnimation(.snappy) { shown = newValue }
            }
            .accessibilityLabel(target.formatted(.number.precision(.fractionLength(fractionDigits)).locale(TextLanguage.numbers)))
    }
}

/// Konfetti für besondere Momente (Ziel erreicht, seltener Fund).
public struct ConfettiView: View {
    @Environment(\.theme) private var theme
    @State private var start = Date()
    private let pieces: [Piece]
    let duration: Double

    struct Piece {
        let x: Double
        let delay: Double
        let speed: Double
        let spin: Double
        let size: Double
        let colorIndex: Int
        let drift: Double
    }

    public init(count: Int = 90, duration: Double = 3.2) {
        self.duration = duration
        var generator = SystemRandomNumberGenerator()
        pieces = (0..<count).map { _ in
            Piece(
                x: Double.random(in: 0...1, using: &generator),
                delay: Double.random(in: 0...0.6, using: &generator),
                speed: Double.random(in: 0.55...1.1, using: &generator),
                spin: Double.random(in: 1...5, using: &generator),
                size: Double.random(in: 6...11, using: &generator),
                colorIndex: Int.random(in: 0...3, using: &generator),
                drift: Double.random(in: -60...60, using: &generator)
            )
        }
    }

    public var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let elapsed = timeline.date.timeIntervalSince(start)
                let colors: [Color] = [theme.accent, theme.accentSecondary, .yellow, .pink]
                for piece in pieces {
                    let t = elapsed - piece.delay
                    guard t > 0, t < duration else { continue }
                    let progress = t / duration
                    let y = -20 + progress * piece.speed * (size.height + 80) * 1.3
                    let x = piece.x * size.width + sin(t * piece.spin) * piece.drift
                    var copy = context
                    copy.opacity = 1 - max(0, progress - 0.75) * 4
                    copy.translateBy(x: x, y: y)
                    copy.rotate(by: .radians(t * piece.spin * 2))
                    let rect = CGRect(x: -piece.size / 2, y: -piece.size / 4, width: piece.size, height: piece.size / 2)
                    copy.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(colors[piece.colorIndex]))
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .onAppear { start = Date() }
    }
}

/// Erzeugt ein Bild aus einer Ansicht, z. B. für die Teilen-Karte (Instagram, TikTok).
@MainActor
public enum ShareImage {
    public static func render<Content: View>(_ view: Content, width: CGFloat = 1080 / 3) -> UIImage? {
        let renderer = ImageRenderer(content: view.frame(width: width))
        renderer.scale = 3
        return renderer.uiImage
    }
}
