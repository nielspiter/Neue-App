import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der letzte Lauf gegen die Bestzeit, groß in der eigenen Runde, mit der Lupe am Ziel.

/// Das Bild und darunter, was seine Farben heißen. Kommt ein Lauf dazu, läuft sein Ring einmal um die Runde.
struct RouteDuelView: View {
    let route: HomeRoute
    let runs: [Activity]
    let best: Activity?
    let duel: RouteDuel
    let sport: Sport
    let height: CGFloat
    var isLow = false
    @State private var grow = 1.0
    /// Die Meter stehen nicht im Bild, dann nennt sie der Satz.
    @State private var tellsMeters = false
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var unit = 17.0

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            picture.frame(height: height)
            if large { wordsBelow.padding(.top, 14) }
            Text(duel.caption(sport, isDark: scheme == .dark, tellsMeters: tellsMeters))
                .font(S.text(isLow ? 15 : 16)).foregroundStyle(S.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, isLow ? 4 : 12)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(duel.spoken(sport, isDark: scheme == .dark))
        .onChange(of: runs.count) { old, new in
            guard new > old, !still else { return }
            grow = 0
            Task {
                // Erst wenn die Auswertung nach dem Speichern weg ist.
                try? await Task.sleep(for: .seconds(0.5))
                withAnimation(.easeInOut(duration: RingDrawing.lap)) { grow = 1 }
            }
        }
    }

    /// Sehr große Schrift: Zahl und Zeile stehen unter dem Bild und wachsen mit.
    private var wordsBelow: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !duel.big.isEmpty {
                Text(verbatim: duel.big).font(S.head(34)).foregroundStyle(duel.isSlower ? S.behind : S.ink)
            }
            Text(verbatim: duel.small).font(S.text(17)).foregroundStyle(S.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Gemessen in den Größen des Bilds; bei sehr großer Schrift stehen sie darunter.
    private var measured: DuelPicture.Words? {
        guard !large else { return nil }
        let big: CGFloat = duel.big.isEmpty ? 0 : TextWidth.of(duel.big, "Jost-SemiBold", 56)
        let small: CGFloat = TextWidth.of(duel.small, "Jost-Regular", 17)
        return DuelPicture.Words(big: big, small: small, scale: min(1.3, max(0.9, CGFloat(unit) / 17)))
    }

    private var picture: some View {
        GeometryReader { geo in
            let size = geo.size, words = measured, goal = TextWidth.of(T("duel.goal"), "Jost-Regular", 15)
            let showsLast = duel.showsLast, left = duel.left, reversed = duel.reversed
            MadeLoader(key: key(size, words) + " \(Int(goal))", input: { route.shape }, make: { shape in
                DuelPicture.make(shape: shape, size: size, showsLast: showsLast, left: left, reversed: reversed, words: words, goalWidth: goal)
            }, content: { made in
                DuelDrawing(picture: made, duel: duel, hasWords: words != nil, grow: grow)
                    .onAppear { tellsMeters = left != nil && made.lens == nil }
                    .onChange(of: made) { _, new in tellsMeters = left != nil && new.lens == nil }
            })
        }
    }

    private func key(_ size: CGSize, _ words: DuelPicture.Words?) -> String {
        let text: String = words.map { "\(Int($0.big)) \(Int($0.small)) \($0.scale)" } ?? "-"
        let meters: String = duel.left.map { "\(Int($0)) \(duel.reversed)" } ?? "-"
        return "duel \(RingPlan.id(of: route)) \(Int(size.width))x\(Int(size.height)) \(duel.showsLast) \(meters) \(text)"
    }
}

private struct DuelDrawing: View, Animatable {
    let picture: DuelPicture
    let duel: RouteDuel
    let hasWords: Bool
    /// 0…1: Wie weit der letzte Lauf schon herum ist. Zahl und Lupe kommen danach.
    var grow = 1.0

    var animatableData: Double {
        get { grow }
        set { grow = newValue }
    }

    var body: some View {
        Canvas { ctx, _ in
            rings(ctx)
            guard grow >= 1 else { return }
            if let lens = picture.lens { draw(lens, ctx) }
            if hasWords { write(ctx) }
        }
        .accessibilityHidden(true)
    }

    private func line(_ points: [CGPoint], closes: Bool = false) -> Path {
        var path = Path()
        path.addLines(points)
        if closes { path.closeSubpath() }
        return path
    }

    private func grown(_ path: Path, _ isNew: Bool) -> Path {
        isNew && grow < 1 ? path.trimmedPath(from: 0, to: max(0.001, grow)) : path
    }

    private func rings(_ ctx: GraphicsContext) {
        guard picture.best.count > 1 else { return }
        if picture.last.count > 1 {
            let isWhole = picture.rest.isEmpty
            if !isWhole, grow >= 1 {
                ctx.stroke(line(picture.rest), with: .color(S.behind), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round, dash: [0.5, 8]))
            }
            let own = grown(line(picture.last, closes: isWhole), true)
            ctx.stroke(own, with: .color(S.ink), style: StrokeStyle(lineWidth: 5, lineCap: isWhole ? .round : .butt, lineJoin: .round))
        }
        let green = line(picture.best, closes: true)
        if duel.state == .open {
            ctx.stroke(green, with: .color(S.dash), style: RingDrawing.round(5))
            return
        }
        let shown = grown(green, duel.state == .best)
        ctx.stroke(shown, with: .color(S.flagEdge), style: RingDrawing.round(8))
        ctx.stroke(shown, with: .color(S.flag), style: RingDrawing.round(7))
        if !picture.rest.isEmpty, grow >= 1, let tip = picture.last.last { ctx.dot(tip, radius: 7, color: S.ink) }
    }

    private func draw(_ lens: DuelPicture.Lens, _ ctx: GraphicsContext) {
        let c = lens.center, r = lens.radius
        func circle(_ radius: CGFloat) -> Path { Path(ellipseIn: CGRect(x: c.x - radius, y: c.y - radius, width: 2 * radius, height: 2 * radius)) }
        ctx.fill(circle(r + 2), with: .color(S.bg))
        if let foot = lens.foot {
            let far: CGFloat = max(hypot(foot.x - c.x, foot.y - c.y), 1)
            let edge = CGPoint(x: c.x + (foot.x - c.x) / far * r, y: c.y + (foot.y - c.y) / far * r)
            ctx.stroke(line([edge, foot]), with: .color(S.ink), style: RingDrawing.round(2))
            ctx.dot(foot, radius: 4.5, color: S.ink, rim: 1.5)
        }
        var inner = ctx
        inner.clip(to: circle(r))
        let flat = StrokeStyle(lineWidth: 11, lineCap: .butt, lineJoin: .round)
        for part in lens.beyond { inner.stroke(line(part), with: .color(S.track), style: flat) }
        inner.stroke(line(lens.green), with: .color(S.flagEdge), style: StrokeStyle(lineWidth: 12, lineCap: .butt, lineJoin: .round))
        inner.stroke(line(lens.green), with: .color(S.flag), style: flat)
        inner.stroke(line(lens.ink), with: .color(S.ink), style: flat)
        inner.stroke(line(lens.missing), with: .color(S.behind), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round, dash: [0.5, 8]))
        goal(lens, inner)
        ctx.stroke(circle(r), with: .color(S.ink), lineWidth: 2)
    }

    /// Ziellinie, der Punkt des letzten Laufs und die beiden Wörter; ein langes Wort wird kleiner, nie abgeschnitten.
    private func goal(_ lens: DuelPicture.Lens, _ ctx: GraphicsContext) {
        let r = lens.radius, c = lens.center, p = lens.goal
        let bar = line([CGPoint(x: p.x - 27, y: p.y), CGPoint(x: p.x + 27, y: p.y)])
        ctx.stroke(bar, with: .color(S.bg), style: StrokeStyle(lineWidth: 9, lineCap: .butt))
        ctx.stroke(bar, with: .color(S.ink), style: RingDrawing.round(3.5))
        ctx.dot(lens.dot, radius: 10, color: S.ink)
        let word = T("duel.goal")
        let up: CGFloat = p.y - c.y
        let half: CGFloat = (r * r - up * up).squareRoot()
        let before: CGFloat = p.x - 33 - (c.x - half) - 4
        let size = Self.fitting(word, "Jost-Regular", 15, room: before)
        ctx.draw(Text(verbatim: word).font(.custom("Jost-Regular", fixedSize: size)).foregroundStyle(S.ink), at: CGPoint(x: p.x - 33, y: p.y), anchor: .trailing)
        guard let left = duel.left else { return }
        let meters = RouteDuel.metersText(left)
        let x: CGFloat = p.x + 24
        let wide = Self.fitting(meters, "Jost-SemiBold", 17, room: c.x + 0.97 * r - x - 5)
        // Die Mitte zwischen Ziel und Punkt.
        ctx.draw(Text(verbatim: meters).font(.custom("Jost-SemiBold", fixedSize: wide)).foregroundStyle(S.behind),
                 at: CGPoint(x: x, y: (p.y + lens.dot.y) / 2 - 2), anchor: .leading)
    }

    private static func fitting(_ text: String, _ font: String, _ size: CGFloat, room: CGFloat) -> CGFloat {
        let wide: CGFloat = TextWidth.of(text, font, size) * 1.06
        return wide > room ? size * max(room, 10) / wide : size
    }

    private func write(_ ctx: GraphicsContext) {
        let big = Text(verbatim: duel.big).font(.custom("Jost-SemiBold", fixedSize: picture.bigSize)).foregroundStyle(duel.isSlower ? S.behind : S.ink)
        let small = Text(verbatim: duel.small).font(.custom("Jost-Regular", fixedSize: picture.smallSize)).foregroundStyle(S.ink)
        if let box = picture.words {
            if !duel.big.isEmpty { ctx.draw(big, at: CGPoint(x: box.midX, y: box.minY + 0.48 * picture.bigSize)) }
            ctx.draw(small, at: CGPoint(x: box.midX, y: box.maxY - 0.62 * picture.smallSize))
            return
        }
        // Beides auf einer Grundlinie; Josts Zeile hat ihre Mitte 0,35 der Schriftgröße darüber.
        let ground: CGFloat = picture.size.height - 10
        var x: CGFloat = 0
        if !duel.big.isEmpty {
            ctx.draw(big, at: CGPoint(x: 0, y: ground - 0.35 * picture.bigSize), anchor: .leading)
            x = TextWidth.of(duel.big, "Jost-SemiBold", picture.bigSize) + 10
        }
        ctx.draw(small, at: CGPoint(x: x, y: ground - 0.35 * picture.smallSize), anchor: .leading)
    }
}
