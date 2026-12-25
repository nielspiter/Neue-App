import SwiftUI
import PhotoCore

/// Die Aufnahme als eine graue Spur: links der Beginn, am Ende der Schreibpunkt. Von dort läuft ein Faden zum Text; so sieht
/// man, wie aus Ton Schrift wird. Dieselbe Zeichnung erklärt im Einstieg die beiden Fragen des iPhones.
struct RecordingTrack: View, Animatable {
    /// Bisher erkannte Absätze, Unterbrechungen und Markierungen. `duration` wird nicht gebraucht, es gilt `span`.
    let band: Band
    let elapsed: Double
    /// Zeit, die der vollen Breite entspricht.
    var span: Double
    /// Pegel 0…1: Der Hof um den Punkt atmet mit.
    var level: Double = 0
    /// Das neueste Fähnchen fällt ein (0 = oben, 1 = steht).
    var drop: Double = 1
    var mode: Mode = .waiting
    var reduceMotion = false

    enum Mode { case running, waiting, halted }

    /// Mittellinie der Spur unter der Oberkante.
    static let axis: CGFloat = 30
    /// Höhe der Spur samt Skala; darunter beginnt der Text.
    static let height: CGFloat = 68
    private static let lane: CGFloat = 16
    private typealias P = AppRecipe.Palette

    var animatableData: AnimatablePair<Double, AnimatablePair<Double, Double>> {
        get { AnimatablePair(span, AnimatablePair(level, drop)) }
        set {
            span = newValue.first
            level = newValue.second.first
            drop = newValue.second.second
        }
    }

    var body: some View {
        Canvas { context, size in draw(in: context, size: size) }
            .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        var scaled = band
        scaled.duration = max(1, span)
        let layout = BandLayout(scaled)
        let step = size.width / CGFloat(layout.fields)
        let axis = Self.axis, lane = Self.lane
        let dot = min(size.width - 1, max(1.5, size.width * layout.position(of: elapsed)))
        context.fill(Path(CGRect(x: 0, y: axis - 0.75, width: size.width, height: 1.5)), with: .color(P.line))

        for run in layout.runs {
            let from = CGFloat(run.from) * step
            let width = min(CGFloat(run.to) * step - 2, dot) - from
            guard width > 0 else { continue }
            let rect = CGRect(x: from, y: axis - lane / 2, width: width, height: lane)
            context.fill(Path(roundedRect: rect, cornerRadius: min(4, width / 2)), with: .color(P.voice3))
        }
        for cut in layout.cuts {
            let from = CGFloat(cut.lowerBound) * step, to = CGFloat(cut.upperBound) * step - 2
            dash(in: context, from: from, to: to)
        }
        for (index, mark) in band.marks.enumerated() {
            let x = min(size.width - 10, max(0, size.width * layout.position(of: mark)))
            let isNew = index == band.marks.count - 1
            let lift = isNew && !reduceMotion ? CGFloat(1 - drop) * -16 : 0
            var flag = context
            flag.opacity = isNew ? drop : 1
            flag.fill(ConversationBand.flag(x: x, foot: axis + lift, top: 6 + lift), with: .color(P.ink))
        }
        if mode == .halted {
            dash(in: context, from: min(dot + 4, size.width - 20), to: min(dot + 48, size.width))
        } else {
            drawThread(in: context, size: size, dot: dot)
        }
    }

    private func dash(in context: GraphicsContext, from: CGFloat, to: CGFloat) {
        context.fill(Path(CGRect(x: from, y: Self.axis - 1.5, width: max(0, to - from), height: 3)), with: .color(P.paper))
        context.stroke(ConversationBand.dash(from: from, to: to, y: Self.axis), with: .color(P.muted), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
    }

    private func drawThread(in context: GraphicsContext, size: CGSize, dot: CGFloat) {
        let axis = Self.axis
        let isRunning = mode == .running
        let gradient = Gradient(stops: [.init(color: isRunning ? P.brick : P.voice3, location: 0), .init(color: P.voice3, location: 0.75)])
        context.stroke(Self.thread(from: CGPoint(x: dot, y: axis), to: size.height - 1.5),
                       with: .linearGradient(gradient, startPoint: CGPoint(x: dot, y: axis), endPoint: CGPoint(x: 0, y: axis + 34)),
                       style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        if isRunning {
            // Der Hof zeigt, dass das Mikrofon hört. Bei „Bewegung reduzieren“ ändert sich nur seine Deckkraft.
            let radius = reduceMotion ? 20 : 13 + 11 * CGFloat(min(1, max(0, level)))
            let strength = reduceMotion ? 0.08 + 0.16 * min(1, max(0, level)) : 0.16
            context.fill(circle(at: dot, radius: radius), with: .color(P.brick.opacity(strength)))
        }
        context.fill(circle(at: dot, radius: 11), with: .color(isRunning ? P.brick : P.muted))
    }

    private func circle(at x: CGFloat, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - radius, y: Self.axis - radius, width: radius * 2, height: radius * 2))
    }

    /// Vom Punkt 34 nach unten, im Bogen nach links bis zum Rand, dann senkrecht am Text entlang.
    nonisolated static func thread(from dot: CGPoint, to bottom: CGFloat) -> Path {
        let turn = dot.y + 34, left: CGFloat = 1.5
        var path = Path()
        path.move(to: dot)
        // Ganz am Anfang steht der Punkt schon am linken Rand: Dann läuft der Faden gerade hinunter.
        let arc = min(14, max(0, (dot.x - left) / 2))
        path.addLine(to: CGPoint(x: dot.x, y: turn - arc))
        path.addQuadCurve(to: CGPoint(x: dot.x - arc, y: turn), control: CGPoint(x: dot.x, y: turn))
        path.addLine(to: CGPoint(x: left + arc, y: turn))
        path.addQuadCurve(to: CGPoint(x: left, y: turn + arc), control: CGPoint(x: left, y: turn))
        path.addLine(to: CGPoint(x: left, y: max(turn + arc, bottom)))
        return path
    }

    /// Kleinste passende Skala: 2, 5, 10, 20, 40, 80 … Minuten.
    nonisolated static func span(for elapsed: Double) -> Double {
        var minutes = 2.0
        for next in [5.0, 10] where elapsed >= minutes * 60 { minutes = next }
        while elapsed >= minutes * 60 { minutes *= 2 }
        return minutes * 60
    }
}
