import SwiftUI

/// Weg einer Straße als feine Punktfolge: So lassen sich Markierungen, Ziellinie und Auto auf den Punkt genau setzen.
struct RoadTrack: Equatable, Sendable {
    enum Segment: Equatable, Sendable {
        case line(CGPoint)
        case curve(CGPoint, CGPoint, CGPoint)
        /// Kreisbogen: Mitte, Radius, Winkel in Grad (0 = rechts, 90 = unten), von … bis.
        case arc(CGPoint, CGFloat, CGFloat, CGFloat)
    }

    let points: [CGPoint]
    private let run: [CGFloat]
    var length: CGFloat { run.last ?? 0 }

    init(start: CGPoint, _ segments: [Segment], mirroredIn width: CGFloat? = nil) {
        var list = [start]
        for s in segments {
            let from = list[list.count - 1]
            switch s {
            case .line(let to):
                let n = max(1, Int(hypot(to.x - from.x, to.y - from.y) / 6))
                for i in 1...n {
                    let t = CGFloat(i) / CGFloat(n)
                    list.append(CGPoint(x: from.x + (to.x - from.x) * t, y: from.y + (to.y - from.y) * t))
                }
            case .curve(let a, let b, let to):
                for i in 1...80 { list.append(Self.cubic(from, a, b, to, CGFloat(i) / 80)) }
            case .arc(let c, let r, let a, let b):
                for i in 1...60 {
                    let w = (a + (b - a) * CGFloat(i) / 60) * .pi / 180
                    list.append(CGPoint(x: c.x + r * cos(w), y: c.y + r * sin(w)))
                }
            }
        }
        if let width { list = list.map { CGPoint(x: width - $0.x, y: $0.y) } }
        points = list
        var sum: CGFloat = 0
        var acc: [CGFloat] = [0]
        for i in 1..<max(2, list.count) where i < list.count {
            sum += hypot(list[i].x - list[i - 1].x, list[i].y - list[i - 1].y)
            acc.append(sum)
        }
        run = acc
    }

    private static func cubic(_ p: CGPoint, _ a: CGPoint, _ b: CGPoint, _ q: CGPoint, _ t: CGFloat) -> CGPoint {
        let u: CGFloat = 1 - t
        let k0: CGFloat = u * u * u, k1: CGFloat = 3 * u * u * t, k2: CGFloat = 3 * u * t * t, k3: CGFloat = t * t * t
        let x: CGFloat = p.x * k0 + a.x * k1 + b.x * k2 + q.x * k3
        let y: CGFloat = p.y * k0 + a.y * k1 + b.y * k2 + q.y * k3
        return CGPoint(x: x, y: y)
    }

    /// Punkt nach `s` pt Weg.
    func point(_ s: CGFloat) -> CGPoint {
        let d = min(max(0, s), length)
        guard let i = run.firstIndex(where: { $0 >= d }), i > 0 else { return points[0] }
        let part = run[i] - run[i - 1]
        let t = part > 0 ? (d - run[i - 1]) / part : 0
        let a = points[i - 1], b = points[i]
        return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    /// Fahrtrichtung an dieser Stelle.
    func angle(_ s: CGFloat) -> CGFloat {
        let a = point(s - 2), b = point(s + 2)
        return atan2(b.y - a.y, b.x - a.x)
    }

    func path(_ from: CGFloat, _ to: CGFloat) -> Path {
        var p = Path()
        guard to > from else { return p }
        p.move(to: point(from))
        for (i, r) in run.enumerated() where r > from && r < to { p.addLine(to: points[i]) }
        p.addLine(to: point(to))
        return p
    }

    var whole: Path {
        var p = Path()
        p.addLines(points)
        return p
    }
}

/// Verlauf der Etappe auf einer Fläche von 393 × 430 pt, mit dem Platz für die Zahl. Jeden Tag ein anderer.
struct RoadForm: Equatable, Sendable {
    enum Place: Sendable { case left, right, middle }
    let track: RoadTrack
    /// Erste und letzte Markierung als Anteil des Wegs.
    let first: CGFloat
    let last: CGFloat
    let height: CGFloat
    let width: CGFloat
    let place: Place
    /// Oberkante der Zahl.
    let numberY: CGFloat

    static let designWidth: CGFloat = 393

    static let all: [RoadForm] = [snake(false), bend(false), hollow, snake(true), bend(true)]

    /// Form einer Etappe, den ganzen Tag dieselbe.
    static func of(stage: Int) -> RoadForm { all[max(0, stage - 1) % all.count] }

    private static func snake(_ mirrored: Bool) -> RoadForm {
        let track = RoadTrack(start: CGPoint(x: -60, y: 384), [
            .line(CGPoint(x: 60, y: 384)),
            .curve(CGPoint(x: 236, y: 384), CGPoint(x: 176, y: 128), CGPoint(x: 330, y: 128)),
            .line(CGPoint(x: 460, y: 128))
        ], mirroredIn: mirrored ? designWidth : nil)
        return RoadForm(track: track, first: 0.19, last: 0.805, height: 430, width: 88, place: mirrored ? .right : .left, numberY: 58)
    }

    private static func bend(_ mirrored: Bool) -> RoadForm {
        let track = RoadTrack(start: CGPoint(x: -60, y: 366), [
            .line(CGPoint(x: 199, y: 366)),
            .arc(CGPoint(x: 199, y: 225), 141, 90, -90),
            .line(CGPoint(x: -60, y: 84))
        ], mirroredIn: mirrored ? designWidth : nil)
        return RoadForm(track: track, first: 0.1, last: 0.868, height: 430, width: 88, place: mirrored ? .right : .left, numberY: 174)
    }

    /// Mulde: Die Ziellinie liegt auf dem geraden Stück, nie in der Kurve.
    private static let hollow: RoadForm = {
        let track = RoadTrack(start: CGPoint(x: -60, y: 84), [
            .line(CGPoint(x: 4, y: 84)),
            .arc(CGPoint(x: 4, y: 146), 62, -90, 0),
            .line(CGPoint(x: 66, y: 246)),
            .arc(CGPoint(x: 196.5, y: 246), 130.5, 180, 0),
            .line(CGPoint(x: 327, y: 146)),
            .arc(CGPoint(x: 389, y: 146), 62, 180, 270),
            .line(CGPoint(x: 460, y: 84))
        ])
        return RoadForm(track: track, first: 0.085, last: 0.765, height: 430, width: 88, place: .middle, numberY: 112)
    }()

    /// Flach, für sehr große Schrift: Der Zähler steht dort über der Straße, darum braucht sie keinen Platz für die Zahl.
    static let large: RoadForm = {
        let track = RoadTrack(start: CGPoint(x: -60, y: 150), [
            .line(CGPoint(x: 40, y: 150)),
            .curve(CGPoint(x: 180, y: 150), CGPoint(x: 190, y: 58), CGPoint(x: 330, y: 58)),
            .line(CGPoint(x: 460, y: 58))
        ])
        return RoadForm(track: track, first: 0.17, last: 0.755, height: 200, width: 84, place: .left, numberY: 0)
    }()

    /// Ausschnitt auf der ersten Seite.
    static let welcome = RoadForm(track: RoadTrack(start: CGPoint(x: -120, y: 318), [.line(CGPoint(x: 520, y: 198))]),
                                  first: 0.04, last: 0.98, height: 404, width: 206, place: .left, numberY: 0)

    /// Ziellinie am Ende einer Etappe.
    static let goal = RoadForm(track: RoadTrack(start: CGPoint(x: -120, y: 247), [
        .curve(CGPoint(x: 60, y: 247), CGPoint(x: 190, y: 145), CGPoint(x: 520, y: 123))
    ]), first: 0.02, last: 0.52, height: 325, width: 150, place: .left, numberY: 0)
}

/// Das Markenzeichen: die Etappe als Straße. Eine Markierung = eine Frage, das gelbe Auto fährt rechts und steht hinter der
/// letzten Antwort; am Ende liegt die Ziellinie. Alles wird aus `done` gezeichnet, darum lässt sich die Fahrt animieren.
struct RoadView: View, Animatable {
    let form: RoadForm
    let marks: Int
    /// Beantwortete Fragen.
    var done: Double
    var showsFinish = true
    /// Abstand der Ziellinie hinter der letzten Markierung, in Teilungen.
    var finishGap: CGFloat = 0.62
    /// Auto an einer festen Stelle (Anteil des Wegs) statt hinter der letzten Antwort.
    var carAt: Double?
    var carScale: CGFloat?
    var label = ""

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(done, carAt ?? 0) }
        set {
            done = newValue.first
            if carAt != nil { carAt = newValue.second }
        }
    }

    var body: some View {
        Canvas { base, size in
            var ctx = base
            let k = size.width / RoadForm.designWidth
            ctx.scaleBy(x: k, y: k)
            drawRoad(ctx)
            drawMarks(ctx)
            if showsFinish { drawFinish(ctx) }
            drawCar(ctx)
        }
        .aspectRatio(RoadForm.designWidth / form.height, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityHidden(label.isEmpty)
    }

    /// Wo das Auto steht (Weg in pt): vor der ersten, sonst hinter der letzten beantworteten Markierung.
    static func carPosition(form: RoadForm, marks: Int, done: Double) -> CGFloat {
        let step = form.track.length * (form.last - form.first) / CGFloat(max(1, marks))
        let d = CGFloat(min(max(0, done), Double(marks)))
        return form.track.length * form.first + step * (d - 0.1 * max(0, 1 - d))
    }

    private var step: CGFloat { form.track.length * (form.last - form.first) / CGFloat(max(1, marks)) }

    private func drawRoad(_ ctx: GraphicsContext) {
        let w = form.width, edge = w * 0.07, line = max(1.3, w * 0.022)
        let whole = form.track.whole
        ctx.stroke(whole, with: .color(Palette.asphalt), lineWidth: w)
        ctx.stroke(whole, with: .color(.white.opacity(0.85)), lineWidth: w - 2 * edge)
        ctx.stroke(whole, with: .color(Palette.asphalt), lineWidth: w - 2 * edge - 2 * line)
    }

    private func drawMarks(_ ctx: GraphicsContext) {
        let start = form.track.length * form.first
        for i in 0..<max(1, marks) {
            let a = start + step * (CGFloat(i) + 0.22)
            let passed = Double(i) + 0.5 <= done
            ctx.stroke(form.track.path(a, a + step * 0.56), with: .color(passed ? Palette.marker : .white),
                       lineWidth: form.width * (passed ? 0.075 : 0.055))
        }
    }

    /// Schachbrett quer über die ganze Fahrbahn.
    private func drawFinish(_ base: GraphicsContext) {
        var ctx = base
        let s = form.track.length * form.last + step * finishGap
        let p = form.track.point(s)
        ctx.translateBy(x: p.x, y: p.y)
        ctx.rotate(by: .radians(Double(form.track.angle(s))))
        let cell = form.width / 10
        for row in 0..<10 {
            for column in 0..<3 {
                let r = CGRect(x: (CGFloat(column) - 1.5) * cell, y: -form.width / 2 + CGFloat(row) * cell, width: cell + 0.2, height: cell + 0.2)
                ctx.fill(Path(r), with: .color((row + column) % 2 == 0 ? Palette.signInk : .white))
            }
        }
    }

    private func drawCar(_ ctx: GraphicsContext) {
        let s = carAt.map { form.track.length * CGFloat($0) } ?? Self.carPosition(form: form, marks: marks, done: done)
        let p = form.track.point(s), a = form.track.angle(s)
        // Mitte der rechten Fahrspur, mit Abstand zur Randlinie.
        let side = form.width * (form.width > 100 ? 0.222 : 0.216)
        let at = CGPoint(x: p.x - sin(a) * side, y: p.y + cos(a) * side)
        CarArt.draw(ctx, at: at, angle: Double(a), scale: carScale ?? form.width / 88 * 0.82)
    }
}

/// Ein Auto von oben, 54 × 26 um den Nullpunkt, fährt nach rechts.
enum CarArt {
    static let blue = Color(hex: 0x5B9DF5)
    static let grey = Color(hex: 0xC9CED5)

    static func draw(_ base: GraphicsContext, at p: CGPoint, angle: Double, scale: CGFloat, color: Color = Palette.marker, blinksLeft: Bool = false) {
        var ctx = base
        ctx.translateBy(x: p.x, y: p.y)
        ctx.rotate(by: .radians(angle))
        ctx.scaleBy(x: scale, y: scale)
        ctx.fill(shadow, with: .color(.black.opacity(0.22)))
        ctx.fill(mirrors, with: .color(color))
        ctx.fill(shell, with: .color(color))
        ctx.fill(glass, with: .color(Color(hex: 0x23272D)))
        ctx.stroke(bonnet, with: .color(.black.opacity(0.16)), lineWidth: 0.9)
        ctx.fill(lamps, with: .color(.white.opacity(0.95)))
        ctx.fill(tail, with: .color(Color(hex: 0xD7262B)))
        guard blinksLeft else { return }
        for x in [22.0, -25.0] {
            let c = CGPoint(x: x, y: -11)
            ctx.fill(circle(c, 6), with: .color(Color(hex: 0xFF8A00).opacity(0.28)))
            ctx.fill(circle(c, 3), with: .color(Color(hex: 0xFF8A00)))
        }
    }

    private static func circle(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }

    private static func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

    /// Zeichnet eine Hälfte und ihr Spiegelbild.
    private static func both(_ build: (inout Path, CGFloat) -> Void) -> Path {
        var p = Path()
        build(&p, 1)
        build(&p, -1)
        return p
    }

    private static let shadow = Path(roundedRect: CGRect(x: -28.5, y: -11.3, width: 54.5, height: 27), cornerRadius: 8)

    private static let shell = Path { p in
        p.move(to: pt(-23, -13)); p.addLine(to: pt(17, -13))
        p.addQuadCurve(to: pt(27, 0), control: pt(26.5, -11.5))
        p.addQuadCurve(to: pt(17, 13), control: pt(26.5, 11.5))
        p.addLine(to: pt(-23, 13))
        p.addQuadCurve(to: pt(-27, 8), control: pt(-27, 12.3))
        p.addLine(to: pt(-27, -8))
        p.addQuadCurve(to: pt(-23, -13), control: pt(-27, -12.3))
        p.closeSubpath()
    }

    private static let mirrors = both { p, m in
        p.move(to: pt(6, -13 * m)); p.addLine(to: pt(2.5, -16.3 * m)); p.addLine(to: pt(-0.5, -16.3 * m)); p.addLine(to: pt(1.5, -12.7 * m))
        p.closeSubpath()
    }

    private static let glass: Path = {
        var p = both { p, m in
            p.move(to: pt(1.5, -10.9 * m)); p.addLine(to: pt(-13, -10.9 * m)); p.addLine(to: pt(-10.5, -9 * m)); p.addLine(to: pt(0, -9 * m))
            p.closeSubpath()
        }
        p.move(to: pt(10.5, -9.8)); p.addQuadCurve(to: pt(10.5, 9.8), control: pt(14.5, 0)); p.addLine(to: pt(3.5, 8))
        p.addQuadCurve(to: pt(3.5, -8), control: pt(5.8, 0)); p.closeSubpath()
        p.move(to: pt(-19, -8.6)); p.addQuadCurve(to: pt(-19, 8.6), control: pt(-21.5, 0)); p.addLine(to: pt(-14, 7.2))
        p.addQuadCurve(to: pt(-14, -7.2), control: pt(-15.5, 0)); p.closeSubpath()
        return p
    }()

    private static let bonnet = both { p, m in
        p.move(to: pt(14.5, -8.5 * m)); p.addQuadCurve(to: pt(23, -7 * m), control: pt(18.5, -7.5 * m))
    }

    private static let lamps = both { p, m in
        p.move(to: pt(21.2, -11.2 * m)); p.addQuadCurve(to: pt(25.6, -6 * m), control: pt(24.8, -9.6 * m))
        p.addLine(to: pt(23.6, -6.2 * m)); p.addQuadCurve(to: pt(20.2, -10.4 * m), control: pt(22.8, -9 * m))
        p.closeSubpath()
    }

    private static let tail = both { p, m in
        p.move(to: pt(-26.9, -10.3 * m)); p.addLine(to: pt(-26.9, -5.8 * m)); p.addLine(to: pt(-25.3, -5.8 * m)); p.addLine(to: pt(-25.3, -11.3 * m))
        p.closeSubpath()
    }
}

/// Schmaler, gerader Straßenbalken im Kopf der Fragerunde und der Prüfung: eine Markierung je Frage. Die Markierungen liegen im
/// oberen Teil, das Auto fährt darunter auf seiner eigenen Spur und berührt weder sie noch den Rand.
struct RoadStrip: View {
    let total: Int
    let done: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Alle Höhen für einen 30 pt hohen Balken.
    static let height: CGFloat = 30
    static let markY: CGFloat = 9
    static let carY: CGFloat = 20
    static let carScale: CGFloat = 0.34

    var body: some View {
        Canvas { ctx, size in
            let k = size.height / Self.height, count = max(1, total), pad: CGFloat = 16
            ctx.fill(Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height / 2), with: .color(Palette.asphalt))
            let step = (size.width - 2 * pad) / CGFloat(count)
            for i in 0..<count {
                let mark = CGRect(x: pad + step * (CGFloat(i) + 0.18), y: Self.markY * k - 1.5, width: step * 0.64, height: 3)
                ctx.fill(Path(roundedRect: mark, cornerRadius: 1), with: .color(i < done ? Palette.marker : .white))
            }
            let x = pad + step * CGFloat(min(max(0, done), count)) + (done == 0 ? 4 : 0)
            CarArt.draw(ctx, at: CGPoint(x: x, y: Self.carY * k), angle: 0, scale: k * Self.carScale)
        }
        .frame(maxWidth: 249).frame(height: typeSize.isAccessibilitySize ? 34 : Self.height)
        .accessibilityHidden(true)
    }
}

/// Die Etappe von heute: Straße mit der Zahl der beantworteten Fragen darin; bei sehr großer Schrift steht der Zähler darüber.
struct StageRoad: View {
    /// Aussage statt der Zahl, z. B. „Etappe geschafft“.
    var statement: String?
    @Environment(LearningStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let p = store.legProgress()
        let stage = store.road().stage
        let marks = p.total == 0 ? 15 : p.total
        let done = p.total == 0 ? marks : p.done
        let form = big ? RoadForm.large : RoadForm.of(stage: stage)
        VStack(alignment: .leading, spacing: 12) {
            if big {
                Text(statement ?? T("today.count", p.done, p.total)).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, 24).accessibilityHidden(true)
            }
            RoadView(form: form, marks: marks, done: Double(done), label: statement ?? T("road.stage.a11y", stage, p.done, p.total))
                .overlay {
                    if !big {
                        GeometryReader { geo in
                            numbers(done: p.done, total: p.total, form: form)
                                .padding(.horizontal, 24)
                                .frame(width: geo.size.width, alignment: alignment(form))
                                .offset(y: form.numberY * geo.size.width / RoadForm.designWidth)
                        }
                        .accessibilityHidden(true)
                    }
                }
        }
    }

    private func alignment(_ form: RoadForm) -> Alignment {
        switch form.place { case .left: .leading; case .right: .trailing; case .middle: .center }
    }

    private func numbers(done: Int, total: Int, form: RoadForm) -> some View {
        let side: HorizontalAlignment = switch form.place { case .left: .leading; case .right: .trailing; case .middle: .center }
        let text: TextAlignment = switch form.place { case .left: .leading; case .right: .trailing; case .middle: .center }
        return VStack(alignment: side, spacing: 0) {
            if let statement {
                Text(statement).font(AppFont.number(30, relativeTo: .title)).tracking(-0.6).foregroundStyle(Palette.ink)
                    .minimumScaleFactor(0.6).lineLimit(3)
            } else {
                Text(verbatim: "\(done)").font(AppFont.number(80)).tracking(-3.2).foregroundStyle(Palette.ink).lineLimit(1)
                Text(T("today.of", total)).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                    .lineLimit(2).minimumScaleFactor(0.7).padding(.top, -12)
            }
        }
        .multilineTextAlignment(text)
        .frame(maxWidth: 165, alignment: alignment(form))
        // Der Platz in der Kurve ist begrenzt; darum wächst die Zahl hier nur bis zu dieser Stufe.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// Gerade Fahrbahn der Bezahlseite: gratis hört sie an der Haltelinie auf, mit der Vollversion läuft sie weiter.
struct FreeLane: View {
    let ends: Bool

    static let height: CGFloat = 52
    /// Abstand der Randlinie von der Kante.
    static let edge: CGFloat = 3
    /// Mitte der rechten Spur, zwischen Mittelstrichen und Randlinie.
    static let carY: CGFloat = 37.9
    static let carScale: CGFloat = 0.46

    var body: some View {
        Canvas { base, size in
            var ctx = base
            let k = size.width / RoadForm.designWidth
            ctx.scaleBy(x: k, y: 1)
            let h = size.height, end: CGFloat = ends ? 292 : 393
            ctx.fill(Path(CGRect(x: 0, y: 0, width: end, height: h)), with: .color(Palette.asphalt))
            for y in [Self.edge, h - Self.edge] {
                ctx.fill(Path(CGRect(x: 0, y: y - 0.9, width: end, height: 1.8)), with: .color(.white.opacity(0.85)))
            }
            let step: CGFloat = 254 / 15
            for i in -1..<(ends ? 14 : 21) {
                let mark = CGRect(x: 24 + step * (CGFloat(i) + 0.2), y: h / 2 - 1.7, width: step * 0.6, height: 3.4)
                ctx.fill(Path(mark), with: .color(Palette.marker))
            }
            if ends { ctx.fill(Path(CGRect(x: end - 9, y: 5, width: 7, height: h - 10)), with: .color(.white)) }
            CarArt.draw(ctx, at: CGPoint(x: ends ? 252 : 352, y: Self.carY), angle: 0, scale: Self.carScale)
        }
        .frame(height: Self.height)
        .accessibilityHidden(true)
    }
}

/// Wie weit man bis zur Prüfung kommt: eine Straße, so lang wie der Anteil der Fragen; die Ziellinie rechts steht für alle Fragen.
struct CoverageLane: View {
    /// 0…1
    let share: Double
    let selected: Bool

    var body: some View {
        Canvas { ctx, size in
            let h = size.height, cell = h / 6
            let goal = size.width - 3 * cell
            let end = max(h, goal * CGFloat(min(1, max(0, share))))
            ctx.fill(Path(CGRect(x: 0, y: 0, width: goal, height: h)), with: .color(Palette.card))
            ctx.fill(Path(CGRect(x: 0, y: 0, width: end, height: h)), with: .color(selected ? Palette.asphalt : Palette.outline))
            // Vor dem Auto enden die Markierungen, damit sie nicht unter ihm liegen.
            let last = selected ? end - 38 : end - 4
            var x: CGFloat = 6
            while x + 8 <= last {
                ctx.fill(Path(CGRect(x: x, y: h / 2 - 1.2, width: 8, height: 2.4)), with: .color(selected ? Palette.marker : .white))
                x += 14
            }
            if selected { CarArt.draw(ctx, at: CGPoint(x: max(16, end - 17), y: h / 2), angle: 0, scale: 0.46) }
            for row in 0..<6 {
                for column in 0..<3 {
                    let r = CGRect(x: goal + CGFloat(column) * cell, y: CGFloat(row) * cell, width: cell, height: cell)
                    ctx.fill(Path(r), with: .color((row + column) % 2 == 0 ? Palette.ink : Palette.card))
                }
            }
        }
        .frame(height: 22)
        .accessibilityHidden(true)
    }
}

/// Die erste Seite: ein Stück Straße mit dem eigenen Auto, der Name der Idee, ein Satz.
struct WelcomeView: View {
    let onContinue: () -> Void
    @Environment(LearningStore.self) private var store

    static let seenKey = "welcome.seen"

    /// Einmal beim allerersten Start; Bildschirmfotos wählen die Seite über `-shotStage`.
    static func isNeeded(seen: Bool, shotStage: String?) -> Bool {
        if let shotStage { return shotStage == "0" && !seen }
        return !seen
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    RoadView(form: .welcome, marks: 4, done: 2, showsFinish: false, carAt: 0.553, carScale: 2)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("q.welcome.title")).font(AppFont.number(44)).tracking(-1.3).foregroundStyle(Palette.ink)
                            .frame(maxWidth: 300, alignment: .leading).dynamicTypeSize(...DynamicTypeSize.accessibility2)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("q.welcome.b1")).font(AppFont.text(17)).foregroundStyle(Palette.ink).padding(.top, 14)
                        Text(T("q.welcome.sub") + " " + T("q.welcome.own", store.bank.count))
                            .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted).padding(.top, 10)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24).padding(.top, 26).padding(.bottom, 28)
                }
            }
            .ignoresSafeArea(edges: .top)
            LaneButton(title: T("quiz.next"), action: onContinue).padding(.horizontal, 24).padding(.vertical, 10).fixedFooter()
        }
        .asphalt()
    }
}

/// Texte rund um den Termin, an einer Stelle, damit überall dasselbe steht.
@MainActor
enum RoadText {
    /// Resttage unter „Etappe 12“.
    static func days(_ store: LearningStore) -> String {
        switch store.examDay() {
        case .none: return T("today.noDate")
        case .past: return T("road.captionPast")
        case .today: return T("road.captionToday")
        case .ahead(let n):
            return T(store.data.examDateIsRough == true ? "today.daysAbout" : "today.days", n)
        }
    }

    /// Tag und Monat bleiben in einer Zeile.
    static func glued(_ s: String) -> String { s.replacingOccurrences(of: " ", with: "\u{00A0}") }
}
