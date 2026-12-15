import SwiftUI
import PhotoCore

/// „Buchungen“ – Tagspur 4-a „Tagesjournal“ (`entwuerfe/astra/buchungen-a.jpg`): Suche, Monat mit beschrifteter
/// Monatssumme und Filter, dann Tage mit Tagessumme und vollständigen Buchungszeilen.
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
                Text(T("tab.bookings")).mr(.title).foregroundStyle(MR.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                search
                    .padding(.top, 20)
                monthRow(month)
                    .padding(.top, 10)
                Text(T("book.monthSum", month.start.monthName, spent.money(store.currency)))
                    .mr(.note).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
                if days.isEmpty {
                    Text(query.isEmpty && filter == .all && category == nil ? T("book.empty") : T("book.noMatch"))
                        .mr(.body).foregroundStyle(MR.sub)
                        .padding(.vertical, 24)
                }
                ForEach(days, id: \.day) { block in
                    dayBlock(block.day, block.entries, plan: plan)
                }
            }
            .padding(.horizontal, 24)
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

    // MARK: Suche, Monat, Filter

    private var search: some View {
        HStack(spacing: 10) {
            MRIcon(glyph: .search, size: 19).foregroundStyle(MR.sub)
            TextField(T("book.search2"), text: $query)
                .font(MR.font(.body))
                .foregroundStyle(MR.ink)
                .autocorrectionDisabled()
                .submitLabel(.search)
        }
        .padding(.horizontal, 15)
        .frame(minHeight: 48)
        .mrSurface()
    }

    private func monthRow(_ month: BudgetMonth) -> some View {
        HStack(spacing: 4) {
            Button { offset -= 1 } label: {
                MRIcon(glyph: .chevronLeft, size: 14).foregroundStyle(MR.sub)
                    .frame(minWidth: 28, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("book.prev"))
            Text(month.start.formatted(.dateTime.month(.wide).year().locale(MRLanguage.locale)))
                .mr(.bodyLarge).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
            Button { offset = min(0, offset + 1) } label: {
                MRIcon(glyph: .chevronRight, size: 14).foregroundStyle(offset < 0 ? MR.sub : MR.hair)
                    .frame(minWidth: 28, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(offset >= 0)
            .accessibilityLabel(T("book.next"))
            Spacer(minLength: 8)
            filterMenu
        }
    }

    private var filterTitle: String {
        if let category { return category.title }
        switch filter {
        case .all: return T("book.filter")
        case .receipt: return T("book.f.receipt")
        case .hand: return T("book.f.hand")
        }
    }

    private var filterMenu: some View {
        Menu {
            Button(T("book.f.all")) { filter = .all; category = nil }
            Button(T("book.f.receipt")) { filter = .receipt }
            Button(T("book.f.hand")) { filter = .hand }
            Menu(T("book.f.pot")) {
                Button(T("book.f.allPots")) { category = nil }
                ForEach(Category.allCases) { c in
                    Button(c.title) { category = c }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(filterTitle).mr(.body).lineLimit(1)
                MRIcon(glyph: .chevronDown, size: 12)
            }
            .foregroundStyle(MR.ac)
            .frame(minHeight: 44)
        }
        .accessibilityLabel(T("book.filter") + ": " + filterTitle)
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

    /// „Heute, 14. Dezember“ · „Gestern, 13. Dezember“ · „Samstag, 12. Dezember“.
    private func dayTitle(_ day: Date) -> String {
        let cal = Calendar.current
        let date = day.formatted(.dateTime.day().month(.wide).locale(MRLanguage.locale))
        let now = store.now()
        if cal.isDate(day, inSameDayAs: now) { return T("pad.todayDate", date) }
        if let yesterday = cal.date(byAdding: .day, value: -1, to: now), cal.isDate(day, inSameDayAs: yesterday) {
            return T("pad.yesterdayDate", date)
        }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(MRLanguage.locale))
    }

    private func dayBlock(_ day: Date, _ entries: [Entry], plan: Decimal) -> some View {
        let spentToday = entries.filter { !$0.isIncome && $0.fixedID == nil }.reduce(Decimal(0)) { $0 + $1.amount }
        let over = plan > 0 && spentToday > plan
        return VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: dayTitle(day)) {
                if spentToday > 0 {
                    Text("−" + spentToday.money(store.currency)).mr(.pill).foregroundStyle(over ? MR.over : MR.sub)
                        .lineLimit(1)
                }
            }
            ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                if index > 0 { MRRule() }
                row(entry)
            }
        }
        .padding(.top, 26)
    }

    private func row(_ entry: Entry) -> some View {
        Button { actions.edit(entry) } label: {
            BookingRow(title: store.title(of: entry), detail: detail(entry),
                       amount: entry.amount.signedMoney(store.currency, income: entry.isIncome), income: entry.isIncome)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(T("book.edit")) { actions.edit(entry) }
            Button(T("edit.delete"), role: .destructive) { toDelete = entry }
        }
    }

    /// „Lebensmittel · Bon vorhanden“, „Wohnen · aus Fixkosten“.
    private func detail(_ entry: Entry) -> String {
        switch entry.source {
        case .hand: return entry.category.title
        case .receipt: return entry.category.title + " · " + T("book.hasReceipt")
        case .fixed: return entry.category.title + " · " + T("book.fromFixed")
        }
    }
}

/// Buchungszeile: Geschäft groß, darunter Kategorie; Betrag rechts (bei großer Schrift darunter).
struct BookingRow: View {
    let title: String
    let detail: String
    let amount: String
    let income: Bool

    var body: some View {
        let amountText = Text(amount).mr(.value).foregroundStyle(income ? MR.ok : MR.ink).lineLimit(1)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 10) {
                texts
                Spacer(minLength: 8)
                amountText
            }
            VStack(alignment: .leading, spacing: 4) {
                texts
                amountText
            }
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).mr(.bodyLarge).foregroundStyle(MR.ink)
                .lineLimit(2)
            Text(detail).mr(.note).foregroundStyle(MR.sub)
                .lineLimit(2)
        }
    }
}
