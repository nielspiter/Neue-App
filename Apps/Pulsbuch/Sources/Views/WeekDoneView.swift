import SwiftUI
import PhotoCore

/// Einmal, wenn sieben Tage morgens und abends gemessen sind: die Woche als geschlossener Kreis, in der Mitte ihr Mittel.
/// Darunter in einem Satz je Tageszeit, wie die eigene Woche war; diese zwei Sätze sind zugleich die Legende.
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
            FittingPage(sizes: [353, 310, 270]) { side in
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
        // Der Kreis bleibt mit den Namen der Tage im Seitenrand, auch auf schmalen iPhones.
        let full = min(side, UIScreen.main.bounds.width - 2 * Praxis.gutter)
        return VStack(alignment: .leading, spacing: 0) {
            // Größte Schrift: Das Ergebnis steht im ersten Bild, der Kreis darunter.
            if isLarge { title.padding(.bottom, 20) }
            if let mean, isLarge { result(mean) }
            Spacer(minLength: 8)
            WeekRing(days: shown, target: target, now: lastDay, side: full, showsDays: !isLarge, progress: progress)
                .overlay { if !isLarge, let mean { center(mean, scale: full / WeekRing.base) } }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(mean.map { Spoken.mean($0, target: target) } ?? "–")
            Spacer(minLength: 12)
            own(shown.flatMap(\.readings)).opacity(isComplete ? 1 : 0)
            Text(((mean.map { TN("week.mean", $0.count) + ". " } ?? "") + Self.sentence(columns)).withoutWidow)
                .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 8)
    }

    /// Das Ergebnis in der Mitte des Kreises: das Mittel und sein Urteil. Ohne Ziel steht nur die Einheit da.
    private func center(_ mean: Average, scale: CGFloat) -> some View {
        let shown = mean.shown(target)
        let check = target?.check(mean) ?? TargetCheck()
        return VStack(spacing: 11 * scale) {
            InkNumber(shown, size: InkMetrics.fitting([shown.text], size: 51 * scale, width: 122 * scale), check: check)
            if target != nil {
                HStack(spacing: 6) {
                    StatusMark(isUnder: check.isUnder, size: 16)
                    Text(check.isUnder ? T("today.under") : T("today.notunder")).font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Praxis.ink)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: 124 * scale)
            } else {
                Text(verbatim: "mmHg").font(.system(size: 15)).foregroundStyle(Praxis.mute)
            }
        }
        .opacity(isComplete ? 1 : 0)
        .accessibilityHidden(true)
    }

    /// Größte Schrift: Das Mittel steht hier groß, im Kreis wäre es zu klein.
    private func result(_ mean: Average) -> some View {
        let check = target?.check(mean) ?? TargetCheck()
        let text = mean.shown(target).text
        return VStack(alignment: .leading, spacing: 16) {
            GeometryReader { geo in
                InkNumber(mean.shown(target), size: InkMetrics.fitting([text], size: 128, width: geo.size.width), check: check)
            }
            .frame(height: InkMetrics("0", size: 128).height)
            .accessibilityHidden(true)
            if target != nil { GoalSentence(isUnder: check.isUnder, base: 22) }
        }
        .padding(.bottom, 20)
        .opacity(isComplete ? 1 : 0)
    }

    /// „6 von 7 Morgen im Ziel“, „7 von 7 Abenden im Ziel“, je mit dem Zeichen der Tageszeit. Ohne Ziel bleibt die Legende.
    private func own(_ readings: [ReadingValue]) -> some View {
        let hasMissed = target.map { goal in [Daypart.morning, .evening].contains { Self.misses(readings, $0, target: goal) } } ?? false
        return VStack(alignment: .leading, spacing: 4) {
            ForEach([Daypart.morning, .evening], id: \.self) { part in
                HStack(spacing: 12) {
                    Capsule().fill(part.color).frame(width: 9, height: 24)
                    Text(Self.days(readings, part, target: target)).font(Praxis.text(22, .semibold, relativeTo: .title2, max: 38)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            if hasMissed, let target { OverKey(target: target).padding(.top, 4) }
        }
    }

    private static func misses(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange) -> Bool {
        let found = Insights.daysInTarget(readings, part, target: target)
        return found.hits < found.days
    }

    /// Der Satz zur eigenen Woche. Gezählt wie im Bericht: das Mittel der Tageszeit je Tag.
    static func days(_ readings: [ReadingValue], _ part: Daypart, target: TargetRange?) -> String {
        guard let target else { return part.title }
        let found = Insights.daysInTarget(readings, part, target: target)
        return T(part == .morning ? "week.days.morning" : "week.days.evening", found.hits, found.days)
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

/// Der Kreis der Messwoche mit der Zahl der Messungen in der Mitte: leer am Anfang, dann füllt er sich.
struct WeekCountRing: View {
    let days: [WeekColumn]
    let target: TargetRange?
    let now: Date
    let side: CGFloat

    var body: some View {
        let scale = side / WeekRing.base
        let isSmall = side < WeekRing.smallSide
        WeekRing(days: days, target: target, now: now, side: side, marksToday: true)
            .overlay {
                VStack(spacing: 11 * scale) {
                    InkNumber("\(Insights.weekCount(days))", size: 62 * scale)
                    Text(T(isSmall ? "week.of" : "week.of.readings", Insights.weekGoal)).font(.system(size: isSmall ? 12 : 14)).foregroundStyle(Praxis.mute)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: 132 * scale)
            }
    }
}

/// Sieben Tage im Kreis, im Uhrzeigersinn, je Tag erst der Morgen, dann der Abend. Außen liegt der obere, innen der untere Wert, die zwei
/// gepunkteten Kreise sind das Ziel. Fehlt eine Messung, hat der Kreis dort eine Lücke. Die Mitte ist das Gehäuse des Messgeräts aus der
/// Begrüßung; darauf steht das Ergebnis.
struct WeekRing: View, Animatable {
    let days: [WeekColumn]
    let target: TargetRange?
    /// Was danach kommt, ist noch offen.
    let now: Date
    let side: CGFloat
    /// Bei größter Schrift ohne Namen und ohne Mitte: Striche, Umrisse und Punkte sind im Verhältnis kräftiger.
    var showsDays = true
    /// Der Name von heute steht kräftig.
    var marksToday = false
    /// 0 bis 1: Die Striche wachsen einer nach dem anderen von innen nach außen.
    var progress: CGFloat = 1

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    /// Seitenlänge, für die alle Maße gelten.
    static let base: CGFloat = 388
    private static let inner: CGFloat = 88
    private static let disc: CGFloat = 76
    /// Darunter gelten die Maße des kleinen Kreises auf „Heute“.
    static let smallSide: CGFloat = 260
    private var isSmall: Bool { side < Self.smallSide }
    /// Wird der Kreis kleiner, bleiben die Namen der Tage lesbar; die Striche rücken dafür nach innen.
    private var nameSize: CGFloat { (isSmall ? 13 : 15) * Self.base / max(side, 1) }
    private var names: CGFloat { Self.base / 2 - nameSize * 0.62 }
    private var outer: CGFloat { showsDays ? names - nameSize * 0.62 - 9 : 184 }
    private var bar: CGFloat { showsDays ? (isSmall ? 22 : 21) : 23 }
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
            if showsDays { drawDisc(in: field) }
            for goal in target.map({ [$0.systolicBelow, $0.diastolicBelow] }) ?? [] {
                drawGoal(radius(Double(goal)), in: field)
            }
            for slot in slots { drawSlot(slot, radius: radius, in: field) }
            if showsDays { drawDays(in: field) }
        }
        .frame(width: side, height: side)
    }

    private func drawDisc(in context: GraphicsContext) {
        func circle(_ radius: CGFloat, y: CGFloat = 0) -> Path {
            Path(ellipseIn: CGRect(x: -radius, y: y - radius, width: 2 * radius, height: 2 * radius))
        }
        var soft = context
        soft.addFilter(.blur(radius: 9 * side / Self.base))
        soft.fill(circle(Self.disc - 6, y: 9), with: .color(Color.black.opacity(0.12)))
        context.fill(circle(Self.disc), with: .color(Praxis.shellEdge))
        context.fill(circle(Self.disc - 1), with: .linearGradient(Gradient(colors: [Praxis.shellTop, Praxis.shellBottom]),
                                                                  startPoint: CGPoint(x: 0, y: -Self.disc), endPoint: CGPoint(x: 0, y: Self.disc)))
    }

    private func drawGoal(_ radius: CGFloat, in context: GraphicsContext) {
        let circle = Path(ellipseIn: CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius))
        // Abstand so, dass die Punkte im Kreis aufgehen.
        let length = 2 * CGFloat.pi * radius
        let gap = length / max((length / (showsDays ? (isSmall ? 10 : 6) : 12)).rounded(), 1)
        context.stroke(circle, with: .color(Praxis.goal), style: StrokeStyle(lineWidth: showsDays ? (isSmall ? 3.4 : 2) : 4, lineCap: .round, dash: [0.1, gap - 0.1]))
    }

    private func drawSlot(_ slot: Slot, radius: (Double) -> CGFloat, in context: GraphicsContext) {
        var turned = context
        turned.rotate(by: .degrees(slot.angle))
        guard let mean = slot.mean else {
            return drawGap(isOpen: Insights.isOpen(slot.part, on: slot.day, now: now), in: turned)
        }
        let grown = Self.growth(progress, place: slot.index)
        guard grown > 0 else { return }
        var span = BarSpan(mean, width: bar, target: target) { -radius($0) }
        span.minimum = isSmall ? 11 : 6
        guard grown < 1 else { return turned.fillStroke(span, x: -bar / 2, part: slot.part) }
        let length = max(span.height * grown, bar)
        let rect = CGRect(x: -bar / 2, y: span.top + span.height - length, width: bar, height: length)
        turned.fill(Path(roundedRect: rect, cornerRadius: bar / 2), with: .color(slot.part.color))
    }

    private func drawGap(isOpen: Bool, in context: GraphicsContext) {
        let middle = (Self.inner + outer) / 2
        if isOpen {
            let size = showsDays ? (isSmall ? CGSize(width: 15, height: 40) : CGSize(width: 13, height: 32)) : CGSize(width: 16, height: 48)
            let rect = CGRect(x: -size.width / 2, y: -middle - size.height / 2, width: size.width, height: size.height)
            context.stroke(Path(roundedRect: rect, cornerRadius: size.width / 2), with: .color(Praxis.dusk),
                           style: StrokeStyle(lineWidth: showsDays && !isSmall ? 1.7 : 3))
        } else {
            let half: CGFloat = showsDays ? 6 : 8
            var path = Path()
            path.move(to: CGPoint(x: -half, y: -middle))
            path.addLine(to: CGPoint(x: half, y: -middle))
            context.stroke(path, with: .color(Praxis.rest), style: StrokeStyle(lineWidth: showsDays && !isSmall ? 2.4 : 4, lineCap: .round))
        }
    }

    private func drawDays(in context: GraphicsContext) {
        for (index, day) in days.enumerated() {
            let angle = (Double(index) + 0.5) * 2 * Double.pi / Double(max(days.count, 1))
            let x = CGFloat(sin(angle)) * names
            let y = -CGFloat(cos(angle)) * names
            let isToday = marksToday && Calendar.current.isDate(day.day, inSameDayAs: now)
            let word = context.resolve(Text(day.day.weekdayShort).font(.system(size: nameSize, weight: isToday ? .semibold : .regular))
                .foregroundColor(isToday ? Praxis.ink : Praxis.mute))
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
