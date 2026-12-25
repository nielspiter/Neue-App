import SwiftUI
import PhotoCore

/// Dreht ein Glied um sein Gelenk bis an die Grenze des Zielbereichs. Reine Rechnung, testbar.
enum TargetLimb {
    /// Gelenk (fest), das Ziel des beweglichen Endes und wo es jetzt ist, in Bildkoordinaten 0 bis 1.
    static func points(for result: AngleResult, pose: BodyPose, aspect: Double) -> (pivot: PosePoint, end: PosePoint, now: PosePoint)? {
        guard let target = result.check?.target, (result.status ?? .ok) != .ok, aspect > 0 else { return nil }
        let goal = min(result.degrees > target.upperBound ? target.upperBound : target.lowerBound, 180)
        let limb: (pivot: PosePoint?, moving: PosePoint?, reference: PosePoint?)
        switch result.joint {
        case .knee: limb = (pose.knee, pose.hip, pose.ankle)
        case .hip: limb = (pose.hip, pose.shoulder, pose.knee)
        case .elbow: limb = (pose.elbow, pose.wrist, pose.shoulder)
        case .shoulder: limb = (pose.shoulder, pose.elbow, pose.hip)
        case .trunkLean: limb = (pose.hip, pose.shoulder, pose.hip.map { PosePoint(x: $0.x, y: $0.y - 1) })
        // Die Linie Schulter, Hüfte, Knöchel hat kein einzelnes Glied, das sich drehen ließe.
        case .bodyLine: return nil
        }
        guard let pivot = limb.pivot, let moving = limb.moving, let reference = limb.reference else { return nil }
        return (pivot, rotated(moving, around: pivot, reference: reference, to: goal, aspect: aspect), moving)
    }

    /// Bogen am Gelenk vom jetzigen Winkel zum Ziel, immer auf dem kurzen Weg. Punkte im Bild.
    static func arc(center: CGPoint, from: CGPoint, to: CGPoint, radius: CGFloat, parts: Int = 12) -> [CGPoint] {
        let start = atan2(from.y - center.y, from.x - center.x)
        var turn = atan2(to.y - center.y, to.x - center.x) - start
        while turn > .pi { turn -= 2 * .pi }
        while turn <= -.pi { turn += 2 * .pi }
        return (0...max(parts, 1)).map { step in
            let angle = start + turn * CGFloat(step) / CGFloat(max(parts, 1))
            return CGPoint(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
        }
    }

    /// `moving` so um `pivot` gedreht, dass der Winkel zu `reference` genau `degrees` ist. Länge und Seite bleiben.
    static func rotated(_ moving: PosePoint, around pivot: PosePoint, reference: PosePoint, to degrees: Double, aspect: Double) -> PosePoint {
        let limb = (x: (moving.x - pivot.x) * aspect, y: moving.y - pivot.y)
        let base = atan2(reference.y - pivot.y, (reference.x - pivot.x) * aspect)
        let length = (limb.x * limb.x + limb.y * limb.y).squareRoot()
        var turn = atan2(limb.y, limb.x) - base
        while turn > .pi { turn -= 2 * .pi }
        while turn <= -.pi { turn += 2 * .pi }
        let angle = base + (turn < 0 ? -1 : 1) * degrees * .pi / 180
        return PosePoint(x: pivot.x + length * cos(angle) / aspect, y: pivot.y + length * sin(angle))
    }
}

/// Ausschnitt des Standbilds. Reine Rechnung, testbar.
enum StageFrame {
    /// Ohne Haltung ganz eingepasst und mittig. Mit Haltung so weit vergrößert (höchstens 1,6-fach), dass der Körper den
    /// Platz füllt, und so verschoben, dass er in der Mitte steht. Kopf und Füße bleiben immer im Bild.
    static func rect(in size: CGSize, aspect: CGFloat, pose: BodyPose?) -> CGRect {
        let fitted = min(size.width, size.height * aspect)
        var scale: CGFloat = 1
        var middle = CGPoint(x: 0.5, y: 0.5)
        if let pose {
            let points = [pose.head, pose.shoulder, pose.elbow, pose.wrist, pose.hip, pose.knee, pose.ankle].compactMap { $0 }
            let xs = points.map(\.x)
            let ys = points.map(\.y)
            if let left = xs.min(), let right = xs.max(), let top = ys.min(), let bottom = ys.max() {
                let room = CGFloat(max(bottom - top, right - left, 0.1))
                scale = min(max(0.74 / room, 1), 1.6)
                middle = CGPoint(x: (left + right) / 2, y: (top + bottom) / 2)
            }
        }
        let wide = fitted * scale
        let high = wide / max(aspect, 0.01)
        return CGRect(x: start(middle: middle.x, length: wide, room: size.width),
                      y: start(middle: middle.y, length: high, room: size.height), width: wide, height: high)
    }

    /// Kleiner als der Platz: mittig. Größer: der Körper in die Mitte, aber nie eine Lücke am Rand.
    private static func start(middle: CGFloat, length: CGFloat, room: CGFloat) -> CGFloat {
        guard length > room else { return (room - length) / 2 }
        return min(max(room / 2 - middle * length, room - length), 0)
    }
}

/// Das Bild im Technik-Check: Standbild auf dem Ruhegrund, das Skelett darüber und orange gepunktet, wo das Glied hin soll.
/// Beschriftet ist nur der eine Winkel, um den es geht, samt Ziel direkt am Gelenk; alle Werte stehen darunter noch einmal als Text.
struct TechniqueStage: View {
    let image: UIImage
    let pose: BodyPose
    let exercise: Exercise
    let results: [AngleResult]
    /// Gezeichnete Figur (Beispiel): läuft ohne Bildkante in den Grund über.
    var drawn = false

    private static let height: CGFloat = 220

    var body: some View {
        GeometryReader { geo in
            let frame = imageFrame(in: geo.size)
            ZStack(alignment: .topLeading) {
                Brand.calm
                if drawn {
                    Rectangle().fill(Brand.oldArc).frame(height: 2).offset(y: frame.minY + frame.height * 730 / 800)
                }
                Image(uiImage: image)
                    .resizable()
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
                lines(frame)
                labels(frame, width: geo.size.width)
            }
        }
        .frame(height: Self.height)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("result.photo.a11y"))
    }

    private var aspect: Double { image.size.height > 0 ? Double(image.size.width / image.size.height) : 1 }

    /// Die gezeichnete Figur füllt ihr Bild schon; bei echten Videos rückt der Körper näher heran.
    private func imageFrame(in size: CGSize) -> CGRect {
        StageFrame.rect(in: size, aspect: CGFloat(aspect), pose: drawn ? nil : pose)
    }

    private var main: AngleResult? { AngleVerdict.mostImportant(results) }

    /// Nur die Glieder, deren Winkel geprüft werden: immer Bein und Rumpf, der Arm nur, wenn er zählt.
    private var bones: [[PosePoint]] {
        var result = [[pose.ankle, pose.knee, pose.hip, pose.shoulder].compactMap { $0 }]
        if results.contains(where: { $0.joint == .elbow || $0.joint == .shoulder }) {
            result.append([pose.shoulder, pose.elbow, pose.wrist].compactMap { $0 })
        }
        return result
    }

    private func lines(_ frame: CGRect) -> some View {
        let joints = bones.flatMap { $0 }
        return ZStack {
            Skeleton(lines: bones, joints: joints, halo: !drawn)
            if let main, let goal = TargetLimb.points(for: main, pose: pose, aspect: aspect) {
                Canvas { context, size in
                    let a = CGPoint(x: goal.pivot.x * size.width, y: goal.pivot.y * size.height)
                    let b = CGPoint(x: goal.end.x * size.width, y: goal.end.y * size.height)
                    let now = CGPoint(x: goal.now.x * size.width, y: goal.now.y * size.height)
                    // Das Stück Winkel, das noch fehlt, als Fächer am Gelenk.
                    let radius = min(hypot(b.x - a.x, b.y - a.y) * 0.62, 44)
                    var wedge = Path()
                    wedge.move(to: a)
                    wedge.addLines([a] + TargetLimb.arc(center: a, from: now, to: b, radius: radius))
                    wedge.closeSubpath()
                    context.fill(wedge, with: .color(Brand.accent.opacity(0.45)))
                    var path = Path()
                    path.move(to: a)
                    path.addLine(to: b)
                    context.stroke(path, with: .color(Brand.accent), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.1, 8]))
                    let dot = Path(ellipseIn: CGRect(x: b.x - 6, y: b.y - 6, width: 12, height: 12))
                    context.fill(dot, with: .color(Brand.page))
                    context.stroke(dot, with: .color(Brand.accent), lineWidth: 3)
                }
            }
        }
        .frame(width: frame.width, height: frame.height)
        .offset(x: frame.minX, y: frame.minY)
    }

    @ViewBuilder
    private func labels(_ frame: CGRect, width: CGFloat) -> some View {
        if let main, let anchor = pose.anchor(for: main.joint) {
            let goal = TargetLimb.points(for: main, pose: pose, aspect: aspect)
            let spot = point(anchor, frame)
            // Winkel und Ziel stehen zusammen am Gelenk, auf der Seite gegenüber dem Glied. An der Hüfte läse sich
            // „Ziel“ als Ziel für die Hüfte.
            let end = goal.map { point($0.end, frame) }
            let goalLeft = end.map { $0.x <= spot.x } ?? true
            VStack(alignment: goalLeft ? .leading : .trailing, spacing: 0) {
                Text(main.joint.title).foregroundStyle(Brand.ink)
                Text(T("angle.short", AngleText.shown(main))).foregroundStyle(Brand.muted)
                if let text = AngleVerdict.goalLabel(exercise: exercise, result: main) {
                    Text(text)
                        .foregroundStyle(Brand.accent)
                        .multilineTextAlignment(goalLeft ? .leading : .trailing)
                }
            }
            .modifier(StageLabel(plain: drawn))
            .modifier(Placed(x: spot.x, y: spot.y, onLeft: !goalLeft, width: width, lowest: Self.height - 72))
        }
    }

    private func point(_ p: PosePoint, _ frame: CGRect) -> CGPoint {
        CGPoint(x: frame.minX + CGFloat(p.x) * frame.width, y: frame.minY + CGFloat(p.y) * frame.height)
    }
}

/// Schrift einer Beschriftung im Bild; auf echten Bildern mit hellem Grund, damit sie immer lesbar ist.
private struct StageLabel: ViewModifier {
    let plain: Bool

    func body(content: Content) -> some View {
        content
            .font(Brand.fixed(15, medium: true))
            .monospacedDigit()
            .padding(.horizontal, plain ? 0 : 10)
            .padding(.vertical, plain ? 0 : 5)
            .background(plain ? Color.clear : Brand.page.opacity(0.88), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Setzt eine Beschriftung neben einen Punkt, links oder rechts davon, ohne über den Rand zu laufen.
private struct Placed: ViewModifier {
    let x: CGFloat
    let y: CGFloat
    let onLeft: Bool
    let width: CGFloat
    let lowest: CGFloat

    func body(content: Content) -> some View {
        let gap: CGFloat = 26
        let room = max(onLeft ? x - gap - 12 : width - x - gap - 12, 70)
        content
            .frame(width: room, alignment: onLeft ? .trailing : .leading)
            .offset(x: onLeft ? max(x - gap - room, 4) : min(x + gap, width - room - 4), y: min(max(y - 18, 8), lowest))
    }
}
