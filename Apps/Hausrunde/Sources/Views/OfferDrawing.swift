import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): das Bild zur Frage nach der neuen Runde.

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
struct MadeLoader<Input: Sendable, Made: Sendable, Content: View>: View {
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
