import SwiftUI
import PhotoCore

/// Rechnung zum randlosen Bild im Technik-Check (neue Gestaltung). Testbar.
enum BoldStageMath {
    /// Höhe des Bodens und Seitenverhältnis im freigestellten Beispielbild.
    private static let artFloor: CGFloat = 0.958
    static let artAspect: CGFloat = 844.0 / 1250

    /// Das freigestellte Beispiel: Die Sohlen stehen 34 Punkt über dem unteren Rand.
    static func artRect(in size: CGSize) -> CGRect {
        let floor = max(size.height - 34, 1)
        var high = (floor + 6) / artFloor
        if high * artAspect > size.width * 1.05 { high = size.width * 1.05 / artAspect }
        let wide = high * artAspect
        return CGRect(x: min(14, size.width - wide), y: floor - high * artFloor, width: wide, height: high)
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

    var body: some View {
        GeometryReader { geo in
            let size = CGSize(width: geo.size.width, height: geo.size.height + top)
            let frame = art == nil ? BoldStageMath.photoRect(in: size, top: top, aspect: aspect, pose: pose) : BoldStageMath.artRect(in: size)
            ZStack(alignment: .topLeading) {
                picture(frame, size: size)
                BoldPoseLines(bones: bones.map { $0.map { point($0, frame) } }, miss: missLine.map { point($0, frame) }, limb: limb(frame),
                              reveal: arrived || reduceMotion ? 1 : 0)
                if let limb = limb(frame) { goalLabel(limb, size: size) }
                number(frame, size: size)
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

    private func goalLabel(_ limb: BoldPoseLines.Limb, size: CGSize) -> some View {
        let far = limb.far(share: 1)
        let side: CGFloat = far.x <= limb.now.x ? -9 : 9
        return Text(T("angle.goal"))
            .font(Brand.fixed(15, medium: true))
            .foregroundStyle(Brand.ink)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(Brand.page, in: Capsule())
            .fixedSize()
            .position(x: min(max(far.x + side, 38), size.width - 38), y: min(max(far.y - 21, top + 16), size.height - 50))
    }

    /// Die Zahl nur, wenn ein Winkel danebenliegt; im Zielbereich stehen alle Winkel unter dem Bild.
    @ViewBuilder
    private func number(_ frame: CGRect, size: CGSize) -> some View {
        if isOutside, let main, let anchor = pose.anchor(for: main.joint) {
            let y = min(max(point(anchor, frame).y - 104, top + 56), max(size.height - 60 - BoldStageMath.blockHeight, top + 56))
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
                    .offset(x: 16, y: top + 6)
            }
        }
    }

    private func spot(_ frame: CGRect, y: CGFloat, width: CGFloat) -> BoldStageMath.Spot {
        let lines = bones.map { $0.map { point($0, frame) } }
        let limbs: [(CGPoint, CGPoint)] = lines.flatMap { line in Array(zip(line, line.dropFirst())) }
        var thick: CGFloat = 40
        if let hip = pose.hip, let knee = pose.knee {
            let a = point(hip, frame)
            let b = point(knee, frame)
            thick = hypot(a.x - b.x, a.y - b.y) * 0.42
        }
        let onLeft = goal.map { $0.end.x <= $0.now.x } ?? true
        return BoldStageMath.spot(limbs: limbs, from: y, width: width, thick: thick, goalOnLeft: onLeft)
    }

    private func block(_ result: AngleResult, size: CGSize, alignment: HorizontalAlignment, room: CGFloat, isPanel: Bool = false) -> some View {
        let points: CGFloat = isPanel || size.height < 520 ? 56 : 76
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

        /// Die gestrichelte Linie beginnt am Rand des Gelenkpunkts.
        func start(to far: CGPoint) -> CGPoint {
            let way = hypot(far.x - pivot.x, far.y - pivot.y)
            guard way > 0 else { return pivot }
            let share = min(10 / way, 1)
            return CGPoint(x: pivot.x + (far.x - pivot.x) * share, y: pivot.y + (far.y - pivot.y) * share)
        }

        var length: CGFloat { hypot(now.x - pivot.x, now.y - pivot.y) }

        /// Ende der gestrichelten Linie, ein Viertel länger als das Glied.
        func far(share: CGFloat) -> CGPoint {
            let spot = BoldStageMath.turned(now, around: pivot, to: end, share: share)
            return CGPoint(x: pivot.x + (spot.x - pivot.x) * 1.25, y: pivot.y + (spot.y - pivot.y) * 1.25)
        }
    }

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
                let radius = min(limb.length * 0.78, 110)
                let light = Gradient(colors: [Brand.miss.opacity(0.55), Brand.miss.opacity(0.16)])
                context.fill(BoldStageMath.wedge(at: limb.pivot, from: limb.now, to: limb.reference, radius: radius),
                             with: .radialGradient(light, center: limb.pivot, startRadius: 0, endRadius: max(radius, 1)))
                let far = limb.far(share: CGFloat(reveal))
                let start = limb.start(to: far)
                var goal = Path()
                for dash in TargetLimb.dashes(from: start, to: far, dash: 7, gap: 11) { goal.addLines([dash.from, dash.to]) }
                stroke(goal, Brand.page.opacity(0.9), 8)
                stroke(goal, Brand.ink, 4)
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
