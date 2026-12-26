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

    /// Mitte der Beschriftung: vom Ende der Ziellinie quer weg vom jetzigen Glied, gut eine halbe Gliedlänge weit. So steht sie direkt
    /// an der Linie und doch neben dem Körper.
    static func labelSpot(pivot: CGPoint, end: CGPoint, now: CGPoint, share: CGFloat = 0.56) -> CGPoint {
        let along = CGPoint(x: end.x - pivot.x, y: end.y - pivot.y)
        let across = CGPoint(x: -along.y, y: along.x)
        let turned = across.x * (end.x - now.x) + across.y * (end.y - now.y)
        let side: CGFloat = turned < 0 ? -share : share
        return CGPoint(x: end.x + side * across.x, y: end.y + side * across.y)
    }

    /// Ab hier ist die Ziellinie frei vom roten Glied daneben (`gap` zwischen den Mitten). Erst dort beginnt sie, sonst verschwänden
    /// ihre ersten Striche darunter. Höchstens 60 % des Weges.
    static func clear(_ pivot: CGPoint, end: CGPoint, now: CGPoint, gap: CGFloat = 7) -> CGPoint {
        let length = hypot(end.x - pivot.x, end.y - pivot.y)
        let other = hypot(now.x - pivot.x, now.y - pivot.y)
        guard length > 0, other > 0 else { return pivot }
        let across = abs((end.x - pivot.x) * (now.y - pivot.y) - (end.y - pivot.y) * (now.x - pivot.x)) / (length * other)
        let share = min(max(gap / max(across, 0.001), 14) / length, 0.6)
        return CGPoint(x: pivot.x + (end.x - pivot.x) * share, y: pivot.y + (end.y - pivot.y) * share)
    }

    /// Ganze Striche von `start` bis `end`: Die Lücken passen sich an, damit an keinem Ende ein halber Strich steht.
    static func dashes(from start: CGPoint, to end: CGPoint, dash: CGFloat = 8, gap: CGFloat = 10) -> [(from: CGPoint, to: CGPoint)] {
        let length = hypot(end.x - start.x, end.y - start.y)
        guard length > dash else { return [(start, end)] }
        let count = max(Int(((length + gap) / (dash + gap)).rounded()), 1)
        let step = count > 1 ? (length - dash) / CGFloat(count - 1) : 0
        func spot(_ way: CGFloat) -> CGPoint {
            CGPoint(x: start.x + (end.x - start.x) * way / length, y: start.y + (end.y - start.y) * way / length)
        }
        return (0..<count).map { index in (spot(CGFloat(index) * step), spot(CGFloat(index) * step + dash)) }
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
    /// Platz füllt (`fill`: Anteil der Höhe vom Scheitel bis zur Sohle), und so verschoben, dass er in der Mitte steht. Kopf und Füße bleiben immer im Bild.
    static func rect(in size: CGSize, aspect: CGFloat, pose: BodyPose?, fill: CGFloat = 0.8) -> CGRect {
        let fitted = min(size.width, size.height * aspect)
        var scale: CGFloat = 1
        var middle = CGPoint(x: 0.5, y: 0.5)
        if let pose {
            let points = [pose.head, pose.shoulder, pose.elbow, pose.wrist, pose.hip, pose.knee, pose.ankle].compactMap { $0 }
            let xs = points.map(\.x)
            var ys = points.map(\.y)
            // Der Kopfpunkt sitzt an den Augen, der Scheitel liegt knapp ein Drittel der Rumpflänge höher, die Sohle ein Viertel unter dem Knöchel.
            if let head = pose.head, let shoulder = pose.shoulder, let hip = pose.hip {
                let trunk = hypot((shoulder.x - hip.x) * Double(aspect), shoulder.y - hip.y)
                ys.append(max(head.y - 0.32 * trunk, 0))
                if let ankle = pose.ankle { ys.append(min(ankle.y + 0.25 * trunk, 1)) }
            }
            if let left = xs.min(), let right = xs.max(), let top = ys.min(), let bottom = ys.max() {
                let room = CGFloat(max(bottom - top, right - left, 0.1))
                scale = min(max(fill / room, 1), 1.6)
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

/// Das Bild im Technik-Check: Standbild auf dem Ruhegrund, darüber die Haltung in Strichen so kräftig wie die Hantel und als
/// zweite, gestrichelte Linie in Tinte, wo das eine Glied hin soll, genau so lang wie das Glied. Rot ist nur das Glied, das daneben
/// liegt, und der Winkel zwischen beiden: So viel fehlt. Direkt daran steht, wie viel („10° tiefer“).
struct TechniqueStage: View {
    let image: UIImage
    let pose: BodyPose
    let exercise: Exercise
    let results: [AngleResult]
    /// Figur statt Foto (Beispiel): läuft ohne Bildkante in den Grund über.
    var drawn = false

    /// Höhe des Bildes, aus `height(room:)`.
    var height: CGFloat = 228

    /// Knapp die halbe Seite, damit Urteil, Winkel und Grenze der Prüfung noch darunter passen.
    static func height(room: CGFloat) -> CGFloat { min(max(room * 0.5, 228), 356) }

    var body: some View {
        GeometryReader { geo in
            let frame = imageFrame(in: geo.size)
            ZStack(alignment: .topLeading) {
                Brand.calm
                Image(uiImage: image)
                    .resizable()
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
                if drawn {
                    // Eine Bodenlinie über die ganze Breite; das Bild selbst bringt keine mit, sonst entstünde ein Absatz.
                    Rectangle().fill(Brand.oldArc).frame(height: 2).offset(y: frame.minY + frame.height * DemoArt.floor)
                }
                lines(frame)
                label(frame, width: geo.size.width)
            }
        }
        .frame(height: height)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        let goal = main.flatMap { AngleVerdict.goalLabel(exercise: exercise, result: $0) }
        return [T("result.photo.a11y"), goal].compactMap { $0 }.joined(separator: ". ")
    }

    private var aspect: Double { image.size.height > 0 ? Double(image.size.width / image.size.height) : 1 }

    /// Der Körper rückt heran. Die gezeichnete Figur hat keinen Bildrand und darf mehr Platz füllen.
    private func imageFrame(in size: CGSize) -> CGRect {
        StageFrame.rect(in: size, aspect: CGFloat(aspect), pose: pose, fill: drawn ? 0.92 : 0.8)
    }

    private var main: AngleResult? { AngleVerdict.mostImportant(results) }

    private var goal: (pivot: PosePoint, end: PosePoint, now: PosePoint)? {
        main.flatMap { TargetLimb.points(for: $0, pose: pose, aspect: aspect) }
    }

    /// Was rot wird: das eine Glied, das sich drehen müsste, oder die ganze Körperlinie. Leer, wenn alles im Zielbereich liegt.
    private var miss: [PosePoint] {
        if let goal { return [goal.pivot, goal.now] }
        guard let main, main.joint == .bodyLine, (main.status ?? .ok) != .ok else { return [] }
        return [pose.shoulder, pose.hip, pose.knee, pose.ankle].compactMap { $0 }
    }

    /// Nur die Glieder, deren Winkel geprüft werden: immer Bein und Rumpf, der Arm nur, wenn er zählt.
    private var bones: [[PosePoint]] {
        var result = [[pose.ankle, pose.knee, pose.hip, pose.shoulder].compactMap { $0 }]
        if results.contains(where: { $0.joint == .elbow || $0.joint == .shoulder }) {
            result.append([pose.shoulder, pose.elbow, pose.wrist].compactMap { $0 })
        }
        return result
    }

    /// Das Ziel liegt unter der eigenen Haltung und endet ohne Punkt, damit es kein zweites Gelenk vortäuscht.
    private func lines(_ frame: CGRect) -> some View {
        ZStack {
            if let goal { goalLine(goal) }
            Skeleton(lines: bones, joints: bones.flatMap { $0 }, weight: 4, miss: miss)
        }
        .frame(width: frame.width, height: frame.height)
        .offset(x: frame.minX, y: frame.minY)
    }

    private func goalLine(_ goal: (pivot: PosePoint, end: PosePoint, now: PosePoint)) -> some View {
        Canvas { context, size in
            func spot(_ p: PosePoint) -> CGPoint { CGPoint(x: p.x * size.width, y: p.y * size.height) }
            let pivot = spot(goal.pivot)
            let end = spot(goal.end)
            let now = spot(goal.now)
            func stroke(_ path: Path, _ color: Color, _ width: CGFloat) {
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
            // So weit fehlt es noch: der Winkel als blasse rote Fläche vom Gelenk bis zu einem Bogen am Ende beider Glieder.
            let length = hypot(end.x - pivot.x, end.y - pivot.y)
            let edge = TargetLimb.arc(center: pivot, from: now, to: end, radius: length)
            var wedge = Path()
            wedge.move(to: pivot)
            for point in edge { wedge.addLine(to: point) }
            wedge.closeSubpath()
            stroke(wedge, Brand.page.opacity(0.9), 7)
            context.fill(wedge, with: .color(Brand.page.opacity(0.9)))
            context.fill(wedge, with: .color(Brand.miss.opacity(0.45)))
            var arc = Path()
            arc.addLines(edge)
            stroke(arc, Brand.miss.opacity(0.75), 2)
            // Die Striche beginnen erst, wo das rote Glied sie nicht mehr verdeckt, und enden genau so weit draußen wie das Glied.
            var line = Path()
            for dash in TargetLimb.dashes(from: TargetLimb.clear(pivot, end: end, now: now, gap: 4), to: end, dash: 8, gap: 7) {
                line.addLines([dash.from, dash.to])
            }
            stroke(line, Brand.ink, 3)
        }
    }

    /// Wie viel fehlt („10° tiefer“), direkt an der Ziellinie auf der freien Seite des Körpers.
    @ViewBuilder
    private func label(_ frame: CGRect, width: CGFloat) -> some View {
        if let goal, let main, let text = AngleVerdict.goalLabel(exercise: exercise, result: main) {
            let pivot = point(goal.pivot, frame)
            let end = point(goal.end, frame)
            let now = point(goal.now, frame)
            let spot = TargetLimb.labelSpot(pivot: pivot, end: end, now: now)
            Text(text)
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .modifier(StageLabel(plain: drawn))
                .modifier(Placed(spot: spot, room: CGSize(width: width, height: height)))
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
            .font(Brand.fixed(17, medium: true))
            .padding(.horizontal, plain ? 0 : 10)
            .padding(.vertical, plain ? 0 : 5)
            .background(plain ? Color.clear : Brand.page.opacity(0.88), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

/// Setzt eine Beschriftung mittig auf einen Punkt, ohne über den Rand zu laufen.
private struct Placed: ViewModifier {
    let spot: CGPoint
    let room: CGSize

    func body(content: Content) -> some View {
        let wide: CGFloat = min(180, room.width - 8)
        let high: CGFloat = 36
        let x = min(max(spot.x - wide / 2, 4), room.width - wide - 4)
        let y = min(max(spot.y - high / 2, 4), room.height - high - 4)
        content
            .frame(width: wide, height: high)
            .offset(x: x, y: y)
    }
}
