import SwiftUI
import PhotoCore

// Der rote Faden, der Stich und die Nadel. Ein Stich ist einmal getragen; der Faden verbindet, was zusammengehört.

/// Fester Weg in Punkten der umgebenden Fläche.
struct ThreadPath: Shape {
    let line: Path

    func path(in rect: CGRect) -> Path { line }
}

/// Gezwirnter Faden: weicher Schatten, Grundstrich, darüber helle kurze Striche als Windung.
struct Twine<Line: Shape>: View {
    let line: Line
    var width: CGFloat = 3
    /// Läuft von 0 bis 1, wenn der Faden gezogen wird.
    var drawn: CGFloat = 1

    var body: some View {
        ZStack {
            line.trim(from: 0, to: drawn)
                .stroke(Tone.thread, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
                .shadow(color: Color.black.opacity(0.2), radius: 1.4, x: width * 0.35, y: width * 0.75)
            line.trim(from: 0, to: drawn)
                .stroke(Tone.threadLight, style: StrokeStyle(lineWidth: width * 0.62, lineCap: .butt, lineJoin: .round,
                                                             dash: [width * 0.75, width * 0.7]))
                .offset(x: -width * 0.1, y: -width * 0.12)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Weiche Linie durch alle Punkte. Der letzte Punkt wird senkrecht erreicht, wenn `endsUpright` gesetzt ist.
struct ThreadShape: Shape {
    /// Punkte als Anteil der Fläche (0 bis 1).
    let points: [CGPoint]
    var endsUpright = true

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

    var body: some View { Twine(line: ThreadShape(points: points, endsUpright: endsUpright), width: width) }
}

// MARK: - Nadel

/// Umriss der Nadel mit Öhr links und Spitze rechts.
struct NeedleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.height / 1.4, end = rect.maxX, mid = rect.midY
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + 3 + x, y: mid + y * w) }
        let body = end - rect.minX - 3
        let tip = CGPoint(x: end, y: mid)
        var path = Path()
        path.move(to: at(-3, 0))
        path.addCurve(to: at(7, -0.7), control1: at(-3, -0.6), control2: at(2, -0.72))
        path.addCurve(to: tip, control1: at(18, -0.62), control2: at(body * 0.6, -0.42))
        path.addCurve(to: at(7, 0.7), control1: at(body * 0.6, 0.42), control2: at(18, 0.62))
        path.addCurve(to: at(-3, 0), control1: at(2, 0.72), control2: at(-3, 0.6))
        path.closeSubpath()
        path.move(to: at(1.5, 0))
        path.addCurve(to: at(12, 0), control1: at(1.5, 0.28), control2: at(11, 0.28))
        path.addCurve(to: at(1.5, 0), control1: at(11, -0.28), control2: at(1.5, -0.28))
        path.closeSubpath()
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

    private static let steel = Gradient(stops: [
        Gradient.Stop(color: Color(hex: 0x8C929B), location: 0), Gradient.Stop(color: Color(hex: 0xF4F6F8), location: 0.32),
        Gradient.Stop(color: Color(hex: 0xB9BEC6), location: 0.6), Gradient.Stop(color: Color(hex: 0x666C75), location: 1)
    ])

    var body: some View {
        let height = width * 1.4
        NeedleShape()
            .fill(LinearGradient(gradient: Self.steel, startPoint: .top, endPoint: .bottom), style: FillStyle(eoFill: true))
            .frame(width: length + 3, height: height)
            .shadow(color: Color.black.opacity(0.25), radius: 1.4, x: 0, y: width * 0.6)
            .rotationEffect(.degrees(angle), anchor: UnitPoint(x: 0, y: 0.5))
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
                           endsUpright: false, width: 3.4)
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
struct StitchField: View {
    let count: Int
    var pitch: CGFloat = 8
    var row: CGFloat = 8
    var width: CGFloat = 2.3
    /// Höchstens so viele Stiche je Reihe.
    var most: Int? = nil
    var limit = 100
    /// Der letzte Stich ist heute dazugekommen: Er steht kräftig, die älteren blasser.
    var fresh = false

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
        if fresh { sew(path(older..<shown, perRow: perRow), width: width + 1, in: context) }
    }

    private func path(_ range: Range<Int>, perRow: Int) -> Path {
        var path = Path()
        for index in range {
            let x = CGFloat(index % perRow) * pitch + width / 2
            let y = CGFloat(index / perRow) * row + row / 2
            path.move(to: CGPoint(x: x, y: y + 0.55))
            path.addLine(to: CGPoint(x: x + pitch * 0.62, y: y - 0.55))
        }
        return path
    }

    private func sew(_ path: Path, width: CGFloat, in context: GraphicsContext) {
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

    var body: some View {
        if let image {
            Image(uiImage: image).resizable().scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: PhotoCache.isCutout(image) ? 0 : 12, style: .continuous))
                .accessibilityHidden(true)
        } else {
            GarmentFigure(cut: cut, hex: hex)
        }
    }
}

/// Kleine Figur: Oberteil über der Hose, Schuhe frei unter dem Saum. Tasche und Zubehör zeigt nur die große Ansicht.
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
            return Placed(id: index, piece: piece, frame: frame.scaled(scale))
        }
        return main.sorted { StagePlan.layer($0.piece.category, drawn: $0.piece.image == nil) < StagePlan.layer($1.piece.category, drawn: $1.piece.image == nil) }
    }

    var body: some View {
        let scale = self.scale
        let items = placed
        let tucks = pieces.contains { $0.category == .bottom }
        Group {
            if items.isEmpty, let single = pieces.first {
                PieceImage(image: single.image, cut: single.cut, hex: single.hex).frame(width: StagePlan.size.width * scale, height: height * 0.5)
            } else {
                ZStack(alignment: .topLeading) {
                    ForEach(items) { item in
                        PieceImage(image: item.piece.image, cut: item.piece.cut, hex: item.piece.hex)
                            .frame(width: item.frame.width, height: item.frame.height, alignment: StagePlan.anchor(item.piece.category))
                            .tucked(item.piece.category == .top && tucks, frame: item.frame, scale: scale)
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
        case .shoes: return CGRect(x: 57, y: hem + 8, width: 92, height: 92)
        case .bag, .accessory: return nil
        }
    }

    /// Hinten zuerst: Jacke, Oberteil, Hose darüber, Schuhe frei darunter.
    static func depth(_ category: GarmentCategory) -> Int {
        [GarmentCategory.outerwear, .top, .dress, .bottom, .shoes, .bag, .accessory].firstIndex(of: category) ?? 9
    }

    /// Reihenfolge im Bild. Aus dem Stoff-Satz liegt der offene Mantel über allem und die Schuhe stehen unter dem Saum;
    /// eigene Fotos bleiben, wie `depth` sie legt, denn eine geschlossene Jacke würde das Oberteil verdecken.
    static func layer(_ category: GarmentCategory, drawn: Bool) -> Int {
        if drawn && category == .outerwear { return 5 }
        if drawn && category == .shoes { return 0 }
        return depth(category)
    }

    /// Hose, Rock und Shorts hängen am Bund, Jacken an der Schulter; alles andere steht mittig in seiner Fläche.
    static func anchor(_ category: GarmentCategory) -> Alignment { category == .bottom || category == .outerwear ? .top : .center }

    static func isBeside(_ category: GarmentCategory) -> Bool { category == .bag || category == .accessory }

    /// Höhe eines Namens samt Taste, bei Tasche und Zubehör mit Bild.
    static func block(_ category: GarmentCategory, compact: Bool) -> CGFloat {
        (compact ? 64 : 92) + (isBeside(category) ? (compact ? 42 : 74) : 0)
    }

    /// Bei mehr als drei Namen rücken sie zusammen.
    static func isCompact(_ kinds: [GarmentCategory]) -> Bool { kinds.count > 3 }

    /// Oberkanten der Namen: jeder auf Höhe seines Teils, keiner über einem anderen, alle in der Fläche.
    static func labels(_ kinds: [GarmentCategory], height: CGFloat, hem: CGFloat = StagePlan.hem) -> [CGFloat] {
        let scale = height / tall(kinds, hem: hem), compact = isCompact(kinds)
        let blocks = kinds.map { block($0, compact: compact) }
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
        var limit = height
        for index in tops.indices.reversed() {
            tops[index] = max(min(tops[index], limit - blocks[index]), 0)
            limit = tops[index]
        }
        return tops
    }

    /// Fadenbögen hinter der Figur.
    static func arcs(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: -52, y: 108))
        path.addCurve(to: CGPoint(x: 32, y: 108), control1: CGPoint(x: -15, y: 89), control2: CGPoint(x: 2, y: 95))
        path.move(to: CGPoint(x: 175, y: 115))
        path.addCurve(to: CGPoint(x: 156, y: 227), control1: CGPoint(x: 245, y: 108), control2: CGPoint(x: 253, y: 210))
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
    static func tail(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem) -> Path {
        var path = Path()
        let needle = self.needle(kinds, hem: hem)
        guard kinds.contains(.shoes) else {
            let start = isDressOnly(kinds) ? CGPoint(x: 140, y: 414) : CGPoint(x: 137, y: hem - 26)
            path.move(to: start)
            path.addCurve(to: needle, control1: CGPoint(x: start.x + 23, y: start.y + 39), control2: CGPoint(x: 212, y: needle.y + 24))
            return path
        }
        path.move(to: CGPoint(x: 128, y: hem + 72))
        path.addCurve(to: needle, control1: CGPoint(x: 162, y: hem + 98), control2: CGPoint(x: 221, y: hem + 104))
        return path
    }

    static func needle(_ kinds: [GarmentCategory], hem: CGFloat = StagePlan.hem) -> CGPoint {
        if kinds.contains(.shoes) { return CGPoint(x: 261, y: hem + 82) }
        return CGPoint(x: 261, y: isDressOnly(kinds) ? 444 : hem + 2)
    }
}

/// Lässt am Bund weg, was vom Oberteil seitlich neben der Hose hervorstünde. Ärmel bleiben.
struct TuckShape: Shape {
    /// Lage des Oberteils an der Figur, schon umgerechnet.
    let frame: CGRect
    let scale: CGFloat

    func path(in rect: CGRect) -> Path {
        func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * scale - frame.minX, y: y * scale - frame.minY) }
        var path = Path()
        path.addRect(rect)
        for side in [CGFloat(-1), CGFloat(1)] {
            let middle = StagePlan.size.width / 2
            path.move(to: at(middle + side * 50, 240))
            path.addLine(to: at(middle + side * 50, 208))
            path.addCurve(to: at(middle + side * 58, 178), control1: at(middle + side * 50, 198), control2: at(middle + side * 56, 190))
            path.addLine(to: at(middle + side * 62, 178))
            path.addLine(to: at(middle + side * 62, 240))
            path.closeSubpath()
        }
        return path
    }
}

extension View {
    @ViewBuilder
    func tucked(_ on: Bool, frame: CGRect, scale: CGFloat) -> some View {
        if on { mask { TuckShape(frame: frame, scale: scale).fill(style: FillStyle(eoFill: true)) } } else { self }
    }
}

extension CGRect {
    func scaled(_ factor: CGFloat) -> CGRect { CGRect(x: minX * factor, y: minY * factor, width: width * factor, height: height * factor) }
}
