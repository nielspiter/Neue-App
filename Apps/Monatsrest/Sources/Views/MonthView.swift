import SwiftUI
import PhotoCore

/// Start „Monat“ – Platz 1 Variante 2 „Monatsrest + Tagesstreifen“ (`entwuerfe/bilder/monat-2.jpg`).
struct MonthView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions

    var body: some View {
        NavigationStack {
            let month = store.currentMonth
            let s = store.summary(month)
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header(month)
                    restBlock(s)
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            MRField(T("month.strip"))
                            Spacer()
                            Text(T("month.plan", store.dailyPlan(month).money(store.currency)))
                                .mr(.moneySmall).foregroundStyle(MR.sub)
                        }
                        DayStrip(month: month, perDay: s.perDay)
                    }
                    fixedComing
                    today
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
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
                Text(store.now().monthName).mr(.title).foregroundStyle(MR.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(T("month.dayOf", min(max(todayIndex, 1), days), days, store.monthStartDay))
                    .mr(.note).foregroundStyle(MR.sub)
            }
            Spacer()
            NavigationLink {
                ProfileView()
            } label: {
                MRIcon(glyph: .person, size: 22)
                    .foregroundStyle(MR.ink)
                    .frame(width: 40, height: 40)
                    .mrFrame()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("profile.title"))
        }
    }

    // MARK: Monatsrest

    private func restBlock(_ s: MonthSummary) -> some View {
        let code = store.currency
        return VStack(alignment: .leading, spacing: 10) {
            MRField(T("month.rest"))
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(s.rest.plain)
                    .mr(.big)
                    .foregroundStyle(MR.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(MRCurrency.symbol(code)).mr(.figure).foregroundStyle(MR.ink)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("month.rest") + ": " + s.rest.money(code))
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 10) { perDayLabel; perDayBoxes(s) }
                VStack(alignment: .leading, spacing: 8) { perDayLabel; perDayBoxes(s) }
            }
            Text(T("month.calc", s.income.money(code), s.fixed.money(code), s.spent.money(code)))
                .mr(.moneySmall)
                .foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            if s.rest < 0 {
                Text(T("month.negative"))
                    .mr(.note)
                    .foregroundStyle(MR.ink)
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(MR.tint)
                    .mrFrame(color: MR.hair, width: 1)
            }
        }
    }

    private var perDayLabel: some View {
        Text(T("month.perDay")).mr(.bodyBold).foregroundStyle(MR.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 80, alignment: .leading)
    }

    private func perDayBoxes(_ s: MonthSummary) -> some View {
        HStack(alignment: .center, spacing: 8) {
            DigitBoxes(text: s.perDay.plain)
            Text(MRCurrency.symbol(store.currency)).mr(.figure).foregroundStyle(MR.ink)
            Text(T("month.forDays", s.daysLeft)).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("month.perDay") + " " + s.perDay.money(store.currency) + ", " + T("month.forDays", s.daysLeft))
    }

    // MARK: Fix kommt noch

    @ViewBuilder
    private var fixedComing: some View {
        let today = Calendar.current.startOfDay(for: store.now())
        let coming = store.fixedDues().filter { !$0.booked && $0.due >= today }.prefix(3)
        VStack(alignment: .leading, spacing: 10) {
            MRField(T("month.fixedComing"))
            if coming.isEmpty {
                Text(T("month.fixedNone")).mr(.note).foregroundStyle(MR.sub)
            } else {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(Array(coming)) { due in
                        HStack(spacing: 10) {
                            MRVLine()
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: "\(due.due.dayNumber).").mr(.moneyLarge).foregroundStyle(MR.ink)
                                Text(due.cost.name).mr(.bodyBold).foregroundStyle(MR.ink)
                                    .lineLimit(2).minimumScaleFactor(0.8)
                                Text(due.cost.amount.money(store.currency)).mr(.moneySmall).foregroundStyle(MR.sub)
                            }
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityElement(children: .combine)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Heute

    @ViewBuilder
    private var today: some View {
        let list = store.entries(on: store.now())
        VStack(alignment: .leading, spacing: 0) {
            MRField(T("month.today")).padding(.bottom, 6)
            if list.isEmpty {
                Text(T("month.todayNone")).mr(.note).foregroundStyle(MR.sub).padding(.vertical, 10)
                MRRule()
            }
            ForEach(list.prefix(5)) { entry in
                Button { actions.edit(entry) } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(store.title(of: entry)).mr(.bodyStrong).foregroundStyle(MR.ink).lineLimit(1)
                        Spacer(minLength: 6)
                        Text(entry.category.title + " · " + sourceText(entry))
                            .mr(.note).foregroundStyle(MR.sub).lineLimit(1)
                        Text(entry.amount.signedMoney(store.currency, income: entry.isIncome))
                            .mr(.money).foregroundStyle(MR.ink)
                            .layoutPriority(1)
                    }
                    .padding(.vertical, 11)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                MRRule()
            }
            if let pot = store.tightestPot {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    MRStamp(T("stamp.tight"))
                    Text(T("month.tight", pot.category.title, max(0, store.remaining(pot)).money(store.currency),
                           store.currentMonth.end.addingTimeInterval(-1).dayMonth))
                        .mr(.note).foregroundStyle(MR.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 12)
            }
        }
    }

    private func sourceText(_ entry: Entry) -> String {
        switch entry.source {
        case .hand: return T("source.hand")
        case .receipt: return T("source.receipt")
        case .fixed: return T("source.fixed")
        }
    }

    // MARK: Knöpfe

    private var buttons: some View {
        HStack(spacing: 10) {
            Button { actions.scan() } label: {
                HStack(spacing: 8) {
                    MRIcon(glyph: .camera, size: 20)
                    Text(T("month.scan")).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
            .buttonStyle(MRButtonStyle(kind: .primary))
            .layoutPriority(1)
            Button { actions.type(false) } label: {
                HStack(spacing: 8) {
                    MRIcon(glyph: .pencil, size: 18)
                    Text(T("month.type")).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
            .buttonStyle(MRButtonStyle(kind: .frame))
            .frame(maxWidth: 140)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(MR.bg)
    }
}

/// Tagesstreifen: eine Säule je Tag. Füllung = Tagesausgabe / Tagesplan (Planlinie in halber Höhe),
/// im Plan `ac`, über Plan `ink`, heute mit 2-pt-Rahmen, Zukunft schraffiert mit Strich auf Höhe „pro Tag noch“.
struct DayStrip: View {
    @Environment(BudgetStore.self) private var store
    let month: BudgetMonth
    let perDay: Decimal
    @ScaledMetric(relativeTo: .body) private var height: CGFloat = 76

    var body: some View {
        let cal = Calendar.current
        let days = month.days()
        let byDay = MonthSummary.spendingByDay(month: month, entries: store.entries)
        let plan = store.dailyPlan(month).double
        let spent = days.map { (byDay[$0] ?? 0).double }
        let scale = plan > 0 ? plan * 2 : max(spent.max() ?? 1, 1)
        let today = cal.startOfDay(for: store.now())
        let todayIndex = days.firstIndex(of: today)
        let ink = MR.ink
        let ac = MR.ac
        let tint = MR.tint
        let hair = MR.hair
        let pd = perDay.double
        VStack(spacing: 4) {
            Canvas { ctx, size in
                let n = CGFloat(max(days.count, 1))
                let gap: CGFloat = 1.5
                let w = max(2, (size.width - gap * (n - 1)) / n)
                for (i, day) in days.enumerated() {
                    let x = CGFloat(i) * (w + gap)
                    let column = CGRect(x: x, y: 0, width: w, height: size.height)
                    let isFuture = day > today
                    if isFuture {
                        var hatch = Path()
                        var hx = column.minX - column.height
                        while hx < column.maxX {
                            hatch.move(to: CGPoint(x: hx, y: column.maxY))
                            hatch.addLine(to: CGPoint(x: hx + column.height, y: column.minY))
                            hx += 5
                        }
                        ctx.drawLayer { layer in
                            layer.clip(to: Path(column))
                            layer.stroke(hatch, with: .color(hair), lineWidth: 1)
                        }
                        if pd > 0 {
                            let y = size.height * (1 - CGFloat(min(pd / scale, 1)))
                            ctx.fill(Path(CGRect(x: x, y: y - 1, width: w, height: 2)), with: .color(ac))
                        }
                    } else {
                        ctx.fill(Path(column), with: .color(tint))
                        let value = spent[i]
                        if value > 0 {
                            let h = size.height * CGFloat(min(value / scale, 1))
                            let over = plan > 0 && value > plan
                            ctx.fill(Path(CGRect(x: x, y: size.height - h, width: w, height: h)), with: .color(over ? ink : ac))
                        }
                    }
                    if i == todayIndex {
                        ctx.stroke(Path(column.insetBy(dx: 1, dy: 1)), with: .color(ink), lineWidth: 2)
                    }
                }
                if plan > 0 {
                    var line = Path()
                    line.move(to: CGPoint(x: 0, y: size.height / 2))
                    line.addLine(to: CGPoint(x: size.width, y: size.height / 2))
                    ctx.stroke(line, with: .color(ink), style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                }
            }
            .frame(height: height)
            axis(days: days.count)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("month.strip"))
        .accessibilityValue(T("month.strip.a11y", Decimal(spent.reduce(0, +)).money(store.currency), days.count))
    }

    /// Achse 1 · 7 · 14 · 21 · 28 · letzter Tag (Tag im Abrechnungsmonat).
    private func axis(days: Int) -> some View {
        let marks = [1, 7, 14, 21, 28, days].filter { $0 <= days }.reduce(into: [Int]()) { if !$0.contains($1) { $0.append($1) } }
        return GeometryReader { geo in
            let n = CGFloat(max(days, 1))
            let w = geo.size.width / n
            ForEach(marks, id: \.self) { mark in
                Text(verbatim: "\(mark)")
                    .mr(.moneySmall)
                    .foregroundStyle(MR.sub)
                    .fixedSize()
                    .position(x: min(max(w * (CGFloat(mark) - 0.5), 6), geo.size.width - 8), y: 8)
            }
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }
}
