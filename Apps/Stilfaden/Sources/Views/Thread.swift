import SwiftUI
import PhotoCore

// Der rote Faden, der Stich und die Nadel. Ein Stich ist einmal getragen; der Faden verbindet, was zusammengehört.

/// Fester Weg in Punkten der umgebenden Fläche.
struct ThreadPath: Shape {
    let line: Path

    func path(in rect: CGRect) -> Path { line }
}

/// Welche Enden eines Fadens im Stoff stecken. Enden im Öhr oder am Bildrand gehören nicht dazu.
struct ThreadEnds: OptionSet {
    let rawValue: Int
    static let start = ThreadEnds(rawValue: 1)
    static let finish = ThreadEnds(rawValue: 2)
    static let both: ThreadEnds = [.start, .finish]
}

extension Path {
    /// Punkte, an denen der Faden aus dem Stoff kommt (Anfang) oder hineingeht (Ende), für jedes Teilstück.
    func pierces(_ ends: ThreadEnds) -> [CGPoint] {
        var spots: [CGPoint] = []
        var last: CGPoint?
        func finish() {
            if let last, ends.contains(.finish) { spots.append(last) }
            last = nil
        }
        forEach { element in
            switch element {
            case .move(let to):
                finish()
                if ends.contains(.start) { spots.append(to) }
                last = to
            case .line(let to): last = to
            case .quadCurve(let to, _): last = to
            case .curve(let to, _, _): last = to
            case .closeSubpath: break
            }
        }
        finish()
        return spots
    }
}

/// Kleine Ovale an den Einstichen eines Fadens.
private struct PierceShape<Line: Shape>: Shape {
    let line: Line
    let ends: ThreadEnds
    let size: CGSize

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for spot in line.path(in: rect).pierces(ends) {
            let corner = CGPoint(x: spot.x - size.width / 2, y: spot.y - size.height / 2)
            path.addEllipse(in: CGRect(origin: corner, size: size))
        }
        return path
    }
}

/// Die Drehung des Garns: kurze, schräge Bögen quer über den Faden, in festem Abstand am Weg entlang.
private struct TwistShape<Line: Shape>: Shape {
    let line: Line
    let width: CGFloat
    /// Versatz in Fadenbreiten, damit helle Stränge zwischen den dunklen Rillen liegen.
    let phase: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard width > 0 else { return path }
        let pitch = width * 1.05
        for run in line.path(in: rect).runs() {
            var next = width * phase
            for index in 1..<max(run.count, 1) {
                let from = run[index - 1], to = run[index]
                let dx = to.x - from.x, dy = to.y - from.y
                let long = (dx * dx + dy * dy).squareRoot()
                guard long > 0 else { continue }
                let along = CGVector(dx: dx / long, dy: dy / long)
                while next <= long {
                    let middle = CGPoint(x: from.x + along.dx * next, y: from.y + along.dy * next)
                    addStrand(to: &path, at: middle, along: along)
                    next += pitch
                }
                next -= long
            }
        }
        return path
    }

    private func addStrand(to path: inout Path, at middle: CGPoint, along: CGVector) {
        let half = width * 0.5, side = width * 0.42
        func spot(_ forward: CGFloat, _ across: CGFloat) -> CGPoint {
            let f = forward * half, a = across * side
            return CGPoint(x: middle.x + along.dx * f - along.dy * a, y: middle.y + along.dy * f + along.dx * a)
        }
        path.move(to: spot(-1, 1))
        path.addCurve(to: spot(1, -1), control1: spot(-0.2, 0.8), control2: spot(0.2, -0.8))
    }
}

extension Path {
    /// Der Weg als Punktfolgen, je Teilstück eine; Bögen in feine Schritte zerlegt.
    fileprivate func runs() -> [[CGPoint]] {
        var out: [[CGPoint]] = []
        var run: [CGPoint] = []
        func bend(to end: CGPoint, _ first: CGPoint, _ second: CGPoint) {
            guard let start = run.last else { return }
            let steps = 32
            for step in 1...steps {
                let t = CGFloat(step) / CGFloat(steps), u = 1 - t
                let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
                let x1 = a * start.x + b * first.x, x2 = c * second.x + d * end.x
                let y1 = a * start.y + b * first.y, y2 = c * second.y + d * end.y
                run.append(CGPoint(x: x1 + x2, y: y1 + y2))
            }
        }
        forEach { element in
            switch element {
            case .move(let to):
                if run.count > 1 { out.append(run) }
                run = [to]
            case .line(let to): run.append(to)
            case .quadCurve(let to, let control): bend(to: to, control, control)
            case .curve(let to, let first, let second): bend(to: to, first, second)
            case .closeSubpath: break
            }
        }
        if run.count > 1 { out.append(run) }
        return out
    }
}

/// Faden aus gedrehtem Garn: weicher Schatten, Grundstrich, darüber schräge Rillen und helle Stränge. Wo er im Stoff steckt,
/// sinkt er weich ein. Der Faden bleibt dazwischen durchgehend: Einzelne Stiche gehören nur den Tragetagen.
struct Twine<Line: Shape>: View {
    let line: Line
    var width: CGFloat = 3
    /// Läuft von 0 bis 1, wenn der Faden gezogen wird.
    var drawn: CGFloat = 1
    /// Enden, die sichtbar im Stoff stecken.
    var ends: ThreadEnds = []

    var body: some View {
        ZStack {
            if !ends.isEmpty { holes }
            line.trim(from: 0, to: drawn)
                .stroke(Tone.thread, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
                .shadow(color: Color.black.opacity(0.2), radius: 1.4, x: width * 0.35, y: width * 0.75)
            strands(phase: 0.5, width: width * 0.2, color: Color.black.opacity(0.3))
            strands(phase: 1, width: width * 0.34, color: Tone.threadLight.opacity(0.9))
            if !ends.isEmpty { dips }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func strands(phase: CGFloat, width thin: CGFloat, color: Color) -> some View {
        TwistShape(line: line, width: width, phase: phase).trim(from: 0, to: drawn)
            .stroke(color, style: StrokeStyle(lineWidth: thin, lineCap: .round))
    }

    /// Unter dem Faden: eine weiche Mulde im Stoff, ohne harten Rand.
    private var holes: some View {
        let shade = CGSize(width: width * 2, height: width * 1.6), hole = CGSize(width: width * 1.32, height: width * 1.12)
        return ZStack {
            PierceShape(line: line, ends: ends, size: shade).fill(Color.black.opacity(0.2)).blur(radius: width * 0.4).offset(y: width * 0.2)
            PierceShape(line: line, ends: ends, size: hole).fill(Color.black.opacity(0.5)).blur(radius: width * 0.14)
        }
        .opacity(Double(drawn))
    }

    /// Über dem Faden: Seine Spitze liegt schon im Schatten der Mulde und läuft weich aus.
    private var dips: some View {
        PierceShape(line: line, ends: ends, size: CGSize(width: width * 1.1, height: width))
            .fill(Color(hex: 0x5A0B0D).opacity(0.5)).blur(radius: width * 0.18)
            .opacity(Double(drawn))
    }
}

/// Weiche Linie durch alle Punkte. Der letzte Punkt wird senkrecht erreicht, wenn `endsUpright` gesetzt ist.
struct ThreadShape: Shape {
    /// Punkte als Anteil der Fläche (0 bis 1).
    let points: [CGPoint]
    var endsUpright = true
    /// Grad der Nadel, in deren Öhr der Faden endet: Er läuft in ihrer Richtung ein und knickt am Kopf nicht.
    var into: Double?

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let spots = points.map { CGPoint(x: rect.minX + $0.x * rect.width, y: rect.minY + $0.y * rect.height) }
        guard spots.count > 1 else { return path }
        path.move(to: spots[0])
        for index in 0..<(spots.count - 1) {
            let before = index > 0 ? spots[index - 1] : spots[0]
            let from = spots[index], to = spots[index + 1]
            let isLast = index == spots.count - 2
            let after = isLast ? to : spots[index + 2]
            let first = CGPoint(x: from.x + (to.x - before.x) / 5, y: from.y + (to.y - before.y) / 5)
            var second = CGPoint(x: to.x - (after.x - from.x) / 5, y: to.y - (after.y - from.y) / 5)
            if isLast && endsUpright { second = CGPoint(x: to.x, y: to.y - abs(to.y - from.y) * 0.55) }
            if isLast, let into { second = Needle.before(to, angle: into, by: (to.x - from.x) * 0.35) }
            path.addCurve(to: to, control1: first, control2: second)
        }
        return path
    }
}

/// Faden durch Punkte, die als Anteil der Fläche angegeben sind.
struct ThreadLine: View {
    let points: [CGPoint]
    var endsUpright = true
    var width: CGFloat = 3
    var into: Double?

    var body: some View { Twine(line: ThreadShape(points: points, endsUpright: endsUpright, into: into), width: width) }
}

/// Der Faden durch nebeneinander liegende Teile: In jedes sticht er links ein und kommt rechts wieder heraus, nie läuft er dahinter.
enum ThreadRow {
    /// `spots`: Mitten der Teile, `reach`: Abstand der Einstiche von der Mitte. `left` und `right` liegen außerhalb des Bildes.
    static func path(_ spots: [CGPoint], reach: [CGFloat], left: CGFloat, right: CGFloat?) -> Path {
        var path = Path()
        guard let first = spots.first, let last = spots.last, spots.count == reach.count else { return path }
        path.move(to: CGPoint(x: left, y: first.y + 10))
        path.addSag(to: CGPoint(x: first.x - reach[0], y: first.y), by: -10)
        for index in 1..<max(spots.count, 1) {
            path.move(to: CGPoint(x: spots[index - 1].x + reach[index - 1], y: spots[index - 1].y))
            path.addSag(to: CGPoint(x: spots[index].x - reach[index], y: spots[index].y), by: 16)
        }
        guard let right else { return path }
        path.move(to: CGPoint(x: last.x + reach[reach.count - 1], y: last.y))
        path.addSag(to: CGPoint(x: right, y: last.y - 6), by: 12)
        return path
    }

    /// Ein einzelner durchhängender Bogen von einem Teil zum anderen.
    static func link(from start: CGPoint, to end: CGPoint, sag: CGFloat) -> Path {
        var path = Path()
        path.move(to: start)
        path.addSag(to: end, by: sag)
        return path
    }
}

extension Path {
    /// Weicher Bogen vom aktuellen Punkt, der um `depth` durchhängt.
    fileprivate mutating func addSag(to end: CGPoint, by depth: CGFloat) {
        let start = currentPoint ?? end
        let third = (end.x - start.x) / 3
        addCurve(to: end, control1: CGPoint(x: start.x + third, y: start.y + depth), control2: CGPoint(x: end.x - third, y: end.y + depth))
    }
}

// MARK: - Nadel

/// Umriss der Nadel mit offenem Öhr links und Spitze rechts. Alle Maße in Nadelbreiten, halbe Höhe der Fläche.
struct NeedleShape: Shape {
    /// Mitte des Öhrs, vom Nadelkopf aus.
    static let eye: CGFloat = 2.1

    func path(in rect: CGRect) -> Path {
        let w = rect.height / 2
        let long = rect.width
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x, y: rect.midY + y * w) }
        var path = Path()
        path.move(to: at(0, 0))
        path.addCurve(to: at(2.2 * w, -0.8), control1: at(0, -0.5), control2: at(w, -0.8))
        path.addCurve(to: at(long, 0), control1: at(4.8 * w, -0.8), control2: at(long * 0.6, -0.4))
        path.addCurve(to: at(2.2 * w, 0.8), control1: at(long * 0.6, 0.4), control2: at(4.8 * w, 0.8))
        path.addCurve(to: at(0, 0), control1: at(w, 0.8), control2: at(0, 0.5))
        path.closeSubpath()
        path.move(to: at(0.6 * w, 0))
        path.addCurve(to: at(3.6 * w, 0), control1: at(0.6 * w, -0.66), control2: at(3.6 * w, -0.66))
        path.addCurve(to: at(0.6 * w, 0), control1: at(3.6 * w, 0.66), control2: at(0.6 * w, 0.66))
        path.closeSubpath()
        return path
    }
}

/// Der Faden an der Nadel, vorderer Teil: über den Kopf bis ins Öhr.
private struct EyeThread: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.height / 2
        let eye = CGPoint(x: rect.minX + NeedleShape.eye * w, y: rect.midY)
        var path = Path()
        path.move(to: eye)
        path.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        return path
    }
}

/// Hinter der Nadel geht er durch das Öhr weiter, das lose Ende hängt darunter hervor.
private struct EyeTail: Shape {
    /// Die Nadel zeigt nach links und ist gedreht: „Unten“ liegt dann auf der anderen Seite.
    let flipped: Bool

    func path(in rect: CGRect) -> Path {
        let w = rect.height / 2
        let down: CGFloat = flipped ? -w : w
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * w, y: rect.midY + y * down) }
        var path = Path()
        path.move(to: at(NeedleShape.eye, 0))
        path.addCurve(to: at(4.1, 2.5), control1: at(3.2, 0), control2: at(3.9, 0.9))
        return path
    }
}

/// Die Nadel hängt mit dem Öhr am Punkt (`x`, `y`) einer Fläche, deren Nullpunkt oben links liegt.
struct Needle: View {
    let x: CGFloat
    let y: CGFloat
    /// Grad, 0 zeigt nach rechts.
    var angle: Double = -14
    var length: CGFloat = 90
    var width: CGFloat = 5

    /// Auf Weiß dunkler als auf dunklem Grund, sonst verschwindet der Stahl in der Seite.
    private static let steel = Gradient(stops: [
        Gradient.Stop(color: Tone.dual(0x5C626B, 0x8C929B), location: 0), Gradient.Stop(color: Tone.dual(0xD3D7DD, 0xF4F6F8), location: 0.34),
        Gradient.Stop(color: Tone.dual(0x8A909A, 0xB9BEC6), location: 0.6), Gradient.Stop(color: Tone.dual(0x3E434B, 0x666C75), location: 1)
    ])
    /// Zur Spitze hin wird der Stahl auf Weiß dunkel.
    private static let point = Gradient(stops: [
        Gradient.Stop(color: Tone.steelTip.opacity(0), location: 0.35), Gradient.Stop(color: Tone.steelTip.opacity(0.85), location: 1)
    ])

    /// Punkt auf der Verlängerung der Nadel vor ihrem Kopf.
    static func before(_ head: CGPoint, angle: Double, by distance: CGFloat) -> CGPoint {
        let turn = CGFloat(angle * Double.pi / 180)
        return CGPoint(x: head.x - cos(turn) * distance, y: head.y - sin(turn) * distance)
    }

    var body: some View {
        let height = width * 2
        let steel = LinearGradient(gradient: Self.steel, startPoint: .top, endPoint: .bottom)
        let point = LinearGradient(gradient: Self.point, startPoint: .leading, endPoint: .trailing)
        let holed = FillStyle(eoFill: true)
        ZStack {
            Twine(line: EyeTail(flipped: abs(angle) > 90), width: width * 0.5)
            NeedleShape().fill(steel, style: holed)
            NeedleShape().fill(point, style: holed)
            NeedleShape().stroke(Tone.steelEdge, lineWidth: 0.6)
            Twine(line: EyeThread(), width: width * 0.5)
        }
        .frame(width: length + 3, height: height)
        .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0, y: 0.5))
        // Nach dem Drehen, damit der Schatten auch bei einer Nadel nach links unten liegt.
        .shadow(color: Color.black.opacity(0.25), radius: 1.4, x: 0, y: width * 0.6)
        .offset(x: x, y: y - height / 2)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Noch nichts da: der Faden wartet in der Nadel.
struct WaitingThread: View {
    var body: some View {
        Color.clear.frame(height: 150)
            .overlay {
                ThreadLine(points: [CGPoint(x: -0.1, y: 0.7), CGPoint(x: 0.2, y: 0.42), CGPoint(x: 0.42, y: 0.72), CGPoint(x: 0.62, y: 0.55)],
                           endsUpright: false, width: 3.4, into: -14)
            }
            .overlay(alignment: .topLeading) {
                GeometryReader { geo in Needle(x: geo.size.width * 0.62, y: geo.size.height * 0.55) }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Stiche

/// Rechnet, wie viele Stiche in eine Reihe passen und welche gezeigt werden.
enum StitchMath {
    static func perRow(width: CGFloat, pitch: CGFloat, most: Int? = nil) -> Int {
        guard width.isFinite, pitch > 0 else { return 1 }
        let fit = max(Int((width + pitch * 0.3) / pitch), 1)
        return most.map { min($0, fit) } ?? fit
    }

    static func rows(_ count: Int, perRow: Int) -> Int { count <= 0 ? 0 : (count - 1) / max(perRow, 1) + 1 }

    /// Mehr als `limit` Stiche: Nur die letzten werden gezeichnet, der Rest steht als Zahl davor.
    static func split(_ count: Int, limit: Int) -> (hidden: Int, shown: Int) {
        let shown = min(max(count, 0), max(limit, 1))
        return (max(count, 0) - shown, shown)
    }
}

/// Naht aus einzelnen Stichen, ein Stich je Tragetag, umbrochen nach der Breite.
struct StitchField: View, Animatable {
    let count: Int
    var pitch: CGFloat = 8
    var row: CGFloat = 8
    var width: CGFloat = 2.3
    /// Höchstens so viele Stiche je Reihe.
    var most: Int? = nil
    var limit = 100
    /// Der letzte Stich ist heute dazugekommen: Er steht kräftig, die älteren blasser.
    var fresh = false
    /// Wie weit der letzte Stich schon genäht ist (0 bis 1).
    var sewn: CGFloat = 1

    var animatableData: CGFloat {
        get { sewn }
        set { sewn = newValue }
    }

    var body: some View {
        let parts = StitchMath.split(count, limit: limit)
        VStack(alignment: .leading, spacing: 4) {
            if parts.hidden > 0 { Text(verbatim: "+ \(parts.hidden)").font(Face.small).foregroundStyle(Tone.muted) }
            if parts.shown > 0 {
                StitchLayout(count: parts.shown, pitch: pitch, row: row, most: most) {
                    Canvas { context, size in draw(parts.shown, in: context, size: size) }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(count > 0 ? T("worn.times", count) : T("detail.never"))
    }

    private func draw(_ shown: Int, in context: GraphicsContext, size: CGSize) {
        let perRow = StitchMath.perRow(width: size.width, pitch: pitch, most: most)
        let older = fresh ? shown - 1 : shown
        var pale = context
        if fresh { pale.opacity = 0.5 }
        sew(path(0..<older, perRow: perRow), width: width, in: pale)
        if fresh, sewn > 0 { sew(path(older..<shown, perRow: perRow).trimmedPath(from: 0, to: min(sewn, 1)), width: width + 1, in: context) }
    }

    private func path(_ range: Range<Int>, perRow: Int) -> Path {
        var path = Path()
        for index in range {
            let x = CGFloat(index % perRow) * pitch + width / 2 + pitch * 0.06
            let y = CGFloat(index / perRow) * row + row / 2
            path.move(to: CGPoint(x: x, y: y + 0.55))
            path.addLine(to: CGPoint(x: x + pitch * 0.5, y: y - 0.55))
        }
        return path
    }

    /// Je Stich: Ein- und Ausstich, ein leiser Schatten darunter, dann der Faden.
    private func sew(_ path: Path, width: CGFloat, in context: GraphicsContext) {
        var holes = Path()
        for spot in path.pierces(.both) {
            let corner = CGPoint(x: spot.x - width * 0.72, y: spot.y - width * 0.45)
            holes.addEllipse(in: CGRect(origin: corner, size: CGSize(width: width * 1.44, height: width * 1.2)))
        }
        context.fill(holes, with: .color(Color.black.opacity(0.4)))
        context.stroke(path.offsetBy(dx: 0, dy: width * 0.45), with: .color(Color.black.opacity(0.16)),
                       style: StrokeStyle(lineWidth: width, lineCap: .round))
        context.stroke(path, with: .color(Tone.thread), style: StrokeStyle(lineWidth: width, lineCap: .round))
        context.stroke(path.offsetBy(dx: 0, dy: -width * 0.18), with: .color(Tone.threadLight),
                       style: StrokeStyle(lineWidth: width * 0.35, lineCap: .round))
    }
}

/// Höhe der Naht aus Breite, Teilung und Zahl der Stiche.
struct StitchLayout: Layout {
    let count: Int
    let pitch: CGFloat
    let row: CGFloat
    let most: Int?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let asked = proposal.width ?? pitch * CGFloat(min(count, most ?? 20))
        let width = asked.isFinite ? max(asked, 0) : pitch * CGFloat(min(count, most ?? 20))
        // Beim Abfragen der kleinsten Breite keine endlos hohe Naht melden.
        guard width >= pitch * 4 else { return CGSize(width: width, height: row) }
        let perRow = StitchMath.perRow(width: width, pitch: pitch, most: most)
        return CGSize(width: width, height: CGFloat(StitchMath.rows(count, perRow: perRow)) * row)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for subview in subviews { subview.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(bounds.size)) }
    }
}

// MARK: - Kombi als Figur

/// Ein Teil in einer Figur: eigenes Foto, Beispielbild oder der Stoff-Satz in seiner Farbe.
struct FigurePiece {
    let category: GarmentCategory
    let image: UIImage?
    let cut: GarmentCut
    let hex: String?

    /// Teil aus dem Stoff-Satz (Fragebogen).
    init(_ category: GarmentCategory, _ cut: GarmentCut, _ hex: String) {
        self.category = category
        self.cut = cut
        self.hex = hex
        image = nil
    }

    /// Beispielbild der App (Begrüßung und Bezahlseite, dort immer mit „Beispiel“ beschriftet).
    init(sample: String, category: GarmentCategory) {
        self.category = category
        image = UIImage(named: sample)
        cut = GarmentCut.best(category: category, name: "", warmth: .medium, formality: 3)
        hex = nil
    }

    init(_ garment: Garment, side: CGFloat? = nil) {
        category = garment.category
        cut = garment.cut
        hex = garment.colorHex
        if let side {
            image = PhotoCache.thumb(garment.photo, id: garment.uid, side: side)
        } else {
            image = PhotoCache.image(garment.photo, id: garment.uid)
        }
    }
}

extension FigurePiece {
    /// Breite durch Höhe des gezeigten Bildes; daraus ergibt sich, wo Hose, Rock oder Kleid enden.
    var aspect: CGFloat {
        let size = image?.size ?? Cloth.image(cut)?.size ?? cut.pattern.size
        return size.height > 0 ? size.width / size.height : 1
    }
}

struct PieceImage: View {
    let image: UIImage?
    let cut: GarmentCut
    let hex: String?
    var open = false

    var body: some View {
        if let image {
            Image(uiImage: image).resizable().scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: PhotoCache.isCutout(image) ? 0 : 12, style: .continuous))
                .accessibilityHidden(true)
        } else {
            GarmentFigure(cut: cut, hex: hex, open: open)
        }
    }
}

/// Kleine Figur: Oberteil über dem Bund, Schuhe unter dem Saum. Tasche und Zubehör zeigt nur die große Ansicht.
struct OutfitFigure: View {
    let pieces: [FigurePiece]
    let height: CGFloat
    var showsShoes = true

    private struct Placed: Identifiable {
        let id: Int
        let piece: FigurePiece
        let frame: CGRect
    }

    private var hem: CGFloat { StagePlan.hemLine(of: pieces) }
    private var tall: CGFloat { showsShoes ? StagePlan.tall(pieces.map(\.category), hem: hem) : StagePlan.hem }
    /// Ohne Schuhe rechnet die Figur mit der Höhe bis zum Saum, sonst wäre unten Platz verschenkt.
    private var scale: CGFloat { height / (showsShoes ? StagePlan.size.height : StagePlan.bare) }

    private var placed: [Placed] {
        let kinds = pieces.map(\.category), hem = self.hem, scale = self.scale
        let main = pieces.enumerated().compactMap { index, piece -> Placed? in
            if !showsShoes && piece.category == .shoes && pieces.count > 1 { return nil }
            guard let frame = StagePlan.frame(piece.category, among: kinds, hem: hem) else { return nil }
            let lift = piece.category == .shoes ? StagePlan.shoeLift(kinds, hem: hem, drawn: piece.image == nil) : 0
            return Placed(id: index, piece: piece, frame: frame.offsetBy(dx: 0, dy: -lift).scaled(scale))
        }
        return main.sorted { StagePlan.layer($0.piece.category, drawn: $0.piece.image == nil) < StagePlan.layer($1.piece.category, drawn: $1.piece.image == nil) }
    }

    var body: some View {
        let scale = self.scale
        let items = placed
        let opens = StagePlan.opens(pieces.map(\.category))
        Group {
            if items.isEmpty, let single = pieces.first {
                PieceImage(image: single.image, cut: single.cut, hex: single.hex).frame(width: StagePlan.size.width * scale, height: height * 0.5)
            } else {
                ZStack(alignment: .topLeading) {
                    ForEach(items) { item in
                        PieceImage(image: item.piece.image, cut: item.piece.cut, hex: item.piece.hex, open: opens)
                            .frame(width: item.frame.width, height: item.frame.height, alignment: StagePlan.anchor(item.piece.category))
                            .offset(x: item.frame.minX, y: item.frame.minY)
                    }
                }
                .frame(width: StagePlan.size.width * scale, height: tall * scale, alignment: .topLeading)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Wo jedes Teil an der Figur liegt. Maße einer Figur von 207 × 612; die Ansicht rechnet sie um.
enum StagePlan {
    static let size = CGSize(width: 207, height: 612)
    /// Höhe, mit der eine Figur ohne Schuhe gerechnet wird.
    static let bare: CGFloat = 552
    static let maxPieces = 6
    /// So hoch ist die Seite mit der Kombi mindestens, auch wenn die Knöpfe unten mehr verdecken.
    static let leastPage: CGFloat = 500
    /// Höhe des weichen Verlaufs über den Knöpfen (`softEdge`).
    static let softEdge: CGFloat = 24

    /// Platz unter der Figur: Mit größerer Schrift reichen Knöpfe und Verlauf in die Seite hinein; Nadel und Faden enden darüber.
    static func bottomRoom(visible: CGFloat, isLargeType: Bool) -> CGFloat {
        guard isLargeType else { return 0 }
        return max(leastPage - visible, 0) + softEdge
    }

    /// Unterkante einer langen Hose; ohne Schuhe endet die Figur hier.
    static let hem: CGFloat = 504

    /// Unterkante des Teils, unter dem die Schuhe stehen: Shorts und Röcke enden höher als eine lange Hose.
    static func hemLine(of pieces: [FigurePiece]) -> CGFloat {
        guard let lowest = pieces.first(where: { $0.category == .bottom }) ?? pieces.first(where: { $0.category == .dress }) else { return hem }
        return hemLine(lowest.category, aspect: lowest.aspect, among: pieces.map(\.category))
    }

    static func hemLine(_ category: GarmentCategory, aspect: CGFloat, among kinds: [GarmentCategory]) -> CGFloat {
        guard aspect > 0, let frame = Self.frame(category, among: kinds) else { return hem }
        let high = min(frame.height, frame.width / aspect)
        return anchor(category) == .top ? frame.minY + high : frame.midY + high / 2
    }

    /// Höhe samt Faden und Nadel. Ohne Schuhe rückt beides an den Saum, sonst hinge der Faden in der Luft.
    static func tall(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem) -> CGFloat {
        if kinds.contains(.shoes) { return hem + 108 }
        return isDressOnly(kinds) ? 530 : hem + 26
    }

    /// `nil`: Tasche und Zubehör liegen neben der Figur bei ihrem Namen.
    static func frame(_ category: GarmentCategory, among kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem) -> CGRect? {
        let hasCoat = kinds.contains(.outerwear)
        switch category {
        case .outerwear: return CGRect(x: -8, y: 0, width: 223, height: 348)
        case .top: return CGRect(x: 0, y: hasCoat ? 14 : 0, width: 207, height: hasCoat ? 222 : 234)
        case .dress: return CGRect(x: 0, y: hasCoat ? 14 : 0, width: 207, height: 440)
        case .bottom: return CGRect(x: 20, y: 205, width: 167, height: 298)
        case .shoes: return CGRect(x: 47, y: hem + 8, width: 113, height: 88)
        case .bag, .accessory: return nil
        }
    }

    /// So weit rutschen die Schuhe aus dem Stoff-Satz (von vorn fotografiert) unter den Saum, wie getragen: unter eine lange Hose weiter,
    /// unter Shorts, Rock und Kleid nur ein Stück, damit sie nicht in der Luft schweben. Auf eigenen Fotos stehen sie frei.
    static func shoeLift(_ kinds: [GarmentCategory], hem: CGFloat, drawn: Bool) -> CGFloat {
        guard drawn, kinds.contains(.bottom) || kinds.contains(.dress) else { return 0 }
        return kinds.contains(.bottom) && hem > 460 ? 22 : 14
    }

    /// Liegt etwas unter dem Mantel, zeigt er statt des Futters die Kombi.
    static func opens(_ kinds: [GarmentCategory]) -> Bool { kinds.contains(.top) || kinds.contains(.dress) }

    /// Hinten zuerst: Jacke, Hose, Oberteil über dem Bund, Schuhe.
    static func depth(_ category: GarmentCategory) -> Int {
        [GarmentCategory.outerwear, .bottom, .top, .dress, .shoes, .bag, .accessory].firstIndex(of: category) ?? 9
    }

    /// Reihenfolge im Bild. Aus dem Stoff-Satz liegt der offene Mantel über allem und die Schuhe stecken unter dem Saum;
    /// eigene Fotos bleiben, wie `depth` sie legt, denn eine geschlossene Jacke würde das Oberteil verdecken.
    static func layer(_ category: GarmentCategory, drawn: Bool) -> Int {
        if drawn && category == .outerwear { return 5 }
        if drawn && category == .shoes { return 0 }
        return depth(category)
    }

    /// Hose, Rock und Shorts hängen am Bund, Jacken an der Schulter, Schuhe gleich unter dem Saum; alles andere steht mittig in seiner Fläche.
    static func anchor(_ category: GarmentCategory) -> Alignment { [.bottom, .outerwear, .shoes].contains(category) ? .top : .center }

    static func isBeside(_ category: GarmentCategory) -> Bool { category == .bag || category == .accessory }

    /// Höhe eines Namens samt Taste, bei Tasche und Zubehör mit Bild.
    static func block(_ category: GarmentCategory, compact: Bool) -> CGFloat {
        (compact ? 64 : 92) + (isBeside(category) ? (compact ? 42 : 74) : 0)
    }

    /// Bei mehr als drei Namen rücken sie zusammen.
    static func isCompact(_ kinds: [GarmentCategory]) -> Bool { kinds.count > 3 }

    /// Reicht die Höhe nicht für alle Namen (sechs Teile auf dem iPhone SE), entfallen die kleinen Bilder neben Tasche und Zubehör.
    static func showsBesidePicture(_ kinds: [GarmentCategory], height: CGFloat) -> Bool {
        let compact = isCompact(kinds)
        return kinds.reduce(0) { $0 + block($1, compact: compact) } <= height
    }

    /// Oberkanten der Namen: jeder auf Höhe seines Teils, keiner über einem anderen, alle in der Fläche.
    /// `extra`: Höhe der Zeile mit den Tragetagen, wenn sie unter jedem Namen steht.
    static func labels(_ kinds: [GarmentCategory], height: CGFloat, hem: CGFloat = StagePlan.hem, extra: CGFloat = 0) -> [CGFloat] {
        let scale = height / tall(kinds, hem: hem), compact = isCompact(kinds)
        let pictures = showsBesidePicture(kinds, height: height)
        let blocks: [CGFloat] = kinds.map { extra + (pictures ? block($0, compact: compact) : (compact ? 64 : 92)) }
        let sum: CGFloat = blocks.reduce(0, +)
        // Notfalls stehen alle Namen in gleichen Abständen, nie zwei auf derselben Stelle.
        if sum > height, !kinds.isEmpty { return kinds.indices.map { CGFloat($0) * height / CGFloat(kinds.count) } }
        var tops: [CGFloat] = []
        var free: CGFloat = 0
        for (index, kind) in kinds.enumerated() {
            let wanted: CGFloat
            switch kind {
            case .outerwear: wanted = 0
            case .top: wanted = 69
            case .dress: wanted = 110
            case .bottom: wanted = min(279, hem - 120)
            case .shoes: wanted = hem + 8
            case .bag: wanted = 300
            case .accessory: wanted = 420
            }
            let top = max(wanted * scale, free)
            tops.append(top)
            free = top + blocks[index]
        }
        // Der letzte Name endet über der Nadel. Weicht sie aus, gehört den Namen die ganze Höhe.
        let isAside: Bool = needleDodges(kinds, height: height, hem: hem, extra: extra)
        var limit: CGFloat = isAside ? height : min(height, needleTop(kinds, height: height, hem: hem))
        for index in tops.indices.reversed() {
            tops[index] = max(min(tops[index], limit - blocks[index]), 0)
            limit = tops[index]
        }
        return tops
    }

    /// Passt unter jeden Namen noch eine Zeile? Nur wenn alle ganz hineinpassen und keiner dadurch weiter in die Nadel reicht.
    static func fitsWearLine(_ kinds: [GarmentCategory], height: CGFloat, hem: CGFloat = StagePlan.hem, line: CGFloat) -> Bool {
        let compact = isCompact(kinds)
        let blocks: [CGFloat] = kinds.map { block($0, compact: compact) }
        let needed: CGFloat = blocks.reduce(0, +) + line * CGFloat(kinds.count)
        guard needed <= height else { return false }
        let plain: [CGFloat] = labels(kinds, height: height, hem: hem)
        let tops: [CGFloat] = labels(kinds, height: height, hem: hem, extra: line)
        let needle: CGFloat = needleTop(kinds, height: height, hem: hem)
        return kinds.indices.allSatisfy { index in
            let before: CGFloat = plain[index] + blocks[index]
            let after: CGFloat = tops[index] + blocks[index] + line
            return after <= max(before, needle) + 0.5
        }
    }

    /// Oberkante der schräg liegenden Nadel samt etwas Luft, in Punkten der Fläche.
    static func needleTop(_ kinds: [GarmentCategory], height: CGFloat, hem: CGFloat = StagePlan.hem) -> CGFloat {
        let scale: CGFloat = height / tall(kinds, hem: hem)
        return (needle(kinds, hem: hem).y - 24) * scale - 6
    }

    /// Bei mehr als drei Teilen, oder wenn die Namen nicht über die Nadel passen, steht sie steil zwischen Figur und Namen.
    static func needleDodges(_ kinds: [GarmentCategory], height: CGFloat, hem: CGFloat = StagePlan.hem, extra: CGFloat = 0) -> Bool {
        let compact: Bool = isCompact(kinds)
        guard !compact else { return true }
        let sum: CGFloat = kinds.reduce(0) { $0 + block($1, compact: compact) + extra }
        return sum > needleTop(kinds, height: height, hem: hem)
    }

    /// Abstand der Namen von der Figur, in Punkten der Fläche.
    static let labelGap: CGFloat = 43

    static func needleAngle(aside: Bool) -> Double { aside ? -50 : -14 }

    /// Länge der Nadel in Punkten der Fläche. Neben den Namen endet die Spitze immer mit etwas Luft vor ihnen.
    static func needleLength(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem, scale: CGFloat, aside: Bool) -> CGFloat {
        let full: CGFloat = 92 * scale / 0.924
        guard aside else { return full }
        let eye: CGFloat = needle(kinds, hem: hem, aside: true).x * scale
        let room: CGFloat = size.width * scale + labelGap - 8 - eye
        let turn = CGFloat(needleAngle(aside: true) * Double.pi / 180)
        // Der Rahmen der Nadel ist drei Punkte länger als sie selbst.
        return min(full, room / cos(turn) - 3)
    }

    /// Fadenbögen durch die Figur, jedes Ende liegt auf einem Teil.
    static func arcs(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: -52, y: 108))
        // Ein Kleid ohne Mantel ist oben schmal, dort endet der Faden erst weiter innen.
        let narrow: CGFloat = kinds.contains(.dress) && !kinds.contains(.outerwear) ? 20 : 0
        path.addCurve(to: CGPoint(x: 42 + narrow, y: 108), control1: CGPoint(x: -15, y: 89), control2: CGPoint(x: 8, y: 95))
        path.move(to: CGPoint(x: 164 - narrow, y: 113))
        // Unter der Manschette hindurch in die Hüfte der Hose, nie über den Ärmel.
        path.addCurve(to: CGPoint(x: 150, y: 254), control1: CGPoint(x: 252, y: 108), control2: CGPoint(x: 270, y: 256))
        if kinds.contains(.dress) {
            path.move(to: CGPoint(x: 160, y: 333))
            path.addCurve(to: CGPoint(x: 150, y: 412), control1: CGPoint(x: 232, y: 326), control2: CGPoint(x: 240, y: 396))
        } else {
            // Der Bogen kommt an der Hosenseite heraus und geht über dem Saum wieder hinein, auch bei Shorts und Rock.
            let from = 205 + (hem - 205) * 0.43, to = hem - 34
            path.move(to: CGPoint(x: 150, y: from))
            path.addCurve(to: CGPoint(x: 140, y: to), control1: CGPoint(x: 236, y: from), control2: CGPoint(x: 247, y: from + (to - from) * 0.72))
        }
        return path
    }

    /// Kleid ohne Schuhe: Der Saum liegt höher als der einer Hose.
    private static func isDressOnly(_ kinds: [GarmentCategory]) -> Bool { kinds.contains(.dress) && !kinds.contains(.shoes) }

    /// Letzter Bogen über den Schuhen bis zum Öhr der Nadel, ohne Schuhe aus dem Saum heraus.
    static func tail(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem, aside: Bool = false) -> Path {
        var path = Path()
        let needle = self.needle(kinds, hem: hem, aside: aside)
        let angle: Double = needleAngle(aside: aside)
        guard kinds.contains(.shoes) else {
            let start = isDressOnly(kinds) ? CGPoint(x: 140, y: 414) : CGPoint(x: 137, y: hem - 26)
            path.move(to: start)
            path.addCurve(to: needle, control1: CGPoint(x: start.x + 23, y: start.y + 39), control2: Needle.before(needle, angle: angle, by: aside ? 24 : 46))
            return path
        }
        path.move(to: CGPoint(x: 140, y: hem + 44))
        path.addCurve(to: needle, control1: CGPoint(x: 158, y: hem + 90), control2: Needle.before(needle, angle: angle, by: aside ? 24 : 38))
        return path
    }

    /// Öhr der Nadel. `aside`: dicht neben den Schuhen oder dem Saum, im freien Streifen vor den Namen.
    static func needle(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem, aside: Bool = false) -> CGPoint {
        if aside {
            if kinds.contains(.shoes) { return CGPoint(x: 180, y: hem + 80) }
            return CGPoint(x: 180, y: isDressOnly(kinds) ? 470 : hem + 6)
        }
        if kinds.contains(.shoes) { return CGPoint(x: 261, y: hem + 82) }
        return CGPoint(x: 261, y: isDressOnly(kinds) ? 444 : hem + 2)
    }
}

extension CGRect {
    func scaled(_ factor: CGFloat) -> CGRect { CGRect(x: minX * factor, y: minY * factor, width: width * factor, height: height * factor) }
}
