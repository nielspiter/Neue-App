import SwiftUI
import PhotoCore

/// „Buchungen“ – Platz 1 v2 „Tage mit Tagesbalken“ (`entwuerfe/bilder/buchungen-2.jpg`).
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
                    .padding(.bottom, 14)
                search
                filters
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                if days.isEmpty {
                    Text(query.isEmpty ? T("book.empty") : T("book.noMatch"))
                        .mr(.body).foregroundStyle(MR.sub)
                        .padding(.vertical, 24)
                }
                ForEach(Array(days.enumerated()), id: \.element.day) { index, block in
                    if index > 0 { MRRule() }
                    dayBlock(block.day, block.entries, plan: plan)
                }
                if !days.isEmpty && plan > 0 {
                    MRRule()
                    Text(T("book.legend", plan.money(store.currency)))
                        .mr(.note).foregroundStyle(MR.mute)
                        .padding(.top, 12)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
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
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(T("tab.bookings")).mr(.title).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 4)
            Button { offset -= 1 } label: { MRIcon(glyph: .chevronLeft, size: 16).foregroundStyle(MR.sub) }
                .buttonStyle(.plain)
                .frame(minWidth: 30, minHeight: 44)
                .accessibilityLabel(T("book.prev"))
            Text(offset == 0 ? spent.money(store.currency) : month.start.monthShort + " · " + spent.money(store.currency))
                .mr(.pill).foregroundStyle(MR.sub)
                .lineLimit(1).minimumScaleFactor(0.7)
            Button { offset = min(0, offset + 1) } label: {
                MRIcon(glyph: .chevronRight, size: 16).foregroundStyle(offset < 0 ? MR.sub : MR.hair)
            }
            .buttonStyle(.plain)
            .frame(minWidth: 30, minHeight: 44)
            .disabled(offset >= 0)
            .accessibilityLabel(T("book.next"))
        }
    }

    private var search: some View {
        HStack(spacing: 8) {
            MRIcon(glyph: .search, size: 18).foregroundStyle(MR.mute)
            TextField(T("book.search"), text: $query)
                .font(MR.font(.pill))
                .foregroundStyle(MR.ink)
                .autocorrectionDisabled()
                .submitLabel(.search)
        }
        .padding(.horizontal, 12)
        .frame(minHeight: 42)
        .mrSurface(radius: 12)
    }

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterPill(T("book.f.all"), active: filter == .all && category == nil) { filter = .all; category = nil }
                filterPill(T("book.f.receipt"), active: filter == .receipt) { filter = .receipt }
                filterPill(T("book.f.hand"), active: filter == .hand) { filter = .hand }
                Menu {
                    Button(T("book.f.allPots")) { category = nil }
                    ForEach(Category.allCases) { c in
                        Button(c.title) { category = c }
                    }
                } label: {
                    MRPill(title: category?.title ?? T("book.f.pot"), selected: category != nil, glyph: .chevronDown)
                }
            }
            .padding(.vertical, 1)
        }
    }

    private func filterPill(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            MRPill(title: title, selected: active)
                .frame(minHeight: 44)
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

    private func dayTitle(_ day: Date) -> String {
        if Calendar.current.isDate(day, inSameDayAs: store.now()) { return T("month.today") }
        return day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(MRLanguage.locale))
    }

    private func dayBlock(_ day: Date, _ entries: [Entry], plan: Decimal) -> some View {
        let spentToday = entries.filter { !$0.isIncome && $0.fixedID == nil }.reduce(Decimal(0)) { $0 + $1.amount }
        let over = plan > 0 && spentToday > plan
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(dayTitle(day)).mr(.dayHead).foregroundStyle(MR.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Text(spentToday.money(store.currency)).mr(.money).foregroundStyle(over ? MR.over : MR.sub)
            }
            .padding(.bottom, 4)
            ForEach(entries) { entry in
                row(entry)
            }
            if spentToday > 0 || plan > 0 {
                DayBar(spent: spentToday, plan: plan, currency: store.currency)
                    .padding(.top, 6)
            }
        }
        .padding(.vertical, 14)
    }

    private func row(_ entry: Entry) -> some View {
        Button { actions.edit(entry) } label: {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                (Text(store.title(of: entry)).font(MR.font(.body)).foregroundStyle(MR.ink)
                    + Text(verbatim: " · " + entry.category.title).font(MR.font(.note)).foregroundStyle(MR.mute))
                    .lineLimit(1)
                Spacer(minLength: 6)
                sourceTag(entry)
                Text(entry.amount.signedMoney(store.currency, income: entry.isIncome))
                    .mr(.value).foregroundStyle(MR.ink)
                    .lineLimit(1)
                    .frame(minWidth: 72, alignment: .trailing)
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(T("book.edit")) { actions.edit(entry) }
            Button(T("edit.delete"), role: .destructive) { toDelete = entry }
        }
    }

    @ViewBuilder
    private func sourceTag(_ entry: Entry) -> some View {
        switch entry.source {
        case .receipt: Text(T("tag.receipt")).mr(.caption).foregroundStyle(MR.mute).fixedSize()
        case .fixed: Text(T("tag.fixed")).mr(.caption).foregroundStyle(MR.mute).fixedSize()
        case .hand: EmptyView()
        }
    }
}

/// Tagesbalken gegen den Tagesplan: Spur 4 pt `surf`, Füllung `bar` (über Plan `over`), Plan-Strich 1 pt `ink` in der Mitte.
struct DayBar: View {
    let spent: Decimal
    let plan: Decimal
    let currency: String

    var body: some View {
        let s = spent.double
        let p = plan.double
        let scale = p > 0 ? p * 2 : max(s, 1)
        let fraction = min(1, s / scale)
        let over = p > 0 && s > p
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule(style: .continuous).fill(MR.surf).frame(height: 4)
                Capsule(style: .continuous).fill(over ? MR.over : MR.bar)
                    .frame(width: geo.size.width * CGFloat(fraction), height: 4)
                if p > 0 {
                    Rectangle().fill(MR.ink).frame(width: 1, height: 10)
                        .position(x: geo.size.width / 2, y: geo.size.height / 2)
                }
            }
            .frame(height: geo.size.height)
        }
        .frame(height: 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("book.dayTotal", spent.money(currency)) + ", " + T("book.plan", plan.money(currency)))
    }
}
