import SwiftUI

/// Plätze der engsten Verbindungen auf der Scheibe, ohne Oberfläche und darum prüfbar: innen die eigenen Geburtspunkte, außen die der
/// anderen Person, dazwischen je eine Linie mit Nummer.
struct LinkLayout {
    struct Line {
        let mine: CGPoint
        let theirs: CGPoint
        /// Platz der Nummer auf der Linie.
        let mark: CGPoint
    }

    let center: CGPoint
    let radius: CGFloat
    let inner: CGFloat
    let outer: CGFloat
    let lines: [Line]
    static let markRadius: CGFloat = 11

    init(links: [Aspect], mine: NatalChart, theirs: NatalChart, center: CGPoint, radius: CGFloat) {
        self.center = center
        self.radius = radius
        inner = radius * 0.52
        outer = radius * 0.84
        let ascendant = mine.ascendant ?? 0
        var ends: [(CGPoint, CGPoint)] = []
        for link in links {
            guard let a = mine.reliable[link.a]?.longitude, let b = theirs.reliable[link.b]?.longitude else { continue }
            ends.append((WheelLayout.point(a, ascendant: ascendant, radius: radius * 0.52, center: center),
                         WheelLayout.point(b, ascendant: ascendant, radius: radius * 0.84, center: center)))
        }
        let points: [CGPoint] = ends.flatMap { [$0.0, $0.1] }
        var marks: [CGPoint] = []
        for end in ends { marks.append(Self.place(end.0, end.1, points: points, marks: marks)) }
        lines = zip(ends, marks).map { Line(mine: $0.0, theirs: $0.1, mark: $1) }
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

    /// Nah der Mitte der Linie, frei von anderen Nummern und Punkten; sonst dort, wo am meisten Platz ist.
    private static func place(_ a: CGPoint, _ b: CGPoint, points: [CGPoint], marks: [CGPoint]) -> CGPoint {
        var best = a, most = -CGFloat.infinity
        for t: CGFloat in [0.5, 0.42, 0.58, 0.34, 0.66, 0.26, 0.74] {
            let p = CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
            let toMarks: CGFloat = marks.map { distance(p, $0) - 2 * markRadius - 2 }.min() ?? .infinity
            let toPoints: CGFloat = points.map { distance(p, $0) - markRadius - 7 }.min() ?? .infinity
            let room = min(toMarks, toPoints)
            if room >= 0 { return p }
            if room > most { best = p; most = room }
        }
        return best
    }

    /// Stelle auf einem Ring, die am weitesten von allen Linien liegt: dort steht, wessen Ring es ist.
    func freeSpot(ring: CGFloat, avoiding other: CGPoint? = nil) -> CGPoint {
        var best = center, most = -CGFloat.infinity
        for step in 0..<24 {
            let p = DomeLayout.point(center, ring, Double(step) * 15)
            var room: CGFloat = other.map { Self.distance(p, $0) } ?? .infinity
            for line in lines {
                for i in 0...20 {
                    let t = CGFloat(i) / 20
                    let q = CGPoint(x: line.mine.x + (line.theirs.x - line.mine.x) * t, y: line.mine.y + (line.theirs.y - line.mine.y) * t)
                    // Wörter sind breiter als hoch.
                    room = min(room, hypot((p.x - q.x) * 0.6, p.y - q.y))
                }
            }
            if room > most + 0.5 { best = p; most = room }
        }
        return best
    }
}

/// Die engsten Verbindungen zweier Menschen: Orange bist du, Weiß ist die andere Person. Die Nummern stehen auch an den Sätzen darunter.
struct LinkDisc: View {
    let links: [Aspect]
    let mine: NatalChart
    let theirs: NatalChart
    let name: String

    var body: some View {
        Canvas { context, size in draw(context, size) }
            .aspectRatio(393 / 268, contentMode: .fit)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(links.count == Synastry.shown ? T("compare.top") : T("compare.title"))
            .accessibilityAddTraits(.isImage)
    }

    private func circle(_ p: CGPoint, _ r: CGFloat) -> Path { Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)) }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let s = size.width / 393
        let layout = LinkLayout(links: links, mine: mine, theirs: theirs, center: CGPoint(x: size.width / 2, y: size.height / 2), radius: 132 * s)
        context.fill(circle(layout.center, layout.radius), with: .color(Ink.sky))
        for ring in [layout.inner, layout.outer] {
            context.stroke(circle(layout.center, ring), with: .color(Ink.skyMute.opacity(0.5)), lineWidth: 1)
        }
        for item in layout.lines {
            let path = Path { $0.move(to: item.mine); $0.addLine(to: item.theirs) }
            context.stroke(path, with: .color(Ink.onSky), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        for item in layout.lines {
            context.fill(circle(item.mine, 7 * s), with: .color(Ink.birth))
            context.fill(circle(item.theirs, 7 * s), with: .color(Ink.onSky))
        }
        let you = layout.freeSpot(ring: layout.inner)
        drawWord(T("compare.you"), at: you, color: Color(hex: 0xFF9A57), context, layout)
        drawWord(name, at: layout.freeSpot(ring: layout.outer, avoiding: you), color: Ink.onSky, context, layout)
        for (i, item) in layout.lines.enumerated() {
            context.fill(circle(item.mark, LinkLayout.markRadius), with: .color(Ink.onSky))
            context.draw(Text("\(i + 1)").font(.system(size: 14, weight: .semibold)).foregroundColor(Color(hex: 0x1B2350)), at: item.mark)
        }
    }

    private func drawWord(_ word: String, at spot: CGPoint, color: Color, _ context: GraphicsContext, _ layout: LinkLayout) {
        let text = FitText.line(word, in: context, size: 15, width: layout.radius * 0.7, color: color)
        let box = text.measure(in: CGSize(width: 400, height: 60))
        let tag = CGRect(x: spot.x - box.width / 2 - 6, y: spot.y - box.height / 2, width: box.width + 12, height: box.height)
        context.fill(Path(roundedRect: tag, cornerRadius: tag.height / 2), with: .color(Ink.sky))
        context.draw(text, at: spot)
    }
}

/// Nummer vor einem Satz, dieselbe wie in der Zeichnung.
struct NumberMark: View {
    let number: Int

    var body: some View {
        let size = min(InkFont.scaled(24), 34)
        Text("\(number)")
            .font(.system(size: size * 0.6, weight: .semibold))
            .foregroundStyle(Ink.onMidnight)
            .frame(width: size, height: size)
            .background(Ink.midnight, in: Circle())
    }
}
