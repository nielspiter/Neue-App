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
        let before = month.shifted(by: -1)
        VStack(alignment: .leading, spacing: 0) {
            MonthStepper(offset: $offset, month: month, startDay: store.monthStartDay)
            Text(c.now.shown(store.currency)).mr(.figure).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
                .padding(.top, 4)
            Text(sentence(c)).mr(.bodyLarge).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            if !c.rows.isEmpty {
                rows(c, month: month, before: before).padding(.top, 18)
            }
        }
    }

    private func name(_ month: BudgetMonth) -> String {
        store.monthStartDay == 1 ? month.start.monthName : month.rangeText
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

    private func rows(_ c: MonthComparison, month: BudgetMonth, before: BudgetMonth) -> some View {
        let top = c.rows.flatMap { [$0.now.double, $0.before.double] }.max() ?? 1
        return VStack(alignment: .leading, spacing: 0) {
            FlowLayout(spacing: 18) {
                legend(MR.ac, name(month).capitalizedFirst)
                if c.hasBefore { legend(MR.bar, name(before).capitalizedFirst) }
            }
            .padding(.bottom, 6)
            ForEach(c.rows) { row in
                Button { actions.showCategory(row.category, offset) } label: {
                    ComparisonRow(row: row, top: top, currency: store.currency, hasBefore: c.hasBefore)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 7) {
            Circle().fill(color).frame(width: 9, height: 9)
            Text(text).mr(.note).foregroundStyle(MR.sub).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Name, Betrag und Unterschied, darunter beide Monate als Balken im selben Maßstab.
struct ComparisonRow: View {
    let row: MonthComparison.Row
    let top: Double
    let currency: String
    let hasBefore: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    private var difference: String {
        if row.difference == 0 { return "±0" }
        return (row.difference > 0 ? "+" : "−") + abs(row.difference).shown(currency)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            MRRow(minHeight: 34) {
                Text(row.category.title).mr(.bodyLarge).foregroundStyle(MR.ink).multilineTextAlignment(.leading)
            } value: {
                // Sehr große Schrift: Unterschied und Betrag untereinander, sonst ragt die Zeile über den Rand.
                let pair = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
                pair {
                    if hasBefore { Text(difference).mr(.moneySmall).foregroundStyle(MR.sub) }
                    Text(row.now.shown(currency)).mr(.value).foregroundStyle(MR.ink)
                }
                .lineLimit(1)
                .fixedSize()
            }
            GeometryReader { geo in
                VStack(alignment: .leading, spacing: 4) {
                    bar(row.now, MR.ac, geo.size.width)
                    if hasBefore { bar(row.before, MR.bar, geo.size.width) }
                }
            }
            .frame(height: hasBefore ? 18 : 7)
        }
        .padding(.vertical, 9)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.category.title + ": " + row.now.shown(currency) + (hasBefore ? ", " + difference : ""))
        .accessibilityAddTraits(.isButton)
    }

    private func bar(_ value: Decimal, _ color: Color, _ width: CGFloat) -> some View {
        Capsule().fill(color).frame(width: value > 0 ? max(4, width * CGFloat(value.double / max(top, 1))) : 0, height: 7)
    }
}
