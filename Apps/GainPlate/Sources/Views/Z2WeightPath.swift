import SwiftUI

/// GP-0376: der Weg zum Zielgewicht auf echter Zeitachse. Durchgezogen, was gewogen ist, gepunktet der Weg nach Plan ab
/// heute bis `GainPlan.goalDate`. Der Plan-Weg wird nie an das heutige Gewicht gebogen: Liegt es daneben, beginnen die
/// Punkte sichtbar darüber oder darunter.
struct Z2WeightPath: Equatable {
    /// Alle Punkte 0…1, y von oben.
    let trend: [CGPoint]
    let plan: [CGPoint]
    let goal: CGPoint
    let startDate: Date
    let lastDate: Date
    let goalDate: Date
    let startKg: Double
    let currentKg: Double
    let goalKg: Double

    var isRising: Bool { goalKg >= currentKg }

    /// `nil` ohne erlaubte Prognose, ohne Plan, mit weniger als zwei Wiegungen oder wenn der Zieltag schon vorbei ist.
    static func make(points: [Z2ProgressTen.Point], plan: GainPlan?, showsForecast: Bool, hasMonth: Bool, now: Date = .now,
                     calendar: Calendar = .app) -> Z2WeightPath? {
        guard showsForecast, hasMonth, let plan, plan.startWeight > 0, plan.targetWeight > 0 else { return nil }
        let today: Date = calendar.startOfDay(for: now)
        let goalDate: Date = calendar.startOfDay(for: plan.goalDate)
        let trend: [(date: Date, kg: Double)] = Z2WeightHeadline.smoothed(points)
        guard goalDate > today, let first = trend.first, let last = trend.last, last.date > first.date, goalDate > last.date else { return nil }
        let days: Int = max(calendar.dateComponents([.day], from: today, to: goalDate).day ?? 0, 1)
        // Fein genug für eine gleichmäßige Punktreihe, auch bei langen Plänen höchstens rund 180 Stützstellen.
        let every: Int = max(days / 180, 1)
        var path: [(date: Date, kg: Double)] = stride(from: 0, to: days, by: every).compactMap { (offset: Int) -> (date: Date, kg: Double)? in
            guard let day = calendar.date(byAdding: .day, value: offset, to: today) else { return nil }
            return (date: day, kg: Z2PlanCourse.sollKg(plan: plan, at: day, calendar: calendar))
        }
        path.append((date: goalDate, kg: plan.targetWeight))
        let kilos: [Double] = trend.map { $0.kg } + path.map { $0.kg }
        let low: Double = kilos.min() ?? 0
        let span: Double = max((kilos.max() ?? 1) - low, 1)
        let from: Double = first.date.timeIntervalSince1970
        let time: Double = max(goalDate.timeIntervalSince1970 - from, 1)
        func place(_ point: (date: Date, kg: Double)) -> CGPoint {
            CGPoint(x: (point.date.timeIntervalSince1970 - from) / time, y: 1 - (point.kg - low) / span)
        }
        return Z2WeightPath(trend: trend.map { place($0) }, plan: path.map { place($0) }, goal: place((date: goalDate, kg: plan.targetWeight)),
                            startDate: first.date, lastDate: last.date, goalDate: goalDate,
                            startKg: first.kg, currentKg: last.kg, goalKg: plan.targetWeight)
    }

    /// „Juli 2027“.
    static func month(_ date: Date) -> String {
        date.shown(.dateTime.month(.wide).year().locale(AppLanguage.locale))
    }

    /// Gewicht zu einer Höhe 0…1 (y von oben), aus den beiden bekannten Enden.
    func kg(at y: CGFloat) -> Double {
        guard let first = trend.first, abs(goal.y - first.y) > 0.0001 else { return startKg }
        return startKg + Double((y - first.y) / (goal.y - first.y)) * (goalKg - startKg)
    }

    /// Welche Beschriftung unter der Achse Platz hat: in der Mitte steht immer „Heute“, der Rand weicht.
    static func edgeLabels(todayX: CGFloat, width: CGFloat) -> (start: Bool, goal: Bool) {
        (start: todayX >= 100, goal: width - todayX >= 130)
    }
}

struct Z2WeightPathChart: View {
    let path: Z2WeightPath
    /// „Heute“ oder der Tag der letzten Wiegung.
    let lastLabel: String
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Höhe samt Zahlen und Achse.
    static let height: CGFloat = 250
    private static let top: CGFloat = 44
    private static let curveHeight: CGFloat = 154
    private static let axisY: CGFloat = 224

    var body: some View {
        GeometryReader { geo in
            let width: CGFloat = geo.size.width
            let now: CGPoint = at(path.trend.last ?? .zero, width: width)
            let start: CGPoint = at(path.trend.first ?? .zero, width: width)
            let goal: CGPoint = at(path.goal, width: width)
            ZStack(alignment: .topLeading) {
                Rectangle().fill(style.cardBorder.color).frame(width: width, height: 1).offset(y: Self.axisY)
                Rectangle().fill(style.accentTint.color.opacity(0.35))
                    .frame(width: 1.5, height: max(Self.axisY - now.y, 0))
                    .offset(x: now.x - 0.75, y: now.y)
                Z2WeightDots(points: path.plan.map { at($0, width: width) }, from: now, to: goal)
                    .stroke(Z2PlateTone.dash.color, style: StrokeStyle(lineWidth: 2.4, lineCap: .round, dash: [0.1, 8]))
                Z2WeightCurve(points: path.trend.map { at($0, width: width) }, isPlaced: true)
                    .stroke(style.kcalAccent.color, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
                Circle().fill(style.kcalAccent.color).frame(width: 14, height: 14).position(now)
                Circle().strokeBorder(style.primaryText.color, lineWidth: 2.4).frame(width: 14, height: 14).position(goal)
                labels(width: width, start: start, now: now, goal: goal)
                axis(width: width, now: now)
            }
        }
        .frame(height: Self.height)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func at(_ point: CGPoint, width: CGFloat) -> CGPoint {
        CGPoint(x: 7 + point.x * max(width - 14, 0), y: Self.top + point.y * Self.curveHeight)
    }

    /// Aufbau: heutiges Gewicht über der Kurve, Anfang darunter. Beim Abnehmen umgekehrt, damit nichts auf den Punkten liegt.
    @ViewBuilder private func labels(width: CGFloat, start: CGPoint, now: CGPoint, goal: CGPoint) -> some View {
        let isUp: Bool = path.isRising
        let shift: CGFloat = isUp ? -24 : 24
        let nowX: CGFloat = min(max(now.x + shift, 46), width - 46)
        // Kurz vor dem Ziel lägen beide Zahlen aufeinander; dann steht das Ziel auf der anderen Seite des Kreises.
        let isClose: Bool = goal.x - now.x < 150 && abs(goal.y - now.y) < 34
        if now.x >= 100 {
            Text(Units.massText(path.startKg))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize()
                .position(x: 28, y: start.y + (isUp ? 16 : -18))
        }
        Text(Units.massText(path.currentKg))
            .font(.title2.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .fixedSize()
            .position(x: nowX, y: now.y - 26)
        Text(T("gp376.weight.goal", Units.massText(path.goalKg)))
            .font(.body.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .fixedSize()
            .frame(width: width, alignment: .trailing)
            .position(x: width / 2, y: goal.y + (isClose ? 24 : -24))
    }

    private func axis(width: CGFloat, now: CGPoint) -> some View {
        let shown: (start: Bool, goal: Bool) = Z2WeightPath.edgeLabels(todayX: now.x, width: width)
        return ZStack {
            HStack(spacing: 0) {
                if shown.start { Text(path.startDate.shown(.dateTime.month(.wide).locale(AppLanguage.locale))) }
                Spacer(minLength: 0)
                if shown.goal { Text(Z2WeightPath.month(path.goalDate)) }
            }
            .foregroundColor(style.secondaryText.color)
            Text(lastLabel)
                .fontWeight(.semibold)
                .foregroundColor(style.accentTint.color)
                .fixedSize()
                .position(x: min(max(now.x, 36), width - 36), y: 10)
        }
        .font(.footnote)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(width: width, height: 20)
        .offset(y: Self.axisY + 5)
    }
}

/// Die Punktreihe des Plans; frei bleiben 16 um den heutigen Punkt und 11 um den Zielkreis.
struct Z2WeightDots: Shape {
    let points: [CGPoint]
    let from: CGPoint
    let to: CGPoint
    static let gapNow: CGFloat = 16
    static let gapGoal: CGFloat = 11

    static func kept(_ points: [CGPoint], from: CGPoint, to: CGPoint) -> [CGPoint] {
        points.filter { point in
            hypot(point.x - from.x, point.y - from.y) >= gapNow && hypot(point.x - to.x, point.y - to.y) >= gapGoal
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addLines(Self.kept(points, from: from, to: to))
        return path
    }
}
