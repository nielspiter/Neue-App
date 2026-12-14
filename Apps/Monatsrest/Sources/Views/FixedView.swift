import SwiftUI
import PhotoCore

/// „Fix“ – Platz 1 Variante 2 „Fixkosten-Kalender“ (`entwuerfe/bilder/fix-2.jpg`).
struct FixedView: View {
    @Environment(BudgetStore.self) private var store
    @State private var editing: FixedCost?
    @State private var asking: FixedDue?

    var body: some View {
        let month = store.currentMonth
        let dues = store.fixedDues(month)
        let open = dues.filter { !$0.booked }
        let paid = dues.filter(\.booked)
        let monthly = store.fixed.filter { !$0.isIncome }.reduce(Decimal(0)) { $0 + $1.monthlyShare }
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("tab.fixed")).mr(.title).foregroundStyle(MR.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        (Text(monthly.money(store.currency)).font(MR.font(.moneyLarge)) + Text(" / " + T("fix.perMonth")).font(MR.font(.moneySmall)))
                            .foregroundStyle(MR.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    Text(T("fix.deducted")).mr(.note).foregroundStyle(MR.sub)
                }
                FixedCalendar(month: month, dues: dues, today: store.now())
                section(T("fix.coming", open.reduce(Decimal(0)) { $0 + $1.cost.amount }.money(store.currency)), open, paid: false)
                if !paid.isEmpty {
                    section(T("fix.paid", paid.reduce(Decimal(0)) { $0 + $1.cost.amount }.money(store.currency)), paid, paid: true)
                }
                notThisMonth(dues)
                quickButtons
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .mrScreen()
        .sheet(item: $editing) { cost in
            FixedEditView(cost: cost, isNew: !store.fixed.contains { $0.id == cost.id })
        }
        .confirmationDialog(asking.map { $0.cost.name } ?? "", isPresented: Binding(get: { asking != nil }, set: { if !$0 { asking = nil } }),
                            titleVisibility: .visible) {
            if let due = asking {
                if due.booked {
                    Button(T("fix.unbook")) { store.unbookFixed(due); asking = nil }
                } else {
                    Button(T("fix.book", due.cost.amount.money(store.currency))) {
                        store.bookFixed(due)
                        Haptics.success()
                        asking = nil
                    }
                }
                Button(T("fix.edit")) {
                    editing = due.cost
                    asking = nil
                }
            }
        }
    }

    // MARK: Listen

    private func section(_ title: String, _ list: [FixedDue], paid: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MRField(title).padding(.bottom, 6)
            MRRule(strong: true)
            if list.isEmpty {
                Text(T("fix.none")).mr(.note).foregroundStyle(MR.sub).padding(.vertical, 10)
            }
            ForEach(list) { due in
                Button { asking = due } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(verbatim: "\(due.due.dayNumber).").mr(.moneyLarge).foregroundStyle(MR.ink)
                            .frame(width: 40, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(due.cost.name).mr(.bodyBold).foregroundStyle(MR.ink)
                            if let deadline = due.cost.noticeDeadline(), deadline > store.now() {
                                Text(T("fix.notice", deadline.dayMonthYear)).mr(.noteStrong).foregroundStyle(MR.warn)
                            } else {
                                Text(T("rhythm.\(due.cost.rhythm.rawValue)")).mr(.note).foregroundStyle(MR.sub)
                            }
                        }
                        Spacer(minLength: 6)
                        Text(due.cost.amount.money(store.currency))
                            .mr(.money)
                            .strikethrough(paid)
                            .foregroundStyle(paid ? MR.sub : MR.ink)
                    }
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(paid ? T("fix.unbook") : T("fix.book.hint"))
                MRRule()
            }
        }
    }

    /// Fixkosten, die diesen Monat nicht fällig sind (z. B. Jahresverträge): „zurückgelegt“.
    @ViewBuilder
    private func notThisMonth(_ dues: [FixedDue]) -> some View {
        let dueIDs = Set(dues.map(\.cost.id))
        let rest = store.fixed.filter { !$0.isIncome && !dueIDs.contains($0.id) }
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("fix.reserved", rest.map { $0.name + " " + $0.monthlyShare.money(store.currency) }.joined(separator: " · ")))
                    .mr(.note).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
                FlowLayout(spacing: 6) {
                    ForEach(rest) { cost in
                        Button { editing = cost } label: {
                            Text(cost.name).mr(.note).underline().foregroundStyle(MR.ink)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: Knöpfe

    private var quickButtons: some View {
        FlowLayout(spacing: 8) {
            Button { editing = newCost(name: "", category: .other, rhythm: .monthly) } label: {
                HStack(spacing: 6) {
                    MRIcon(glyph: .plus, size: 14)
                    Text(T("fix.add")).mr(.bodyBold)
                }
                .foregroundStyle(MR.onAc)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .background(MR.ac, in: RoundedRectangle(cornerRadius: MR.radius, style: .continuous))
            }
            .buttonStyle(.plain)
            ForEach(FixedSuggestion.quick) { s in
                Button { editing = newCost(name: s.title, category: s.category, rhythm: s.rhythm) } label: {
                    MRChip(title: s.title).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func newCost(name: String, category: Category, rhythm: FixedCost.Rhythm) -> FixedCost {
        FixedCost(name: name, amount: 0, category: category, rhythm: rhythm, firstDue: Calendar.current.startOfDay(for: store.now()))
    }
}

/// Kalender des Abrechnungsmonats: Tage mit Abbuchung zeigen die Summe; bezahlt = Rahmen + durchgestrichen,
/// kommt noch = `ac`-Fläche, heute 2-pt-Rahmen.
struct FixedCalendar: View {
    let month: BudgetMonth
    let dues: [FixedDue]
    let today: Date

    var body: some View {
        let cal = Calendar.current
        let days = month.days()
        let first = days.first ?? month.start
        let lead = (cal.component(.weekday, from: first) - cal.firstWeekday + 7) % 7
        let cells: [Date?] = Array(repeating: nil, count: lead) + days.map { Optional($0) }
        let todayStart = cal.startOfDay(for: today)
        let symbols = weekdaySymbols(cal)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
        VStack(spacing: 4) {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(Array(symbols.enumerated()), id: \.offset) { _, s in
                    Text(s).mr(.field).foregroundStyle(MR.sub).lineLimit(1).minimumScaleFactor(0.6)
                }
                ForEach(Array(cells.enumerated()), id: \.offset) { _, day in
                    if let day {
                        cell(day, cal: cal, today: todayStart)
                    } else {
                        Color.clear.frame(height: 44)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    /// Zweibuchstabige Wochentage in der gewählten Sprache, beginnend mit dem ersten Wochentag des iPhones.
    private func weekdaySymbols(_ cal: Calendar) -> [String] {
        var c = cal
        c.locale = MRLanguage.locale
        let symbols = c.shortWeekdaySymbols.map { String($0.prefix(2)) }
        guard symbols.count == 7 else { return symbols }
        let shift = min(max(cal.firstWeekday - 1, 0), 6)
        return Array(symbols[shift...]) + Array(symbols[..<shift])
    }

    private func cell(_ day: Date, cal: Calendar, today: Date) -> some View {
        let onDay = dues.filter { cal.isDate($0.due, inSameDayAs: day) }
        let sum = onDay.reduce(Decimal(0)) { $0 + $1.cost.amount }
        let allPaid = !onDay.isEmpty && onDay.allSatisfy(\.booked)
        let coming = !onDay.isEmpty && !allPaid
        let isToday = day == today
        return VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "\(day.dayNumber)").mr(.moneySmall)
            Spacer(minLength: 0)
            if !onDay.isEmpty {
                Text(sum.whole).mr(.moneySmall).bold()
                    .strikethrough(allPaid)
                    .lineLimit(1).minimumScaleFactor(0.6)
            }
        }
        .foregroundStyle(coming ? MR.onAc : MR.ink)
        .padding(4)
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
        .background(coming ? MR.ac : Color.clear)
        .overlay(Rectangle().strokeBorder(isToday ? MR.ink : (allPaid ? MR.line : MR.hair), lineWidth: isToday ? 2 : (allPaid ? MR.border : 1)))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.dayMonth + (onDay.isEmpty ? "" : ": " + onDay.map(\.cost.name).joined(separator: ", ")))
    }
}

/// Fixkosten anlegen oder bearbeiten (Betrag, Rhythmus, Tag, Kündigungsfrist).
struct FixedEditView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var cost: FixedCost
    @State private var amountText: String
    @State private var hasEnd: Bool
    @State private var confirmDelete = false
    let isNew: Bool

    init(cost: FixedCost, isNew: Bool) {
        _cost = State(initialValue: cost)
        _amountText = State(initialValue: cost.amount > 0 ? cost.amount.plain : "")
        _hasEnd = State(initialValue: cost.contractEnd != nil)
        self.isNew = isNew
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("fix.name"), text: $cost.name)
                    HStack {
                        Text(T("edit.amount")).mr(.body)
                        Spacer()
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .font(MR.font(.moneyLarge))
                        Text(MRCurrency.symbol(store.currency)).mr(.money)
                    }
                    Picker(T("fix.rhythm"), selection: $cost.rhythm) {
                        ForEach(FixedCost.Rhythm.allCases, id: \.self) { r in
                            Text(T("rhythm.\(r.rawValue)")).tag(r)
                        }
                    }
                    DatePicker(T("fix.firstDue"), selection: $cost.firstDue, displayedComponents: .date)
                    Picker(T("edit.category"), selection: $cost.category) {
                        ForEach(Category.fixed) { c in Text(c.title).tag(c) }
                    }
                }
                Section {
                    Stepper(value: $cost.noticeMonths, in: 0...24) {
                        Text(cost.noticeMonths == 0 ? T("fix.notice.none") : T("fix.notice.months", cost.noticeMonths)).mr(.body)
                    }
                    Toggle(T("fix.hasEnd"), isOn: $hasEnd)
                    if hasEnd {
                        DatePicker(T("fix.end"), selection: Binding(get: { cost.contractEnd ?? Date() }, set: { cost.contractEnd = $0 }),
                                   displayedComponents: .date)
                    }
                    if let deadline = previewDeadline {
                        Text(T("fix.notice", deadline.dayMonthYear)).mr(.noteStrong)
                    }
                } footer: {
                    Text(T("fix.yearly", yearly.money(store.currency))).mr(.note)
                }
                if !isNew {
                    Section {
                        Button(T("fix.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .mrScreen()
            .tint(MR.ac)
            .navigationTitle(isNew ? T("fix.add") : T("fix.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled((Decimal.parse(amountText) ?? 0) <= 0 || cost.name.trimmed.isEmpty)
                }
            }
            .confirmationDialog(T("fix.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("fix.delete"), role: .destructive) {
                    store.deleteFixed(cost)
                    dismiss()
                }
            }
        }
    }

    private var yearly: Decimal {
        var c = cost
        c.amount = Decimal.parse(amountText) ?? 0
        return c.yearly
    }

    private var previewDeadline: Date? {
        guard hasEnd else { return nil }
        var c = cost
        if c.contractEnd == nil { c.contractEnd = Date() }
        return c.noticeDeadline()
    }

    private func save() {
        guard let value = Decimal.parse(amountText), value > 0 else { return }
        var result = cost
        result.amount = value
        result.name = result.name.trimmed
        if !hasEnd { result.contractEnd = nil } else if result.contractEnd == nil { result.contractEnd = Date() }
        store.upsertFixed(result)
        Haptics.success()
        dismiss()
    }
}
