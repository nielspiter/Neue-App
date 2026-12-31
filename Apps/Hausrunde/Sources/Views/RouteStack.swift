import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): die Läufe einer Runde als Stapel, unten die Bestzeit.

extension StackRun {
    /// Die Läufe für den Stapel. `runs`: neueste zuerst. Leer, wenn es keine zwei ganzen Runden gibt: Dann bleibt die bisherige Zeichnung.
    @MainActor static func of(_ route: HomeRoute, runs: [Activity], best: Activity?, look: StackLook) -> [StackRun] {
        guard let best else { return [] }
        let last: UUID? = runs.first?.id
        let whole: [StackRun] = runs.filter { Library.fit($0, on: route) == .whole }
            .map { StackRun(id: $0.id, time: $0.moving, isBest: $0.id == best.id, isLast: $0.id == last) }
        let out = picked(whole, most: look.most)
        return out.count > 1 ? out : []
    }
}

/// Fertig gerechnete Bilder dieser Seite, damit sie nicht bei jedem Zeichnen neu entstehen.
@MainActor private enum MadeStore {
    private static var kept: [String: Any] = [:]
    private static var order: [String] = []

    static func find<Made>(_ key: String) -> Made? { kept[key] as? Made }

    static func keep(_ made: Any, for key: String) {
        if kept[key] == nil { order.append(key) }
        kept[key] = made
        while order.count > 40 { kept[order.removeFirst()] = nil }
    }
}

/// Rechnet ein Bild einmal, abseits des Hauptfadens, und zeigt so lange das vorige.
private struct MadeLoader<Input: Sendable, Made: Sendable, Content: View>: View {
    let key: String
    let input: @MainActor () -> Input
    let make: @Sendable (Input) -> Made
    @ViewBuilder let content: (Made) -> Content
    @State private var made: Made?

    var body: some View {
        let known: Made? = MadeStore.find(key)
        ZStack {
            Color.clear
            if let shown = known ?? made { content(shown) }
        }
        .task(id: key) { await load() }
    }

    @MainActor private func load() async {
        if let known: Made = MadeStore.find(key) {
            made = known
            return
        }
        let raw = self.input(), work = self.make
        let fresh: Made
        if DemoData.requested {
            // Bildschirmfotos warten nicht auf ein zweites Bild.
            fresh = work(raw)
        } else {
            fresh = await Task.detached(priority: .userInitiated) { work(raw) }.value
        }
        MadeStore.keep(fresh, for: key)
        if !Task.isCancelled { made = fresh }
    }
}

/// Ein Wort rechts neben dem Stapel, mit einem Strich zu seinem Ring (`run`); ohne Ring (Abkürzung, Umweg) steht es für sich.
struct StackWord: Equatable {
    var title: String
    var value: String
    var isSlower = false
    var run: UUID?

    /// Von oben nach unten. `rings`: von der Bestzeit nach oben.
    @MainActor static func words(rings: [StackRun], runs: [Activity], best: Activity?, on route: HomeRoute) -> [StackWord] {
        let last: Activity? = runs.first
        var own: [StackWord] = [], alone: [StackWord] = []
        for word in RingWord.words(best: best, last: last, on: route) {
            let id: UUID? = word.isBest ? best?.id : last?.id
            let made = StackWord(title: word.title, value: word.value, isSlower: word.isSlower, run: rings.contains { $0.id == id } ? id : nil)
            if made.run == nil { alone.append(made) } else { own.append(made) }
        }
        // Der langsamste Lauf im Bild: Von ihm aus zeigt der Stapel, was die Höhe heißt.
        if rings.count > 2, let top = rings.last, !top.isLast, !top.isBest, let best, let run = runs.first(where: { $0.id == top.id }) {
            let gap = RouteMath.shownGap(run.moving, best.moving)
            alone.insert(StackWord(title: run.start.formatted(.appDate.day().month(.abbreviated)), value: Units.gap(gap), run: run.id), at: 0)
        }
        return alone + own.reversed()
    }
}

/// Zeichnet den Stapel: jeder Ring mit einem Rand in Grundfarbe, damit er klar vor dem unter ihm liegt.
private struct StackDrawing: View, Animatable {
    let stack: RingStack
    var words: [StackWord] = []
    var wordsAt: CGFloat = 0
    var titleSize: CGFloat = 14
    var valueSizes: [CGFloat] = []
    /// 0…1: Wie weit der letzte Lauf schon herum ist.
    var grow = 1.0

    var animatableData: Double {
        get { grow }
        set { grow = newValue }
    }

    var body: some View {
        Canvas { ctx, size in
            for ring in stack.rings { draw(ring, ctx) }
            write(ctx, height: size.height)
        }
        .accessibilityHidden(true)
    }

    private func path(_ ring: RingStack.Ring) -> Path {
        var path = Path()
        path.addLines(ring.points)
        if ring.isClosed { path.closeSubpath() }
        return ring.isLast && grow < 1 ? path.trimmedPath(from: 0, to: max(0.001, grow)) : path
    }

    private func draw(_ ring: RingStack.Ring, _ ctx: GraphicsContext) {
        let line = path(ring), weight = stack.weight
        func stroke(_ color: Color, _ width: CGFloat) { ctx.stroke(line, with: .color(color), style: RingDrawing.round(width * weight)) }
        if ring.isBest {
            stroke(S.bg, 9)
            stroke(S.flagEdge, 6)
            stroke(S.flag, 5)
        } else if ring.isLast {
            stroke(S.bg, 7.6)
            stroke(S.ink, 3.6)
        } else {
            stroke(S.bg, 5)
            stroke(S.ring, 1.6)
        }
    }

    private func write(_ ctx: GraphicsContext, height: CGFloat) {
        guard !words.isEmpty, words.count == valueSizes.count else { return }
        let edges: [CGPoint?] = words.map { word in stack.rings.first { $0.id == word.run }?.edge }
        let large = titleSize > 17, block: CGFloat = large ? 53 : 42, top: CGFloat = large ? 40 : 31
        let wanted: [CGFloat] = edges.map { $0.map { $0.y + 6 } ?? top }
        guard let places = RingStack.heights(wanted, block: block, top: top, bottom: height - 13) else { return }
        for (i, word) in words.enumerated() {
            let isGrowing = grow < 1 && stack.rings.contains { $0.id == word.run && $0.isLast }
            if isGrowing { continue }
            let y = places[i]
            if let edge = edges[i] {
                var stem = Path()
                stem.move(to: edge)
                stem.addLine(to: CGPoint(x: wordsAt - 6, y: y - 6))
                ctx.stroke(stem, with: .color(S.ink), style: RingDrawing.round(1.3))
                ctx.dot(edge, radius: 3, color: S.ink, rim: 1.2)
            }
            let title = Text(verbatim: word.title).font(.custom("Jost-Medium", fixedSize: titleSize)).foregroundStyle(S.sub)
            let value = Text(verbatim: word.value).font(.custom("Jost-SemiBold", fixedSize: valueSizes[i])).foregroundStyle(word.isSlower ? S.behind : S.ink)
            ctx.draw(title, at: CGPoint(x: wordsAt, y: y - (large ? 26 : 20.5)), anchor: .leading)
            ctx.draw(value, at: CGPoint(x: wordsAt, y: y), anchor: .leading)
        }
    }
}

/// „Heute“: der Stapel links, die Wörter rechts am Rand. Kommt ein Lauf dazu, läuft sein Ring einmal um die Runde.
struct RouteStack: View {
    let route: HomeRoute
    /// Neueste zuerst.
    let runs: [Activity]
    let best: Activity?
    let rings: [StackRun]
    let look: StackLook
    @State private var grow = 1.0
    @Environment(\.accessibilityReduceMotion) private var still
    @ScaledMetric(relativeTo: .subheadline) private var titleSize = 14.0
    @ScaledMetric(relativeTo: .body) private var valueSize = 20.0

    /// Die Wörter, die auch in dieser Höhe Platz haben: Zuerst fällt der langsamste Lauf weg.
    static func fitting(_ words: [StackWord], height: CGFloat, isLarge: Bool) -> [StackWord] {
        let block: CGFloat = isLarge ? 53 : 42, top: CGFloat = isLarge ? 40 : 31
        let room = Int((height - 13 - top) / block) + 1
        return Array(words.suffix(max(1, room)))
    }

    var body: some View {
        let title = min(CGFloat(titleSize), 20), value = min(CGFloat(valueSize), 23)
        let all = StackWord.words(rings: rings, runs: runs, best: best, on: route)
        GeometryReader { geo in
            let words = Self.fitting(all, height: geo.size.height, isLarge: title > 17)
            let sizes: [CGFloat] = words.map { Self.valueSize($0, value) }
            let column = Self.column(words, title: title, sizes: sizes)
            let size = CGSize(width: max(60, geo.size.width - column - 20), height: geo.size.height)
            MadeLoader(key: key(size), input: { route.shape }, make: { [rings, look] shape in
                RingStack.make(shape: shape, runs: rings, size: size, look: look)
            }, content: { stack in
                StackDrawing(stack: stack, words: words, wordsAt: geo.size.width - column, titleSize: title, valueSizes: sizes, grow: grow)
            })
        }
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

    private func key(_ size: CGSize) -> String { StackKey.of(route, rings, size, look) }

    /// Lange Wörter („por otro camino“) schrumpfen, sonst bliebe für den Stapel zu wenig.
    private static func valueSize(_ word: StackWord, _ size: CGFloat) -> CGFloat {
        let wide = TextWidth.of(word.value, "Jost-SemiBold", size)
        return min(size, max(13, size * 110 / max(wide, 1)))
    }

    private static func column(_ words: [StackWord], title: CGFloat, sizes: [CGFloat]) -> CGFloat {
        var wide: CGFloat = 40
        for (word, size) in zip(words, sizes) {
            wide = max(wide, TextWidth.of(word.title, "Jost-Medium", title), TextWidth.of(word.value, "Jost-SemiBold", size))
        }
        return wide.rounded(.up)
    }
}

@MainActor private enum StackKey {
    static func of(_ route: HomeRoute, _ rings: [StackRun], _ size: CGSize, _ look: StackLook) -> String {
        let runs: String = rings.map { "\($0.id.uuidString) \($0.time) \($0.isLast)" }.joined(separator: " ")
        return "\(RingPlan.id(of: route)) \(Int(size.width))x\(Int(size.height)) \(look.most) \(look.gap) \(runs)"
    }
}

/// Eine weitere Runde klein, in derselben Zeichensprache.
struct StackThumb: View {
    let route: HomeRoute
    let rings: [StackRun]
    let size: CGSize

    var body: some View {
        let area = self.size, own = self.rings
        MadeLoader(key: StackKey.of(route, own, area, .mini), input: { route.shape }, make: { shape in
            RingStack.make(shape: shape, runs: own, size: area, look: .mini)
        }, content: { StackDrawing(stack: $0) })
        .frame(width: area.width, height: area.height)
    }
}

/// Die Frage nach der neuen Runde als Bild: grün die Runde mit der Bestzeit, schwarz die anders gelaufenen Male.
struct OfferDrawing: View {
    let route: HomeRoute
    /// Die anders gelaufenen Male, neueste zuerst.
    let runs: [Activity]
    /// „3-mal 6,9 km“ und „statt 7,4 km“; nil: nur die Linien.
    let lines: (head: String, tail: String)?
    let tilt: CGFloat
    /// Passen die Wörter nicht hinein, stehen sie unter der Überschrift.
    @Binding var showsWords: Bool
    @ScaledMetric(relativeTo: .title) private var headSize = 30.0

    var body: some View {
        GeometryReader { geo in
            let size = geo.size, count = runs.count, flatness = self.tilt
            let words = OfferPicture.Words(head: TextWidth.of(lines?.head ?? "", "Jost-Medium", 30), tail: TextWidth.of(lines?.tail ?? "", "Jost-Regular", 17),
                                           size: min(36, max(30, CGFloat(headSize))))
            MadeLoader(key: key(size, words), input: { shapes }, make: { both in
                OfferPicture.make(old: both[0], new: both[1], count: count, size: size, tilt: flatness, words: words)
            }, content: { picture in
                Canvas { ctx, _ in draw(picture, ctx) }
                    .onAppear { showsWords = lines != nil && picture.words != nil }
                    .onChange(of: picture) { _, new in showsWords = lines != nil && new.words != nil }
            })
        }
        .accessibilityHidden(true)
    }

    private var shapes: [[GeoPoint]] {
        let run: [GeoPoint] = runs.first.map { RouteBook.shape(of: $0.points) } ?? []
        return [route.shape, run]
    }

    private func key(_ size: CGSize, _ words: OfferPicture.Words) -> String {
        let run: String = runs.first?.id.uuidString ?? "-"
        return "offer \(RingPlan.id(of: route)) \(run) \(runs.count) \(Int(size.width))x\(Int(size.height)) \(Int(words.head)) \(Int(words.tail)) \(Int(words.size))"
    }

    private func path(_ points: [CGPoint], closes: Bool) -> Path {
        var path = Path()
        path.addLines(points)
        if closes { path.closeSubpath() }
        return path
    }

    private func draw(_ picture: OfferPicture, _ ctx: GraphicsContext) {
        let old = path(picture.old, closes: picture.isClosed)
        ctx.stroke(old, with: .color(S.flagEdge), style: RingDrawing.round(7))
        ctx.stroke(old, with: .color(S.flag), style: RingDrawing.round(6))
        for run in picture.new {
            ctx.stroke(path(run, closes: picture.isClosed), with: .color(S.ink), style: RingDrawing.round(2.4))
        }
        guard let lines, let box = picture.words else { return }
        let head = Text(verbatim: lines.head).font(.custom("Jost-Medium", fixedSize: picture.headSize)).foregroundStyle(S.ink)
        let tail = Text(verbatim: lines.tail).font(.custom("Jost-Regular", fixedSize: picture.tailSize)).foregroundStyle(S.sub)
        ctx.draw(head, at: CGPoint(x: box.midX, y: box.minY + 0.6 * picture.headSize))
        ctx.draw(tail, at: CGPoint(x: box.midX, y: box.maxY - 0.65 * picture.tailSize))
    }
}

/// Antwort als Kapsel mit Rand, ruhiger als „Lauf starten“.
struct AnswerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(S.text(16, weight: .medium))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(S.ink)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background(Capsule().fill(S.tint.opacity(configuration.isPressed ? 1 : 0)))
            .overlay(Capsule().strokeBorder(S.ink, lineWidth: 1.5))
            .contentShape(Capsule())
    }
}
