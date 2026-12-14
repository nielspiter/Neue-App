import SwiftUI
import PhotoCore

/// Start „Monat“ – Platz 1 v2 „Leichte Zahl + Tagesstreifen“ (`entwuerfe/bilder/monat-2.jpg`).
struct MonthView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions

    var body: some View {
        NavigationStack {
            let month = store.currentMonth
            let s = store.summary(month)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header(month)
                    restBlock(s)
                    stripBlock(month, perDay: s.perDay)
                    fixedComing
                    today
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) { buttons }
            .mrScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Kopf

    private func header(_ month: BudgetMonth) -> some View {
        let cal = Calendar.current
        let days = month.days().count
        let todayIndex = (cal.dateComponents([.day], from: month.start, to: cal.startOfDay(for: store.now())).day ?? 0) + 1
        return HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.now().monthName).mr(.titleSmall).foregroundStyle(MR.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("month.dayOf", min(max(todayIndex, 1), days), days, store.monthStartDay))
                    .mr(.note).foregroundStyle(MR.mute)
            }
            Spacer()
            NavigationLink {
                ProfileView()
            } label: {
                MRRoundIcon(glyph: .person)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("profile.title"))
        }
    }

    // MARK: Monatsrest

    private func restBlock(_ s: MonthSummary) -> some View {
        let code = store.currency
        return VStack(alignment: .leading, spacing: 12) {
            MRField(T("month.rest"))
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(s.rest.plain)
                    .mr(.big)
                    .foregroundStyle(MR.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(MRCurrency.symbol(code)).mr(.unit).foregroundStyle(MR.sub)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("month.rest") + ": " + s.rest.money(code))
            perDayRow(s)
            Text(T("month.calc", s.income.money(code), s.fixed.money(code), s.spent.money(code)))
                .mr(.note)
                .foregroundStyle(MR.mute)
                .fixedSize(horizontal: false, vertical: true)
            if s.rest < 0 {
                Text(T("month.negative"))
                    .mr(.note)
                    .foregroundStyle(MR.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .mrSurface(radius: MR.radiusSmall)
            }
        }
    }

    private func perDayRow(_ s: MonthSummary) -> some View {
        let pill = MRPerDayPill(amount: s.perDay.money(store.currency), label: T("month.perDay"))
        let days = Text(T("month.forDays", s.daysLeft)).mr(.note).foregroundStyle(MR.mute)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                pill
                days
            }
            VStack(alignment: .leading, spacing: 6) {
                pill
                days
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("month.perDay") + " " + s.perDay.money(store.currency) + ", " + T("month.forDays", s.daysLeft))
    }

    // MARK: Tag für Tag

    private func stripBlock(_ month: BudgetMonth, perDay: Decimal) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                MRField(T("month.strip"))
                Spacer()
                Text(T("month.plan", store.dailyPlan(month).money(store.currency)))
                    .mr(.note).foregroundStyle(MR.mute)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            DayStrip(month: month, perDay: perDay)
        }
    }

    // MARK: Fix kommt noch

    @ViewBuilder
    private var fixedComing: some View {
        let today = Calendar.current.startOfDay(for: store.now())
        let coming = Array(store.fixedDues().filter { !$0.booked && $0.due >= today }.prefix(3))
        VStack(alignment: .leading, spacing: 10) {
            MRField(T("month.fixedComing"))
            if coming.isEmpty {
                Text(T("month.fixedNone")).mr(.note).foregroundStyle(MR.sub)
            } else {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(coming.enumerated()), id: \.element.id) { index, due in
                        if index > 0 {
                            MRVLine().padding(.horizontal, 12)
                        }
                        fixedColumn(due)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func fixedColumn(_ due: FixedDue) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(due.due.dayMonth).mr(.note).foregroundStyle(MR.sub)
            Text(due.cost.name).mr(.bodyStrong).foregroundStyle(MR.ink)
                .lineLimit(2).minimumScaleFactor(0.8)
            Text(due.cost.amount.money(store.currency)).mr(.moneySmall).foregroundStyle(MR.sub)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Heute

    @ViewBuilder
    private var today: some View {
        let list = store.entries(on: store.now())
        VStack(alignment: .leading, spacing: 0) {
            MRField(T("month.today")).padding(.bottom, 4)
            if list.isEmpty {
                Text(T("month.todayNone")).mr(.note).foregroundStyle(MR.sub).padding(.vertical, 12)
                MRRule()
            }
            ForEach(list.prefix(5)) { entry in
                Button { actions.edit(entry) } label: {
                    todayRow(entry)
                }
                .buttonStyle(.plain)
                MRRule()
            }
        }
    }

    private func todayRow(_ entry: Entry) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            (Text(store.title(of: entry)).font(MR.font(.body)).foregroundStyle(MR.ink)
                + Text(verbatim: " · " + detailText(entry)).font(MR.font(.note)).foregroundStyle(MR.mute))
                .lineLimit(1)
            Spacer(minLength: 6)
            Text(entry.amount.signedMoney(store.currency, income: entry.isIncome))
                .mr(.value).foregroundStyle(MR.ink)
                .lineLimit(1)
                .layoutPriority(1)
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }

    /// „Lebensmittel“ oder „Lebensmittel · Bon“.
    private func detailText(_ entry: Entry) -> String {
        switch entry.source {
        case .hand: return entry.category.title
        case .receipt: return entry.category.title + " · " + T("tag.receipt")
        case .fixed: return entry.category.title + " · " + T("tag.fixed")
        }
    }

    // MARK: Knöpfe

    private var buttons: some View {
        HStack(spacing: 12) {
            Button { actions.scan() } label: {
                HStack(spacing: 8) {
                    MRIcon(glyph: .camera, size: 20)
                    Text(T("month.scan")).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
            .buttonStyle(MRButtonStyle(kind: .primary))
            Button { actions.type(false) } label: {
                MRIcon(glyph: .pencil, size: 20)
            }
            .buttonStyle(MRButtonStyle(kind: .round))
            .accessibilityLabel(T("month.type"))
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 14)
        .background(MR.bg)
    }
}

/// Tagesstreifen: eine schmale Säule je Tag (Ecken = halbe Breite). Höhe = Tagesausgabe (Planlinie in halber Höhe):
/// im Plan `bar`, über Plan `over`, heute `ink`; Zukunft als Umriss in Höhe „pro Tag noch“; Heute-Punkt `ac` darunter.
struct DayStrip: View {
    @Environment(BudgetStore.self) private var store
    let month: BudgetMonth
    let perDay: Decimal
    @ScaledMetric(relativeTo: .body) private var height: CGFloat = 64

    var body: some View {
        let cal = Calendar.current
        let days = month.days()
        let byDay = MonthSummary.spendingByDay(month: month, entries: store.entries)
        let plan = store.dailyPlan(month).double
        let spent = days.map { (byDay[$0] ?? 0).double }
        let today = cal.startOfDay(for: store.now())
        let todayIndex = days.firstIndex(of: today)
        VStack(spacing: 6) {
            DayStripCanvas(days: days, spent: spent, plan: plan, perDay: perDay.double, today: today, todayIndex: todayIndex)
                .frame(height: height + 14)
            axis(days: days.count, todayIndex: todayIndex)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("month.strip"))
        .accessibilityValue(T("month.strip.a11y", Decimal(spent.reduce(0, +)).money(store.currency), days.count))
    }

    /// Achse 1. · 7. · 14. · 21. · 28. · letzter Tag; heute in `ink`.
    private func axis(days: Int, todayIndex: Int?) -> some View {
        let todayMark = todayIndex.map { $0 + 1 }
        var marks = [1, 7, 14, 21, 28, days].filter { $0 <= days }.reduce(into: [Int]()) { if !$0.contains($1) { $0.append($1) } }
        if let todayMark, !marks.contains(todayMark) {
            marks = marks.filter { abs($0 - todayMark) > 3 } + [todayMark]
        }
        let shown = marks
        return GeometryReader { geo in
            let n = CGFloat(max(days, 1))
            let slot = geo.size.width / n
            ForEach(shown, id: \.self) { mark in
                let isToday = mark == todayMark
                Text(verbatim: "\(mark).")
                    .mr(isToday ? .captionStrong : .caption)
                    .foregroundStyle(isToday ? MR.ink : MR.mute)
                    .fixedSize()
                    .position(x: min(max(slot * (CGFloat(mark) - 0.5), 8), geo.size.width - 8), y: 7)
            }
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}

/// Zeichnung des Tagesstreifens (eigene Ansicht, damit der Compiler den Ausdruck schnell prüft).
struct DayStripCanvas: View {
    let days: [Date]
    let spent: [Double]
    let plan: Double
    let perDay: Double
    let today: Date
    let todayIndex: Int?

    var body: some View {
        let style = MR
        let ink = style.ink
        let bar = style.bar
        let over = style.over
        let line = style.line
        let sub = style.sub
        let ac = style.ac
        Canvas { ctx, size in
            let chartHeight = max(10, size.height - 14)
            let n = CGFloat(max(days.count, 1))
            let slot = size.width / n
            let w = max(2, min(7, slot * 0.62))
            let maxSpent = spent.max() ?? 1
            let scale = plan > 0 ? plan * 2 : max(maxSpent, 1)
            for (i, day) in days.enumerated() {
                let cx = slot * (CGFloat(i) + 0.5)
                let x = cx - w / 2
                if day > today {
                    // Zukunft: Umriss in Höhe „pro Tag noch“.
                    let h = max(3, chartHeight * CGFloat(min(perDay / scale, 1)))
                    let rect = CGRect(x: x + 0.5, y: chartHeight - h + 0.5, width: w - 1, height: h - 1)
                    ctx.stroke(Path(roundedRect: rect, cornerRadius: (w - 1) / 2), with: .color(line), lineWidth: 1)
                } else {
                    let value = i < spent.count ? spent[i] : 0
                    let h = max(3, chartHeight * CGFloat(min(value / scale, 1)))
                    let rect = CGRect(x: x, y: chartHeight - h, width: w, height: h)
                    let color: Color
                    if i == todayIndex {
                        color = ink
                    } else if plan > 0 && value > plan {
                        color = over
                    } else {
                        color = bar
                    }
                    ctx.fill(Path(roundedRect: rect, cornerRadius: w / 2), with: .color(color))
                }
                if i == todayIndex {
                    let dot = CGRect(x: cx - 2.5, y: chartHeight + 6, width: 5, height: 5)
                    ctx.fill(Path(ellipseIn: dot), with: .color(ac))
                }
            }
            if plan > 0 {
                var planLine = Path()
                planLine.move(to: CGPoint(x: 0, y: chartHeight / 2))
                planLine.addLine(to: CGPoint(x: size.width, y: chartHeight / 2))
                ctx.stroke(planLine, with: .color(sub), style: StrokeStyle(lineWidth: 1, dash: [2, 3]))
            }
        }
    }
}
