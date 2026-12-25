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

    /// „Heute“ unter der Achse (Seite „… hat bezahlt.“, wo über ihr Pfeil und Haken stehen): Strich durch die Teilstriche, darunter die Kapsel.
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
    var day: CGFloat { isLarge ? 14 : 10 }
    var firstDay: Int { isLarge ? -12 : -14 }
    var height: CGFloat { isLarge ? 204 : 150 }
    /// Oberkante der Teilstriche.
    var base: CGFloat { isLarge ? 150 : 112 }
    var tick: CGFloat { isLarge ? 16 : 10 }
    var bar: CGFloat { isLarge ? 16 : 12 }
    var label: CGFloat { isLarge ? 25 : 14 }
    var date: CGFloat { isLarge ? 24 : 13 }
    var capsuleHeight: CGFloat { isLarge ? 38 : 24 }
    var capsuleText: CGFloat { isLarge ? 26 : 14 }
    func capsuleWidth(_ text: String) -> CGFloat {
        max(isLarge ? 88 : 54, ScalePen.width(text, size: capsuleText, weight: .semibold) + 18)
    }
    func x(_ day: Int) -> CGFloat { 20 + CGFloat(day - firstDay) * self.day }
}

/// Wann das Geld kommt: je offener Rechnung eine Säule am Fälligkeitstag, rot vor heute. Läuft rechts aus dem Bild und
/// lässt sich schieben, wenn etwas später fällig ist. Über jeder Säule steht ihr Betrag; wer es ist, sagt die Zeile, zu der
/// ein Tipp auf die Säule führt.
struct DayScale: View {
    let entries: [DayScaleModel.Entry]
    let today: Date
    /// Noch keine Rechnung: gestrichelte Säule so viele Tage nach heute.
    var ghostDay: Int?
    var onSelect: ([UUID]) -> Void = { _ in }

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var width: CGFloat = 393
    @State private var progress: CGFloat = 0

    var body: some View {
        let metrics = DayScaleMetrics(isLarge: typeSize.isAccessibilitySize)
        let model = DayScaleModel(entries, today: today, firstDay: metrics.firstDay)
        let content = max(width, metrics.x(max(model.lastDueDay, ghostDay ?? 0)) + (metrics.isLarge ? 70 : 44))
        ScrollView(.horizontal, showsIndicators: false) {
            DayScaleDrawing(model: model, metrics: metrics, today: today, ghostDay: ghostDay, progress: reduceMotion ? 1 : progress)
                .frame(width: content, height: metrics.height)
                .contentShape(Rectangle())
                .onTapGesture { point in select(at: point.x, model: model, metrics: metrics) }
                .accessibilityElement(children: .contain)
                .accessibilityLabel(summary(model))
                .accessibilityChildren {
                    ForEach(model.bars) { bar in
                        Rectangle()
                            .accessibilityLabel(spoken(bar))
                            .accessibilityAddTraits(.isButton)
                            .accessibilityAction { onSelect(bar.ids) }
                    }
                }
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .frame(height: metrics.height)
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

    private func select(at x: CGFloat, model: DayScaleModel, metrics: DayScaleMetrics) {
        let distance = { (bar: DayScaleModel.Bar) -> CGFloat in abs(metrics.x(bar.day) - x) }
        guard let nearest = model.bars.min(by: { distance($0) < distance($1) }), abs(metrics.x(nearest.day) - x) <= 26 else { return }
        Haptics.tick()
        onSelect(nearest.ids)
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
        return (bar.names + [bar.cents.euro, bar.isOlder ? T("scale.older") : T("row.dueOn", day)]).joined(separator: ", ")
    }
}

private struct DayScaleDrawing: View, Animatable {
    let model: DayScaleModel
    let metrics: DayScaleMetrics
    let today: Date
    let ghostDay: Int?
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            drawRuler(context, size: size)
            if let ghostDay { drawGhost(context, day: ghostDay, size: size) }
            drawBars(context)
            drawToday(context)
        }
    }

    private func date(_ day: Int) -> Date { Calendar.current.date(byAdding: .day, value: day, to: today) ?? today }

    private func drawRuler(_ context: GraphicsContext, size: CGSize) {
        // Grau unterlegt ist die Zeit, in der noch etwas läuft: von heute bis zur letzten Fälligkeit.
        let end = ghostDay ?? model.lastDueDay
        if end > 0 {
            let strip = CGRect(x: metrics.x(0), y: metrics.base, width: metrics.x(end) - metrics.x(0), height: metrics.tick)
            context.fill(Path(strip), with: .color(Palette.term))
        }
        var lastLabel: CGFloat = 0
        if let older = model.bars.first(where: \.isOlder) {
            let text = Text(T("scale.older")).font(.appFixed(metrics.date)).foregroundColor(Palette.muted)
            context.draw(text, at: CGPoint(x: 20, y: metrics.base + metrics.tick + 21), anchor: .leading)
            lastLabel = metrics.x(older.day) + ScalePen.width(T("scale.older"), size: metrics.date)
        }
        var day = model.firstDay
        while metrics.x(day) < size.width {
            let x = metrics.x(day)
            let isMonday = Calendar.current.component(.weekday, from: date(day)) == 2
            let color = day >= 0 && day <= end && end > 0 ? Palette.tickOnTerm : Palette.tick
            var isNamed = false
            if isMonday {
                let label = ScalePen.shortDate(date(day))
                let half = ScalePen.width(label, size: metrics.date) / 2
                if x - half >= max(4, lastLabel + 6), x + half <= size.width - 4 {
                    let text = Text(label).font(.appFixed(metrics.date)).monospacedDigit().foregroundColor(Palette.muted)
                    context.draw(text, at: CGPoint(x: x, y: metrics.base + metrics.tick + 21), anchor: .center)
                    lastLabel = x + half
                    isNamed = true
                }
            }
            // Ein langer Strich trägt immer sein Datum.
            ScalePen.tick(context, x: x, y: metrics.base, length: metrics.tick + (isNamed ? 6 : 0), color: color)
            day += 1
        }
    }

    private func drawToday(_ context: GraphicsContext) {
        let x = metrics.x(0)
        let line = CGRect(x: x - 0.75, y: 18, width: 1.5, height: metrics.base + metrics.tick - 18)
        context.fill(Path(line), with: .color(Palette.ink))
        ScalePen.capsule(context, text: T("scale.today"), in: capsule, size: metrics.capsuleText)
    }

    private var capsule: CGRect {
        let width = metrics.capsuleWidth(T("scale.today"))
        return CGRect(x: metrics.x(0) - width / 2, y: 0, width: width, height: metrics.capsuleHeight)
    }

    private func drawBars(_ context: GraphicsContext) {
        let bottom = metrics.base - 6
        let line = metrics.label + 3
        var rects: [CGRect] = []
        var bars: [CGRect] = []
        for bar in model.bars {
            let height = model.height(of: bar, tallest: 72)
            let rect = CGRect(x: metrics.x(bar.day) - metrics.bar / 2, y: bottom - height, width: metrics.bar, height: height)
            bars.append(rect)
            let width = ScalePen.width(bar.cents.wholeEuro, size: metrics.label, weight: .medium)
            rects.append(CGRect(x: max(6, rect.midX - width / 2), y: rect.minY - line - 2, width: width, height: line))
        }
        let labels = DayScaleModel.labels(rects, cents: model.bars.map(\.cents), fixed: capsule, raises: metrics.isLarge)
        for (index, bar) in model.bars.enumerated() {
            let color = bar.isOverdue ? Palette.alert : Palette.ink
            var rect = bars[index]
            rect.origin.y += rect.height * (1 - progress)
            rect.size.height *= progress
            context.fill(Path(roundedRect: rect, cornerRadius: min(4, rect.height / 2)), with: .color(color))
            if let place = labels[index] {
                var faded = context
                faded.opacity = Double(progress)
                let text = Text(bar.cents.wholeEuro).font(.appFixed(metrics.label, .medium)).monospacedDigit().foregroundColor(color)
                faded.draw(text, at: CGPoint(x: place.midX, y: place.midY), anchor: .center)
            }
        }
    }

    /// Die erste Rechnung: So viele Tage nach heute käme ihr Geld.
    private func drawGhost(_ context: GraphicsContext, day: Int, size: CGSize) {
        let x = metrics.x(day)
        let bottom = metrics.base - 6
        let rect = CGRect(x: x - metrics.bar / 2, y: bottom - 62, width: metrics.bar, height: 62)
        context.stroke(Path(roundedRect: rect, cornerRadius: 4), with: .color(Palette.faint), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        let title = T("start.firstInvoice")
        let half = ScalePen.width(title, size: metrics.label) / 2
        // Neben dem Strich von „Heute“ und ganz im Bild.
        let middle = max(metrics.x(0) + 8 + half, min(x, size.width - 20 - half))
        context.draw(Text(title).font(.appFixed(metrics.label)).foregroundColor(Palette.muted),
                     at: CGPoint(x: middle, y: rect.minY - metrics.label), anchor: .center)
        guard day >= 7 else { return }
        context.draw(Text(T("more.grid.days", day)).font(.appFixed(metrics.label, .medium)).foregroundColor(Palette.ink),
                     at: CGPoint(x: (metrics.x(0) + x) / 2, y: bottom - metrics.label / 2), anchor: .center)
    }
}

/// Die gemeinsame Zeitachse der wartenden Angebote, einmal über ihren Zeilen: „Heute“ wie auf der Tagesskala darüber, ein
/// Strich je Tag, Montage mit Datum.
struct OfferRuler: View {
    let axis: OfferAxis
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    /// So weit ragt die Zeichnung in den Seitenrand, damit auch das erste Datum unter seinem Strich steht.
    private static let bleed: CGFloat = 16

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let dateSize: CGFloat = isLarge ? 22 : 13
        let capsuleSize: CGFloat = isLarge ? 24 : 14
        let capsuleHeight = capsuleSize + 10
        let base = capsuleHeight + 8
        Canvas { canvas, size in
            var context = canvas
            context.translateBy(x: Self.bleed, y: 0)
            let width = size.width - 2 * Self.bleed
            OfferStrip.drawDays(context, axis: axis, from: axis.first, to: axis.last, y: base, width: width, color: Palette.tick)
            for mark in dates(width: width, size: dateSize) {
                ScalePen.tick(context, x: mark.tick, y: base, length: 16, color: Palette.tick)
                context.draw(Text(mark.text).font(.appFixed(dateSize)).monospacedDigit().foregroundColor(Palette.muted),
                             at: CGPoint(x: mark.middle, y: base + 20 + dateSize / 2), anchor: .center)
            }
            let now = axis.x(0, width: width)
            let title = T("scale.today")
            let capsuleWidth = max(54, ScalePen.width(title, size: capsuleSize, weight: .semibold) + 18)
            let left = min(max(0, now - capsuleWidth / 2), width - capsuleWidth)
            context.fill(Path(CGRect(x: now - 0.75, y: capsuleHeight, width: 1.5, height: base + 10 - capsuleHeight)), with: .color(Palette.ink))
            ScalePen.capsule(context, text: title, in: CGRect(x: left, y: 0, width: capsuleWidth, height: capsuleHeight), size: capsuleSize)
        }
        .padding(.horizontal, -Self.bleed)
        .frame(height: base + 20 + dateSize + 4)
        .accessibilityHidden(true)
    }

    private struct DateMark {
        let text: String
        let tick: CGFloat
        let middle: CGFloat
    }

    /// Montage mit Datum. Wo keins mehr hinpasst, bleibt auch der Strich kurz: Ein langer Strich trägt immer sein Datum.
    private func dates(width: CGFloat, size: CGFloat) -> [DateMark] {
        var marks: [DateMark] = []
        var lastLabel = -CGFloat.infinity
        for day in axis.first...axis.last {
            let date = Calendar.current.date(byAdding: .day, value: day, to: today) ?? today
            guard Calendar.current.component(.weekday, from: date) == 2 else { continue }
            let text = ScalePen.shortDate(date)
            let half = ScalePen.width(text, size: size) / 2
            let tick = axis.x(day, width: width)
            let middle = min(max(tick, half - Self.bleed), width + Self.bleed - half)
            guard middle - half >= lastLabel + 6 else { continue }
            marks.append(DateMark(text: text, tick: tick, middle: middle))
            lastLabel = middle + half
        }
        return marks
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
