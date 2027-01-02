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

    /// Ein Strich von der alten zur neuen Kante.
    private struct Stroke {
        let from: CGPoint
        let to: CGPoint
    }

    /// - Parameters:
    ///   - least: kleinster Abstand der Kanten, ab dem schraffiert wird.
    ///   - rows: nur in dieser Höhe schraffieren; `nil` = überall.
    ///   - spacing: Abstand der Striche.
    static func path(_ old: [CGPoint], _ new: [CGPoint], least: CGFloat = 1.2, rows: ClosedRange<CGFloat>? = nil,
                     spacing: CGFloat = Hatch.spacing) -> Path {
        var path = Path()
        for stroke in strokes(old, new, least: least, rows: rows, spacing: spacing) {
            path.move(to: stroke.from)
            path.addLine(to: stroke.to)
        }
        return path
    }

    /// Höhe, in der schraffiert würde; `nil` = nirgends.
    static func rows(_ old: [CGPoint], _ new: [CGPoint], least: CGFloat) -> ClosedRange<CGFloat>? {
        let all = strokes(old, new, least: least, rows: nil, spacing: spacing)
        guard let first = all.first, let last = all.last else { return nil }
        return first.from.y...(last.to.y + 0.5)
    }

    private static func strokes(_ old: [CGPoint], _ new: [CGPoint], least: CGFloat, rows: ClosedRange<CGFloat>?,
                                spacing: CGFloat) -> [Stroke] {
        guard let first = old.first, let last = old.last else { return [] }
        var result: [Stroke] = []
        var y: CGFloat = max(first.y, rows?.lowerBound ?? first.y)
        let end: CGFloat = min(last.y, rows?.upperBound ?? last.y)
        while y < end - slant {
            // Wo sich nichts verändert hat, bleibt die Kante frei.
            if let a = across(old, at: y), let b = across(new, at: y + slant), abs(a - b) > least {
                result.append(Stroke(from: CGPoint(x: a, y: y), to: CGPoint(x: b, y: y + slant)))
            }
            y += spacing
        }
        return result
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
    var least: CGFloat = 1.2
    var spacing: CGFloat = Hatch.spacing
    var part: CGFloat = 1

    var animatableData: CGFloat {
        get { part }
        set { part = newValue }
    }

    private struct Edges {
        let old: [CGPoint]
        let new: [CGPoint]
        let rows: ClosedRange<CGFloat>?
    }

    func path(in rect: CGRect) -> Path {
        let pieces = LineGap.pieces(from: from, to: LineMorph.blend(from, to, part: part), sides: sides)
        let all: [Edges] = pieces.map { piece in
            // Ein Stück besteht aus der alten Kante abwärts und der neuen wieder aufwärts, beide gleich lang.
            let half = piece.count / 2
            let old: [CGPoint] = piece.prefix(half).map(place.point)
            let new: [CGPoint] = piece.suffix(half).reversed().map(place.point)
            return Edges(old: old, new: new, rows: Hatch.rows(old, new, least: least))
        }
        var path = Path()
        for index in all.indices {
            // Linke und rechte Seite stehen hintereinander: Schraffiert wird in derselben Höhe, damit beide gleich aussehen.
            let other = index ^ 1
            let partner = all.count % 2 == 0 && all.indices.contains(other) ? all[other].rows : nil
            let shared = Self.shared(all[index].rows, partner)
            path.addPath(Hatch.path(all[index].old, all[index].new, least: least, rows: shared, spacing: spacing))
        }
        return path
    }

    /// Gemeinsame Höhe beider Seiten. Überdecken sie sich kaum, bleibt jede für sich.
    private static func shared(_ own: ClosedRange<CGFloat>?, _ partner: ClosedRange<CGFloat>?) -> ClosedRange<CGFloat>? {
        guard let own, let partner else { return own }
        let top: CGFloat = max(own.lowerBound, partner.lowerBound)
        let bottom: CGFloat = min(own.upperBound, partner.upperBound)
        return bottom - top > 12 ? top...bottom : own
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
    /// Die erste Linie nur an einem schraffierten Spalt zeigen, nicht um den ganzen Körper: Sonst steht überall eine graue Linie ohne Erklärung.
    /// Der Spalt ist dort in `oldColor` gefüllt und hell gestreift (`hatchColor`).
    var firstOnlyAtHatch = false
    let place: FigurePlace
    var lineWidth: CGFloat = 2.6
    var oldWidth: CGFloat = 1.4
    var lineColor: Color = Ink.text
    var oldColor: Color = Ink.lineOld
    var gapColor: Color = Ink.gap
    /// Über einem Foto bleibt der Körper frei.
    var fillsBody = true
    /// Kleinster Abstand, ab dem schraffiert wird (siehe `Hatch`).
    var leastGap: CGFloat = 1.2
    /// Stärke der Schraffur.
    var hatchWidth: CGFloat = Hatch.width
    var hatchSpacing: CGFloat = Hatch.spacing
    /// `nil` = Farbe der Linie.
    var hatchColor: Color?
    var bodyColor: Color = Ink.body
    /// 0 = Stand des ersten Fotos, 1 = neuester Stand.
    var part: CGFloat = 1

    var body: some View {
        ZStack {
            if fillsBody { FigureShape(from: first, to: newest, place: place, part: part).fill(bodyColor) }
            if !first.isEmpty, showsFirst || !sides.isEmpty {
                GapShape(from: first, to: newest, sides: sides.only(.wider), place: place, part: part).fill(gapColor)
                if firstOnlyAtHatch {
                    let lost = GapShape(from: first, to: newest, sides: sides.only(.narrower), place: place, part: part)
                    lost.fill(oldColor)
                    lost.stroke(oldColor, style: StrokeStyle(lineWidth: oldWidth, lineCap: .round, lineJoin: .round))
                } else if fillsBody {
                    FigureShape(to: first, place: place).stroke(oldColor, style: StrokeStyle(lineWidth: oldWidth, lineCap: .round, lineJoin: .round))
                } else {
                    // Auf dem Foto nur am Spalt: Eine verrutschte Ärmelkante stünde sonst als Haken neben der neuen Linie.
                    GapShape(from: first, to: newest, sides: sides, place: place, part: part)
                        .stroke(oldColor, style: StrokeStyle(lineWidth: oldWidth, lineCap: .round, lineJoin: .round))
                }
                HatchShape(from: first, to: newest, sides: sides.only(.narrower), place: place, least: leastGap, spacing: hatchSpacing, part: part)
                    .stroke(hatchColor ?? lineColor, lineWidth: hatchWidth)
            }
            FigureShape(from: first, to: newest, place: place, part: part)
                .stroke(lineColor, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Unterer Abschluss einer Figur, die über der Hüfte endet: eine Linie nur so breit wie der Körper dort. Sie liegt am unteren Rand der Fläche.
struct FigureBase: View {
    let line: [CGPoint]
    let place: FigurePlace
    var width: CGFloat = 2
    var color: Color = Ink.text

    var body: some View {
        color.frame(height: width)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .mask { FigureShape(to: line, place: place) }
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
    /// Ist ein Spalt da, rastet er am Ende mit einem leisen Tick ein.
    var ticks = false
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
                try? await Task.sleep(nanoseconds: 900_000_000)
                guard !Task.isCancelled else { return }
                if ticks { Haptics.tick() }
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

/// Von Hand nachgestellter Ausschnitt: Größe um die Mitte, Verschiebung als Anteil der Fläche.
struct PhotoNudge: Codable, Equatable {
    var scale: Double = 1
    var dx: Double = 0
    var dy: Double = 0

    static let scales: ClosedRange<Double> = 0.8...1.5
    static let shifts: ClosedRange<Double> = -0.25...0.25

    func zoomed(by step: Double) -> PhotoNudge {
        var next = self
        next.scale = Self.clamp(scale + step, Self.scales)
        return next
    }

    func moved(x: Double, y: Double) -> PhotoNudge {
        var next = self
        next.dx = Self.clamp(dx + x, Self.shifts)
        next.dy = Self.clamp(dy + y, Self.shifts)
        return next
    }

    /// Auf hundertstel gerundet, damit Hin und Zurück wieder genau beim Anfang landet.
    private static func clamp(_ value: Double, _ range: ClosedRange<Double>) -> Double {
        let rounded = (value * 100).rounded() / 100
        return min(max(rounded, range.lowerBound), range.upperBound)
    }

    /// Rahmen des Fotos nach dem Nachstellen, wie `scaleEffect` um die Mitte und danach `offset`.
    func apply(to frame: CGRect, in size: CGSize) -> CGRect {
        let factor = CGFloat(scale)
        let x = size.width / 2 + (frame.minX - size.width / 2) * factor + CGFloat(dx) * size.width
        let y = size.height / 2 + (frame.minY - size.height / 2) * factor + CGFloat(dy) * size.height
        return CGRect(x: x, y: y, width: frame.width * factor, height: frame.height * factor)
    }
}

extension View {
    /// Linien und Werte wandern mit ihrem nachgestellten Foto.
    func nudged(_ nudge: PhotoNudge, in size: CGSize) -> some View {
        scaleEffect(CGFloat(nudge.scale)).offset(x: CGFloat(nudge.dx) * size.width, y: CGFloat(nudge.dy) * size.height)
    }
}

/// Foto, so verschoben und vergrößert, dass Schultern bis Hüfte immer gleich groß an derselben Stelle stehen.
/// Ohne Linie (Körper nicht gefunden) füllt das Foto die Fläche.
struct AlignedPhoto: View {
    let image: UIImage?
    let outline: BodyOutline?
    /// Kopf bis Fuß statt Schultern bis Hüfte: Nichts vom Körper ist abgeschnitten.
    var full = false
    var nudge = PhotoNudge()

    /// Ausschnitt in Körperhöhen: vom Haar bis unter die Hände und so breit, dass beide Hände hineinpassen.
    /// Er beginnt immer am oberen Rand; eine höhere Fläche zeigt mehr von den Beinen, nie leeren Platz über dem Foto.
    static let top: CGFloat = -0.01
    static let tall: CGFloat = 0.64
    static let fullTall: CGFloat = 1.04
    static let wide: CGFloat = 0.42
    static let aspect: CGFloat = wide / tall

    /// Lage der Körperlinie in einer Fläche der Größe `size`.
    static func place(in size: CGSize, full: Bool = false) -> FigurePlace {
        let height = min(size.height / (full ? fullTall : tall), size.width / wide)
        return FigurePlace(height: height, axisX: size.width / 2, crownY: -top * height)
    }

    /// Rahmen des ganzen Fotos in dieser Fläche.
    static func frame(for outline: BodyOutline, in size: CGSize, full: Bool = false) -> CGRect {
        let place = Self.place(in: size, full: full)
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
                        let frame = nudge.apply(to: Self.frame(for: outline, in: geo.size, full: full), in: geo.size)
                        Image(uiImage: image)
                            .resizable()
                            .frame(width: frame.width, height: frame.height)
                            .position(x: frame.midX, y: frame.midY)
                    } else {
                        // Ohne brauchbare Linie: im ganzen Bild nichts beschneiden.
                        Image(uiImage: image).resizable().aspectRatio(contentMode: full ? .fit : .fill)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .nudged(nudge, in: geo.size)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
    }
}

/// Der Spalt auf einem Foto, mit denselben Zeichen wie in der Zeichnung: breiter blau, schmaler dunkel schraffiert auf Weiß.
/// Beide Kanten sind geglättet, sonst stünden Stofffalten als Zacken da.
private struct PhotoGap {
    var blue = Path()
    var white = Path()
    var hatch = Path()
    var oldEdge = Path()

    /// Kleinster Abstand in Punkten, ab dem schraffiert wird.
    private static let least: CGFloat = 0.9

    init(_ story: LineStory, place: FigurePlace) {
        for piece in LineGap.pieces(from: story.first, to: story.newest, sides: story.sides.only(.wider)) {
            let edges = Self.edges(piece, place: place)
            blue.addPath(SmoothLine.between(edges.old, edges.new))
        }
        for piece in LineGap.pieces(from: story.first, to: story.newest, sides: story.sides.only(.narrower)) {
            let edges = Self.edges(piece, place: place)
            guard let rows = Hatch.rows(edges.old, edges.new, least: Self.least) else { continue }
            let old = edges.old.filter { rows.contains($0.y) }
            let new = edges.new.filter { rows.contains($0.y) }
            white.addPath(SmoothLine.between(old, new))
            hatch.addPath(Hatch.path(edges.old, edges.new, least: Self.least, rows: rows))
            oldEdge.addPath(SmoothLine.open(old))
        }
    }

    /// Ein Stück besteht aus der alten Kante abwärts und der neuen wieder aufwärts, beide gleich lang.
    private static func edges(_ piece: [CGPoint], place: FigurePlace) -> (old: [CGPoint], new: [CGPoint]) {
        let half = piece.count / 2
        let old: [CGPoint] = piece.prefix(half).map(place.point)
        let new: [CGPoint] = piece.suffix(half).reversed().map(place.point)
        return (old: calm(old), new: calm(new))
    }

    /// Mittelwert über bis zu sieben Zeilen; die Enden bleiben stehen.
    private static func calm(_ points: [CGPoint]) -> [CGPoint] {
        points.indices.map { index in
            let reach = min(3, index, points.count - 1 - index)
            var sum: CGFloat = 0
            for near in (index - reach)...(index + reach) { sum += points[near].x }
            return CGPoint(x: sum / CGFloat(reach * 2 + 1), y: points[index].y)
        }
    }
}

/// Neue Linie und Spalt genau über einem `AlignedPhoto` des neuesten Fotos.
struct AlignedLine: View {
    let story: LineStory
    var full = false

    private static let ink = Color(hex: 0x0E1116)

    var body: some View {
        GeometryReader { geo in
            let place = AlignedPhoto.place(in: geo.size, full: full)
            let gap = PhotoGap(story, place: place)
            // Auf kleinen Fotos dünner.
            let width: CGFloat = geo.size.width < 240 ? 1.4 : 2
            let line = FigureShape(to: story.newest, place: place)
            ZStack {
                // Zarter dunkler Saum: Weiß bliebe vor einer hellen Wand sonst unsichtbar.
                line.stroke(Self.ink.opacity(0.28), style: StrokeStyle(lineWidth: width + 1.2, lineJoin: .round))
                line.stroke(.white, style: StrokeStyle(lineWidth: width, lineJoin: .round))
                gap.blue.fill(Color(hex: 0x3D3DF5))
                gap.white.fill(.white)
                gap.hatch.stroke(Self.ink, lineWidth: Hatch.width)
                gap.oldEdge.stroke(Self.ink, lineWidth: 0.9)
            }
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Die gemessenen Werte auf dem Foto, dort, wo sie gemessen wurden: im Rumpf auf Höhe ihrer Stelle. Nur was sich messbar verändert hat.
struct AlignedValues: View {
    let story: LineStory
    var full = false

    var body: some View {
        GeometryReader { geo in
            let place = AlignedPhoto.place(in: geo.size, full: full)
            let width = trunkWidth(place)
            if let shoulders = story.comparison?.shoulders, !shoulders.isSame {
                tag(T("measure.shoulders"), shoulders, .shoulders, width).position(place.point(CGPoint(x: 0, y: 0.215)))
            }
            if let waist = story.comparison?.waist, !waist.isSame {
                tag(T("measure.waist"), waist, .waist, width).position(place.point(CGPoint(x: 0, y: 0.36)))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Schmaler als der Rumpf: Der Wert deckt nie seine eigene Schraffur zu.
    private func trunkWidth(_ place: FigurePlace) -> CGFloat {
        let left: CGFloat = LineGap.edge(story.newest, part: .waist, right: false, at: 0.36)?.x ?? -0.09
        let right: CGFloat = LineGap.edge(story.newest, part: .waist, right: true, at: 0.36)?.x ?? 0.09
        return min(max((right - left) * place.height - 10, 60), 132)
    }

    private func tag(_ title: String, _ change: OutlineComparison.Change, _ part: LineGap.Part, _ width: CGFloat) -> some View {
        VStack(spacing: 0) {
            Text(title).font(.caption)
            Text(change.phrase(part)).font(.footnote.weight(.semibold)).monospacedDigit()
        }
        .foregroundStyle(Color(hex: 0x0E1116))
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .frame(width: width)
        .background(.white, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .dynamicTypeSize(...DynamicTypeSize.large)
    }
}

/// Runde Lupe auf der linken Schulter: derselbe Spalt, dreimal so groß. Nur für die Schulter, nie für Rumpf oder Taille.
struct ShoulderLoupe: View {
    var first: [CGPoint]
    let newest: [CGPoint]
    let sides: LineGap.Sides
    /// Lage der Figur, auf der die Lupe liegt.
    let place: FigurePlace
    let center: CGPoint
    let diameter: CGFloat
    var part: CGFloat = 1

    static let zoom: CGFloat = 3

    var body: some View {
        if sides.shoulders != .same, let edge = LineGap.edge(newest, part: .shoulders, right: false, at: 0.215) {
            let spot = place.point(edge)
            let ring: CGFloat = diameter / Self.zoom
            ZStack {
                Circle().stroke(Ink.text, lineWidth: 1).frame(width: ring, height: ring).position(spot)
                link(from: spot, ring: ring / 2).stroke(Ink.text, lineWidth: 1)
                glass(edge).position(center)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private func glass(_ edge: CGPoint) -> some View {
        let height: CGFloat = place.height * Self.zoom
        let near = FigurePlace(height: height, axisX: diameter / 2 - edge.x * height, crownY: diameter / 2 - edge.y * height)
        return GapFigure(first: first, newest: newest, sides: LineGap.Sides(shoulders: sides.shoulders), place: near, lineWidth: 2.6, part: part)
            .frame(width: diameter, height: diameter)
            .background(Ink.ground)
            .clipShape(Circle())
            .overlay { Circle().strokeBorder(Ink.text, lineWidth: 1.6) }
            .overlay(alignment: .bottomTrailing) {
                Text(verbatim: "3×").font(.system(size: 12, weight: .semibold)).foregroundStyle(Ink.text)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Ink.ground, in: Capsule())
            }
    }

    /// Strich vom kleinen Ring zum Rand der Lupe.
    private func link(from spot: CGPoint, ring: CGFloat) -> Path {
        let dx: CGFloat = center.x - spot.x
        let dy: CGFloat = center.y - spot.y
        let length: CGFloat = (dx * dx + dy * dy).squareRoot()
        let radius: CGFloat = diameter / 2
        guard length > ring + radius else { return Path() }
        let start: CGFloat = ring / length
        let end: CGFloat = (length - radius) / length
        var path = Path()
        path.move(to: CGPoint(x: spot.x + dx * start, y: spot.y + dy * start))
        path.addLine(to: CGPoint(x: spot.x + dx * end, y: spot.y + dy * end))
        return path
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
                    PhotoLine(outline: outline.onPhoto, aspect: image.size.width / max(image.size.height, 1))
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
