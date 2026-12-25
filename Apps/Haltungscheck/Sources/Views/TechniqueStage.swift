import SwiftUI
import PhotoCore

/// Dreht ein Glied um sein Gelenk bis an die Grenze des Zielbereichs. Reine Rechnung, testbar.
enum TargetLimb {
    /// Gelenk (fest) und das Ende, das sich bewegen müsste, in Bildkoordinaten 0 bis 1.
    static func points(for result: AngleResult, pose: BodyPose, aspect: Double) -> (pivot: PosePoint, end: PosePoint)? {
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
        return (pivot, rotated(moving, around: pivot, reference: reference, to: goal, aspect: aspect))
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

/// Das Bild im Technik-Check: Standbild auf dem Ruhegrund, das Skelett darüber und orange gepunktet, wo das Glied hin soll.
/// Beschriftet ist nur der eine Winkel, um den es geht; alle Werte stehen darunter noch einmal als Text.
struct TechniqueStage: View {
    let image: UIImage
    let pose: BodyPose
    let exercise: Exercise
    let results: [AngleResult]
    /// Gezeichnete Figur (Beispiel): läuft ohne Bildkante in den Grund über.
    var drawn = false

    private static let height: CGFloat = 300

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

    /// Ganz eingepasst, mittig.
    private func imageFrame(in size: CGSize) -> CGRect {
        let wide = min(size.width, size.height * CGFloat(aspect))
        let high = wide / CGFloat(aspect)
        return CGRect(x: (size.width - wide) / 2, y: (size.height - high) / 2, width: wide, height: high)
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
            // Das Ziel steht auf der Seite, auf die das Glied zeigt, der Winkel gegenüber.
            let end = goal.map { point($0.end, frame) }
            let goalLeft = end.map { $0.x <= spot.x } ?? true
            VStack(alignment: goalLeft ? .leading : .trailing, spacing: 0) {
                Text(main.joint.title).foregroundStyle(Brand.ink)
                Text(T("angle.short", AngleText.shown(main))).foregroundStyle(Brand.muted)
            }
            .modifier(StageLabel(plain: drawn))
            .modifier(Placed(x: spot.x, y: spot.y, onLeft: !goalLeft, width: width))
            if let end, let text = AngleVerdict.goalLabel(exercise: exercise, result: main) {
                Text(text)
                    .foregroundStyle(Brand.accent)
                    .multilineTextAlignment(goalLeft ? .trailing : .leading)
                    .modifier(StageLabel(plain: drawn))
                    .modifier(Placed(x: end.x, y: end.y, onLeft: goalLeft, width: width))
            }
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

    func body(content: Content) -> some View {
        let gap: CGFloat = 26
        let room = max(onLeft ? x - gap - 12 : width - x - gap - 12, 70)
        content
            .frame(width: room, alignment: onLeft ? .trailing : .leading)
            .offset(x: onLeft ? max(x - gap - room, 4) : min(x + gap, width - room - 4), y: min(max(y - 18, 8), 250))
    }
}
