import SwiftUI
import PhotoCore

/// Einmal, wenn sieben Tage morgens und abends gemessen sind: die Woche als Kranz, je Tageszeit ein Strich, in der Mitte das Ergebnis.
struct WeekDoneView: View {
    let readings: [ReadingValue]
    /// Letzter Tag der vollen Woche.
    let lastDay: Date
    let onReport: () -> Void
    let onClose: () -> Void
    @Environment(People.self) private var people
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var progress: CGFloat = 0
    @State private var isComplete = false

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var target: TargetRange? { people.active.target }

    var body: some View {
        let columns = Insights.weekColumns(readings, now: lastDay)
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                if !isLarge { title }
                Spacer(minLength: 0)
                CloseButton(action: onClose).accessibilityIdentifier("week.close")
            }
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 6)
            .padding(.bottom, 8)
            FittingPage(sizes: [WeekRing.base, 340, 290]) { side in
                page(columns, side: side)
            } foot: {
                Button(T("week.report"), action: onReport)
                    .buttonStyle(ActionButtonStyle())
                    .accessibilityIdentifier("week.report")
                    .padding(.horizontal, Praxis.gutter)
                    .padding(.vertical, 12)
            }
        }
        .readableWidth()
        .background(Praxis.paper.ignoresSafeArea())
        .task { await grow() }
    }

    /// Die Striche wachsen im Uhrzeigersinn, dann erscheint das Ergebnis.
    @MainActor
    private func grow() async {
        if reduceMotion {
            progress = 1
        } else {
            withAnimation(.linear(duration: WeekRing.duration).delay(0.25)) { progress = 1 }
            try? await Task.sleep(nanoseconds: UInt64((WeekRing.duration + 0.25) * 1_000_000_000))
            guard !Task.isCancelled else { return }
        }
        withAnimation(.easeOut(duration: 0.35)) { isComplete = true }
        Haptics.success()
    }

    private var title: some View {
        Text(T("week.done.title")).font(Praxis.title(36)).kerning(-0.8).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func page(_ columns: [WeekColumn], side: CGFloat) -> some View {
        // Der Kranz zeigt morgens und abends; das Mittel in seiner Mitte ist das Mittel genau dieser Messungen.
        let shown = columns.flatMap(\.readings).filter { $0.daypart == .morning || $0.daypart == .evening }
        let mean = Insights.average(shown)
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge { title.padding(.bottom, 12) }
            Text(Self.sentence(columns).withoutWidow).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            WeekRing(days: columns, target: target, lastDay: lastDay, side: side, showsDays: !isLarge, progress: progress)
                .overlay { center(mean) }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, -Praxis.gutter)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(mean.map { MeasureColumn.spokenMean($0, target: target, meta: "") } ?? "–")
            Spacer(minLength: 4)
            result(mean, count: Insights.weekCount(columns))
            StrokeLegend(hasTarget: target != nil).padding(.top, 14)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 8)
    }

    @ViewBuilder
    private func center(_ mean: Average?) -> some View {
        if let mean {
            VStack(spacing: 11) {
                InkNumber(mean.shown(target).text, size: InkMetrics.fitting([mean.shown(target).text], size: 42, width: 112))
                Text(verbatim: "mmHg").font(.system(size: 15)).foregroundStyle(Praxis.mute)
            }
            .offset(y: 6)
            .opacity(isComplete ? 1 : 0)
        }
    }

    @ViewBuilder
    private func result(_ mean: Average?, count: Int) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            if let target, let mean { GoalSentence(isUnder: target.check(mean).isUnder) }
            let text = Text(T("week.mean") + " · " + T("count.readings.of", count, Insights.weekGoal))
                .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            if let target {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { text.lineLimit(1); Spacer(minLength: 0); GoalKey(target: target).lineLimit(1) }
                    VStack(alignment: .leading, spacing: 4) { text; GoalKey(target: target) }
                }
            } else {
                text
            }
        }
        .opacity(isComplete ? 1 : 0)
    }

    /// Nur, was stimmt: was ein Strich ist oder welche eine Messung fehlt. Fehlt mehr, bleibt es bei der Zählung unten.
    static func sentence(_ columns: [WeekColumn]) -> String {
        let gaps = Insights.missing(columns)
        guard gaps.count == 1, let gap = gaps.first else { return T("week.done.strokes") + " " + T("week.done.text") }
        let part = gap.part.title.lowercased(with: LanguageChoice.locale)
        return T("week.done.one", gap.day.weekdayLong, part) + " " + T("week.done.text")
    }
}

/// Sieben Tage im Kreis, im Uhrzeigersinn, je Tag links der Morgen und rechts der Abend. Innen der untere, außen der obere Wert, die zwei
/// gepunkteten Kreise sind das Ziel.
struct WeekRing: View, Animatable {
    let days: [WeekColumn]
    let target: TargetRange?
    let lastDay: Date
    let side: CGFloat
    var showsDays = true
    /// 0 bis 1: Die Striche wachsen einer nach dem anderen von innen nach außen.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    /// Seitenlänge, für die alle Maße gelten.
    static let base: CGFloat = 393
    private static let inner: CGFloat = 74
    private static let outer: CGFloat = 158
    private static let bar: CGFloat = 20
    static let places = 14
    private static let stagger = 0.09
    private static let single = 0.5
    /// Dauer des ganzen Wachsens.
    static let duration = single + stagger * Double(places - 1)

    static func growth(_ progress: CGFloat, place: Int) -> CGFloat {
        let time = Double(progress) * duration - stagger * Double(place)
        let share = min(max(time / single, 0), 1)
        return CGFloat(1 - (1 - share) * (1 - share))
    }

    private struct Slot {
        let index: Int
        let part: Daypart
        let day: Date
        let mean: Average?
        /// Drehung aus der Senkrechten in Grad.
        let angle: Double
    }

    private var slots: [Slot] {
        let count = Double(max(days.count, 1))
        return days.enumerated().flatMap { item -> [Slot] in
            let index = item.offset
            let day = item.element
            let middle = (Double(index) + 0.5) * 360 / count
            return [Slot(index: 2 * index, part: .morning, day: day.day, mean: Insights.average(day.readings, .morning), angle: middle - 11),
                    Slot(index: 2 * index + 1, part: .evening, day: day.day, mean: Insights.average(day.readings, .evening), angle: middle + 11)]
        }
    }

    /// Welcher Wert innen und welcher außen liegt.
    private func range(_ slots: [Slot]) -> (low: Double, high: Double) {
        let means = slots.compactMap(\.mean)
        var highs = means.map(\.exactSystolic)
        var lows = means.map(\.exactDiastolic)
        if let target {
            highs.append(Double(target.systolicBelow))
            lows.append(Double(target.diastolicBelow))
        }
        let high = highs.max() ?? 135
        return (min(lows.min() ?? 85, high - 1), high)
    }

    var body: some View {
        let slots = self.slots
        let range = self.range(slots)
        Canvas { context, _ in
            var field = context
            field.scaleBy(x: side / Self.base, y: side / Self.base)
            field.translateBy(x: Self.base / 2, y: Self.base / 2)
            func radius(_ value: Double) -> CGFloat {
                Self.inner + CGFloat((value - range.low) / (range.high - range.low)) * (Self.outer - Self.inner)
            }
            for goal in target.map({ [$0.systolicBelow, $0.diastolicBelow] }) ?? [] {
                drawGoal(radius(Double(goal)), in: field)
            }
            for slot in slots { drawSlot(slot, radius: radius, in: field) }
            if showsDays { drawDays(in: field) }
        }
        .frame(width: side, height: side)
    }

    private func drawGoal(_ radius: CGFloat, in context: GraphicsContext) {
        let circle = Path(ellipseIn: CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius))
        // Abstand so, dass die Punkte im Kreis aufgehen.
        let length = 2 * CGFloat.pi * radius
        let gap = length / max((length / 6).rounded(), 1)
        context.stroke(circle, with: .color(Praxis.goal), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, gap - 0.1]))
    }

    private func drawSlot(_ slot: Slot, radius: (Double) -> CGFloat, in context: GraphicsContext) {
        var turned = context
        turned.rotate(by: .degrees(slot.angle))
        guard let mean = slot.mean else {
            drawGap(isOpen: Insights.isOpen(slot.part, on: slot.day, now: lastDay), in: turned)
            return
        }
        let grown = Self.growth(progress, place: slot.index)
        guard grown > 0 else { return }
        let isOver = target.map { !$0.check(mean).isUnder } ?? false
        let start = radius(mean.exactDiastolic)
        let full = max(radius(mean.exactSystolic) - start, Self.bar)
        let length = max(full * grown, Self.bar)
        let rect = CGRect(x: -Self.bar / 2, y: -start - length, width: Self.bar, height: length)
        turned.fill(Path(roundedRect: rect, cornerRadius: Self.bar / 2), with: .color(slot.part.color(isOver: isOver)))
        if isOver, grown > 0.98 {
            let arrow = ArrowShape().path(in: CGRect(x: -5, y: -start - full - 17, width: 10, height: 10))
            turned.stroke(arrow, with: .color(Praxis.over), style: ArrowShape.style(12))
        }
    }

    private func drawGap(isOpen: Bool, in context: GraphicsContext) {
        let middle = (Self.inner + Self.outer) / 2
        if isOpen {
            let rect = CGRect(x: -Self.bar / 2 + 1, y: -Self.outer + 6, width: Self.bar - 2, height: Self.outer - Self.inner - 12)
            context.stroke(Path(roundedRect: rect, cornerRadius: rect.width / 2), with: .color(Praxis.dusk), style: Praxis.ghost)
        } else {
            var path = Path()
            path.move(to: CGPoint(x: -5, y: -middle))
            path.addLine(to: CGPoint(x: 5, y: -middle))
            context.stroke(path, with: .color(Praxis.dusk), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        }
    }

    private func drawDays(in context: GraphicsContext) {
        for (index, day) in days.enumerated() {
            let angle = (Double(index) + 0.5) * 2 * Double.pi / Double(max(days.count, 1))
            let x = CGFloat(sin(angle)) * 177
            let y = -CGFloat(cos(angle)) * 177
            // Der Rand des Bildschirms ist nah: Die Namen links und rechts bleiben ganz im Bild.
            let place = CGPoint(x: min(max(x, -168), 168), y: y)
            context.draw(Text(day.day.weekdayShort).font(.system(size: 15)).foregroundColor(Praxis.mute), at: place, anchor: .center)
        }
    }
}

/// Merkt je Person, wann die volle Messwoche zuletzt groß gezeigt wurde: frühestens nach sieben Tagen wieder.
enum WeekMilestone {
    static let key = "pulsbuch.weekDone"

    static func isDue(person: String, now: Date, defaults: UserDefaults = .standard) -> Bool {
        guard let last = marks(defaults)[name(person)] else { return true }
        return now.timeIntervalSince1970 - last >= 7 * 24 * 3600
    }

    static func mark(person: String, now: Date, defaults: UserDefaults = .standard) {
        var all = marks(defaults)
        all[name(person)] = now.timeIntervalSince1970
        defaults.set(all, forKey: key)
    }

    static func reset(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }

    private static func marks(_ defaults: UserDefaults) -> [String: Double] { defaults.dictionary(forKey: key) as? [String: Double] ?? [:] }
    /// Die Hauptperson hat die leere Kennung.
    private static func name(_ person: String) -> String { person.isEmpty ? "main" : person }
}
