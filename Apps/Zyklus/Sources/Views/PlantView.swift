import SwiftUI
import PhotoCore

/// Worte zu den Zeichen der Pflanze.
enum PlantText {
    /// „Mi., 30. Dez. · Zyklustag 29: möglich, geschätzt“. Für den angetippten Tag und für VoiceOver.
    static func day(_ day: Int, _ model: PlantModel) -> String {
        let date = NoBreak.all(model.date(day).shortDay) + NoBreak.dot + T("today.cycleDay", day)
        if day == model.today { return date + ": " + T("today.title") }
        switch model.tone(day) {
        case .period:
            let flow = model.flows[day - 1].map { ", " + $0.title } ?? ""
            return date + ": " + T("legend.period") + flow
        case .possible: return date + ": " + (day == model.span.expected ? T("plant.day.likely") : T("plant.day.possible"))
        case .fertile: return date + ": " + T("flower.fertile")
        case .plain: return date
        }
    }

    /// „30. Dez. bis 1. Jan.“, Beginn der nächsten Periode.
    static func span(_ model: PlantModel) -> String {
        NoBreak.all(DayRange.text(model.date(model.span.first)...model.date(model.span.last)))
    }

    static func fertile(_ model: PlantModel) -> String {
        guard let days = model.fertile else { return "" }
        return NoBreak.all(DayRange.text(model.date(days.lowerBound)...model.date(days.upperBound)))
    }

    static func todayDetail(_ model: PlantModel) -> String {
        model.stage == .period ? T("today.fig.period", model.today) : T("today.cycleDay", model.today)
    }
}

/// Eintrag, der als Blatt am Stiel hängt.
struct PlantEntry: Equatable {
    var day: Int
    var title: String
    var text: String
}

/// Die Pflanze auf „Heute“: Unten beginnt der Zyklus mit den Blüten der Periode, der Punkt ist heute, darüber stehen als
/// Umriss die Tage, an denen die nächste Periode beginnen könnte. Antippen zeigt einen Tag; VoiceOver geht Tag für Tag.
struct PlantView: View {
    let model: PlantModel
    let entry: PlantEntry?
    @Binding var selected: Int?
    let openEntry: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasGrown = false
    @State private var isOpen = false

    var body: some View {
        GeometryReader { proxy in
            let layout = PlantLayout(model, width: proxy.size.width)
            ZStack(alignment: .topLeading) {
                picture(layout, width: proxy.size.width)
                    .contentShape(Rectangle())
                    .onTapGesture { location in pick(layout.day(at: location)) }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(T("branch.a11y", model.today, PlantText.span(model)))
                    .accessibilityValue(selected.map { PlantText.day($0, model) } ?? "")
                    .accessibilityAdjustableAction { step($0) }
                if let entry { entryButton(entry, layout) }
            }
        }
        .frame(height: PlantLayout(model).height)
        // Die Beschriftung sitzt an festen Stellen der Zeichnung; größere Schrift bekommt eine eigene Anordnung (`PlantList`).
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .onAppear(perform: grow)
    }

    private func grow() {
        guard !hasGrown else { return }
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.25)) { hasGrown = true; isOpen = true }
        } else {
            withAnimation(.easeOut(duration: 0.6)) { hasGrown = true }
            withAnimation(.easeOut(duration: 0.35).delay(0.55)) { isOpen = true }
        }
    }

    private func pick(_ day: Int) {
        Haptics.tick()
        withAnimation(Motion.selectAnimation) { selected = selected == day || day == model.today ? nil : day }
    }

    private func step(_ direction: AccessibilityAdjustmentDirection) {
        let current = selected ?? model.today
        let next: Int
        switch direction {
        case .increment: next = min(model.lastDay, current + 1)
        case .decrement: next = max(1, current - 1)
        @unknown default: return
        }
        selected = next == model.today ? nil : next
    }

    // MARK: Bild

    private func picture(_ layout: PlantLayout, width: CGFloat) -> some View {
        let grown = hasGrown || reduceMotion
        return ZStack(alignment: .topLeading) {
            Canvas { context, _ in PlantDrawing(layout: layout, selected: selected).stem(context) }
                .mask(alignment: .bottom) {
                    Rectangle().frame(height: grown ? layout.height : 0)
                }
                .opacity(hasGrown ? 1 : (reduceMotion ? 0 : 1))
            Canvas { context, _ in PlantDrawing(layout: layout, selected: selected).tops(context) }
                .opacity(isOpen ? 1 : 0)
                .scaleEffect(isOpen || reduceMotion ? 1 : 0.94, anchor: UnitPoint(x: 0.5, y: 0.5))
            PlantLabels(layout: layout, width: width)
                .opacity(isOpen ? 1 : 0)
        }
        .frame(width: width, height: layout.height, alignment: .topLeading)
    }

    // MARK: Letzter Eintrag

    private func entryButton(_ entry: PlantEntry, _ layout: PlantLayout) -> some View {
        let y = entry.day >= model.today ? layout.todayY + PlantLayout.gap : layout.y(entry.day)
        return Button(action: openEntry) {
            VStack(alignment: .leading, spacing: 0) {
                Text(entry.title).font(Typo.labelStrong).foregroundStyle(Palette.ink)
                Text(entry.text).font(Typo.label).foregroundStyle(Palette.mute)
                    .lineLimit(3)
            }
            .multilineTextAlignment(.leading)
            .frame(width: max(80, layout.x - Metrics.gutter - 44), alignment: .topLeading)
            .frame(minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("entry.edit.hint"))
        .offset(x: Metrics.gutter, y: y - 13)
        .opacity(isOpen ? 1 : 0)
        .overlay(alignment: .topLeading) {
            Canvas { context, _ in context.leaf(CGPoint(x: layout.x - 1, y: y + 3), degrees: 170, length: 34) }
                .frame(width: layout.x + 4, height: layout.height)
                .opacity(isOpen ? 1 : 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Alles, was gezeichnet wird, ohne Schrift.
private struct PlantDrawing {
    let layout: PlantLayout
    let selected: Int?

    private var model: PlantModel { layout.model }
    private var x: CGFloat { layout.x }

    /// Periodentage abwechselnd rechts und links, Tag 1 rechts.
    static func side(_ day: Int) -> CGFloat { day.isMultiple(of: 2) ? -1 : 1 }

    static func radius(_ flow: Flow?, _ model: PlantModel) -> CGFloat {
        (flow?.bloomRadius ?? Flow.unknownRadius) * (model.stage == .period ? 1.35 : 1)
    }

    func stem(_ c: GraphicsContext) {
        c.stem(from: CGPoint(x: x, y: layout.bottom), to: CGPoint(x: x, y: layout.todayY))
        for top in layout.passed { passed(top, c) }
        for day in 1...max(1, model.periodDays) where day < model.today { period(day, c) }
        for day in model.fertilePassed { c.dot(CGPoint(x: x, y: layout.y(day)), 3.6, color: Palette.fertile, ring: 1.2) }
        shoots(c)
        for day in model.fertileAhead { c.dot(CGPoint(x: x, y: layout.aheadY(day)), 3.8, color: Palette.fertile, ring: 1.2) }
        if model.stage == .period, model.today <= model.periodDays {
            c.bloom(CGPoint(x: x - 30, y: layout.todayY), min(13, Self.radius(model.flows[model.today - 1], model)))
        }
        c.dot(CGPoint(x: x, y: layout.todayY), 11, color: Palette.ink, ring: 3)
        if let selected, selected < model.today || model.fertileAhead.contains(selected) {
            let y = selected < model.today ? layout.y(selected) : layout.aheadY(selected)
            c.dot(CGPoint(x: x, y: y), 9, color: Palette.ink, ring: 3)
        }
    }

    func tops(_ c: GraphicsContext) {
        for top in layout.tops {
            c.bloom(top.center, top.radius, outline: true)
            if selected == top.day, top.day != model.today {
                c.stroke(BloomShape.circle(top.center, top.radius + 5), with: .color(Palette.ink), lineWidth: 1.5)
            }
        }
    }

    private func shoots(_ c: GraphicsContext) {
        let fork = layout.fork
        for top in layout.tops {
            let end = CGPoint(x: top.center.x, y: top.center.y + top.radius + 6)
            var p = Path()
            if abs(top.center.x - x) < 1 {
                p.move(to: CGPoint(x: x, y: layout.todayY))
                p.addLine(to: CGPoint(x: end.x, y: end.y + 1))
                c.stem(p, width: 5, color: Palette.stemSoft)
            } else {
                let isLeft = top.center.x < x
                p.move(to: CGPoint(x: x, y: fork))
                p.addCurve(to: end, control1: CGPoint(x: x, y: fork - (isLeft ? 42 : 58)),
                           control2: CGPoint(x: end.x, y: fork - (isLeft ? 30 : 32)))
                c.stem(p, width: 3, color: Palette.stemSoft)
            }
        }
    }

    private func period(_ day: Int, _ c: GraphicsContext) {
        let y = layout.y(day), side = Self.side(day), radius = Self.radius(model.flows[day - 1], model)
        var twig = Path()
        twig.move(to: CGPoint(x: x, y: y + 5))
        twig.addQuadCurve(to: CGPoint(x: x + side * 17, y: y - 2), control: CGPoint(x: x + side * 8, y: y + 4))
        c.stem(twig, width: 2.2, color: Palette.stem)
        c.bloom(CGPoint(x: x + side * (20 + radius / 2), y: y - 3), radius)
    }

    private func passed(_ top: PlantLayout.Top, _ c: GraphicsContext) {
        let side: CGFloat = top.center.x < x ? -1 : 1, y = top.center.y + 3
        var twig = Path()
        twig.move(to: CGPoint(x: x, y: y + 5))
        twig.addQuadCurve(to: CGPoint(x: x + side * 20, y: y - 1), control: CGPoint(x: x + side * 10, y: y + 4))
        c.stem(twig, width: 2.2, color: Palette.stem)
        c.bloom(top.center, top.radius, color: Palette.passed, outline: true)
    }
}

/// Die Beschriftung der Pflanze an festen Stellen.
private struct PlantLabels: View {
    let layout: PlantLayout
    let width: CGFloat

    private var model: PlantModel { layout.model }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            if model.stage == .late { lateLabels } else { topLabels }
            today
            fertile
            period
        }
        .frame(width: width, height: layout.height)
    }

    /// Text mit dem linken, mittleren oder rechten Rand bei `x`, senkrecht mittig auf `y`.
    private func place(_ text: Text, x: CGFloat, y: CGFloat, width: CGFloat, anchor: Alignment) -> some View {
        let center = anchor == .leading ? x + width / 2 : anchor == .trailing ? x - width / 2 : x
        return text
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: max(10, width), alignment: anchor)
            .position(x: center, y: y)
    }

    private func ink(_ s: String, strong: Bool = true, size: Font = Typo.label) -> Text {
        Text(s).font(strong ? size.weight(.semibold) : size).foregroundColor(Palette.ink)
    }

    private func mute(_ s: String) -> Text { Text(s).font(Typo.label).foregroundColor(Palette.mute) }

    private var rightX: CGFloat { layout.x + 22 }
    private var rightWidth: CGFloat { width - rightX - 12 }

    @ViewBuilder private var topLabels: some View {
        ForEach(layout.tops, id: \.day) { top in
            // In der Spanne: Tage, die schon ohne Periode vorbei sind, heißen auch so.
            let word = top.day < model.today ? T("plant.passed") : top.day == model.today ? T("today.rel.today")
                : top.isLikely ? T("plant.likely") : T("plant.possible")
            let room = min(130, 2 * min(top.center.x, width - top.center.x) - 6)
            place(ink(NoBreak.all(model.date(top.day).dayMonth), strong: top.isLikely, size: Typo.body),
                  x: top.center.x, y: top.center.y - top.radius - 32, width: room, anchor: .center)
            place(mute(word), x: top.center.x, y: top.center.y - top.radius - 13, width: room, anchor: .center)
        }
    }

    @ViewBuilder private var lateLabels: some View {
        if let top = layout.tops.first {
            let x = top.center.x + top.radius + 12
            place(ink(T("cal.upcoming.anyDay"), size: Typo.body), x: x, y: 44, width: width - x - 8, anchor: .leading)
            place(mute(T("plant.estimated")), x: x, y: 65, width: width - x - 8, anchor: .leading)
        }
        ForEach(layout.passed, id: \.day) { top in
            let isLeft = top.center.x < layout.x
            place(mute(NoBreak.all(model.date(top.day).dayMonth)), x: layout.x + (isLeft ? -54 : 54), y: top.center.y + 1,
                  width: 110, anchor: isLeft ? .trailing : .leading)
        }
    }

    private var today: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("today.title")).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
            Text(PlantText.todayDetail(model)).font(Typo.label).foregroundStyle(Palette.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(width: max(10, rightWidth), alignment: .leading)
        .position(x: rightX + rightWidth / 2, y: layout.todayY)
    }

    private var periodY: CGFloat { layout.y(min(3, max(1, model.periodDays))) }

    /// Die Beschriftung der fruchtbaren Tage weicht der Periode nach oben aus; ist dort kein Platz, entfällt das Wort
    /// „Periode“ (die Blüten stehen für sich).
    private var fertileY: CGFloat? {
        let days = model.fertilePassed
        guard model.fertileAhead.isEmpty, let first = days.first, let last = days.last else { return nil }
        let middle = (layout.y(first) + layout.y(last)) / 2
        return max(layout.todayY + 34, min(middle - 6, periodY - 50))
    }

    private var showsPeriod: Bool { fertileY.map { $0 + 38 < periodY - 6 } ?? true }

    @ViewBuilder private var fertile: some View {
        if let first = model.fertileAhead.first, let last = model.fertileAhead.last {
            let middle = (layout.aheadY(first) + layout.aheadY(last)) / 2
            let blue = Text(T("flower.fertile")).font(Typo.labelStrong).foregroundColor(Palette.fertileText)
            place(blue, x: rightX, y: middle - 19, width: rightWidth, anchor: .leading)
            place(mute(PlantText.fertile(model)), x: rightX, y: middle, width: rightWidth, anchor: .leading)
            place(mute(T("plant.notContraception")), x: rightX, y: middle + 19, width: rightWidth, anchor: .leading)
        } else if let y = fertileY {
            let blue = Text(T("flower.fertile")).font(Typo.label).foregroundColor(Palette.fertileText)
            place(blue, x: rightX, y: y, width: rightWidth, anchor: .leading)
            place(mute(T("plant.notContraception")), x: rightX, y: y + 19, width: rightWidth, anchor: .leading)
        }
    }

    @ViewBuilder private var period: some View {
        if layout.labelsPeriodDays {
            ForEach(1..<max(2, model.today), id: \.self) { day in
                if day <= model.periodDays, day < model.today { periodDay(day) }
            }
        } else if model.stage != .period, showsPeriod {
            let x = layout.x + 58
            place(ink(T("legend.period")), x: x, y: periodY - 3, width: width - x - 12, anchor: .leading)
            place(mute(T("plant.from", NoBreak.all(model.start.dayMonthLong))), x: x, y: periodY + 15, width: width - x - 12,
                  anchor: .leading)
        }
    }

    @ViewBuilder private func periodDay(_ day: Int) -> some View {
        let side = PlantDrawing.side(day), y = layout.y(day)
        let anchor: Alignment = side > 0 ? .leading : .trailing
        let flow = model.flows[day - 1]
        place(ink(T("today.fig.period", day)), x: layout.x + side * 54, y: flow == nil ? y : y - 6, width: 120, anchor: anchor)
        if let flow { place(mute(flow.title), x: layout.x + side * 54, y: y + 12, width: 120, anchor: anchor) }
    }
}

/// Dasselbe als Liste, wenn die Schrift sehr groß eingestellt ist: links das Zeichen, rechts die Worte.
struct PlantList: View {
    let model: PlantModel
    let entry: PlantEntry?
    let openEntry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if model.stage == .late {
                row(T("cal.upcoming.anyDay"), T("plant.estimated")) { BloomView(radius: 34, outline: true) }
            } else {
                ForEach(starts, id: \.day) { start in
                    row(NoBreak.all(model.date(start.day).dayMonth), start.word) {
                        BloomView(radius: start.isLikely ? 34 : 22, outline: true)
                    }
                }
            }
            if !model.fertileAhead.isEmpty { fertile(detail: PlantText.fertile(model) + ", " + T("plant.notContraception")) }
            row(T("today.title"), PlantText.todayDetail(model)) { DotView(radius: 17, color: Palette.ink) }
            if let entry {
                Button(action: openEntry) { row(entry.title, entry.text) { LeafView(length: 56) } }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("entry.edit.hint"))
            }
            if model.fertileAhead.isEmpty, !model.fertilePassed.isEmpty {
                fertile(detail: T("plant.estimated") + ", " + T("plant.notContraception"))
            }
            row(T("legend.period"), T("plant.from", NoBreak.all(model.start.dayMonthLong))) { BloomView(radius: 28) }
        }
    }

    private struct Start {
        var day: Int
        var word: String
        var isLikely: Bool
    }

    private var starts: [Start] {
        let span = model.span
        return [span.first, span.expected, span.last].map { day in
            let isLikely = day == span.expected
            let word = day < model.today ? T("plant.passed") : isLikely ? T("plant.likely") : T("plant.possible")
            return Start(day: day, word: word, isLikely: isLikely)
        }
    }

    private func fertile(detail: String) -> some View {
        row(T("legend.fertile.short"), detail) {
            VStack(spacing: 6) {
                DotView(radius: 6)
                DotView(radius: 6)
                DotView(radius: 6)
            }
        }
    }

    private func row<Icon: View>(_ title: String, _ detail: String, @ViewBuilder icon: () -> Icon) -> some View {
        HStack(spacing: 14) {
            icon().frame(width: 72)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
                Text(detail).font(Typo.body).foregroundStyle(Palette.mute)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 88)
        .accessibilityElement(children: .combine)
    }
}
