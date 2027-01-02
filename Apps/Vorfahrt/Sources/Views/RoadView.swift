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

/// Verlauf der Etappe auf einer Fläche von 393 pt Breite, mit dem Platz für die Zahl. Jeden Tag ein anderer.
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
    /// Höhe jeder Tagesstraße: Darunter haben Knopf, Vorschau und Schild des Tages (oder der Sprachhinweis) über der Menüleiste Platz.
    static let dayHeight: CGFloat = 366

    static let all: [RoadForm] = [snake(false), bend(false), hollow, snake(true), bend(true)]

    /// Form einer Etappe, den ganzen Tag dieselbe.
    static func of(stage: Int) -> RoadForm { all[max(0, stage - 1) % all.count] }

    private static func snake(_ mirrored: Bool) -> RoadForm {
        let track = RoadTrack(start: CGPoint(x: -60, y: 318), [
            .line(CGPoint(x: 60, y: 318)),
            .curve(CGPoint(x: 236, y: 318), CGPoint(x: 176, y: 90), CGPoint(x: 330, y: 90)),
            .line(CGPoint(x: 460, y: 90))
        ], mirroredIn: mirrored ? designWidth : nil)
        return RoadForm(track: track, first: 0.196, last: 0.8, height: dayHeight, width: 78, place: mirrored ? .right : .left, numberY: 14)
    }

    private static func bend(_ mirrored: Bool) -> RoadForm {
        let track = RoadTrack(start: CGPoint(x: -60, y: 318), [
            .line(CGPoint(x: 204, y: 318)),
            .arc(CGPoint(x: 204, y: 190), 128, 90, -90),
            .line(CGPoint(x: -60, y: 62))
        ], mirroredIn: mirrored ? designWidth : nil)
        return RoadForm(track: track, first: 0.099, last: 0.834, height: dayHeight, width: 78, place: mirrored ? .right : .left, numberY: 126)
    }

    /// Mulde: Die Ziellinie liegt auf dem geraden Stück, nie in der Kurve.
    private static let hollow: RoadForm = {
        let track = RoadTrack(start: CGPoint(x: -60, y: 62), [
            .line(CGPoint(x: 4, y: 62)),
            .arc(CGPoint(x: 4, y: 124), 62, -90, 0),
            .line(CGPoint(x: 66, y: 187.5)),
            .arc(CGPoint(x: 196.5, y: 187.5), 130.5, 180, 0),
            .line(CGPoint(x: 327, y: 124)),
            .arc(CGPoint(x: 389, y: 124), 62, 180, 270),
            .line(CGPoint(x: 460, y: 62))
        ])
        return RoadForm(track: track, first: 0.104, last: 0.737, height: dayHeight, width: 78, place: .middle, numberY: 58)
    }()

    /// Flach, für sehr große Schrift: Der Zähler steht dort unter der Straße, darum braucht sie keinen Platz für die Zahl.
    static let large: RoadForm = {
        let track = RoadTrack(start: CGPoint(x: -60, y: 122), [
            .line(CGPoint(x: 60, y: 122)),
            .curve(CGPoint(x: 190, y: 122), CGPoint(x: 190, y: 46), CGPoint(x: 320, y: 46)),
            .line(CGPoint(x: 460, y: 46))
        ])
        return RoadForm(track: track, first: 0.165, last: 0.785, height: 166, width: 74, place: .left, numberY: 0)
    }()

    /// Ausschnitt auf der ersten Seite: eine weite Kurve.
    static let welcome = RoadForm(track: RoadTrack(start: CGPoint(x: -200, y: 352), [
        .curve(CGPoint(x: 0, y: 352), CGPoint(x: 60, y: 312), CGPoint(x: 170, y: 254)),
        .curve(CGPoint(x: 280, y: 196), CGPoint(x: 400, y: 170), CGPoint(x: 600, y: 182))
    ]), first: 0.02, last: 1, height: 480, width: 216, place: .left, numberY: 0)
}

/// Das Markenzeichen: die Etappe als Straße. Eine Markierung = eine Frage, das gelbe Auto fährt rechts und steht hinter der
/// letzten Antwort; am Ende liegt die Ziellinie. Alles wird aus `done` gezeichnet, darum lässt sich die Fahrt animieren.
struct RoadView: View, Animatable {
    static let finishGap: CGFloat = 0.8

    let form: RoadForm
    let marks: Int
    /// Beantwortete Fragen.
    var done: Double
    var showsFinish = true
    /// Abstand der Ziellinie hinter der letzten Markierung, in Teilungen.
    var finishGap: CGFloat = RoadView.finishGap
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

    /// Abstand der Randlinie von der Kante, ihre Breite und die Fläche dazwischen.
    private var edge: CGFloat { form.width * 0.075 }
    private var edgeLine: CGFloat { max(1.5, form.width * 0.022) }
    private var inner: CGFloat { form.width - 2 * edge - 2 * edgeLine }

    private func drawRoad(_ ctx: GraphicsContext) {
        let w = form.width, whole = form.track.whole
        ctx.stroke(whole, with: .color(Palette.shoulder), lineWidth: w + (w > 100 ? 24 : 12))
        ctx.stroke(whole, with: Asphalt.shading, lineWidth: w)
        ctx.stroke(whole, with: .color(.white.opacity(0.9)), lineWidth: w - 2 * edge)
        ctx.stroke(whole, with: Asphalt.shading, lineWidth: inner)
    }

    private func drawMarks(_ ctx: GraphicsContext) {
        let start = form.track.length * form.first
        for i in 0..<max(1, marks) {
            let a = start + step * (CGFloat(i) + 0.22)
            let passed = Double(i) + 0.5 <= done
            ctx.stroke(form.track.path(a, a + step * 0.56), with: .color(passed ? Palette.marker : .white),
                       lineWidth: form.width * (passed ? 0.082 : 0.06))
        }
    }

    /// Schachbrett zwischen den Randlinien: So verschwinden die weißen Felder nie im weißen Papier.
    private func drawFinish(_ base: GraphicsContext) {
        var ctx = base
        let s = form.track.length * form.last + step * finishGap
        let p = form.track.point(s)
        ctx.translateBy(x: p.x, y: p.y)
        ctx.rotate(by: .radians(Double(form.track.angle(s))))
        let cell = inner / 8
        Checker.draw(ctx, in: CGRect(x: -1.5 * cell, y: -inner / 2, width: 3 * cell, height: inner), rows: 8, columns: 3)
    }

    private func drawCar(_ ctx: GraphicsContext) {
        let s = carAt.map { form.track.length * CGFloat($0) } ?? Self.carPosition(form: form, marks: marks, done: done)
        let p = form.track.point(s), a = form.track.angle(s)
        // Mitte der rechten Fahrspur, mit Abstand zur Randlinie.
        let side = form.width * (form.width > 100 ? 0.205 : 0.232)
        let at = CGPoint(x: p.x - sin(a) * side, y: p.y + cos(a) * side)
        CarArt.draw(ctx, at: at, angle: Double(a), scale: carScale ?? form.width / 78 * 0.89)
    }
}

/// Fahrbahn mit feinem Korn, eine Kachel von 256 pt.
enum Asphalt {
    static var shading: GraphicsContext.Shading { .tiledImage(Image("Asphalt")) }
}

/// Schachbrett = Ziel.
enum Checker {
    static func draw(_ ctx: GraphicsContext, in r: CGRect, rows: Int, columns: Int) {
        ctx.fill(Path(r), with: .color(.white))
        let w = r.width / CGFloat(columns), h = r.height / CGFloat(rows)
        var dark = Path()
        for row in 0..<rows {
            for column in 0..<columns where (row + column) % 2 == 1 {
                dark.addRect(CGRect(x: r.minX + CGFloat(column) * w, y: r.minY + CGFloat(row) * h, width: w, height: h))
            }
        }
        ctx.fill(dark, with: .color(Palette.signInk))
    }
}

/// Ein Auto von oben, 54 lang und 26 breit um den Nullpunkt, fährt nach rechts. Eigene, gerechnete Bilder (kein fremdes Material).
enum CarArt {
    enum Paint { case own, blue, grey }

    static let blue = Color(hex: 0x7FB2FF)
    static let grey = Color(hex: 0xE3E6EA)
    /// Das Bild ist etwas breiter als das Auto (Spiegel, Rand).
    private static let picture = CGSize(width: 59.5, height: 29)

    /// `turned` = Drehung in Grad, die `base` schon hat: Der Schatten fällt trotzdem immer nach rechts unten.
    static func draw(_ base: GraphicsContext, at p: CGPoint, angle: Double, scale: CGFloat, paint: Paint = .own,
                     blinksLeft: Bool = false, turned: Double = 0) {
        let back = CGFloat(-turned * .pi / 180)
        let fall = CGPoint(x: 1.3 * scale, y: 2.3 * scale)
        var under = base
        let dx: CGFloat = fall.x * cos(back) - fall.y * sin(back)
        let dy: CGFloat = fall.x * sin(back) + fall.y * cos(back)
        under.translateBy(x: p.x + dx, y: p.y + dy)
        under.rotate(by: .radians(angle))
        under.addFilter(.blur(radius: 1.6 * scale))
        under.fill(Path(roundedRect: CGRect(x: -26.5 * scale, y: -12 * scale, width: 53 * scale, height: 24 * scale), cornerRadius: 7.5 * scale),
                   with: .color(.black.opacity(0.42)))

        var ctx = base
        ctx.translateBy(x: p.x, y: p.y)
        ctx.rotate(by: .radians(angle))
        ctx.scaleBy(x: scale, y: scale)
        ctx.draw(image(paint, large: scale > 1.3),
                 in: CGRect(x: -picture.width / 2, y: -picture.height / 2, width: picture.width, height: picture.height))
        guard blinksLeft else { return }
        for x in [CGFloat(21), CGFloat(-24)] {
            let c = CGPoint(x: x, y: -10.5)
            ctx.fill(circle(c, 5.5), with: .color(Color(hex: 0xFF8A00).opacity(0.35)))
            ctx.fill(circle(c, 2.6), with: .color(Color(hex: 0xFF8A00)))
        }
    }

    private static func image(_ paint: Paint, large: Bool) -> Image {
        switch paint {
        case .own: Image(large ? "AutoGelb" : "AutoGelbKlein")
        case .blue: Image("AutoBlau")
        case .grey: Image("AutoGrau")
        }
    }

    private static func circle(_ c: CGPoint, _ r: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }
}

/// Die Straße als Fortschrittsbalken im Kopf der Fragerunde und der Prüfung, über die ganze Breite: Der gefahrene Teil ist ein durchgehender
/// gelber Streifen, dann kommt das Auto, davor liegt je offener Frage ein weißer Strich. Nichts liegt unter dem Auto.
struct RoadStrip: View {
    let total: Int
    let done: Int

    static let height: CGFloat = 26
    static let carScale: CGFloat = 0.66
    /// Abstand zum runden Ende und um das Auto.
    static let pad: CGFloat = 12
    static let gap: CGFloat = 4
    static var carLength: CGFloat { 54 * carScale }

    struct Plan: Equatable {
        /// Gelber Streifen von `pad` bis hier.
        let passed: CGFloat
        /// Mitte des Autos.
        let car: CGFloat
        /// Linke Kante des ersten weißen Strichs, Teilung und Zahl der Striche.
        let ahead: CGFloat
        let step: CGFloat
        let open: Int
    }

    static func plan(total: Int, done: Int, width: CGFloat) -> Plan {
        let count: Int = max(1, total)
        let driven: Int = min(max(0, done), count)
        let free: CGFloat = max(0, width - 2 * pad - carLength - 2 * gap)
        let step: CGFloat = free / CGFloat(count)
        let passed: CGFloat = pad + step * CGFloat(driven)
        return Plan(passed: passed, car: passed + gap + carLength / 2, ahead: passed + 2 * gap + carLength, step: step, open: count - driven)
    }

    var body: some View {
        Canvas { ctx, size in
            let plan = Self.plan(total: total, done: done, width: size.width)
            let middle: CGFloat = size.height / 2
            ctx.fill(Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: middle), with: Asphalt.shading)
            if plan.passed > Self.pad {
                let bar = CGRect(x: Self.pad, y: middle - 4, width: plan.passed - Self.pad, height: 8)
                ctx.fill(Path(roundedRect: bar, cornerRadius: 4), with: .color(Palette.marker))
            }
            for i in 0..<plan.open {
                let x: CGFloat = plan.ahead + plan.step * (CGFloat(i) + 0.15)
                let mark = CGRect(x: x, y: middle - 1.5, width: plan.step * 0.7, height: 3)
                ctx.fill(Path(roundedRect: mark, cornerRadius: 1), with: .color(.white))
            }
            CarArt.draw(ctx, at: CGPoint(x: plan.car, y: middle), angle: 0, scale: Self.carScale)
        }
        .frame(maxWidth: .infinity).frame(height: Self.height)
    }
}

/// Die Etappe von heute: Straße mit „7 von 15 Fragen“ darin; bei sehr großer Schrift steht der Zähler darunter.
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
        VStack(alignment: .leading, spacing: 8) {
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
            if big {
                Text(statement ?? T("today.count", p.done, p.total)).font(AppFont.number(28)).tracking(-0.6).foregroundStyle(Palette.ink)
                    .lineLimit(statement == nil ? 1 : 3).minimumScaleFactor(0.6)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .padding(.horizontal, 24).accessibilityHidden(true)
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
                BigCount(number: done, rest: T("today.of", total))
                Text(T("today.answered")).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                    .lineLimit(2).minimumScaleFactor(0.7).padding(.top, -10)
            }
        }
        .multilineTextAlignment(text)
        // In der Mulde ist weniger Platz als neben einer Kurve.
        .frame(maxWidth: form.place == .middle ? 165 : 190, alignment: alignment(form))
        // Der Platz in der Kurve ist begrenzt; darum wächst die Zahl hier nur bis zu dieser Stufe.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// „7 von 15“: die erste Zahl groß, der Rest kleiner in derselben Zeile. Schrumpft gemeinsam, wenn es eng wird.
struct BigCount: View {
    let number: Int
    let rest: String

    var body: some View {
        let big: Text = Text(verbatim: "\(number)").font(AppFont.number(76)).tracking(-3)
        let small: Text = Text(verbatim: " " + rest).font(AppFont.number(28)).tracking(-0.5)
        return (big + small).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.5)
    }
}

/// Zielgerade nach einer Etappe: nah und waagerecht, das Karoband quer, das Auto groß dahinter. Kein anderes Bild der App sieht so aus.
struct FinishStraight: View, Animatable {
    /// 0 = noch vor dem Band, 1 = dahinter.
    var drive: Double
    var showsFinish = true

    static let height: CGFloat = 340
    static let start: CGFloat = -90
    static let stop: CGFloat = 262
    /// Karoband von … bis.
    static let band: ClosedRange<CGFloat> = 56...128.75
    static let carScale: CGFloat = 3.05

    var animatableData: Double {
        get { drive }
        set { drive = newValue }
    }

    var body: some View {
        Canvas { base, size in
            var ctx = base
            let k = size.width / RoadForm.designWidth
            ctx.scaleBy(x: k, y: k)
            draw(ctx)
        }
        .aspectRatio(RoadForm.designWidth / Self.height, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    private func draw(_ ctx: GraphicsContext) {
        let top: CGFloat = 84, high: CGFloat = 236, middle = top + high / 2, wide = RoadForm.designWidth
        ctx.fill(Path(CGRect(x: 0, y: top - 11, width: wide, height: high + 22)), with: .color(Palette.shoulder))
        ctx.fill(Path(CGRect(x: 0, y: top, width: wide, height: high)), with: Asphalt.shading)
        for y in [top + 15, top + high - 20] {
            ctx.fill(Path(CGRect(x: 0, y: y, width: wide, height: 5)), with: .color(.white.opacity(0.9)))
        }
        ctx.fill(Path(CGRect(x: -24, y: middle - 7, width: 58, height: 14)), with: .color(Palette.marker))
        if !showsFinish { ctx.fill(Path(CGRect(x: 68, y: middle - 7, width: 56, height: 14)), with: .color(Palette.marker)) }
        for x in [CGFloat(158), 248, 338] {
            ctx.fill(Path(CGRect(x: x, y: middle - 5, width: 56, height: 10)), with: .color(.white))
        }
        if showsFinish {
            Checker.draw(ctx, in: CGRect(x: Self.band.lowerBound, y: top + 20, width: Self.band.upperBound - Self.band.lowerBound, height: high - 40),
                         rows: 8, columns: 3)
        }
        let x = Self.start + (Self.stop - Self.start) * CGFloat(drive)
        CarArt.draw(ctx, at: CGPoint(x: x, y: middle + 50), angle: 0, scale: Self.carScale)
    }
}

/// Straße der Bezahlseite, links am Rand: 15 gelbe Markierungen bis zur Haltelinie (so viele Fragen sind am Tag gratis),
/// dahinter geht es weiter bis zum Ziel. Die Texte daneben geben vor, wo die Linien liegen.
struct PaywallRoad: View {
    let freeMarks: Int
    /// Höhe der Haltelinie und der Ziellinie in dieser Ansicht.
    let stop: CGFloat
    let goal: CGFloat
    /// Läuft unten gerade hinaus statt in die Kurve.
    var runsOut = false

    static let width: CGFloat = 72
    static let top: CGFloat = 45
    static let radius: CGFloat = 62
    /// Mitte der Fahrbahn auf dem senkrechten Stück.
    static let x: CGFloat = 70
    static let firstMark: CGFloat = 62

    static func track(height: CGFloat, runsOut: Bool = false) -> RoadTrack {
        if runsOut {
            return RoadTrack(start: CGPoint(x: -60, y: top), [
                .line(CGPoint(x: x - radius, y: top)),
                .arc(CGPoint(x: x - radius, y: top + radius), radius, -90, 0),
                .line(CGPoint(x: x, y: height + 60))
            ])
        }
        let bottom = max(top + 2 * radius, height - top)
        return RoadTrack(start: CGPoint(x: -60, y: top), [
            .line(CGPoint(x: x - radius, y: top)),
            .arc(CGPoint(x: x - radius, y: top + radius), radius, -90, 0),
            .line(CGPoint(x: x, y: bottom - radius)),
            .arc(CGPoint(x: x - radius, y: bottom - radius), radius, 0, 90),
            .line(CGPoint(x: -60, y: bottom))
        ])
    }

    /// Weg bis zu einer Höhe auf dem senkrechten Stück.
    static func way(to y: CGFloat) -> CGFloat { (x - radius + 60) + radius * .pi / 2 + max(0, y - top - radius) }

    var body: some View {
        Canvas { ctx, size in
            let track = Self.track(height: size.height, runsOut: runsOut), whole = track.whole, w = Self.width
            let edge = w * 0.075, line: CGFloat = 1.6
            ctx.stroke(whole, with: .color(Palette.shoulder), lineWidth: w + 12)
            ctx.stroke(whole, with: Asphalt.shading, lineWidth: w)
            ctx.stroke(whole, with: .color(.white.opacity(0.9)), lineWidth: w - 2 * edge)
            let inner = w - 2 * edge - 2 * line
            ctx.stroke(whole, with: Asphalt.shading, lineWidth: inner)

            let stopWay = Self.way(to: stop), goalWay = Self.way(to: goal)
            let step = max(4, (stopWay - 8 - Self.firstMark) / CGFloat(max(1, freeMarks)))
            var i = 0
            while Self.firstMark + step * CGFloat(i + 1) < goalWay - 12 {
                let a = Self.firstMark + step * (CGFloat(i) + 0.22)
                // Die Markierung unter der Haltelinie fällt weg.
                if i != freeMarks {
                    ctx.stroke(track.path(a, a + step * 0.56), with: .color(i < freeMarks ? Palette.marker : .white), lineWidth: 4)
                }
                i += 1
            }
            ctx.fill(Path(CGRect(x: Self.x - inner / 2, y: stop - 4, width: inner, height: 8)), with: .color(.white))
            let cell = inner / 8
            Checker.draw(ctx, in: CGRect(x: Self.x - inner / 2, y: goal - cell, width: inner, height: 2 * cell), rows: 2, columns: 8)
            CarArt.draw(ctx, at: CGPoint(x: Self.x - w * 0.235, y: stop - 28), angle: .pi / 2, scale: 0.74)
        }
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
            let h = size.height, cell: CGFloat = 4
            let goal = size.width - 3 * cell
            let end = max(46, goal * CGFloat(min(1, max(0, share))))
            ctx.fill(Path(CGRect(x: 0, y: 0, width: goal, height: h)), with: .color(Palette.shoulder))
            ctx.fill(Path(CGRect(x: 0, y: 0, width: end, height: h)), with: selected ? Asphalt.shading : .color(Palette.outline))
            // Vor dem Auto enden die Markierungen, damit sie nicht unter ihm liegen.
            let last = selected ? end - 46 : end - 4
            var x: CGFloat = 7
            while x + 8 <= last {
                ctx.fill(Path(CGRect(x: x, y: h / 2 - 1.3, width: 8, height: 2.6)), with: .color(selected ? Palette.marker : .white))
                x += 14
            }
            if selected { CarArt.draw(ctx, at: CGPoint(x: end - 21, y: h / 2), angle: 0, scale: 0.66) }
            Checker.draw(ctx, in: CGRect(x: goal, y: 1, width: 3 * cell, height: 6 * cell), rows: 6, columns: 3)
        }
        .frame(height: 26)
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
                    RoadView(form: .welcome, marks: 8, done: 4, showsFinish: false, carAt: 0.556, carScale: 2.7)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: "Etavo").font(AppFont.text(17, weight: .semibold)).foregroundStyle(Palette.ink)
                        Text(T("q.welcome.title")).font(AppFont.number(46)).tracking(-1.7).foregroundStyle(Palette.ink)
                            .minimumScaleFactor(0.6).padding(.top, 0)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("q.welcome.b1")).font(AppFont.text(17)).foregroundStyle(Palette.ink).padding(.top, 14)
                        Text(T("q.welcome.sub") + " " + T("q.welcome.own", store.bank.count))
                            .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted).padding(.top, 10)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24).padding(.top, -16).padding(.bottom, 12)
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
        case .past: return T(store.data.examDateIsRough == true ? "road.captionPastRough" : "road.captionPast")
        case .today: return T("road.captionToday")
        case .ahead(let n):
            return T(store.data.examDateIsRough == true ? "today.daysAbout" : "today.days", n)
        }
    }

    /// Tag und Monat bleiben in einer Zeile.
    static func glued(_ s: String) -> String { s.replacingOccurrences(of: " ", with: "\u{00A0}") }
}
