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
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var filter: BookingFilter
    @State private var query = ""

    init(filter: Binding<BookingFilter>) {
        _filter = filter
        #if DEBUG
        // Bildschirmfotos: Suche ohne Treffer.
        _query = State(initialValue: UserDefaults.standard.string(forKey: "shotQuery") ?? "")
        #endif
    }

    var body: some View {
        let month = store.currentMonth.shifted(by: filter.offset)
        let days = grouped(filtered(store.entries(in: month)))
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                MRTitle(T("tab.bookings"))
                search.padding(.top, 12)
                controls(month).padding(.top, typeSize.isAccessibilitySize ? 24 : 8)
                if days.isEmpty { empty }
                ForEach(days, id: \.day) { block in
                    dayBlock(block.day, block.entries).padding(.top, typeSize.isAccessibilitySize ? 24 : block.day == days.first?.day ? 4 : 12)
                }
            }
            .padding(.horizontal, MRGrid.margin)
            .padding(.top, MRGrid.top)
            .padding(.bottom, 16)
        }
        .scrollDismissesKeyboard(.immediately)
        .mrScreen()
    }

    /// Nichts gefunden oder noch nichts gebucht.
    private var empty: some View {
        let nothing = query.trimmed.isEmpty && filter.isOpen
        return VStack(alignment: .leading, spacing: 0) {
            Text(T(nothing ? "book.empty" : "book.noMatch")).mr(.text).foregroundStyle(MR.sub).mrWrap()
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
        .padding(.top, 16)
    }

    // MARK: Suche, Monat, Filter

    private var search: some View {
        HStack(spacing: 10) {
            MRIcon(glyph: .search, size: 20).foregroundStyle(MR.sub)
            ZStack(alignment: .leading) {
                // Als eigener Text: Der Hinweis eines Feldes bricht bei großer Schrift nicht um, sondern wird abgeschnitten.
                if query.isEmpty {
                    Text(T("book.search2")).lineSpacing(typeSize.isAccessibilitySize ? 5 : 0).mr(.link).foregroundStyle(MR.mute).mrWrap().allowsHitTesting(false).accessibilityHidden(true)
                }
                TextField(T("book.search2"), text: $query, prompt: MRPrompt(""))
                    .font(MRType.link.font(typeSize))
                    .foregroundStyle(MR.ink)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .accessibilityLabel(T("book.search2"))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .background(MR.surf, in: RoundedRectangle(cornerRadius: 14, style: .circular))
    }

    private func controls(_ month: BudgetMonth) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                stepper(month)
                Spacer(minLength: 0)
                filterMenu
            }
            VStack(alignment: .leading, spacing: -4) {
                stepper(month)
                filterMenu
            }
        }
    }

    private func stepper(_ month: BudgetMonth) -> some View {
        MonthStepper(offset: $filter.offset, month: month, startDay: store.monthStartDay)
    }

    /// „Filter“, oder was gerade gewählt ist.
    private var filterTitle: String {
        if let category = filter.category { return category.title }
        switch filter.source {
        case .all: return T("book.filter")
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
                ForEach(store.ownCategories + Category.allCases) { c in
                    Button(c.title) { filter = BookingFilter(offset: filter.offset, category: c) }
                }
            }
        } label: {
            MRValue(text: filterTitle).lineLimit(1).fixedSize().frame(minHeight: 44).contentShape(Rectangle())
        }
        .accessibilityLabel(filter.isOpen ? filterTitle : T("book.filter") + ": " + filterTitle)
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

    /// „Heute“ oder „Di. 22. Dez.“, rechts die Tagessumme ab zwei Buchungen.
    private func dayBlock(_ day: Date, _ entries: [Entry]) -> some View {
        let spent = entries.filter { !$0.isIncome && $0.source != .fixed }.reduce(Decimal(0)) { $0 + $1.amount }
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(day.near(store.today)).mr(.note).mrWrap().accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if entries.count > 1, spent > 0 { Text((-spent).balance(store.currency)).mr(.note).lineLimit(1).fixedSize() }
            }
            .foregroundStyle(MR.sub)
            ForEach(entries) { entry in row(entry) }
        }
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

/// ‹ Dezember 2026: blättert zurück; der Pfeil nach vorn erscheint erst, wenn man zurückgeblättert hat.
struct MonthStepper: View {
    @Binding var offset: Int
    let month: BudgetMonth
    let startDay: Int

    var body: some View {
        HStack(spacing: 6) {
            Button { offset -= 1 } label: { arrow(.chevronLeft) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("book.prev"))
            Text(title).mr(.text).foregroundStyle(MR.ink).lineLimit(2).mrWrap()
            if offset < 0 {
                Button { offset = min(0, offset + 1) } label: { arrow(.chevronRight) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("book.next"))
            }
        }
        .padding(.leading, -6)
        .frame(minHeight: 44)
    }

    private var title: String {
        startDay == 1 ? month.start.formatted(.dateTime.month(.wide).year().locale(MRLanguage.locale)).capitalizedFirst : month.rangeText
    }

    private func arrow(_ glyph: MRGlyph) -> some View {
        MRIcon(glyph: glyph, size: 20, lineWidth: 1.8).foregroundStyle(MR.ac).mrTap(12, 12)
    }
}
