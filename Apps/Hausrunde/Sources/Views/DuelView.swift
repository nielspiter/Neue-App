import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der letzte Lauf gegen die Bestzeit, als ein Satz ganz oben, darunter die eigene Runde.

/// Das Urteil über dem Bild: „36 s langsamer“ groß, darunter „als deine Bestzeit“. VoiceOver liest es mit dem Bild.
struct DuelVerdict: View {
    let duel: RouteDuel
    var isLow = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: duel.title).font(S.head(isLow ? 36 : 40)).foregroundStyle(duel.isSlower ? S.behind : S.ink)
                .hrLine(isLow ? 36 : 40, isLow ? 42 : 47)
                .lineLimit(large ? nil : 1).minimumScaleFactor(large ? 1 : 0.6)
            if !duel.detail.isEmpty {
                Text(verbatim: duel.detail).font(S.text(20, weight: .medium)).foregroundStyle(S.ink).hrLine(20, 26)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityHidden(true)
    }
}

/// Das Bild und darunter ein Satz zu den Farben. Kommt ein Lauf dazu, läuft sein Ring einmal um die Runde.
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
            if large, !duel.big.isEmpty { wordsBelow.padding(.top, 14) }
            if !caption.isEmpty {
                Text(verbatim: caption).font(S.text(isLow ? 15 : 16)).foregroundStyle(S.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, isLow ? 6 : 10)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            }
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

    private var caption: String { duel.caption(sport, isDark: scheme == .dark) }

    /// Weit zurück kommt ein Satz dazu: So viel gibt das Bild ab, damit darunter nichts rückt.
    private var pictureHeight: CGFloat { large || !duel.isFar ? height : max(160, height - 46) }

    /// Sehr große Schrift: Zahl und Zeile stehen unter dem Bild und wachsen mit.
    private var wordsBelow: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: duel.big).font(S.head(34)).foregroundStyle(S.ink)
            Text(verbatim: duel.small).font(S.text(17)).foregroundStyle(S.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Gemessen in den Größen des Bilds; bei sehr großer Schrift stehen sie darunter.
    private var measured: DuelPicture.Words? {
        guard !large, !duel.big.isEmpty else { return nil }
        let big: CGFloat = TextWidth.of(duel.big, "Jost-SemiBold", 56)
        let small: CGFloat = TextWidth.of(duel.small, "Jost-Regular", 17)
        return DuelPicture.Words(big: big, small: small, scale: min(1.3, max(0.9, CGFloat(unit) / 17)))
    }

    private var picture: some View {
        GeometryReader { geo in
            let size = geo.size, words = measured
            let showsLast = duel.showsLast, left = duel.isFar ? duel.left : nil, reversed = duel.reversed
            MadeLoader(key: key(size, words), input: { route.shape }, make: { shape in
                DuelPicture.make(shape: shape, size: size, showsLast: showsLast, left: left, reversed: reversed, words: words)
            }, content: { made in
                DuelDrawing(picture: made, duel: duel, hasWords: words != nil, grow: grow)
            })
        }
    }

    private func key(_ size: CGSize, _ words: DuelPicture.Words?) -> String {
        let text: String = words.map { "\(Int($0.big)) \(Int($0.small)) \($0.scale)" } ?? "-"
        let meters: String = duel.isFar ? duel.left.map { "\(Int($0)) \(duel.reversed)" } ?? "-" : "-"
        return "duel \(RingPlan.id(of: route)) \(Int(size.width))x\(Int(size.height)) \(duel.showsLast) \(meters) \(text)"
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
        let big = Text(verbatim: duel.big).font(.custom("Jost-SemiBold", fixedSize: picture.bigSize)).foregroundStyle(S.ink)
        let small = Text(verbatim: duel.small).font(.custom("Jost-Regular", fixedSize: picture.smallSize)).foregroundStyle(S.ink)
        if let box = picture.words {
            ctx.draw(big, at: CGPoint(x: box.midX, y: box.minY + 0.48 * picture.bigSize))
            ctx.draw(small, at: CGPoint(x: box.midX, y: box.maxY - 0.62 * picture.smallSize))
            return
        }
        // Beides auf einer Grundlinie; Josts Zeile hat ihre Mitte 0,35 der Schriftgröße darüber.
        let ground: CGFloat = picture.size.height - 10
        ctx.draw(big, at: CGPoint(x: 0, y: ground - 0.35 * picture.bigSize), anchor: .leading)
        let x: CGFloat = TextWidth.of(duel.big, "Jost-SemiBold", picture.bigSize) + 10
        ctx.draw(small, at: CGPoint(x: x, y: ground - 0.35 * picture.smallSize), anchor: .leading)
    }
}
