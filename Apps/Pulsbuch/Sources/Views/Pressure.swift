import SwiftUI
import PhotoCore

// Das Zeichen der App: ein Strich vom oberen bis zum unteren Wert, an jedem Ende die Zahl. Er steht groß auf „Heute“, wächst beim
// Eintragen, reiht sich im Verlauf aneinander und steht im Bericht und im PDF. Seine Länge und Höhe sind immer echte Werte.

/// Die große Messung: Strich mit beiden Zahlen, links als zwei Marken das eigene Ziel. Eine neue Messung wächst einmal von unten
/// nach oben. Ohne Messung ein leerer, gestrichelter Platz.
struct MeasureColumn: View {
    struct Stroke: Equatable {
        var systolic: Int
        var diastolic: Int
    }

    let value: Stroke?
    var target: TargetRange?
    /// Wechselt dieser Wert, wächst der Strich neu.
    var trigger: Date?
    var height: CGFloat = 270
    var largest: CGFloat = 104

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown: CGFloat = 1

    /// Skala für Diagramme: mindestens 60 bis 180, bei höheren oder tieferen Werten weiter.
    static func scale(_ strokes: [Stroke]) -> ClosedRange<Int> {
        let top = strokes.map(\.systolic).max() ?? 180
        let bottom = strokes.map(\.diastolic).min() ?? 60
        let high = max(180, (top + 19) / 20 * 20)
        let low = min(60, bottom / 20 * 20)
        return low...high
    }

    // Maße der Ziffern in SF Pro Rounded, in Anteilen der Schriftgröße.
    private static let lineTop: CGFloat = 0.25
    private static let baseline: CGFloat = 0.95
    private static let digitHeight: CGFloat = 0.70
    private static let strokeWidth: CGFloat = 30

    private var shape: Stroke { value ?? Stroke(systolic: 132, diastolic: 84) }
    private var goal: TargetRange? { value == nil ? nil : target }
    private var strokeX: CGFloat { goal == nil ? 0 : 48 }

    var body: some View {
        GeometryReader { geo in
            let range = Insights.focus((systolic: shape.systolic, diastolic: shape.diastolic), target: goal)
            let top = y(shape.systolic, range)
            let bottom = y(shape.diastolic, range)
            let numbersX = strokeX + Self.strokeWidth + 16
            // Drei Ziffern und die Beschriftung daneben müssen auch auf schmalen iPhones passen.
            let size = min(largest, max((geo.size.width - numbersX - 74) / 1.9, 40))
            // Liegen die Werte nah beieinander, rücken die Zahlen auseinander, der Strich bleibt wahr.
            let room = max(2 * Self.digitHeight * size + 16 - (bottom - top), 0) / 2
            ZStack(alignment: .topLeading) {
                stroke(length: bottom - top).offset(x: strokeX, y: top)
                if let goal {
                    mark(goal.systolicBelow).offset(y: y(goal.systolicBelow, range) - 12)
                    mark(goal.diastolicBelow).offset(y: y(goal.diastolicBelow, range) - 12)
                }
                number(value.map { "\($0.systolic)" }, T("value.top"), size)
                    .offset(x: numbersX, y: top - room - Self.lineTop * size)
                number(value.map { "\($0.diastolic)" }, T("value.bottom"), size)
                    .offset(x: numbersX, y: bottom + room - Self.baseline * size)
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .onChange(of: trigger) { _, new in
            guard !reduceMotion, new != nil else { return }
            grown = 0
            withAnimation(.easeOut(duration: 0.6).delay(0.35)) { grown = 1 }
        }
    }

    private var spoken: String {
        guard let value else { return T("today.empty.title") }
        return "\(T("value.top")) \(value.systolic), \(T("value.bottom")) \(value.diastolic) mmHg"
    }

    private func y(_ number: Int, _ range: ClosedRange<Double>) -> CGFloat {
        let share = (Double(number) - range.lowerBound) / (range.upperBound - range.lowerBound)
        return height * CGFloat(1 - share)
    }

    @ViewBuilder
    private func stroke(length: CGFloat) -> some View {
        if value == nil {
            Capsule().strokeBorder(Praxis.dusk, style: StrokeStyle(lineWidth: 2, dash: [6, 5]))
                .frame(width: Self.strokeWidth, height: length)
        } else {
            Capsule().fill(Praxis.accent)
                .frame(width: Self.strokeWidth, height: max(length, Self.strokeWidth))
                .scaleEffect(x: 1, y: grown, anchor: .bottom)
        }
    }

    /// „135 –“: Zahl und Marke, die über den Strich reicht.
    private func mark(_ number: Int) -> some View {
        HStack(spacing: 4) {
            Text(verbatim: "\(number)").font(.system(size: 16, weight: .semibold, design: .rounded)).monospacedDigit()
                .frame(width: 32, alignment: .leading)
            Rectangle().frame(width: Self.strokeWidth + 20, height: 2)
        }
        .foregroundStyle(Praxis.ink)
        .frame(height: 24)
    }

    private func number(_ text: String?, _ label: String, _ size: CGFloat) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(text ?? "–")
                .font(.system(size: size, weight: .medium, design: .rounded)).monospacedDigit()
                .foregroundStyle(text == nil ? Praxis.faint : Praxis.ink)
            Text(label).font(Praxis.text(17, max: 24)).foregroundStyle(Praxis.mute)
        }
        .lineLimit(1)
        .fixedSize()
    }
}

/// Dieselbe Messung klein: Strich, daneben oben und unten die Zahl. Für Verlauf und Durchschnitt.
struct SpanFigure: View {
    let systolic: Int
    let diastolic: Int
    var size: CGFloat = 26
    var largest: CGFloat = 28
    /// Länge des Strichs je mmHg.
    var unit: CGFloat = 1.15
    var color: Color = Praxis.data
    var target: TargetRange?

    var body: some View {
        HStack(spacing: size / 4) {
            Capsule().fill(color)
                .frame(width: size / 3, height: max(CGFloat(systolic - diastolic) * unit, size / 3))
            VStack(alignment: .leading, spacing: 0) {
                number(systolic, isOver: target.map { systolic >= $0.systolicBelow } ?? false)
                number(diastolic, isOver: target.map { diastolic >= $0.diastolicBelow } ?? false)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(systolic)/\(diastolic)") + Text(verbatim: isAbove ? ", " + T("target.above") : ""))
    }

    private var isAbove: Bool {
        guard let target else { return false }
        return systolic >= target.systolicBelow || diastolic >= target.diastolicBelow
    }

    private func number(_ value: Int, isOver: Bool) -> some View {
        HStack(spacing: 4) {
            Text(verbatim: "\(value)")
                .font(Praxis.number(size, size > 34 ? .regular : .semibold, relativeTo: .title2, max: largest))
                .foregroundStyle(Praxis.ink)
            if isOver { Circle().fill(Praxis.accent).frame(width: 7, height: 7) }
        }
        .lineLimit(1)
        .fixedSize()
    }
}

/// Sieben Tage nebeneinander, jede Messung ein Strich: morgens dunkel, abends hell, die neueste farbig. Ein kleiner Ring steht, wo
/// noch eine der zwei Messungen fehlt. Mit Ziel laufen zwei gestrichelte Linien durch, die Zahl steht am rechten Rand.
struct WeekStrokes: View {
    let days: [WeekColumn]
    var height: CGFloat = 76
    var target: TargetRange?
    var marksNewest = true

    private struct Slot: Identifiable {
        let id: Int
        let reading: ReadingValue?
        let color: Color
    }

    private var newest: Date? { days.flatMap(\.readings).map(\.date).max() }

    private var range: ClosedRange<Double> {
        let all = days.flatMap(\.readings)
        let top = max(all.map(\.systolic).max() ?? 140, target?.systolicBelow ?? 0)
        let bottom = min(all.map(\.diastolic).min() ?? 80, target?.diastolicBelow ?? 999)
        return Double(bottom - 3)...Double(top + 3)
    }

    var body: some View {
        let range = self.range
        let newest = self.newest
        HStack(alignment: .top, spacing: 0) {
            ForEach(days) { day in
                VStack(spacing: 6) {
                    strokes(slots(day, newest: newest), range: range)
                    Text(day.day.weekdayLetter)
                        .font(Praxis.text(15, relativeTo: .footnote, max: 24))
                        .foregroundStyle(Praxis.mute)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.trailing, target == nil ? 0 : 38)
        .background(alignment: .top) { if let target { lines(target, range) } }
    }

    private func y(_ value: Int, _ range: ClosedRange<Double>) -> CGFloat {
        let share = (Double(value) - range.lowerBound) / (range.upperBound - range.lowerBound)
        return height * CGFloat(1 - share)
    }

    private func slots(_ day: WeekColumn, newest: Date?) -> [Slot] {
        var result: [(ReadingValue?, Color)] = []
        func add(_ parts: [Daypart], _ color: Color, wanted: Int) {
            let found = day.readings.filter { parts.contains($0.daypart) }
            for item in found { result.append((item, marksNewest && item.date == newest ? Praxis.accent : color)) }
            for _ in 0..<max(wanted - found.count, 0) { result.append((nil, Praxis.dusk)) }
        }
        add([.night], Praxis.faint, wanted: 0)
        add([.morning], Praxis.data, wanted: 2)
        add([.daytime], Praxis.faint, wanted: 0)
        add([.evening], Praxis.dusk, wanted: 2)
        return result.enumerated().map { Slot(id: $0.offset, reading: $0.element.0, color: $0.element.1) }
    }

    private func strokes(_ slots: [Slot], range: ClosedRange<Double>) -> some View {
        // Vier Messungen am Tag sind üblich. Bei mehr rücken die Striche zusammen, keiner fällt weg.
        let pitch = min(9, 42 / CGFloat(max(slots.count, 1)))
        let width = pitch * 0.67
        return HStack(alignment: .top, spacing: pitch * 0.33) {
            ForEach(slots) { slot in
                if let reading = slot.reading {
                    let top = y(reading.systolic, range)
                    Capsule().fill(slot.color)
                        .frame(width: width, height: max(y(reading.diastolic, range) - top, width))
                        .padding(.top, top)
                } else {
                    Circle().strokeBorder(slot.color, lineWidth: 1.2)
                        .frame(width: width, height: width)
                        .padding(.top, height - width - 4)
                }
            }
        }
        .frame(height: height, alignment: .top)
    }

    private func lines(_ target: TargetRange, _ range: ClosedRange<Double>) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach([target.systolicBelow, target.diastolicBelow], id: \.self) { goal in
                HStack(spacing: 6) {
                    DashedLine().stroke(Praxis.mute, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4])).frame(height: 2)
                    Text(verbatim: "\(goal)")
                        .font(.system(size: 15, weight: .semibold, design: .rounded)).monospacedDigit()
                        .foregroundStyle(Praxis.ink)
                        .frame(width: 32, alignment: .trailing)
                }
                .frame(height: 20)
                .offset(y: y(goal, range) - 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }
}

struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// Kleine Striche als Zeichen: in der Leiste und auf der Planseite.
struct StrokeGlyph: View {
    enum Kind { case today, history, report, pair, week }
    let kind: Kind
    var color: Color = Praxis.data

    var body: some View {
        Group {
            switch kind {
            case .today: line(6, 20)
            case .history: row([(15, 4), (15, 0), (14, 3), (14, 6)])
            case .report:
                HStack(alignment: .bottom, spacing: 3) { line(3, 10); line(3, 7) }
                    .frame(width: 20, height: 22)
                    .overlay { RoundedRectangle(cornerRadius: 4).strokeBorder(color, lineWidth: 2) }
            case .pair: HStack(spacing: 5) { line(6, 24); line(6, 24) }
            case .week: HStack(spacing: 3) { ForEach(0..<7, id: \.self) { _ in line(3, 18) } }
            }
        }
        .frame(height: 24)
        .accessibilityHidden(true)
    }

    private func line(_ width: CGFloat, _ height: CGFloat) -> some View {
        Capsule().fill(color).frame(width: width, height: height)
    }

    private func row(_ items: [(length: CGFloat, top: CGFloat)]) -> some View {
        HStack(alignment: .top, spacing: 3) {
            ForEach(items.indices, id: \.self) { index in
                line(4, items[index].length).padding(.top, items[index].top)
            }
        }
        .frame(height: 22, alignment: .top)
    }
}

/// Neunzig Tage, jeder Tag ein Strich: die letzten dreißig dunkel (gratis), die davor farbig (Premium).
struct LongView: View {
    /// Mittel je Tag, ältester zuerst; `nil` = nicht gemessen.
    let days: [Average?]
    static let free = 30
    static let total = 90

    var body: some View {
        Canvas { context, size in
            let known = days.compactMap { $0 }
            let top = Double((known.map(\.systolic).max() ?? 160) + 2)
            let bottom = Double((known.map(\.diastolic).min() ?? 70) - 2)
            let step = size.width / CGFloat(max(days.count, 1))
            for (index, item) in days.enumerated() {
                guard let item else { continue }
                let from = size.height * CGFloat((top - Double(item.systolic)) / (top - bottom))
                let to = size.height * CGFloat((top - Double(item.diastolic)) / (top - bottom))
                let rect = CGRect(x: CGFloat(index) * step, y: from, width: step * 0.62, height: max(to - from, 2))
                let color = index < days.count - Self.free ? Praxis.accent : Praxis.data
                context.fill(Path(roundedRect: rect, cornerRadius: rect.width / 2), with: .color(color))
            }
        }
        .accessibilityHidden(true)
    }

    /// Eigene Werte, sobald sie weiter zurückreichen als die Gratis-Ansicht. Sonst `nil`, dann zeigt die Seite ein Beispiel.
    static func own(_ readings: [ReadingValue], now: Date = .now, calendar: Calendar = .current) -> [Average?]? {
        let days = Insights.dailyAverages(readings, days: total, now: now, calendar: calendar)
        let older = days.prefix(total - free).compactMap { $0 }
        return older.count >= 7 ? days : nil
    }

    /// Erfundener Verlauf für alle, die noch keine eigenen langen Reihen haben. Immer als Beispiel gekennzeichnet.
    static let example: [Average?] = (0..<total).map { index in
        let slope = 143 - Double(index) * 0.12
        let wave = sin(Double(index) * 0.55) * 3 + sin(Double(index) * 1.9) * 2.5
        let upper = Int((slope + wave).rounded())
        let lower = Int((slope * 0.62 + sin(Double(index) * 0.8) * 2.5).rounded())
        return Average(systolic: upper, diastolic: lower, pulse: 0, count: 1)
    }
}

/// Bild der Begrüßung: eine Messung und die Woche, zu der sie gehört, mit erfundenen Beispielwerten.
struct WelcomeHero: View {
    private static func sample(now: Date = .now) -> [WeekColumn] {
        let upper = [136, 133, 131, 134, 138, 135, 130, 128, 133, 131, 127, 129, 137, 134, 132, 130, 131, 129, 126, 128, 137, 136, 129, 126, 135, 132]
        let lower = [86, 84, 82, 85, 87, 85, 81, 80, 84, 83, 79, 81, 88, 85, 84, 82, 82, 81, 79, 80, 87, 86, 83, 79, 86, 84]
        let calendar = Calendar.current
        let first = Insights.start(days: 7, now: now)
        let readings = upper.indices.compactMap { index -> ReadingValue? in
            guard let day = calendar.date(byAdding: .day, value: index / 4, to: first),
                  let date = calendar.date(bySettingHour: index % 4 < 2 ? 7 : 19, minute: 40 + index % 2, second: 0, of: day) else { return nil }
            return ReadingValue(date: date, systolic: upper[index], diastolic: lower[index], pulse: 0)
        }
        return Insights.weekColumns(readings, now: now)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(T("paywall.example")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            VStack(spacing: 14) {
                MeasureColumn(value: .init(systolic: 132, diastolic: 84), height: 220, largest: 92)
                WeekStrokes(days: Self.sample())
            }
            .accessibilityHidden(true)
            Text(T("q.welcome.foot")).font(Praxis.text(16)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Ein erreichter Schritt, ruhig oben eingeblendet: zwei Striche, ein Satz.
struct MomentNotice: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let badges: BadgeStore

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let moment = badges.justUnlocked {
                    HStack(spacing: 14) {
                        StrokeGlyph(kind: .pair, color: Praxis.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(moment.title).font(Praxis.text(18, .semibold, max: 30)).foregroundStyle(Praxis.ink)
                            Text(moment.detail).font(Praxis.text(16, max: 26)).foregroundStyle(Praxis.mute)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(16)
                    .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
                    .overlay { RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(Praxis.line, lineWidth: 1) }
                    .shadow(color: .black.opacity(0.10), radius: 14, y: 4)
                    .padding(.horizontal, 12)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
                    .accessibilityElement(children: .combine)
                    .onTapGesture { badges.justUnlocked = nil }
                    .task(id: moment.id) {
                        try? await Task.sleep(nanoseconds: 4_000_000_000)
                        guard !Task.isCancelled else { return }
                        badges.justUnlocked = nil
                    }
                }
            }
            .animation(.easeOut(duration: 0.35), value: badges.justUnlocked)
    }
}
