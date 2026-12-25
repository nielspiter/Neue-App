import SwiftUI

/// Das Markenzeichen: die Straße bis zur Prüfung. Dunkles Band mit weißer Strichlinie, am Rand ein Meilenstein je Tag,
/// ein gelber Punkt (das eigene Auto) an der jetzigen Etappe, am Ende die Zielflagge mit Datum.
/// Senkrecht auf Themen, waagerecht auf Heute, im Plan und nach jeder Etappe: überall dieselbe Straße.
struct RoadView: View {
    var axis: Axis = .horizontal
    let stage: Int
    let total: Int
    let progress: Double
    /// Datum am Ziel, z. B. „25.01.“
    let goal: String

    static let band: CGFloat = 62
    static let column: CGFloat = 96

    var body: some View {
        GeometryReader { geo in
            let shape = RoadShape(axis: axis)
            let rect = CGRect(origin: .zero, size: geo.size)
            ZStack {
                shape.stroke(Palette.asphalt, style: StrokeStyle(lineWidth: Self.band, lineCap: .round, lineJoin: .round))
                // Die Strichlinie endet vor der Zielflagge.
                shape.trim(from: 0, to: Self.dashEnd(length: axis == .vertical ? geo.size.height : geo.size.width))
                    .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [13, 12]))
                milestones(in: rect)
                goalFlag.position(shape.point(1, in: rect))
                CarDot(number: stage)
                    .modifier(OnRoad(t: Self.shown(progress), axis: axis, rect: rect))
            }
        }
        .frame(width: axis == .vertical ? Self.column : nil, height: axis == .horizontal ? Self.column : nil)
        .accessibilityElement()
        .accessibilityLabel(T("road.a11y", stage, goal))
    }

    /// Anteil des Wegs, auf dem der Punkt steht: Start und Ziel bleiben frei.
    static func shown(_ progress: Double) -> Double { 0.04 + min(1, max(0, progress)) * 0.78 }

    /// Ein Meilenstein je Tag; bei sehr langen Wegen nur jeder zweite, dritte …
    static func milestoneSteps(total: Int) -> [Int] {
        guard total > 1 else { return [] }
        let step = max(1, Int((Double(total) / 60).rounded(.up)))
        return Array(stride(from: 0, through: total, by: step))
    }

    private func milestones(in rect: CGRect) -> some View {
        Canvas { ctx, size in
            let shape = RoadShape(axis: axis)
            for i in Self.milestoneSteps(total: total) {
                let share = Double(i) / Double(max(1, total))
                let p = shape.point(Self.shown(share), in: rect)
                let off = Self.band / 2 - 6
                let c = axis == .vertical ? CGPoint(x: p.x + off, y: p.y) : CGPoint(x: p.x, y: p.y + off)
                let passed = share <= progress + 0.0001
                let r: CGFloat = 1.5
                ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)),
                         with: .color(passed ? Palette.marker : .white.opacity(0.55)))
            }
        }
        .allowsHitTesting(false)
    }

    private var goalFlag: some View {
        VStack(spacing: 2) {
            Image(systemName: "flag.checkered").font(.system(size: 17, weight: .semibold))
            Text(goal).font(.custom("NataSans-SemiBold", fixedSize: 12)).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: Self.band - 8)
        }
        .foregroundStyle(.white)
    }

    /// Anteil des Wegs mit Strichlinie: 40 pt vor dem Mittelpunkt der Flagge ist Schluss.
    static func dashEnd(length: CGFloat) -> CGFloat { max(0, 1 - 40 / max(41, length - band)) }
}

/// Bild der Begrüßungsseite: dieselbe Straße wie überall, am ersten Tag.
struct WelcomeRoad: View {
    var body: some View {
        RoadView(stage: 1, total: 28, progress: 0, goal: T("tab.exam")).accessibilityHidden(true)
    }
}

/// Der gelbe Punkt mit der Nummer der Etappe.
private struct CarDot: View {
    let number: Int
    var body: some View {
        Circle().fill(Palette.marker)
            .overlay(Circle().stroke(Palette.asphalt, lineWidth: 4))
            .overlay {
                Text("\(number)").font(.custom("NataSans-SemiBold", fixedSize: 14)).foregroundStyle(Palette.signInk)
                    .lineLimit(1).minimumScaleFactor(0.6).padding(5)
            }
            .frame(width: 36, height: 36)
            // Etwas Straße rundherum, damit neben dem Punkt kein Rest der Strichlinie stehen bleibt.
            .background(Circle().fill(Palette.asphalt).padding(-8))
    }
}

/// Setzt den Punkt auf die Straße und lässt ihn beim Weiterkommen entlangfahren.
private struct OnRoad: ViewModifier, Animatable {
    var t: Double
    let axis: Axis
    let rect: CGRect
    var animatableData: Double {
        get { t }
        set { t = newValue }
    }
    func body(content: Content) -> some View {
        content.position(RoadShape(axis: axis).point(t, in: rect))
    }
}

/// Sanfte Schlangenlinie durch die Mitte der Fläche.
struct RoadShape: Shape {
    let axis: Axis

    func point(_ t: Double, in r: CGRect) -> CGPoint {
        let half = RoadView.band / 2
        let length = axis == .vertical ? r.height : r.width
        let cross = axis == .vertical ? r.width : r.height
        let swing = max(0, cross / 2 - half)
        let along = half + CGFloat(t) * max(0, length - 2 * half)
        let turns = axis == .vertical ? 2.0 : 1.5
        let side = cross / 2 + CGFloat(sin(t * .pi * turns)) * swing
        return axis == .vertical ? CGPoint(x: r.minX + side, y: r.minY + along) : CGPoint(x: r.minX + along, y: r.minY + side)
    }

    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: point(0, in: r))
        for i in 1...80 { p.addLine(to: point(Double(i) / 80, in: r)) }
        return p
    }
}

/// Waagerechte Straße mit einem Satz darunter: Wie weit ist es bis zur Prüfung?
struct RoadBlock: View {
    @Environment(LearningStore.self) private var store
    /// Startwert für die Fahrt nach einer Etappe (nil = steht gleich am Ziel).
    var from: Double?
    @State private var shown: Double?

    var body: some View {
        let road = store.road()
        VStack(alignment: .leading, spacing: 12) {
            RoadView(stage: road.stage, total: road.total, progress: shown ?? from ?? road.progress, goal: RoadText.goal(store))
            Text(RoadText.caption(store)).font(AppFont.body).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear {
            guard from != nil else { return }
            withAnimation(.easeInOut(duration: 1.2).delay(0.4)) { shown = road.progress }
        }
    }
}

/// Texte rund um Termin und Strecke, an einer Stelle, damit überall dasselbe steht.
@MainActor
enum RoadText {
    static func short(_ d: Date) -> String {
        d.formatted(.dateTime.day(.twoDigits).month(.twoDigits).locale(AppLang.locale))
    }

    static func goal(_ store: LearningStore) -> String {
        guard let d = store.data.examDate, store.examDay() != .past else { return T("me.noDate") }
        return store.data.examDateIsRough == true ? T("road.about", short(d)) : short(d)
    }

    static func caption(_ store: LearningStore) -> String {
        switch store.examDay() {
        case .none: return T("road.captionNone")
        case .past: return T("road.captionPast")
        case .today: return T("road.captionToday")
        case .ahead(let n):
            if store.data.examDateIsRough == true { return T("road.captionAbout", n) }
            return T("road.caption", n, store.data.examDate.map(short) ?? "")
        }
    }
}
