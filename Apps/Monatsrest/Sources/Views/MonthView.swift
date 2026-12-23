import SwiftUI
import PhotoCore

/// Start „Monat“: die große Zahl, was pro Tag noch geht, und die Monatsrampe. Darunter, was bald abgebucht wird und was zuletzt war.
struct MonthView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @State private var showCalc = false
    /// Tag der Rampe unter dem Finger; `nil` = heute.
    @State private var picked: Int?
    @State private var askIncome = false

    var body: some View {
        let month = store.currentMonth
        let summary = store.summary(month)
        let ramp = store.ramp(month)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(month).padding(.horizontal, 24)
                if summary.income > 0 {
                    rest(summary, ramp).padding(.horizontal, 24).padding(.top, 18)
                    // Die Rampe läuft über die ganze Breite.
                    RampView(ramp: ramp, picked: $picked, valueText: { dayText($0, ramp) })
                        .frame(height: 176)
                        .padding(.top, 14)
                    RampAxis(ramp: ramp, picked: picked, isCurrent: true).padding(.top, 6)
                } else {
                    spentOnly(summary).padding(.horizontal, 24).padding(.top, 18)
                }
                VStack(alignment: .leading, spacing: 0) {
                    coming.padding(.top, 30)
                    recent(month).padding(.top, 26)
                }
                .padding(.horizontal, 24)
            }
            .padding(.top, 6)
            .padding(.bottom, 36)
        }
        .mrScreen()
        .onChange(of: store.dayMark) { _, _ in picked = nil }
        .sheet(isPresented: $askIncome) {
            MonthValuesSheet(startDay: store.monthStartDay, income: store.monthlyIncome, focusIncome: true)
        }
    }

    // MARK: Kopf

    /// „Dezember“, bei eigenem Monatsbeginn „25. Nov. – 24. Dez.“.
    private func title(_ month: BudgetMonth) -> String {
        store.monthStartDay == 1 ? month.start.monthName.capitalizedFirst : month.rangeText
    }

    private func header(_ month: BudgetMonth) -> some View {
        HStack(alignment: .center, spacing: 0) {
            Text(title(month))
                .mr(.sectionHead)
                .foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button { hideAmounts.toggle() } label: {
                MRIcon(glyph: hideAmounts ? .eyeOff : .eye, size: 23).foregroundStyle(MR.ink)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T(hideAmounts ? "privacy.show" : "privacy.hide"))
            Button { actions.profile() } label: {
                MRIcon(glyph: .person, size: 23).foregroundStyle(MR.ink)
                    .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("profile.title"))
            .accessibilityIdentifier("profile")
        }
    }

    // MARK: Monatsrest

    private func rest(_ s: MonthSummary, _ ramp: MonthRamp) -> some View {
        let index = picked.flatMap { ramp.rest.indices.contains($0) ? $0 : nil }
        let value = index.map { ramp.rest[$0] } ?? s.rest
        let label = index.map { T("month.restOn", ramp.days[$0].dayAndMonthName) } ?? T("month.rest")
        return VStack(alignment: .leading, spacing: 0) {
            Text(label).mr(.bodyLarge).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                withAnimation(.easeOut(duration: 0.2)) { showCalc.toggle() }
            } label: {
                BigAmount(value: value, currency: store.currency, open: showCalc)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label + ": " + value.balance(store.currency))
            .accessibilityHint(T("month.calc.hint"))
            if let index {
                daySpent(index, ramp)
            } else if s.rest < 0 {
                missing(s)
            } else {
                perDay(s)
            }
            if showCalc { calculation(s).padding(.top, 14) }
        }
    }

    /// „68,06 € pro Tag, noch 14 Tage“: ein Satz, der bei großer Schrift umbricht.
    private func perDay(_ s: MonthSummary) -> some View {
        let amount = Text(s.perDay.shown(store.currency)).font(MR.font(.perDay)).foregroundStyle(MR.ac)
        let days = s.daysLeft == 1 ? T("month.lastDay") : T("month.perDayDays", s.daysLeft)
        return (amount + Text(verbatim: " " + days).font(MR.font(.bodyLarge)).foregroundStyle(MR.ink))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 2)
    }

    private func daySpent(_ index: Int, _ ramp: MonthRamp) -> some View {
        let before = index == 0 ? ramp.start : ramp.rest[index - 1]
        let change = ramp.rest[index] - before
        let text = change == 0 ? T("month.dayNothing")
            : T(change < 0 ? "month.daySpent" : "month.dayEarned", abs(change).shown(store.currency))
        return Text(text).mr(.bodyLarge).foregroundStyle(MR.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 34, alignment: .leading)
            .padding(.top, 2)
    }

    private func missing(_ s: MonthSummary) -> some View {
        Text(T("month.negative"))
            .mr(.note)
            .foregroundStyle(MR.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
    }

    private func calculation(_ s: MonthSummary) -> some View {
        VStack(spacing: 0) {
            sum(T("calc.income"), s.income.shown(store.currency))
            sum(T("calc.fixed"), "−" + s.fixed.shown(store.currency))
            sum(T("calc.spent"), "−" + s.spent.shown(store.currency))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .mrSurface()
    }

    private func sum(_ title: String, _ value: String) -> some View {
        MRRow(minHeight: 36) {
            Text(title).mr(.body).foregroundStyle(MR.sub)
        } value: {
            Text(value).mr(.money).foregroundStyle(MR.ink)
        }
        .accessibilityElement(children: .combine)
    }

    /// Ohne Einkommen gibt es keinen Rest: ehrlich nur, was ausgegeben wurde, und der Weg zum Eintragen.
    private func spentOnly(_ s: MonthSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("calc.spent")).mr(.bodyLarge).foregroundStyle(MR.sub)
            BigAmount(value: s.spent + s.fixed, currency: store.currency, open: nil)
                .accessibilityElement(children: .combine)
            Text(T("month.noIncome")).mr(.bodyLarge).foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            Button { askIncome = true } label: { Text(T("month.addIncome")) }
                .buttonStyle(MRButtonStyle(kind: .primary))
                .padding(.top, 20)
        }
    }

    private func dayText(_ index: Int, _ ramp: MonthRamp) -> String {
        guard ramp.days.indices.contains(index), ramp.rest.indices.contains(index) else { return "" }
        return ramp.days[index].dayAndMonthName + ": " + ramp.rest[index].balance(store.currency)
    }

    // MARK: Demnächst

    @ViewBuilder
    private var coming: some View {
        let today = Calendar.current.startOfDay(for: store.today)
        let list = Array(store.fixedDues().filter { !$0.booked && $0.due >= today }.prefix(3))
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                MRSectionHead(title: T("month.fixedComing")) {
                    Button { actions.show(.fixed) } label: { MRLink(T("month.all")) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("month.all.fixed"))
                }
                ForEach(list) { due in
                    Button { actions.show(.fixed) } label: {
                        BookingRow(title: due.cost.name, detail: due.due.near(store.today), amount: due.cost.amount.shown(store.currency), income: false)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Zuletzt

    private func recent(_ month: BudgetMonth) -> some View {
        let list = Array(store.entries(in: month).filter { $0.source != .fixed }.prefix(4))
        return VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("month.recent")) {
                Button { actions.show(.bookings) } label: { MRLink(T("month.all")) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("month.all.bookings"))
            }
            if list.isEmpty {
                Text(T("month.recentNone")).mr(.body).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 8)
            }
            ForEach(list) { entry in
                Button { actions.edit(entry) } label: {
                    BookingRow(title: store.title(of: entry), detail: entry.date.near(store.today),
                               amount: entry.amount.signedShown(store.currency, income: entry.isIncome), income: entry.isIncome)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// Die große Zahl. Ein Pfeil daneben zeigt, dass sich die Rechnung aufklappen lässt.
struct BigAmount: View {
    let value: Decimal
    let currency: String
    /// `nil` = nichts zum Aufklappen.
    let open: Bool?

    var body: some View {
        let negative = value < 0
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(verbatim: (negative ? "−" : "") + abs(value).plainShown)
                .mr(.big)
                .foregroundStyle(negative ? MR.over : MR.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
            Text(MRCurrency.symbol(currency)).mr(.unit).foregroundStyle(MR.ink)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            if let open {
                MRIcon(glyph: .chevronDown, size: 18).foregroundStyle(MR.sub)
                    .rotationEffect(.degrees(open ? 180 : 0))
                    .padding(.leading, 2)
            }
        }
        .contentShape(Rectangle())
    }
}
