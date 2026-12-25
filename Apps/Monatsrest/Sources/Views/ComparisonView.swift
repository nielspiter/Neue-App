import SwiftUI
import PhotoCore

/// Vergleich mit dem Vormonat: Summe, Unterschied und je Kategorie zwei Balken. Fixkosten bleiben draußen.
struct ComparisonView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @State private var offset = 0

    var body: some View {
        let month = store.currentMonth.shifted(by: offset)
        let c = store.comparison(month)
        VStack(alignment: .leading, spacing: 0) {
            MonthStepper(offset: $offset, month: month, startDay: store.monthStartDay)
            BigAmount(c.now, currency: store.currency, type: .figure)
            Text(sentence(c)).mr(.text).foregroundStyle(MR.sub).mrWrap()
            if !c.rows.isEmpty { rows(c, month: month) }
        }
    }

    private func name(_ month: BudgetMonth) -> String {
        store.monthStartDay == 1 ? month.start.monthName.capitalizedFirst : month.rangeText
    }

    /// „12,40 € weniger als im Vormonat bis zum gleichen Tag, ohne Fixkosten.“
    private func sentence(_ c: MonthComparison) -> String {
        guard c.hasBefore else { return T("compare.noBefore") }
        let difference = c.now - c.before
        let running = c.through != nil
        if difference == 0 { return T(running ? "compare.same.running" : "compare.same") }
        let amount = abs(difference).shown(store.currency)
        if difference < 0 { return T(running ? "compare.less.running" : "compare.less", amount) }
        return T(running ? "compare.more.running" : "compare.more", amount)
    }

    private func rows(_ c: MonthComparison, month: BudgetMonth) -> some View {
        let top = c.rows.flatMap { [$0.now.double, $0.before.double] }.max() ?? 1
        return VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: 18) {
                legend(MR.ac, name(month))
                if c.hasBefore { legend(MR.bar, name(month.shifted(by: -1))) }
            }
            .padding(.top, 16)
            VStack(alignment: .leading, spacing: 24) {
                ForEach(c.rows) { row in
                    Button { actions.showCategory(row.category, offset) } label: {
                        ComparisonRow(row: row, top: top, currency: store.currency, hasBefore: c.hasBefore)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 16)
        }
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 7) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(text).mr(.note).foregroundStyle(MR.sub).mrWrap()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Name, der Unterschied in Worten und der Betrag, darunter beide Monate als Balken im selben Maßstab.
struct ComparisonRow: View {
    let row: MonthComparison.Row
    let top: Double
    let currency: String
    let hasBefore: Bool

    static func words(_ row: MonthComparison.Row, _ currency: String) -> String {
        if row.before == 0 { return T("compare.rowNew") }
        if row.difference == 0 { return T("compare.rowSame") }
        return T(row.difference > 0 ? "compare.rowMore" : "compare.rowLess", abs(row.difference).shown(currency))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MRRow(padding: 0, largePadding: 0, largeGap: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(row.category.title).mr(.text).foregroundStyle(MR.ink)
                    if hasBefore { Text(Self.words(row, currency)).mr(.note).foregroundStyle(MR.sub) }
                }
                .mrWrap()
            } value: {
                Text(row.now.shown(currency)).mr(.amount).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
            }
            GeometryReader { geo in
                VStack(alignment: .leading, spacing: 4) {
                    bar(row.now, MR.ac, geo.size.width)
                    if hasBefore && row.before > 0 { bar(row.before, MR.bar, geo.size.width) }
                }
            }
            .frame(height: hasBefore && row.before > 0 ? 18 : 7)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.category.title + ": " + row.now.shown(currency) + (hasBefore ? ", " + Self.words(row, currency) : ""))
        .accessibilityAddTraits(.isButton)
    }

    private func bar(_ value: Decimal, _ color: Color, _ width: CGFloat) -> some View {
        Capsule().fill(color).frame(width: value > 0 ? max(4, width * CGFloat(value.double / max(top, 1))) : 0, height: 7)
    }
}
