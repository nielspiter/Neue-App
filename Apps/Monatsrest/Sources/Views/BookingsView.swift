import SwiftUI
import PhotoCore

/// Was „Buchungen“ gerade zeigt.
struct BookingFilter: Equatable {
    /// Monate zurück (0 = laufender Monat).
    var offset = 0
    var category: Category?
    var source: Source = .all

    enum Source { case all, receipt, hand, bank }

    var isOpen: Bool { category == nil && source == .all }

    func matches(_ entry: Entry) -> Bool {
        if let category, entry.category != category { return false }
        switch source {
        case .all: return true
        case .receipt: return entry.source == .receipt
        case .hand: return entry.source == .hand
        case .bank: return entry.source == .bank || entry.bankKey != nil
        }
    }
}

/// „Buchungen“: Suche, Monat, Filter, dann die Tage mit ihren Buchungen.
struct BookingsView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @Binding var filter: BookingFilter
    @State private var query = ""

    var body: some View {
        let month = store.currentMonth.shifted(by: filter.offset)
        let list = filtered(store.entries(in: month))
        let days = grouped(list)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                MRTitle(T("tab.bookings"))
                search
                    .padding(.top, 18)
                controls(month)
                    .padding(.top, 8)
                if days.isEmpty { empty }
                ForEach(days, id: \.day) { block in
                    dayBlock(block.day, block.entries)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 36)
        }
        .scrollDismissesKeyboard(.immediately)
        .mrScreen()
    }

    /// Nichts gefunden oder noch nichts gebucht.
    private var empty: some View {
        let nothing = query.trimmed.isEmpty && filter.isOpen
        return VStack(alignment: .leading, spacing: 6) {
            Text(T(nothing ? "book.empty" : "book.noMatch")).mr(.bodyLarge).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            if nothing {
                Button { actions.importStatement() } label: { MRLink(T("plus.statement")) }.buttonStyle(.plain)
            } else {
                Button {
                    query = ""
                    filter = BookingFilter(offset: filter.offset)
                } label: { MRLink(T("book.showAll")) }
                    .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 28)
    }

    // MARK: Suche, Monat, Filter

    private var search: some View {
        HStack(spacing: 10) {
            MRIcon(glyph: .search, size: 19).foregroundStyle(MR.sub)
            TextField(T("book.search2"), text: $query, prompt: MRPrompt(T("book.search2")))
                .font(MR.font(.body))
                .foregroundStyle(MR.ink)
                .autocorrectionDisabled()
                .submitLabel(.search)
        }
        .padding(.horizontal, 15)
        .frame(minHeight: 48)
        .mrSurface()
    }

    private func controls(_ month: BudgetMonth) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 4) {
                MonthStepper(offset: $filter.offset, month: month, startDay: store.monthStartDay)
                Spacer(minLength: 8)
                filterMenu
            }
            VStack(alignment: .leading, spacing: 0) {
                MonthStepper(offset: $filter.offset, month: month, startDay: store.monthStartDay)
                filterMenu
            }
        }
    }

    private var filterTitle: String {
        if let category = filter.category { return category.title }
        switch filter.source {
        case .all: return T("book.f.all")
        case .receipt: return T("book.f.receipt")
        case .hand: return T("book.f.hand")
        case .bank: return T("book.f.bank")
        }
    }

    private var filterMenu: some View {
        Menu {
            Button(T("book.f.all")) { filter = BookingFilter(offset: filter.offset) }
            Button(T("book.f.receipt")) { filter = BookingFilter(offset: filter.offset, source: .receipt) }
            Button(T("book.f.hand")) { filter = BookingFilter(offset: filter.offset, source: .hand) }
            Button(T("book.f.bank")) { filter = BookingFilter(offset: filter.offset, source: .bank) }
            Menu(T("receipt.category")) {
                ForEach(Category.allCases) { c in
                    Button(c.title) { filter = BookingFilter(offset: filter.offset, category: c) }
                }
            }
        } label: {
            HStack(spacing: 5) {
                Text(filterTitle).mr(.body).lineLimit(1)
                MRIcon(glyph: .chevronDown, size: 14)
            }
            .foregroundStyle(MR.ac)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("book.filter") + ": " + filterTitle)
    }

    private func filtered(_ entries: [Entry]) -> [Entry] {
        let q = query.trimmed.lowercased()
        return entries.filter { e in
            guard filter.matches(e) else { return false }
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
        let date = day.dayAndMonthName
        let now = store.today
        if cal.isDate(day, inSameDayAs: now) { return T("pad.todayDate", date) }
        if let yesterday = cal.date(byAdding: .day, value: -1, to: now), cal.isDate(day, inSameDayAs: yesterday) {
            return T("pad.yesterdayDate", date)
        }
        return day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(MRLanguage.locale)).capitalizedFirst.keepingDayWithMonth
    }

    private func dayBlock(_ day: Date, _ entries: [Entry]) -> some View {
        let spent = entries.filter { !$0.isIncome && $0.source != .fixed }.reduce(Decimal(0)) { $0 + $1.amount }
        return VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(dayTitle(day)).mr(.note).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                if entries.count > 1, spent > 0 {
                    Text("−" + spent.shown(store.currency)).mr(.moneySmall).foregroundStyle(MR.sub).lineLimit(1)
                }
            }
            ForEach(entries) { entry in row(entry) }
        }
        .padding(.top, 24)
    }

    private func row(_ entry: Entry) -> some View {
        Button { actions.edit(entry) } label: {
            BookingRow(title: store.title(of: entry), detail: detail(entry),
                       amount: entry.amount.signedShown(store.currency, income: entry.isIncome), income: entry.isIncome)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(T("book.edit")) { actions.edit(entry) }
            Button(T("edit.delete"), role: .destructive) { actions.delete(entry) }
        }
    }

    /// „Lebensmittel · Bon vorhanden“, „Wohnen · aus Fixkosten“.
    private func detail(_ entry: Entry) -> String {
        switch entry.source {
        case .hand, .bank: return entry.category.title
        case .receipt: return entry.category.title + (entry.photo == nil ? "" : " · " + T("book.hasReceipt"))
        case .fixed: return entry.category.title + " · " + T("book.fromFixed")
        }
    }
}

/// ‹ Dezember 2026 › – blättert bis zum laufenden Monat.
struct MonthStepper: View {
    @Binding var offset: Int
    let month: BudgetMonth
    let startDay: Int

    var body: some View {
        HStack(spacing: 2) {
            Button { offset -= 1 } label: { arrow(.chevronLeft, MR.ink) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("book.prev"))
                .padding(.leading, -12)
            Text(title).mr(.bodyLarge).foregroundStyle(MR.ink).lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
            Button { offset = min(0, offset + 1) } label: { arrow(.chevronRight, offset < 0 ? MR.ink : MR.bar) }
                .buttonStyle(.plain)
                .disabled(offset >= 0)
                .accessibilityLabel(T("book.next"))
        }
    }

    private var title: String {
        startDay == 1 ? month.start.formatted(.dateTime.month(.wide).year().locale(MRLanguage.locale)).capitalizedFirst : month.rangeText
    }

    private func arrow(_ glyph: MRGlyph, _ color: Color) -> some View {
        MRIcon(glyph: glyph, size: 18).foregroundStyle(color)
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Buchungszeile: Name, darunter Tag oder Kategorie; Betrag rechts (bei großer Schrift darunter).
struct BookingRow: View {
    let title: String
    let detail: String
    let amount: String
    let income: Bool
    /// Erledigt: ruhige Schriftfarbe statt durchscheinend, damit alles gut lesbar bleibt.
    var quiet = false

    var body: some View {
        MRRow(minHeight: 58) {
            texts
        } value: {
            Text(amount).mr(.value).foregroundStyle(income ? MR.ok : quiet ? MR.sub : MR.ink).lineLimit(1).fixedSize()
        }
        .accessibilityElement(children: .combine)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).mr(.bodyLarge).foregroundStyle(quiet ? MR.sub : MR.ink)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
            Text(detail).mr(.note).foregroundStyle(MR.sub)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
    }
}
