import SwiftUI
import PhotoCore

/// Start „Monat“ – Tagspur 1-a „Tageslinie“ (`entwuerfe/astra/monat-a.jpg`):
/// frei gesetztes Zahlenpaar (Monatsrest + pro Tag noch mit Tagesmarke), Monatsstreifen, „Als Nächstes fällig“, „Zuletzt gebucht“.
/// Antippen der Zahl zeigt die Restrechnung. Negativer Monatsrest: „Es fehlen … “ statt eines Tagesbetrags.
struct MonthView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @State private var showCalc = false
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false

    var body: some View {
        NavigationStack {
            let month = store.currentMonth
            let s = store.summary(month)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    restBlock(s)
                        .padding(.top, 20)
                    stripBlock(month, spent: s.spent)
                        .padding(.top, 30)
                    fixedComing
                        .padding(.top, 26)
                    MRRule()
                        .padding(.top, 22)
                    recent
                        .padding(.top, 10)
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .safeAreaInset(edge: .bottom) { buttons }
            .mrScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(store.now().formatted(.dateTime.month(.wide).year().locale(MRLanguage.locale)))
                .mr(.sectionHead)
                .foregroundStyle(MR.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button {
                hideAmounts.toggle()
            } label: {
                Image(systemName: hideAmounts ? "eye.slash" : "eye")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(MR.sub)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(hideAmounts ? "privacy.show" : "privacy.hide"))
            NavigationLink {
                ProfileView()
            } label: {
                MRLink(T("profile.title"))
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: Monatsrest

    private func restBlock(_ s: MonthSummary) -> some View {
        let code = store.currency
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("month.rest")).mr(.bodyLarge).foregroundStyle(MR.sub)
            Button {
                withAnimation(.easeOut(duration: 0.2)) { showCalc.toggle() }
            } label: {
                restNumber(s)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("month.rest") + ": " + s.rest.shown(code))
            .accessibilityHint(T("month.calc.hint"))
            if s.rest < 0 {
                missingRow(s)
                    .padding(.top, 8)
            } else {
                perDayRow(s)
                    .padding(.top, 8)
            }
            Text(T("month.daysFixed", s.daysLeft))
                .mr(.note)
                .foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            if showCalc {
                Text(T("month.calc", s.income.shown(code), s.fixed.shown(code), s.spent.shown(code)))
                    .mr(.note)
                    .foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .mrSurface(radius: MR.radiusSmall)
                    .padding(.top, 10)
            }
        }
    }

    private func restNumber(_ s: MonthSummary) -> some View {
        let negative = s.rest < 0
        let text = negative ? "−" + abs(s.rest).plainShown : s.rest.plainShown
        return HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(verbatim: text)
                .mr(.big)
                .foregroundStyle(negative ? MR.over : MR.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(MRCurrency.symbol(store.currency)).mr(.unit).foregroundStyle(MR.ink)
        }
        .contentShape(Rectangle())
    }

    private func perDayRow(_ s: MonthSummary) -> some View {
        let amount = s.perDay.shown(store.currency)
        let mark = MRDayMark()
            .stroke(MR.ac, lineWidth: 1)
            .frame(width: 17, height: 29)
        let value = Text(amount).mr(.perDay).foregroundStyle(MR.ac).lineLimit(1).minimumScaleFactor(0.7)
        let label = Text(T("month.perDay")).mr(.bodyLarge).foregroundStyle(MR.ink)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 10) {
                mark
                value
                label.lineLimit(1)
            }
            HStack(alignment: .top, spacing: 10) {
                mark
                VStack(alignment: .leading, spacing: 2) {
                    value
                    label.fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(amount + " " + T("month.perDay"))
    }

    /// Monat im Minus: „Es fehlen 327,80 €“ und ein ruhiger Hilfe-Hinweis, kein negativer Tagesbetrag.
    private func missingRow(_ s: MonthSummary) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("month.missing", abs(s.rest).shown(store.currency)))
                .mr(.perDay)
                .foregroundStyle(MR.over)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("month.negative"))
                .mr(.note)
                .foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .mrSurface(radius: MR.radiusSmall)
        }
    }

    // MARK: Ausgaben im Monat

    private func stripBlock(_ month: BudgetMonth, spent: Decimal) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            MRSectionHead(title: T("month.strip")) {
                Text(spent.shown(store.currency)).mr(.note).foregroundStyle(MR.sub).lineLimit(1)
            }
            DayStrip(month: month)
        }
    }

    // MARK: Als Nächstes fällig

    @ViewBuilder
    private var fixedComing: some View {
        let today = Calendar.current.startOfDay(for: store.now())
        let coming = Array(store.fixedDues().filter { !$0.booked && $0.due >= today }.prefix(3))
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("month.fixedComing")) {
                Button { actions.show(.fixed) } label: { MRLink(T("month.all"), type: .pill) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("month.all.fixed"))
            }
            Text(T("month.fixedCounted")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 6)
            if coming.isEmpty {
                Text(T("month.fixedNone")).mr(.body).foregroundStyle(MR.sub).padding(.vertical, 8)
            } else {
                ForEach(coming) { due in
                    MonthDueRow(date: due.due.dayMonth, name: due.cost.name, amount: due.cost.amount.shown(store.currency))
                }
            }
        }
    }

    // MARK: Zuletzt gebucht

    @ViewBuilder
    private var recent: some View {
        let list = Array(store.entries(in: store.currentMonth).sorted { $0.date > $1.date }.prefix(3))
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("month.recent")) {
                Button { actions.show(.bookings) } label: { MRLink(T("month.all"), type: .pill) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("month.all.bookings"))
            }
            if list.isEmpty {
                Text(T("month.recentNone")).mr(.body).foregroundStyle(MR.sub).padding(.vertical, 8)
            }
            ForEach(list) { entry in
                Button { actions.edit(entry) } label: {
                    recentRow(entry)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func recentRow(_ entry: Entry) -> some View {
        let title = Text(store.title(of: entry)).mr(.bodyLarge).foregroundStyle(MR.ink)
        let amount = Text(entry.amount.signedShown(store.currency, income: entry.isIncome))
            .mr(.money).foregroundStyle(entry.isIncome ? MR.ok : MR.ink)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                title.lineLimit(1)
                Spacer(minLength: 8)
                amount.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                title.fixedSize(horizontal: false, vertical: true)
                amount
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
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
        .padding(.horizontal, 24)
        .padding(.top, 10)
        .padding(.bottom, 14)
        .background(MR.bg)
    }
}

/// Zeile „16.12.  Strom  80,00 €“; bei großer Schrift untereinander.
struct MonthDueRow: View {
    let date: String
    let name: String
    let amount: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(date).mr(.body).foregroundStyle(MR.sub)
                    .frame(width: 60, alignment: .leading)
                Text(name).mr(.body).foregroundStyle(MR.ink).lineLimit(1)
                Spacer(minLength: 8)
                Text(amount).mr(.money).foregroundStyle(MR.ink).lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(date).mr(.note).foregroundStyle(MR.sub)
                Text(name).mr(.body).foregroundStyle(MR.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(amount).mr(.money).foregroundStyle(MR.ink)
            }
        }
        .padding(.vertical, 7)
        .accessibilityElement(children: .combine)
    }
}

/// Monatsstreifen: eine schmale Säule je Tag auf einer Grundlinie. Vergangene Tage `bar` (über dem Tagesplan `over`),
/// heute `ac` mit Tagesmarke darüber, kommende Tage als kurze Striche. Achse 1. · 7. · Heute · 21. · letzter Tag.
struct DayStrip: View {
    @Environment(BudgetStore.self) private var store
    let month: BudgetMonth
    @ScaledMetric(relativeTo: .body) private var height: CGFloat = 76

    var body: some View {
        let cal = Calendar.current
        let days = month.days()
        let byDay = MonthSummary.spendingByDay(month: month, entries: store.entries)
        let plan = store.dailyPlan(month).double
        let spent = days.map { (byDay[$0] ?? 0).double }
        let today = cal.startOfDay(for: store.now())
        let todayIndex = days.firstIndex(of: today)
        VStack(spacing: 6) {
            DayStripCanvas(days: days, spent: spent, plan: plan, today: today, todayIndex: todayIndex)
                .frame(height: height)
            axis(days: days.count, todayIndex: todayIndex)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("month.strip"))
        .accessibilityValue(T("month.strip.a11y", Decimal(spent.reduce(0, +)).shown(store.currency), days.count))
    }

    /// Achse: 1. · 7. · Heute · 21. · letzter Tag (Marken nahe „Heute“ entfallen).
    private func axis(days: Int, todayIndex: Int?) -> some View {
        let todayMark = todayIndex.map { $0 + 1 }
        var marks = [1, 7, 14, 21, days].filter { $0 <= days }.reduce(into: [Int]()) { if !$0.contains($1) { $0.append($1) } }
        if let todayMark {
            marks = marks.filter { abs($0 - todayMark) > 3 }
        }
        let shown = marks
        let todayText = T("month.today")
        return GeometryReader { geo in
            let n = CGFloat(max(days, 1))
            let slot = geo.size.width / n
            ZStack(alignment: .topLeading) {
                ForEach(shown, id: \.self) { mark in
                    Text(verbatim: "\(mark).")
                        .mr(.caption)
                        .foregroundStyle(MR.sub)
                        .fixedSize()
                        .position(x: min(max(slot * (CGFloat(mark) - 0.5), 8), geo.size.width - 8), y: 8)
                }
                if let todayMark {
                    Text(todayText)
                        .mr(.captionStrong)
                        .foregroundStyle(MR.ac)
                        .fixedSize()
                        .position(x: min(max(slot * (CGFloat(todayMark) - 0.5), 20), geo.size.width - 20), y: 8)
                }
            }
        }
        .frame(height: 16)
        .accessibilityHidden(true)
    }
}

/// Zeichnung des Monatsstreifens (eigene Ansicht, damit der Compiler den Ausdruck schnell prüft).
struct DayStripCanvas: View {
    let days: [Date]
    let spent: [Double]
    let plan: Double
    let today: Date
    let todayIndex: Int?

    var body: some View {
        let style = MR
        let bar = style.bar
        let over = style.over
        let line = style.line
        let ac = style.ac
        Canvas { ctx, size in
            let markSpace: CGFloat = 16
            let base = size.height - 1
            let chartHeight = max(10, base - markSpace)
            let n = CGFloat(max(days.count, 1))
            let slot = size.width / n
            let w = max(2, min(6, slot * 0.55))
            let maxSpent = spent.max() ?? 1
            let scale = max(plan * 2, maxSpent, 1)
            var baseLine = Path()
            baseLine.move(to: CGPoint(x: 0, y: base))
            baseLine.addLine(to: CGPoint(x: size.width, y: base))
            ctx.stroke(baseLine, with: .color(line), lineWidth: 1)
            for (i, day) in days.enumerated() {
                let cx = slot * (CGFloat(i) + 0.5)
                if day > today {
                    // Kommender Tag: kurzer Strich auf der Grundlinie.
                    var tick = Path()
                    tick.move(to: CGPoint(x: cx, y: base - 7))
                    tick.addLine(to: CGPoint(x: cx, y: base))
                    ctx.stroke(tick, with: .color(line), lineWidth: 1)
                    continue
                }
                let value = i < spent.count ? spent[i] : 0
                let h = max(2, chartHeight * CGFloat(min(value / scale, 1)))
                let rect = CGRect(x: cx - w / 2, y: base - h, width: w, height: h)
                let color: Color
                if i == todayIndex {
                    color = ac
                } else if plan > 0 && value > plan {
                    color = over
                } else {
                    color = bar
                }
                ctx.fill(Path(rect), with: .color(color))
                if i == todayIndex {
                    // Tagesmarke über dem heutigen Tag: zwei feine Striche.
                    let top: CGFloat = 1
                    var mark = Path()
                    mark.move(to: CGPoint(x: cx, y: top))
                    mark.addLine(to: CGPoint(x: cx, y: max(top + 4, base - h - 5)))
                    mark.move(to: CGPoint(x: cx + 5, y: top))
                    mark.addLine(to: CGPoint(x: cx + 5, y: top + 10))
                    ctx.stroke(mark, with: .color(ac), lineWidth: 1)
                }
            }
        }
    }
}
