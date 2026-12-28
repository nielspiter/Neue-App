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
        // Während der Periode steht „Tag 3“ schon groß darüber; hier zählt, wie stark sie heute ist.
        if model.stage == .period { return (model.flows.indices.contains(model.today - 1) ? model.flows[model.today - 1] : nil)?.title ?? "" }
        return T("today.cycleDay", model.today)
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
    /// Startet das Wachsen. In Ruhe ist immer die fertige Pflanze gezeichnet, auch wenn die Bewegung nie läuft.
    @State private var growth = 0
    /// Nur beim ersten Öffnen nach dem Start der App.
    private static var hasGrown = false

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
        guard !Self.hasGrown else { return }
        Self.hasGrown = true
        if !reduceMotion { growth += 1 }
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
        ZStack(alignment: .topLeading) {
            Canvas { context, _ in PlantDrawing(layout: layout, selected: selected).stem(context) }
                .growsUp(growth, height: layout.height)
            Canvas { context, _ in PlantDrawing(layout: layout, selected: selected).tops(context) }
                .opensLast(growth, zooms: true)
            PlantLabels(layout: layout, width: width, showsStart: showsStart(layout), entryY: entry.map { entryY($0, layout) })
                .opensLast(growth)
        }
        .frame(width: width, height: layout.height, alignment: .topLeading)
    }

    // MARK: Letzter Eintrag

    private func entryY(_ entry: PlantEntry, _ layout: PlantLayout) -> CGFloat {
        entry.day >= model.today ? layout.todayY + PlantLayout.gap : layout.y(entry.day)
    }

    /// „↑ Zyklustag 1“ steht links unten, wo der Zyklus beginnt; hängt der Eintrag so tief, dass er dort stünde, entfällt es.
    private func showsStart(_ layout: PlantLayout) -> Bool {
        guard model.stage != .period else { return false }
        return entry.map { entryY($0, layout) + 78 < layout.y(1) } ?? true
    }

    /// Der Text steht rechtsbündig gleich neben seinem Blatt.
    private func entryButton(_ entry: PlantEntry, _ layout: PlantLayout) -> some View {
        let y = entryY(entry, layout), isLate = model.stage == .late
        return Button(action: openEntry) {
            VStack(alignment: .trailing, spacing: 0) {
                Text(entry.title).font(isLate ? Typo.labelStrong : Typo.label).foregroundStyle(Palette.ink)
                Text(entry.text).font(Typo.label).foregroundStyle(Palette.mute)
                    .lineLimit(3)
            }
            .multilineTextAlignment(.trailing)
            .frame(width: max(80, layout.x - Metrics.gutter - 44), alignment: .topTrailing)
            .frame(minHeight: 44, alignment: .topTrailing)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("entry.edit.hint"))
        .offset(x: Metrics.gutter, y: y - 13)
        .overlay(alignment: .topLeading) {
            Canvas { context, _ in
                context.leaf(CGPoint(x: layout.x - 1, y: y + 3), degrees: 170, length: isLate ? 34 : 28,
                             color: isLate ? Palette.ink : Palette.mute)
            }
                .frame(width: layout.x + 4, height: layout.height)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .opensLast(growth)
    }
}

/// Das Wachsen der Pflanze. Ruhezustand und letzter Wert sind immer 1, also die fertige Zeichnung; nur dazwischen läuft es
/// einmal von 0 an.
private extension View {
    /// Der Stiel von unten nach oben, in der Richtung der Zeit.
    func growsUp(_ trigger: Int, height: CGFloat) -> some View {
        keyframeAnimator(initialValue: Growth(), trigger: trigger) { view, growth in
            view.mask(alignment: .bottom) { Rectangle().frame(height: height * growth.share) }
        } keyframes: { _ in
            KeyframeTrack(\.share) {
                MoveKeyframe(0)
                LinearKeyframe(1, duration: 1.1, timingCurve: .easeInOut)
            }
        }
    }

    /// Danach Umrisse und Worte.
    func opensLast(_ trigger: Int, zooms: Bool = false) -> some View {
        keyframeAnimator(initialValue: Growth(), trigger: trigger) { view, growth in
            view.opacity(growth.share).scaleEffect(zooms ? 0.94 + 0.06 * growth.share : 1)
        } keyframes: { _ in
            KeyframeTrack(\.share) {
                MoveKeyframe(0)
                LinearKeyframe(0, duration: 0.85)
                LinearKeyframe(1, duration: 0.4, timingCurve: .easeOut)
            }
        }
    }
}

private struct Growth {
    var share: CGFloat = 1
}

/// Alles, was gezeichnet wird, ohne Schrift.
private struct PlantDrawing {
    let layout: PlantLayout
    let selected: Int?

    private var model: PlantModel { layout.model }
    private var x: CGFloat { layout.x }

    /// Periodentage abwechselnd rechts und links, Tag 1 rechts. Läuft die Periode, steht heute links (rechts steht das Wort).
    static func side(_ day: Int, _ model: PlantModel) -> CGFloat {
        if model.stage == .period { return (model.today - day).isMultiple(of: 2) ? -1 : 1 }
        return day.isMultiple(of: 2) ? -1 : 1
    }

    static func radius(_ flow: Flow?, _ model: PlantModel) -> CGFloat {
        (flow?.bloomRadius ?? Flow.unknownRadius) * (model.stage == .period ? 1.35 : 1)
    }

    /// Unter „Heute“ liegt Vergangenes: kleiner und blasser als die Tage, die kommen. Während der Periode ist sie das Jetzt;
    /// überfällig bleibt sie kräftig, denn dort kommt nur noch eine Blüte.
    private var isPast: Bool { model.stage != .period && model.stage != .late }

    func stem(_ c: GraphicsContext) {
        c.stem(from: CGPoint(x: x, y: layout.bottom), to: CGPoint(x: x, y: layout.todayY), width: isPast ? 4 : 5,
               color: isPast ? Palette.stemSoft : Palette.stem)
        for top in layout.passed { passed(top, c) }
        for day in 1...max(1, model.periodDays) where day < model.today { period(day, c) }
        shoots(c)
        fertile(c)
        if model.stage == .period, model.today <= model.periodDays { bloomOfToday(c) }
        c.dot(CGPoint(x: x, y: layout.todayY), 11, color: Palette.ink, ring: 3)
        if let selected, selected < model.today || model.fertileAhead.contains(selected) {
            let y = selected < model.today ? layout.y(selected) : layout.aheadY(selected)
            if model.isFertileFocus, model.fertile?.contains(selected) == true {
                c.dot(CGPoint(x: x, y: y), 13, color: Palette.ink)
                number(selected, y, Palette.onInk, c)
            } else {
                c.dot(CGPoint(x: x, y: y), 9, color: Palette.ink, ring: 3)
            }
        }
    }

    /// Fruchtbare Tage als hellblaue Fläche wie im Kalender; beim Kinderwunsch ist Platz für die Ziffern der Tage.
    private func fertile(_ c: GraphicsContext) {
        guard let band = layout.fertileBand else { return }
        c.fertileBand(x: x, from: band.top, to: band.bottom,
                      width: layout.fertileWidth)
        guard model.isFertileFocus else { return }
        for day in model.fertilePassed where layout.hasNumber(day) { number(day, layout.y(day), Palette.ink, c) }
        for day in model.fertileAhead where layout.hasNumber(day) { number(day, layout.aheadY(day), Palette.ink, c) }
    }

    /// Kalendertag als Ziffer in der Fläche.
    private func number(_ day: Int, _ y: CGFloat, _ color: Color, _ c: GraphicsContext) {
        let digits = CycleMath.calendar.component(.day, from: model.date(day))
        c.draw(Text(verbatim: "\(digits)").font(.system(size: 15)).foregroundColor(color), at: CGPoint(x: x, y: y), anchor: .center)
    }

    /// Die Blüte von heute sitzt wie die anderen an einem Zweig, frei neben dem Punkt für heute.
    private func bloomOfToday(_ c: GraphicsContext) {
        let y = layout.todayY, flow = model.flows[model.today - 1], radius = Self.radius(flow, model)
        let distance = 30 + radius * 0.75
        var twig = Path()
        twig.move(to: CGPoint(x: x, y: y + 16))
        twig.addQuadCurve(to: CGPoint(x: x - distance + radius + 1, y: y + 1), control: CGPoint(x: x - 12, y: y + 14))
        c.stem(twig, width: 2.2, color: Palette.stem)
        c.bloom(CGPoint(x: x - distance, y: y), radius, count: flow?.petals, heart: true)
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
                c.stem(p, width: 5, color: model.stage == .late ? Palette.stemSoft : Palette.stem)
            } else {
                let isLeft = top.center.x < x
                p.move(to: CGPoint(x: x, y: fork))
                p.addCurve(to: end, control1: CGPoint(x: x, y: fork - (isLeft ? 42 : 58)),
                           control2: CGPoint(x: end.x, y: fork - (isLeft ? 30 : 32)))
                c.stem(p, width: 3, color: Palette.stem)
            }
        }
    }

    private func period(_ day: Int, _ c: GraphicsContext) {
        let y = layout.y(day), side = Self.side(day, model), radius = Self.radius(model.flows[day - 1], model) * (isPast ? 0.8 : 1)
        var twig = Path()
        twig.move(to: CGPoint(x: x, y: y + 5))
        twig.addQuadCurve(to: CGPoint(x: x + side * 17, y: y - 2), control: CGPoint(x: x + side * 8, y: y + 4))
        c.stem(twig, width: isPast ? 1.8 : 2.2, color: isPast ? Palette.stemSoft : Palette.stem)
        c.bloom(CGPoint(x: x + side * (20 + radius / 2), y: y - 3), radius, color: isPast ? Palette.coralPast : Palette.coral, count: model.flows[day - 1]?.petals,
                heart: model.stage == .period ? true : nil)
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
    let showsStart: Bool
    /// Höhe des letzten Eintrags links am Stiel.
    let entryY: CGFloat?

    private var model: PlantModel { layout.model }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            if model.isFertileFocus { focusLabels } else if model.stage == .late { lateLabels } else { topLabels }
            today
            fertile
            period
            if showsStart, !labelsPeriod { start }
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

    private func mute(_ s: String, size: Font = Typo.label) -> Text { Text(s).font(size).foregroundColor(Palette.mute) }

    private var rightX: CGFloat { layout.x + (model.isFertileFocus ? 28 : 22) }
    /// Bis zum rechten Rand der Seite, nicht des iPhones.
    private var rightWidth: CGFloat { width - rightX - Metrics.gutter }

    /// Kinderwunsch: Die nächste Periode steht klein ganz oben, als Spanne in Worten; links neben der blauen Fläche stehen
    /// ihr erster und ihr letzter Tag mit Monat.
    @ViewBuilder private var focusLabels: some View {
        let right = layout.x - layout.fertileWidth / 2 - 10
        ForEach(layout.fertileEnds(entryY: entryY), id: \.day) { end in
            let date = Text(NoBreak.all(model.date(end.day).dayMonth)).font(Typo.label).foregroundColor(Palette.fertileText)
            place(date, x: right, y: end.y, width: right - Metrics.gutter, anchor: .trailing)
        }
        if let top = layout.tops.first {
            place(ink(PlantText.span(model)), x: rightX, y: top.center.y - 9, width: rightWidth, anchor: .leading)
            place(mute(T("cal.upcoming.start")), x: rightX, y: top.center.y + 10, width: rightWidth, anchor: .leading)
        }
    }

    @ViewBuilder private var topLabels: some View {
        ForEach(layout.tops, id: \.day) { top in
            let word = self.word(top)
            let room = min(130, 2 * min(top.center.x, width - top.center.x) - 2 * Metrics.gutter)
            place(ink(NoBreak.all(model.date(top.day).dayMonth), strong: top.isLikely, size: top.isLikely ? Typo.section : Typo.body),
                  x: top.center.x, y: top.center.y - top.radius - (word == nil ? 14 : 34), width: room, anchor: .center)
            if let word { place(mute(word), x: top.center.x, y: top.center.y - top.radius - 13, width: room, anchor: .center) }
        }
    }

    /// In der Spanne: Tage, die schon ohne Periode vorbei sind, heißen auch so. „möglich“ steht nicht da: Das sagt der
    /// Umriss, und nur der wahrscheinlichste Tag braucht ein Wort.
    private func word(_ top: PlantLayout.Top) -> String? {
        if top.day < model.today { return T("plant.passed") }
        if top.day == model.today { return T("today.rel.today") }
        return top.isLikely ? T("plant.likely") : nil
    }

    @ViewBuilder private var lateLabels: some View {
        if let top = layout.tops.first {
            let x = top.center.x + top.radius + 12
            place(ink(T("cal.upcoming.anyDay")), x: x, y: top.center.y - 9, width: width - x - Metrics.gutter, anchor: .leading)
            place(mute(T("plant.estimated")), x: x, y: top.center.y + 10, width: width - x - Metrics.gutter, anchor: .leading)
        }
        ForEach(layout.passed, id: \.day) { top in
            let isLeft = top.center.x < layout.x
            place(mute(NoBreak.all(model.date(top.day).dayMonth)), x: layout.x + (isLeft ? -54 : 54), y: top.center.y + 1,
                  width: 110, anchor: isLeft ? .trailing : .leading)
        }
    }

    private var today: some View {
        // Ein einziger Text: So werden beide Teile gemeinsam kleiner, und der Zyklustag verliert auf schmalen iPhones nie seine Zahl.
        (Text(T("today.title")).font(Typo.bodyStrong).foregroundColor(Palette.ink) + mute("  " + PlantText.todayDetail(model)))
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(width: max(10, rightWidth), alignment: .leading)
        .position(x: rightX + rightWidth / 2, y: layout.todayY)
    }

    /// Die Zeit läuft nach oben.
    private func arrow(_ size: Font = Typo.label) -> Text { Text(Image(systemName: "arrow.up")).font(size).foregroundColor(Palette.mute) }

    /// Wo der Zyklus beginnt und dass er nach oben wächst, wenn neben den Blüten kein Platz für „Periode, ab …“ ist.
    private var start: some View {
        let right = layout.x - 54
        return place(arrow() + mute(" " + T("today.cycleDay", 1)), x: right, y: layout.y(1), width: right - Metrics.gutter,
                     anchor: .trailing)
    }

    private var periodY: CGFloat { layout.y(min(3, max(1, model.periodDays))) }

    /// Lage der Worte zu vergangenen fruchtbaren Tagen (erste Zeile). Mit den Tagen sind es drei Zeilen; ist zwischen heute
    /// und der obersten Blüte zu wenig Platz, entfallen die Tage, danach das Wort „Periode“ (die Blüten stehen für sich).
    private var fertilePlace: (y: CGFloat, hasDates: Bool)? {
        let days = model.fertilePassed
        guard !model.isFertileFocus, model.fertileAhead.isEmpty, let first = days.first, let last = days.last else { return nil }
        let middle = (layout.y(first) + layout.y(last)) / 2
        let highest = layout.todayY + 34, lowest = layout.y(model.periodDays) - 60
        if lowest >= highest { return (min(max(highest, middle - 19), lowest), true) }
        return (max(highest, min(middle - 6, periodY - 50)), false)
    }

    /// Kinderwunsch: Die Worte stehen neben der Mitte der fruchtbaren Tage und weichen dem Punkt für heute aus.
    private var focusY: CGFloat? {
        guard model.isFertileFocus, let days = model.fertile else { return nil }
        let top = layout.aheadY(days.upperBound), bottom = layout.aheadY(days.lowerBound), middle = (top + bottom) / 2
        guard abs(layout.todayY - middle) < 52 else { return middle }
        return layout.todayY + (layout.todayY >= middle ? -52 : 52)
    }

    private var showsPeriod: Bool { fertilePlace.map { $0.y + ($0.hasDates ? 60 : 44) < periodY } ?? true }

    /// Neben den Blüten steht „Periode, ↑ ab 2. Dez.“.
    private var labelsPeriod: Bool { model.stage != .period && !layout.labelsPeriodDays && showsPeriod }

    private var aheadMiddle: CGFloat? {
        guard let first = model.fertileAhead.first, let last = model.fertileAhead.last else { return nil }
        return (layout.aheadY(first) + layout.aheadY(last)) / 2
    }

    /// Was das Blau heißt, die Tage dazu und der Hinweis, vor und nach dem Fenster gleich.
    @ViewBuilder private var fertile: some View {
        if let middle = focusY ?? aheadMiddle {
            let hasDates = !model.isFertileFocus || layout.fertileEnds(entryY: entryY).isEmpty
            fertileLines(from: middle - (hasDates ? 19 : 10), hasDates: hasDates)
        } else if let spot = fertilePlace {
            fertileLines(from: spot.y, hasDates: spot.hasDates)
        }
    }

    @ViewBuilder private func fertileLines(from y: CGFloat, hasDates: Bool) -> some View {
        let isComing = model.isFertileFocus || !model.fertileAhead.isEmpty
        let blue = Text(T("flower.fertile")).font(isComing ? Typo.labelStrong : Typo.label).foregroundColor(Palette.fertileText)
        place(blue, x: rightX, y: y, width: rightWidth, anchor: .leading)
        if hasDates { place(mute(PlantText.fertile(model)), x: rightX, y: y + 19, width: rightWidth, anchor: .leading) }
        place(mute(T("plant.notContraception")), x: rightX, y: y + (hasDates ? 38 : 19), width: rightWidth, anchor: .leading)
    }

    @ViewBuilder private var period: some View {
        if layout.labelsPeriodDays {
            ForEach(1..<max(2, model.today), id: \.self) { day in
                if day <= model.periodDays, day < model.today { periodDay(day) }
            }
        } else if labelsPeriod {
            let x = layout.x + 58, room = width - x - Metrics.gutter
            let isLate = model.stage == .late
            let size = isLate ? Typo.label : Typo.note
            let title = isLate ? ink(T("legend.period")) : mute(T("legend.period"), size: size)
            let from = mute(" " + T("plant.from", NoBreak.all(model.start.dayMonth)), size: size)
            place(title, x: x, y: periodY - 3, width: room, anchor: .leading)
            place(arrow(size) + from, x: x, y: periodY + (isLate ? 15 : 14), width: room, anchor: .leading)
        }
    }

    @ViewBuilder private func periodDay(_ day: Int) -> some View {
        let side = PlantDrawing.side(day, model), y = layout.y(day)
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
                fertile(detail: PlantText.fertile(model) + ", " + T("plant.estimated") + ", " + T("plant.notContraception"))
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
        row(T("legend.fertile.short").sentenceStart, detail) {
            FertileSign(scale: 1.8)
        }
    }

    private func row<Icon: View>(_ title: String, _ detail: String, @ViewBuilder icon: () -> Icon) -> some View {
        HStack(spacing: 14) {
            icon().frame(width: 72)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(Typo.bodyStrong).foregroundStyle(Palette.ink)
                if !detail.isEmpty { Text(detail).font(Typo.body).foregroundStyle(Palette.mute) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 88)
        .accessibilityElement(children: .combine)
    }
}
