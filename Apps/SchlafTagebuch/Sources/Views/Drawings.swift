import SwiftUI
import PhotoCore

// Hauptzeichen ist die Sonne: Morgens steigt sie mit dem Ton, danach zeigt ihre Höhe das Gefühl. Striche = nur die Planung des
// Wecktons, also wie er lauter wird.

/// Sonne über dem Horizont: ein Kreis, unten waagrecht abgeschnitten. `visible` = sichtbarer Anteil der Höhe, 0…1.
struct SunShape: Shape {
    var visible: Double

    var animatableData: Double {
        get { visible }
        set { visible = newValue }
    }

    /// Sichtbarer Anteil je Gefühl (0 = keine Angabe).
    static let steps: [Double] = [0, 0.17, 0.36, 0.55, 0.78, 1]

    /// Auch Zwischenwerte (Mittel mehrerer Nächte).
    static func visible(_ feeling: Double) -> Double {
        let value = min(5, max(0, feeling))
        let low = Int(value.rounded(.down))
        guard low < 5 else { return 1 }
        return steps[low] + (steps[low + 1] - steps[low]) * (value - Double(low))
    }

    /// Kreis am unteren Rand der Fläche, Radius = halbe Breite.
    func path(in rect: CGRect) -> Path {
        let share = CGFloat(min(1, max(0, visible)))
        let radius = rect.width / 2
        guard share > 0.005, radius > 0 else { return Path() }
        // Abstand vom Horizont bis zur Mitte; negativ = Mitte liegt darunter.
        let lift = 2 * radius * share - radius
        let center = CGPoint(x: rect.midX, y: rect.maxY - lift)
        if share > 0.995 {
            return Path(ellipseIn: CGRect(x: rect.minX, y: center.y - radius, width: radius * 2, height: radius * 2))
        }
        let edge = Double(asin(lift / radius))
        var path = Path()
        // Vom linken Schnittpunkt über den Scheitel zum rechten.
        path.addRelativeArc(center: center, radius: radius, startAngle: .radians(Double.pi - edge),
                            delta: .radians(Double.pi + 2 * edge))
        path.closeSubpath()
        return path
    }
}

/// Gefühl am Morgen als Sonne: je höher, desto besser. Ohne Angabe bleibt nur der Horizont.
struct SunMark: View {
    let feeling: Double
    var radius: CGFloat = 11
    var color: Color = Palette.accent
    /// `nil` = der Horizont wird außerhalb gezeichnet.
    var horizon: Color? = Palette.horizon
    var width: CGFloat?

    init(_ feeling: Int, radius: CGFloat = 11, color: Color = Palette.accent, horizon: Color? = Palette.horizon, width: CGFloat? = nil) {
        self.init(average: Double(feeling), radius: radius, color: color, horizon: horizon, width: width)
    }

    init(average: Double, radius: CGFloat = 11, color: Color = Palette.accent, horizon: Color? = Palette.horizon, width: CGFloat? = nil) {
        feeling = average
        self.radius = radius
        self.color = color
        self.horizon = horizon
        self.width = width
    }

    private var gap: CGFloat { max(1.5, radius * 0.12) }

    var body: some View {
        VStack(spacing: 0) {
            SunShape(visible: SunShape.visible(feeling)).fill(color)
                .frame(width: radius * 2, height: radius * 2)
                .padding(.bottom, gap)
            if let horizon { Capsule().fill(horizon).frame(width: width ?? radius * 2.8, height: 1.5) }
        }
        .frame(width: width ?? radius * 2.8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Feeling.title(Int(feeling.rounded())))
    }
}

/// Eine Nacht waagrecht: Punkt = ins Bett, Linie = Zeit im Bett, am Ende die Sonne des Morgens.
struct NightLine: View {
    let start: Double
    let end: Double
    let feeling: Int
    /// Gemeinsame Zeitachse aller Zeilen, Stunden ab 18:00.
    let axis: ClosedRange<Double>
    var radius: CGFloat = 10
    /// Gerade gespeichert: Die Linie wächst, dann geht die Sonne auf.
    var grows = false
    /// Blasses Beispiel auf leeren Seiten.
    var isExample = false
    @State private var grown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 22 bis 9 Uhr, bei Schichtarbeit so weit wie nötig.
    static func axis(_ spans: [BedSpan]) -> ClosedRange<Double> {
        let low = min(4, (spans.map(\.start).min() ?? 4).rounded(.down))
        let high = max(15, (spans.map(\.end).max() ?? 15).rounded(.up))
        return low...high
    }

    private var isDrawn: Bool { !grows || grown }

    var body: some View {
        GeometryReader { proxy in
            let base = proxy.size.height - 5
            let room = max(1, proxy.size.width - 10 - radius * 2)
            let hours = axis.upperBound - axis.lowerBound
            let from = 5 + room * CGFloat((start - axis.lowerBound) / hours)
            let to = max(from + 4, 5 + room * CGFloat((end - axis.lowerBound) / hours))
            let length = isDrawn ? to + radius + 5 - from : 1
            let ink = isExample ? Palette.quiet : Palette.ink
            Capsule().fill(ink)
                .frame(width: length, height: 2.5)
                .offset(x: from, y: base - 1.25)
            Circle().fill(ink)
                .frame(width: 9, height: 9)
                .offset(x: from - 4.5, y: base - 4.5)
            SunShape(visible: isDrawn ? SunShape.visible(Double(feeling)) : 0).fill(isExample ? Palette.quiet : Palette.accent)
                .frame(width: radius * 2, height: radius * 2)
                .offset(x: to - radius, y: base - 3 - radius * 2)
        }
        .frame(height: radius * 2 + 10)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
        .onAppear {
            guard grows, !grown else { return }
            if reduceMotion { grown = true } else { withAnimation(.easeOut(duration: 0.5).delay(0.25)) { grown = true } }
        }
    }
}

/// Nächte senkrecht nebeneinander: unten ins Bett, oben die Sonne des Morgens. Drei Hilfslinien: 0, 6 und 8 Uhr.
struct NightColumns: View {
    let spans: [BedSpan]
    /// Vor Mitternacht dunkel, danach heller mit hohlem Punkt. Sonst alle gleich.
    var twoTone = false
    /// Ältere Nächte nur als Umriss-Grau (Vorschau von Tintono Plus).
    var paleBefore: Date?
    /// Blasses Beispiel auf leeren Seiten.
    var isExample = false

    static let axisWidth: CGFloat = 54
    private let plot: CGFloat = 226
    private let head: CGFloat = 36
    private let minStep: CGFloat = 43

    /// 22:10 bis 9:05, bei anderen Zeiten so weit wie nötig.
    static func axis(_ spans: [BedSpan]) -> ClosedRange<Double> {
        let low = min(4.17, (spans.map(\.start).min() ?? 4.17) - 0.2)
        let high = max(15.08, (spans.map(\.end).max() ?? 15.08) + 0.1)
        return low...high
    }

    var body: some View {
        let axis = Self.axis(spans)
        let content = HStack(spacing: 0) {
            ForEach(spans) { span in column(span, axis: axis) }
        }
        ZStack(alignment: .topLeading) {
            grid(axis)
            Group {
                if spans.count > 7 {
                    ScrollView(.horizontal, showsIndicators: false) { content }
                        .defaultScrollAnchor(.trailing)
                } else {
                    content.frame(maxWidth: .infinity)
                }
            }
            .padding(.leading, Self.axisWidth)
        }
        .frame(height: head + plot + 34)
        .environment(\.layoutDirection, .leftToRight)
    }

    private func y(_ hour: Double, _ axis: ClosedRange<Double>) -> CGFloat {
        head + plot * CGFloat(1 - (hour - axis.lowerBound) / (axis.upperBound - axis.lowerBound))
    }

    private func grid(_ axis: ClosedRange<Double>) -> some View {
        GeometryReader { proxy in
            ForEach([6.0, 12.0, 14.0], id: \.self) { hour in
                let level = y(hour, axis)
                let isMidnight = hour == 6
                let dash: [CGFloat] = isMidnight ? [0.5, 5] : []
                Path { path in
                    path.move(to: CGPoint(x: Self.axisWidth, y: level))
                    path.addLine(to: CGPoint(x: proxy.size.width, y: level))
                }
                .stroke(isMidnight ? Palette.horizon : Palette.line,
                        style: StrokeStyle(lineWidth: isMidnight ? 1.5 : 1, lineCap: .round, dash: dash))
                Text(SleepMath.clockLabel(minutesOfDay: (Int(hour) + 18) * 60))
                    .font(Typo.scaled(14, weight: .regular, limit: 16)).foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(width: Self.axisWidth - 6, alignment: .leading)
                    .position(x: (Self.axisWidth - 6) / 2, y: level)
            }
        }
        .accessibilityHidden(true)
    }

    private func column(_ span: BedSpan, axis: ClosedRange<Double>) -> some View {
        let late = twoTone && !span.isEarly
        let pale = late || (paleBefore.map { span.id < $0 } ?? false)
        let color = isExample ? Palette.quiet : (pale ? Palette.horizon : Palette.ink)
        let top = y(span.end, axis)
        let bottom = max(top + 8, y(span.start, axis))
        return ZStack(alignment: .top) {
            Color.clear
            Rectangle().fill(color).frame(width: 2, height: bottom - top).offset(y: top)
            SunMark(average: span.feeling, radius: 16, color: isExample ? Palette.quiet : Palette.accent, horizon: color, width: 36).offset(y: top - 34.7)
            ZStack {
                if late {
                    Circle().fill(Palette.ground)
                    Circle().strokeBorder(color, lineWidth: 2.2)
                } else {
                    Circle().fill(color)
                }
            }
            .frame(width: 10, height: 10)
            .offset(y: bottom - 5)
            Text(span.label)
                .font(Typo.scaled(14, weight: span.isLast ? .semibold : .regular, limit: 17))
                .foregroundStyle(span.isLast ? Palette.ink : Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.6)
                .offset(y: head + plot + 14)
        }
        .frame(minWidth: spans.count > 7 ? minStep : 0, maxWidth: spans.count > 7 ? minStep : .infinity)
        .frame(height: head + plot + 34)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(span.label)
        .accessibilityValue(span.spoken)
    }
}

/// 30 Tage als kleine Nachtlinien. Die letzten sieben sind dunkel, weil sie gratis sind; mit Plus sind es alle.
struct MonthOfNights: View {
    let facts: [NightFacts]
    var showsFree = true
    var now: Date = .now
    var height: CGFloat = 126

    static let days = 30
    /// Platz links für die Uhrzeiten.
    private static let axisWidth: CGFloat = 44

    private struct Slot {
        let feeling: Int
        let start: Double
        let end: Double
    }

    /// Je Tag die Nacht, die an diesem Morgen endete (`nil` = kein Eintrag). Der letzte Platz ist heute.
    private var slots: [Slot?] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: now)
        var result = [Slot?](repeating: nil, count: Self.days)
        for night in facts.sorted(by: { $0.bedtime < $1.bedtime }) {
            guard let wake = night.wakeTime else { continue }
            let back = calendar.dateComponents([.day], from: calendar.startOfDay(for: wake), to: today).day ?? -1
            guard (0..<Self.days).contains(back) else { continue }
            let evening = BedSpan.evening(for: night.bedtime, calendar: calendar)
            result[Self.days - 1 - back] = Slot(feeling: night.feeling, start: night.bedtime.timeIntervalSince(evening) / 3600,
                                                end: wake.timeIntervalSince(evening) / 3600)
        }
        return result
    }

    var body: some View {
        let places: [Slot?] = slots
        let low: Double = min(4.17, places.compactMap { $0?.start }.min() ?? 4.17)
        let high: Double = max(14.83, places.compactMap { $0?.end }.max() ?? 14.83)
        GeometryReader { proxy in
            let lead = Self.axisWidth
            let step = (proxy.size.width - lead) / CGFloat(Self.days)
            let sun = min(10, step * 0.94)
            // Mitternacht und 6 Uhr, beschriftet wie in der Wochenansicht.
            ForEach([6.0, 12.0], id: \.self) { hour in
                let level = 12 + height * CGFloat(1 - (hour - low) / (high - low))
                Rectangle().fill(Palette.line).frame(width: proxy.size.width - lead, height: 1)
                    .position(x: (lead + proxy.size.width) / 2, y: level)
                Text(SleepMath.clockLabel(minutesOfDay: (Int(hour) + 18) * 60))
                    .font(Typo.scaled(13, weight: .regular, limit: 15)).foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .frame(width: lead - 6, alignment: .leading)
                    .position(x: (lead - 6) / 2, y: level)
            }
            ForEach(0..<Self.days, id: \.self) { index in
                if let slot = places[index] {
                    let free = !showsFree || index >= Self.days - 7
                    let color = free ? Palette.ink : Palette.horizon
                    let top = 12 + height * CGFloat(1 - (slot.end - low) / (high - low))
                    let bottom = 12 + height * CGFloat(1 - (slot.start - low) / (high - low))
                    let x = lead + step * (CGFloat(index) + 0.5)
                    Capsule().fill(color).frame(width: 2, height: max(4, bottom - top)).position(x: x, y: (top + bottom) / 2)
                    Capsule().fill(color).frame(width: sun, height: 1.8).position(x: x, y: top)
                    SunShape(visible: SunShape.visible(Double(slot.feeling))).fill(Palette.accent)
                        .frame(width: sun, height: sun).position(x: x, y: top - 1.8 - sun / 2)
                }
            }
            if showsFree {
                let edge = lead + step * CGFloat(Self.days - 7)
                Capsule().fill(Palette.horizon).frame(width: edge - 5 - lead, height: 1.5)
                    .position(x: (lead + edge - 5) / 2, y: height + 26)
                Capsule().fill(Palette.ink).frame(width: proxy.size.width - edge, height: 1.5)
                    .position(x: (edge + proxy.size.width) / 2, y: height + 26)
            }
        }
        .frame(height: height + (showsFree ? 28 : 14))
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Noch keine Nacht: drei blasse Zeilen zeigen, wie das Tagebuch aussehen wird, und heißen auch Beispiel.
struct ExampleNights: View {
    private struct Line: Identifiable {
        let span: BedSpan
        let feeling: Int
        var id: Date { span.id }
    }

    private var lines: [Line] {
        let nights = PlusPreview.example(days: 3, step: 1).sorted { $0.bedtime < $1.bedtime }
        return zip(BedSpan.nights(nights, short: true), nights).map { Line(span: $0, feeling: $1.feeling) }.reversed()
    }

    var body: some View {
        let lines = self.lines
        let axis = NightLine.axis(lines.map(\.span))
        VStack(alignment: .leading, spacing: 0) {
            ForEach(lines) { line in
                HStack(spacing: 14) {
                    Text(line.span.label).frame(width: 40, alignment: .leading)
                    NightLine(start: line.span.start, end: line.span.end, feeling: line.feeling, axis: axis, isExample: true)
                    Text(SleepMath.durationText(line.span.length)).monospacedDigit().fixedSize()
                }
                .font(Typo.scaled(15, weight: .regular, limit: 20))
                .lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(Palette.horizon)
                .frame(minHeight: 66)
                .overlay(alignment: .top) { Hairline() }
                .accessibilityHidden(true)
            }
            Hairline()
            Text(T("preview.example")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
    }
}

/// Der Schlafplan als Nachtlinie: hohler Punkt = Erinnerung, voller Punkt = ins Bett, am Ende die geplante Weckrampe.
struct PlanLine: View {
    /// Abstand des Punkts „ins Bett“ vom linken Rand; der Text darunter steht mittig unter ihm.
    static let bedX: CGFloat = 140
    var reminder = true

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let base: CGFloat = 64
            if reminder {
                Path { path in
                    path.move(to: CGPoint(x: 14, y: base))
                    path.addLine(to: CGPoint(x: Self.bedX - 8, y: base))
                }
                .stroke(Palette.horizon, style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.5, 5]))
                Circle().strokeBorder(Palette.horizon, lineWidth: 2.2).frame(width: 12, height: 12).position(x: 6, y: base)
            } else {
                // Aus: Der Platz bleibt sichtbar, aber ohne Verbindung zur Nacht.
                Circle().strokeBorder(Palette.quiet, lineWidth: 2.2).frame(width: 12, height: 12).position(x: 6, y: base)
            }
            Capsule().fill(Palette.ink).frame(width: max(1, width - Self.bedX), height: 2.5)
                .position(x: (width + Self.bedX) / 2, y: base)
            Circle().fill(Palette.ink).frame(width: 12, height: 12).position(x: Self.bedX, y: base)
            ForEach(0..<6, id: \.self) { index in
                let tall = 8 + CGFloat(index) * 8.4
                Capsule().strokeBorder(Palette.accent, lineWidth: 1.6)
                    .frame(width: 6, height: tall)
                    .position(x: width - 3 - CGFloat(5 - index) * 11, y: base - 5 - tall / 2)
            }
        }
        .frame(height: 72)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Drei Beschriftungen unter der Planlinie: links bündig, die mittlere unter ihrem Punkt, rechts bündig.
struct PlanLabels: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 353
        let height = subviews.map { $0.sizeThatFits(column(width)).height }.max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 3 else { return }
        let offer = column(bounds.width)
        let sizes = subviews.map { $0.sizeThatFits(offer) }
        let lastX = bounds.width - sizes[2].width
        let middle = min(max(PlanLine.bedX - sizes[1].width / 2, sizes[0].width + 10), lastX - 10 - sizes[1].width)
        for (index, x) in [CGFloat(0), middle, lastX].enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + x, y: bounds.minY), anchor: .topLeading,
                                  proposal: ProposedViewSize(sizes[index]))
        }
    }

    private func column(_ width: CGFloat) -> ProposedViewSize { ProposedViewSize(width: max(40, (width - 20) / 3), height: nil) }
}

/// Zeiten des Schlafplans, je antippbar. Bei sehr großer Schrift als Liste.
struct PlanOverview: View {
    let bedtime: Int
    let wake: Int
    /// `nil` = Erinnerung ist aus.
    let reminder: Int?
    var onReminder: (() -> Void)?
    var onBed: (() -> Void)?
    var onWake: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private func clock(_ minutes: Int) -> String { SleepMath.clockLabel(minutesOfDay: minutes) }
    private var reminderText: String { reminder.map { clock($0) } ?? T("window.off.short") }

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 0) {
                row(T("plan.short.reminder"), reminderText, onReminder)
                row(T("plan.short.bed"), clock(bedtime), onBed)
                row(T("settings.alarm.title"), clock(wake), onWake)
            }
        } else {
            VStack(spacing: 8) {
                PlanLine(reminder: reminder != nil)
                PlanLabels {
                    entry(reminderText, T("plan.short.reminder"), .leading, onReminder)
                    entry(clock(bedtime), T("plan.short.bed"), .center, onBed)
                    entry(clock(wake), T("settings.alarm.title"), .trailing, onWake)
                }
            }
        }
    }

    @ViewBuilder private func row(_ title: String, _ value: String, _ action: (() -> Void)?) -> some View {
        if let action {
            Button(action: action) { ListRow(title, value) }.buttonStyle(.plain)
        } else {
            ListRow(title, value, arrow: false)
        }
    }

    @ViewBuilder private func entry(_ value: String, _ title: String, _ side: HorizontalAlignment, _ action: (() -> Void)?) -> some View {
        let label = VStack(alignment: side, spacing: 0) {
            Text(value).font(Typo.scaled(26, weight: .regular, limit: 30)).monospacedDigit().foregroundStyle(Palette.ink)
            Text(title).font(Typo.scaled(15, weight: .regular, limit: 22)).foregroundStyle(Palette.muted)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .contentShape(Rectangle())
        if let action {
            Button(action: action) { label }.buttonStyle(.plain).accessibilityElement(children: .combine)
        } else {
            label.accessibilityElement(children: .combine)
        }
    }
}

/// Vergleich einer Abend-Notiz: zwei Sonnen, mit und ohne.
struct CompareSuns: View {
    let item: SleepMath.NoteComparison
    /// Vorschau ohne Zahlen (gesperrt).
    var locked = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 28) {
            side(T("trend.compare.on"), item.withNote)
            side(T("trend.compare.off"), item.withoutNote)
        }
    }

    private func side(_ title: String, _ value: Double) -> some View {
        VStack(spacing: 8) {
            SunMark(average: value, radius: 22, color: locked ? Palette.quiet : Palette.accent, width: 80)
            HStack(spacing: 6) {
                Text(title).foregroundStyle(Palette.muted)
                if !locked { Text(value.oneDecimal).fontWeight(.semibold).monospacedDigit().foregroundStyle(Palette.ink) }
            }
            .font(Typo.text(15))
        }
    }
}

/// Ausschnitt des Protokolls: die jüngsten zwei Nächte mit vier der neun Spalten.
struct ProtocolExcerpt: View {
    let facts: [NightFacts]
    static let nights = 2
    static let columns = 4

    /// Kopfzeile und die jüngsten Nächte zuerst, wörtlich wie im PDF.
    static func table(_ facts: [NightFacts]) -> [[String]] {
        let head = [T("pdf.col.day"), T("pdf.col.bed"), T("pdf.col.wake"), T("pdf.col.inbed")]
        return [head] + SleepProtocol.rows(facts).suffix(nights).reversed().map { Array($0.prefix(columns)) }
    }

    var body: some View {
        let table = Self.table(facts)
        VStack(spacing: 0) {
            ForEach(table.indices, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(table[row].indices, id: \.self) { column in
                        Text(table[row][column])
                            .frame(maxWidth: .infinity, alignment: column == 0 ? .leading : .trailing)
                    }
                }
                .foregroundStyle(row == 0 ? Palette.muted : Palette.ink)
                .frame(minHeight: 24)
                .overlay(alignment: .top) { if row > 0 { Hairline() } }
            }
        }
        .font(Typo.scaled(13, weight: .regular, limit: 16)).monospacedDigit()
        .lineLimit(1).minimumScaleFactor(0.7)
        .accessibilityHidden(true)
    }
}
