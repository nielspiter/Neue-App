import SwiftUI
import UIKit

// Fortschritt in der neuen Gestaltung: das Gewicht am Anfang, heute und am Ziel als drei Tellerstapel. Ein Teller steht immer für
// dieselbe Menge; die Zahlen daran sind die gewogenen und das Ziel des Plans. Beim Abnehmen wird der Stapel ebenso ruhig kleiner.

/// Reine Rechnung hinter den drei Stapeln, getestet.
struct Z2PlateStacks: Equatable {
    /// Ein Teller in der gewählten Einheit („0,5“ kg oder lb) und in kg.
    let step: Double
    let stepKg: Double
    /// Das kleinste der drei Gewichte liegt bei einem Teller.
    let lowKg: Double
    let start: Int
    let today: Int
    let goal: Int
    /// Höhe des höchsten Stapels in Tellern über dem ersten, auch zwischen zwei Tellern.
    let highest: Double

    /// Mehr Teller über dem ersten hat kein Stapel; das Maß je Teller wächst mit.
    static let most: Double = 20
    static let steps: [Double] = [0.1, 0.2, 0.5, 1, 2, 5, 10, 20]
    /// Liegt das Ziel näher am Anfang (Halten, Körperumbau), sagt ein Stapel nichts; dann bleibt die Kurve.
    static let leastChangeKg: Double = 1

    /// `perKg`: so viele Einheiten der Anzeige sind ein Kilo.
    static func make(startKg: Double, currentKg: Double, goalKg: Double, perKg: Double = Units.displayMass(1)) -> Z2PlateStacks? {
        guard perKg > 0, abs(goalKg - startKg) >= leastChangeKg else { return nil }
        let low: Double = min(startKg, currentKg, goalKg)
        let high: Double = max(startKg, currentKg, goalKg)
        let span: Double = (high - low) * perKg
        guard let step = steps.first(where: { span / $0 <= most + 0.001 }) else { return nil }
        let stepKg: Double = step / perKg
        func plates(_ kg: Double) -> Int { 1 + Int(((kg - low) / stepKg).rounded()) }
        return Z2PlateStacks(step: step, stepKg: stepKg, lowKg: low, start: plates(startKg), today: plates(currentKg),
                             goal: plates(goalKg), highest: (high - low) / stepKg)
    }

    /// Höhe eines Gewichts in Tellern über dem ersten.
    func level(_ kg: Double) -> CGFloat { CGFloat((kg - lowKg) / stepKg) }
}

/// Maße des Bildes, getestet.
struct Z2PlateStackLayout: Equatable {
    let width: CGFloat
    let height: CGFloat
    /// Abstand zweier Teller im Stapel.
    let pitch: CGFloat

    /// Bild eines Tellers 630 × 300; der Teller selbst reicht darin von 0,083 bis 0,767 der Höhe.
    static let ratio: CGFloat = 300.0 / 630.0
    static let plateTop: CGFloat = 0.083
    static let plateBottom: CGFloat = 0.767
    /// Umriss des Tellers im Bild als Ellipse: links und rechts, oben und unten.
    static let rimSide: CGFloat = 0.025
    static let rimTop: CGFloat = 0.087
    static let rimBottom: CGFloat = 0.753
    /// So weit vor dem Zielstapel endet der gepunktete Weg.
    static let planGap: CGFloat = 4
    static let axisRoom: CGFloat = 32
    /// Über dem höchsten Punkt: seine Zahl.
    static let labelRoom: CGFloat = 40
    /// So weit steht ein Punkt über dem obersten Teller.
    static let lift: CGFloat = 14

    static func height(screen: CGFloat) -> CGFloat { screen < 700 ? 224 : 286 }

    init(width: CGFloat, height: CGFloat, highest: Double) {
        self.width = width
        self.height = height
        let plate: CGFloat = width * 0.225
        let body: CGFloat = plate * Self.ratio * (Self.plateBottom - Self.plateTop)
        let room: CGFloat = height - Self.axisRoom - body - Self.lift - Self.labelRoom
        pitch = min(11, max(room, 0) / CGFloat(max(highest, 1)))
    }

    var plate: CGFloat { width * 0.225 }
    var image: CGSize { CGSize(width: plate, height: plate * Self.ratio) }
    var body: CGFloat { image.height * (Self.plateBottom - Self.plateTop) }
    /// Hier steht der unterste Teller.
    var ground: CGFloat { height - Self.axisRoom }
    var startX: CGFloat { plate / 2 }
    var todayX: CGFloat { width * 0.4 }
    var goalX: CGFloat { width - plate / 2 }

    /// Oberkante des Bildes für Teller `index` (0 = unten).
    func imageTop(_ index: Int) -> CGFloat { ground - image.height * Self.plateBottom - CGFloat(index) * pitch }
    /// Höhe des Punkts über dem Stapel, nie auf einem Teller.
    func dotY(level: CGFloat, plates: Int) -> CGFloat {
        let top: CGFloat = max(level, CGFloat(plates - 1))
        return lineY(level: top)
    }
    func lineY(level: CGFloat) -> CGFloat { ground - body - Self.lift - level * pitch }
    /// Oberkante des obersten Tellers.
    func stackTop(plates: Int) -> CGFloat { imageTop(plates - 1) + image.height * Self.plateTop }

    /// Der Weg nach Plan bis an den Rand des Zielstapels: Er läuft nie über dessen Teller. Kommt er von oben (beim Abnehmen), geht er
    /// bis zum Kreis über dem Stapel.
    func planned(_ points: [CGPoint], goalPlates: Int) -> [CGPoint] {
        let edge: CGFloat = goalX - plate / 2 - Self.planGap
        let top: CGFloat = stackTop(plates: goalPlates) - Self.planGap
        var out: [CGPoint] = []
        for point in points {
            // Entschieden wird am Rand selbst, nicht am nächsten Punkt: Der kann schon über dem Stapel liegen.
            if point.x > edge, let last = out.last, last.x < edge {
                let share: CGFloat = (edge - last.x) / (point.x - last.x)
                let height: CGFloat = last.y + (point.y - last.y) * share
                if height > top {
                    out.append(CGPoint(x: edge, y: height))
                    break
                }
            }
            out.append(point)
        }
        return out
    }
}

struct Z2PlateStackChart: View {
    let path: Z2WeightPath
    let stacks: Z2PlateStacks
    /// „Heute“ oder der Tag der letzten Wiegung.
    let lastLabel: String
    /// Das jüngste eigene Foto einer Mahlzeit; ohne Foto bleibt der oberste Teller leer.
    var photo: UIImage? = nil
    @Environment(\.colorScheme) private var colorScheme
    private var style: SurfaceStyle { SurfaceStyle.current }

    private static let plain: UIImage? = load("stapel-teller")

    private static func load(_ name: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "webp"), let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    var body: some View {
        let height: CGFloat = Z2PlateStackLayout.height(screen: UIScreen.main.bounds.height)
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            GeometryReader { geo in
                let layout = Z2PlateStackLayout(width: geo.size.width, height: height, highest: stacks.highest)
                content(layout)
            }
            .frame(height: height)
            // Das Maß in einer eigenen Zeile unter dem Bild, damit zwischen den Stapeln Ruhe ist.
            Text(T("stack.plate", Self.amount(Units.massText(stacks.stepKg))))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private var isRising: Bool { path.goalKg >= path.startKg }

    private func content(_ layout: Z2PlateStackLayout) -> some View {
        let start = CGPoint(x: layout.startX, y: layout.dotY(level: stacks.level(path.startKg), plates: stacks.start))
        let now = CGPoint(x: layout.todayX, y: layout.dotY(level: stacks.level(path.currentKg), plates: stacks.today))
        let goal = CGPoint(x: layout.goalX, y: layout.dotY(level: stacks.level(path.goalKg), plates: stacks.goal))
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(style.cardBorder.color).frame(width: layout.width, height: 1).offset(y: layout.ground + 1)
            stack(stacks.start, at: layout.startX, layout: layout, isServed: false)
            stack(stacks.today, at: layout.todayX, layout: layout, isServed: true)
            goalStack(layout)
            // Linien vor den Tellern: So sind sie ganz zu sehen und enden in ihren Kreisen. Ein schmaler heller Saum löst die Kurve vom Teller.
            plannedDots(layout, now: now, goal: goal)
            line(trend(layout, start: start, now: now))
            circles(start: start, now: now, goal: goal, reachesDot: layout.planned([now, goal], goalPlates: stacks.goal).last == goal)
            labels(layout, start: start, now: now, goal: goal)
            axis(layout)
        }
    }

    // MARK: Linien

    private func line(_ points: [CGPoint]) -> some View {
        let curve = Z2WeightCurve(points: points, isPlaced: true)
        return ZStack {
            curve.stroke(style.background.color, style: StrokeStyle(lineWidth: 7.5, lineCap: .round, lineJoin: .round))
            curve.stroke(style.kcalAccent.color, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
        }
    }

    /// Die geglättete Kurve zwischen den ersten beiden Stapeln, Anfang und Ende auf den Punkten.
    private func trend(_ layout: Z2PlateStackLayout, start: CGPoint, now: CGPoint) -> [CGPoint] {
        guard path.trend.count >= 2, let last = path.trend.last, last.x > 0 else { return [start, now] }
        // An der echten Zeitachse, ohne Knick: Ein waagerechtes Stück läse sich wie ein Stillstand.
        var points: [CGPoint] = path.trend.map { place($0, layout: layout, share: $0.x / last.x, from: layout.startX, to: layout.todayX) }
        points[0] = start
        points[points.count - 1] = now
        return points
    }

    /// Der Weg nach Plan vom Punkt von heute bis zum Punkt des Ziels.
    private func plannedDots(_ layout: Z2PlateStackLayout, now: CGPoint, goal: CGPoint) -> some View {
        let from: CGFloat = path.plan.first?.x ?? 0
        let length: CGFloat = max(path.goal.x - from, 0.0001)
        var all: [CGPoint] = path.plan.map {
            place($0, layout: layout, share: ($0.x - from) / length, from: layout.todayX, to: layout.goalX)
        }
        if let end = all.indices.last { all[end] = goal }
        let shown: [CGPoint] = layout.planned(Self.dense(all), goalPlates: stacks.goal)
        return Z2WeightDots(points: shown, from: now, to: goal)
            .stroke(Z2PlateTone.dash.color, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [0.1, 8]))
    }

    /// Zwischen je zwei Punkten drei weitere.
    static func dense(_ points: [CGPoint]) -> [CGPoint] {
        guard let first = points.first else { return [] }
        var out: [CGPoint] = [first]
        for index in 1..<max(points.count, 1) {
            let a: CGPoint = points[index - 1]
            let b: CGPoint = points[index]
            for part in 1...4 {
                let share: CGFloat = CGFloat(part) / 4
                out.append(CGPoint(x: a.x + (b.x - a.x) * share, y: a.y + (b.y - a.y) * share))
            }
        }
        return out
    }

    private func place(_ point: CGPoint, layout: Z2PlateStackLayout, share: CGFloat, from: CGFloat, to: CGFloat) -> CGPoint {
        CGPoint(x: from + (to - from) * share, y: layout.lineY(level: stacks.level(path.kg(at: point.y))))
    }

    private func circles(start: CGPoint, now: CGPoint, goal: CGPoint, reachesDot: Bool) -> some View {
        ZStack {
            Circle().fill(style.kcalAccent.color).frame(width: 9, height: 9).position(start)
            Circle().fill(style.kcalAccent.color).frame(width: 14, height: 14)
                .padding(2)
                .background(style.background.color, in: Circle())
                .position(now)
            // Endet der Weg am Rand des Zielstapels, ist der Stapel selbst das Ziel: kein Kreis, der ohne Verbindung darüber schwebt.
            if reachesDot {
                Circle().strokeBorder(style.primaryText.color, lineWidth: 2.4)
                    .background(style.background.color, in: Circle())
                    .frame(width: 14, height: 14)
                    .position(goal)
            }
        }
    }

    // MARK: Teller

    @ViewBuilder private func plate(_ image: UIImage?, size: CGSize) -> some View {
        if let image {
            Image(uiImage: image).resizable().interpolation(.high).frame(width: size.width, height: size.height)
                // Im Dunkeln ein ruhiges Blaugrau statt leuchtendem Weiß.
                .colorMultiply(colorScheme == .dark ? Z2PlateTone.dash.color : Z2PlateTone.onMark.color)
        } else {
            Ellipse().fill(Z2PlateTone.ring.color).frame(width: size.width, height: size.height * 0.68)
        }
    }

    /// Feiner Rand genau auf dem Umriss des Tellers. Der nächste Teller verdeckt ihn oben, unten bleibt er stehen.
    private func rim(_ size: CGSize, color: Color) -> some View {
        let width: CGFloat = size.width * (1 - 2 * Z2PlateStackLayout.rimSide)
        let height: CGFloat = size.height * (Z2PlateStackLayout.rimBottom - Z2PlateStackLayout.rimTop)
        return Ellipse().strokeBorder(color, lineWidth: 1)
            .frame(width: width, height: height)
            .offset(x: size.width * Z2PlateStackLayout.rimSide, y: size.height * Z2PlateStackLayout.rimTop)
    }

    private func plates(_ count: Int, layout: Z2PlateStackLayout, isServed: Bool, isGoal: Bool = false) -> some View {
        let line: Color = isGoal ? Z2PlateTone.goalRim.color : Z2PlateTone.rim.color
        return ZStack(alignment: .topLeading) {
            ForEach(0..<max(count, 0), id: \.self) { index in
                ZStack(alignment: .topLeading) {
                    if isGoal {
                        plate(Self.plain, size: layout.image).colorMultiply(Z2PlateTone.piece.color)
                    } else {
                        plate(Self.plain, size: layout.image)
                    }
                    rim(layout.image, color: line)
                }
                .offset(y: layout.imageTop(index))
            }
            if isServed, let photo { food(photo, layout: layout).offset(y: layout.imageTop(count - 1)) }
        }
    }

    /// Das Foto liegt schräg gesehen in der Mulde des obersten Tellers (0,62 der Breite, 0,47 der Höhe des Bildes).
    private func food(_ photo: UIImage, layout: Z2PlateStackLayout) -> some View {
        let side: CGFloat = layout.image.width * 0.6
        let flat: CGFloat = layout.image.height * 0.45 / side
        return Image(uiImage: photo).resizable().scaledToFill()
            .frame(width: side, height: side)
            .clipShape(Circle())
            .scaleEffect(x: 1, y: flat)
            .frame(width: layout.image.width, height: layout.image.height * 0.97)
    }

    private func stack(_ count: Int, at x: CGFloat, layout: Z2PlateStackLayout, isServed: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            Ellipse().fill(style.primaryText.color.opacity(colorScheme == .dark ? 0 : 0.28))
                .frame(width: layout.plate, height: layout.plate * 0.2)
                .blur(radius: 7)
                .offset(y: layout.ground - layout.plate * 0.13)
            plates(count, layout: layout, isServed: isServed)
        }
        .offset(x: x - layout.plate / 2)
    }

    /// Noch nicht erreicht: derselbe Stapel blasser in Blau mit gestricheltem Umriss.
    private func goalStack(_ layout: Z2PlateStackLayout) -> some View {
        let height: CGFloat = layout.body + CGFloat(stacks.goal - 1) * layout.pitch
        return ZStack(alignment: .topLeading) {
            plates(stacks.goal, layout: layout, isServed: false, isGoal: true)
                .compositingGroup()
                .opacity(0.75)
            Z2StackOutline(curve: layout.body * 0.46)
                .stroke(style.accentTint.color.opacity(0.8), style: StrokeStyle(lineWidth: 1.6, lineCap: .round, dash: [5, 4]))
                .frame(width: layout.plate, height: height + 2)
                .offset(y: layout.ground - height - 1)
        }
        .offset(x: layout.goalX - layout.plate / 2)
    }

    // MARK: Schrift

    @ViewBuilder private func labels(_ layout: Z2PlateStackLayout, start: CGPoint, now: CGPoint, goal: CGPoint) -> some View {
        let shift: CGFloat = isRising ? -22 : 22
        Text(Units.massText(path.startKg))
            .font(.subheadline)
            .foregroundColor(style.secondaryText.color)
            .fixedSize()
            .position(x: 32, y: start.y - 20)
        Text(Units.massText(path.currentKg))
            .font(.title2.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .fixedSize()
            .position(x: now.x + shift, y: now.y - 26)
        Text(T("gp376.weight.goal", Units.massText(path.goalKg)))
            .font(.body.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: 130, alignment: .trailing)
            .position(x: layout.width - 65, y: goal.y - 24)
        note(layout, goal: goal)
    }

    /// Was bis zum Ziel fehlt, direkt am Stapel: beim Zunehmen zwischen heute und Ziel, sonst über dem niedrigen Zielstapel.
    @ViewBuilder private func note(_ layout: Z2PlateStackLayout, goal: CGPoint) -> some View {
        let left: CGFloat = layout.todayX + layout.plate / 2 + 6
        let room: CGFloat = max(layout.goalX - layout.plate / 2 - 6 - left, 40)
        let isPast: Bool = (path.goalKg - path.currentKg) * (path.goalKg - path.startKg) <= 0
        let isDone: Bool = isPast || abs(path.goalKg - path.currentKg) < 0.05
        let bottom: CGFloat = isRising ? layout.ground - 2 : goal.y - 42
        if !isDone {
            Text(T("stack.left", Self.amount(Units.massText(abs(path.goalKg - path.currentKg)))))
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
                .multilineTextAlignment(isRising ? .leading : .trailing)
                .minimumScaleFactor(0.8)
                .frame(width: room, height: max(bottom, 0), alignment: isRising ? .bottomLeading : .bottomTrailing)
                .offset(x: isRising ? left : layout.width - room)
        }
    }

    /// Zahl und Einheit bleiben in einer Zeile.
    private static func amount(_ text: String) -> String { text.replacingOccurrences(of: " ", with: "\u{00A0}") }

    private func axis(_ layout: Z2PlateStackLayout) -> some View {
        let y: CGFloat = layout.ground + 20
        return ZStack {
            Text(path.startDate.shown(.dateTime.month(.wide).locale(AppLanguage.locale)))
                .foregroundColor(style.secondaryText.color)
                .frame(width: layout.plate, alignment: .leading)
                .position(x: layout.startX, y: y)
            Text(lastLabel)
                .fontWeight(.semibold)
                .foregroundColor(style.background.color)
                .padding(.horizontal, style.spacing.s)
                .frame(maxWidth: 110, minHeight: 24)
                .background(style.accentTint.color, in: Capsule())
                .fixedSize()
                .position(x: layout.todayX, y: y)
            Text(Z2WeightPath.month(path.goalDate))
                .foregroundColor(style.secondaryText.color)
                .frame(width: 100, alignment: .trailing)
                .position(x: layout.width - 50, y: y)
        }
        .font(.footnote)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}

/// Umriss eines Stapels: gerade Seiten, oben und unten der runde Rand des Tellers.
struct Z2StackOutline: Shape {
    /// Halbe Höhe des Tellerrands.
    let curve: CGFloat

    func path(in rect: CGRect) -> Path {
        let c: CGFloat = min(curve, rect.height / 2)
        // Vier Bögen einer Ellipse.
        let kx: CGFloat = rect.width / 2 * 0.5523
        let ky: CGFloat = c * 0.5523
        let top: CGFloat = rect.minY + c
        let bottom: CGFloat = rect.maxY - c
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: bottom))
        path.addLine(to: CGPoint(x: rect.minX, y: top))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.minY), control1: CGPoint(x: rect.minX, y: top - ky),
                      control2: CGPoint(x: rect.midX - kx, y: rect.minY))
        path.addCurve(to: CGPoint(x: rect.maxX, y: top), control1: CGPoint(x: rect.midX + kx, y: rect.minY),
                      control2: CGPoint(x: rect.maxX, y: top - ky))
        path.addLine(to: CGPoint(x: rect.maxX, y: bottom))
        path.addCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control1: CGPoint(x: rect.maxX, y: bottom + ky),
                      control2: CGPoint(x: rect.midX + kx, y: rect.maxY))
        path.addCurve(to: CGPoint(x: rect.minX, y: bottom), control1: CGPoint(x: rect.midX - kx, y: rect.maxY),
                      control2: CGPoint(x: rect.minX, y: bottom + ky))
        path.closeSubpath()
        return path
    }
}
