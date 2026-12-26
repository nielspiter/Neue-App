import SwiftUI

// Bildmotiv der App: der Fuchsbau im Querschnitt. Oben Himmel und Wiese, darunter Erde mit weichen Kammern, die durch Gänge
// verbunden sind. Alles, was das Kind findet, liegt in einer Kammer.

extension Color {
    static let burrowSky = adaptive(light: 0xEDF6FF, dark: 0x0C0F1C)
    static let earth = adaptive(light: 0xC9E6FF, dark: 0x1A2036)
    static let stone = adaptive(light: 0xA3D0F3, dark: 0x28304C)
    /// Boden und Wände einer Kammer.
    static let room = adaptive(light: 0xFFFFFF, dark: 0x2D3656)
    /// Schmaler Schatten unter der Kammerdecke.
    static let ceiling = adaptive(light: 0xE1F1FF, dark: 0x232B49)
    /// Bodenlinie in den Kammern.
    static let denFloor = adaptive(light: 0xA3D0F3, dark: 0x566391)
    static let grass = adaptive(light: 0x4FAE5B, dark: 0x2F7D46)
    static let grassDark = adaptive(light: 0x3C9449, dark: 0x24653A)
    static let moonlight = Color(uiColor: UIColor(rgb: 0xF4E9B8))
}

/// Graslinie: Höhe links, am höchsten Punkt und rechts (in Punkten von oben).
struct Hill {
    var left: CGFloat
    var top: CGFloat
    var right: CGFloat
    /// Lage des höchsten Punkts, 0 bis 1.
    var peak: CGFloat = 0.5

    func line(width: CGFloat) -> Path {
        var path = Path()
        let x = width * peak
        let rest = width - x
        path.move(to: CGPoint(x: 0, y: left))
        path.addCurve(to: CGPoint(x: x, y: top),
                      control1: CGPoint(x: x * 0.34, y: top + (left - top) * 0.45), control2: CGPoint(x: x * 0.66, y: top))
        path.addCurve(to: CGPoint(x: width, y: right),
                      control1: CGPoint(x: x + rest * 0.34, y: top), control2: CGPoint(x: x + rest * 0.66, y: top + (right - top) * 0.45))
        return path
    }

    /// Fläche unter der Linie bis `height`.
    func ground(in size: CGSize) -> Path {
        var path = line(width: size.width)
        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.addLine(to: CGPoint(x: 0, y: size.height))
        path.closeSubpath()
        return path
    }

    /// Fläche über der Linie.
    func sky(in size: CGSize) -> Path {
        var path = line(width: size.width)
        path.addLine(to: CGPoint(x: size.width, y: 0))
        path.addLine(to: .zero)
        path.closeSubpath()
        return path
    }

    /// Höhe der Wiese an der Stelle `x`.
    func height(at x: CGFloat, width: CGFloat) -> CGFloat {
        let u = width > 0 ? min(max(x / width, 0), 1) : 0
        func curve(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ t: CGFloat) -> CGFloat {
            let s = 1 - t
            let first = a * s * s * s + 3 * b * t * s * s
            return first + 3 * c * t * t * s + d * t * t * t
        }
        if u < peak { return curve(left, top + (left - top) * 0.45, top, top, u / peak) }
        return curve(top, top, top + (right - top) * 0.45, right, (u - peak) / (1 - peak))
    }

    func scaled(_ k: CGFloat) -> Hill { Hill(left: left * k, top: top * k, right: right * k, peak: peak) }
}

/// Die Erde unter der Graslinie als Form.
struct HillGround: Shape {
    let hill: Hill
    func path(in rect: CGRect) -> Path { hill.ground(in: rect.size) }
}

/// Fester, vorhersehbarer Zufall für die Zeichnungen: Jede Kammer sieht immer gleich aus.
struct DrawingRandom {
    private var state: Double

    init(_ seed: Int) { state = Double(seed) * 9301 + 7 }

    mutating func next() -> CGFloat {
        state = (state * 9301 + 49297).truncatingRemainder(dividingBy: 233_280)
        return CGFloat(state / 233_280)
    }
}

/// Maße einer Kammer. In jedem Verbindungspunkt laufen beide Bögen in dieselbe Richtung: Die Decke hat nirgends einen Knick.
struct ChamberLine {
    /// Größe der Rundungen.
    let k: CGFloat
    /// Linke Schulter, höchster Punkt der Decke, rechte Schulter.
    let left: CGPoint
    let middle: CGPoint
    let right: CGPoint
    /// Vom Verbindungspunkt zu den Griffen der Bögen.
    let leftHandle: CGSize
    let middleHandle: CGSize
    let rightHandle: CGSize

    init(seed: Int, size: CGSize) {
        var random = DrawingRandom(seed)
        let wobble = min(14, size.height * 0.09)
        var j: [CGFloat] = []
        for _ in 0..<7 { j.append((random.next() - 0.5) * wobble) }
        let w = size.width
        // Niedrige Kammern brauchen kleinere Rundungen, sonst knicken die Seiten ein.
        let k = min(52, size.height * 0.36, w * 0.4)
        let slope = max(-0.03, min(0.03, (j[5] - j[3]) * 0.004))
        let reach = w * 0.17
        self.k = k
        left = CGPoint(x: k * 0.55, y: k * 0.32)
        middle = CGPoint(x: w * 0.52, y: j[4] * 0.5)
        right = CGPoint(x: w - k * 0.5, y: k * 0.38)
        leftHandle = CGSize(width: k * 0.38, height: -k * 0.27)
        middleHandle = CGSize(width: reach, height: slope * reach)
        rightHandle = CGSize(width: k * 0.4, height: k * 0.3)
    }

    static func before(_ point: CGPoint, _ handle: CGSize) -> CGPoint {
        CGPoint(x: point.x - handle.width, y: point.y - handle.height)
    }

    static func after(_ point: CGPoint, _ handle: CGSize) -> CGPoint {
        CGPoint(x: point.x + handle.width, y: point.y + handle.height)
    }
}

/// Decke einer Kammer als Folge von Punkten, damit ein Gang weich in sie mündet.
struct ChamberRoof {
    private let points: [CGPoint]

    init(seed: Int, size: CGSize) {
        // Dieselben zwei Bögen wie in `ChamberShape`.
        let line = ChamberLine(seed: seed, size: size)
        let first = Self.curve(line.left, ChamberLine.after(line.left, line.leftHandle),
                               ChamberLine.before(line.middle, line.middleHandle), line.middle)
        let second = Self.curve(line.middle, ChamberLine.after(line.middle, line.middleHandle),
                                ChamberLine.before(line.right, line.rightHandle), line.right)
        points = first + second
    }

    var minX: CGFloat { points.first?.x ?? 0 }
    var maxX: CGFloat { points.last?.x ?? 0 }

    func y(at x: CGFloat) -> CGFloat {
        guard let first = points.first, let last = points.last else { return 0 }
        if x <= first.x { return first.y }
        for index in 1..<points.count {
            let a = points[index - 1]
            let b = points[index]
            guard x >= a.x, x <= b.x else { continue }
            let part = (x - a.x) / max(b.x - a.x, 0.001)
            return a.y + (b.y - a.y) * part
        }
        return last.y
    }

    /// Steigung der Decke an der Stelle `x`.
    func slope(at x: CGFloat) -> CGFloat { (y(at: x + 2) - y(at: x - 2)) / 4 }

    static func curve(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint, _ d: CGPoint) -> [CGPoint] {
        func mix(_ p: CGFloat, _ q: CGFloat, _ r: CGFloat, _ s: CGFloat, _ t: CGFloat) -> CGFloat {
            let u = 1 - t
            let first = u * u * u * p + 3 * t * u * u * q
            let second = 3 * t * t * u * r + t * t * t * s
            return first + second
        }
        return (0...48).map { step in
            let t = CGFloat(step) / 48
            return CGPoint(x: mix(a.x, b.x, c.x, d.x, t), y: mix(a.y, b.y, c.y, d.y, t))
        }
    }
}

/// Gang von oben in die Decke einer Kammer; das Feld der Form ist die Kammer selbst. Beide Enden laufen ohne Knick in die Kanten aus,
/// der schmale Schatten unter der Decke wird zur Mündung hin dünner.
struct RoomTunnelShape: Shape {
    /// Form der Kammer darunter.
    let seed: Int
    /// Mitte des Gangs, 0 bis 1.
    var place: CGFloat = 0.5
    var width: CGFloat = 42
    /// Kommt er aus einer Kammer (sonst von der Wiese)?
    var fromChamber = true
    /// Abstand zur Kammer darüber.
    static let gap: CGFloat = 20
    /// So weit reicht der Gang nach oben, unter Wiese oder Kammer.
    private static let reach: CGFloat = 34
    private static let flare: CGFloat = 18

    func path(in rect: CGRect) -> Path {
        guard rect.width > 1, rect.height > 1 else { return Path() }
        let roof = ChamberRoof(seed: seed, size: rect.size)
        let right = side(1, roof: roof, size: rect.size)
        var outline = side(-1, roof: roof, size: rect.size)
        outline.append(contentsOf: right.reversed())
        var path = Path()
        path.addLines(outline)
        path.closeSubpath()
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }

    /// Eine Wand von oben nach unten; `sign` -1 = links, 1 = rechts.
    private func side(_ sign: CGFloat, roof: ChamberRoof, size: CGSize) -> [CGPoint] {
        let wall = size.width * place + sign * width / 2
        let tip = wall + sign * Self.flare
        let tipY = roof.y(at: tip)
        let slope = roof.slope(at: tip)
        let above = fromChamber ? -Self.gap : -Self.reach
        let room = max(0, tipY - above)
        let lower = min(12, room * 0.5)
        let upper = min(9, room * 0.42)
        var points: [CGPoint] = []
        if fromChamber {
            points.append(CGPoint(x: tip, y: above - 1))
            points += ChamberRoof.curve(CGPoint(x: tip, y: above), CGPoint(x: wall + sign * Self.flare * 0.4, y: above),
                                        CGPoint(x: wall, y: above + upper * 0.35), CGPoint(x: wall, y: above + upper))
        } else {
            points.append(CGPoint(x: wall, y: above))
        }
        // Mündung: läuft in Richtung der Decke aus.
        let lead = sign * Self.flare * 0.55
        points += ChamberRoof.curve(CGPoint(x: wall, y: tipY - lower), CGPoint(x: wall, y: tipY - lower * 0.35),
                                    CGPoint(x: tip - lead, y: tipY - slope * lead), CGPoint(x: tip, y: tipY))
        // Unter der Decke weiter, bis zur Unterkante ihres Schattens (dort um 2 und 5 Punkt versetzt, siehe `ChamberBackground`).
        let out = min(max(tip + sign * 30, roof.minX + 3), roof.maxX - 3)
        let outY = roof.y(at: out - 2) + 5
        let outSlope = roof.slope(at: out - 2)
        let step = (out - tip) / 3
        points += ChamberRoof.curve(CGPoint(x: tip, y: tipY), CGPoint(x: tip + step, y: tipY + slope * step),
                                    CGPoint(x: out - step, y: outY - outSlope * step), CGPoint(x: out, y: outY))
        points.append(CGPoint(x: tip, y: tipY + 12))
        return points
    }
}

/// Weicher, leicht unregelmäßiger Hohlraum mit flachem Boden.
struct ChamberShape: Shape {
    var seed = 4

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard rect.width > 1, rect.height > 1 else { return path }
        let line = ChamberLine(seed: seed, size: rect.size)
        let w = rect.width, h = rect.height, k = line.k
        // So weit laufen die Wände vom Boden aus gerade nach oben.
        let wallLeft = (h - k - line.left.y) * 0.45
        let wallRight = (h - k - line.right.y) * 0.45
        path.move(to: CGPoint(x: k, y: h))
        path.addCurve(to: CGPoint(x: 0, y: h - k), control1: CGPoint(x: k * 0.4, y: h), control2: CGPoint(x: 0, y: h - k * 0.4))
        path.addCurve(to: line.left, control1: CGPoint(x: 0, y: h - k - wallLeft),
                      control2: ChamberLine.before(line.left, line.leftHandle))
        path.addCurve(to: line.middle, control1: ChamberLine.after(line.left, line.leftHandle),
                      control2: ChamberLine.before(line.middle, line.middleHandle))
        path.addCurve(to: line.right, control1: ChamberLine.after(line.middle, line.middleHandle),
                      control2: ChamberLine.before(line.right, line.rightHandle))
        path.addCurve(to: CGPoint(x: w, y: h - k), control1: ChamberLine.after(line.right, line.rightHandle),
                      control2: CGPoint(x: w, y: h - k - wallRight))
        path.addCurve(to: CGPoint(x: w - k, y: h), control1: CGPoint(x: w, y: h - k * 0.4), control2: CGPoint(x: w - k * 0.4, y: h))
        path.closeSubpath()
        return path.offsetBy(dx: rect.minX, dy: rect.minY)
    }
}

/// Senkrechter Gang; die Mündung weitet sich weich in die Kammer. `mouthTop` = auch oben ist eine Kammer.
struct TunnelShape: Shape {
    /// Mitte oben und unten (in Punkten von links im Feld).
    var from: CGFloat
    var to: CGFloat
    var width: CGFloat
    var mouthTop = false
    /// So weit ragt der Gang oben und unten in das, was er verbindet.
    static let overlap: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let h = width / 2
        let f = min(20, width * 0.4)
        let a = rect.minY, e = rect.maxY
        let y0 = a + Self.overlap, y1 = e - Self.overlap
        let m = (y0 + y1) / 2
        let top = mouthTop ? f : 0
        let x0 = rect.minX + from, x1 = rect.minX + to
        func p(_ px: CGFloat, _ py: CGFloat) -> CGPoint { CGPoint(x: px, y: py) }
        var path = Path()
        path.move(to: p(x0 - h - top, a))
        path.addCurve(to: p(x0 - h, y0 + f * 0.6), control1: p(x0 - h, a), control2: p(x0 - h, y0 + 4))
        path.addCurve(to: p(x1 - h, y1 - f * 0.8), control1: p(x0 - h, m), control2: p(x1 - h, m))
        path.addCurve(to: p(x1 - h - f, e), control1: p(x1 - h, y1), control2: p(x1 - h - 4, e))
        path.addLine(to: p(x1 + h + f, e))
        path.addCurve(to: p(x1 + h, y1 - f * 0.8), control1: p(x1 + h + 4, e), control2: p(x1 + h, y1))
        path.addCurve(to: p(x0 + h, y0 + f * 0.6), control1: p(x1 + h, m), control2: p(x0 + h, m))
        path.addCurve(to: p(x0 + h + top, a), control1: p(x0 + h, y0 + 4), control2: p(x0 + h, a))
        path.closeSubpath()
        return path
    }
}

/// Hintergrund einer Kammer: heller Raum, unter der Decke ein schmaler Schatten.
struct ChamberBackground: View {
    var seed = 4

    var body: some View {
        ZStack {
            ChamberShape(seed: seed).fill(Color.ceiling)
            ChamberShape(seed: seed).fill(Color.room).offset(x: 2, y: 5)
        }
        .clipShape(ChamberShape(seed: seed))
        .accessibilityHidden(true)
    }
}

/// Gang zwischen zwei Kammern oder von der Wiese in eine Kammer.
struct Tunnel: View {
    var width: CGFloat = 42
    /// Abstand zwischen dem, was er verbindet.
    let gap: CGFloat
    var mouthTop = true
    /// Verschiebt die obere Öffnung nach links (negativ) oder rechts.
    var lean: CGFloat = 0

    var body: some View {
        let field = width + 48 + 2 * abs(lean)
        // Dieselbe Farbe wie die Kammern: Gang und Raum sind ein Hohlraum, ohne sichtbare Kante an der Mündung.
        TunnelShape(from: field / 2 + lean, to: field / 2, width: width, mouthTop: mouthTop)
            .fill(Color.room)
            .frame(width: field, height: gap + 2 * TunnelShape.overlap)
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }
}

/// Wiese im Querschnitt: Graslinie, Halme, darunter Erde. Der Himmel bleibt durchsichtig.
struct Meadow: View {
    let hill: Hill
    /// Halme an diesen Stellen (0 bis 1).
    var tufts: [CGFloat] = [0.06, 0.12, 0.86, 0.93]
    /// Erde unter der Linie, Himmel darüber (als feste Kante, unter der eine Seite durchrollt) oder nur das Gras.
    enum Fill { case earth, sky, none }
    var fill = Fill.earth
    /// Beim Wechsel zwischen hell und dunkel neu zeichnen.
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let _ = scheme
        Canvas { context, size in
            switch fill {
            case .sky:
                context.fill(hill.sky(in: size), with: .color(.burrowSky))
            case .earth:
                context.fill(hill.ground(in: size), with: .color(.earth))
            case .none:
                break
            }
            context.stroke(hill.line(width: size.width), with: .color(.grass), style: StrokeStyle(lineWidth: 7, lineCap: .square))
            for (index, tuft) in tufts.enumerated() { drawTuft(context, x: size.width * tuft, width: size.width, seed: index + 3) }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private func drawTuft(_ context: GraphicsContext, x: CGFloat, width: CGFloat, seed: Int) {
        var random = DrawingRandom(seed)
        let y = hill.height(at: x, width: width) - 1
        for blade in 0..<5 {
            let step = CGFloat(blade - 2)
            let dx = step * 3.2 + random.next() * 2
            let height = 12 * (0.6 + random.next() * 0.6)
            let lean = step * 2.4 + (random.next() - 0.5) * 4
            var path = Path()
            path.move(to: CGPoint(x: x + dx - 1.5, y: y + 2))
            path.addQuadCurve(to: CGPoint(x: x + dx + lean, y: y - height), control: CGPoint(x: x + dx + lean * 0.2, y: y - height * 0.5))
            path.addQuadCurve(to: CGPoint(x: x + dx + 1.6, y: y + 2), control: CGPoint(x: x + dx + lean * 0.4 + 1.5, y: y - height * 0.4))
            path.closeSubpath()
            context.fill(path, with: .color(blade.isMultiple(of: 2) ? .grass : .grassDark))
        }
    }
}

/// Der Mond über dem schlafenden Bau.
struct Moon: View {
    var size: CGFloat = 40

    var body: some View {
        Canvas { context, area in
            let k = area.width / 44
            var path = Path()
            path.addArc(center: CGPoint(x: 23 * k, y: 22 * k), radius: 19 * k, startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)
            context.clip(to: path)
            var night = Path(CGRect(origin: .zero, size: area))
            night.addEllipse(in: CGRect(x: 25 * k, y: 0, width: 31 * k, height: 31 * k))
            context.fill(night, with: .color(.moonlight), style: FillStyle(eoFill: true))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

extension View {
    /// Der Gang nach oben, für eine Kammer mit derselben `seed`: 20 Punkt darüber liegt die nächste Kammer oder die Wiese.
    func tunnelUp(seed: Int, place: CGFloat = 0.5, width: CGFloat = 42, fromChamber: Bool = true) -> some View {
        overlay {
            // Dieselbe Farbe wie die Kammern: Gang und Raum sind ein Hohlraum.
            RoomTunnelShape(seed: seed, place: place, width: width, fromChamber: fromChamber)
                .fill(Color.room)
                .accessibilityHidden(true)
                .allowsHitTesting(false)
        }
    }

    /// Legt den Inhalt in eine Kammer.
    func chamber(seed: Int = 4) -> some View {
        background { ChamberBackground(seed: seed) }
    }
}

/// Seite im Bau: Kopfzeile am Himmel, darunter die Wiese als feste Kante, unter der der Inhalt durch die Erde rollt.
struct BurrowPage<Header: View, Content: View>: View {
    /// Bildschirmfotos: ans Ende springen.
    var showsEnd = false
    @ViewBuilder var header: Header
    @ViewBuilder var content: Content

    static var hill: Hill { Hill(left: 26, top: 8, right: 26) }

    var body: some View {
        VStack(spacing: 0) {
            header
                .frame(maxWidth: .infinity)
                // Bei sehr großer Schrift reicht der Kopf über die Mitte: Auch dort bleibt er Himmel, ohne blauen Streifen über der Wiese.
                .background(Color.burrowSky)
                .zIndex(1)
            ZStack(alignment: .top) {
                ScrollViewReader { proxy in
                    ScrollView {
                        content
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, 12)
                            .padding(.top, 44)
                            .padding(.bottom, 28)
                            .id("page")
                    }
                    .scrollIndicators(.hidden)
                    .onAppear { if showsEnd { jump(proxy) } }
                }
                .background(Color.earth)
                Meadow(hill: Self.hill, fill: .sky).frame(height: 34)
            }
        }
        .background { SkyAndEarth() }
    }

    private func jump(_ proxy: ScrollViewProxy) {
        Task { @MainActor in
            for _ in 0..<4 {
                try? await Task.sleep(nanoseconds: 400_000_000)
                proxy.scrollTo("page", anchor: .bottom)
            }
        }
    }
}

/// Hintergrund hinter Uhr und unterem Rand: oben Himmel, unten Erde.
struct SkyAndEarth: View {
    var body: some View {
        VStack(spacing: 0) {
            Color.burrowSky
            Color.earth
        }
        .ignoresSafeArea()
    }
}

/// Knöpfe am unteren Rand: Der Inhalt läuft weich darunter aus, ohne harte Kante.
struct EarthFooter<Content: View>: View {
    var spacing: CGFloat = 4
    /// Höhe des weichen Rands.
    var fade: CGFloat = 24
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: spacing) { content }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity)
            .background(Color.earth.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) {
                LinearGradient(colors: [Color.earth.opacity(0), Color.earth], startPoint: .top, endPoint: .bottom)
                    .frame(height: fade)
                    .offset(y: -fade)
                    .allowsHitTesting(false)
            }
    }
}

/// Blöcke untereinander wie in einem `VStack`. Was beim Öffnen an der Knopfleiste angeschnitten wäre, rutscht ganz darunter:
/// Über den Knöpfen steht nie eine halbe Zeile. Ein Block, der höher ist als der Platz selbst, bleibt, wo er ist.
struct FoldStack: Layout {
    /// Bis hierhin (von der eigenen Oberkante) ist beim Öffnen alles zu sehen; `nil` = kein Umbruch.
    var fold: CGFloat?
    var spacing: CGFloat = 16

    /// Höhe des weichen Rands über der Knopfleiste.
    static let fade: CGFloat = 24

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: arrange(width: width, subviews: subviews).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = arrange(width: bounds.width, subviews: subviews).tops
        let offer = ProposedViewSize(width: bounds.width, height: nil)
        for (index, top) in tops.enumerated() {
            let point = CGPoint(x: bounds.minX, y: bounds.minY + top)
            subviews[index].place(at: point, anchor: .topLeading, proposal: offer)
        }
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> (tops: [CGFloat], height: CGFloat) {
        let offer = ProposedViewSize(width: width, height: nil)
        let heights = subviews.map { $0.sizeThatFits(offer).height }
        let tops = Self.tops(heights: heights, spacing: spacing, fold: fold)
        guard let top = tops.last, let height = heights.last else { return ([], 0) }
        return (tops, top + height)
    }

    /// Oberkante jedes Blocks.
    static func tops(heights: [CGFloat], spacing: CGFloat, fold: CGFloat?) -> [CGFloat] {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Auch ein Block, der erst im weichen Rand beginnt, stünde angeschnitten da.
            if let fold, y < fold + fade, y + height > fold, height <= fold { y = fold + fade }
            tops.append(y)
            y += height + spacing
        }
        return tops
    }
}

/// Blöcke in einer Kammer. Passt beim Öffnen nicht alles über die Knopfleiste, schließt die Kammer dort sauber mit ihrem Boden,
/// und der Rest liegt in einer zweiten Kammer darunter, durch einen Gang verbunden.
struct FoldRooms<Content: View>: View {
    let seed: Int
    /// Bis hierhin (von der eigenen Oberkante) reicht die erste Kammer; `nil` = eine einzige Kammer.
    var fold: CGFloat?
    var spacing: CGFloat = 16
    var top: CGFloat = 32
    var bottom: CGFloat = 24
    /// Führt oben ein Gang in die Kammer darüber?
    var hasTunnel = true
    @ViewBuilder var content: Content

    var body: some View {
        FoldRoomsLayout(fold: fold, spacing: spacing, top: top, bottom: bottom) {
            // Zuerst die zwei Kammern selbst: die zweite (ohne Umbruch bleibt sie leer), dann die erste.
            ChamberBackground(seed: seed).tunnelUp(seed: seed)
            ZStack {
                if hasTunnel {
                    ChamberBackground(seed: seed).tunnelUp(seed: seed)
                } else {
                    ChamberBackground(seed: seed)
                }
            }
            content
        }
    }
}

/// Anordnung für `FoldRooms`: Die ersten zwei Teile sind die Kammern, dann kommen die Blöcke.
struct FoldRoomsLayout: Layout {
    var fold: CGFloat?
    var spacing: CGFloat
    var top: CGFloat
    var bottom: CGFloat
    var side: CGFloat = 30

    struct Plan: Equatable {
        /// Oberkante jedes Blocks.
        var tops: [CGFloat]
        var firstHeight: CGFloat
        /// Oberkante und Höhe der zweiten Kammer, falls nötig.
        var secondTop: CGFloat?
        var secondHeight: CGFloat = 0
        var height: CGFloat { (secondTop ?? 0) + (secondTop == nil ? firstHeight : secondHeight) }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: plan(width: width, subviews: subviews).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count >= 2 else { return }
        let places = plan(width: bounds.width, subviews: subviews)
        let first = ProposedViewSize(width: bounds.width, height: places.firstHeight)
        let isSplit = places.secondTop != nil
        let second = isSplit ? ProposedViewSize(width: bounds.width, height: places.secondHeight) : ProposedViewSize.zero
        let secondPoint = CGPoint(x: bounds.minX, y: bounds.minY + (places.secondTop ?? 0))
        subviews[0].place(at: secondPoint, anchor: .topLeading, proposal: second)
        subviews[1].place(at: bounds.origin, anchor: .topLeading, proposal: first)
        let offer = ProposedViewSize(width: bounds.width - 2 * side, height: nil)
        for (index, y) in places.tops.enumerated() {
            let point = CGPoint(x: bounds.minX + side, y: bounds.minY + y)
            subviews[index + 2].place(at: point, anchor: .topLeading, proposal: offer)
        }
    }

    private func plan(width: CGFloat, subviews: Subviews) -> Plan {
        let offer = ProposedViewSize(width: max(0, width - 2 * side), height: nil)
        let heights = subviews.dropFirst(2).map { $0.sizeThatFits(offer).height }
        return Self.plan(heights: heights, spacing: spacing, fold: fold, top: top, bottom: bottom)
    }

    static func plan(heights: [CGFloat], spacing: CGFloat, fold: CGFloat?, top: CGFloat, bottom: CGFloat) -> Plan {
        let limit = fold.map { $0 - top - bottom }
        let raw = FoldStack.tops(heights: heights, spacing: spacing, fold: limit)
        var tops = raw.map { $0 + top }
        guard let lastTop = tops.last, let lastHeight = heights.last else { return Plan(tops: [], firstHeight: top + bottom) }
        // Der erste Block, der unter die Knopfleiste gerutscht ist, eröffnet die zweite Kammer.
        let split = raw.indices.dropFirst().first { raw[$0] > raw[$0 - 1] + heights[$0 - 1] + spacing + 0.5 }
        guard let split, let fold else { return Plan(tops: tops, firstHeight: lastTop + lastHeight + bottom) }
        let firstHeight = max(fold, tops[split - 1] + heights[split - 1] + bottom)
        let secondTop = firstHeight + RoomTunnelShape.gap
        let shift = secondTop + top - tops[split]
        for index in split..<tops.count { tops[index] += shift }
        let end = tops[tops.count - 1] + lastHeight + bottom
        return Plan(tops: tops, firstHeight: firstHeight, secondTop: secondTop, secondHeight: end - secondTop)
    }
}

/// Bühne auf der Wiese: `content` steht mit den Füßen auf dem Gras.
struct HillStage<Content: View>: View {
    let height: CGFloat
    var tufts: [CGFloat] = [0.06, 0.12, 0.86, 0.93]
    @ViewBuilder var content: Content

    /// Abstand der höchsten Stelle der Wiese vom unteren Rand der Bühne.
    static var depth: CGFloat { 40 }

    var body: some View {
        ZStack(alignment: .bottom) {
            Meadow(hill: Hill(left: height - Self.depth + 14, top: height - Self.depth, right: height - Self.depth + 16), tufts: tufts)
            content
                .frame(maxWidth: .infinity)
                .padding(.bottom, Self.depth - 5)
        }
        .frame(height: height)
        .background(Color.burrowSky)
    }
}

/// Nachricht des Fuchses: Er ist auf der Wiese (Haltung je nach Lage), darunter die Kammer mit Überschrift und Text, unten die Knöpfe.
struct MessagePage<Top: View, Extra: View, Buttons: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var message: String?
    /// Was der Fuchs tut: sitzen und fragen, winken, schnüffeln, springen.
    var pose = FoxView.Pose.sit
    /// Anteil der Höhe, auf dem der Fuchs steht.
    var stand: CGFloat = 0.4
    /// Fund, den der Fuchs auf dem Kopf trägt.
    var carries: UIImage?
    /// Gesicht des Fuchses; `nil` = passend zur Haltung.
    var mood: FoxView.Mood?
    @ViewBuilder var top: Top
    @ViewBuilder var extra: Extra
    @ViewBuilder var buttons: Buttons

    var body: some View {
        GeometryReader { proxy in
            let stage = proxy.size.height * (typeSize.isAccessibilitySize ? 0.24 : stand) + HillStage<EmptyView>.depth
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 14) {
                        HillStage(height: stage) { fox(stage) }
                        words
                            .padding(.horizontal, 12)
                    }
                    .padding(.bottom, 28)
                    .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -400) }
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .background(Color.earth)
                EarthFooter { buttons }
            }
            .topBar(.burrowSky)
            .overlay(alignment: .top) { top }
        }
        .background { SkyAndEarth() }
    }

    private func fox(_ stage: CGFloat) -> some View {
        let room = stage - HillStage<EmptyView>.depth - 8
        let box = pose.box
        let width = min(300, max(80, room / 1.3 * box.width / box.height))
        return FoxView(pose: pose, width: width, look: look, mood: mood)
            .padding(.bottom, -width * (pose.foot - 1) / box.width)
            .overlay(alignment: .topLeading) {
                // Der Fund liegt auf dem Kopf des sitzenden Fuchses.
                if let carries {
                    StickerImage(image: carries, size: width * 0.32, tilt: -6)
                        .position(x: width * 0.55, y: width * 0.055)
                }
            }
    }

    private var look: CGPoint {
        switch pose {
        case .sit: return CGPoint(x: 0.6, y: -0.5)
        case .leap, .sniff: return CGPoint(x: 1, y: -0.2)
        default: return CGPoint(x: 0, y: 0.1)
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.fox(.largeTitle, .heavy))
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let message {
                Text(message)
                    .font(.fox(.title3, .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            extra
        }
        .foregroundStyle(Color.foxInk)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 30)
        .padding(.top, 34)
        .padding(.bottom, 32)
        .chamber(seed: 3)
    }
}

/// Kurze Nachricht im Bau: Alles ist eine große Kammer. Oben steht der Text, unten auf dem Boden der Fuchs neben seiner Laterne.
/// Für Seiten, auf denen nichts Langes zu lesen ist.
struct DenPage<Top: View, Extra: View, Buttons: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var message: String?
    var pose = FoxView.Pose.sit
    var mood: FoxView.Mood?
    @ViewBuilder var top: Top
    @ViewBuilder var extra: Extra
    @ViewBuilder var buttons: Buttons

    var body: some View {
        VStack(spacing: 0) {
            top
            GeometryReader { area in
                ScrollView {
                    VStack(spacing: 0) {
                        words
                        Spacer(minLength: 28)
                        scene(width: area.size.width)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 38)
                    .padding(.bottom, 34)
                    .frame(minHeight: max(0, area.size.height - 32))
                    .chamber(seed: 6)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .padding(.bottom, 24)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
            }
            EarthFooter { buttons }
        }
        .background(Color.earth.ignoresSafeArea())
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.fox(.largeTitle, .heavy))
                .minimumScaleFactor(0.6)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let message {
                Text(message)
                    .font(.fox(.title3, .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            }
            extra
        }
        .foregroundStyle(Color.foxInk)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func scene(width: CGFloat) -> some View {
        let big = typeSize.isAccessibilitySize
        let fox = min(big ? 110 : 210, max(90, width - 180))
        let sink = pose.foot * fox / pose.box.width
        return VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 8) {
                DenDrawing(parts: DenArt.lantern, width: big ? 48 : 72)
                Spacer(minLength: 0)
                FoxView(pose: pose, width: fox, look: CGPoint(x: -0.4, y: -0.6), mood: mood)
                    .padding(.bottom, -sink)
            }
            .padding(.horizontal, 8)
            DenFloor()
        }
    }
}

/// Schluss für heute: Der Fuchs schläft eingerollt in seiner Kammer, draußen ist Nacht.
struct SleepPage<Buttons: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let message: String
    @ViewBuilder var buttons: Buttons

    var body: some View {
        GeometryReader { proxy in
            let big = typeSize.isAccessibilitySize
            let sky = proxy.size.height * (big ? 0.12 : 0.2)
            let chamber = min(214, proxy.size.height * 0.28)
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 0) {
                        HillStage(height: sky + HillStage<EmptyView>.depth, tufts: [0.06, 0.84, 0.92]) {
                            Moon(size: 54)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                .padding(.trailing, 40)
                                .padding(.top, 16)
                        }
                        FoxView(pose: .curl, width: chamber * 1.16)
                            .padding(.bottom, 8)
                            .frame(maxWidth: .infinity)
                            .frame(height: chamber, alignment: .bottom)
                            .chamber(seed: 4)
                            .padding(.horizontal, 12)
                            .padding(.top, 40)
                            .overlay(alignment: .top) {
                                // Reicht bis über die Graslinie und mündet weich in die Kammer.
                                Tunnel(width: 54, gap: 40 + HillStage<EmptyView>.depth - 9, mouthTop: false, lean: -36)
                                    .offset(y: -(HillStage<EmptyView>.depth + 3))
                            }
                        VStack(spacing: 10) {
                            Text(title)
                                .font(.fox(.largeTitle, .heavy))
                                .fixedSize(horizontal: false, vertical: true)
                                .accessibilityAddTraits(.isHeader)
                            Text(message)
                                .font(.fox(.title3, .semibold))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .foregroundStyle(Color.foxInk)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 28)
                    }
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize)
                .background(Color.earth)
                EarthFooter { buttons }
            }
            .topBar(.burrowSky)
        }
        .background { SkyAndEarth() }
        // Schläft der Fuchs, ist es immer Nacht.
        .preferredColorScheme(.dark)
    }
}
