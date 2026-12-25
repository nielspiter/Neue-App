import SwiftUI
import PhotoCore

/// Die Aufnahme als graue Spur: Der Schreibpunkt steht fest am rechten Rand, das Gesagte wandert nach links weg. So gibt es
/// kein Ende, das eine Länge verspräche. Rot ist nur der Schreibpunkt, denn wer spricht, ist noch offen. Vom Punkt läuft der Faden zum Satz, der gerade entsteht. Dieselbe Zeichnung erklärt im
/// Einstieg die beiden Fragen des iPhones.
struct RecordingTrack: View, Animatable {
    /// Bisher erkannte Absätze, Unterbrechungen und Markierungen.
    let band: Band
    var elapsed: Double
    /// So viele Sekunden sind zu sehen.
    var window: Double = RecordingTrack.shownSeconds
    /// Pegel 0…1: Der Hof um den Punkt atmet mit.
    var level: Double = 0
    /// Das neueste Fähnchen fällt ein (0 = oben, 1 = steht).
    var drop: Double = 1
    var mode: Mode = .waiting
    var reduceMotion = false

    enum Mode { case running, waiting, halted }

    /// Fünf Minuten: Ein Satz ist als Stück zu erkennen, und das letzte Fähnchen bleibt lange im Bild.
    static let shownSeconds: Double = 300
    /// Mittellinie der Spur unter der Oberkante.
    static let axis: CGFloat = 28
    /// Höhe der Spur samt Bogen; darunter beginnt der Text.
    static let height: CGFloat = 74
    /// Abstand des Punktes zum rechten Rand: Der Hof bleibt ganz im Bild.
    static let dotInset: CGFloat = 22
    private static let lane: CGFloat = 16
    private static let fade: CGFloat = 48
    private typealias P = AppRecipe.Palette

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(level, drop) }
        set { level = newValue.first; drop = newValue.second }
    }

    var body: some View {
        Canvas { context, size in draw(in: context, size: size) }
            .accessibilityHidden(true)
    }

    /// Ort einer Zeit: Jetzt liegt am Punkt, `window` Sekunden davor am linken Rand.
    nonisolated static func place(of time: Double, elapsed: Double, window: Double, dot: CGFloat) -> CGFloat {
        dot * CGFloat(1 - (elapsed - time) / max(1, window))
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let axis = Self.axis, lane = Self.lane
        let dot = size.width - (mode == .halted ? 52 : Self.dotInset)
        func place(_ time: Double) -> CGFloat { Self.place(of: time, elapsed: elapsed, window: window, dot: dot) }
        // Die Linie beginnt mit der Aufnahme und endet am Punkt.
        let start = max(0, place(0))
        // Noch kein Text: Dann steht nur der Punkt da, kein Strichrest daneben.
        if !band.spans.isEmpty { context.fill(Path(CGRect(x: start, y: axis - 0.75, width: max(0, dot - start), height: 1.5)), with: .color(P.line)) }
        for span in band.spans {
            let from = max(0, place(span.start)), to = min(dot, place(span.end))
            guard to > from else { continue }
            let rect = CGRect(x: from, y: axis - lane / 2, width: max(2, to - from - 1.8), height: lane)
            context.fill(Path(roundedRect: rect, cornerRadius: min(3.5, rect.width / 2)), with: .color(P.voice3))
        }
        // Älteres ist schon aus dem Bild gewandert: Links läuft die Spur aus, statt abgeschnitten zu wirken.
        if elapsed > window {
            let fade = CGRect(x: 0, y: axis - lane / 2 - 1, width: Self.fade, height: lane + 2)
            context.fill(Path(fade), with: .linearGradient(Gradient(colors: [P.paper, P.paper.opacity(0)]),
                                                           startPoint: CGPoint(x: 0, y: axis), endPoint: CGPoint(x: Self.fade, y: axis)))
        }
        for hole in band.holes where place(hole.start) > 8 {
            dash(in: context, from: place(hole.start) - 8, to: place(hole.start) + 6)
        }
        for (index, mark) in band.marks.enumerated() where place(mark) >= 0 {
            let isNew = index == band.marks.count - 1
            let lift = isNew && !reduceMotion ? CGFloat(1 - drop) * -16 : 0
            let foot = axis - lane / 2 - 5 + lift
            context.fill(ConversationBand.flag(x: place(mark), foot: foot, top: foot - 15), with: .color(P.ink))
        }
        if mode == .halted {
            dash(in: context, from: dot + 4, to: size.width)
        } else {
            drawThread(in: context, size: size, dot: dot)
        }
    }

    private func dash(in context: GraphicsContext, from: CGFloat, to: CGFloat) {
        context.fill(Path(CGRect(x: from, y: Self.axis - Self.lane / 2, width: max(0, to - from), height: Self.lane)), with: .color(P.paper))
        context.stroke(ConversationBand.dash(from: from, to: to, y: Self.axis), with: .color(P.muted), style: StrokeStyle(lineWidth: 2, dash: [3, 3]))
    }

    private func drawThread(in context: GraphicsContext, size: CGSize, dot: CGFloat) {
        let axis = Self.axis
        let isRunning = mode == .running
        let path = ThreadPath.path(from: CGPoint(x: dot, y: axis), turn: axis + Self.lane / 2 + 26, to: size.height - 4)
        context.stroke(path, with: .color(isRunning ? P.muted : P.voice3), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        if isRunning {
            // Der Hof zeigt, dass das Mikrofon hört. Bei „Bewegung reduzieren“ ändert sich nur seine Deckkraft.
            let radius = reduceMotion ? 20 : 13 + 9 * CGFloat(min(1, max(0, level)))
            let strength = reduceMotion ? 0.08 + 0.16 * min(1, max(0, level)) : 0.16
            context.fill(circle(at: dot, radius: radius), with: .color(P.recording.opacity(strength)))
        }
        context.fill(circle(at: dot, radius: 11), with: .color(isRunning ? P.recording : P.muted))
    }

    private func circle(at x: CGFloat, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - radius, y: Self.axis - radius, width: radius * 2, height: radius * 2))
    }
}
