import SwiftUI
import PhotoCore

/// Rechnung zum randlosen Bild im Technik-Check (neue Gestaltung). Testbar.
enum BoldStageMath {
    /// Höhe der Sohlen und Seitenverhältnis im freigestellten Beispielbild.
    private static let artFloor: CGFloat = 0.958
    static let artAspect: CGFloat = 844.0 / 1250

    /// Höhe der Zeile unter der Uhr: links der Name der Übung, rechts Schließen.
    static let bar: CGFloat = 54
    /// Scheitel und Nasenspitze im freigestellten Beispielbild.
    static let artHead: CGFloat = 0.12
    static let artFace: CGFloat = 0.835

    /// Das freigestellte Beispiel so groß wie möglich: Die Sohlen stehen 26 Punkt über dem unteren Rand, Kopf und Scheibe bleiben ganz unter
    /// dem Namen der Übung und dem Schließen-Knopf. Links ist möglichst Platz für das Schild „Ziel“.
    static func artRect(in size: CGSize, top: CGFloat = 0) -> CGRect {
        let floor = max(size.height - 26, 1)
        let first = top + 4 + bar
        var high = min((floor + 6) / artFloor, max(floor - first, 60) / (artFloor - artHead))
        if high * artAspect > size.width * 1.05 { high = size.width * 1.05 / artAspect }
        let wide = high * artAspect
        // 68: der Schließen-Knopf mit seinem Rand und etwas Luft.
        let x = min(max(14, 74 - wide * 0.08), size.width - 68 - wide * artFace)
        return CGRect(x: max(x, 0), y: floor - high * artFloor, width: wide, height: high)
    }

    /// Ein echtes Bild füllt die Fläche, solange der ganze Körper zu sehen bleibt; `top` ist der Streifen unter der Uhr. Reicht es dann
    /// nicht bis an alle Ränder, füllt die Ansicht den Rest mit demselben Bild, weichgezeichnet.
    static func photoRect(in size: CGSize, top: CGFloat, aspect: CGFloat, pose: BodyPose) -> CGRect {
        let aspect = max(aspect, 0.01)
        let points = [pose.head, pose.shoulder, pose.elbow, pose.wrist, pose.hip, pose.knee, pose.ankle].compactMap { $0 }
        var box = (left: CGFloat(0), right: CGFloat(1), top: CGFloat(0), bottom: CGFloat(1))
        if let left = points.map(\.x).min(), let right = points.map(\.x).max(),
           let high = points.map(\.y).min(), let low = points.map(\.y).max() {
            // Kopfpunkt und Knöchel liegen innerhalb des Körpers; ringsum etwas Luft für Scheitel, Sohle und Hände.
            box = (max(CGFloat(left) - 0.08, 0), min(CGFloat(right) + 0.08, 1), max(CGFloat(high) - 0.09, 0), min(CGFloat(low) + 0.07, 1))
        }
        let room = max(size.height - top, 1)
        let cover = max(size.width, size.height * aspect)
        let bodyWide = size.width / max(box.right - box.left, 0.05)
        let bodyHigh = room * aspect / max(box.bottom - box.top, 0.05)
        let wide = min(cover, bodyWide, bodyHigh)
        let high = wide / aspect
        let x = start(low: box.left * wide, high: box.right * wide, length: wide, room: size.width, inset: 0)
        let y = start(low: box.top * high, high: box.bottom * high, length: high, room: size.height, inset: top)
        return CGRect(x: x, y: y, width: wide, height: high)
    }

    /// Der Körper in die Mitte des freien Platzes, ohne unnötige Lücke am Rand und ohne ihn anzuschneiden.
    private static func start(low: CGFloat, high: CGFloat, length: CGFloat, room: CGFloat, inset: CGFloat) -> CGFloat {
        let middle = inset + (room - inset) / 2 - (low + high) / 2
        let edges = length >= room ? min(max(middle, room - length), 0) : min(max(middle, 0), room - length)
        // Kopf unter der Uhr geht vor: lieber eine Lücke oben als ein verdeckter Kopf.
        return min(max(edges, inset - low), max(room - high, inset - low))
    }

    static func covers(_ rect: CGRect, _ size: CGSize) -> Bool {
        rect.minX <= 0.5 && rect.minY <= 0.5 && rect.maxX >= size.width - 0.5 && rect.maxY >= size.height - 0.5
    }

    /// Das feste Glied, gegen das der Winkel gemessen wird (wie in `TargetLimb.points`).
    static func reference(for joint: Joint, pose: BodyPose) -> PosePoint? {
        switch joint {
        case .knee: return pose.ankle
        case .hip: return pose.knee
        case .elbow: return pose.shoulder
        case .shoulder: return pose.hip
        case .trunkLean: return pose.hip.map { PosePoint(x: $0.x, y: $0.y - 1) }
        case .bodyLine: return nil
        }
    }

    /// Kürzeste Drehung von `from` nach `to` im Bogenmaß.
    static func turn(from: CGFloat, to: CGFloat) -> CGFloat {
        var turn = to - from
        while turn > .pi { turn -= 2 * .pi }
        while turn <= -.pi { turn += 2 * .pi }
        return turn
    }

    /// Fläche des Winkels am Gelenk zwischen zwei Gliedern.
    static func wedge(at pivot: CGPoint, from a: CGPoint, to b: CGPoint, radius: CGFloat) -> Path {
        let first = atan2(a.y - pivot.y, a.x - pivot.x)
        let whole = turn(from: first, to: atan2(b.y - pivot.y, b.x - pivot.x))
        var path = Path()
        path.move(to: pivot)
        for step in 0...32 {
            let angle = first + whole * CGFloat(step) / 32
            path.addLine(to: CGPoint(x: pivot.x + cos(angle) * radius, y: pivot.y + sin(angle) * radius))
        }
        path.closeSubpath()
        return path
    }

    /// `point` um `pivot` in Richtung `end` gedreht; `share` 0 bis 1.
    static func turned(_ point: CGPoint, around pivot: CGPoint, to end: CGPoint, share: CGFloat) -> CGPoint {
        let first = atan2(point.y - pivot.y, point.x - pivot.x)
        let angle = first + turn(from: first, to: atan2(end.y - pivot.y, end.x - pivot.x)) * share
        let length = hypot(end.x - pivot.x, end.y - pivot.y)
        return CGPoint(x: pivot.x + cos(angle) * length, y: pivot.y + sin(angle) * length)
    }

    /// Wo das Schild „Ziel“ steht.
    struct GoalPlace: Equatable {
        let center: CGPoint
        /// In der Verlängerung der Ziellinie; sonst daneben, mit einem feinen Strich verbunden.
        let isOnLine: Bool
    }

    /// Das Schild steht frei neben dem Körper: am liebsten in der Verlängerung der Ziellinie, sonst neben ihr auf der Seite, die vom
    /// Glied weg zeigt. `label`: Größe des Schilds, `room`: wo es stehen darf, `blocked`: schon belegt, `thick`: halbe Dicke eines Beins.
    static func goalPlace(pivot: CGPoint, now: CGPoint, end: CGPoint, bones: [[CGPoint]], head: CGPoint?, thick: CGFloat, label: CGSize,
                          room: CGRect, blocked: CGRect?) -> GoalPlace {
        let length = max(hypot(end.x - pivot.x, end.y - pivot.y), 1)
        let along = CGPoint(x: (end.x - pivot.x) / length, y: (end.y - pivot.y) / length)
        var side = CGPoint(x: -along.y, y: along.x)
        if side.x * (now.x - pivot.x) + side.y * (now.y - pivot.y) > 0 { side = CGPoint(x: -side.x, y: -side.y) }
        /// Von der Mitte des Schilds bis zu seinem Rand in dieser Richtung.
        func half(_ way: CGPoint) -> CGFloat {
            min(label.width / 2 / max(abs(way.x), 0.01), label.height / 2 / max(abs(way.y), 0.01))
        }
        let far = 1.52 * length + half(along)
        var wanted = [CGPoint(x: pivot.x + along.x * far, y: pivot.y + along.y * far)]
        let off = thick + half(side) + 4
        for share in [CGFloat(1.3), 1, 0.75] {
            wanted.append(CGPoint(x: pivot.x + along.x * length * share + side.x * off, y: pivot.y + along.y * length * share + side.y * off))
        }
        var best = GoalPlace(center: wanted[0], isOnLine: true)
        var most = -CGFloat.infinity
        for (index, spot) in wanted.enumerated() {
            let x = min(max(spot.x, room.minX + label.width / 2), max(room.maxX - label.width / 2, room.minX + label.width / 2))
            let y = min(max(spot.y, room.minY + label.height / 2), max(room.maxY - label.height / 2, room.minY + label.height / 2))
            let center = CGPoint(x: x, y: y)
            let isMoved = hypot(x - spot.x, y - spot.y) > 1
            let frame = CGRect(x: x - label.width / 2, y: y - label.height / 2, width: label.width, height: label.height)
            let isBlocked = blocked.map { $0.intersects(frame) } ?? false
            var free = CGFloat.infinity
            for bone in bones {
                for (a, b) in zip(bone, bone.dropFirst()) { free = min(free, distance(center, from: a, to: b)) }
            }
            if let head { free = min(free, hypot(head.x - x, head.y - y)) }
            let place = GoalPlace(center: center, isOnLine: index == 0 && !isMoved)
            if !isMoved, !isBlocked, free >= thick + 14 { return place }
            let worth: CGFloat = isBlocked ? free - 1_000 : free
            if worth > most {
                most = worth
                best = place
            }
        }
        return best
    }

    /// Abstand eines Punkts von der Strecke zwischen `a` und `b`.
    static func distance(_ point: CGPoint, from a: CGPoint, to b: CGPoint) -> CGFloat {
        let dx = b.x - a.x
        let dy = b.y - a.y
        let square = dx * dx + dy * dy
        guard square > 0 else { return hypot(point.x - a.x, point.y - a.y) }
        let share = min(max(((point.x - a.x) * dx + (point.y - a.y) * dy) / square, 0), 1)
        return hypot(point.x - a.x - dx * share, point.y - a.y - dy * share)
    }

    enum Spot: Equatable {
        case left(CGFloat), right(CGFloat)
        /// Neben dem Körper ist kein Platz: oben links in die Ecke.
        case corner
    }

    static let blockHeight: CGFloat = 132

    /// Wo die Zahl neben dem Körper Platz hat: auf Höhe des Gelenks, möglichst nicht auf der Seite des Wortes „Ziel“.
    /// Der Wert ist die freie Breite. `limbs` sind die Glieder in Bildpunkten, `thick` die halbe Dicke eines Beins.
    static func spot(limbs: [(CGPoint, CGPoint)], from top: CGFloat, width: CGFloat, thick: CGFloat, goalOnLeft: Bool, least: CGFloat = 140) -> Spot {
        var left = width
        var right: CGFloat = 0
        for limb in limbs {
            for step in 0...12 {
                let share = CGFloat(step) / 12
                let x = limb.0.x + (limb.1.x - limb.0.x) * share
                let y = limb.0.y + (limb.1.y - limb.0.y) * share
                guard y > top - 16, y < top + blockHeight + 16 else { continue }
                left = min(left, x)
                right = max(right, x)
            }
        }
        let freeLeft = left - thick
        let freeRight = width - right - thick
        if goalOnLeft { return freeRight >= least ? .right(freeRight) : .corner }
        return freeLeft >= least ? .left(freeLeft) : .corner
    }
}

/// Das Bild im Technik-Check randlos bis unter die Uhr, darauf die Haltung, der Winkel als Lichtfläche und seine Zahl.
struct BoldStage: View {
    let image: UIImage
    /// Freigestelltes Beispielbild (nur Bildschirmfotos); seine Gelenke liegen in `BodyFigure.joints`.
    var art: String?
    let pose: BodyPose
    let exercise: Exercise
    let results: [AngleResult]
    /// Höhe der Uhr-Leiste, unter die das Bild reicht.
    let top: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var arrived = false

    private func frame(in size: CGSize) -> CGRect {
        guard art == nil else { return BoldStageMath.artRect(in: size, top: top) }
        // Auch auf dem eigenen Bild steht der Name nie über Kopf oder Scheibe.
        return BoldStageMath.photoRect(in: size, top: top + BoldStageMath.bar, aspect: aspect, pose: pose)
    }

    var body: some View {
        GeometryReader { geo in
            let size = CGSize(width: geo.size.width, height: geo.size.height + top)
            let frame = self.frame(in: size)
            let goalPlace = limb(frame).map { place($0, frame: frame, size: size) }
            ZStack(alignment: .topLeading) {
                picture(frame, size: size)
                BoldPoseLines(bones: bones.map { $0.map { point($0, frame) } }, miss: missLine.map { point($0, frame) },
                              limb: limb(frame),
                              reveal: arrived || reduceMotion ? 1 : 0)
                if let limb = limb(frame), let goalPlace { goalLabel(limb, at: goalPlace) }
                number(frame, size: size)
                name(size)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .clipped()
            .offset(y: -top)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .onAppear {
            guard !arrived else { return }
            withAnimation(reduceMotion ? nil : Animation.easeInOut(duration: 0.8).delay(0.4)) { arrived = true }
        }
    }

    // MARK: Bild

    @ViewBuilder
    private func picture(_ frame: CGRect, size: CGSize) -> some View {
        if let art {
            let floor = max(size.height - 60, 1)
            LinearGradient(colors: [Brand.roomTop, Brand.roomBottom], startPoint: .top, endPoint: .bottom)
                .frame(width: size.width, height: floor)
            LinearGradient(colors: [Brand.roomFloor, Brand.page], startPoint: .top, endPoint: .bottom)
                .frame(width: size.width, height: size.height - floor)
                .offset(y: floor)
            Image(art)
                .resizable()
                .interpolation(.high)
                .frame(width: frame.width, height: frame.height)
                .offset(x: frame.minX, y: frame.minY)
        } else {
            if !BoldStageMath.covers(frame, size) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .blur(radius: 28, opaque: true)
                    .clipped()
            }
            Image(uiImage: image)
                .resizable()
                .frame(width: frame.width, height: frame.height)
                .offset(x: frame.minX, y: frame.minY)
            // Oben bleibt die Uhr lesbar, unten läuft das Bild in die Seite aus.
            LinearGradient(colors: [Brand.page.opacity(0.7), Brand.page.opacity(0)], startPoint: .top, endPoint: .bottom)
                .frame(width: size.width, height: top + 24)
            LinearGradient(colors: [Brand.page.opacity(0), Brand.page], startPoint: .top, endPoint: .bottom)
                .frame(width: size.width, height: 36)
                .offset(y: size.height - 36)
        }
    }

    private var aspect: CGFloat {
        if art != nil { return BoldStageMath.artAspect }
        return image.size.height > 0 ? image.size.width / image.size.height : 1
    }

    // MARK: Haltung

    private var main: AngleResult? { AngleVerdict.mostImportant(results) }
    private var isOutside: Bool { (main?.status ?? .ok) != .ok }

    private var goal: (pivot: PosePoint, end: PosePoint, now: PosePoint)? {
        main.flatMap { TargetLimb.points(for: $0, pose: pose, aspect: Double(aspect)) }
    }

    /// Dieselben Glieder wie bisher: Bein und Rumpf, der Arm nur, wenn er zählt.
    private var bones: [[PosePoint]] {
        var result = [[pose.ankle, pose.knee, pose.hip, pose.shoulder].compactMap { $0 }]
        if results.contains(where: { $0.joint == .elbow || $0.joint == .shoulder }) {
            result.append([pose.shoulder, pose.elbow, pose.wrist].compactMap { $0 })
        }
        return result
    }

    /// Was rot wird: das eine Glied oder die ganze Körperlinie.
    private var missLine: [PosePoint] {
        if let goal { return [goal.pivot, goal.now] }
        guard isOutside, main?.joint == .bodyLine else { return [] }
        return [pose.shoulder, pose.hip, pose.knee, pose.ankle].compactMap { $0 }
    }

    private func point(_ p: PosePoint, _ frame: CGRect) -> CGPoint {
        CGPoint(x: frame.minX + CGFloat(p.x) * frame.width, y: frame.minY + CGFloat(p.y) * frame.height)
    }

    private func limb(_ frame: CGRect) -> BoldPoseLines.Limb? {
        guard let goal, let main, let reference = BoldStageMath.reference(for: main.joint, pose: pose) else { return nil }
        return BoldPoseLines.Limb(pivot: point(goal.pivot, frame), now: point(goal.now, frame), end: point(goal.end, frame),
                                  reference: point(reference, frame))
    }

    // MARK: Beschriftung

    /// Der Name der Übung in einer Höhe mit dem Schließen-Knopf, auf demselben Grund.
    private func name(_ size: CGSize) -> some View {
        Text(exercise.title)
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(Brand.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 16)
            .frame(height: 44)
            .background(Brand.page, in: Capsule())
            .frame(width: max(size.width - 92, 100), alignment: .leading)
            .offset(x: 16, y: top + 6)
    }

    private static let labelHeight: CGFloat = 26

    /// Halbe Dicke eines Beins, geschätzt an der Länge des Oberschenkels.
    private func thick(_ frame: CGRect) -> CGFloat {
        guard let hip = pose.hip, let knee = pose.knee else { return 40 }
        let a = point(hip, frame)
        let b = point(knee, frame)
        return hypot(a.x - b.x, a.y - b.y) * 0.42
    }

    private func place(_ limb: BoldPoseLines.Limb, frame: CGRect, size: CGSize) -> BoldStageMath.GoalPlace {
        let first = top + BoldStageMath.bar
        let room = CGRect(x: 8, y: first, width: size.width - 16, height: max(size.height - 37 - first, 1))
        let wide = BoldNumber.breadth(T("angle.goal")) * 15 + 22
        // Steht die Zahl in der Ecke, bleibt diese frei.
        var panel: CGRect?
        if isOutside, let main, let anchor = pose.anchor(for: main.joint),
           spot(frame, y: numberTop(anchor, frame: frame, size: size), width: size.width) == .corner {
            panel = CGRect(x: 16, y: first + 4, width: 200, height: BoldStageMath.blockHeight)
        }
        return BoldStageMath.goalPlace(pivot: limb.pivot, now: limb.now, end: limb.end, bones: bones.map { $0.map { point($0, frame) } },
                                       head: pose.head.map { point($0, frame) }, thick: thick(frame),
                                       label: CGSize(width: wide, height: Self.labelHeight), room: room, blocked: panel)
    }

    @ViewBuilder
    private func goalLabel(_ limb: BoldPoseLines.Limb, at place: BoldStageMath.GoalPlace) -> some View {
        if !place.isOnLine {
            Path { path in
                path.move(to: limb.far(share: 1))
                path.addLine(to: place.center)
            }
            .stroke(Color.white, style: StrokeStyle(lineWidth: 5.5, lineCap: .round))
            Path { path in
                path.move(to: limb.far(share: 1))
                path.addLine(to: place.center)
            }
            .stroke(BoldPoseLines.goalInk, style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        Text(T("angle.goal"))
            .font(Brand.fixed(15, medium: true))
            .foregroundStyle(Brand.ink)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(height: Self.labelHeight)
            .background(Brand.page, in: Capsule())
            .fixedSize()
            .position(place.center)
    }

    /// Die Zahl nur, wenn ein Winkel danebenliegt; im Zielbereich stehen alle Winkel unter dem Bild.
    @ViewBuilder
    private func number(_ frame: CGRect, size: CGSize) -> some View {
        if isOutside, let main, let anchor = pose.anchor(for: main.joint) {
            let y = numberTop(anchor, frame: frame, size: size)
            switch spot(frame, y: y, width: size.width) {
            case .right(let free):
                block(main, size: size, alignment: .trailing, room: free - 22)
                    .frame(width: size.width - 22, alignment: .trailing)
                    .offset(y: y)
            case .left(let free):
                block(main, size: size, alignment: .leading, room: free - 22)
                    .offset(x: 22, y: y)
            case .corner:
                block(main, size: size, alignment: .leading, room: 190, isPanel: true)
                    .offset(x: 16, y: top + BoldStageMath.bar + 4)
            }
        }
    }

    private func numberTop(_ anchor: PosePoint, frame: CGRect, size: CGSize) -> CGFloat {
        let least = top + BoldStageMath.bar + 4
        return min(max(point(anchor, frame).y - 104, least), max(size.height - 60 - BoldStageMath.blockHeight, least))
    }

    private func spot(_ frame: CGRect, y: CGFloat, width: CGFloat) -> BoldStageMath.Spot {
        let lines = bones.map { $0.map { point($0, frame) } }
        let limbs: [(CGPoint, CGPoint)] = lines.flatMap { line in Array(zip(line, line.dropFirst())) }
        let onLeft = goal.map { $0.end.x <= $0.now.x } ?? true
        return BoldStageMath.spot(limbs: limbs, from: y, width: width, thick: thick(frame), goalOnLeft: onLeft)
    }

    private func block(_ result: AngleResult, size: CGSize, alignment: HorizontalAlignment, room: CGFloat, isPanel: Bool = false) -> some View {
        let points: CGFloat = isPanel || size.height < 420 ? 56 : 76
        let isBacked = isPanel || art == nil
        return VStack(alignment: alignment, spacing: 0) {
            Text(T("angle.about", result.joint.title))
                .font(Brand.fixed(points < 60 ? 15 : 17))
                .foregroundStyle(Brand.ink)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .multilineTextAlignment(alignment == .trailing ? .trailing : .leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(verbatim: "\(AngleText.shown(result))°")
                .font(Brand.bigFixed(points))
                .kerning(-0.04 * points)
                .foregroundStyle(Brand.miss)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.vertical, -points * 0.12)
            if let target = result.check?.target, let goal = AngleText.goal(target) {
                Text(goal)
                    .font(Brand.fixed(points < 60 ? 15 : 17))
                    .foregroundStyle(Brand.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(isBacked ? 12 : 0)
        .background {
            // Auf einem echten Bild steht die Zahl auf hellem Grund, sonst wäre sie je nach Hintergrund nicht zu lesen.
            if isBacked { RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Brand.page.opacity(0.92)) }
        }
        .frame(maxWidth: max(room, 100), alignment: Alignment(horizontal: alignment, vertical: .top))
    }

    private var spoken: String {
        var parts = [exercise.title, T("result.photo.a11y")]
        if isOutside, let main {
            parts.append(main.joint.title + " " + T("angle.short", AngleText.shown(main)))
            if let target = main.check?.target, let goal = AngleText.goal(target) { parts.append(goal) }
            if let label = AngleVerdict.goalLabel(exercise: exercise, result: main) { parts.append(label) }
        }
        return parts.joined(separator: ". ")
    }
}

/// Haltung in Weiß, das abweichende Glied rot, sein Ziel gestrichelt. Die Ziellinie dreht sich einmal vom Glied an ihren Platz.
struct BoldPoseLines: View, Animatable {
    struct Limb: Equatable {
        let pivot: CGPoint
        let now: CGPoint
        let end: CGPoint
        let reference: CGPoint
        /// Länge der gestrichelten Linie in Gliedlängen: Sie endet noch auf dem Körper, „Ziel“ steht frei daneben.
        static let reach: CGFloat = 1.2
        /// So weit sind die Mitten der roten und der gestrichelten Linie mindestens auseinander; beide haben einen weißen Saum.
        static let gap: CGFloat = 11

        /// Die gestrichelte Linie beginnt erst, wo sie frei von der roten ist, spätestens auf halbem Weg.
        func start(to far: CGPoint) -> CGPoint {
            TargetLimb.clear(pivot, end: far, now: now, gap: Self.gap, most: 0.5)
        }

        /// Radius der roten Winkelfläche: klein genug, um am Gelenk zwischen den beiden Gliedern zu bleiben, statt über Wade und Hintergrund.
        var wedgeRadius: CGFloat {
            let other = hypot(reference.x - pivot.x, reference.y - pivot.y)
            return min(min(length, other) * 0.34, 40)
        }

        var length: CGFloat { hypot(now.x - pivot.x, now.y - pivot.y) }

        /// Ende der gestrichelten Linie, etwas länger als das Glied.
        func far(share: CGFloat) -> CGPoint {
            let spot = BoldStageMath.turned(now, around: pivot, to: end, share: share)
            return CGPoint(x: pivot.x + (spot.x - pivot.x) * Self.reach, y: pivot.y + (spot.y - pivot.y) * Self.reach)
        }
    }

    /// Die Ziellinie ist auch im dunklen Modus dunkel mit weißem Saum: Das Bild darunter ändert sich nicht, und so ist sie auf Haut, dunkler
    /// Hose und Grund zu sehen.
    static let goalInk = Color(white: 0.08)

    let bones: [[CGPoint]]
    let miss: [CGPoint]
    let limb: Limb?
    var reveal: Double

    var animatableData: Double {
        get { reveal }
        set { reveal = newValue }
    }

    var body: some View {
        Canvas { context, _ in
            func stroke(_ path: Path, _ color: Color, _ width: CGFloat) {
                context.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
            if let limb {
                let radius = limb.wedgeRadius
                let light = Gradient(colors: [Brand.miss.opacity(0.65), Brand.miss.opacity(0.5)])
                context.fill(BoldStageMath.wedge(at: limb.pivot, from: limb.now, to: limb.reference, radius: radius),
                             with: .radialGradient(light, center: limb.pivot, startRadius: 0, endRadius: max(radius, 1)))
                let far = limb.far(share: CGFloat(reveal))
                let start = limb.start(to: far)
                var goal = Path()
                for dash in TargetLimb.dashes(from: start, to: far, dash: 7, gap: 13) { goal.addLines([dash.from, dash.to]) }
                stroke(goal, .white, 9)
                stroke(goal, Self.goalInk, 4)
            }
            var lines = Path()
            for bone in bones where bone.count > 1 { lines.addLines(bone) }
            // Ein zarter dunkler Saum, damit die weißen Linien auch auf hellem Hemd und heller Wand zu sehen sind.
            stroke(lines, LoadColors.hand.opacity(0.28), 8)
            stroke(lines, .white.opacity(0.95), 5)
            if miss.count > 1 {
                var off = Path()
                off.addLines(miss)
                stroke(off, .white, 10)
                stroke(off, Brand.miss, 6.5)
            }
            for joint in bones.flatMap({ $0 }) {
                let isMiss = miss.contains(joint)
                let radius: CGFloat = joint == limb?.pivot ? 8 : 6.5
                let dot = Path(ellipseIn: CGRect(x: joint.x - radius, y: joint.y - radius, width: 2 * radius, height: 2 * radius))
                context.fill(dot, with: .color(.white))
                context.stroke(dot, with: .color(isMiss ? Brand.miss : LoadColors.hand), lineWidth: isMiss ? 3.5 : 2)
            }
        }
        .accessibilityHidden(true)
    }
}
