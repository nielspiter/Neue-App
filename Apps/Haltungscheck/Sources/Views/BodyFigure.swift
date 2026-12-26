import SwiftUI
import PhotoCore

/// Mensch von der Seite: Aufbau-Hilfe, Beispielbild, „Nur Figur“ und Bewegungsbild der Übung (Start und Ende).
/// Feste Haltungen zeigt `BodyFigureView` als fertiges Bild (`art`: immer derselbe Mann, mit KI erzeugt, zugeschnitten mit `tools/figuren`);
/// nur Zwischenstände mit frei gewählten Winkeln zeichnet `parts` aus den Gelenken.
/// Maße als Anteil der Körpergröße (Unterschenkel 0,246, Oberschenkel 0,245, Rumpf 0,288), x nach vorn, y nach oben,
/// der Boden liegt bei 0. Diese Maße legen Rahmen und Größe jedes Bildes fest; die Hände liegen an der Stange. Jedes Gelenk liegt in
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
    /// Name des fertigen Bildes im Katalog; leer bei Haltungen mit frei gewählten Winkeln.
    var art: String?
    /// Wo die Gelenke im fertigen Bild liegen (0 bis 1, oben links beginnend), am Bild selbst ausgemessen.
    /// Mit ihnen zeigen Beispiel und Technik-Check das Bild, und jede Linie liegt genau auf dem Körper.
    var joints: BodyPose?

    /// Ausgemessene Gelenke der Bilder im Technik-Check. Wer ein Bild tauscht, misst sie neu (`tools/figuren/figuren.py gelenke`).
    private static let measured: [String: BodyPose] = [
        "figur-example-squat": spots((0.730, 0.211), (0.527, 0.306), (0.379, 0.427), (0.418, 0.309),
                                     (0.231, 0.544), (0.466, 0.670), (0.344, 0.917)),
        "figur-example-squat-start": spots((0.630, 0.130), (0.560, 0.250), (0.430, 0.380), (0.380, 0.270),
                                           (0.480, 0.530), (0.495, 0.705), (0.465, 0.920)),
        "figur-check-squat": spots((0.660, 0.170), (0.495, 0.305), (0.400, 0.450), (0.380, 0.310),
                                   (0.270, 0.585), (0.595, 0.675), (0.395, 0.910)),
        "figur-check-deadlift": spots((0.690, 0.150), (0.505, 0.270), (0.455, 0.500), (0.405, 0.720),
                                      (0.240, 0.425), (0.445, 0.610), (0.340, 0.905)),
        "figur-check-lunge": spots((0.560, 0.150), (0.470, 0.320), (0.460, 0.500), (0.485, 0.660),
                                   (0.490, 0.620), (0.730, 0.650), (0.725, 0.905)),
        "figur-check-overhead_press": spots((0.570, 0.290), (0.395, 0.370), (0.400, 0.265), (0.405, 0.165),
                                            (0.420, 0.610), (0.430, 0.760), (0.390, 0.935)),
        "figur-check-plank": spots((0.770, 0.380), (0.640, 0.450), (0.645, 0.920), (0.750, 0.940),
                                   (0.430, 0.520), (0.270, 0.610), (0.135, 0.670)),
        "figur-check-pushup": spots((0.770, 0.450), (0.640, 0.500), (0.515, 0.450), (0.525, 0.880),
                                    (0.425, 0.530), (0.270, 0.570), (0.135, 0.620))
    ]

    private static func spots(_ head: (Double, Double), _ shoulder: (Double, Double), _ elbow: (Double, Double), _ wrist: (Double, Double),
                              _ hip: (Double, Double), _ knee: (Double, Double), _ ankle: (Double, Double)) -> BodyPose {
        func spot(_ p: (Double, Double)) -> PosePoint { PosePoint(x: p.0, y: p.1) }
        return BodyPose(head: spot(head), shoulder: spot(shoulder), elbow: spot(elbow), wrist: spot(wrist),
                        hip: spot(hip), knee: spot(knee), ankle: spot(ankle))
    }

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

    /// Beispiel im Technik-Check: eine etwas zu hohe Kniebeuge und ihr Stand davor als fertige Bilder. Gemessen wird immer das Bild
    /// (`pose`), wie bei einem echten Video: Das Knie ist darin 110° gebeugt.
    static func example(start: Bool = false) -> BodyFigure {
        var figure = start ? squat(kneeAngle: 174, shank: 86, trunk: 84) : squat(kneeAngle: 108.6)
        figure.show(start ? "figur-example-squat-start" : "figur-example-squat")
        return figure
    }

    /// Die Haltung, die der Technik-Check prüft.
    static func standard(_ exercise: Exercise) -> BodyFigure {
        var figure = checked(exercise)
        figure.show("figur-check-" + exercise.rawValue)
        return figure
    }

    private mutating func show(_ name: String) {
        art = name
        joints = Self.measured[name]
    }

    private static func checked(_ exercise: Exercise) -> BodyFigure {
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
        poses(liftID).enumerated().map { index, pose in
            var figure = pose
            figure.art = "figur-\(liftID)-\(index)"
            return figure
        }
    }

    private static func poses(_ liftID: String) -> [BodyFigure] {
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
        let toe = Point(x: knee.x - 0.191, y: 0.012)
        // Der hintere Fuß steht auf den Zehen; der Knöchel ist genau eine Fußlänge davon entfernt.
        let raised = knee.moved(-0.236, 0.068)
        let back = toe.toward(raised, 0.081 / toe.distance(raised))
        let grip = wrist.moved(0.004, -0.038)
        return BodyFigure(ankle: ankle, knee: c.knee, hip: c.hip, shoulder: c.shoulder,
                          elbow: bend(c.shoulder, wrist, side: -1), wrist: wrist, hand: grip,
                          head: c.shoulder.moved(0.032, 0.134), tilt: 0,
                          backLeg: down ? BackLeg(knee: knee, ankle: back, toe: toe) : nil,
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

    /// Wo das fertige Bild liegt: Es zeigt ringsum etwas mehr als `bounds`, weil Scheibe und Hände schräg gesehen darüber hinausragen.
    /// Dazu passen die Ausschnitte `RAHMEN` in `tools/figuren/figuren.py`.
    func artRect(_ frame: Frame) -> CGRect {
        let box = bounds
        let corner = frame.point(Point(x: box.minX - 0.10, y: box.maxY + 0.05))
        return CGRect(x: corner.x, y: corner.y, width: (box.width + 0.20) * frame.scale, height: (box.maxY + 0.08) * frame.scale)
    }

    /// Gelenkpunkte in Bildkoordinaten 0 bis 1 (für Beispielbilder und Tests).
    func pose(in rect: CGRect, of size: CGSize) -> BodyPose {
        let fitted = self.frame(in: rect)
        func spot(_ p: Point) -> PosePoint {
            let q = fitted.point(p)
            return PosePoint(x: Double(q.x / size.width), y: Double(q.y / size.height))
        }
        if let joints {
            let place = artRect(fitted)
            func seen(_ p: PosePoint?) -> PosePoint? {
                p.map { PosePoint(x: (Double(place.minX) + $0.x * Double(place.width)) / Double(size.width),
                                  y: (Double(place.minY) + $0.y * Double(place.height)) / Double(size.height)) }
            }
            return BodyPose(head: seen(joints.head), shoulder: seen(joints.shoulder), elbow: seen(joints.elbow), wrist: seen(joints.wrist),
                            hip: seen(joints.hip), knee: seen(joints.knee), ankle: seen(joints.ankle))
        }
        return BodyPose(head: spot(head), shoulder: spot(shoulder), elbow: spot(elbow), wrist: spot(wrist),
                        hip: spot(hip), knee: spot(knee), ankle: spot(ankle))
    }
}

// MARK: Zeichnung

extension BodyFigure {
    /// Woraus eine Fläche ist. `cast` ist der weiche Schatten des Arms auf dem Körper, `brow` die Andeutung einer Braue.
    enum Tone { case back, skin, hair, brow, shirt, shorts, shoe, sole, cast, steel, plateFace, plateEdge, plateGroove, plateWell }

    /// Eine Fläche der Zeichnung; mit `line` nur der Rand.
    struct Part {
        let path: Path
        let tone: Tone
        var line: CGFloat?
        /// Wie stark der Kernschatten rechts unten und das Licht links oben sind. 0 lässt die Fläche flach.
        var shade: CGFloat = 0
        var light: CGFloat = 0
        /// Nur innerhalb dieser Fläche zeichnen.
        var clip: Path?

        /// Farben von oben nach unten.
        func colors(plate: LoadTone) -> Gradient {
            switch tone {
            case .back: return Gradient(colors: [Brand.figureBack, Brand.figureBack])
            case .skin: return Gradient(colors: [Brand.skinTop, Brand.skinBottom])
            case .hair: return Gradient(colors: [Brand.hairTop, Brand.hairBottom])
            case .brow: return Gradient(colors: [Brand.hairBottom, Brand.hairBottom])
            case .shirt: return Gradient(colors: [Brand.shirtTop, Brand.shirtBottom])
            case .shorts: return Gradient(colors: [Brand.shortsTop, Brand.shortsBottom])
            case .shoe: return Gradient(colors: [Brand.shoeTop, Brand.shoeBottom])
            case .sole: return Gradient(colors: [Brand.soleTop, Brand.soleBottom])
            case .cast: return Gradient(colors: [Brand.figureCast, Brand.figureCast])
            case .plateGroove: return Gradient(colors: [Brand.figureShade.opacity(0.5), Brand.figureShade.opacity(0.5)])
            case .steel: return LoadColors.steelFace
            case .plateFace: return plate.faces
            case .plateEdge: return plate.edges
            case .plateWell: return plate.wells
            }
        }

        /// Haut wird im Schatten braun, Stoff blaugrau; mit einem einzigen Ton sähe Haut grau aus.
        var shadeColor: Color {
            switch tone {
            case .skin, .back: return Brand.skinShade
            case .hair: return Brand.hairShade
            case .shirt: return Brand.shirtShade
            default: return Brand.figureShade
            }
        }
    }

    /// Alle Flächen von hinten nach vorn: ein Mensch im Profil mit Hemd, kurzer Hose und Schuhen.
    func parts(_ frame: Frame) -> [Part] {
        var pen = FigurePen(frame: frame)
        // Nur für gezeichnete Haltungen (die fertigen Bilder bringen ihre Scheiben mit): Gezeichnet ist die hintere Scheibe. Die vordere läge genau davor und verdeckte Schulter und Arm; von ihr bleibt nur das Ende der Stange.
        if load == .barbell { pen.plate(grip) }
        pen.head(self)
        if let back = backLeg { pen.leg(hip: hip, knee: back.knee, ankle: back.ankle, toe: back.toe, tone: .back) }
        pen.leg(hip: hip, knee: knee, ankle: ankle, toe: toe, tone: .skin)
        pen.clothes(self)
        if load == .dumbbell { pen.dumbbell(grip) }
        pen.arm(self)
        return pen.parts
    }

    /// Licht von links oben: die Fläche, dann ihr Kernschatten rechts unten und das Licht links oben, beides in feinen Stufen,
    /// die zusammen weich auslaufen. `scale` ist die Körpergröße im Bild.
    static func draw(_ parts: [Part], in cg: CGContext, area: CGRect, plate: LoadTone, scale: CGFloat) {
        for part in parts {
            cg.saveGState()
            if let clip = part.clip {
                cg.addPath(clip.cgPath)
                cg.clip()
            }
            if part.tone == .cast {
                cast(part.path, in: cg, scale: scale)
            } else {
                fill(part, in: cg, area: area, plate: plate)
                rim(part.path, in: cg, color: part.shadeColor, strength: 0.62 * part.shade, reach: -0.034 * scale)
                rim(part.path, in: cg, color: .white, strength: 0.40 * part.light, reach: 0.020 * scale)
            }
            cg.restoreGState()
        }
    }

    /// Weicher Schatten am Boden, wo Füße und Hände ihn berühren.
    func drawGround(in cg: CGContext, frame: Frame) {
        var spots = [toe ?? ankle.moved(0.035, 0)]
        if let backLeg { spots.append(backLeg.toe) }
        if load == .none { spots.append(hand) }
        let scale = frame.scale
        cg.setFillColor(UIColor(Brand.figureShade).withAlphaComponent(0.035).cgColor)
        for spot in spots {
            let center = frame.point(Point(x: spot.x, y: 0))
            for step in 1...8 {
                let wide = (0.05 + 0.018 * CGFloat(step)) * scale
                let high = (0.003 + 0.0012 * CGFloat(step)) * scale
                cg.fillEllipse(in: CGRect(x: center.x - wide, y: center.y - high, width: 2 * wide, height: 2 * high))
            }
        }
    }

    /// Grundfläche mit Verlauf; danach ist auf sie zugeschnitten.
    private static func fill(_ part: Part, in cg: CGContext, area: CGRect, plate: LoadTone) {
        let stops = part.colors(plate: plate).stops
        let colors = stops.map { UIColor($0.color).cgColor }
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray,
                                        locations: stops.map(\.location)) else { return }
        cg.addPath(part.path.cgPath)
        if let line = part.line {
            cg.setLineWidth(line)
            cg.setLineCap(.round)
            cg.replacePathWithStrokedPath()
        }
        cg.clip()
        // Über den Körper läuft der Verlauf als Ganzes, damit man keine Nähte sieht, über ein Teil der Scheibe für sich.
        let own = part.path.boundingRect
        let isGear = [Tone.plateFace, .plateEdge, .plateWell, .steel].contains(part.tone)
        cg.drawLinearGradient(gradient, start: CGPoint(x: 0, y: isGear ? own.minY : area.minY), end: CGPoint(x: 0, y: isGear ? own.maxY : area.maxY),
                              options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }

    /// Was eine verschobene Kopie der Fläche frei lässt, in zehn Stufen: Das ergibt einen weichen Rand auf einer Seite.
    private static func rim(_ path: Path, in cg: CGContext, color: Color, strength: CGFloat, reach: CGFloat) {
        guard strength > 0 else { return }
        let steps = 10
        let around = path.boundingRect.insetBy(dx: -abs(reach) * 2 - 4, dy: -abs(reach) * 2 - 4)
        cg.setFillColor(UIColor(color).withAlphaComponent(strength / CGFloat(steps)).cgColor)
        for step in 1...steps {
            let shift = reach * CGFloat(step) / CGFloat(steps)
            cg.addRect(around)
            cg.addPath(path.offsetBy(dx: shift, dy: shift * 0.8).cgPath)
            cg.fillPath(using: .evenOdd)
        }
    }

    private static func cast(_ path: Path, in cg: CGContext, scale: CGFloat) {
        let steps = 6
        cg.setFillColor(UIColor(Brand.figureCast).withAlphaComponent(0.34 / CGFloat(steps)).cgColor)
        for step in 1...steps {
            let share = CGFloat(step) / CGFloat(steps)
            cg.addPath(path.offsetBy(dx: (0.010 * share + 0.002) * scale, dy: 0.014 * share * scale).cgPath)
            cg.fillPath()
        }
    }
}

/// Umrisse der Glieder: Anteil der Länge, Abstand zur Vorderseite und zur Rückseite. Am Gelenk gleich viel nach beiden Seiten.
private enum Build {
    typealias Cut = (share: CGFloat, front: CGFloat, back: CGFloat)
    typealias Outline = [(x: CGFloat, y: CGFloat)]

    static let thigh: [Cut] = [(0, 0.056, 0.060), (0.12, 0.060, 0.062), (0.30, 0.063, 0.057), (0.50, 0.058, 0.049), (0.72, 0.047, 0.041),
                               (0.88, 0.040, 0.037), (1, 0.036, 0.036)]
    static let shank: [Cut] = [(0, 0.036, 0.036), (0.10, 0.0335, 0.038), (0.24, 0.028, 0.047), (0.36, 0.026, 0.047), (0.52, 0.024, 0.037),
                               (0.70, 0.021, 0.026), (0.86, 0.019, 0.021), (1, 0.021, 0.022)]
    static let upperArm: [Cut] = [(0, 0.037, 0.037), (0.20, 0.037, 0.038), (0.42, 0.034, 0.035), (0.60, 0.032, 0.031), (0.82, 0.026, 0.027),
                                  (1, 0.024, 0.024)]
    static let foreArm: [Cut] = [(0, 0.024, 0.024), (0.16, 0.028, 0.027), (0.34, 0.028, 0.025), (0.58, 0.022, 0.020), (0.82, 0.016, 0.0155),
                                 (1, 0.0145, 0.0145)]
    /// Hemd von der Schulter bis zum Bund.
    static let torso: [Cut] = [(-0.07, 0.016, 0.036), (-0.02, 0.040, 0.060), (0.08, 0.060, 0.073), (0.20, 0.071, 0.073), (0.34, 0.069, 0.066),
                               (0.50, 0.061, 0.056), (0.66, 0.058, 0.053), (0.80, 0.061, 0.060), (0.93, 0.063, 0.071)]
    static let sleeve: [Cut] = [(0, 0.043, 0.045), (0.20, 0.045, 0.046), (0.36, 0.045, 0.046), (0.50, 0.044, 0.045)]
    static let shortsLeg: [Cut] = [(0, 0.066, 0.070), (0.20, 0.071, 0.070), (0.40, 0.072, 0.064), (0.58, 0.068, 0.061)]
    static let waistband: [Cut] = [(0.85, 0.0645, 0.0695), (0.90, 0.0655, 0.0730), (0.95, 0.066, 0.0755)]
    /// Kopf im Profil um seine Mitte, x nach vorn: Stirn, Nase, Lippen und Kinn nur als Umriss.
    static let head: Outline = [
        (0.056, 0.012), (0.053, 0.027), (0.046, 0.046), (0.039, 0.062), (0.021, 0.076), (-0.002, 0.082), (-0.026, 0.078), (-0.047, 0.066),
        (-0.063, 0.047), (-0.070, 0.024), (-0.068, 0), (-0.055, -0.018), (-0.035, -0.027), (-0.018, -0.033), (-0.002, -0.045), (0.022, -0.055),
        (0.038, -0.058), (0.050, -0.052), (0.0515, -0.040), (0.054, -0.027), (0.0535, -0.018), (0.063, -0.010), (0.061, 0)
    ]
    static let hair: Outline = [
        (0.046, 0.050), (0.039, 0.062), (0.021, 0.076), (-0.002, 0.082), (-0.026, 0.078), (-0.047, 0.066), (-0.063, 0.047), (-0.070, 0.024),
        (-0.068, 0), (-0.057, -0.018), (-0.046, -0.020), (-0.036, -0.009), (-0.026, 0), (-0.018, 0.013), (-0.008, 0.018), (-0.002, 0.009),
        (0.004, 0.020), (0.010, 0.034), (0.026, 0.043)
    ]
    static let ear: Outline = [(-0.012, 0.016), (-0.002, 0.014), (0.001, 0.002), (-0.004, -0.012), (-0.012, -0.018), (-0.018, -0.008), (-0.020, 0.006)]
    /// Schuh und Sohle um den Knöchel.
    static let shoe: Outline = [
        (-0.024, 0.014), (0, 0.010), (0.020, 0.012), (0.040, 0), (0.070, -0.010), (0.094, -0.018), (0.102, -0.029), (0.060, -0.030),
        (-0.036, -0.030), (-0.038, -0.012)
    ]
    static let sole: Outline = [
        (-0.036, -0.024), (0.030, -0.027), (0.100, -0.025), (0.104, -0.031), (0.096, -0.0395), (0.030, -0.040), (-0.032, -0.040), (-0.040, -0.033)
    ]
}

/// Sammelt die Flächen einer Figur.
private struct FigurePen {
    typealias Point = BodyFigure.Point
    typealias Tone = BodyFigure.Tone

    let frame: BodyFigure.Frame
    var parts: [BodyFigure.Part] = []
    /// Alles, worauf der Schatten des Arms fallen kann.
    private var body = Path()

    init(frame: BodyFigure.Frame) { self.frame = frame }

    private mutating func put(_ path: Path, _ tone: Tone, shade: CGFloat = 1, light: CGFloat = 1) {
        parts.append(.init(path: path, tone: tone, shade: shade, light: light))
    }

    // MARK: Formen

    private func dot(_ center: Point, _ radius: CGFloat) -> Path {
        let c = frame.point(center)
        let r = radius * frame.scale
        return Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
    }

    /// Kapsel von `a` nach `b` mit zwei Radien: zwei Kreise und die Fläche zwischen den Tangenten.
    private func capsule(_ a: Point, _ ra: CGFloat, _ b: Point, _ rb: CGFloat) -> Path {
        let ends = dot(a, ra).union(dot(b, rb))
        let length = a.distance(b)
        guard length > abs(ra - rb) else { return ends }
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
        return path.union(ends)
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

    /// Ein Glied nach seinem Umriss, an echten Gelenken rund.
    private func limb(_ a: Point, _ b: Point, _ build: [Build.Cut]) -> Path {
        guard let first = build.first, let last = build.last else { return Path() }
        let side = normal(a, b)
        func spot(_ share: CGFloat, _ out: CGFloat) -> CGPoint {
            frame.point(a.toward(b, share).moved(side.x * out, side.y * out))
        }
        var path = Path()
        run(build.map { spot($0.share, $0.front) }, into: &path)
        run(build.reversed().map { spot($0.share, -$0.back) }, into: &path)
        path.closeSubpath()
        if first.share <= 0 { path = path.union(dot(a.toward(b, first.share), min(first.front, first.back))) }
        if last.share >= 1 { path = path.union(dot(b, min(last.front, last.back))) }
        return path
    }

    /// Weiche geschlossene Linie durch alle Punkte (Catmull-Rom).
    private func blob(_ points: [Point]) -> Path {
        let spots = points.map { frame.point($0) }
        let count = spots.count
        var path = Path()
        guard count > 2 else { return path }
        path.move(to: spots[0])
        for i in 0..<count {
            let before = spots[(i + count - 1) % count]
            let from = spots[i]
            let to = spots[(i + 1) % count]
            let after = spots[(i + 2) % count]
            path.addCurve(to: to, control1: CGPoint(x: from.x + (to.x - before.x) / 6, y: from.y + (to.y - before.y) / 6),
                          control2: CGPoint(x: to.x - (after.x - from.x) / 6, y: to.y - (after.y - from.y) / 6))
        }
        path.closeSubpath()
        return path
    }

    /// Umriss um einen Punkt, um `degrees` gedreht.
    private func placed(_ outline: Build.Outline, at center: Point, degrees: Double) -> [Point] {
        let angle = CGFloat(degrees * .pi / 180)
        return outline.map { center.moved($0.x * cos(angle) - $0.y * sin(angle), $0.x * sin(angle) + $0.y * cos(angle)) }
    }

    // MARK: Körper

    /// Kopf, Nacken und Haar. Der Nacken läuft breit in die Schulter, das Hemd deckt seinen Ansatz.
    mutating func head(_ figure: BodyFigure) {
        let front = normal(figure.shoulder, figure.hip)
        let length = max(figure.shoulder.distance(figure.hip), 0.0001)
        let up = Point(x: (figure.shoulder.x - figure.hip.x) / length, y: (figure.shoulder.y - figure.hip.y) / length)
        let base = figure.shoulder.moved(up.x * 0.020 - front.x * 0.012, up.y * 0.020 - front.y * 0.012)
        func spots(_ outline: Build.Outline) -> [Point] { placed(outline, at: figure.head, degrees: figure.tilt) }
        let skull = blob(spots(Build.head))
        let neck = capsule(base, 0.040, spots([(-0.016, -0.016)])[0], 0.036)
        put(neck.union(skull), .skin)
        put(blob(spots(Build.hair)), .hair, shade: 0.8, light: 0.5)
        put(blob(spots(Build.ear)), .skin, shade: 0.5, light: 0.6)
        var brow = Path()
        let ends = spots([(0.034, 0.0185), (0.050, 0.0165)])
        brow.move(to: frame.point(ends[0]))
        brow.addLine(to: frame.point(ends[1]))
        parts.append(.init(path: brow, tone: .brow, line: 0.0035 * frame.scale))
        body = body.union(skull)
    }

    mutating func leg(hip: Point, knee: Point, ankle: Point, toe: Point?, tone: Tone) {
        let skin = limb(hip, knee, Build.thigh).union(limb(knee, ankle, Build.shank))
        put(skin, tone)
        if tone == .skin { body = body.union(skin) }
        // Auf dem Ballen steht der ganze Schuh schräg, bis seine Spitze am Boden ist.
        var turn = 0.0
        if let toe { turn = Double(atan2(toe.y - ankle.y, toe.x - ankle.x) - atan2(-0.034, 0.072)) * 180 / .pi }
        put(blob(placed(Build.sole, at: ankle, degrees: turn)), .sole, shade: 0.5, light: 0)
        put(blob(placed(Build.shoe, at: ankle, degrees: turn)), .shoe, shade: 0.7, light: 0.7)
    }

    /// Mitte des Gesäßes: im Stehen knapp hinter der Hüfte, gebeugt außen im Winkel zwischen Rumpf und Bein.
    private func seatPoint(_ figure: BodyFigure) -> Point {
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

    /// Hose, Hemd und darüber der Bund, der beide verbindet.
    mutating func clothes(_ figure: BodyFigure) {
        let shorts = dot(seatPoint(figure), 0.066).union(limb(figure.hip, figure.knee, Build.shortsLeg))
        let shirt = limb(figure.shoulder, figure.hip, Build.torso)
        let band = limb(figure.shoulder, figure.hip, Build.waistband)
        put(shorts, .shorts)
        put(shirt, .shirt)
        put(band, .shorts, shade: 0, light: 0.35)
        body = body.union(shorts).union(shirt).union(band)
    }

    // MARK: Arm und Hand

    /// Arm vor dem Körper: Sein Schatten trennt beide, der Ärmel endet über dem Ellbogen.
    mutating func arm(_ figure: BodyFigure) {
        let bare = limb(figure.shoulder, figure.elbow, Build.upperArm).union(limb(figure.elbow, figure.wrist, Build.foreArm))
        let sleeve = limb(figure.shoulder, figure.elbow, Build.sleeve)
        parts.append(.init(path: bare.union(sleeve), tone: .cast, clip: body))
        put(bare.union(palm(figure)), .skin)
        put(sleeve, .shirt, shade: 0.9)
        fingers(figure)
    }

    /// Stelle an der Hand: `along` vom Handgelenk zur Stange, `inward` zur Handfläche. Beim Heben zeigt sie nach hinten, beim Drücken nach vorn.
    private func grasp(_ figure: BodyFigure, _ along: CGFloat, _ inward: CGFloat) -> Point {
        let length = max(figure.wrist.distance(figure.grip), 0.0001)
        let reach = Point(x: (figure.grip.x - figure.wrist.x) / length, y: (figure.grip.y - figure.wrist.y) / length)
        let palm = Point(x: reach.y, y: -reach.x)
        return figure.grip.moved(reach.x * along + palm.x * inward, reach.y * along + palm.y * inward)
    }

    /// Handrücken, um die Stange, um den Griff der Kurzhantel oder flach am Boden.
    private func palm(_ figure: BodyFigure) -> Path {
        let wrist = figure.wrist
        let grip = figure.grip
        switch figure.load {
        case .none:
            let middle = wrist.toward(figure.hand, 0.45)
            return capsule(wrist, 0.0155, middle, 0.0145).union(capsule(middle, 0.0145, figure.hand, 0.0085))
        case .dumbbell:
            return capsule(wrist, 0.0155, grip.moved(0, 0.012), 0.0215).union(capsule(grip.moved(-0.016, 0), 0.018, grip.moved(0.018, 0), 0.017))
        case .barbell, .cable:
            let knuckle = grasp(figure, -0.012, -0.012)
            return capsule(wrist, 0.0150, knuckle, 0.0170).union(capsule(knuckle, 0.017, grasp(figure, 0.008, -0.013), 0.0130))
        }
    }

    /// Die Finger schließen sich um die Stange, der Daumen kommt von der anderen Seite. Am Boden liegt die Hand flach.
    private mutating func fingers(_ figure: BodyFigure) {
        let grip = figure.grip
        switch figure.load {
        case .none:
            break
        case .dumbbell:
            for i in 0..<4 {
                let x = -0.0195 + CGFloat(i) * 0.0125
                put(capsule(grip.moved(x, 0.006), 0.0070, grip.moved(x, -0.013), 0.0064), .skin, shade: 0.35, light: 0.6)
            }
            put(capsule(grip.moved(0.016, 0.014), 0.0090, grip.moved(0.027, 0.001), 0.0072), .skin, shade: 0.5, light: 0.6)
        case .barbell, .cable:
            put(dot(grip, 0.0125), .steel, shade: 0.6, light: 0.5)
            let bend = grasp(figure, 0.0205, 0.002)
            let front = grasp(figure, 0.013, 0.0150)
            let finger = capsule(grasp(figure, 0.010, -0.013), 0.0118, bend, 0.0085).union(capsule(bend, 0.0085, front, 0.0080))
                .union(capsule(front, 0.0080, grasp(figure, -0.003, 0.0160), 0.0072))
            put(finger, .skin, shade: 0.6, light: 0.7)
            put(capsule(grasp(figure, -0.018, 0.004), 0.0095, grasp(figure, -0.006, 0.0200), 0.0078), .skin, shade: 0.6, light: 0.7)
        }
    }

    // MARK: Gerät

    /// Dieselbe Scheibe wie überall in der App, hier von vorn.
    mutating func plate(_ center: Point) {
        let r = BodyFigure.plateRadius
        put(dot(center, r), .plateFace, shade: 0.8)
        parts.append(.init(path: dot(center, r * 0.97), tone: .plateEdge, line: 0.004 * frame.scale))
        put(dot(center, r * 0.81), .plateGroove, shade: 0, light: 0)
        put(dot(center, r * 0.785), .plateWell, shade: 0.35, light: 0.8)
    }

    mutating func dumbbell(_ center: Point) {
        let c = frame.point(center)
        let s = frame.scale
        func block(_ dx: CGFloat, _ width: CGFloat, _ height: CGFloat) -> Path {
            let rect = CGRect(x: c.x + (dx - width / 2) * s, y: c.y - height / 2 * s, width: width * s, height: height * s)
            return Path(roundedRect: rect, cornerRadius: 0.007 * s)
        }
        put(block(0, 0.12, 0.016), .steel, shade: 0.6, light: 0.5)
        put(block(-0.058, 0.040, 0.078), .plateWell, shade: 0.8)
        put(block(0.058, 0.040, 0.078), .plateWell, shade: 0.8)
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

/// Die Figur als Ansicht: das fertige Bild der Haltung (Katalog `Figuren`), so in den Rahmen gesetzt, dass der Boden unten liegt.
/// Haltungen aus gemessenen Winkeln haben kein Bild; die zeichnet `DemoArt` aus denselben Gelenken.
struct BodyFigureView: View {
    let figure: BodyFigure
    /// Ganz in Grau (nicht gewählt).
    var quiet = false
    var showsFloor = true
    /// Die übrigen Haltungen derselben Übung, damit der Körper überall gleich groß ist.
    var others: [BodyFigure] = []

    var body: some View {
        GeometryReader { geo in
            let rect = CGRect(x: 2, y: 2, width: max(geo.size.width - 4, 1), height: max(geo.size.height - 5, 1))
            ZStack(alignment: .topLeading) {
                if showsFloor {
                    Rectangle().fill(Brand.oldArc).frame(width: geo.size.width, height: 2).offset(y: rect.maxY)
                }
                if let art = figure.art {
                    let place = figure.artRect(figure.frame(in: rect, others: others))
                    Image(art)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: place.width, height: place.height)
                        .offset(x: place.minX, y: place.minY)
                        .grayscale(quiet ? 1 : 0)
                        .opacity(quiet ? 0.5 : 1)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
