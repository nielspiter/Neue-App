import SwiftUI
import PhotoCore

// Neue Gestaltung (`LookVariant.bold`), Verlauf: das große Bild über der Tagesliste. Je Tag ein Strich morgens und einer abends, vom oberen
// zum unteren Wert in echter Skala, dazu die zwei Grenzen des eigenen Ziels. Ob eine Tageszeit im Ziel ist, entscheidet wie überall
// `Insights.isInTarget`; ohne verglichenes Ziel gibt es keine Linien und kein Himbeere. Eine fehlende Messung ist einfach kein Strich.

/// Was das Bild zeigt: je Tag und Tageszeit das Mittel, dieselben Zahlen wie in der Liste darunter. War eine Messung darin sehr hoch, zeigt
/// der Strich genau diese Messung, oben und unten: Nie gehört ein Ende zu einer Messung und das andere zu einem Mittel.
struct HistoryBars: Equatable {
    struct Bar: Equatable {
        /// Tag ab `first`.
        let day: Int
        let part: Daypart
        /// Das Mittel, oder die eine sehr hohe Messung (`isSingle`). Beide Enden des Strichs kommen von hier.
        let value: Average
        let check: TargetCheck
        /// Nicht im Ziel. Ohne verglichenes Ziel immer `false`.
        let isOver: Bool
        /// Aus mehreren Messungen steht hier die sehr hohe allein, nicht das Mittel.
        let isSingle: Bool
        /// Abstand von der Mitte des Tages, in Plätzen: morgens −0,5, abends 0,5.
        let place: Double

        /// Abends hohl, sonst gefüllt: Morgens und abends unterscheiden sich nicht nur in der Farbe.
        var isHollow: Bool { part == .evening }
    }

    /// Bis zu so vielen Tagen sind zwei Striche je Tag zu unterscheiden.
    static let mostDays = 45

    let first: Date
    let count: Int
    /// Platz des heutigen Tages.
    let today: Int?
    let bars: [Bar]
    let target: TargetRange?

    var isWeek: Bool { count <= 7 }

    /// `nil`: keine Messung, zu viele Tage für einzelne Striche, oder ein Zeitraum, dessen Diagramm zu Premium gehört.
    static func of(_ readings: [ReadingValue], period: Period, target: TargetRange?, isUnlocked: Bool = false,
                   now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> HistoryBars? {
        guard !readings.isEmpty, isUnlocked || !period.needsPremiumForChart else { return nil }
        let days = Insights.chartDays(readings, period: period, now: now, calendar: calendar)
        guard days.count <= mostDays else { return nil }
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        // Nur morgens gemessen: Der eine Strich steht in der Mitte seines Tages.
        let usual: [Daypart] = [Daypart.morning, .evening].filter { part in readings.contains { $0.daypart == part } }
        var bars: [Bar] = []
        var today: Int?
        for index in 0..<days.count {
            guard let day = calendar.date(byAdding: .day, value: index, to: days.first) else { continue }
            if calendar.isDate(day, inSameDayAs: now) { today = index }
            let found = Insights.dayparts(grouped[calendar.startOfDay(for: day)] ?? [])
            let measured: [Daypart] = found.map { $0.part }
            let parts: [Daypart] = [Daypart.night, .morning, .daytime, .evening].filter { usual.contains($0) || measured.contains($0) }
            for (slot, part) in parts.enumerated() {
                guard let sitting = found.first(where: { $0.part == part })?.readings else { continue }
                let place = Double(slot) - Double(parts.count - 1) / 2
                if let found = make(sitting, part: part, day: index, place: place, target: target) { bars.append(found) }
            }
        }
        guard !bars.isEmpty else { return nil }
        return HistoryBars(first: days.first, count: days.count, today: today, bars: bars, target: target)
    }

    private static func make(_ sitting: [ReadingValue], part: Daypart, day: Int, place: Double, target: TargetRange?) -> Bar? {
        guard let mean = Insights.average(sitting) else { return nil }
        // Die neueste sehr hohe Messung, dieselbe wie im Hinweis über dem Bild.
        let high: ReadingValue? = sitting.count > 1
            ? sitting.filter { Insights.isVeryHigh(systolic: $0.systolic, diastolic: $0.diastolic) }.max { $0.instant < $1.instant } : nil
        let value: Average = high.map { Average(systolic: $0.systolic, diastolic: $0.diastolic) } ?? mean
        let isOver: Bool = target.map { !Insights.isInTarget(sitting, target: $0) } ?? false
        return Bar(day: day, part: part, value: value, check: target?.check(value) ?? TargetCheck(), isOver: isOver,
                   isSingle: high != nil, place: place)
    }

    /// Der Strich, an dem beide Zahlen stehen: der höhere von heute, sonst vom letzten gemessenen Tag. So sieht man, dass er vom oberen zum
    /// unteren Wert reicht. Nur in der Woche ist dafür Platz.
    var named: Int? {
        guard isWeek, let latest = bars.map(\.day).max() else { return nil }
        let own: [Int] = bars.indices.filter { bars[$0].day == latest }
        return own.max { bars[$0].value.exactSystolic < bars[$1].value.exactSystolic }
    }

    /// „184/100“: die Striche, die eine einzelne Messung zeigen. Unter dem Bild steht, dass es keine Mittel sind.
    var singles: [String] { bars.filter(\.isSingle).map { $0.value.shown(target).text } }

    /// Zahl am oberen Ende: nicht im Ziel, sehr hoch oder heute.
    func upperText(_ index: Int) -> Int? {
        let bar = bars[index]
        return bar.isSingle || bar.check.isUpperOver || index == named ? bar.value.shown(target).systolic : nil
    }

    /// Zahl am unteren Ende: nicht im Ziel oder heute.
    func lowerText(_ index: Int) -> Int? {
        let bar = bars[index]
        return bar.isSingle || bar.check.isLowerOver || index == named ? bar.value.shown(target).diastolic : nil
    }

    func date(_ index: Int, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: index, to: first) ?? first
    }

    func hasBars(_ day: Int) -> Bool { bars.contains { $0.day == day } }

    /// Welcher Tag bei einem Tipp gemeint ist. In der Woche genau der unter dem Finger, im Monat der nächste mit einer Messung.
    func day(at x: CGFloat, plot: CGFloat) -> Int? {
        guard plot > 0, x >= 0, x < plot else { return nil }
        let index = Int(x / plot * CGFloat(count))
        if isWeek { return hasBars(index) ? index : nil }
        return [0, -1, 1, -2, 2].map { index + $0 }.first { hasBars($0) }
    }
}

/// Wo Striche und Zahlen stehen. Null ist die Oberkante des Bildes.
struct HistoryBarsLayout {
    struct Label: Equatable {
        let text: String
        /// Umschließt die sichtbaren Ziffern.
        let rect: CGRect
        let size: CGFloat
        let isOver: Bool
        /// Läuft eine Ziellinie durch die Zahl, wird sie dahinter unterbrochen.
        let crossesLine: Bool
    }

    /// Platz über dem höchsten und unter dem tiefsten Strich für je eine Zahl.
    static let head: CGFloat = 22
    static let foot: CGFloat = 18
    /// So viele mmHg sind über und unter den Ziellinien mindestens zu sehen.
    static let leastAbove: Double = 5
    static let leastBelow: Double = 6
    private static let gap: CGFloat = 4

    let picture: HistoryBars
    let plot: CGFloat
    let height: CGFloat
    let size: CGFloat
    /// Breite einer Zahl bei einer Schriftgröße.
    let measure: (String, CGFloat) -> CGFloat
    let high: Double
    let low: Double
    private(set) var top: CGFloat = HistoryBarsLayout.head
    private(set) var labels: [Label] = []

    init(_ picture: HistoryBars, plot: CGFloat, height: CGFloat, size: CGFloat, measure: @escaping (String, CGFloat) -> CGFloat) {
        self.picture = picture
        self.plot = plot
        self.height = height
        self.size = size
        self.measure = measure
        let highest: Double = picture.bars.map(\.value.exactSystolic).max() ?? 140
        let lowest: Double = picture.bars.map(\.value.exactDiastolic).min() ?? 80
        if let target = picture.target {
            high = max(highest, Double(target.systolicBelow) + Self.leastAbove)
            low = min(lowest, Double(target.diastolicBelow) - Self.leastBelow)
        } else {
            let upper: Double = (highest / 10).rounded(.up) * 10
            let lower: Double = (lowest / 10).rounded(.down) * 10
            high = upper
            low = min(lower, upper - 70)
        }
        // Stehen zwei Zahlen übereinander, rückt die Skala etwas nach unten, bis beide Platz haben.
        for _ in 0..<4 {
            labels = makeLabels()
            let edge: CGFloat = labels.map(\.rect.minY).min() ?? 0
            if edge >= 0 { break }
            top += 1 - edge
        }
    }

    private var unit: CGFloat { max(height - top - Self.foot, 1) / CGFloat(high - low) }
    var cell: CGFloat { plot / CGFloat(max(picture.count, 1)) }
    var barWidth: CGFloat { picture.isWeek ? min(9, cell * 0.22) : max(min(cell * 0.33, 6), 1.5) }
    /// Rand eines hohlen Strichs. Innen bleibt immer ein heller Spalt.
    var rim: CGFloat { min(barWidth * 0.28, 2.2) }

    func y(_ value: Double) -> CGFloat { top + CGFloat(high - value) * unit }
    func middle(_ day: Int) -> CGFloat { (CGFloat(day) + 0.5) * cell }

    private func step(_ bar: HistoryBars.Bar) -> CGFloat {
        let wanted: CGFloat = picture.isWeek ? min(18, cell * 0.42) : cell * 0.42
        // Auch nachts oder tagsüber gemessen: enger, damit alle Striche in ihrem Tag bleiben.
        let most: Double = picture.bars.filter { $0.day == bar.day }.map { abs($0.place) }.max() ?? 0
        guard most > 0.5 else { return wanted }
        return min(wanted, (cell - barWidth) / 2 / CGFloat(most))
    }

    func x(_ bar: HistoryBars.Bar) -> CGFloat { middle(bar.day) + CGFloat(bar.place) * step(bar) }

    /// Der Strich vom oberen zum unteren Wert. Seine Enden sind die Werte.
    func rect(_ bar: HistoryBars.Bar) -> CGRect {
        let from = y(bar.value.exactSystolic)
        let to = y(bar.value.exactDiastolic)
        return CGRect(x: x(bar) - barWidth / 2, y: from, width: barWidth, height: max(to - from, barWidth))
    }

    var lines: [CGFloat] {
        guard let target = picture.target else { return [] }
        return [y(Double(target.systolicBelow)), y(Double(target.diastolicBelow))]
    }

    // MARK: Zahlen

    private func box(_ text: String, size: CGFloat, x: CGFloat, top: CGFloat) -> CGRect {
        let width: CGFloat = measure(text, size) * 1.08
        let left: CGFloat = min(max(x - width / 2, 0), max(plot - width, 0))
        return CGRect(x: left, y: top, width: width, height: ceil(size * 0.74))
    }

    private func crosses(_ rect: CGRect) -> Bool {
        lines.contains { $0 > rect.minY - 2 && $0 < rect.maxY + 2 }
    }

    /// Erst die höchsten. In der Woche weicht eine Zahl einer anderen oder einem Strich aus; im Monat fehlt sie dann, in der Liste steht jede.
    private func makeLabels() -> [Label] {
        let bodies: [CGRect] = picture.bars.map { rect($0) }
        let order: [Int] = picture.bars.indices.sorted { picture.bars[$0].value.exactSystolic > picture.bars[$1].value.exactSystolic }
        var result: [Label] = []
        for index in order {
            guard let value = picture.upperText(index) else { continue }
            let text = "\(value)"
            var rect = box(text, size: size, x: bodies[index].midX, top: 0)
            rect.origin.y = bodies[index].minY - Self.gap - rect.height
            guard let free = cleared(rect, bodies: bodies, own: index, taken: result.map(\.rect), isUp: true) else { continue }
            let isOver: Bool = picture.bars[index].check.isUpperOver
            result.append(Label(text: text, rect: free, size: size, isOver: isOver, crossesLine: crosses(free)))
        }
        let small: CGFloat = size * 0.88
        for index in order {
            guard let value = picture.lowerText(index) else { continue }
            let text = "\(value)"
            // Zwei Zahlen nebeneinander rücken etwas auseinander, sonst läse man „88 87“ als eine.
            let lean: CGFloat = picture.isWeek ? CGFloat(picture.bars[index].place) * 4 : 0
            var rect = box(text, size: small, x: bodies[index].midX + lean, top: bodies[index].maxY + Self.gap)
            // Knapp über der Grenze liefe die Linie durch die Ziffern: dann darunter.
            if let line = lines.last, line > rect.minY - 3, line < rect.maxY + 3 { rect.origin.y = line + Self.gap }
            guard let free = cleared(rect, bodies: bodies, own: index, taken: result.map(\.rect), isUp: false) else { continue }
            let isOver: Bool = picture.bars[index].check.isLowerOver
            result.append(Label(text: text, rect: free, size: small, isOver: isOver, crossesLine: crosses(free)))
        }
        return result
    }

    private func cleared(_ rect: CGRect, bodies: [CGRect], own: Int, taken: [CGRect], isUp: Bool) -> CGRect? {
        var found = rect
        var others: [CGRect] = taken
        for (index, body) in bodies.enumerated() where index != own { others.append(body) }
        for _ in 0..<8 {
            guard let hit = others.first(where: { $0.intersects(found) }) else {
                return found.maxY <= height ? found : nil
            }
            guard picture.isWeek else { return nil }
            found.origin.y = isUp ? hit.minY - 3 - found.height : hit.maxY + 3
        }
        return nil
    }
}

/// Das Bild selbst. Ein Tipp auf einen Tag öffnet ihn.
struct HistoryBarsView: View {
    let picture: HistoryBars
    /// Höhe ohne die Namen der Tage.
    let height: CGFloat
    let onOpen: (Date) -> Void

    private static var textSize: CGFloat { Praxis.size(15, relativeTo: .footnote, max: 19) }
    private static var smallSize: CGFloat { Praxis.size(13, relativeTo: .footnote, max: 17) }
    private static let nameGap: CGFloat = 6

    /// Kleines iPhone: niedriger, damit darunter noch zwei ganze Tage zu lesen sind. Steht der Hinweis auf einen sehr hohen Wert darüber, auch.
    static func height(screen: CGFloat, isTight: Bool) -> CGFloat {
        if isTight { return screen < 740 ? 140 : 150 }
        return screen < 740 ? 140 : 244
    }

    private var namesHeight: CGFloat {
        let name: CGFloat = ceil(Self.textSize * 1.2)
        return picture.isWeek ? Self.nameGap + name + ceil(Self.smallSize * 1.25) + 5 : Self.nameGap + name
    }

    var body: some View {
        GeometryReader { proxy in
            let plot = max(proxy.size.width - HistoryGoalSide.width(picture.target, size: Self.textSize), 1)
            Canvas { context, size in draw(in: context, plot: plot, width: size.width) }
                .contentShape(Rectangle())
                .onTapGesture(count: 1, coordinateSpace: .local) { point in
                    if let day = picture.day(at: point.x, plot: plot) { onOpen(picture.date(day)) }
                }
        }
        .frame(height: height + namesHeight)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isImage)
        .accessibilityLabel(Self.spoken(picture))
        .accessibilityIdentifier("history.picture")
    }

    // MARK: Vorlesen

    /// „Diagramm, 4. Dez. bis 10. Dez. Ziel: Oben unter 135, Unten unter 85. Nicht im Ziel: Mi, 9.12., Morgens 140/88“. Jeder Tag ist in
    /// der Liste darunter einzeln zu hören; im Monat bleibt es deshalb beim Rahmen.
    static func spoken(_ picture: HistoryBars) -> String {
        var parts: [String] = [T("history.chart", picture.date(0).dayMonthShort, picture.date(picture.count - 1).dayMonthShort)]
        if let target = picture.target {
            let upper: String = T("value.top") + " " + T("goal.limit", target.systolicBelow)
            let lower: String = T("value.bottom") + " " + T("goal.limit", target.diastolicBelow)
            parts.append(T("history.goal") + ": " + upper + ", " + lower)
        }
        let over: [HistoryBars.Bar] = picture.bars.filter(\.isOver)
        if picture.isWeek, !over.isEmpty {
            let named: [String] = over.map { bar in
                let day = picture.date(bar.day)
                return "\(day.weekdayShort) \(day.dayMonth()), \(bar.part.title) \(bar.value.shown(picture.target).text)"
            }
            parts.append(T("history.chart.over", named.joined(separator: "; ")))
        }
        return parts.joined(separator: ". ")
    }

    // MARK: Zeichnen

    private func draw(in context: GraphicsContext, plot: CGFloat, width: CGFloat) {
        let layout = HistoryBarsLayout(picture, plot: plot, height: height, size: Self.textSize, measure: { Praxis.width($0, $1) })
        drawToday(layout, in: context)
        for y in layout.lines { context.goalDots(y: y, to: plot) }
        if let target = picture.target {
            context.goalSide(target.systolicBelow, y: layout.lines[0], width: width, size: Self.textSize)
            context.goalSide(target.diastolicBelow, y: layout.lines[1], width: width, size: Self.textSize)
        }
        for bar in picture.bars { drawBar(bar, layout: layout, in: context) }
        for label in layout.labels { drawLabel(label, layout: layout, in: context) }
        if picture.isWeek { drawWeek(layout, in: context) } else { drawDates(layout, in: context) }
    }

    private func todayField(_ layout: HistoryBarsLayout) -> CGRect? {
        guard let today = picture.today else { return nil }
        let width: CGFloat = min(layout.cell - (picture.isWeek ? 2 : 0), 64)
        let tall: CGFloat = picture.isWeek ? height + namesHeight : height
        return CGRect(x: layout.middle(today) - width / 2, y: 0, width: width, height: tall)
    }

    private func drawToday(_ layout: HistoryBarsLayout, in context: GraphicsContext) {
        guard let field = todayField(layout) else { return }
        let radius: CGFloat = min(12, field.width / 2)
        context.fill(Path(roundedRect: field, cornerRadius: radius), with: .color(Praxis.card))
    }

    private func drawBar(_ bar: HistoryBars.Bar, layout: HistoryBarsLayout, in context: GraphicsContext) {
        let color: Color = bar.isOver ? Praxis.over : bar.part.color
        let body = layout.rect(bar)
        let shape = Path(roundedRect: body, cornerRadius: layout.barWidth / 2)
        guard bar.isHollow else {
            context.fill(shape, with: .color(color))
            return
        }
        // Innen der Grund: Sonst liefen die Ziellinien durch den hohlen Strich. Der Rand liegt innen, damit die Enden die Werte bleiben.
        context.fill(shape, with: .color(bar.day == picture.today ? Praxis.card : Praxis.paper))
        let rim: CGFloat = layout.rim
        let inner: CGRect = body.insetBy(dx: rim / 2, dy: rim / 2)
        context.stroke(Path(roundedRect: inner, cornerRadius: inner.width / 2), with: .color(color), lineWidth: rim)
    }

    private func drawLabel(_ label: HistoryBarsLayout.Label, layout: HistoryBarsLayout, in context: GraphicsContext) {
        if label.crossesLine {
            let ground: CGRect = label.rect.insetBy(dx: -2, dy: -2)
            context.fill(Path(ground), with: .color(Praxis.paper))
            if let field = todayField(layout), field.intersects(ground) {
                context.fill(Path(field.intersection(ground)), with: .color(Praxis.card))
            }
        }
        let size: CGFloat = label.size
        // Auf der Grundlinie gesetzt: Die Zeile hätte sonst unter den Ziffern Luft.
        let descender: CGFloat = Praxis.lineHeight(size) - Praxis.ascender(size)
        let text = Text(verbatim: label.text).font(.system(size: size, weight: .semibold)).foregroundColor(label.isOver ? Praxis.over : Praxis.ink)
        context.draw(text, at: CGPoint(x: label.rect.midX, y: label.rect.maxY + descender), anchor: .bottom)
    }

    /// Wochentag und Tag. „Heute“ steht da, wenn das Wort in seine Spalte passt, sonst der Wochentag; hervorgehoben ist er immer.
    private func drawWeek(_ layout: HistoryBarsLayout, in context: GraphicsContext) {
        let room: CGFloat = min(layout.cell, 64) - 4
        for index in 0..<picture.count {
            let day = picture.date(index)
            let isToday = index == picture.today
            let word: String = T("tab.today")
            let fits: Bool = Praxis.width(word, 12) * 1.08 <= room
            let name: String = isToday && fits ? word : day.weekdayShort
            let wide: CGFloat = Praxis.width(name, Self.textSize) * 1.08
            let size: CGFloat = Self.textSize * min(room / max(wide, 1), 1)
            let top: CGFloat = height + Self.nameGap
            let middle: CGFloat = layout.middle(index)
            let label = Text(verbatim: name).font(.system(size: size, weight: isToday ? .semibold : .medium)).foregroundColor(Praxis.ink)
            context.draw(label, at: CGPoint(x: middle, y: top + Self.textSize * 0.6), anchor: .center)
            let number = Text(verbatim: day.text(.dateTime.day())).font(.system(size: Self.smallSize)).foregroundColor(Praxis.mute)
            context.draw(number, at: CGPoint(x: middle, y: top + ceil(Self.textSize * 1.2)), anchor: .top)
        }
    }

    /// Im Monat alle sieben Tage ein Datum, von heute aus zurück.
    private func drawDates(_ layout: HistoryBarsLayout, in context: GraphicsContext) {
        var limit: CGFloat = layout.plot
        for index in stride(from: picture.count - 1, through: 0, by: -7) {
            let isToday = index == picture.today
            let name: String = isToday ? T("tab.today") : picture.date(index).dayMonthShort
            let width: CGFloat = Praxis.width(name, Self.smallSize) * 1.08
            let left: CGFloat = min(layout.middle(index) - width / 2, layout.plot - width)
            guard left >= 0, left + width <= limit else { continue }
            let text = Text(verbatim: name).font(.system(size: Self.smallSize, weight: isToday ? .semibold : .regular))
                .foregroundColor(isToday ? Praxis.ink : Praxis.mute)
            context.draw(text, at: CGPoint(x: left + width / 2, y: height + Self.nameGap), anchor: .top)
            limit = left - 8
        }
    }
}

/// Zeichen einer Tageszeit unter dem Bild: ihr Strich im Kleinen, morgens gefüllt, abends hohl.
struct StrokeMark: View {
    let part: Daypart
    @ScaledMetric(relativeTo: .footnote) private var length: CGFloat = 15

    var body: some View {
        let width: CGFloat = length * 0.53
        Group {
            if part == .evening {
                Capsule().strokeBorder(part.color, lineWidth: width * 0.26)
            } else {
                Capsule().fill(part.color)
            }
        }
        .frame(width: width, height: length)
        .accessibilityHidden(true)
    }
}

/// Rechts neben dem Bild: an jeder Ziellinie das Wort „Ziel“ und ihre Zahl.
enum HistoryGoalSide {
    static let gap: CGFloat = 8
    static func wordSize(_ size: CGFloat) -> CGFloat { size * 0.87 }

    static func width(_ target: TargetRange?, size: CGFloat) -> CGFloat {
        guard target != nil else { return 0 }
        let word: CGFloat = Praxis.width(T("history.goal"), wordSize(size)) * 1.06
        let number: CGFloat = Praxis.width("135", size) * 1.08
        return ceil(max(word, number)) + gap
    }
}

extension GraphicsContext {
    /// Grenze des eigenen Ziels, gepunktet. Nicht in Himbeere: Das heißt nur „nicht im Ziel“.
    func goalDots(y: CGFloat, to plot: CGFloat) {
        var path = Path()
        path.move(to: CGPoint(x: 1, y: y))
        path.addLine(to: CGPoint(x: plot, y: y))
        stroke(path, with: .color(Praxis.mute), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: [2, 4]))
    }

    /// „Ziel“ und darunter, auf der Höhe der Linie, „135“.
    func goalSide(_ value: Int, y: CGFloat, width: CGFloat, size: CGFloat) {
        let number = Text(verbatim: "\(value)").font(.system(size: size, weight: .semibold)).foregroundColor(Praxis.ink)
        let word = Text(verbatim: T("history.goal")).font(.system(size: HistoryGoalSide.wordSize(size))).foregroundColor(Praxis.mute)
        draw(number, at: CGPoint(x: width, y: y), anchor: .trailing)
        draw(word, at: CGPoint(x: width, y: y - size * 1.08), anchor: .trailing)
    }
}
