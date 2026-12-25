import SwiftUI
import PhotoCore

/// Gezeichneter Mensch von der Seite: Aufbau-Hilfe, Beispielbild, „Nur Figur“ und Bewegungsbild der Übung (Start und Ende).
/// Maße als Anteil der Körpergröße (Unterschenkel 0,246, Oberschenkel 0,245, Rumpf 0,288), x nach vorn, y nach oben,
/// der Boden liegt bei 0. Alle Haltungen sind am gerenderten Bild geprüft; die Hände liegen an der Stange. Jedes Gelenk liegt in
/// der Mitte seines Glieds, damit das Skelett darüber genau passt.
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

    enum Load: Equatable { case none, barbell, dumbbell, cable }

    /// Worauf der Körper liegt oder sitzt.
    enum Support: Equatable { case bench, seat }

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
    static let upperArm: CGFloat = 0.172
    static let foreArm: CGFloat = 0.150
    /// Oberes Ende des Seils am Latzug.
    static let cableTop: CGFloat = 1.06

    var ankle: Point
    var knee: Point
    var hip: Point
    var shoulder: Point
    var elbow: Point
    var wrist: Point
    /// Mitte der Faust an Stange und Hantel, am Boden die Fingerspitzen.
    var hand: Point
    var head: Point
    /// Neigung des Kopfes in Grad, 0 = Blick geradeaus.
    var tilt: Double
    /// Ballen, wenn der Fuß auf den Zehen steht.
    var toe: Point?
    var backLeg: BackLeg?
    var load: Load = .none
    /// Mitte der Stange oder der Kurzhantel.
    var grip = Point(x: 0, y: 0)
    var support: Support?
    /// Der Muskel, der hier vor allem arbeitet, in seiner eigenen Farbe. Im Technik-Check leer: Dort zählt nur der Winkel.
    var muscle: MuscleGroup?

    // MARK: Haltungen

    /// Gliederkette vom Knöchel aufwärts; Richtungen in Grad.
    private static func chain(ankle: Point, shank a: Double, thigh b: Double, trunk c: Double) -> (knee: Point, hip: Point, shoulder: Point) {
        let knee = ankle.along(a, shank)
        let hip = knee.along(b, thigh)
        return (knee, hip, hip.along(c, trunk))
    }

    /// Ellbogen zwischen Schulter und Handgelenk. `side` 1 oder -1 wählt die Seite; kürzere Längen heißen, der Arm zeigt zum Betrachter.
    private static func bend(_ shoulder: Point, _ wrist: Point, side: CGFloat, upper: CGFloat = upperArm, fore: CGFloat = foreArm) -> Point {
        let whole = max(shoulder.distance(wrist), 0.0001)
        let reach = min(whole, upper + fore - 0.0001)
        let along = (upper * upper - fore * fore + reach * reach) / (2 * reach)
        let out = max(upper * upper - along * along, 0).squareRoot() * side
        let dx = (wrist.x - shoulder.x) / whole
        let dy = (wrist.y - shoulder.y) / whole
        return shoulder.moved(dx * along - dy * out, dy * along + dx * out)
    }

    /// Kniebeuge mit gewähltem Kniewinkel (95 = tief genug, 110 = knapp zu hoch).
    static func squat(kneeAngle: Double, shank lean: Double = 65, trunk back: Double = 50) -> BodyFigure {
        let ankle = Point(x: 0, y: 0.04)
        let c = chain(ankle: ankle, shank: lean, thigh: lean + 180 - kneeAngle, trunk: back)
        let bar = c.shoulder.moved(-0.056, 0.026)
        let wrist = bar.moved(-0.022, -0.038)
        // Je weiter vorgebeugt, desto weiter vorn der Kopf.
        let bent = CGFloat(min(max((84 - back) / 34, 0), 1))
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: bend(c.shoulder, wrist, side: 1, upper: 0.140, fore: 0.120), wrist: wrist, hand: bar,
                          head: c.shoulder.moved(0.030 + 0.058 * bent, 0.134 - 0.026 * bent), tilt: -8 * Double(bent),
                          load: .barbell, grip: bar)
    }

    /// Die Haltung, die der Technik-Check prüft.
    static func standard(_ exercise: Exercise) -> BodyFigure {
        switch exercise {
        case .squat: return squat(kneeAngle: 95)
        case .deadlift: return deadlift(up: false)
        case .lunge: return lunge(down: true)
        case .overheadPress: return press(up: true)
        case .pushup: return pushup(down: true)
        case .plank: return plank
        }
    }

    /// Übungen mit Bewegungsbild (Kennungen der `ExerciseLibrary`): erst Start, dann Ende; beim Halten nur eine Haltung.
    static func motion(_ liftID: String) -> [BodyFigure] {
        switch liftID {
        case "squat":
            return marked([squat(kneeAngle: 172, shank: 86, trunk: 84), squat(kneeAngle: 81, shank: 62, trunk: 52)], .quadriceps)
        case "deadlift": return marked([deadlift(up: false), deadlift(up: true)], .back)
        case "bench_press": return marked([benchPress(down: false), benchPress(down: true)], .chest)
        case "barbell_row": return marked([row(up: false), row(up: true)], .back)
        case "overhead_press": return marked([press(up: false), press(up: true)], .shoulders)
        case "lunge": return marked([lunge(down: false), lunge(down: true)], .quadriceps)
        case "push_up": return marked([pushup(down: false), pushup(down: true)], .chest)
        case "plank": return marked([plank], .abs)
        case "lat_pulldown": return marked([pulldown(down: false), pulldown(down: true)], .back)
        default: return []
        }
    }

    /// Die eine Haltung, an der man die Übung erkennt: gebeugt bei der Kniebeuge, am Boden beim Kreuzheben, oben beim Drücken.
    static func key(_ liftID: String) -> BodyFigure? {
        let poses = motion(liftID)
        return liftID == "deadlift" ? poses.first : poses.last
    }

    private static func marked(_ poses: [BodyFigure], _ muscle: MuscleGroup) -> [BodyFigure] {
        poses.map { pose in
            var figure = pose
            figure.muscle = muscle
            return figure
        }
    }

    private static func deadlift(up: Bool) -> BodyFigure {
        let ankle = Point(x: 0, y: 0.04)
        let c = up ? chain(ankle: ankle, shank: 89, thigh: 92, trunk: 88) : chain(ankle: ankle, shank: 73, thigh: 137, trunk: 24)
        let bar = up ? c.shoulder.moved(0.052, -0.362) : Point(x: 0.062, y: 0.122)
        let wrist = bar.moved(up ? -0.004 : -0.006, 0.046)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: bend(c.shoulder, wrist, side: -1), wrist: wrist, hand: bar,
                          head: up ? c.shoulder.moved(0.026, 0.134) : c.shoulder.moved(0.112, 0.082), tilt: up ? 0 : -34,
                          load: .barbell, grip: bar)
    }

    private static func row(up: Bool) -> BodyFigure {
        let ankle = Point(x: 0, y: 0.04)
        let c = chain(ankle: ankle, shank: 76, thigh: 131, trunk: 28)
        let bar = up ? c.shoulder.moved(-0.150, -0.150) : c.shoulder.moved(0.010, -0.362)
        let wrist = up ? bar.moved(-0.020, 0.044) : bar.moved(-0.002, 0.046)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: bend(c.shoulder, wrist, side: -1), wrist: wrist, hand: bar,
                          head: c.shoulder.moved(0.114, 0.080), tilt: -34, load: .barbell, grip: bar)
    }

    private static func press(up: Bool) -> BodyFigure {
        let ankle = Point(x: 0, y: 0.04)
        let c = chain(ankle: ankle, shank: 90, thigh: up ? 91 : 92, trunk: up ? 88 : 86)
        let bar = up ? c.shoulder.moved(0.004, 0.366) : c.shoulder.moved(0.068, 0.052)
        let wrist = bar.moved(-0.002, -0.046)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: up ? bend(c.shoulder, wrist, side: -1) : bend(c.shoulder, wrist, side: -1, upper: 0.150, fore: 0.130),
                          wrist: wrist, hand: bar, head: c.shoulder.moved(up ? 0.036 : 0.020, 0.134), tilt: up ? 0 : 6,
                          load: .barbell, grip: bar)
    }

    private static func lunge(down: Bool) -> BodyFigure {
        let ankle = Point(x: 0, y: 0.04)
        let c = down ? chain(ankle: ankle, shank: 89, thigh: 176, trunk: 86) : chain(ankle: ankle, shank: 89, thigh: 91, trunk: 88)
        let wrist = c.shoulder.moved(0.014, -0.312)
        let knee = c.hip.moved(-0.05, -0.238)
        let back = knee.moved(-0.236, 0.068)
        let grip = wrist.moved(0.004, -0.038)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: bend(c.shoulder, wrist, side: -1), wrist: wrist, hand: grip,
                          head: c.shoulder.moved(0.032, 0.134), tilt: 0,
                          backLeg: down ? BackLeg(knee: knee, ankle: back, toe: Point(x: back.x + 0.045, y: 0.012)) : nil,
                          load: .dumbbell, grip: grip)
    }

    private static func pushup(down: Bool) -> BodyFigure {
        let ankle = Point(x: 0, y: 0.085)
        let c = down ? chain(ankle: ankle, shank: 4, thigh: 6, trunk: 3.5) : chain(ankle: ankle, shank: 20, thigh: 21, trunk: 21)
        let wrist = Point(x: c.shoulder.x - (down ? 0.155 : 0.012), y: 0.038)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: down ? c.shoulder.moved(-0.166, 0.034) : bend(c.shoulder, wrist, side: -1),
                          wrist: wrist, hand: Point(x: wrist.x + 0.064, y: 0.012),
                          head: c.shoulder.moved(0.132, down ? 0.024 : 0.052), tilt: down ? -62 : -50, toe: Point(x: 0.035, y: 0.012))
    }

    private static var plank: BodyFigure {
        let ankle = Point(x: 0, y: 0.085)
        let c = chain(ankle: ankle, shank: 9, thigh: 10, trunk: 7)
        let elbow = Point(x: c.shoulder.x - 0.005, y: 0.03)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder, elbow: elbow,
                          wrist: elbow.moved(0.145, -0.004), hand: elbow.moved(0.215, -0.016),
                          head: c.shoulder.moved(0.132, 0.026), tilt: -62, toe: Point(x: 0.035, y: 0.012))
    }

    /// Rücklings auf der Bank, die Füße am Boden.
    private static func benchPress(down: Bool) -> BodyFigure {
        let shoulder = Point(x: 0, y: 0.306)
        let hip = shoulder.moved(0.286, -0.012)
        let knee = hip.along(-3, thigh)
        let bar = down ? shoulder.moved(0.082, 0.086) : shoulder.moved(0.018, 0.372)
        let wrist = bar.moved(-0.002, -0.046)
        return BodyFigure(ankle: knee.along(-97, 0.243), knee: knee, hip: hip, shoulder: shoulder,
                          elbow: down ? shoulder.moved(0.070, -0.104) : bend(shoulder, wrist, side: -1), wrist: wrist, hand: bar,
                          head: shoulder.moved(-0.142, 0.014), tilt: 90, load: .barbell, grip: bar, support: .bench)
    }

    /// Sitzend am Seil, die Stange von oben bis zur Brust.
    private static func pulldown(down: Bool) -> BodyFigure {
        let hip = Point(x: 0, y: 0.278)
        let knee = hip.along(2, thigh)
        let shoulder = hip.along(down ? 98 : 93, trunk)
        let bar = down ? shoulder.moved(0.080, 0.030) : shoulder.moved(0.052, 0.372)
        let wrist = bar.moved(-0.002, down ? -0.040 : -0.046)
        return BodyFigure(ankle: knee.along(-92, shank), knee: knee, hip: hip, shoulder: shoulder,
                          elbow: down ? bend(shoulder, wrist, side: -1, upper: 0.160, fore: 0.142) : bend(shoulder, wrist, side: -1),
                          wrist: wrist, hand: bar, head: shoulder.moved(0.030, 0.134), tilt: 12, load: .cable, grip: bar, support: .seat)
    }

    // MARK: Rahmen

    /// Umriss der ganzen Zeichnung in Körpermaßen, unten der Boden.
    var bounds: CGRect {
        var points: [Point] = [ankle, knee, hip, shoulder, elbow, wrist, head, hand]
        if let toe { points.append(toe) }
        if let backLeg { points += [backLeg.knee, backLeg.ankle, backLeg.toe] }
        var box = CGRect(x: ankle.x - 0.06, y: 0, width: 0.17, height: 0.06)
        for point in points {
            box = box.union(CGRect(x: point.x - 0.068, y: max(point.y - 0.068, 0), width: 0.136, height: 0.136))
        }
        // Der Kopf ist größer als ein Gelenk, sonst schnitte der Bildrand den Scheitel ab.
        box = box.union(CGRect(x: head.x - 0.08, y: max(head.y - 0.08, 0), width: 0.16, height: 0.16))
        if load == .barbell {
            let r = Self.plateRadius + 0.013
            box = box.union(CGRect(x: grip.x - r, y: max(grip.y - r, 0), width: 2 * r, height: 2 * r))
        }
        if load == .cable { box = box.union(CGRect(x: grip.x, y: 0, width: 0.001, height: Self.cableTop)) }
        return box
    }

    /// Breite zu Höhe des kleinsten Rahmens, in den jede dieser Haltungen gleich groß passt.
    static func aspect(_ poses: [BodyFigure]) -> CGFloat {
        let boxes = poses.map(\.bounds)
        return (boxes.map(\.width).max() ?? 1) / max(boxes.map(\.height).max() ?? 1, 0.1)
    }

    /// Umrechnung von Körpermaßen in ein Bild: Boden unten, Figur in der Mitte.
    struct Frame {
        var scale: CGFloat
        var origin: CGPoint

        func point(_ p: Point) -> CGPoint { CGPoint(x: origin.x + p.x * scale, y: origin.y - p.y * scale) }
    }

    /// `others` sind Haltungen derselben Übung: Mit ihnen behält der Körper in jedem Bild dieselbe Größe.
    func frame(in rect: CGRect, others: [BodyFigure] = []) -> Frame {
        let box = bounds
        let boxes = [box] + others.map(\.bounds)
        let scale = boxes.map { min(rect.width / $0.width, rect.height / $0.height) }.min() ?? 1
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
    enum Tone { case back, body, cloth, shoe, muscle, gap, steel, pad, plateFace, plateEdge, plateWell, plateHub }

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
            case .back: return flat(quiet ? Brand.line : Brand.figureBack)
            case .body:
                if quiet { return flat(Brand.oldArc) }
                return (gradient: Gradient(colors: [Brand.figureTop, Brand.figureBottom]), top: area.minY, bottom: area.maxY)
            case .gap: return flat(quiet ? Brand.page : Brand.calm)
            case .cloth: return flat(quiet ? Brand.steel : Brand.figureCloth)
            case .shoe: return flat(quiet ? Brand.steel : Brand.muted)
            case .muscle: return flat(quiet ? Brand.steel : Brand.muscle)
            case .steel: return flat(Brand.oldArc)
            case .pad: return flat(Brand.steel)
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
        pen.support(self)
        // Gezeichnet ist die hintere Scheibe. Die vordere läge genau davor und verdeckte Schulter und Arm; von ihr bleibt nur das Ende der Stange.
        if load == .barbell { pen.plate(grip) }
        if load == .cable { pen.cable(grip) }
        if let back = backLeg {
            pen.leg(hip: hip.moved(0.01, 0.002), knee: back.knee, ankle: back.ankle, toe: back.toe, tone: .back)
        }
        pen.head(self)
        pen.limb(shoulder, hip, Build.torso, .body)
        let seat = pen.seatPoint(self)
        pen.dot(seat, radius: 0.058, tone: .body)
        pen.leg(hip: hip, knee: knee, ankle: ankle, toe: toe, tone: .body)
        pen.shorts(self, seat: seat)
        pen.bodyMuscle(self)
        if load == .dumbbell { pen.dumbbell(grip) }
        pen.arm(self)
        // Das Ende der Stange schaut aus der Faust heraus.
        if load == .barbell || load == .cable { pen.dot(grip, radius: 0.0125, tone: .plateHub) }
        return pen.parts
    }
}

/// Umrisse der Glieder: Anteil der Länge, Abstand zur Vorderseite und zur Rückseite. Am Gelenk gleich viel nach beiden Seiten.
private enum Build {
    typealias Cut = (share: CGFloat, front: CGFloat, back: CGFloat)

    static let thigh: [Cut] = [(0, 0.056, 0.056), (0.2, 0.061, 0.062), (0.42, 0.058, 0.055), (0.65, 0.050, 0.046), (0.85, 0.040, 0.038), (1, 0.034, 0.034)]
    static let shank: [Cut] = [(0, 0.034, 0.034), (0.14, 0.030, 0.040), (0.30, 0.027, 0.048), (0.48, 0.025, 0.042), (0.68, 0.021, 0.028),
                               (0.86, 0.018, 0.020), (1, 0.019, 0.019)]
    static let upperArm: [Cut] = [(0, 0.037, 0.037), (0.18, 0.039, 0.039), (0.4, 0.034, 0.036), (0.65, 0.029, 0.031), (0.88, 0.024, 0.024),
                                  (1, 0.0235, 0.0235)]
    static let foreArm: [Cut] = [(0, 0.0235, 0.0235), (0.2, 0.028, 0.026), (0.42, 0.025, 0.023), (0.72, 0.018, 0.017), (1, 0.0145, 0.0145)]
    /// Von der Schulter zur Hüfte.
    static let torso: [Cut] = [(-0.07, 0.020, 0.044), (0.05, 0.048, 0.055), (0.2, 0.064, 0.063), (0.36, 0.065, 0.061), (0.54, 0.056, 0.051),
                               (0.70, 0.051, 0.047), (0.86, 0.053, 0.058), (1, 0.056, 0.062)]
    static let waistband: [Cut] = [(0.80, 0.054, 0.054), (0.90, 0.057, 0.061), (1, 0.058, 0.064)]
    static let shortsLeg: [Cut] = [(0, 0.058, 0.064), (0.2, 0.063, 0.067), (0.38, 0.062, 0.060), (0.50, 0.061, 0.057)]
    /// Kopf im Profil um seine Mitte, x nach vorn: nur der Umriss, kein Gesicht.
    static let head: [(x: CGFloat, y: CGFloat)] = [
        (-0.058, 0.012), (-0.052, 0.046), (-0.022, 0.073), (0.018, 0.074), (0.046, 0.053), (0.053, 0.026), (0.062, 0), (0.053, -0.012),
        (0.052, -0.034), (0.040, -0.053), (0.018, -0.054), (-0.004, -0.042), (-0.032, -0.036), (-0.052, -0.016)
    ]
    /// Schuh um den Knöchel.
    static let shoe: [(x: CGFloat, y: CGFloat)] = [
        (-0.020, 0.012), (0.019, 0.010), (0.048, -0.010), (0.090, -0.020), (0.107, -0.031), (0.100, -0.0395), (0.040, -0.040),
        (-0.030, -0.040), (-0.041, -0.028), (-0.030, -0.006)
    ]
}

/// Sammelt die Flächen einer Figur: ein Mensch im Profil mit kurzer Hose und Schuhen, ohne Gesicht.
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

    /// Weiche offene Linie durch alle Punkte. `path` ist leer oder steht schon an einem Rand.
    private func run(_ spots: [CGPoint], into path: inout Path) {
        guard let first = spots.first else { return }
        if path.isEmpty { path.move(to: first) } else { path.addLine(to: first) }
        for i in 0..<(spots.count - 1) {
            let before = spots[max(i - 1, 0)]
            let from = spots[i]
            let to = spots[i + 1]
            let after = spots[min(i + 2, spots.count - 1)]
            path.addCurve(to: to, control1: CGPoint(x: from.x + (to.x - before.x) / 6, y: from.y + (to.y - before.y) / 6),
                          control2: CGPoint(x: to.x - (after.x - from.x) / 6, y: to.y - (after.y - from.y) / 6))
        }
    }

    /// Stelle im Bild: `share` der Strecke von `a` nach `b`, `out` quer dazu nach vorn (minus: nach hinten).
    private func spot(_ a: Point, _ b: Point, _ share: CGFloat, _ out: CGFloat) -> CGPoint {
        let side = normal(a, b)
        return frame.point(a.toward(b, share).moved(side.x * out, side.y * out))
    }

    /// Ein Glied nach seinem Umriss, an echten Gelenken rund. `grow` macht es für den Spalt ringsum breiter.
    mutating func limb(_ a: Point, _ b: Point, _ build: [Build.Cut], _ tone: Tone, grow: CGFloat = 0) {
        guard let first = build.first, let last = build.last else { return }
        var path = Path()
        run(build.map { spot(a, b, $0.share, $0.front + grow) }, into: &path)
        run(build.reversed().map { spot(a, b, $0.share, -$0.back - grow) }, into: &path)
        path.closeSubpath()
        parts.append(.init(path: path, tone: tone))
        if first.share <= 0 { dot(a.toward(b, first.share), radius: min(first.front, first.back) + grow, tone: tone) }
        if last.share >= 1 { dot(b, radius: min(last.front, last.back) + grow, tone: tone) }
    }

    mutating func leg(hip: Point, knee: Point, ankle: Point, toe: Point?, tone: Tone) {
        limb(hip, knee, Build.thigh, tone)
        limb(knee, ankle, Build.shank, tone)
        let shoe: Tone = tone == .back ? .back : .shoe
        if let toe {
            // Fuß auf dem Ballen, die Ferse oben.
            blob([ankle.moved(-0.024, 0.010), ankle.moved(0.012, 0.020), toe.moved(0.020, 0.012), toe.moved(0.024, -0.004),
                  toe.moved(0, -0.012), ankle.moved(-0.018, -0.026)], tone: shoe)
        } else {
            blob(Build.shoe.map { ankle.moved($0.x, $0.y) }, tone: shoe)
        }
    }

    /// Mitte des Gesäßes: im Stehen knapp hinter der Hüfte, gebeugt außen im Winkel zwischen Rumpf und Bein.
    func seatPoint(_ figure: BodyFigure) -> Point {
        let hip = figure.hip
        let trunk = max(figure.shoulder.distance(hip), 0.0001)
        let thigh = max(figure.knee.distance(hip), 0.0001)
        var x = (hip.x - figure.shoulder.x) / trunk + (hip.x - figure.knee.x) / thigh
        var y = (hip.y - figure.shoulder.y) / trunk + (hip.y - figure.knee.y) / thigh
        let bent = min(hypot(x, y), 1)
        let front = normal(figure.shoulder, hip)
        x = x * bent - front.x * (1 - bent)
        y = y * bent - front.y * (1 - bent)
        let length = max(hypot(x, y), 0.0001)
        let out = 0.004 + 0.008 * bent
        return hip.moved(x / length * out, y / length * out)
    }

    mutating func shorts(_ figure: BodyFigure, seat: Point) {
        limb(figure.shoulder, figure.hip, Build.waistband, .cloth)
        dot(seat, radius: 0.062, tone: .cloth)
        limb(figure.hip, figure.knee, Build.shortsLeg, .cloth)
    }

    // MARK: Muskeln

    /// Muskelbauch: außen genau am Rand des Glieds entlang, innen im Bogen bis `depth`.
    private mutating func belly(_ a: Point, _ b: Point, _ build: [Build.Cut], front: Bool, from start: CGFloat, to end: CGFloat, depth: CGFloat) {
        let sign: CGFloat = front ? 1 : -1
        func edge(_ share: CGFloat) -> CGFloat {
            func out(_ cut: Build.Cut) -> CGFloat { front ? cut.front : cut.back }
            for i in 1..<build.count where share <= build[i].share {
                let part = (share - build[i - 1].share) / (build[i].share - build[i - 1].share)
                return out(build[i - 1]) + (out(build[i]) - out(build[i - 1])) * part * part * (3 - 2 * part)
            }
            return build.last.map(out) ?? 0
        }
        let angles = (0...10).map { CGFloat.pi * CGFloat($0) / 10 }
        var outer: [CGPoint] = []
        var inner: [CGPoint] = []
        for angle in angles {
            let share = start + (end - start) * (1 - cos(angle)) / 2
            outer.append(spot(a, b, share, sign * edge(share)))
            inner.append(spot(a, b, share, sign * (edge(share) - depth * sin(angle))))
        }
        var path = Path()
        run(outer, into: &path)
        run(inner.reversed(), into: &path)
        path.closeSubpath()
        parts.append(.init(path: path, tone: .muscle))
    }

    /// Muskeln an Rumpf und Bein; die Schulter sitzt am Arm und kommt mit ihm.
    mutating func bodyMuscle(_ figure: BodyFigure) {
        let shoulder = figure.shoulder
        let hip = figure.hip
        switch figure.muscle {
        case .quadriceps: belly(hip, figure.knee, Build.thigh, front: true, from: 0.10, to: 0.94, depth: 0.052)
        case .chest: belly(shoulder, hip, Build.torso, front: true, from: 0.06, to: 0.46, depth: 0.056)
        case .back: belly(shoulder, hip, Build.torso, front: false, from: 0.04, to: 0.74, depth: 0.062)
        case .abs: belly(shoulder, hip, Build.torso, front: true, from: 0.42, to: 0.98, depth: 0.034)
        default: break
        }
    }

    // MARK: Arm und Hand

    /// Arm vor dem Körper; ein schmaler Spalt trennt beide.
    mutating func arm(_ figure: BodyFigure) {
        limb(figure.shoulder, figure.elbow, Build.upperArm, .gap, grow: 0.006)
        limb(figure.elbow, figure.wrist, Build.foreArm, .gap, grow: 0.006)
        hand(figure, tone: .gap, grow: 0.005)
        limb(figure.shoulder, figure.elbow, Build.upperArm, .body)
        if figure.muscle == .shoulders {
            capsule(figure.shoulder, 0.0365, figure.shoulder.toward(figure.elbow, 0.42), 0.021, .muscle)
        }
        limb(figure.elbow, figure.wrist, Build.foreArm, .body)
        hand(figure, tone: .body, grow: 0)
    }

    /// Die Hand: um die Stange geschlossen, um den Griff der Kurzhantel oder flach am Boden.
    private mutating func hand(_ figure: BodyFigure, tone: Tone, grow: CGFloat) {
        let wrist = figure.wrist
        let grip = figure.grip
        switch figure.load {
        case .none:
            let middle = wrist.toward(figure.hand, 0.45)
            capsule(wrist, 0.015 + grow, middle, 0.014 + grow, tone)
            capsule(middle, 0.014 + grow, figure.hand, 0.009 + grow, tone)
        case .dumbbell:
            capsule(wrist, 0.0155 + grow, grip.moved(0, 0.010), 0.022 + grow, tone)
            capsule(grip.moved(-0.014, -0.002), 0.018 + grow, grip.moved(0.016, -0.002), 0.017 + grow, tone)
        case .barbell, .cable:
            capsule(wrist, 0.0145 + grow, grip, 0.024 + grow, tone)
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

    /// Hals und Kopf im Profil.
    mutating func head(_ figure: BodyFigure) {
        let angle = CGFloat(figure.tilt * .pi / 180)
        func place(_ x: CGFloat, _ y: CGFloat) -> Point {
            figure.head.moved(x * cos(angle) - y * sin(angle), x * sin(angle) + y * cos(angle))
        }
        capsule(figure.shoulder.toward(figure.head, 0.14), 0.043, place(-0.012, -0.022), 0.033, .body)
        blob(Build.head.map { place($0.x, $0.y) }, tone: .body)
    }

    // MARK: Gerät

    /// Rechteck mit runden Ecken, `x` und `top` in Körpermaßen.
    private mutating func block(_ x: CGFloat, top: CGFloat, width: CGFloat, height: CGFloat, _ tone: Tone) {
        let corner = frame.point(Point(x: x, y: top))
        let s = frame.scale
        let rect = CGRect(x: corner.x, y: corner.y, width: width * s, height: height * s)
        parts.append(.init(path: Path(roundedRect: rect, cornerRadius: min(width, height) * 0.45 * s), tone: tone))
    }

    /// Bank unter dem Rücken oder Sitz unter dem Gesäß.
    mutating func support(_ figure: BodyFigure) {
        switch figure.support {
        case .bench:
            let left = figure.shoulder.x - 0.215
            let right = figure.hip.x + 0.045
            let top = figure.shoulder.y - 0.068
            for x in [left + 0.09, right - 0.10] {
                block(x, top: top - 0.02, width: 0.024, height: top - 0.02, .steel)
                block(x - 0.04, top: 0.018, width: 0.104, height: 0.018, .steel)
            }
            block(left, top: top, width: right - left, height: 0.036, .pad)
        case .seat:
            let hip = figure.hip
            block(hip.x - 0.012, top: hip.y - 0.08, width: 0.024, height: hip.y - 0.08, .steel)
            block(hip.x - 0.09, top: 0.018, width: 0.18, height: 0.018, .steel)
            block(hip.x - 0.10, top: hip.y - 0.062, width: 0.22, height: 0.036, .pad)
        case nil:
            break
        }
    }

    /// Seil vom Griff nach oben.
    mutating func cable(_ grip: Point) {
        block(grip.x - 0.003, top: BodyFigure.cableTop, width: 0.006, height: BodyFigure.cableTop - grip.y, .steel)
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
        parts.append(.init(path: circle(0.80), tone: .plateWell))
    }

    mutating func dumbbell(_ center: Point) {
        let c = frame.point(center)
        let s = frame.scale
        func part(_ dx: CGFloat, _ width: CGFloat, _ height: CGFloat) {
            let rect = CGRect(x: c.x + (dx - width / 2) * s, y: c.y - height / 2 * s, width: width * s, height: height * s)
            parts.append(.init(path: Path(roundedRect: rect, cornerRadius: 0.006 * s), tone: .plateWell))
        }
        part(0, 0.14, 0.013)
        part(-0.060, 0.034, 0.078)
        part(0.060, 0.034, 0.078)
    }
}

/// Start und Ende der Bewegung nebeneinander auf einer Bodenlinie, beide gleich groß.
struct MotionPair: View {
    let poses: [BodyFigure]

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            ForEach(Array(poses.enumerated()), id: \.offset) { index, pose in
                VStack(spacing: 6) {
                    BodyFigureView(figure: pose, others: poses)
                        .aspectRatio(BodyFigure.aspect(poses), contentMode: .fit)
                        .frame(maxHeight: 172)
                    if poses.count > 1 {
                        Text(index == 0 ? T("liftpage.howto.start") : T("liftpage.howto.end"))
                            .font(Brand.font(.subheadline))
                            .foregroundStyle(Brand.muted)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Die Figur als Ansicht: passt sich in ihren Rahmen, der Boden liegt unten.
struct BodyFigureView: View {
    @Environment(\.colorScheme) private var scheme
    let figure: BodyFigure
    /// Ganz in Grau (nicht gewählt).
    var quiet = false
    var showsFloor = true
    /// Die übrigen Haltungen derselben Übung, damit der Körper überall gleich groß ist.
    var others: [BodyFigure] = []

    var body: some View {
        let plate = LoadColors.of(scheme).plate
        Canvas { context, size in
            let rect = CGRect(x: 2, y: 2, width: max(size.width - 4, 1), height: max(size.height - 5, 1))
            if showsFloor {
                let floor = Path(CGRect(x: 0, y: rect.maxY, width: size.width, height: 2))
                context.fill(floor, with: .color(Brand.oldArc))
            }
            for part in figure.parts(figure.frame(in: rect, others: others)) {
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
