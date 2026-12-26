import SwiftUI
import PhotoCore

/// Eine Körperlinie als Form: Scheitel oben, Fußsohle unten, Rumpfmitte in der Mitte der Fläche.
struct ContourShape: Shape {
    let outline: BodyOutline

    func path(in rect: CGRect) -> Path {
        LineShape(points: outline.points.map(outline.inBody)).path(in: rect)
    }

    /// Rand oben und unten, damit die dicke Linie nicht angeschnitten wird.
    static let inset: CGFloat = 4
}

/// Ganze Linie aus Punkten in Körper-Maßen, eingepasst in die Fläche.
struct LineShape: Shape {
    let points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        let place = FigurePlace(height: rect.height - ContourShape.inset * 2, axisX: rect.midX, crownY: rect.minY + ContourShape.inset)
        return SmoothLine.closed(points.map(place.point))
    }
}

/// Wo und wie groß eine Körperlinie steht. Die Figur darf weit über die Fläche hinausragen: So wird die Linie nah herangeholt.
struct FigurePlace: Equatable {
    /// Körperhöhe in Punkten.
    var height: CGFloat
    /// Körpermitte.
    var axisX: CGFloat
    /// Scheitel.
    var crownY: CGFloat

    func point(_ body: CGPoint) -> CGPoint {
        CGPoint(x: axisX + body.x * height, y: crownY + body.y * height)
    }
}

/// Weiche Kurven durch Punkte (Catmull-Rom): Auch stark vergrößert hat die Linie keine Ecken.
enum SmoothLine {
    static func closed(_ points: [CGPoint]) -> Path {
        guard points.count > 2 else { return Path() }
        var path = Path()
        path.move(to: points[0])
        let count = points.count
        for index in 0..<count {
            add(to: &path, points[(index + count - 1) % count], points[index], points[(index + 1) % count], points[(index + 2) % count])
        }
        path.closeSubpath()
        return path
    }

    static func open(_ points: [CGPoint]) -> Path {
        guard points.count > 1 else { return Path() }
        var path = Path()
        path.move(to: points[0])
        let last = points.count - 1
        for index in 0..<last {
            add(to: &path, points[max(index - 1, 0)], points[index], points[index + 1], points[min(index + 2, last)])
        }
        return path
    }

    /// Fläche zwischen zwei offenen Kurven.
    static func between(_ first: [CGPoint], _ second: [CGPoint]) -> Path {
        guard first.count > 1, second.count > 1 else { return Path() }
        var path = Path()
        path.addLines(first + second.reversed())
        path.closeSubpath()
        return path
    }

    private static func add(to path: inout Path, _ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) {
        let one = CGPoint(x: b.x + (c.x - a.x) / 6, y: b.y + (c.y - a.y) / 6)
        let two = CGPoint(x: c.x - (d.x - b.x) / 6, y: c.y - (d.y - b.y) / 6)
        path.addCurve(to: c, control1: one, control2: two)
    }
}

/// Körperlinie auf dem Weg von `from` (0) nach `to` (1).
private struct FigureShape: Shape {
    var from: [CGPoint] = []
    let to: [CGPoint]
    let place: FigurePlace
    var part: CGFloat = 1

    var animatableData: CGFloat {
        get { part }
        set { part = newValue }
    }

    func path(in rect: CGRect) -> Path {
        SmoothLine.closed(LineMorph.blend(from, to, part: part).map(place.point))
    }
}

/// Der Spalt zwischen der ersten Linie und ihrem Stand auf dem Weg zur neuesten.
private struct GapShape: Shape {
    let from: [CGPoint]
    let to: [CGPoint]
    let sides: LineGap.Sides
    let place: FigurePlace
    var part: CGFloat = 1

    var animatableData: CGFloat {
        get { part }
        set { part = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for piece in LineGap.pieces(from: from, to: LineMorph.blend(from, to, part: part), sides: sides) {
            path.addLines(piece.map(place.point))
            path.closeSubpath()
        }
        return path
    }
}

/// Schraffur zwischen zwei Kanten, die von oben nach unten laufen: das Zeichen für „schmaler“.
enum Hatch {
    static let spacing: CGFloat = 4.5
    static let width: CGFloat = 1.2
    private static let slant: CGFloat = 2.5

    /// - Parameter least: kleinster Abstand der Kanten, ab dem schraffiert wird.
    static func path(_ old: [CGPoint], _ new: [CGPoint], least: CGFloat = 1.2) -> Path {
        var path = Path()
        guard let first = old.first, let last = old.last else { return path }
        var y = first.y
        while y < last.y - slant {
            // Wo sich nichts verändert hat, bleibt die Kante frei.
            if let a = across(old, at: y), let b = across(new, at: y + slant), abs(a - b) > least {
                path.move(to: CGPoint(x: a, y: y))
                path.addLine(to: CGPoint(x: b, y: y + slant))
            }
            y += spacing
        }
        return path
    }

    private static func across(_ edge: [CGPoint], at y: CGFloat) -> CGFloat? {
        guard let next = edge.firstIndex(where: { $0.y >= y }) else { return nil }
        guard next > 0 else { return edge[next].x }
        let a = edge[next - 1], b = edge[next]
        guard b.y > a.y else { return b.x }
        return a.x + (b.x - a.x) * (y - a.y) / (b.y - a.y)
    }
}

/// Der schraffierte Spalt an allen Stellen, die schmaler geworden sind.
private struct HatchShape: Shape {
    let from: [CGPoint]
    let to: [CGPoint]
    let sides: LineGap.Sides
    let place: FigurePlace
    var part: CGFloat = 1

    var animatableData: CGFloat {
        get { part }
        set { part = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for piece in LineGap.pieces(from: from, to: LineMorph.blend(from, to, part: part), sides: sides) {
            // Ein Stück besteht aus der alten Kante abwärts und der neuen wieder aufwärts, beide gleich lang.
            let half = piece.count / 2
            let old = piece.prefix(half).map(place.point)
            let new = piece.suffix(half).reversed().map(place.point)
            path.addPath(Hatch.path(old, new))
        }
        return path
    }
}

/// Markenzeichen: Körperfläche, erste Linie grau, neueste schwarz. Breiter ist blau gefüllt, schmaler schraffiert.
struct GapFigure: View {
    /// Leer = nur eine Linie, kein Vergleich.
    var first: [CGPoint] = []
    let newest: [CGPoint]
    var sides = LineGap.Sides()
    /// Die erste Linie auch dann zeigen, wenn sich nichts messbar verändert hat.
    var showsFirst = false
    let place: FigurePlace
    var lineWidth: CGFloat = 2.6
    var oldWidth: CGFloat = 1.4
    var lineColor: Color = Ink.text
    /// Über einem Foto bleibt der Körper frei.
    var fillsBody = true
    /// 0 = Stand des ersten Fotos, 1 = neuester Stand.
    var part: CGFloat = 1

    var body: some View {
        ZStack {
            if fillsBody { FigureShape(from: first, to: newest, place: place, part: part).fill(Ink.body) }
            if !first.isEmpty, showsFirst || !sides.isEmpty {
                GapShape(from: first, to: newest, sides: sides.only(.wider), place: place, part: part).fill(Ink.gap)
                FigureShape(to: first, place: place).stroke(Ink.lineOld, style: StrokeStyle(lineWidth: oldWidth, lineJoin: .round))
                HatchShape(from: first, to: newest, sides: sides.only(.narrower), place: place, part: part)
                    .stroke(lineColor, lineWidth: Hatch.width)
            }
            FigureShape(from: first, to: newest, place: place, part: part)
                .stroke(lineColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Gestrichelte Vorlage, solange es noch kein eigenes Foto gibt.
struct TemplateFigure: View {
    let place: FigurePlace

    var body: some View {
        FigureShape(to: ExampleBody.curve(), place: place)
            .stroke(Ink.lineOld, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 8]))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

extension View {
    /// Zeichnung oben und unten weich auslaufen lassen und an der Fläche abschneiden.
    func fadesOut(top: CGFloat = 0, bottom: CGFloat = 0) -> some View {
        mask {
            VStack(spacing: 0) {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom).frame(height: top)
                Rectangle().fill(.black)
                LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom).frame(height: bottom)
            }
        }
    }
}

/// Die Linie wächst beim ersten Ansehen einmal vom ersten zum neuesten Stand, danach steht das Endbild.
struct GrowingGap<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Kennung des neuesten Fotos; je Kennung läuft die Bewegung einmal.
    let id: String
    let storageKey: String
    @ViewBuilder let content: (CGFloat) -> Content
    @State private var part: CGFloat = 0

    private var wasShown: Bool { reduceMotion || UserDefaults.standard.string(forKey: storageKey) == id }

    var body: some View {
        content(wasShown ? 1 : part)
            .task(id: id) {
                guard !wasShown else { return }
                part = 0
                try? await Task.sleep(nanoseconds: 250_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: 0.9)) { part = 1 }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                UserDefaults.standard.set(id, forKey: storageKey)
            }
    }
}

/// Körperlinie genau über ihrem Foto, wenn das Foto die Fläche füllt (wie `scaledToFill`, mittig beschnitten).
struct PhotoLine: Shape {
    let outline: BodyOutline
    /// Breite durch Höhe des Fotos.
    let aspect: CGFloat
    /// Alles außerhalb der Linie statt der Linie selbst (zum Abdunkeln, mit `FillStyle(eoFill: true)` füllen).
    var isOutside = false

    func path(in rect: CGRect) -> Path {
        guard outline.points.count > 2 else { return Path() }
        let height = max(rect.height, rect.width / max(aspect, 0.01))
        let left = rect.minX + (rect.width - height * aspect) / 2
        let top = rect.minY + (rect.height - height) / 2
        var path = isOutside ? Path(rect) : Path()
        path.addPath(SmoothLine.closed(outline.points.map { CGPoint(x: left + $0.x * height, y: top + $0.y * height) }))
        return path
    }
}

/// Foto, so verschoben und vergrößert, dass Schultern bis Hüfte immer gleich groß an derselben Stelle stehen.
/// Ohne Linie (Körper nicht gefunden) füllt das Foto die Fläche.
struct AlignedPhoto: View {
    let image: UIImage?
    let outline: BodyOutline?

    /// Ausschnitt in Körperhöhen: vom Haar bis unter die Hände und so breit, dass beide Hände hineinpassen.
    /// Er beginnt immer am oberen Rand; eine höhere Fläche zeigt mehr von den Beinen, nie leeren Platz über dem Foto.
    static let top: CGFloat = -0.01
    static let tall: CGFloat = 0.64
    static let wide: CGFloat = 0.42
    static let aspect: CGFloat = wide / tall

    /// Lage der Körperlinie in einer Fläche der Größe `size`.
    static func place(in size: CGSize) -> FigurePlace {
        let height = min(size.height / tall, size.width / wide)
        return FigurePlace(height: height, axisX: size.width / 2, crownY: -top * height)
    }

    /// Rahmen des ganzen Fotos in dieser Fläche.
    static func frame(for outline: BodyOutline, in size: CGSize) -> CGRect {
        let place = Self.place(in: size)
        let height = place.height / CGFloat(max(outline.bodyHeight, 0.05))
        return CGRect(x: place.axisX - CGFloat(outline.axis) * height, y: place.crownY - CGFloat(outline.top) * height,
                      width: height * CGFloat(outline.aspect), height: height)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Ink.hair
                if let image {
                    if let outline, !outline.isCutOff {
                        let frame = Self.frame(for: outline, in: geo.size)
                        Image(uiImage: image)
                            .resizable()
                            .frame(width: frame.width, height: frame.height)
                            .position(x: frame.midX, y: frame.midY)
                    } else {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
    }
}

/// Körperlinie genau über einem `AlignedPhoto`: weiß die Linie dieses Fotos, dunkel die Kante des ersten Fotos, wo sich messbar
/// etwas verändert hat. Dazwischen wie überall: breiter blau, schmaler schraffiert (hier auf hellem Grund, damit man es auf jedem Foto sieht).
struct AlignedLine: View {
    let story: LineStory

    private static let dark = Color(hex: 0x0E1116)
    private static let blue = Color(hex: 0x3D3DF5)

    /// Ein Stück Kante in Punkten der Fläche, beide Seiten von oben nach unten und gleich lang.
    private struct Strip {
        let old: [CGPoint]
        let new: [CGPoint]
        let isWider: Bool
    }

    var body: some View {
        GeometryReader { geo in
            let isSmall = geo.size.width < 240
            let place = AlignedPhoto.place(in: geo.size)
            let strips = Self.strips(story, place: place)
            let width: CGFloat = isSmall ? 1.4 : 2
            ZStack {
                ForEach(strips.indices, id: \.self) { index in
                    strip(strips[index], isSmall: isSmall)
                }
                FigureShape(to: story.newest, place: place)
                    .stroke(.white, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func strip(_ strip: Strip, isSmall: Bool) -> some View {
        let area = SmoothLine.between(strip.old, strip.new)
        area.fill(strip.isWider ? Self.blue : Color.white)
        if !strip.isWider {
            // Zwischen zwei Linien in sehr schmalem Abstand blieben von der Schraffur nur Zacken: Dann trennt allein die helle Fläche.
            Hatch.path(strip.old, strip.new, least: isSmall ? 3.6 : 3).stroke(Self.dark, lineWidth: Hatch.width)
        }
        SmoothLine.open(Self.changed(strip))
            .stroke(Self.dark, style: StrokeStyle(lineWidth: isSmall ? 1.2 : 1.8, lineCap: .round, lineJoin: .round))
    }

    private static func strips(_ story: LineStory, place: FigurePlace) -> [Strip] {
        strips(story, .wider, place: place) + strips(story, .narrower, place: place)
    }

    private static func strips(_ story: LineStory, _ direction: LineGap.Direction, place: FigurePlace) -> [Strip] {
        let pieces = LineGap.pieces(from: story.first, to: story.newest, sides: story.sides.only(direction))
        return pieces.map { piece in
            // Erst die alte Kante abwärts, dann die neue wieder aufwärts, beide gleich lang.
            let half = piece.count / 2
            let old: [CGPoint] = piece.prefix(half).map(place.point)
            let new: [CGPoint] = piece.suffix(half).reversed().map(place.point)
            return Strip(old: old, new: new, isWider: direction == .wider)
        }
    }

    /// Alte Kante nur dort, wo sie sich sichtbar von der neuen löst; sonst läge sie als Schmutzrand unter der weißen Linie.
    private static func changed(_ strip: Strip) -> [CGPoint] {
        let far = strip.old.indices.filter { index in abs(strip.old[index].x - strip.new[index].x) > 1.2 }
        guard let first = far.first, let last = far.last else { return [] }
        return Array(strip.old[first...last])
    }
}

/// Foto mit der gefundenen Körperlinie darüber.
struct PhotoWithContour: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage
    let outline: BodyOutline?
    @State private var shown: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                if let outline {
                    PhotoLine(outline: outline, aspect: image.size.width / max(image.size.height, 1))
                    .trim(from: 0, to: shown)
                    .stroke(.white, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    .onAppear {
                        if reduceMotion { shown = 1 } else { withAnimation(.easeInOut(duration: 1.2)) { shown = 1 } }
                    }
                }
            }
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }
}
