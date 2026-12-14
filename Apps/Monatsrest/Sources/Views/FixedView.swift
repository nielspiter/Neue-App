import SwiftUI
import PhotoCore

/// „Fix“ – Platz 1 v2 „Monats-Linie + kommt noch/bezahlt“ (`entwuerfe/bilder/fix-2.jpg`).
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
            VStack(alignment: .leading, spacing: 22) {
                MRHeader(title: T("tab.fixed"), subtitle: T("fix.deducted")) {
                    Button { editing = newCost(name: "", category: .other, rhythm: .monthly) } label: { MRRoundIcon(glyph: .plus) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("fix.add"))
                }
                total(monthly)
                FixedLine(month: month, dues: dues, today: store.now())
                section(T("fix.section.coming"), open, paid: false)
                if !paid.isEmpty {
                    section(T("fix.section.paid"), paid, paid: true)
                }
                notThisMonth(dues)
                suggestions
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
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

    // MARK: Summe

    private func total(_ monthly: Decimal) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(monthly.money(store.currency)).mr(.figure).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
            Text(T("fix.inMonth")).mr(.bodyLarge).foregroundStyle(MR.sub)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Listen

    private func section(_ title: String, _ list: [FixedDue], paid: Bool) -> some View {
        let sum = list.reduce(Decimal(0)) { $0 + $1.cost.amount }
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                MRField(title)
                Spacer()
                Text(sum.money(store.currency)).mr(.moneySmall).foregroundStyle(MR.sub)
            }
            .padding(.bottom, 8)
            MRRule()
            if list.isEmpty {
                Text(T("fix.none")).mr(.note).foregroundStyle(MR.sub).padding(.vertical, 12)
            }
            ForEach(list) { due in
                Button { asking = due } label: {
                    dueRow(due, paid: paid)
                }
                .buttonStyle(.plain)
                .accessibilityHint(paid ? T("fix.unbook") : T("fix.book.hint"))
                MRRule()
            }
        }
    }

    private func dueRow(_ due: FixedDue, paid: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(verbatim: "\(due.due.dayNumber).").mr(.note).foregroundStyle(MR.mute)
                .frame(width: 28, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(due.cost.name).mr(.body).foregroundStyle(MR.ink)
                if let deadline = due.cost.noticeDeadline(), deadline > store.now() {
                    Text(T("fix.notice", deadline.dayMonthYear)).mr(.note).foregroundStyle(MR.over)
                } else {
                    Text(T("rhythm.\(due.cost.rhythm.rawValue)")).mr(.note).foregroundStyle(MR.sub)
                }
            }
            Spacer(minLength: 6)
            Text(due.cost.amount.money(store.currency))
                .mr(.money)
                .foregroundStyle(paid ? MR.mute : MR.ink)
        }
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }

    /// Fixkosten, die diesen Monat nicht fällig sind (z. B. Jahresverträge): „zurückgelegt“.
    @ViewBuilder
    private func notThisMonth(_ dues: [FixedDue]) -> some View {
        let dueIDs = Set(dues.map(\.cost.id))
        let rest = store.fixed.filter { !$0.isIncome && !dueIDs.contains($0.id) }
        if !rest.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("fix.reserved", rest.map { $0.name + " " + $0.monthlyShare.money(store.currency) }.joined(separator: " · ")))
                    .mr(.note).foregroundStyle(MR.mute)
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

    // MARK: Vorschläge

    private var suggestions: some View {
        FlowLayout(spacing: 8) {
            ForEach(FixedSuggestion.quick) { s in
                Button { editing = newCost(name: s.title, category: s.category, rhythm: s.rhythm) } label: {
                    MRPill(title: s.title, glyph: .plus)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func newCost(name: String, category: Category, rhythm: FixedCost.Rhythm) -> FixedCost {
        FixedCost(name: name, amount: 0, category: category, rhythm: rhythm, firstDue: Calendar.current.startOfDay(for: store.now()))
    }
}

/// Monats-Linie: waagrecht 1 pt `line`, bis heute 1,5 pt `ink`; Abbuchungstage als Kreis (ab 100 € größer):
/// bezahlt gefüllt `ink`, kommend Umriss `over`; Heute-Strich `ac` mit „heute“; Tageszahlen darüber.
struct FixedLine: View {
    let month: BudgetMonth
    let dues: [FixedDue]
    let today: Date

    /// Ein Abbuchungstag mit Summe und Stand.
    struct Mark {
        let index: Int
        let day: Int
        let sum: Decimal
        let paid: Bool
    }

    var body: some View {
        let cal = Calendar.current
        let days = month.days()
        let todayStart = cal.startOfDay(for: today)
        let todayIndex = days.firstIndex(of: todayStart) ?? (todayStart < (days.first ?? todayStart) ? 0 : max(0, days.count - 1))
        let marks = Self.marks(days: days, dues: dues, cal: cal)
        FixedLineCanvas(count: days.count, todayIndex: todayIndex, marks: marks, todayLabel: T("pad.today"))
            .frame(height: 64)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("tab.fixed"))
            .accessibilityValue(dues.map { $0.due.dayMonth + " " + $0.cost.name }.joined(separator: ", "))
    }

    private static func marks(days: [Date], dues: [FixedDue], cal: Calendar) -> [Mark] {
        var out: [Mark] = []
        for (i, day) in days.enumerated() {
            let onDay = dues.filter { cal.isDate($0.due, inSameDayAs: day) }
            guard !onDay.isEmpty else { continue }
            let sum = onDay.reduce(Decimal(0)) { $0 + $1.cost.amount }
            out.append(Mark(index: i, day: day.dayNumber, sum: sum, paid: onDay.allSatisfy(\.booked)))
        }
        return out
    }
}

/// Zeichnung der Monats-Linie (eigene Ansicht, damit der Compiler den Ausdruck schnell prüft).
struct FixedLineCanvas: View {
    let count: Int
    let todayIndex: Int
    let marks: [FixedLine.Mark]
    let todayLabel: String

    var body: some View {
        let style = MR
        let ink = style.ink
        let line = style.line
        let over = style.over
        let ac = style.ac
        let bg = style.bg
        let sub = style.sub
        let small = style.font(.caption)
        let strong = style.font(.captionStrong)
        Canvas { ctx, size in
            let pad: CGFloat = 7
            let y: CGFloat = 30
            let span = max(1, CGFloat(count - 1))
            func x(_ i: Int) -> CGFloat { pad + (size.width - 2 * pad) * CGFloat(i) / span }
            var base = Path()
            base.move(to: CGPoint(x: pad, y: y))
            base.addLine(to: CGPoint(x: size.width - pad, y: y))
            ctx.stroke(base, with: .color(line), lineWidth: 1)
            var done = Path()
            done.move(to: CGPoint(x: pad, y: y))
            done.addLine(to: CGPoint(x: x(todayIndex), y: y))
            ctx.stroke(done, with: .color(ink), lineWidth: 1.5)
            var lastLabel: CGFloat = -100
            for mark in marks {
                let cx = x(mark.index)
                let r: CGFloat = mark.sum >= 100 ? 6 : 4
                let circle = Path(ellipseIn: CGRect(x: cx - r, y: y - r, width: r * 2, height: r * 2))
                if mark.paid {
                    ctx.fill(circle, with: .color(ink))
                } else {
                    ctx.fill(circle, with: .color(bg))
                    ctx.stroke(circle, with: .color(over), lineWidth: 1.25)
                }
                if cx - lastLabel >= 20 {
                    ctx.draw(Text(verbatim: "\(mark.day).").font(small).foregroundColor(sub), at: CGPoint(x: cx, y: 10), anchor: .center)
                    lastLabel = cx
                }
            }
            let tx = x(todayIndex)
            var todayLine = Path()
            todayLine.move(to: CGPoint(x: tx, y: y - 12))
            todayLine.addLine(to: CGPoint(x: tx, y: y + 10))
            ctx.stroke(todayLine, with: .color(ac), lineWidth: 1.5)
            let labelX = min(max(tx, 18), size.width - 18)
            ctx.draw(Text(todayLabel).font(strong).foregroundColor(ink), at: CGPoint(x: labelX, y: y + 22), anchor: .center)
        }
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
            .tint(MR.ink)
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
