import SwiftUI
import PhotoCore

/// Gezeichneter Körper von der Seite für alle sechs Übungen: Aufbau-Hilfe, Beispielbild und „Nur Figur“.
/// Maße als Anteil der Körpergröße (Unterschenkel 0,246, Oberschenkel 0,245, Rumpf 0,288), x nach vorn, y nach oben,
/// der Boden liegt bei 0. Alle Haltungen sind am gerenderten Bild geprüft; die Hände liegen an der Stange. Der Körper ist eine Silhouette,
/// und jedes Gelenk liegt in der Mitte seines Glieds, damit das Skelett darüber genau passt.
struct BodyFigure: Equatable {
    struct Point: Equatable {
        var x: CGFloat
        var y: CGFloat

        func moved(_ dx: CGFloat, _ dy: CGFloat) -> Point { Point(x: x + dx, y: y + dy) }

        func toward(_ other: Point, _ share: CGFloat) -> Point {
            Point(x: x + (other.x - x) * share, y: y + (other.y - y) * share)
        }

        func distance(_ other: Point) -> CGFloat { hypot(other.x - x, other.y - y) }

        /// `length` weiter in Richtung `degrees` (0 = nach vorn, 90 = nach oben).
        func along(_ degrees: Double, _ length: CGFloat) -> Point {
            let angle = CGFloat(degrees * .pi / 180)
            return Point(x: x + length * cos(angle), y: y + length * sin(angle))
        }
    }

    enum Load: Equatable { case none, barbell, dumbbell }

    /// Hinteres Bein mit eigener Haltung (Ausfallschritt); sonst verdeckt das vordere es ganz.
    struct BackLeg: Equatable {
        var knee: Point
        var ankle: Point
        var toe: Point
    }

    static let shank: CGFloat = 0.246
    static let thigh: CGFloat = 0.245
    static let trunk: CGFloat = 0.288
    static let plateRadius: CGFloat = 0.122

    var ankle: Point
    var knee: Point
    var hip: Point
    var shoulder: Point
    var elbow: Point
    var wrist: Point
    /// Ende der Hand; ohne Angabe eine Faust am Handgelenk.
    var hand: Point?
    var head: Point
    /// Neigung des Kopfes in Grad, 0 = Blick geradeaus.
    var tilt: Double
    /// Ballen, wenn der Fuß auf den Zehen steht.
    var toe: Point?
    var backLeg: BackLeg?
    var load: Load = .none
    /// Mitte der Stange oder der Kurzhantel.
    var grip = Point(x: 0, y: 0)

    // MARK: Haltungen

    /// Gliederkette vom Knöchel aufwärts; Richtungen in Grad.
    private static func chain(ankle: Point, shank a: Double, thigh b: Double, trunk c: Double) -> (knee: Point, hip: Point, shoulder: Point) {
        let knee = ankle.along(a, shank)
        let hip = knee.along(b, thigh)
        return (knee, hip, hip.along(c, trunk))
    }

    /// Kniebeuge mit gewähltem Kniewinkel (95 = tief genug, 110 = knapp zu hoch).
    static func squat(kneeAngle: Double, shank lean: Double = 65, trunk back: Double = 50) -> BodyFigure {
        let ankle = Point(x: 0, y: 0.04)
        let c = chain(ankle: ankle, shank: lean, thigh: lean + 180 - kneeAngle, trunk: back)
        let bar = c.shoulder.moved(-0.05, 0.014)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: c.shoulder.moved(-0.148, -0.108), wrist: bar.moved(0.004, -0.012), hand: nil,
                          head: c.shoulder.moved(0.098, 0.125), tilt: -8, load: .barbell, grip: bar)
    }

    static func standard(_ exercise: Exercise) -> BodyFigure {
        switch exercise {
        case .squat:
            return squat(kneeAngle: 95)
        case .deadlift:
            let ankle = Point(x: 0, y: 0.04)
            let c = chain(ankle: ankle, shank: 73, thigh: 137, trunk: 24)
            let bar = Point(x: 0.062, y: 0.122)
            return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                              elbow: c.shoulder.moved(-0.022, -0.19), wrist: bar.moved(0.008, 0.03), hand: bar,
                              head: c.shoulder.moved(0.122, 0.088), tilt: -30, load: .barbell, grip: bar)
        case .lunge:
            let ankle = Point(x: 0, y: 0.04)
            let c = chain(ankle: ankle, shank: 89, thigh: 176, trunk: 86)
            let wrist = c.shoulder.moved(0.012, -0.335)
            let knee = c.hip.moved(-0.05, -0.238)
            let back = knee.moved(-0.236, 0.068)
            return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                              elbow: c.shoulder.moved(-0.012, -0.18), wrist: wrist, hand: wrist.moved(0.004, -0.035),
                              head: c.shoulder.moved(0.035, 0.155), tilt: 0,
                              backLeg: BackLeg(knee: knee, ankle: back, toe: Point(x: back.x + 0.045, y: 0.012)),
                              load: .dumbbell, grip: wrist.moved(0.004, -0.037))
        case .overheadPress:
            let ankle = Point(x: 0, y: 0.04)
            let c = chain(ankle: ankle, shank: 90, thigh: 91, trunk: 87)
            let wrist = c.shoulder.moved(0.018, 0.355)
            return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                              elbow: c.shoulder.moved(0.03, 0.182), wrist: wrist, hand: wrist.moved(0, 0.03),
                              head: c.shoulder.moved(0.03, 0.15), tilt: 3, load: .barbell, grip: wrist.moved(0, 0.034))
        case .pushup:
            let ankle = Point(x: 0, y: 0.085)
            let c = chain(ankle: ankle, shank: 4, thigh: 6, trunk: 3.5)
            let wrist = Point(x: c.shoulder.x - 0.155, y: 0.035)
            return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                              elbow: c.shoulder.moved(-0.166, 0.034), wrist: wrist, hand: Point(x: wrist.x + 0.03, y: 0.018),
                              head: c.shoulder.moved(0.122, 0.022), tilt: -60, toe: Point(x: 0.035, y: 0.012))
        case .plank:
            let ankle = Point(x: 0, y: 0.085)
            let c = chain(ankle: ankle, shank: 9, thigh: 10, trunk: 7)
            let elbow = Point(x: c.shoulder.x - 0.005, y: 0.03)
            return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder, elbow: elbow,
                              wrist: elbow.moved(0.17, -0.004), hand: elbow.moved(0.2, -0.006),
                              head: c.shoulder.moved(0.122, 0.028), tilt: -58, toe: Point(x: 0.035, y: 0.012))
        }
    }

    // MARK: Rahmen

    /// Umriss der ganzen Zeichnung in Körpermaßen, unten der Boden.
    var bounds: CGRect {
        var points: [Point] = [ankle, knee, hip, shoulder, elbow, wrist, head]
        if let toe { points.append(toe) }
        if let hand { points.append(hand) }
        if let backLeg { points += [backLeg.knee, backLeg.ankle, backLeg.toe] }
        var box = CGRect(x: ankle.x - 0.06, y: 0, width: 0.17, height: 0.06)
        for point in points {
            box = box.union(CGRect(x: point.x - 0.068, y: max(point.y - 0.068, 0), width: 0.136, height: 0.136))
        }
        if load == .barbell {
            let r = Self.plateRadius + 0.013
            box = box.union(CGRect(x: grip.x - r, y: max(grip.y - r, 0), width: 2 * r, height: 2 * r))
        }
        return box
    }

    /// Umrechnung von Körpermaßen in ein Bild: Boden unten, Figur in der Mitte.
    struct Frame {
        var scale: CGFloat
        var origin: CGPoint

        func point(_ p: Point) -> CGPoint { CGPoint(x: origin.x + p.x * scale, y: origin.y - p.y * scale) }
    }

    func frame(in rect: CGRect) -> Frame {
        let box = bounds
        let scale = min(rect.width / box.width, rect.height / box.height)
        return Frame(scale: scale, origin: CGPoint(x: rect.midX - box.midX * scale, y: rect.maxY))
    }

    /// Gelenkpunkte in Bildkoordinaten 0 bis 1 (für Beispielbilder und Tests).
    func pose(in rect: CGRect, of size: CGSize) -> BodyPose {
        let fitted = self.frame(in: rect)
        func spot(_ p: Point) -> PosePoint {
            let q = fitted.point(p)
            return PosePoint(x: Double(q.x / size.width), y: Double(q.y / size.height))
        }
        return BodyPose(head: spot(head), shoulder: spot(shoulder), elbow: spot(elbow), wrist: spot(wrist),
                        hip: spot(hip), knee: spot(knee), ankle: spot(ankle))
    }
}

// MARK: Zeichnung

extension BodyFigure {
    /// Woraus eine Fläche ist. `plateHub` ist das Ende der Stange, `gap` der schmale Spalt im Ton des Grundes, der den Arm vom Körper trennt.
    enum Tone { case back, body, gap, ink, plateFace, plateEdge, plateWell, plateHub }

    /// Eine Fläche der Zeichnung; mit `line` nur der Rand.
    struct Part {
        let path: Path
        let tone: Tone
        var line: CGFloat?

        /// Verlauf von oben nach unten, für Körper und Scheibe dasselbe Licht. Über den Körper läuft er als Ganzes (`area`), damit man keine
        /// Nähte zwischen den Gliedern sieht, über ein Teil der Scheibe für sich.
        func paint(in area: CGRect, plate: LoadTone, quiet: Bool = false) -> (gradient: Gradient, top: CGFloat, bottom: CGFloat) {
            let own = path.boundingRect
            func flat(_ color: Color) -> (gradient: Gradient, top: CGFloat, bottom: CGFloat) {
                (gradient: Gradient(colors: [color, color]), top: area.minY, bottom: area.maxY)
            }
            func round(_ gradient: Gradient) -> (gradient: Gradient, top: CGFloat, bottom: CGFloat) {
                quiet ? flat(Brand.steel) : (gradient: gradient, top: own.minY, bottom: own.maxY)
            }
            switch tone {
            case .back: return flat(quiet ? Brand.line : Brand.oldArc)
            case .body:
                if quiet { return flat(Brand.oldArc) }
                return (gradient: Gradient(colors: [Brand.figureTop, Brand.figureBottom]), top: area.minY, bottom: area.maxY)
            case .gap: return flat(quiet ? Brand.page : Brand.calm)
            case .ink: return flat(quiet ? Brand.steel : Brand.ink)
            case .plateFace: return round(plate.faces)
            case .plateEdge: return round(plate.edges)
            case .plateWell: return round(plate.wells)
            case .plateHub: return quiet ? flat(Brand.page) : round(LoadColors.steelFace)
            }
        }
    }

    /// Alle Flächen von hinten nach vorn. Dieselbe Liste zeichnet die Ansicht und das Beispielbild.
    func parts(_ frame: Frame) -> [Part] {
        var pen = FigurePen(frame: frame)
        // Gezeichnet ist die hintere Scheibe. Die vordere läge genau davor und verdeckte Schulter und Arm; von ihr bleibt nur das Ende der Stange.
        if load == .barbell { pen.plate(grip) }
        if let back = backLeg {
            pen.leg(hip: hip.moved(0.01, 0.002), knee: back.knee, ankle: back.ankle, toe: back.toe, tone: .back)
        }
        pen.head(self)
        pen.torso(self)
        pen.leg(hip: hip, knee: knee, ankle: ankle, toe: toe, tone: .body)
        if load == .dumbbell { pen.dumbbell(grip) }
        pen.arm(shoulder: shoulder, elbow: elbow, wrist: wrist, hand: hand, tone: .gap, grow: 0.007)
        pen.arm(shoulder: shoulder, elbow: elbow, wrist: wrist, hand: hand, tone: .body)
        if load == .barbell { pen.dot(grip, radius: 0.018, tone: .plateHub) }
        return pen.parts
    }
}

/// Sammelt die Flächen einer Figur: ein Mensch im Profil als eine Form, ohne Kleidung, Haar oder Gesichtszüge.
private struct FigurePen {
    typealias Point = BodyFigure.Point
    typealias Tone = BodyFigure.Tone

    let frame: BodyFigure.Frame
    var parts: [BodyFigure.Part] = []

    init(frame: BodyFigure.Frame) { self.frame = frame }

    mutating func dot(_ center: Point, radius: CGFloat, tone: Tone) {
        let c = frame.point(center)
        let r = radius * frame.scale
        parts.append(.init(path: Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)), tone: tone))
    }

    /// Kapsel von `a` nach `b` mit zwei Radien: zwei Kreise und die Fläche zwischen den Tangenten.
    mutating func capsule(_ a: Point, _ ra: CGFloat, _ b: Point, _ rb: CGFloat, _ tone: Tone) {
        dot(a, radius: ra, tone: tone)
        dot(b, radius: rb, tone: tone)
        let length = a.distance(b)
        guard length > abs(ra - rb) else { return }
        let direction = atan2(b.y - a.y, b.x - a.x)
        let spread = acos((ra - rb) / length)
        func edge(_ p: Point, _ r: CGFloat, _ angle: CGFloat) -> CGPoint {
            frame.point(p.moved(r * cos(angle), r * sin(angle)))
        }
        var path = Path()
        path.move(to: edge(a, ra, direction + spread))
        path.addLine(to: edge(b, rb, direction + spread))
        path.addLine(to: edge(b, rb, direction - spread))
        path.addLine(to: edge(a, ra, direction - spread))
        path.closeSubpath()
        parts.append(.init(path: path, tone: tone))
    }

    /// Einheitsvektor quer zur Strecke, nach links gesehen in Laufrichtung.
    private func normal(_ a: Point, _ b: Point) -> Point {
        let length = max(a.distance(b), 0.0001)
        return Point(x: -(b.y - a.y) / length, y: (b.x - a.x) / length)
    }

    /// Bein als Kette: an Hüfte, Knie und Knöchel gleich viel zu beiden Seiten der Linie, nur die Wade steht etwas nach hinten.
    mutating func leg(hip: Point, knee: Point, ankle: Point, toe: Point?, tone: Tone) {
        let shin = normal(ankle, knee)
        let thigh = hip.toward(knee, 0.4)
        let calf = knee.toward(ankle, 0.32).moved(shin.x * 0.008, shin.y * 0.008)
        let low = knee.toward(ankle, 0.68)
        capsule(hip, 0.064, thigh, 0.055, tone)
        capsule(thigh, 0.055, knee, 0.040, tone)
        capsule(knee, 0.040, calf, 0.041, tone)
        capsule(calf, 0.041, low, 0.027, tone)
        capsule(low, 0.027, ankle, 0.023, tone)
        if let toe {
            // Fuß auf dem Ballen, die Ferse oben.
            capsule(ankle.moved(-0.02, -0.012), 0.022, toe, 0.013, tone)
            capsule(ankle, 0.022, ankle.toward(toe, 0.7), 0.017, tone)
        } else {
            foot(ankle, tone: tone)
        }
    }

    /// Fuß flach auf dem Boden.
    private mutating func foot(_ ankle: Point, tone: Tone) {
        let s = frame.scale
        let center = frame.point(ankle)
        let floor = center.y + 0.04 * s
        var path = Path()
        var pen = CGPoint(x: center.x - 0.044 * s, y: floor)
        path.move(to: pen)
        func curve(_ cx: CGFloat, _ cy: CGFloat, _ x: CGFloat, _ y: CGFloat) {
            let end = CGPoint(x: pen.x + x * s, y: pen.y + y * s)
            path.addQuadCurve(to: end, control: CGPoint(x: pen.x + cx * s, y: pen.y + cy * s))
            pen = end
        }
        curve(-0.012, -0.035, 0.014, -0.056)
        pen = CGPoint(x: pen.x + 0.056 * s, y: pen.y)
        path.addLine(to: pen)
        curve(0.03, 0.030, 0.088, 0.034)
        curve(0.020, 0.004, 0.018, 0.022)
        path.closeSubpath()
        parts.append(.init(path: path, tone: tone))
    }

    /// Arm mit runder Schulter; mit `grow` ringsum etwas breiter, für den Spalt darunter.
    mutating func arm(shoulder: Point, elbow: Point, wrist: Point, hand: Point?, tone: Tone, grow: CGFloat = 0) {
        let upper = shoulder.toward(elbow, 0.5)
        let fore = elbow.toward(wrist, 0.35)
        capsule(shoulder, 0.038 + grow, upper, 0.031 + grow, tone)
        capsule(upper, 0.031 + grow, elbow, 0.025 + grow, tone)
        capsule(elbow, 0.025 + grow, fore, 0.026 + grow, tone)
        capsule(fore, 0.026 + grow, wrist, 0.018 + grow, tone)
        if let hand {
            capsule(wrist, 0.018 + grow, hand, 0.021 + grow, tone)
        } else {
            dot(wrist, radius: 0.024 + grow, tone: tone)
        }
    }

    /// Weiche geschlossene Linie durch alle Punkte (Catmull-Rom).
    private mutating func blob(_ points: [Point], tone: Tone) {
        let spots = points.map { frame.point($0) }
        let count = spots.count
        guard count > 2 else { return }
        var path = Path()
        path.move(to: spots[0])
        for i in 0..<count {
            let before = spots[(i + count - 1) % count]
            let from = spots[i]
            let to = spots[(i + 1) % count]
            let after = spots[(i + 2) % count]
            let first = CGPoint(x: from.x + (to.x - before.x) / 6, y: from.y + (to.y - before.y) / 6)
            let second = CGPoint(x: to.x - (after.x - from.x) / 6, y: to.y - (after.y - from.y) / 6)
            path.addCurve(to: to, control1: first, control2: second)
        }
        path.closeSubpath()
        parts.append(.init(path: path, tone: tone))
    }

    /// Umriss von Gesicht und Hinterkopf, um die Mitte des Kopfes, x nach vorn.
    private static let face: [Point] = [
        Point(x: -0.050, y: 0.020), Point(x: -0.030, y: 0.058), Point(x: 0.008, y: 0.066), Point(x: 0.038, y: 0.048),
        Point(x: 0.047, y: 0.018), Point(x: 0.058, y: -0.008), Point(x: 0.046, y: -0.018), Point(x: 0.045, y: -0.038),
        Point(x: 0.030, y: -0.056), Point(x: 0.004, y: -0.046), Point(x: -0.020, y: -0.040), Point(x: -0.044, y: -0.018)
    ]
    private static let skull: [Point] = [
        Point(x: -0.056, y: 0.012), Point(x: -0.040, y: 0.058), Point(x: 0.000, y: 0.076), Point(x: 0.036, y: 0.062),
        Point(x: 0.044, y: 0.040), Point(x: 0.018, y: 0.040), Point(x: 0.002, y: 0.020), Point(x: -0.008, y: -0.004),
        Point(x: -0.020, y: -0.028), Point(x: -0.044, y: -0.026)
    ]

    /// Hals und Kopf im Profil.
    mutating func head(_ figure: BodyFigure) {
        let angle = CGFloat(figure.tilt * .pi / 180)
        func place(_ p: Point) -> Point {
            figure.head.moved(p.x * cos(angle) - p.y * sin(angle), p.x * sin(angle) + p.y * cos(angle))
        }
        let side = normal(figure.hip, figure.shoulder)
        let neck = figure.shoulder.moved(side.y * 0.012, -side.x * 0.012)
        capsule(neck, 0.036, place(Point(x: -0.014, y: -0.03)), 0.028, .body)
        blob(Self.face.map(place), tone: .body)
        blob(Self.skull.map(place), tone: .body)
    }

    /// Rumpf als eine Linie: Anteil von der Hüfte zur Schulter und Abstand nach vorn (minus: nach hinten).
    private static let trunkLine: [(share: CGFloat, forward: CGFloat)] = [
        (-0.02, 0.052), (0.25, 0.054), (0.50, 0.056), (0.74, 0.068), (0.94, 0.054), (1.12, 0.024), (1.13, -0.018),
        (1.0, -0.050), (0.78, -0.062), (0.50, -0.052), (0.24, -0.054), (-0.02, -0.062), (-0.12, 0)
    ]

    /// Rumpf in einem Stück: Brust nach vorn, Taille schmaler, der Rücken leicht geschwungen.
    mutating func torso(_ figure: BodyFigure) {
        let side = normal(figure.hip, figure.shoulder)
        let line: [Point] = Self.trunkLine.map { spot in
            figure.hip.toward(figure.shoulder, spot.share).moved(-side.x * spot.forward, -side.y * spot.forward)
        }
        blob(line, tone: .body)
    }

    /// Dieselbe Scheibe wie überall in der App, hier von vorn.
    mutating func plate(_ center: Point) {
        let c = frame.point(center)
        let r = BodyFigure.plateRadius * frame.scale
        func circle(_ share: CGFloat) -> Path {
            Path(ellipseIn: CGRect(x: c.x - r * share, y: c.y - r * share, width: 2 * r * share, height: 2 * r * share))
        }
        parts.append(.init(path: circle(1), tone: .plateFace))
        parts.append(.init(path: circle(0.99), tone: .plateEdge, line: 0.007 * frame.scale))
        parts.append(.init(path: circle(0.86), tone: .plateWell))
    }

    mutating func dumbbell(_ center: Point) {
        let c = frame.point(center)
        let s = frame.scale
        func block(_ dx: CGFloat, _ width: CGFloat, _ height: CGFloat) {
            let rect = CGRect(x: c.x + (dx - width / 2) * s, y: c.y - height / 2 * s, width: width * s, height: height * s)
            parts.append(.init(path: Path(roundedRect: rect, cornerRadius: 0.008 * s), tone: .ink))
        }
        block(0, 0.15, 0.014)
        block(-0.062, 0.034, 0.078)
        block(0.062, 0.034, 0.078)
    }
}

/// Die Figur als Ansicht: passt sich in ihren Rahmen, der Boden liegt unten.
struct BodyFigureView: View {
    @Environment(\.colorScheme) private var scheme
    let figure: BodyFigure
    /// Ganz in Grau (nicht gewählt).
    var quiet = false
    var showsFloor = true

    var body: some View {
        let plate = LoadColors.of(scheme).plate
        Canvas { context, size in
            let rect = CGRect(x: 2, y: 2, width: max(size.width - 4, 1), height: max(size.height - 5, 1))
            if showsFloor {
                let floor = Path(CGRect(x: 0, y: rect.maxY, width: size.width, height: 2))
                context.fill(floor, with: .color(Brand.oldArc))
            }
            for part in figure.parts(figure.frame(in: rect)) {
                let paint = part.paint(in: rect, plate: plate, quiet: quiet)
                let shading = GraphicsContext.Shading.linearGradient(paint.gradient, startPoint: CGPoint(x: 0, y: paint.top),
                                                                     endPoint: CGPoint(x: 0, y: paint.bottom))
                if let line = part.line {
                    context.stroke(part.path, with: shading, lineWidth: line)
                } else {
                    context.fill(part.path, with: shading)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
