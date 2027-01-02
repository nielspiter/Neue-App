import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): der letzte Lauf gegen die Bestzeit, groß in der eigenen Runde, darunter beide als Balken.

/// Das Bild und darunter die zwei beschrifteten Balken, ohne Meter ein Satz zu den Farben. Kommt ein Lauf dazu, läuft sein Ring einmal um die Runde.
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
                    LapBars(meters: RouteDuel.metersText(left), share: duel.share, name: duel.withoutTime.ownLine(sport), nameAndTime: duel.ownLine(sport)).opacity(grow)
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

    /// Die Balken sind höher als der Satz, an dessen Stelle sie stehen: So viel gibt das Bild ab, damit darunter nichts rückt.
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

/// Die ganze Runde als zwei Balken, im Augenblick, als die Bestzeit im Ziel war: grün die Bestzeit, darunter in der Farbe seines Rings der letzte Lauf
/// und rot gepunktet, was ihm noch fehlte. Beide Balken sind im Maßstab der Runde; ihr Name steht in ihnen, darum braucht es keinen Satz zu den Farben.
private struct LapBars: View {
    let meters: String
    /// So viel der Runde fehlte noch, 0…1.
    let share: Double
    /// „Dein letzter Lauf“ und dasselbe mit seiner Zeit. Die Bestzeit steht schon groß im Bild, darum hier nur ihr Name.
    let name: String
    let nameAndTime: String
    @ScaledMetric(relativeTo: .subheadline) private var label: CGFloat = 16

    private static let face = "Jost-Medium"
    private var high: CGFloat { (label * 1.5).rounded() }

    var body: some View {
        // Passt der Name samt Zeit nicht in den schwarzen Balken, steht er ohne sie darin, sonst darunter.
        ViewThatFits(in: .horizontal) {
            bars(inside: nameAndTime).frame(minWidth: needed(nameAndTime), idealWidth: needed(nameAndTime), maxWidth: .infinity)
            bars(inside: name).frame(minWidth: needed(name), idealWidth: needed(name), maxWidth: .infinity)
            bars(inside: nil)
        }
    }

    private func needed(_ text: String) -> CGFloat {
        LapScale.width(for: TextWidth.of(text, Self.face, label) + 2 * LapScale.pad, share: share)
    }

    private func bars(inside own: String?) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            GeometryReader { geo in lanes(geo.size.width, own) }
                .frame(height: 2 * high + 4)
            if own == nil {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(verbatim: nameAndTime).foregroundStyle(S.ink).fixedSize()
                        Spacer(minLength: 0)
                        behind.fixedSize()
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: nameAndTime).foregroundStyle(S.ink)
                        behind
                    }
                }
            } else {
                behind.frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .font(.custom(Self.face, fixedSize: label))
    }

    private var behind: some View { Text(T("duel.behind", meters)).font(.custom("Jost-SemiBold", fixedSize: label)).foregroundStyle(S.behind) }

    private func lanes(_ width: CGFloat, _ own: String?) -> some View {
        let here: CGFloat = LapScale.here(width, share: share)
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(S.flag)
                .overlay { Rectangle().strokeBorder(S.flagEdge, lineWidth: 0.5) }
                .overlay {
                    HStack(spacing: 8) {
                        Text(T("routes.best"))
                        Spacer(minLength: 0)
                        Text(T("duel.goal"))
                    }
                    .foregroundStyle(S.onFlag).lineLimit(1).minimumScaleFactor(0.7)
                    .padding(.horizontal, LapScale.pad)
                }
                .frame(width: width, height: high)
            Rectangle().fill(S.ink)
                .overlay(alignment: .leading) {
                    if let own { Text(verbatim: own).foregroundStyle(S.onAc).lineLimit(1).minimumScaleFactor(0.9).padding(.horizontal, LapScale.pad) }
                }
                .frame(width: here, height: high)
                .offset(y: high + 4)
            Canvas { ctx, size in
                let y: CGFloat = high * 1.5 + 4
                let missing = Path { path in
                    path.move(to: CGPoint(x: here + 5, y: y))
                    path.addLine(to: CGPoint(x: max(here + 5.5, size.width - 6), y: y))
                }
                ctx.stroke(missing, with: .color(S.behind), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.5, 8]))
                let finish = Path { path in
                    path.move(to: CGPoint(x: size.width - 1.5, y: 0))
                    path.addLine(to: CGPoint(x: size.width - 1.5, y: size.height))
                }
                ctx.stroke(finish, with: .color(S.ink), style: StrokeStyle(lineWidth: 3))
            }
        }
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
