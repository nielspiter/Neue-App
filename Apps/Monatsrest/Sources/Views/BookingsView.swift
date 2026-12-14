import SwiftUI
import PhotoCore

/// „Buchungen“ – Platz 1 Variante 2 „Tagesblöcke mit Tagesbalken“ (`entwuerfe/bilder/buchungen-2.jpg`).
struct BookingsView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @State private var offset = 0
    @State private var query = ""
    @State private var filter: Filter = .all
    @State private var category: Category?
    @State private var toDelete: Entry?

    enum Filter: String, CaseIterable {
        case all, receipt, hand
    }

    var body: some View {
        let month = store.currentMonth.shifted(by: offset)
        let list = filtered(store.entries(in: month))
        let days = grouped(list)
        let plan = store.dailyPlan(month)
        let spent = store.summary(month).spent
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                header(month, spent: spent)
                    .padding(.bottom, 12)
                search
                filters
                    .padding(.top, 12)
                    .padding(.bottom, 6)
                if days.isEmpty {
                    Text(query.isEmpty ? T("book.empty") : T("book.noMatch"))
                        .mr(.body).foregroundStyle(MR.sub)
                        .padding(.vertical, 24)
                }
                ForEach(days, id: \.day) { block in
                    MRRule(strong: true)
                    dayBlock(block.day, block.entries, plan: plan)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.immediately)
        .mrScreen()
        .confirmationDialog(T("edit.delete.confirm"), isPresented: Binding(get: { toDelete != nil }, set: { if !$0 { toDelete = nil } }),
                            titleVisibility: .visible) {
            Button(T("edit.delete"), role: .destructive) {
                if let toDelete { store.delete(toDelete) }
                toDelete = nil
            }
        }
    }

    // MARK: Kopf, Suche, Filter

    private func header(_ month: BudgetMonth, spent: Decimal) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("tab.bookings")).mr(.title).foregroundStyle(MR.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 4)
            Button { offset -= 1 } label: { MRIcon(glyph: .chevronLeft, size: 16).foregroundStyle(MR.ink) }
                .buttonStyle(.plain)
                .frame(minWidth: 32, minHeight: 44)
                .accessibilityLabel(T("book.prev"))
            Text(month.start.monthName + " · " + spent.money(store.currency))
                .mr(.moneySmall).foregroundStyle(MR.sub)
                .lineLimit(1).minimumScaleFactor(0.7)
            Button { offset = min(0, offset + 1) } label: { MRIcon(glyph: .chevronRight, size: 16).foregroundStyle(offset < 0 ? MR.ink : MR.hair) }
                .buttonStyle(.plain)
                .frame(minWidth: 32, minHeight: 44)
                .disabled(offset >= 0)
                .accessibilityLabel(T("book.next"))
        }
    }

    private var search: some View {
        HStack(spacing: 8) {
            MRIcon(glyph: .search, size: 18).foregroundStyle(MR.sub)
            TextField(T("book.search"), text: $query)
                .font(MR.font(.body))
                .autocorrectionDisabled()
                .submitLabel(.search)
        }
        .padding(.vertical, 8)
        .overlay(alignment: .bottom) { MRRule(strong: true) }
    }

    private var filters: some View {
        HStack(spacing: 18) {
            filterWord(T("book.f.all"), active: filter == .all && category == nil) { filter = .all; category = nil }
            filterWord(T("book.f.receipt"), active: filter == .receipt) { filter = .receipt }
            filterWord(T("book.f.hand"), active: filter == .hand) { filter = .hand }
            Menu {
                Button(T("book.f.allPots")) { category = nil }
                ForEach(Category.allCases) { c in
                    Button(c.title) { category = c }
                }
            } label: {
                HStack(spacing: 3) {
                    Text(category?.title ?? T("book.f.pot")).mr(category == nil ? .body : .bodyBold)
                    MRIcon(glyph: .chevronDown, size: 11)
                }
                .foregroundStyle(category == nil ? MR.sub : MR.ink)
                .frame(minHeight: 36)
            }
            Spacer(minLength: 0)
        }
    }

    private func filterWord(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            VStack(spacing: 3) {
                Text(title).mr(active ? .bodyBold : .body)
                Rectangle().fill(active ? MR.ink : Color.clear).frame(height: 2)
            }
            .foregroundStyle(active ? MR.ink : MR.sub)
            .fixedSize()
            .frame(minHeight: 36)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? [.isSelected] : [])
    }

    private func filtered(_ entries: [Entry]) -> [Entry] {
        let q = query.trimmed.lowercased()
        return entries.filter { e in
            switch filter {
            case .all: break
            case .receipt: if e.source != .receipt { return false }
            case .hand: if e.source != .hand { return false }
            }
            if let category, e.category != category { return false }
            guard !q.isEmpty else { return true }
            let hay = [e.merchant, e.note, e.category.title, e.amount.plain].joined(separator: " ").lowercased()
            return hay.contains(q)
        }
    }

    private func grouped(_ entries: [Entry]) -> [(day: Date, entries: [Entry])] {
        let cal = Calendar.current
        let dict = Dictionary(grouping: entries) { cal.startOfDay(for: $0.date) }
        return dict.keys.sorted(by: >).map { (day: $0, entries: (dict[$0] ?? []).sorted { $0.date > $1.date }) }
    }

    // MARK: Tagesblock

    private func dayBlock(_ day: Date, _ entries: [Entry], plan: Decimal) -> some View {
        let spentToday = entries.filter { !$0.isIncome && $0.fixedID == nil }.reduce(Decimal(0)) { $0 + $1.amount }
        return HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: "\(day.dayNumber)").mr(.dayFigure).foregroundStyle(MR.ink)
                Text(day.weekdayShort).mr(.field).foregroundStyle(MR.sub)
            }
            .frame(width: 46, alignment: .leading)
            .accessibilityElement(children: .combine)
            VStack(alignment: .leading, spacing: 0) {
                ForEach(entries) { entry in
                    row(entry)
                }
                if spentToday > 0 || plan > 0 {
                    DayBar(spent: spentToday, plan: plan, currency: store.currency)
                        .padding(.top, 4)
                        .padding(.bottom, 10)
                }
            }
        }
        .padding(.top, 10)
    }

    private func row(_ entry: Entry) -> some View {
        Button { actions.edit(entry) } label: {
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.title(of: entry)).mr(.bodyBold).foregroundStyle(MR.ink).lineLimit(1)
                    HStack(spacing: 6) {
                        Text(entry.category.title).mr(.note).foregroundStyle(MR.sub).lineLimit(1)
                        switch entry.source {
                        case .receipt: MRTag(text: T("tag.receipt"))
                        case .hand: MRTag(text: T("tag.hand"), framed: false)
                        case .fixed: MRTag(text: T("tag.fixed"), framed: false)
                        }
                    }
                }
                Spacer(minLength: 8)
                Text(entry.amount.signedMoney(store.currency, income: entry.isIncome))
                    .mr(.money).foregroundStyle(MR.ink)
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(T("book.edit")) { actions.edit(entry) }
            Button(T("edit.delete"), role: .destructive) { toDelete = entry }
        }
    }
}

/// Tagesbalken gegen den Tagesplan: Strich = Plan (Mitte), Füllung `ac`, über Plan `ink`.
struct DayBar: View {
    let spent: Decimal
    let plan: Decimal
    let currency: String

    var body: some View {
        let s = spent.double
        let p = plan.double
        let scale = p > 0 ? p * 2 : max(s, 1)
        let fraction = min(1, s / scale)
        HStack(spacing: 10) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(MR.tint)
                    Rectangle().fill(p > 0 && s > p ? MR.ink : MR.ac)
                        .frame(width: geo.size.width * CGFloat(fraction))
                    if p > 0 {
                        Rectangle().fill(MR.ink).frame(width: 1.5, height: 12)
                            .position(x: geo.size.width / 2, y: geo.size.height / 2)
                    }
                }
            }
            .frame(height: 6)
            Text(T("book.dayTotal", spent.money(currency))).mr(.moneySmall).foregroundStyle(MR.sub)
                .lineLimit(1)
                .fixedSize()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("book.dayTotal", spent.money(currency)) + ", " + T("book.plan", plan.money(currency)))
    }
}
