import SwiftUI
import PhotoCore

/// Leitidee der App: eine feine Skala, die immer etwas Echtes misst. Ein Teilstrich ist genau eine Einheit: ein Tag
/// (Rechnungen, Auftrag, Angebote), ein Meter (kleine Skizze) oder 10 cm (Aufmaß, Bezahlseite). Limette heißt nur:
/// gemessen oder bezahlt; eine laufende Frist ist grau.
enum ScalePen {
    static func tick(_ context: GraphicsContext, x: CGFloat, y: CGFloat, length: CGFloat, color: Color) {
        context.fill(Path(CGRect(x: x - 0.5, y: y, width: 1, height: length)), with: .color(color))
    }

    /// „Heute“ als Kapsel in Knopffarbe, `x` ist die Mitte.
    static func capsule(_ context: GraphicsContext, text: String, in rect: CGRect, size: CGFloat) {
        context.fill(Path(roundedRect: rect, cornerRadius: rect.height / 2), with: .color(Palette.button))
        let label = Text(text).font(.appFixed(size, .semibold)).foregroundColor(Palette.onButton)
        context.draw(label, at: CGPoint(x: rect.midX, y: rect.midY), anchor: .center)
    }

    /// „30.11.“ in der Schreibweise der Sprache.
    static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.defaultDigits).locale(LanguageSettings.shared.locale))
    }

    /// „Heute“ steht wie überall unter der Achse: ein Strich durch die Teilstriche, darunter die Kapsel.
    static func today(_ context: GraphicsContext, x: CGFloat, from top: CGFloat, capsule: CGRect, text: String, size: CGFloat) {
        context.fill(Path(CGRect(x: x - 0.75, y: top, width: 1.5, height: capsule.minY - top)), with: .color(Palette.ink))
        self.capsule(context, text: text, in: capsule, size: size)
    }

    /// Mitte eines Datums, das den Strich von „Heute“ nicht berührt.
    static func beside(_ x: CGFloat, half: CGFloat, line: CGFloat) -> CGFloat {
        guard abs(x - line) < half + 5 else { return x }
        return x < line ? line - half - 5 : line + half + 5
    }

    static func width(_ text: String, size: CGFloat, weight: UIFont.Weight = .regular) -> CGFloat {
        ceil((text as NSString).size(withAttributes: [.font: AppFont.ui(size: size, weight: weight)]).width)
    }
}

/// Maße der Tagesskala, normal und bei sehr großer Schrift.
private struct DayScaleMetrics {
    let isLarge: Bool
    var day: CGFloat { isLarge ? 12 : 10 }
    var firstDay: Int { isLarge ? -12 : -14 }
    var tick: CGFloat { isLarge ? 16 : 10 }
    var bar: CGFloat { isLarge ? 14 : 10 }
    var tallest: CGFloat { 80 }
    /// Namen an den Säulen, je Zeile so hoch.
    var label: CGFloat { isLarge ? 20 : 14 }
    var lane: CGFloat { isLarge ? 26 : 19 }
    var mostLanes: Int { isLarge ? 3 : 4 }
    var date: CGFloat { isLarge ? 24 : 13 }
    var capsuleHeight: CGFloat { isLarge ? 38 : 24 }
    var capsuleText: CGFloat { isLarge ? 26 : 14 }
    func capsuleWidth(_ text: String) -> CGFloat {
        max(isLarge ? 88 : 54, ScalePen.width(text, size: capsuleText, weight: .semibold) + 18)
    }
    func x(_ day: Int) -> CGFloat { 20 + CGFloat(day - firstDay) * self.day }
}

/// Was wo auf der Tagesskala steht: Säulen, ihre Namen und die Höhe der Zeichnung.
private struct DayScaleLayout {
    struct Mark: Identifiable {
        let bar: DayScaleModel.Bar
        /// Mitte der Säule.
        let x: CGFloat
        let height: CGFloat
        let text: String
        let textWidth: CGFloat
        var lane: Int?
        var id: Int { bar.id }
    }

    let metrics: DayScaleMetrics
    let marks: [Mark]
    let lanes: Int

    init(_ model: DayScaleModel, metrics: DayScaleMetrics, hasGhost: Bool, caption: (DayScaleModel.Bar) -> String) {
        self.metrics = metrics
        let dueDays = Set(model.bars.map(\.day)), paidDays = Set(model.received.map(\.day))
        var marks: [Mark] = (model.bars + model.received).map { bar in
            // Am selben Tag etwas fällig und etwas eingegangen: beide Säulen nebeneinander.
            let isShared = bar.isReceived ? dueDays.contains(bar.day) : paidDays.contains(bar.day)
            let shift: CGFloat = isShared ? (metrics.bar / 2 + 0.5) * (bar.isReceived ? 1 : -1) : 0
            let text = caption(bar)
            return Mark(bar: bar, x: metrics.x(bar.day) + shift, height: model.height(of: bar, tallest: metrics.tallest, least: bar.isReceived ? 14 : 10),
                        text: text, textWidth: text.isEmpty ? 0 : ScalePen.width(text, size: metrics.label, weight: .medium))
        }
        let flags = marks.map { DayScaleModel.Flag(x: $0.x, width: $0.textWidth + 5, weight: $0.bar.cents) }
        let places = DayScaleModel.lanes(flags, most: metrics.mostLanes)
        for index in marks.indices where !marks[index].text.isEmpty { marks[index].lane = places[index] }
        self.marks = marks
        lanes = max(hasGhost ? 1 : 0, (marks.compactMap(\.lane).max() ?? -1) + 1)
    }

    /// Unterkante der Säulen; die Teilstriche beginnen 6 darunter.
    var bottom: CGFloat { CGFloat(lanes) * metrics.lane + 6 + metrics.tallest }
    var base: CGFloat { bottom + 6 }
    var dateY: CGFloat { base + metrics.tick + 21 }
    var capsuleY: CGFloat { dateY + metrics.date / 2 + 7 }
    var height: CGFloat { capsuleY + metrics.capsuleHeight + 2 }

    func column(_ mark: Mark) -> CGRect {
        CGRect(x: mark.x - metrics.bar / 2, y: bottom - mark.height, width: metrics.bar, height: mark.height)
    }

    /// Fläche des Namens; `nil`, wenn für ihn kein Platz ist.
    func flag(_ mark: Mark) -> CGRect? {
        mark.lane.map { CGRect(x: mark.x + 5, y: CGFloat(lanes - 1 - $0) * metrics.lane, width: mark.textWidth, height: metrics.lane) }
    }

    /// So breit muss die Zeichnung sein, damit nichts abgeschnitten ist.
    func width(lastDay: Int) -> CGFloat {
        let names = marks.compactMap { flag($0)?.maxX }.max() ?? 0
        return max(metrics.x(lastDay) + (metrics.isLarge ? 70 : 44), names + 12)
    }

    /// Getroffen: zuerst ein Name, sonst die nächste Säule.
    func mark(at point: CGPoint) -> Mark? {
        if let named = marks.first(where: { flag($0)?.insetBy(dx: -4, dy: 0).contains(point) ?? false }) { return named }
        guard let nearest = marks.min(by: { abs($0.x - point.x) < abs($1.x - point.x) }), abs(nearest.x - point.x) <= 26 else { return nil }
        return nearest
    }
}

/// Wann das Geld kommt: je offener Rechnung eine Säule am Fälligkeitstag (rot vor heute) mit dem Namen des Kunden, dazu grün
/// das Geld, das zuletzt eingegangen ist. Läuft rechts aus dem Bild und lässt sich schieben, wenn etwas später fällig ist.
/// Ein Tipp auf Säule oder Namen meldet ihre Rechnungen.
struct DayScale: View {
    let entries: [DayScaleModel.Entry]
    var received: [DayScaleModel.Entry] = []
    let today: Date
    /// Noch keine Rechnung: gestrichelte Säule so viele Tage nach heute.
    var ghostDay: Int?
    /// Was an einer Säule steht.
    var caption: (DayScaleModel.Bar) -> String = { $0.title }
    var onSelect: ([UUID]) -> Void = { _ in }

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var width: CGFloat = 393
    @State private var progress: CGFloat = 0

    var body: some View {
        let metrics = DayScaleMetrics(isLarge: typeSize.isAccessibilitySize)
        let model = DayScaleModel(entries, received: received, today: today, firstDay: metrics.firstDay)
        let layout = DayScaleLayout(model, metrics: metrics, hasGhost: ghostDay != nil, caption: caption)
        let content = max(width, layout.width(lastDay: max(model.lastDueDay, ghostDay ?? 0)))
        ScrollView(.horizontal, showsIndicators: false) {
            DayScaleDrawing(model: model, layout: layout, today: today, ghostDay: ghostDay, progress: reduceMotion ? 1 : progress)
                .frame(width: content, height: layout.height)
                .contentShape(Rectangle())
                .onTapGesture { point in
                    guard let mark = layout.mark(at: point) else { return }
                    Haptics.tick()
                    onSelect(mark.bar.ids)
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(summary(model))
                .accessibilityChildren {
                    ForEach(layout.marks) { mark in
                        Rectangle()
                            .accessibilityLabel(spoken(mark.bar))
                            .accessibilityAddTraits(.isButton)
                            .accessibilityAction { onSelect(mark.bar.ids) }
                    }
                }
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .frame(height: layout.height)
        .opacity(reduceMotion ? Double(progress) : 1)
        .background {
            GeometryReader { proxy in
                Color.clear
                    .onAppear { width = proxy.size.width }
                    .onChange(of: proxy.size.width) { _, new in width = new }
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 0.35)) { progress = 1 } }
    }

    private func summary(_ model: DayScaleModel) -> String {
        if let ghostDay { return T("start.firstInvoice") + ", " + T("more.grid.days", ghostDay) }
        let late = model.bars.filter(\.isOverdue).reduce(0) { $0 + $1.cents }
        var parts = [model.totalCents.euro + " " + T("start.outstanding")]
        if late > 0 { parts.append(T("start.overdueSum", late.euro)) }
        return parts.joined(separator: ", ")
    }

    private func spoken(_ bar: DayScaleModel.Bar) -> String {
        let date = Calendar.current.date(byAdding: .day, value: bar.day, to: today) ?? today
        let day = date.formatted(.dateTime.day().month(.wide).locale(LanguageSettings.shared.locale))
        let when = bar.isReceived ? T("start.paidOn", day) : (bar.isOlder ? T("scale.older") : T("row.dueOn", day))
        return (bar.names + [bar.cents.euro, when]).joined(separator: ", ")
    }
}

private struct DayScaleDrawing: View, Animatable {
    let model: DayScaleModel
    let layout: DayScaleLayout
    let today: Date
    let ghostDay: Int?
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    private var metrics: DayScaleMetrics { layout.metrics }

    var body: some View {
        Canvas { context, size in
            drawRuler(context, size: size)
            if let ghostDay { drawGhost(context, day: ghostDay, size: size) }
            for mark in layout.marks { drawFlag(context, mark) }
            for mark in layout.marks { drawColumn(context, mark) }
            ScalePen.today(context, x: metrics.x(0), from: layout.base, capsule: capsule, text: T("scale.today"), size: metrics.capsuleText)
        }
    }

    private var capsule: CGRect {
        let width = metrics.capsuleWidth(T("scale.today"))
        return CGRect(x: metrics.x(0) - width / 2, y: layout.capsuleY, width: width, height: metrics.capsuleHeight)
    }

    private func date(_ day: Int) -> Date { Calendar.current.date(byAdding: .day, value: day, to: today) ?? today }

    private func drawRuler(_ context: GraphicsContext, size: CGSize) {
        // Grau unterlegt ist die Zeit, in der noch etwas läuft: von heute bis zur letzten Fälligkeit.
        let end = ghostDay ?? model.lastDueDay
        if end > 0 {
            let strip = CGRect(x: metrics.x(0), y: layout.base, width: metrics.x(end) - metrics.x(0), height: metrics.tick)
            context.fill(Path(strip), with: .color(Palette.term))
        }
        var lastLabel: CGFloat = 0
        if let older = model.bars.first(where: \.isOlder) {
            let text = Text(T("scale.older")).font(.appFixed(metrics.date)).foregroundColor(Palette.muted)
            context.draw(text, at: CGPoint(x: 20, y: layout.dateY), anchor: .leading)
            lastLabel = metrics.x(older.day) + ScalePen.width(T("scale.older"), size: metrics.date)
        }
        var day = model.firstDay
        while metrics.x(day) < size.width {
            let isMonday = Calendar.current.component(.weekday, from: date(day)) == 2
            let color = day >= 0 && day <= end && end > 0 ? Palette.tickOnTerm : Palette.tick
            ScalePen.tick(context, x: metrics.x(day), y: layout.base, length: metrics.tick + (isMonday ? 6 : 0), color: color)
            // Ist heute Montag, sagt es schon die Kapsel.
            if isMonday, day != 0 {
                let label = ScalePen.shortDate(date(day))
                let half = ScalePen.width(label, size: metrics.date) / 2
                let x = ScalePen.beside(metrics.x(day), half: half, line: metrics.x(0))
                if x - half >= max(4, lastLabel + 6), x + half <= size.width - 4 {
                    let text = Text(label).font(.appFixed(metrics.date)).monospacedDigit().foregroundColor(Palette.muted)
                    context.draw(text, at: CGPoint(x: x, y: layout.dateY), anchor: .center)
                    lastLabel = x + half
                }
            }
            day += 1
        }
    }

    private func color(_ bar: DayScaleModel.Bar) -> Color {
        bar.isReceived ? Palette.lime : (bar.isOverdue ? Palette.alert : Palette.ink)
    }

    /// Der Name wie eine Fahne: ein feiner Strich von der Säule hinauf, rechts daran der Kunde.
    private func drawFlag(_ context: GraphicsContext, _ mark: DayScaleLayout.Mark) {
        guard let place = layout.flag(mark) else { return }
        var faded = context
        faded.opacity = Double(progress)
        let pole = CGRect(x: mark.x - 0.5, y: place.minY + 3, width: 1, height: layout.bottom - mark.height - place.minY - 3)
        faded.fill(Path(pole), with: .color(Palette.tick))
        let text = Text(mark.text).font(.appFixed(metrics.label, .medium)).foregroundColor(mark.bar.isOverdue ? Palette.alert : Palette.ink)
        faded.draw(text, at: CGPoint(x: place.minX, y: place.midY), anchor: .leading)
    }

    private func drawColumn(_ context: GraphicsContext, _ mark: DayScaleLayout.Mark) {
        var rect = layout.column(mark)
        rect.origin.y += rect.height * (1 - progress)
        rect.size.height *= progress
        context.fill(Path(roundedRect: rect, cornerRadius: min(4, rect.height / 2)), with: .color(color(mark.bar)))
        guard mark.bar.isReceived else { return }
        // Haken in der Säule: Dieses Geld ist da.
        let top = layout.bottom - mark.height
        var check = Path()
        check.move(to: CGPoint(x: mark.x - 3, y: top + 7))
        check.addLine(to: CGPoint(x: mark.x - 0.8, y: top + 9.5))
        check.addLine(to: CGPoint(x: mark.x + 3, y: top + 4.5))
        var faded = context
        faded.opacity = Double(progress)
        faded.stroke(check, with: .color(Palette.onLime), style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
    }

    /// Die erste Rechnung: So viele Tage nach heute käme ihr Geld.
    private func drawGhost(_ context: GraphicsContext, day: Int, size: CGSize) {
        let x = metrics.x(day)
        let rect = CGRect(x: x - metrics.bar / 2, y: layout.bottom - 62, width: metrics.bar, height: 62)
        context.stroke(Path(roundedRect: rect, cornerRadius: 4), with: .color(Palette.faint), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        let title = T("start.firstInvoice")
        let half = ScalePen.width(title, size: metrics.label) / 2
        context.draw(Text(title).font(.appFixed(metrics.label)).foregroundColor(Palette.muted),
                     at: CGPoint(x: max(20 + half, min(x, size.width - 20 - half)), y: rect.minY - metrics.label), anchor: .center)
        guard day >= 7 else { return }
        context.draw(Text(T("more.grid.days", day)).font(.appFixed(metrics.label, .medium)).foregroundColor(Palette.ink),
                     at: CGPoint(x: (metrics.x(0) + x) / 2, y: layout.bottom - metrics.label / 2), anchor: .center)
    }
}

/// Die gemeinsame Zeitachse der wartenden Angebote, einmal über ihren Zeilen: ein Strich je Tag, Montage mit Datum, „Heute“.
struct OfferRuler: View {
    let axis: OfferAxis
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let dateSize: CGFloat = isLarge ? 22 : 13
        let capsuleSize: CGFloat = isLarge ? 24 : 14
        let capsuleY: CGFloat = 16 + dateSize + 14
        Canvas { context, size in
            let now = axis.x(0, width: size.width)
            OfferStrip.drawDays(context, axis: axis, from: axis.first, to: axis.last, y: 0, width: size.width, color: Palette.tick)
            var lastLabel: CGFloat = -10
            for day in axis.first...axis.last where day != 0 {
                let date = Calendar.current.date(byAdding: .day, value: day, to: today) ?? today
                guard Calendar.current.component(.weekday, from: date) == 2 else { continue }
                ScalePen.tick(context, x: axis.x(day, width: size.width), y: 0, length: 16, color: Palette.tick)
                let label = ScalePen.shortDate(date)
                let half = ScalePen.width(label, size: dateSize) / 2
                let inside = min(max(axis.x(day, width: size.width), half), size.width - half)
                let x = ScalePen.beside(inside, half: half, line: now)
                guard x - half >= lastLabel + 8, x + half <= size.width + 0.5 else { continue }
                context.draw(Text(label).font(.appFixed(dateSize)).monospacedDigit().foregroundColor(Palette.muted),
                             at: CGPoint(x: x, y: 20 + dateSize / 2), anchor: .center)
                lastLabel = x + half
            }
            let title = T("scale.today")
            let width = max(54, ScalePen.width(title, size: capsuleSize, weight: .semibold) + 18)
            let left = min(max(0, now - width / 2), size.width - width)
            ScalePen.today(context, x: now, from: 0, capsule: CGRect(x: left, y: capsuleY, width: width, height: capsuleSize + 10),
                           text: title, size: capsuleSize)
        }
        .frame(height: capsuleY + capsuleSize + 12)
        .accessibilityHidden(true)
    }
}

/// Die Gültigkeit eines Angebots auf der gemeinsamen Achse: Striche seit der Ausstellung, gefüllt die Tage, die noch bleiben.
/// Läuft es in den nächsten sieben Tagen ab, ist der Rest schwarz: Da lohnt sich ein Anruf.
struct OfferStrip: View {
    let axis: OfferAxis
    let span: OfferAxis.Span
    let isSoon: Bool

    var body: some View {
        Canvas { context, size in
            Self.drawDays(context, axis: axis, from: span.from, to: span.to, y: 3, width: size.width, color: Palette.tick)
            let now = axis.x(0, width: size.width)
            if span.to > 0 {
                let rest = CGRect(x: now, y: 3, width: axis.x(span.to, width: size.width) - now, height: 10)
                context.fill(Path(rest), with: .color(isSoon ? Palette.button : Palette.term))
                Self.drawDays(context, axis: axis, from: 1, to: span.to, y: 3, width: size.width, color: isSoon ? Palette.onButton : Palette.tickOnTerm)
            }
            context.fill(Path(CGRect(x: now - 0.75, y: 0, width: 1.5, height: 16)), with: .color(Palette.ink))
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }

    /// Ein Strich je Tag; auf einer sehr langen Achse einer je Woche, damit sie zählbar bleiben.
    fileprivate static func drawDays(_ context: GraphicsContext, axis: OfferAxis, from: Int, to: Int, y: CGFloat, width: CGFloat, color: Color) {
        let first = max(from, axis.first), last = min(to, axis.last)
        guard first <= last else { return }
        let isDense = width / CGFloat(axis.last - axis.first) < 3.5
        for day in first...last where !isDense || day % 7 == 0 {
            ScalePen.tick(context, x: axis.x(day, width: width), y: y, length: 10, color: color)
        }
    }
}

/// Ein Auftrag als Maßstab: die ganze Länge ist die Auftragssumme, ein Strich sind 5 %. Limette ist bezahlt, grau (oder rot,
/// wenn überfällig) in Rechnung gestellt, der Rest noch nicht abgerechnet.
struct JobShareScale: View {
    let share: JobShare

    var body: some View {
        Canvas { context, size in
            let width = size.width - 1
            let paid = CGRect(x: 0, y: 0, width: width * share.paid, height: 10)
            let open = CGRect(x: paid.maxX, y: 0, width: width * share.open, height: 10)
            context.fill(Path(paid), with: .color(Palette.lime))
            context.fill(Path(open), with: .color(share.isOverdue ? Palette.alert : Palette.term))
            for index in 0...20 {
                let x = 0.5 + width * CGFloat(index) / 20
                let color = x <= paid.maxX && paid.width > 0 ? Palette.tickOnLime : (x <= open.maxX && open.width > 0 ? Palette.tickOnTerm : Palette.tick)
                ScalePen.tick(context, x: x, y: 0, length: index % 10 == 0 ? 16 : 10, color: color)
            }
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }
}

/// Kleine Skala vor dem Zahlungsziel: so viele Teile wie Tage.
struct TermScale: View {
    let days: Int

    var body: some View {
        let step = min(3, 42 / CGFloat(max(1, days)))
        Canvas { context, size in
            context.fill(Path(CGRect(x: 0, y: 0, width: CGFloat(days) * step + 1, height: 10)), with: .color(Palette.term))
            for index in 0...max(1, days) where step >= 2 || index % 7 == 0 {
                context.fill(Path(CGRect(x: CGFloat(index) * step, y: 0, width: 1, height: index % 7 == 0 ? 16 : 10)), with: .color(Palette.tickOnTerm))
            }
        }
        .frame(width: CGFloat(days) * step + 1, height: 16)
        .accessibilityHidden(true)
    }
}
