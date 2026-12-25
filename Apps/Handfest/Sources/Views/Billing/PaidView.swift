import SwiftUI
import PhotoCore

/// Der beste Moment: „… hat bezahlt.“ Die Säule der Rechnung springt auf der Tagesskala vom Fälligkeitstag zum Zahltag.
/// Darunter steht ehrlich, was noch offen ist.
struct PaidView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let moment: PaidMoment

    var body: some View {
        let doc = store.document(moment.id)
        FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title(doc))
                        .font(.app(.largeTitle, .semibold))
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    BigAmount(text: moment.cents.euro).padding(.top, 10)
                    if let doc {
                        Text(doc.kind.title + " " + doc.number).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                    }
                }
                .padding(.horizontal, 20)
                PaidHop(due: doc?.dueDate, moment: moment, open: store.outstandingEntries, today: store.today)
                    .padding(.top, 24)
                stillOpen.padding(.horizontal, 20).padding(.top, 20)
            }
            .padding(.top, 40)
        } footer: {
            VStack(spacing: 2) {
                Button(T("common.done")) { close() }.buttonStyle(InkPillStyle())
                if let doc {
                    Button(T("paid.show")) {
                        navigator.paid = nil
                        navigator.open(doc)
                    }
                    .buttonStyle(QuietButtonStyle())
                }
            }
        }
        .coversStatusBar()
    }

    private func close() {
        navigator.closeAll()
        navigator.tab = "invoices"
    }

    private func title(_ doc: BillingDocument?) -> String {
        guard let name = doc?.customer.name, !name.isEmpty else { return T("paid.title.plain") }
        return T("paid.title", name)
    }

    @ViewBuilder
    private var stillOpen: some View {
        let open = store.outstandingInvoices
        VStack(spacing: 0) {
            Hairline()
            if open.isEmpty {
                Text(T("start.allPaid"))
                    .font(.app(.body, .medium))
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, minHeight: 63, alignment: .leading)
            } else {
                LedgerRow(title: T("paid.stillOpen"), subtitle: Self.countText(open.count, late: store.invoices(in: .overdue).count),
                          amount: open.reduce(0) { $0 + $1.totals.dueCents }.euro, showsDivider: false)
                    .accessibilityElement(children: .combine)
            }
            Hairline()
        }
    }

    static func countText(_ count: Int, late: Int) -> String {
        if count == 1 { return late == 0 ? T("paid.open.one") : T("paid.open.oneLate") }
        if late > 0 { return T("paid.open.some", count, late) }
        return count == 2 ? T("paid.open.both") : T("paid.open.all", count)
    }
}

/// Der Sprung als Zeichnung: gestrichelt der Fälligkeitstag, Limette das eingegangene Geld, daneben, was noch kommt.
private struct PaidHop: View {
    let due: Date?
    let moment: PaidMoment
    let open: [DayScaleModel.Entry]
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hop: CGFloat = 0
    @State private var check: CGFloat = 0

    var body: some View {
        let model = PaidHopModel(due: due, paid: moment.date)
        PaidHopDrawing(model: model, cents: moment.cents, paidDay: moment.date, dueDay: due, open: open,
                       isToday: today.days(to: moment.date) == 0, isLarge: typeSize.isAccessibilitySize,
                       hop: reduceMotion ? 1 : hop, check: reduceMotion ? 1 : check)
            .frame(height: typeSize.isAccessibilitySize ? 288 : 272)
            .opacity(reduceMotion ? Double(check) : 1)
            .accessibilityElement()
            .accessibilityLabel(model.text)
            .task { await play() }
    }

    @MainActor
    private func play() async {
        guard !reduceMotion else {
            withAnimation(.easeOut(duration: 0.25)) { check = 1 }
            Haptics.success()
            return
        }
        try? await Task.sleep(for: .seconds(0.35))
        withAnimation(.easeInOut(duration: 0.5)) { hop = 1 }
        try? await Task.sleep(for: .seconds(0.5))
        withAnimation(.easeOut(duration: 0.25)) { check = 1 }
        Haptics.success()
    }
}

private struct PaidHopDrawing: View, Animatable {
    let model: PaidHopModel
    let cents: Int
    let paidDay: Date
    let dueDay: Date?
    let open: [DayScaleModel.Entry]
    let isToday: Bool
    let isLarge: Bool
    var hop: CGFloat
    var check: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(hop, check) }
        set {
            hop = newValue.first
            check = newValue.second
        }
    }

    private static let base: CGFloat = 208
    private static let tick: CGFloat = 10
    private static let paidX: CGFloat = 174
    private static let bottom: CGFloat = base - 6
    private var labelSize: CGFloat { isLarge ? 21 : 14 }
    private var dateSize: CGFloat { isLarge ? 19 : 13 }
    private func x(_ day: Int) -> CGFloat { Self.paidX + CGFloat(day) * 14 }

    /// Offene Rechnungen, gezählt ab dem Zahltag; was links nicht mehr aufs Bild passt, bleibt weg.
    private var others: DayScaleModel {
        let shown = open.filter { entry in entry.due.map { paidDay.days(to: $0) > -11 } ?? true }
        return DayScaleModel(shown, today: paidDay, firstDay: -11)
    }

    private func height(_ cents: Int, of largest: Int) -> CGFloat { max(10, CGFloat(cents) / CGFloat(max(1, largest)) * 104) }

    var body: some View {
        Canvas { context, size in
            let others = self.others
            let largest = max(cents, others.bars.map(\.cents).max() ?? 0)
            let column = height(cents, of: largest)
            drawRuler(context, size: size, end: others.lastDueDay)
            drawOthers(context, others, largest: largest, column: column)
            if model.late != 0 { drawOrigin(context, column: column) }
            drawPaid(context, column: column)
            drawText(context, size: size, column: column)
            drawCapsule(context)
        }
    }

    private func drawRuler(_ context: GraphicsContext, size: CGSize, end: Int) {
        if end > 0 {
            context.fill(Path(CGRect(x: x(0), y: Self.base, width: x(end) - x(0), height: Self.tick)), with: .color(Palette.term))
        }
        let first = -Int((Self.paidX - 6) / 14)
        let last = Int((size.width - Self.paidX) / 14)
        // Gestaucht: In der Mitte zwischen beiden Tagen fehlt ein Stück, dort steht „⋯“.
        let gap = model.isSqueezed ? model.originDay / 2 : nil
        for day in first...max(first, last) {
            if let gap, abs(day - gap) <= 1 { continue }
            let date = Calendar.current.date(byAdding: .day, value: day, to: paidDay) ?? paidDay
            // Jenseits der Lücke gelten andere Tage; dort nur gleichmäßige Striche.
            let isMonday = gap == nil && Calendar.current.component(.weekday, from: date) == 2
            let color = day >= 0 && day <= end && end > 0 ? Palette.tickOnTerm : Palette.tick
            // Ein langer Strich trägt immer sein Datum: ein Montag, der Platz hat, oder der Fälligkeitstag.
            let isNamed = isMonday && drawDate(context, ScalePen.shortDate(date), day: day, size: size)
            let isOrigin = model.late != 0 && day == model.originDay
            ScalePen.tick(context, x: x(day), y: Self.base, length: Self.tick + (isNamed || isOrigin ? 6 : 0), color: color)
        }
        if let gap {
            context.draw(Text(verbatim: "⋯").font(.appFixed(16)).foregroundColor(Palette.muted), at: CGPoint(x: x(gap), y: Self.base + 5), anchor: .center)
        }
    }

    /// Unter den Daten, damit kein Montag neben „Heute“ fehlt.
    private var capsule: CGRect {
        let text = isToday ? T("scale.today") : ScalePen.shortDate(paidDay)
        let width = max(54, ScalePen.width(text, size: labelSize, weight: .semibold) + 18)
        return CGRect(x: Self.paidX - width / 2, y: dateY + dateSize / 2 + 7, width: width, height: isLarge ? 32 : 24)
    }

    private var dateY: CGFloat { Self.base + Self.tick + 9 + dateSize / 2 }

    /// Platz eines Datums unter der Achse, neben dem Strich des Zahltags.
    private func dateRect(_ text: String, day: Int) -> CGRect {
        let width = ScalePen.width(text, size: dateSize)
        let middle = ScalePen.beside(x(day), half: width / 2, line: Self.paidX)
        return CGRect(x: max(6, middle - width / 2), y: dateY - dateSize / 2, width: width, height: dateSize)
    }

    private var originLabel: CGRect {
        guard model.late != 0, let dueDay else { return .null }
        return dateRect(ScalePen.shortDate(dueDay), day: model.originDay)
    }

    /// Schreibt das Datum, wenn dafür Platz ist.
    private func drawDate(_ context: GraphicsContext, _ text: String, day: Int, size: CGSize) -> Bool {
        let rect = dateRect(text, day: day)
        // Heute steht schon in der Kapsel, der Fälligkeitstag schon an seiner Säule.
        guard day != 0, rect.maxX < size.width - 4, !rect.insetBy(dx: -6, dy: 0).intersects(originLabel) else { return false }
        guard x(day) - rect.width / 2 > 4 else { return false }
        context.draw(Text(text).font(.appFixed(dateSize)).foregroundColor(Palette.muted), at: CGPoint(x: rect.midX, y: rect.midY), anchor: .center)
        return true
    }

    private func drawCapsule(_ context: GraphicsContext) {
        ScalePen.today(context, x: Self.paidX, from: Self.base, capsule: capsule,
                       text: isToday ? T("scale.today") : ScalePen.shortDate(paidDay), size: labelSize)
    }

    private func drawOthers(_ context: GraphicsContext, _ others: DayScaleModel, largest: Int, column: CGFloat) {
        var rects: [CGRect] = []
        for bar in others.bars {
            let tall = height(bar.cents, of: largest)
            let rect = CGRect(x: x(bar.day) - 7, y: Self.bottom - tall, width: 14, height: tall)
            // Am Zahltag selbst fällig: Die Säule stünde hinter dem eingegangenen Geld; ihr Betrag steht unten in der Zeile.
            if bar.day != 0 {
                context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(bar.isOverdue ? Palette.alert : Palette.ink))
            }
            let width = ScalePen.width(bar.cents.wholeEuro, size: labelSize, weight: .medium)
            rects.append(CGRect(x: rect.midX - width / 2, y: rect.minY - labelSize - 5, width: width, height: labelSize + 3))
        }
        let fixed = CGRect(x: Self.paidX - 14, y: Self.bottom - column - 30, width: 28, height: column + 30)
        let labels = DayScaleModel.labels(rects, cents: others.bars.map(\.cents), fixed: fixed, raises: false)
        for (bar, place) in zip(others.bars, labels) where bar.day != 0 {
            guard let place else { continue }
            let text = Text(bar.cents.wholeEuro).font(.appFixed(labelSize, .medium)).foregroundColor(bar.isOverdue ? Palette.alert : Palette.ink)
            context.draw(text, at: CGPoint(x: place.midX, y: place.midY), anchor: .center)
        }
    }

    private func drawOrigin(_ context: GraphicsContext, column: CGFloat) {
        let rect = CGRect(x: x(model.originDay) - 10, y: Self.bottom - column, width: 20, height: column)
        context.stroke(Path(roundedRect: rect, cornerRadius: 6), with: .color(Palette.faint), style: StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
        guard let dueDay else { return }
        context.draw(Text(ScalePen.shortDate(dueDay)).font(.appFixed(dateSize)).foregroundColor(Palette.muted),
                     at: CGPoint(x: originLabel.midX, y: originLabel.midY), anchor: .center)
    }

    private func drawPaid(_ context: GraphicsContext, column: CGFloat) {
        let start = model.late == 0 ? Self.paidX : x(model.originDay)
        let position = start + (Self.paidX - start) * hop
        let lift = model.late == 0 ? 0 : 4 * 34 * hop * (1 - hop)
        let rect = CGRect(x: position - 10, y: Self.bottom - column - lift, width: 20, height: column)
        let color = hop >= 1 ? Palette.lime : (model.late > 0 ? Palette.alert : Palette.ink)
        context.fill(Path(roundedRect: rect, cornerRadius: 6), with: .color(color))
        var mark = Path()
        let y = Self.bottom - column - 14
        mark.move(to: CGPoint(x: Self.paidX - 7, y: y))
        mark.addLine(to: CGPoint(x: Self.paidX - 2, y: y + 5))
        mark.addLine(to: CGPoint(x: Self.paidX + 8, y: y - 6))
        context.stroke(mark.trimmedPath(from: 0, to: check), with: .color(Palette.ink), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
    }

    /// Der Bogen vom Fälligkeitstag zum Zahltag mit offener Spitze, darüber wie viele Tage dazwischen liegen.
    private func drawText(_ context: GraphicsContext, size: CGSize, column: CGFloat) {
        let top = Self.bottom - column
        var middle = Self.paidX
        var y = top - 38
        if model.late != 0 {
            let from = CGPoint(x: x(model.originDay), y: top - 8)
            // Die Spitze endet deutlich über dem Haken auf der Säule.
            let to = CGPoint(x: Self.paidX, y: top - 36)
            let control = CGPoint(x: (from.x + to.x) / 2, y: top - 78)
            var arc = Path()
            arc.move(to: from)
            arc.addQuadCurve(to: to, control: control)
            context.stroke(arc.trimmedPath(from: 0, to: hop), with: .color(Palette.ink), style: StrokeStyle(lineWidth: 1.7, lineCap: .round))
            if hop >= 1 { drawTip(context, at: to, from: control) }
            middle = control.x
            y = top - 67
        }
        let width = ScalePen.width(model.text, size: labelSize + 1)
        middle = min(max(middle, 20 + width / 2), max(20 + width / 2, size.width - 20 - width / 2))
        let text = Text(model.text).font(.appFixed(labelSize + 1)).foregroundColor(Palette.muted)
        context.draw(text, at: CGPoint(x: middle, y: max(labelSize * 0.7, y)), anchor: .center)
    }

    private func drawTip(_ context: GraphicsContext, at end: CGPoint, from control: CGPoint) {
        let angle = atan2(end.y - control.y, end.x - control.x)
        var tip = Path()
        for side in [CGFloat.pi * 0.8, -CGFloat.pi * 0.8] {
            tip.move(to: end)
            tip.addLine(to: CGPoint(x: end.x + cos(angle + side) * 9, y: end.y + sin(angle + side) * 9))
        }
        context.stroke(tip, with: .color(Palette.ink), style: StrokeStyle(lineWidth: 1.7, lineCap: .round))
    }
}
