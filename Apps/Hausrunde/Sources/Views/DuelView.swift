import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der letzte Lauf gegen die Bestzeit, groß in der eigenen Runde, darunter die Zielgerade.

/// Das Bild und darunter die beschriftete Zielgerade, ohne Meter ein Satz zu den Farben. Kommt ein Lauf dazu, läuft sein Ring einmal um die Runde.
struct RouteDuelView: View {
    let route: HomeRoute
    let runs: [Activity]
    let best: Activity?
    let duel: RouteDuel
    let sport: Sport
    let height: CGFloat
    var isLow = false
    @State private var grow = 1.0
    @Environment(\.accessibilityReduceMotion) private var still
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var unit = 17.0

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            picture.frame(height: pictureHeight)
            if large { wordsBelow.padding(.top, 14) }
            Group {
                if let left = duel.left {
                    FinishStretch(meters: RouteDuel.metersText(left), name: duel.withoutTime.ownLine(sport), nameAndTime: duel.ownLine(sport)).opacity(grow)
                } else {
                    Text(duel.caption(sport, isDark: scheme == .dark)).font(S.text(isLow ? 15 : 16)).foregroundStyle(S.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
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

    /// Die Zielgerade ist höher als der Satz, an dessen Stelle sie steht: So viel gibt das Bild ab, damit darunter nichts rückt.
    private var pictureHeight: CGFloat { large || duel.left == nil ? height : max(160, height - 60) }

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
            let size = geo.size, words = measured
            let showsLast = duel.showsLast, left = duel.left, reversed = duel.reversed
            MadeLoader(key: key(size, words), input: { route.shape }, make: { shape in
                DuelPicture.make(shape: shape, size: size, showsLast: showsLast, left: left, reversed: reversed, words: words)
            }, content: { made in
                DuelDrawing(picture: made, duel: duel, hasWords: words != nil, grow: grow)
            })
        }
    }

    private func key(_ size: CGSize, _ words: DuelPicture.Words?) -> String {
        let text: String = words.map { "\(Int($0.big)) \(Int($0.small)) \($0.scale)" } ?? "-"
        let meters: String = duel.left.map { "\(Int($0)) \(duel.reversed)" } ?? "-"
        return "duel \(RingPlan.id(of: route)) \(Int(size.width))x\(Int(size.height)) \(duel.showsLast) \(meters) \(text)"
    }
}

/// Die Zielgerade im Augenblick, als die Bestzeit im Ziel war: oben die Bestzeit an der Ziellinie, darunter der letzte Lauf und was ihm noch fehlte.
/// Jede Linie trägt ihren Namen, darum braucht es keinen Satz zu den Farben. Das fehlende Stück ist immer gleich lang gezeichnet, die Zahl steht darunter.
private struct FinishStretch: View {
    let meters: String
    /// „Dein letzter Lauf“ und dasselbe mit seiner Zeit. Die Bestzeit steht schon groß im Bild, darum hier nur ihr Name.
    let name: String
    let nameAndTime: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("routes.best"))
                Spacer(minLength: 0)
                Text(T("duel.goal"))
            }
            lanes.frame(height: 32)
            ViewThatFits(in: .horizontal) {
                row(nameAndTime)
                // Lange Sprache und über eine Stunde: lieber ohne die Zeit als eine Zeile mehr.
                row(name)
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: nameAndTime)
                    behind
                }
            }
        }
        .font(S.text(16)).foregroundStyle(S.ink)
    }

    private func row(_ own: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: own)
            Spacer(minLength: 0)
            behind
        }
    }

    private var behind: some View { Text(T("duel.behind", meters)).font(S.text(16, weight: .bold)).foregroundStyle(S.behind) }

    private var lanes: some View {
        Canvas { ctx, size in
            let goal: CGFloat = size.width - 2, top: CGFloat = 8, low: CGFloat = 24
            let here: CGFloat = goal - 0.34 * size.width
            func lane(_ from: CGFloat, _ to: CGFloat, _ y: CGFloat) -> Path {
                Path { path in
                    path.move(to: CGPoint(x: from, y: y))
                    path.addLine(to: CGPoint(x: to, y: y))
                }
            }
            ctx.stroke(lane(0, goal, top), with: .color(S.flagEdge), style: StrokeStyle(lineWidth: 10))
            ctx.stroke(lane(0, goal, top), with: .color(S.flag), style: StrokeStyle(lineWidth: 9))
            ctx.stroke(lane(0, here, low), with: .color(S.ink), style: StrokeStyle(lineWidth: 7))
            ctx.stroke(lane(here + 16, goal - 6, low), with: .color(S.behind), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.5, 8]))
            ctx.dot(CGPoint(x: here, y: low), radius: 8, color: S.ink)
            let finish = Path { path in
                path.move(to: CGPoint(x: goal, y: 1.5))
                path.addLine(to: CGPoint(x: goal, y: size.height - 1))
            }
            ctx.stroke(finish, with: .color(S.ink), style: RingDrawing.round(3.5))
        }
        // Links laufen die Linien aus: Davor liegt der Rest der Runde.
        .mask(LinearGradient(stops: [Gradient.Stop(color: .clear, location: 0), Gradient.Stop(color: .black, location: 0.12)],
                             startPoint: .leading, endPoint: .trailing))
        .accessibilityHidden(true)
    }
}

private struct DuelDrawing: View, Animatable {
    let picture: DuelPicture
    let duel: RouteDuel
    let hasWords: Bool
    /// 0…1: Wie weit der letzte Lauf schon herum ist. Die Zahl kommt danach.
    var grow = 1.0

    var animatableData: Double {
        get { grow }
        set { grow = newValue }
    }

    var body: some View {
        Canvas { ctx, _ in
            rings(ctx)
            guard grow >= 1 else { return }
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
