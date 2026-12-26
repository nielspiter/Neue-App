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

    /// Ein Punkt mit Namen. Gehört er zu mehreren Verbindungen, steht er nur einmal da.
    struct Spot {
        let isMine: Bool
        let body: Planet
        let point: CGPoint
    }

    let center: CGPoint
    let radius: CGFloat
    let inner: CGFloat
    let outer: CGFloat
    let lines: [Line]
    let spots: [Spot]
    static let markRadius: CGFloat = 11

    init(links: [Aspect], mine: NatalChart, theirs: NatalChart, center: CGPoint, radius: CGFloat) {
        self.center = center
        self.radius = radius
        inner = radius * 0.52
        outer = radius * 0.84
        let ascendant = mine.ascendant ?? 0
        var ends: [(CGPoint, CGPoint)] = []
        var found: [Spot] = []
        for link in links {
            guard let a = mine.reliable[link.a]?.longitude, let b = theirs.reliable[link.b]?.longitude else { continue }
            let from = WheelLayout.point(a, ascendant: ascendant, radius: radius * 0.52, center: center)
            let to = WheelLayout.point(b, ascendant: ascendant, radius: radius * 0.84, center: center)
            ends.append((from, to))
            if !found.contains(where: { $0.isMine && $0.body == link.a }) { found.append(Spot(isMine: true, body: link.a, point: from)) }
            if !found.contains(where: { !$0.isMine && $0.body == link.b }) { found.append(Spot(isMine: false, body: link.b, point: to)) }
        }
        spots = found
        let points: [CGPoint] = ends.flatMap { [$0.0, $0.1] }
        var marks: [CGPoint] = []
        for (i, end) in ends.enumerated() {
            var others = ends
            others.remove(at: i)
            marks.append(Self.place(end.0, end.1, points: points, marks: marks, others: others))
        }
        lines = zip(ends, marks).map { Line(mine: $0.0, theirs: $0.1, mark: $1) }
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

    /// Nah der Mitte der Linie, frei von anderen Nummern, Punkten und Linien; sonst dort, wo am meisten Platz ist.
    private static func place(_ a: CGPoint, _ b: CGPoint, points: [CGPoint], marks: [CGPoint], others: [(CGPoint, CGPoint)]) -> CGPoint {
        var best = a, most = -CGFloat.infinity
        for t: CGFloat in [0.5, 0.46, 0.54, 0.42, 0.58, 0.38, 0.62, 0.34, 0.66, 0.3, 0.7, 0.26, 0.74, 0.22, 0.78] {
            let p = CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
            let toMarks: CGFloat = marks.map { distance(p, $0) - 2 * markRadius - 2 }.min() ?? .infinity
            let toPoints: CGFloat = points.map { distance(p, $0) - markRadius - 9 }.min() ?? .infinity
            let toLines: CGFloat = others.map { WheelNames.distance(p, $0.0, $0.1) - markRadius - 3 }.min() ?? .infinity
            let room = min(toMarks, toPoints, toLines)
            if room >= 0 { return p }
            if room > most { best = p; most = room }
        }
        return best
    }

    private static func distance(_ p: CGPoint, _ rect: CGRect) -> CGFloat {
        let near = WheelNames.nearest(p, in: rect)
        return distance(p, near)
    }

    /// Wie viel Luft eine Schriftfläche zu Rand, Punkten, Nummern, Linien und anderen Namen hat; ab 0 ist sie frei.
    func room(_ rect: CGRect, of spot: Spot, besides taken: [CGRect]) -> CGFloat {
        let dx = max(abs(rect.minX - center.x), abs(rect.maxX - center.x))
        let dy = max(abs(rect.minY - center.y), abs(rect.maxY - center.y))
        var room: CGFloat = radius - 3 - hypot(dx, dy)
        for other in spots where other.point != spot.point { room = min(room, Self.distance(other.point, rect) - 9) }
        for line in lines {
            room = min(room, Self.distance(line.mark, rect) - Self.markRadius - 3)
            for i in 0...40 {
                let t = CGFloat(i) / 40
                let q = CGPoint(x: line.mine.x + (line.theirs.x - line.mine.x) * t, y: line.mine.y + (line.theirs.y - line.mine.y) * t)
                room = min(room, Self.distance(q, rect) - 3)
            }
        }
        for other in taken {
            let across = max(other.minX - rect.maxX, rect.minX - other.maxX)
            let along = max(other.minY - rect.maxY, rect.minY - other.maxY)
            room = min(room, max(across, along) - 3)
        }
        return room
    }

    /// Je Punkt der Platz für seinen Namen, direkt daneben: die eigenen eher nach innen, die der anderen Person eher nach außen.
    func names(_ boxes: [CGSize]) -> [CGRect] {
        var out: [CGRect] = []
        for (spot, box) in zip(spots, boxes) {
            let outward = atan2(Double(spot.point.y - center.y), Double(spot.point.x - center.x))
            let base = spot.isMine ? outward + Double.pi : outward
            var best = CGRect.zero
            var most = -CGFloat.infinity
            for step in 0..<24 {
                let side: Double = step % 2 == 0 ? -1 : 1
                let angle = base + side * Double((step + 1) / 2) * Double.pi / 12
                let rect = Self.beside(spot.point, box: box, angle: angle)
                let free = room(rect, of: spot, besides: out)
                if free > most {
                    best = rect
                    most = free
                }
                if free >= 0 { break }
            }
            out.append(best)
        }
        return out
    }

    /// Schriftfläche in dieser Richtung, 10 pt vom Punkt entfernt.
    private static func beside(_ p: CGPoint, box: CGSize, angle: Double) -> CGRect {
        let dx = CGFloat(cos(angle)), dy = CGFloat(sin(angle))
        let toSide: CGFloat = box.width / 2 / max(abs(dx), 0.001)
        let toTop: CGFloat = box.height / 2 / max(abs(dy), 0.001)
        let far = min(toSide, toTop) + 10
        return CGRect(x: p.x + dx * far - box.width / 2, y: p.y + dy * far - box.height / 2, width: box.width, height: box.height)
    }

    /// Stelle auf einem Ring, die am weitesten von allen Linien und Namen liegt: dort steht, wessen Ring es ist.
    func freeSpot(ring: CGFloat, avoiding taken: [CGRect]) -> CGPoint {
        var best = center, most = -CGFloat.infinity
        for step in 0..<24 {
            let p = DomeLayout.point(center, ring, Double(step) * 15)
            var room = CGFloat.infinity
            for rect in taken { room = min(room, Self.distance(p, rect)) }
            for line in lines {
                for i in 0...20 {
                    let t = CGFloat(i) / 20
                    let q = CGPoint(x: line.mine.x + (line.theirs.x - line.mine.x) * t, y: line.mine.y + (line.theirs.y - line.mine.y) * t)
                    // Wörter sind breiter als hoch.
                    room = min(room, hypot((p.x - q.x) * 0.6, p.y - q.y))
                }
            }
            if room > most + 0.5 {
                best = p
                most = room
            }
        }
        return best
    }

    /// Welche Verbindung an dieser Stelle gemeint ist.
    func line(at location: CGPoint) -> Int? {
        var best: Int?
        var least: CGFloat = 28
        for (i, line) in lines.enumerated() {
            let away = min(WheelNames.distance(location, line.mine, line.theirs), Self.distance(location, line.mark) - Self.markRadius)
            if away < least {
                least = away
                best = i
            }
        }
        return best
    }
}

/// Die engsten Verbindungen zweier Menschen: Orange bist du, Weiß ist die andere Person. Kräftig ist nur die gewählte Verbindung, an jedem
/// Punkt steht sein Name. Die Nummern stehen auch an den Sätzen darunter.
struct LinkDisc: View {
    let links: [Aspect]
    let mine: NatalChart
    let theirs: NatalChart
    let name: String
    @Binding var selected: Int

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in draw(context, size) }
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in
                    if let line = makeLayout(geo.size).line(at: tap.location) { selected = line }
                })
        }
        .aspectRatio(393 / 268, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(links.count == Synastry.shown ? T("compare.top") : T("compare.title"))
        .accessibilityAddTraits(.isImage)
    }

    private func makeLayout(_ size: CGSize) -> LinkLayout {
        LinkLayout(links: links, mine: mine, theirs: theirs, center: CGPoint(x: size.width / 2, y: size.height / 2), radius: 132 * size.width / 393)
    }

    private func circle(_ p: CGPoint, _ r: CGFloat) -> Path { Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)) }

    private func isOn(_ spot: LinkLayout.Spot) -> Bool {
        guard links.indices.contains(selected) else { return false }
        return spot.body == (spot.isMine ? links[selected].a : links[selected].b)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let s = size.width / 393
        let layout = makeLayout(size)
        context.fill(circle(layout.center, layout.radius), with: .color(Ink.sky))
        for ring in [layout.inner, layout.outer] {
            context.stroke(circle(layout.center, ring), with: .color(Ink.skyMute.opacity(0.3)), lineWidth: 1)
        }
        // Unter den Namen setzen die Ringe aus.
        let words = nameWords(context, layout)
        let names = layout.names(words.map { $0.measure(in: CGSize(width: 400, height: 60)) })
        for rect in names {
            let tag = rect.insetBy(dx: -3, dy: 0)
            context.fill(Path(roundedRect: tag, cornerRadius: tag.height / 2), with: .color(Ink.sky))
        }
        // Die gewählte Verbindung zuletzt, sie liegt oben.
        let order = layout.lines.indices.filter { $0 != selected } + layout.lines.indices.filter { $0 == selected }
        for i in order { drawLine(layout.lines[i], isOn: i == selected, context) }
        for spot in layout.spots where !isOn(spot) { drawDot(spot, isOn: false, context, s) }
        for spot in layout.spots where isOn(spot) { drawDot(spot, isOn: true, context, s) }
        for i in order { drawMark(layout.lines[i].mark, number: i + 1, isOn: i == selected, context) }
        for (word, rect) in zip(words, names) { context.draw(word, at: CGPoint(x: rect.midX, y: rect.midY)) }
        drawOwners(context, layout, names: names)
    }

    private func drawLine(_ line: LinkLayout.Line, isOn: Bool, _ context: GraphicsContext) {
        var path = Path()
        path.move(to: line.mine)
        path.addLine(to: line.theirs)
        let color = isOn ? Ink.onSky : Ink.skyMute.opacity(0.45)
        context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: isOn ? 3 : 1.2, lineCap: .round))
    }

    private func drawDot(_ spot: LinkLayout.Spot, isOn: Bool, _ context: GraphicsContext, _ s: CGFloat) {
        let size: CGFloat = (isOn ? 7 : 5) * s
        // Dunkel hinterlegt, sonst schiene die Linie durch den leisen Punkt.
        context.fill(circle(spot.point, size), with: .color(Ink.sky))
        let color = spot.isMine ? Ink.birth : Ink.onSky
        context.fill(circle(spot.point, size), with: .color(color.opacity(isOn ? 1 : 0.6)))
    }

    private func drawMark(_ p: CGPoint, number: Int, isOn: Bool, _ context: GraphicsContext) {
        let disc = circle(p, LinkLayout.markRadius)
        context.fill(disc, with: .color(isOn ? Ink.onSky : Ink.sky))
        if !isOn { context.stroke(disc, with: .color(Ink.skyMute.opacity(0.7)), lineWidth: 1.2) }
        let color = isOn ? Color(hex: 0x1B2350) : Ink.skyMute
        context.draw(Text("\(number)").font(.system(size: 14, weight: .semibold)).foregroundColor(color), at: p)
    }

    /// Namen an den Punkten.
    private func nameWords(_ context: GraphicsContext, _ layout: LinkLayout) -> [GraphicsContext.ResolvedText] {
        var words: [GraphicsContext.ResolvedText] = []
        for spot in layout.spots {
            let strong = isOn(spot)
            let color: Color = spot.isMine ? Self.you : (strong ? Ink.onSky : Ink.skyMute)
            words.append(FitText.line(TransitText.body(spot.body), in: context, size: 14, weight: strong ? .semibold : .regular,
                                      width: layout.radius * 0.6, color: color))
        }
        return words
    }

    /// Auf den Ringen „du“ und der Name der anderen Person.
    private func drawOwners(_ context: GraphicsContext, _ layout: LinkLayout, names: [CGRect]) {
        let mark = layout.freeSpot(ring: layout.inner, avoiding: names)
        let box = drawWord(T("compare.you"), at: mark, color: Self.you, context, layout)
        _ = drawWord(name, at: layout.freeSpot(ring: layout.outer, avoiding: names + [box]), color: Ink.onSky, context, layout)
    }

    /// Orange als Schrift auf dem dunklen Himmel, etwas heller.
    private static let you = Color(hex: 0xFF9A57)

    private func drawWord(_ word: String, at spot: CGPoint, color: Color, _ context: GraphicsContext, _ layout: LinkLayout) -> CGRect {
        let text = FitText.line(word, in: context, size: 15, width: layout.radius * 0.7, color: color)
        let box = text.measure(in: CGSize(width: 400, height: 60))
        let tag = CGRect(x: spot.x - box.width / 2 - 6, y: spot.y - box.height / 2, width: box.width + 12, height: box.height)
        context.fill(Path(roundedRect: tag, cornerRadius: tag.height / 2), with: .color(Ink.sky))
        context.draw(text, at: spot)
        return tag
    }
}

/// Nummer vor einem Satz, dieselbe wie in der Zeichnung; gefüllt ist die gewählte.
struct NumberMark: View {
    let number: Int
    var isOn = true

    var body: some View {
        let size = min(InkFont.scaled(24), 34)
        Text("\(number)")
            .font(.system(size: size * 0.6, weight: .semibold))
            .foregroundStyle(isOn ? Ink.onMidnight : Ink.midnight)
            .frame(width: size, height: size)
            .background(isOn ? Ink.midnight : Ink.card, in: Circle())
    }
}
