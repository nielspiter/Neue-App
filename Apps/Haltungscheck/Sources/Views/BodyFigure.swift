import SwiftUI
import PhotoCore

/// Gezeichneter Körper von der Seite für alle sechs Übungen: Aufbau-Hilfe, Beispielbild und „Nur Figur“.
/// Maße als Anteil der Körpergröße (Unterschenkel 0,246, Oberschenkel 0,245, Rumpf 0,288), x nach vorn, y nach oben,
/// der Boden liegt bei 0. Alle Haltungen sind am gerenderten Bild geprüft; die Hände liegen an der Stange.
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

    /// Hinteres Bein mit eigener Haltung (Ausfallschritt); sonst steht es knapp neben dem vorderen.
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
                          elbow: c.shoulder.moved(-0.118, -0.125), wrist: bar.moved(0.004, -0.012), hand: nil,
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
    enum Tone { case back, body, front, ink }

    /// Eine Fläche der Zeichnung; mit `line` nur der Rand.
    struct Part {
        let path: Path
        let tone: Tone
        var opacity: Double = 1
        var line: CGFloat?
    }

    /// Alle Flächen von hinten nach vorn. Dieselbe Liste zeichnet die Ansicht und das Beispielbild.
    func parts(_ frame: Frame) -> [Part] {
        var pen = FigurePen(frame: frame)
        if let back = backLeg {
            pen.leg(hip: hip.moved(0.01, 0.002), knee: back.knee, ankle: back.ankle, toe: back.toe, tone: .back)
        } else {
            pen.leg(hip: hip.moved(0.022, 0.004), knee: knee.moved(0.022, 0.004), ankle: ankle.moved(0.022, 0),
                    toe: toe?.moved(0.022, 0), tone: .back)
        }
        // In der Kniebeuge liegt der hintere Arm hinter Körper und Scheibe.
        if hand != nil {
            pen.arm(shoulder: shoulder.moved(0.016, 0.004), elbow: elbow.moved(0.018, 0.004), wrist: wrist.moved(0.018, 0),
                    hand: hand?.moved(0.018, 0), tone: .back)
        }
        pen.head(self)
        pen.torso(self)
        pen.leg(hip: hip, knee: knee, ankle: ankle, toe: toe, tone: .front)
        switch load {
        case .barbell: pen.plate(grip)
        case .dumbbell: pen.dumbbell(grip)
        case .none: break
        }
        pen.arm(shoulder: shoulder, elbow: elbow, wrist: wrist, hand: hand, tone: .front)
        if load == .barbell { pen.dot(grip, radius: 0.014, tone: .ink) }
        return pen.parts
    }
}

/// Sammelt die Flächen einer Figur. Glieder sind Kapseln, die sich verjüngen.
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

    mutating func leg(hip: Point, knee: Point, ankle: Point, toe: Point?, tone: Tone) {
        let side = normal(ankle, knee)
        let calf = knee.toward(ankle, 0.36).moved(side.x * 0.012, side.y * 0.012)
        capsule(hip, 0.066, knee, 0.041, tone)
        capsule(knee, 0.040, calf, 0.038, tone)
        capsule(calf, 0.038, ankle, 0.021, tone)
        if let toe {
            // Fuß auf dem Ballen, die Ferse oben.
            capsule(ankle.moved(-0.02, -0.012), 0.024, toe, 0.014, tone)
            capsule(ankle, 0.022, ankle.toward(toe, 0.7), 0.018, tone)
        } else {
            shoe(ankle, tone: tone)
        }
    }

    /// Schuh flach auf dem Boden.
    private mutating func shoe(_ ankle: Point, tone: Tone) {
        let s = frame.scale
        let center = frame.point(ankle)
        let floor = center.y + 0.04 * s
        var path = Path()
        var pen = CGPoint(x: center.x - 0.045 * s, y: floor)
        path.move(to: pen)
        func curve(_ cx: CGFloat, _ cy: CGFloat, _ x: CGFloat, _ y: CGFloat) {
            let end = CGPoint(x: pen.x + x * s, y: pen.y + y * s)
            path.addQuadCurve(to: end, control: CGPoint(x: pen.x + cx * s, y: pen.y + cy * s))
            pen = end
        }
        curve(-0.012, -0.045, 0.016, -0.062)
        pen = CGPoint(x: pen.x + 0.055 * s, y: pen.y)
        path.addLine(to: pen)
        curve(0.03, 0.03, 0.085, 0.034)
        curve(0.018, 0.004, 0.016, 0.028)
        path.closeSubpath()
        parts.append(.init(path: path, tone: tone))
    }

    mutating func arm(shoulder: Point, elbow: Point, wrist: Point, hand: Point?, tone: Tone) {
        capsule(shoulder, 0.036, elbow, 0.026, tone)
        capsule(elbow, 0.0265, wrist, 0.017, tone)
        if let hand {
            capsule(wrist, 0.017, hand, 0.020, tone)
        } else {
            dot(wrist, radius: 0.023, tone: tone)
        }
    }

    /// Hals, Kopf, Kinn und Nase.
    mutating func head(_ figure: BodyFigure) {
        let angle = CGFloat(figure.tilt * .pi / 180)
        func place(_ x: CGFloat, _ y: CGFloat) -> Point {
            figure.head.moved(x * cos(angle) - y * sin(angle), x * sin(angle) + y * cos(angle))
        }
        let side = normal(figure.hip, figure.shoulder)
        let neck = figure.shoulder.moved(side.y * 0.012, -side.x * 0.012)
        capsule(neck, 0.044, place(-0.012, -0.03), 0.031, .body)
        dot(place(-0.004, 0.012), radius: 0.053, tone: .body)
        capsule(place(0.006, 0), 0.045, place(0.026, -0.044), 0.020, .body)
        capsule(place(0.042, -0.004), 0.010, place(0.053, -0.012), 0.006, .body)
    }

    /// Becken, Taille und Brustkorb; die Brust wölbt sich leicht nach vorn.
    mutating func torso(_ figure: BodyFigure) {
        let side = normal(figure.hip, figure.shoulder)
        func at(_ share: CGFloat, _ forward: CGFloat) -> Point {
            figure.hip.toward(figure.shoulder, share).moved(-side.x * forward, -side.y * forward)
        }
        capsule(at(0, -0.004), 0.066, at(0.45, 0.004), 0.057, .body)
        capsule(at(0.42, 0.004), 0.057, at(0.8, 0.008), 0.064, .body)
        capsule(at(0.8, 0.008), 0.064, at(1, 0), 0.050, .body)
    }

    /// Scheibe von der Seite als Ring, dahinter bleibt der Körper sichtbar.
    mutating func plate(_ center: Point) {
        let c = frame.point(center)
        let r = BodyFigure.plateRadius * frame.scale
        let circle = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
        parts.append(.init(path: circle, tone: .ink, opacity: 0.14))
        parts.append(.init(path: circle, tone: .ink, line: 0.026 * frame.scale))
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
    let figure: BodyFigure
    /// Ganz in Grau (nicht gewählt).
    var quiet = false
    var showsFloor = true

    var body: some View {
        Canvas { context, size in
            let rect = CGRect(x: 2, y: 2, width: max(size.width - 4, 1), height: max(size.height - 5, 1))
            if showsFloor {
                let floor = Path(CGRect(x: 0, y: rect.maxY, width: size.width, height: 2))
                context.fill(floor, with: .color(Brand.oldArc))
            }
            for part in figure.parts(figure.frame(in: rect)) {
                let color = Self.color(part.tone, quiet: quiet).opacity(part.opacity)
                if let line = part.line {
                    context.stroke(part.path, with: .color(color), lineWidth: line)
                } else {
                    context.fill(part.path, with: .color(color))
                }
            }
        }
        .accessibilityHidden(true)
    }

    static func color(_ tone: BodyFigure.Tone, quiet: Bool = false) -> Color {
        switch tone {
        case .back: return Brand.figureBack
        case .body: return quiet ? Brand.oldArc : Brand.figureBody
        case .front: return quiet ? Brand.figureBody : Brand.figureFront
        case .ink: return quiet ? Brand.steel : Brand.ink
        }
    }
}
