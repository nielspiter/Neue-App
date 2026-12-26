import SwiftUI

/// Der Textmarker von Briefklar: ein gelber Strich mit leicht unruhigen Kanten und schräg angesetztem Ende.
/// Alle Formen sind reine Rechnung, damit sie überall gleich aussehen und geprüft werden können.
enum MarkerPath {
    /// Unruhe der Kante, höchstens 0,85 Punkt.
    static func noise(_ t: CGFloat, _ seed: CGFloat) -> CGFloat {
        sin(t * 0.031 + seed) * 0.55 + sin(t * 0.083 + seed * 2.3) * 0.3
    }

    /// Gerader Strich von links nach rechts um die Höhe `midY`; das rechte Ende ist schräg wie bei einem echten Marker.
    static func line(from x1: CGFloat, to x2: CGFloat, midY: CGFloat, width: CGFloat, seed: CGFloat) -> Path {
        guard x2 > x1, width > 0 else { return Path() }
        let half: CGFloat = width / 2
        let slant: CGFloat = width * 0.09
        let calm: CGFloat = min(1, width / 40)
        let steps = max(2, Int((x2 - x1) / 6))
        var top: [CGPoint] = []
        var bottom: [CGPoint] = []
        for index in 0...steps {
            let run: CGFloat = (x2 - x1) * CGFloat(index) / CGFloat(steps)
            let shift: CGFloat = index == 0 || index == steps ? slant : 0
            top.append(CGPoint(x: x1 + run + shift, y: midY - half - noise(run, seed) * calm))
            bottom.append(CGPoint(x: x1 + run - shift, y: midY + half + noise(run, seed + 4) * calm))
        }
        return closed(top + bottom.reversed())
    }

    /// Kehre: Der Strich läuft auf Höhe `y1` nach rechts, dreht bei `turnX` in einem Bogen nach unten und auf Höhe `y2` zurück nach links.
    struct Turn: Equatable {
        /// Wo der Strich im oberen Band beginnt.
        var startX: CGFloat
        var y1: CGFloat
        var turnX: CGFloat
        var y2: CGFloat
        /// Wo er unten links endet.
        var endX: CGFloat
        var width1: CGFloat
        var width2: CGFloat

        private var outerRadius: CGFloat { (y2 + width2 / 2 - y1 + width1 / 2) / 2 }
        /// Weitester Punkt rechts.
        var reach: CGFloat { turnX + outerRadius }

        /// Fläche: außen und innen je ein Halbkreis mit gemeinsamem Ansatz, darum ohne Knick.
        func path(seed: CGFloat = 3) -> Path {
            let outerTop: CGFloat = y1 - width1 / 2, outerBottom: CGFloat = y2 + width2 / 2
            let innerTop: CGFloat = y1 + width1 / 2, innerBottom: CGFloat = y2 - width2 / 2
            guard innerBottom > innerTop, turnX > startX, turnX > endX else { return Path() }
            var points: [CGPoint] = []
            /// Kurz vor dem Bogen beruhigt sich die Kante, damit kein Absatz entsteht.
            func calm(_ x: CGFloat) -> CGFloat { min(1, (turnX - x) / 40) }
            func arc(_ top: CGFloat, _ bottom: CGFloat, down: Bool) {
                let radius: CGFloat = (bottom - top) / 2
                let middle: CGFloat = (bottom + top) / 2
                for index in 0...40 {
                    let share: CGFloat = CGFloat(index) / 40
                    let quarter: CGFloat = .pi / 2
                    let angle: CGFloat = down ? .pi * share - quarter : quarter - .pi * share
                    points.append(CGPoint(x: turnX + cos(angle) * radius, y: middle + sin(angle) * radius))
                }
            }
            let slant: CGFloat = width1 * 0.09
            for x in stride(from: startX + slant, to: turnX, by: 6) {
                points.append(CGPoint(x: x, y: outerTop + noise(x, seed) * 0.4 * calm(x)))
            }
            arc(outerTop, outerBottom, down: true)
            for x in stride(from: turnX - 6, to: endX, by: -6) {
                points.append(CGPoint(x: x, y: outerBottom + noise(x, seed + 1) * calm(x)))
            }
            for x in stride(from: endX, to: turnX, by: 6) {
                points.append(CGPoint(x: x, y: innerBottom + noise(x, seed + 2) * calm(x)))
            }
            arc(innerTop, innerBottom, down: false)
            for x in stride(from: turnX - 6, to: startX - slant, by: -6) {
                points.append(CGPoint(x: x, y: innerTop + noise(x, seed + 3) * 0.4 * calm(x)))
            }
            return closed(points)
        }

        /// Mittellinie, an der entlang der Strich gezogen wird.
        var centerLine: Path {
            var path = Path()
            path.move(to: CGPoint(x: startX - 6, y: y1))
            path.addLine(to: CGPoint(x: turnX, y: y1))
            let radius: CGFloat = (y2 - y1) / 2
            path.addArc(center: CGPoint(x: turnX, y: y1 + radius), radius: radius, startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
            path.addLine(to: CGPoint(x: endX - 6, y: y2))
            return path
        }
    }

    /// Weg am rechten Rand hinab: rechts, Bogen, nach unten, Bogen, nach links. Der Strich wird dabei stetig breiter.
    static func way(from start: CGPoint, right: CGFloat, to endY: CGFloat, endX: CGFloat, width1: CGFloat, width2: CGFloat,
                    radius: CGFloat, seed: CGFloat) -> Path {
        guard right - radius > start.x, endY - start.y >= radius * 2 else { return Path() }
        var middle: [CGPoint] = []
        func straight(_ a: CGPoint, _ b: CGPoint) {
            let steps = max(1, Int(hypot(b.x - a.x, b.y - a.y) / 6))
            for index in 0...steps {
                let t: CGFloat = CGFloat(index) / CGFloat(steps)
                middle.append(CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t))
            }
        }
        func bend(_ center: CGPoint, from angle: CGFloat) {
            for index in 1..<20 {
                let quarter: CGFloat = .pi / 2
                let a: CGFloat = angle + quarter * CGFloat(index) / 20
                middle.append(CGPoint(x: center.x + cos(a) * radius, y: center.y + sin(a) * radius))
            }
        }
        straight(start, CGPoint(x: right - radius, y: start.y))
        bend(CGPoint(x: right - radius, y: start.y + radius), from: -CGFloat.pi / 2)
        straight(CGPoint(x: right, y: start.y + radius), CGPoint(x: right, y: endY - radius))
        bend(CGPoint(x: right - radius, y: endY - radius), from: 0)
        straight(CGPoint(x: right - radius, y: endY), CGPoint(x: endX, y: endY))

        var runs: [CGFloat] = [0]
        for index in middle.indices.dropFirst() {
            runs.append(runs[index - 1] + hypot(middle[index].x - middle[index - 1].x, middle[index].y - middle[index - 1].y))
        }
        let growsFrom: CGFloat = right - radius - start.x
        let growsTo: CGFloat = (runs.last ?? 0) - (right - radius - endX)
        var left: [CGPoint] = []
        var rightEdge: [CGPoint] = []
        for index in middle.indices {
            let a = middle[max(0, index - 1)], b = middle[min(middle.count - 1, index + 1)]
            let length: CGFloat = max(hypot(b.x - a.x, b.y - a.y), 0.001)
            let normal = CGPoint(x: -(b.y - a.y) / length, y: (b.x - a.x) / length)
            let raw: CGFloat = min(max((runs[index] - growsFrom) / max(growsTo - growsFrom, 1), 0), 1)
            let eased: CGFloat = raw * raw * (3 - 2 * raw)
            let half: CGFloat = (width1 + (width2 - width1) * eased) / 2
            let outer: CGFloat = half + noise(runs[index], seed)
            let inner: CGFloat = half + noise(runs[index], seed + 4)
            left.append(CGPoint(x: middle[index].x - normal.x * outer, y: middle[index].y - normal.y * outer))
            rightEdge.append(CGPoint(x: middle[index].x + normal.x * inner, y: middle[index].y + normal.y * inner))
        }
        return closed(left + rightEdge.reversed())
    }

    private static func closed(_ points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)
        for point in points.dropFirst() { path.addLine(to: point) }
        path.closeSubpath()
        return path
    }
}

/// Gerader Strich, der seine Fläche füllt.
struct MarkerBand: Shape {
    var seed: CGFloat = 1

    func path(in rect: CGRect) -> Path {
        MarkerPath.line(from: rect.minX, to: rect.maxX, midY: rect.midY, width: rect.height, seed: seed)
    }
}

/// Eine oder mehrere markierte Zeilen, dann die Kehre zum Datum.
struct MarkerTurn: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let turn: MarkerPath.Turn
    /// Wird der Strich gezogen (0,9 Sekunden) oder steht er sofort da?
    var isAnimated = true
    @State private var progress: CGFloat = 0

    private var isDrawn: Bool { !isAnimated || reduceMotion }

    var body: some View {
        turn.path()
            .fill(Palette.marker)
            .mask {
                turn.centerLine
                    .trim(from: 0, to: isDrawn ? 1 : progress)
                    .stroke(style: StrokeStyle(lineWidth: max(turn.width1, turn.width2) + 6))
            }
            .onAppear {
                guard !isDrawn else { return }
                withAnimation(.easeInOut(duration: 0.9)) { progress = 1 }
            }
            .accessibilityHidden(true)
    }
}

/// Datum einer Frist mit Marker. Ist es noch offen, steht „geschätzt“ gleich daneben, bei sehr großer Schrift darunter.
struct MarkedDate: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String
    let isOpen: Bool
    let font: Font
    var extra: CGFloat = 5
    var seed: CGFloat = 1

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: extra + 6) {
                date.marked(extra: extra, seed: seed)
                if isOpen { EstimatedWord().foregroundStyle(Palette.ink) }
            }
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                date
                if isOpen { EstimatedWord() }
            }
            .marked(extra: extra, seed: seed)
        }
    }

    private var date: some View {
        Text(text).font(font).lineLimit(1).minimumScaleFactor(0.5)
    }
}

/// „geschätzt“, immer direkt am Datum.
struct EstimatedWord: View {
    var body: some View {
        Text(T("list.estimated")).font(.post(size: 17)).lineLimit(1).fixedSize()
    }
}

extension View {
    /// Spätere Frist: nur ein schmaler Strich unter dem Datum. Voll markiert ist immer allein die nächste.
    func underMarked(seed: CGFloat = 1) -> some View {
        foregroundStyle(Palette.ink)
            .background(alignment: .bottom) {
                MarkerBand(seed: seed)
                    .fill(Palette.marker)
                    .frame(height: 5)
                    .padding(.trailing, -4)
                    .offset(y: 3)
            }
    }

    /// Hinterlegt eine Textzeile mit dem Marker. `lead`: wie weit er links vor dem Text beginnt (bis an den Rand des iPhones).
    func marked(lead: CGFloat = Post.margin + 8, tail: CGFloat = 16, extra: CGFloat = 2, seed: CGFloat = 1) -> some View {
        foregroundStyle(Palette.markerInk)
            .background {
                MarkerBand(seed: seed)
                    .fill(Palette.marker)
                    .padding(.leading, -lead)
                    .padding(.trailing, -tail)
                    .padding(.vertical, -extra)
            }
    }
}
