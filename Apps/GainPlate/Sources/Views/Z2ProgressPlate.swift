import SwiftUI

// GP-0375: Fortschritt nach dem Meisterentwurf: oben die Tage dieser Woche als Teller, dann das Gewicht mit seinem Weg zum Ziel
// (`Z2WeightPath`, GP-0376). Zahlen kommen fertig von der Seite; nur gezeigt, wo sie erlaubt sind.

/// Ein Tag für die Teller im Fortschritt.
struct Z2PlateDate: Identifiable {
    let date: Date
    let mark: Z2DayMark?
    let isFuture: Bool
    let isToday: Bool
    /// Zahl und Lage für VoiceOver.
    let spoken: String
    var id: Date { date }
}

/// „3 von 4 Tagen im Zielbereich“ und die sieben Teller der Woche, darunter das Wort, wenn ein Tag daneben liegt.
struct Z2WeekPlates: View {
    let days: [Z2PlateDate]
    let inside: Int
    let rated: Int
    /// Neue Gestaltung: Oben führt das Gewicht, darum steht der Satz zur Woche ohne große Zahl.
    var isQuiet: Bool = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            if rated > 0, isQuiet {
                quietTitle
                    .font(.title3.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            } else if rated > 0 {
                Z2BigNumber(number: "\(inside)", words: T(rated == 1 ? "gp375.week.of.one" : "gp375.week.of", rated),
                            good: T("gp300.word.inside"))
                    .accessibilityElement(children: .combine)
            } else {
                Text(T("gp375.week.none"))
                    .font(.title3)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(days.filter { !$0.isFuture }) { day in
                        Z2DayRow(title: title(day), mark: day.mark, isToday: day.isToday)
                            .accessibilityElement(children: .ignore)
                            .accessibilityLabel(day.spoken)
                    }
                }
            } else {
                HStack(alignment: .top, spacing: 0) { ForEach(days) { column($0) } }
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „2 von 4 Tagen im Zielbereich“ in einer Schriftgröße.
    private var quietTitle: Text {
        let words: String = "\(inside) " + T(rated == 1 ? "gp375.week.of.one" : "gp375.week.of", rated) + " "
        return Text(words) + Text(T("gp300.word.inside")).foregroundColor(style.balanceGood.color)
    }

    private func title(_ day: Z2PlateDate) -> String {
        NewTodayWeek.weekdayLabel(day.date) + "\u{00A0}" + day.date.shown(.dateTime.day())
    }

    /// Unter dem Teller nur, was kein Haken sagt: „darüber“, „darunter“, „läuft“.
    private func column(_ day: Z2PlateDate) -> some View {
        let word: String = day.mark?.level == .inside && !day.isToday ? "" : day.mark?.wordKey(isToday: day.isToday).map { T($0) } ?? ""
        return VStack(spacing: style.spacing.xs) {
            Text(title(day))
            Z2DayPlate(mark: day.mark, side: 46, isFuture: day.isFuture, isRunning: day.isToday && day.mark?.has == true)
            Text(word.isEmpty ? " " : word)
        }
        .font(.footnote.weight(day.isToday ? .semibold : .regular))
        .foregroundColor(day.isToday ? style.accentTint.color : style.secondaryText.color)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.spoken)
        .accessibilityHidden(day.isFuture)
    }
}

/// „3,2 kg zugenommen“, darunter der Monat, in dem der Plan am Ziel ist, und der Weg dorthin. Ohne erlaubte Prognose rechts,
/// was bis zum Ziel fehlt, und nur der geglättete Verlauf mit Anfangs- und Endwert.
struct Z2WeightHeadline: View {
    let data: NewProgressSummary
    let changeKg: Double?
    var plan: GainPlan? = nil
    var showsForecast: Bool = false
    /// Neue Gestaltung: „3,2 kg zugenommen“ führt die Seite mit einer großen Zahl.
    var isLead: Bool = false
    /// Neue Gestaltung: das jüngste eigene Mahlzeitenfoto für den obersten Teller von heute.
    var mealPhoto: UIImage? = nil
    let onAdd: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Schmaler als die Seite: Der Satz zum Ziel bricht in zwei ähnlich lange Zeilen um, nie steht das letzte Wort allein.
    @ScaledMetric(relativeTo: .body) private var goalWidth: CGFloat = 270
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let points: [Z2ProgressTen.Point] = data.weightPoints.map { Z2ProgressTen.Point(date: $0.date, kg: $0.kg) }
        let way: Z2WeightPath? = Z2WeightPath.make(points: points, plan: plan, showsForecast: showsForecast,
                                                   hasMonth: data.targetMonth != nil)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            if isLead, let changeKg, let lead = Self.lead(changeKg: changeKg) {
                Z2BigNumber(number: lead.number, words: lead.words, wordsFont: .title3.weight(.semibold))
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Self.title(changeKg: changeKg))
                    .accessibilityAddTraits(.isHeader)
                if way == nil, let left = Self.left(changeKg: changeKg, currentKg: data.currentKg, goalKg: data.goalKg) {
                    Text(left)
                        .font(.body)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                    Text(changeKg.map { Self.title(changeKg: $0) } ?? T("gp355c.weight.title"))
                        .font(.title3.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                } trailing: {
                    if way == nil, let left = Self.left(changeKg: changeKg, currentKg: data.currentKg, goalKg: data.goalKg) {
                        Text(left).font(.body).foregroundColor(style.secondaryText.color)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            if let way {
                Text(T("gp376.weight.month", Z2WeightPath.month(way.goalDate)))
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : goalWidth, alignment: .leading)
            }
            if let way, !typeSize.isAccessibilitySize {
                pathChart(way)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("ns.range.a11y", T("gp355c.weight.title"),
                                          Units.massText(way.currentKg - way.startKg, signed: true), Units.massText(way.currentKg))
                                        + ", " + T("gp376.weight.goal", Units.massText(way.goalKg)))
            } else if points.count >= 2 {
                chart(points)
            } else {
                Text(T("gp355c.weight.empty"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(action: onAdd) { Text(T("weight.add")).frame(maxWidth: .infinity) }
                .buttonStyle(SurfaceSecondaryButtonStyle())
                // Mit dem Abstand des Stapels mindestens 20 Punkt unter der Zeitachse.
                .padding(.top, style.spacing.m)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Neue Gestaltung: drei Tellerstapel. Beim Halten (Ziel nah am Anfang) und in der bisherigen Gestaltung die Kurve.
    @ViewBuilder private func pathChart(_ way: Z2WeightPath) -> some View {
        let stacks: Z2PlateStacks? = isLead ? Z2PlateStacks.make(startKg: way.startKg, currentKg: way.currentKg, goalKg: way.goalKg) : nil
        if let stacks {
            Z2PlateStackChart(path: way, stacks: stacks, lastLabel: Self.lastDay(way.lastDate), photo: mealPhoto)
        } else {
            Z2WeightPathChart(path: way, lastLabel: Self.lastDay(way.lastDate))
        }
    }

    /// Platz für die Kilo-Zahl über dem höchsten Punkt der Kurve.
    private static let labelRoom: CGFloat = 36

    /// Die Richtung steht als Wort da, die Zahl ohne Vorzeichen.
    static func title(changeKg: Double) -> String {
        let amount: String = Units.massText(abs(changeKg))
        if abs(changeKg) < 0.05 { return T("gp375.weight.same") }
        return T(changeKg > 0 ? "gp375.weight.up" : "gp375.weight.down", amount)
    }

    /// Große Zahl und ihre Worte: „3,2“ und „kg zugenommen“. Beginnt der Satz nicht mit der Zahl („Mais 3,2 kg“), steht er ganz groß da;
    /// ohne Veränderung gibt es keine Zahl.
    static func lead(changeKg: Double) -> (number: String, words: String)? {
        guard abs(changeKg) >= 0.05 else { return nil }
        let full: String = title(changeKg: changeKg)
        let number: String = Units.number(Units.displayMass(abs(changeKg)), decimals: 1, signed: false)
        guard full.hasPrefix(number) else { return (number: full, words: "") }
        return (number: number, words: String(full.dropFirst(number.count)).trimmingCharacters(in: .whitespaces))
    }

    /// „noch 6,2 bis 74 kg“; ohne Ziel und am Ziel nichts.
    static func left(changeKg: Double?, currentKg: Double?, goalKg: Double?) -> String? {
        guard let currentKg, let goalKg, abs(goalKg - currentKg) >= 0.05 else { return nil }
        // Schon darüber hinaus (vom Start aus gesehen): kein „noch“.
        if let changeKg, abs(changeKg) >= 0.05 {
            let start: Double = currentKg - changeKg
            guard (goalKg - currentKg) * (goalKg - start) > 0 else { return nil }
        }
        return T("gp375.weight.left", Units.number(Units.displayMass(abs(goalKg - currentKg)), decimals: 1, signed: false), Units.massText(goalKg))
    }

    /// „1. September“: Tag und Monat bleiben in einer Zeile.
    static func day(_ date: Date) -> String {
        date.shown(.dateTime.day().month(.wide).locale(AppLanguage.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    /// Geglättet; Anfang und Ende sind die gewogenen Zahlen, die daneben stehen. Leer mit weniger als zwei Wiegungen.
    nonisolated static func smoothed(_ points: [Z2ProgressTen.Point]) -> [(date: Date, kg: Double)] {
        var trend: [(date: Date, kg: Double)] = WeightTrend.smooth(points.map { (date: $0.date, kg: $0.kg) })
        guard trend.count >= 2, let first = points.first, let last = points.last else { return [] }
        trend[0].kg = first.kg
        trend[trend.count - 1].kg = last.kg
        return trend
    }

    /// Punkte als Anteil der Fläche (0…1, y von oben).
    static func place(_ points: [Z2ProgressTen.Point]) -> [CGPoint] {
        let trend: [(date: Date, kg: Double)] = smoothed(points)
        guard !trend.isEmpty else { return [] }
        let kilos: [Double] = trend.map { $0.kg }
        let low: Double = kilos.min() ?? 0
        let span: Double = max((kilos.max() ?? 1) - low, 1)
        let start: Double = trend[0].date.timeIntervalSince1970
        let time: Double = max(trend[trend.count - 1].date.timeIntervalSince1970 - start, 1)
        return trend.map { CGPoint(x: ($0.date.timeIntervalSince1970 - start) / time, y: 1 - ($0.kg - low) / span) }
    }

    @ViewBuilder private func chart(_ points: [Z2ProgressTen.Point]) -> some View {
        let places: [CGPoint] = Self.place(points)
        if let first = points.first, let last = points.last, let from = places.first, let to = places.last {
            VStack(spacing: style.spacing.xs) {
                if typeSize.isAccessibilitySize {
                    // Größte Schrift: Beschriftung unter der Kurve statt auf ihr.
                    curve(places, from: from, to: to).frame(height: 140)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Self.day(first.date) + ": " + Units.massText(first.kg))
                        Text(Self.lastDay(last.date) + ": " + Units.massText(last.kg))
                    }
                    .font(.callout)
                    .foregroundColor(style.secondaryText.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    curve(places, from: from, to: to)
                        .frame(height: 74)
                        .overlay(alignment: .topLeading) { weight(first.kg).offset(y: from.y * 74 - 34) }
                        .overlay(alignment: .topTrailing) { weight(last.kg).offset(y: to.y * 74 - 36) }
                        .padding(.top, Self.labelRoom)
                    HStack {
                        Text(Self.day(first.date))
                        Spacer(minLength: style.spacing.s)
                        Text(Self.lastDay(last.date))
                    }
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .padding(.top, style.spacing.m)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("ns.range.a11y", T("gp355c.weight.title"), Units.massText(last.kg - first.kg, signed: true),
                                  Units.massText(last.kg)))
        }
    }

    /// „Heute“ nur, wenn heute gewogen wurde; sonst der Tag der letzten Wiegung.
    private static func lastDay(_ date: Date) -> String {
        Calendar.app.isDateInToday(date) ? T("gp355.today") : day(date)
    }

    private func weight(_ kg: Double) -> some View {
        Text(Units.massText(kg))
            .font(.subheadline.weight(.semibold))
            .foregroundColor(style.primaryText.color)
            .fixedSize()
    }

    private func curve(_ places: [CGPoint], from: CGPoint, to: CGPoint) -> some View {
        GeometryReader { geo in
            let size: CGSize = geo.size
            ZStack {
                Z2WeightCurve(points: places, isArea: true)
                    .fill(LinearGradient(colors: [style.kcalAccent.color.opacity(0.13), style.kcalAccent.color.opacity(0)],
                                         startPoint: .top, endPoint: .bottom))
                Z2WeightCurve(points: places)
                    .stroke(style.kcalAccent.color, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                Circle().fill(style.kcalAccent.color).frame(width: 8, height: 8)
                    .position(Z2WeightCurve.point(from, in: size))
                Circle().fill(style.kcalAccent.color).frame(width: 12, height: 12)
                    .padding(2)
                    .background(style.background.color, in: Circle())
                    .position(Z2WeightCurve.point(to, in: size))
            }
        }
    }
}

/// Der Verlauf als weiche Linie durch alle Punkte, auf Wunsch mit der Fläche darunter.
struct Z2WeightCurve: Shape {
    /// 0…1, y von oben.
    let points: [CGPoint]
    var isArea: Bool = false
    /// Punkte liegen schon in Bildpunkten (`Z2WeightPathChart`).
    var isPlaced: Bool = false

    /// Links und rechts bleibt Platz für die Endpunkte, sonst läuft die Kurve bis an den Seitenrand.
    static func point(_ point: CGPoint, in size: CGSize) -> CGPoint {
        CGPoint(x: 4 + point.x * max(size.width - 11, 0), y: point.y * size.height)
    }

    func path(in rect: CGRect) -> Path {
        let at: [CGPoint] = isPlaced ? points : points.map { Self.point($0, in: rect.size) }
        var path = Path()
        guard at.count >= 2, let first = at.first, let last = at.last else { return path }
        path.move(to: first)
        for index in 0..<(at.count - 1) {
            let before: CGPoint = at[max(index - 1, 0)]
            let start: CGPoint = at[index]
            let end: CGPoint = at[index + 1]
            let after: CGPoint = at[min(index + 2, at.count - 1)]
            path.addCurve(to: end,
                          control1: CGPoint(x: start.x + (end.x - before.x) / 6, y: start.y + (end.y - before.y) / 6),
                          control2: CGPoint(x: end.x - (after.x - start.x) / 6, y: end.y - (after.y - start.y) / 6))
        }
        if isArea {
            path.addLine(to: CGPoint(x: last.x, y: rect.maxY + 10))
            path.addLine(to: CGPoint(x: first.x, y: rect.maxY + 10))
            path.closeSubpath()
        }
        return path
    }
}

/// „Alle Zahlen“, „Gewicht“: eine Zeile, die an Ort und Stelle aufklappt.
struct Z2Fold<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @State private var isOpen = false
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Z2Motion.change { isOpen.toggle() }
            } label: {
                HStack(spacing: style.spacing.s) {
                    Text(title)
                        .font(.body)
                        .foregroundColor(style.primaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: style.spacing.s)
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(style.secondaryText.color)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            .accessibilityValue(T(isOpen ? "gp374.fold.open" : "gp374.fold.closed"))
            if isOpen { content().padding(.bottom, style.spacing.m) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
