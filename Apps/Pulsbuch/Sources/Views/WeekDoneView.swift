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
            FittingPage(sizes: [377, 340, 300]) { side in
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
        // Der Kreis ist der Höhepunkt und darf in den Seitenrand ragen, 8 Punkte bleiben frei, auch auf schmalen iPhones.
        let full = min(side, UIScreen.main.bounds.width - 16)
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge {
                // Größte Schrift: erst das Ergebnis, am Ende die sieben Tage als Liste statt des Kreises.
                title.padding(.bottom, 20)
                if let mean { result(mean) }
            } else {
                Spacer(minLength: 8)
                WeekRing(days: shown, target: target, now: lastDay, side: full, progress: progress)
                    .overlay { if let mean { center(mean, scale: full / WeekRing.base) } }
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 8 - Praxis.gutter)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(mean.map { Spoken.mean($0, target: target, meta: TN("week.mean", $0.count)) } ?? "–")
                Spacer(minLength: 12)
            }
            own(shown.flatMap(\.readings)).opacity(isComplete ? 1 : 0)
            Text(Self.sentence(columns).withoutWidow)
                .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            if isLarge { WeekList(days: shown, target: target, now: lastDay).padding(.top, 24) }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 8)
    }

    /// Das Ergebnis in der Mitte des Kreises: das Mittel mit Einheit und sein Urteil. Ohne Ziel gibt es kein Urteil.
    private func center(_ mean: Average, scale: CGFloat) -> some View {
        let shown = mean.shown(target)
        let check = target?.check(mean) ?? TargetCheck()
        return VStack(spacing: 8 * scale) {
            InkNumber(shown, size: InkMetrics.fitting([shown.text], size: 51 * scale, width: 126 * scale), check: check)
            Text(verbatim: "mmHg").font(.system(size: 13)).foregroundStyle(Praxis.mute)
            if target != nil {
                HStack(spacing: 6) {
                    StatusMark(isUnder: check.isUnder, size: 16)
                    Text(check.isUnder ? T("today.under") : T("today.notunder")).font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Praxis.ink)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: 124 * scale)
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
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Spoken.mean(mean, target: target))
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
            if hasMissed, let target { OverKey(target: target, column: (9, 12)).padding(.top, 4) }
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

    /// Ein Satz, und nur, was stimmt: welche eine Messung fehlt; fehlen mehrere, aus wie vielen das Mittel ist; sonst wohin mit der Woche.
    static func sentence(_ columns: [WeekColumn]) -> String {
        let gaps = Insights.missing(columns)
        if gaps.count == 1, let gap = gaps.first {
            return T("week.done.one", gap.day.weekdayLong, gap.part.title.lowercased(with: LanguageChoice.locale))
        }
        let count = columns.flatMap(\.readings).filter { $0.daypart == .morning || $0.daypart == .evening }.count
        return gaps.isEmpty || count == 0 ? T("week.done.text") : TN("week.mean", count) + "."
    }
}

/// Sieben Tage im Kreis, im Uhrzeigersinn, je Tag erst der Morgen, dann der Abend. Außen liegt der obere, innen der untere Wert, die zwei
/// zarten Ringe sind die Zielzonen, ihre Außenkante ist die Grenze. Fehlt eine Messung, hat der Kreis dort
/// eine Lücke. Morgen und Abend eines Tages stehen dicht beieinander; an einem Tag, der das Ziel verfehlt, steht sein Wert. Die Mitte ist das Gehäuse des Messgeräts aus der Begrüßung; darauf steht das Ergebnis.
struct WeekRing: View, Animatable {
    let days: [WeekColumn]
    let target: TargetRange?
    /// Was danach kommt, ist noch offen.
    let now: Date
    let side: CGFloat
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
    /// Wird der Kreis kleiner, bleiben die Namen der Tage lesbar; die Striche rücken dafür nach innen.
    private var nameSize: CGFloat { 15 * Self.base / max(side, 1) }
    private var names: CGFloat { Self.base / 2 - nameSize * 0.62 }
    private var outer: CGFloat { names - nameSize * 0.62 - 9 }
    private var valueSize: CGFloat { 13 * Self.base / max(side, 1) }
    private var bar: CGFloat { 18 }
    /// So weit stehen Morgen und Abend von der Mitte ihres Tages ab, in Grad. Zwischen zwei Tagen ist die Lücke doppelt so groß.
    private static let pair = 8.0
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
            return [Slot(index: 2 * index, part: .morning, day: day.day, mean: Insights.average(day.readings, .morning), angle: middle - Self.pair),
                    Slot(index: 2 * index + 1, part: .evening, day: day.day, mean: Insights.average(day.readings, .evening), angle: middle + Self.pair)]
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
            if let target {
                let spans = slots.compactMap(\.mean).map { span($0, radius: radius) }
                let zones = GoalZones(target, spans: spans, bottom: -Self.disc) { -radius($0) }
                // Ein Strich, der über die Grenze ragt, unterbricht ihre Linie; sonst schnitte sie schräg in sein Ende.
                let cuts = slots.filter { slot in
                    Self.growth(progress, place: slot.index) >= 1 && (slot.mean.map { target.check($0).isUpperOver } ?? false)
                }
                drawZone(from: -zones.upperEnd, to: -zones.upper, cuts: cuts.map(\.angle), in: field)
                drawZone(from: -zones.bottom, to: -zones.lower, in: field)
            }
            drawDisc(in: field)
            for slot in slots { drawSlot(slot, radius: radius, in: field) }
            drawDays(in: field)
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

    /// Eine Zielzone als Ring: außen die klare Kante, zur Mitte hin offen.
    private func drawZone(from inner: CGFloat, to outer: CGFloat, cuts: [Double] = [], in context: GraphicsContext) {
        func circle(_ radius: CGFloat) -> CGRect { CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius) }
        var ring = Path(ellipseIn: circle(outer))
        ring.addEllipse(in: circle(inner))
        context.fill(ring, with: .radialGradient(Gradient(stops: [.init(color: Praxis.zone.opacity(0), location: 0),
                                                                         .init(color: Praxis.zone, location: 1 - GoalZones.solid),
                                                                         .init(color: Praxis.zone, location: 1)]), center: .zero,
                                                 startRadius: inner, endRadius: outer), style: FillStyle(eoFill: true))
        context.stroke(edge(outer - GoalZones.edge / 2, cuts: cuts), with: .color(Praxis.goal), lineWidth: GoalZones.edge)
    }

    /// Die Grenze als Kreislinie, an jedem dieser Winkel (aus der Senkrechten, in Grad) um eine Strichbreite unterbrochen.
    private func edge(_ radius: CGFloat, cuts: [Double]) -> Path {
        guard let first = cuts.first, radius > 0 else {
            return Path(ellipseIn: CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius))
        }
        let half = Double((bar / 2 + 3) / radius) * 180 / Double.pi
        var path = Path()
        for (index, cut) in cuts.enumerated() {
            let next = index + 1 < cuts.count ? cuts[index + 1] : first + 360
            guard next - half > cut + half else { continue }
            var arc = Path()
            // Null Grad liegt rechts, die Winkel der Striche zählen von oben.
            arc.addArc(center: .zero, radius: radius, startAngle: .degrees(cut + half - 90), endAngle: .degrees(next - half - 90), clockwise: false)
            path.addPath(arc)
        }
        return path
    }

    /// Der Strich im Kreis: außen der obere Wert. Er braucht ein höheres Stück in Himbeere, sonst bliebe nur ein Haarstrich.
    private func span(_ mean: Average, radius: (Double) -> CGFloat) -> BarSpan {
        BarSpan(mean, width: bar, target: target, minimum: 8) { -radius($0) }
    }

    private func drawSlot(_ slot: Slot, radius: (Double) -> CGFloat, in context: GraphicsContext) {
        var turned = context
        turned.rotate(by: .degrees(slot.angle))
        guard let mean = slot.mean else {
            return drawGap(isOpen: Insights.isOpen(slot.part, on: slot.day, now: now), part: slot.part, in: turned)
        }
        let grown = Self.growth(progress, place: slot.index)
        guard grown > 0 else { return }
        let span = self.span(mean, radius: radius)
        guard grown < 1 else { return turned.fillStroke(span, x: -bar / 2, part: slot.part) }
        let length = max(span.height * grown, bar)
        let rect = CGRect(x: -bar / 2, y: span.top + span.height - length, width: bar, height: length)
        turned.fill(Path(roundedRect: rect, cornerRadius: bar / 2), with: .color(slot.part.color))
    }

    private func drawGap(isOpen: Bool, part: Daypart, in context: GraphicsContext) {
        let middle = (Self.inner + outer) / 2
        if isOpen {
            let size = CGSize(width: bar * 0.7, height: 36)
            let rect = CGRect(x: -size.width / 2, y: -middle - size.height / 2, width: size.width, height: size.height)
            context.fill(Path(roundedRect: rect, cornerRadius: size.width / 2), with: .color(part.color.opacity(GhostBar.faint)))
        } else {
            let half: CGFloat = 6
            var path = Path()
            path.move(to: CGPoint(x: -half, y: -middle))
            path.addLine(to: CGPoint(x: half, y: -middle))
            context.stroke(path, with: .color(Praxis.rest), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
        }
    }

    /// Außen die Namen der Tage. An einem Tag, der das Ziel verfehlt, steht sein Wert dabei, sobald alle Striche da sind.
    private func drawDays(in context: GraphicsContext) {
        for (index, day) in days.enumerated() {
            let angle = (Double(index) + 0.5) * 2 * Double.pi / Double(max(days.count, 1))
            let point = CGPoint(x: CGFloat(sin(angle)) * names, y: -CGFloat(cos(angle)) * names)
            let name = context.resolve(Text(day.day.weekdayShort).font(.system(size: nameSize)).foregroundColor(Praxis.mute))
            if progress >= 1, let target, let mean = Self.missed(day, target: target) {
                drawMissed(mean, name: name, at: point, target: target, in: context)
            } else {
                drawInside(name, at: point, in: context)
            }
        }
    }

    /// Das erste Mittel des Tages, das nicht im Ziel ist: morgens vor abends, wie in der Woche auf „Heute“.
    static func missed(_ day: WeekColumn, target: TargetRange) -> Average? {
        [Daypart.morning, .evening].compactMap { Insights.average(day.readings, $0) }.first { !target.check($0).isUnder }
    }

    private static func size(_ word: GraphicsContext.ResolvedText) -> CGSize { word.measure(in: CGSize(width: 200, height: 100)) }

    /// Der Rand des Bilds ist nah: Jedes Wort bleibt ganz darin.
    private func drawInside(_ word: GraphicsContext.ResolvedText, at point: CGPoint, in context: GraphicsContext) {
        let own = Self.size(word)
        let edge = CGPoint(x: Self.base / 2 - own.width / 2, y: Self.base / 2 - own.height / 2)
        context.draw(word, at: CGPoint(x: min(max(point.x, -edge.x), edge.x), y: min(max(point.y, -edge.y), edge.y)), anchor: .center)
    }

    /// Name und Wert berühren den Kreis nie: unten nebeneinander, an den Seiten die zwei Zahlen untereinander, sonst eine Zeile weiter außen.
    private func drawMissed(_ mean: Average, name: GraphicsContext.ResolvedText, at point: CGPoint, target: TargetRange, in context: GraphicsContext) {
        let shown = mean.shown(target)
        let check = target.check(mean)
        let font = Font.system(size: valueSize, weight: .medium)
        let line = nameSize * 1.06
        if abs(point.x) > Self.base * 0.41 {
            let upper = context.resolve(Text(verbatim: "\(shown.systolic)").font(font).foregroundColor(check.isUpperOver ? Praxis.over : Praxis.mute))
            let lower = context.resolve(Text(verbatim: "\(shown.diastolic)").font(font).foregroundColor(check.isLowerOver ? Praxis.over : Praxis.mute))
            let half = max(Self.size(name).width, Self.size(upper).width, Self.size(lower).width) / 2
            let x = point.x < 0 ? half - Self.base / 2 : Self.base / 2 - half
            for (index, word) in [name, upper, lower].enumerated() {
                context.draw(word, at: CGPoint(x: x, y: point.y + CGFloat(index) * line), anchor: .center)
            }
            return
        }
        let value = context.resolve(PairText.make(shown, check: check, color: Praxis.mute).font(font))
        let own = Self.size(value)
        if abs(point.x) < 1 {
            let gap = nameSize * 0.35
            let left = -(Self.size(name).width + gap + own.width) / 2
            context.draw(name, at: CGPoint(x: left, y: point.y), anchor: .leading)
            context.draw(value, at: CGPoint(x: left + Self.size(name).width + gap, y: point.y), anchor: .leading)
        } else {
            let edge = Self.base / 2 - own.width / 2
            let x = min(max(point.x, -edge), edge)
            drawInside(name, at: CGPoint(x: x, y: point.y), in: context)
            drawInside(value, at: CGPoint(x: x, y: point.y + (point.y < 0 ? -line : line)), in: context)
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
