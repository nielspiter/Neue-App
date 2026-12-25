import SwiftUI
import PhotoCore

/// Einmal, wenn sieben Tage morgens und abends gemessen sind: die Woche als geschlossener Kreis, in der Mitte ihr Mittel. Ein eigenes
/// Bild, damit „geschafft“ nicht aussieht wie „Heute“.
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
            FittingPage(sizes: [393, 344, 288]) { side in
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
        Text(T("week.done.title")).font(Praxis.title(38)).kerning(-0.8).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func page(_ columns: [WeekColumn], side: CGFloat) -> some View {
        // Gerechnet wird mit denselben Messungen, die im Kreis stehen: morgens und abends.
        let shown = columns.map { day in WeekColumn(day: day.day, readings: day.readings.filter { $0.daypart == .morning || $0.daypart == .evening }) }
        let mean = Insights.average(shown.flatMap(\.readings))
        // Der Kreis reicht bis an die Ränder, auch auf schmalen iPhones aber nicht darüber hinaus.
        let full = min(side, UIScreen.main.bounds.width)
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge { title.padding(.bottom, 12) }
            Spacer(minLength: 8)
            WeekRing(days: shown, target: target, now: lastDay, side: full, showsDays: !isLarge, progress: progress)
                .overlay { if !isLarge, let mean { center(mean, scale: full / WeekRing.base) } }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, -Praxis.gutter)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(mean.map { Spoken.mean($0, target: target) } ?? "–")
            Spacer(minLength: 12)
            if let mean { result(mean) }
            Text(Self.sentence(columns).withoutWidow).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 8)
    }

    /// Das Ergebnis in der Mitte des Kreises.
    private func center(_ mean: Average, scale: CGFloat) -> some View {
        let shown = mean.shown(target)
        return VStack(spacing: 10) {
            InkNumber(shown, size: InkMetrics.fitting([shown.text], size: 54 * scale, width: 146 * scale), check: target?.check(mean) ?? TargetCheck())
            Text(verbatim: "mmHg").font(.system(size: 15)).foregroundStyle(Praxis.mute)
        }
        .offset(y: 6)
        .opacity(isComplete ? 1 : 0)
        .accessibilityHidden(true)
    }

    /// Größte Schrift: Das Mittel steht hier groß, im Kreis wäre es zu klein.
    private func result(_ mean: Average) -> some View {
        let check = target?.check(mean) ?? TargetCheck()
        let text = mean.shown(target).text
        return VStack(alignment: .leading, spacing: 4) {
            if isLarge {
                GeometryReader { geo in
                    InkNumber(mean.shown(target), size: InkMetrics.fitting([text], size: 128, width: geo.size.width), check: check)
                }
                .frame(height: InkMetrics("0", size: 128).height)
                .padding(.bottom, 12)
                .accessibilityHidden(true)
            }
            if target != nil { GoalSentence(isUnder: check.isUnder, base: isLarge ? 22 : 28) }
            Text(TN("week.mean", mean.count)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .opacity(isComplete ? 1 : 0)
    }

    /// Nur, was stimmt: die Woche ist voll, oder welche eine Messung fehlt. Fehlt mehr, nennt die Zeile unter dem Mittel die Anzahl.
    static func sentence(_ columns: [WeekColumn]) -> String {
        let gaps = Insights.missing(columns)
        guard let gap = gaps.first else { return T("week.done.full") + " " + T("week.done.text") }
        guard gaps.count == 1 else { return T("week.done.text") }
        let part = gap.part.title.lowercased(with: LanguageChoice.locale)
        return T("week.done.one", gap.day.weekdayLong, part) + " " + T("week.done.text")
    }
}

/// Sieben Tage im Kreis, im Uhrzeigersinn, je Tag erst der Morgen, dann der Abend. Außen liegt der obere, innen der untere Wert, die zwei
/// gepunkteten Kreise sind das Ziel. Fehlt eine Messung, hat der Kreis dort eine Lücke.
struct WeekRing: View, Animatable {
    let days: [WeekColumn]
    let target: TargetRange?
    /// Was danach kommt, ist noch offen.
    let now: Date
    let side: CGFloat
    /// Ohne Namen der Tage ist der Kreis klein, wie auf „Heute“: Striche, Umrisse und Punkte sind im Verhältnis kräftiger.
    var showsDays = true
    /// 0 bis 1: Die Striche wachsen einer nach dem anderen von innen nach außen.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    /// Seitenlänge, für die alle Maße gelten.
    static let base: CGFloat = 388
    private static let inner: CGFloat = 88
    private static let names: CGFloat = 181
    private var outer: CGFloat { showsDays ? 162 : 184 }
    private var bar: CGFloat { showsDays ? 21 : 23 }
    static let places = 14
    private static let stagger = 0.09
    private static let single = 0.5
    /// Dauer des ganzen Wachsens.
    static let duration = single + stagger * Double(places - 1)

    static func growth(_ progress: CGFloat, place: Int) -> CGFloat {
        guard progress < 1 else { return 1 }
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
        return days.enumerated().flatMap { index, day -> [Slot] in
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
                Self.inner + CGFloat((value - range.low) / (range.high - range.low)) * (outer - Self.inner)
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
        let gap = length / max((length / (showsDays ? 6 : 12)).rounded(), 1)
        context.stroke(circle, with: .color(Praxis.goal), style: StrokeStyle(lineWidth: showsDays ? 2 : 4, lineCap: .round, dash: [0.1, gap - 0.1]))
    }

    private func drawSlot(_ slot: Slot, radius: (Double) -> CGFloat, in context: GraphicsContext) {
        var turned = context
        turned.rotate(by: .degrees(slot.angle))
        guard let mean = slot.mean else {
            return drawGap(isOpen: Insights.isOpen(slot.part, on: slot.day, now: now), in: turned)
        }
        let grown = Self.growth(progress, place: slot.index)
        guard grown > 0 else { return }
        let span = BarSpan(mean, width: bar, target: target) { -radius($0) }
        guard grown < 1 else { return turned.fillStroke(span, x: -bar / 2, part: slot.part) }
        let length = max(span.height * grown, bar)
        let rect = CGRect(x: -bar / 2, y: span.top + span.height - length, width: bar, height: length)
        turned.fill(Path(roundedRect: rect, cornerRadius: bar / 2), with: .color(slot.part.color))
    }

    private func drawGap(isOpen: Bool, in context: GraphicsContext) {
        let middle = (Self.inner + outer) / 2
        if isOpen {
            let size = showsDays ? CGSize(width: 11, height: GhostBar.open) : CGSize(width: 16, height: 2 * GhostBar.open)
            let rect = CGRect(x: -size.width / 2, y: -middle - size.height / 2, width: size.width, height: size.height)
            context.stroke(Path(roundedRect: rect, cornerRadius: size.width / 2), with: .color(Praxis.dusk),
                           style: StrokeStyle(lineWidth: showsDays ? 1.5 : 3))
        } else {
            let half: CGFloat = showsDays ? 5 : 8
            var path = Path()
            path.move(to: CGPoint(x: -half, y: -middle))
            path.addLine(to: CGPoint(x: half, y: -middle))
            context.stroke(path, with: .color(Praxis.rest), style: StrokeStyle(lineWidth: showsDays ? 2.4 : 4, lineCap: .round))
        }
    }

    private func drawDays(in context: GraphicsContext) {
        // Wird der Kreis kleiner, bleiben die Namen lesbar.
        let size = 15 * Self.base / max(side, 1)
        for (index, day) in days.enumerated() {
            let angle = (Double(index) + 0.5) * 2 * Double.pi / Double(max(days.count, 1))
            let x = CGFloat(sin(angle)) * Self.names
            let y = -CGFloat(cos(angle)) * Self.names
            let word = context.resolve(Text(day.day.weekdayShort).font(.system(size: size)).foregroundColor(Praxis.mute))
            // Der Rand des Bilds ist nah: Die Namen bleiben ganz darin.
            let own = word.measure(in: CGSize(width: 200, height: 100))
            let edge = CGPoint(x: Self.base / 2 - own.width / 2, y: Self.base / 2 - own.height / 2)
            context.draw(word, at: CGPoint(x: min(max(x, -edge.x), edge.x), y: min(max(y, -edge.y), edge.y)), anchor: .center)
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
