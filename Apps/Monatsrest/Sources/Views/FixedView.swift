import SwiftUI
import PhotoCore

/// „Fix“ – Tagspur 6-b „Terminspur“ (`entwuerfe/astra/fix-b.jpg`): Summe dieses Monats, nächste Kündigungsfrist,
/// dann die Zahlungstage als senkrechte Spur. Jede Fälligkeit ist „berücksichtigt“ (kommt noch, schon vom Monatsrest
/// abgezogen), „fällig“ (Termin erreicht, noch nicht als bezahlt markiert) oder „bezahlt“. Bezahlt markieren bucht eine
/// Zeile mit `fixedID`; die Rechnung in `Budget.swift` zieht sie nicht doppelt ab.
struct FixedView: View {
    @Environment(BudgetStore.self) private var store
    @State private var editing: FixedCost?
    @State private var asking: FixedDue?

    var body: some View {
        let month = store.currentMonth
        let dues = store.fixedDues(month)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                totalBlock(month, dues: dues)
                    .padding(.top, 14)
                noticeCard
                MRSectionHead(title: T("fix.days"))
                    .padding(.top, 26)
                track(dues)
                    .padding(.top, 10)
                footer(month, dues: dues)
                    .padding(.top, 8)
                notThisMonth(dues)
                    .padding(.top, 18)
                suggestions
                    .padding(.top, 18)
            }
            .padding(.horizontal, 24)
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

    // MARK: Kopf und Summe

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(T("fix.title")).mr(.title).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button { editing = newCost(name: "", category: .other, rhythm: .monthly) } label: {
                MRLink(T("fix.new"))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("fix.add"))
        }
    }

    /// „In diesem Monat berücksichtigt“ = alle Fälligkeiten des Monats (genau das, was der Monatsrest abzieht).
    private func totalBlock(_ month: BudgetMonth, dues: [FixedDue]) -> some View {
        let costs = store.fixed.filter { !$0.isIncome }
        let thisMonth = dues.reduce(Decimal(0)) { $0 + $1.cost.amount }
        let yearly = costs.reduce(Decimal(0)) { $0 + $1.yearly }
        let average = costs.reduce(Decimal(0)) { $0 + $1.monthlyShare }
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("fix.counted", month.start.monthName)).mr(.body).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            Text(thisMonth.money(store.currency)).mr(.figure).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
            Text(T("fix.countYear", costs.count, yearly.money(store.currency))).mr(.body).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            if (average - thisMonth).double.magnitude >= 0.01 {
                Text(T("fix.average", average.money(store.currency))).mr(.note).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Nächste Kündigungsfrist

    private var nextNotice: (cost: FixedCost, deadline: Date)? {
        let now = store.now()
        var best: (cost: FixedCost, deadline: Date)?
        for cost in store.fixed where !cost.isIncome {
            guard let deadline = cost.noticeDeadline(), deadline > now else { continue }
            if best == nil || deadline < (best?.deadline ?? deadline) {
                best = (cost: cost, deadline: deadline)
            }
        }
        return best
    }

    @ViewBuilder
    private var noticeCard: some View {
        if let next = nextNotice {
            Button { editing = next.cost } label: {
                NoticeCard(name: next.cost.name,
                           deadline: next.deadline.formatted(.dateTime.day().month(.wide).locale(MRLanguage.locale)),
                           detail: noticeDetail(next.cost))
            }
            .buttonStyle(.plain)
            .padding(.top, 24)
        }
    }

    private func noticeDetail(_ cost: FixedCost) -> String {
        let end = cost.contractEnd?.formatted(.dateTime.day().month(.wide).year().locale(MRLanguage.locale)) ?? ""
        return T("fix.noticeDetail", end, cost.noticeMonths)
    }

    // MARK: Terminspur

    private func status(_ due: FixedDue) -> FixedStatus {
        if due.booked { return .paid }
        let today = Calendar.current.startOfDay(for: store.now())
        return due.due <= today ? .due : .counted
    }

    @ViewBuilder
    private func track(_ dues: [FixedDue]) -> some View {
        if dues.isEmpty {
            Text(T("fix.none")).mr(.body).foregroundStyle(MR.sub).padding(.vertical, 8)
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(dues.enumerated()), id: \.element.id) { index, due in
                    Button { asking = due } label: {
                        FixedTrackRow(date: due.due.dayMonth,
                                      name: due.cost.name,
                                      detail: detail(due),
                                      amount: due.cost.amount.money(store.currency),
                                      status: status(due),
                                      isFirst: index == 0,
                                      isLast: index == dues.count - 1)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(due.booked ? T("fix.unbook") : T("fix.book.hint"))
                }
            }
        }
    }

    /// „monatlich · kündigen bis 30.11.2026“ oder „monatlich“.
    private func detail(_ due: FixedDue) -> String {
        let rhythm = T("rhythm.\(due.cost.rhythm.rawValue)")
        if let deadline = due.cost.noticeDeadline(), deadline > store.now() {
            return rhythm + " · " + T("fix.notice", deadline.dayMonthYear)
        }
        return rhythm
    }

    /// „Im Dezember noch fällig: 175,00 €. Im Monatsrest bereits berücksichtigt.“ und die Erklärung der drei Zustände.
    private func footer(_ month: BudgetMonth, dues: [FixedDue]) -> some View {
        let open = dues.filter { !$0.booked }.reduce(Decimal(0)) { $0 + $1.cost.amount }
        return VStack(alignment: .leading, spacing: 6) {
            Text(T("fix.stillDue", month.start.monthName, open.money(store.currency)))
                .mr(.pill).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("fix.legend")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Fixkosten, die diesen Monat nicht fällig sind (z. B. Jahresverträge).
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
                            Text(cost.name).mr(.note).foregroundStyle(MR.ac)
                                .frame(minHeight: 32)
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

/// Stand einer Fälligkeit im Monat.
enum FixedStatus {
    /// Kommt noch, schon vom Monatsrest abgezogen.
    case counted
    /// Termin erreicht, noch nicht als bezahlt markiert.
    case due
    /// Als bezahlt markiert.
    case paid

    var titleKey: String {
        switch self {
        case .counted: return "fix.status.counted"
        case .due: return "fix.status.due"
        case .paid: return "fix.status.paid"
        }
    }
}

/// Karte „Nächste Kündigungsfrist“ auf `surf`.
struct NoticeCard: View {
    let name: String
    let deadline: String
    let detail: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("fix.nextNotice")).mr(.titleSmall).foregroundStyle(MR.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                MRIcon(glyph: .chevronRight, size: 14).foregroundStyle(MR.ac)
            }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(name).mr(.body).foregroundStyle(MR.ink).lineLimit(1)
                    Spacer(minLength: 8)
                    Text(deadline).mr(.bodyBold).foregroundStyle(MR.ac).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).mr(.body).foregroundStyle(MR.ink)
                    Text(deadline).mr(.bodyBold).foregroundStyle(MR.ac)
                }
            }
            Text(detail).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .mrSurface()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Eine Zeile der Terminspur: Datum · Spur mit Punkt · Name und Stand · Betrag.
/// Punkt: berücksichtigt `ac`, fällig `over`, bezahlt `sub` (Betrag dann gedämpft).
struct FixedTrackRow: View {
    let date: String
    let name: String
    let detail: String
    let amount: String
    let status: FixedStatus
    let isFirst: Bool
    let isLast: Bool

    private var dotColor: Color {
        switch status {
        case .counted: return MR.ac
        case .due: return MR.over
        case .paid: return MR.sub
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            Text(date).mr(.value).foregroundStyle(status == .paid ? MR.sub : MR.ink)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 58, alignment: .leading)
                .padding(.top, 14)
            FixedTrackLine(color: dotColor, isFirst: isFirst, isLast: isLast)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 4) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(name).mr(.bodyLarge).foregroundStyle(MR.ink).lineLimit(1)
                        Spacer(minLength: 8)
                        amountText
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name).mr(.bodyLarge).foregroundStyle(MR.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        amountText
                    }
                }
                statusLine
            }
            .padding(.top, 14)
            .padding(.bottom, 16)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var amountText: some View {
        Text(amount).mr(.money).foregroundStyle(status == .paid ? MR.sub : MR.ink).lineLimit(1)
    }

    private var statusLine: some View {
        (Text(T(status.titleKey)).font(MR.font(.noteStrong)).foregroundStyle(dotColor)
            + Text(verbatim: " · " + detail).font(MR.font(.note)).foregroundStyle(MR.sub))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Senkrechte Spur (1 pt `line`) mit Punkt (r 3) auf Höhe der Zeilenschrift.
struct FixedTrackLine: View {
    let color: Color
    let isFirst: Bool
    let isLast: Bool

    var body: some View {
        let line = MR.line
        Canvas { ctx, size in
            let x: CGFloat = 5
            let dotY: CGFloat = 24
            var path = Path()
            path.move(to: CGPoint(x: x, y: isFirst ? dotY : 0))
            path.addLine(to: CGPoint(x: x, y: isLast ? dotY : size.height))
            ctx.stroke(path, with: .color(line), lineWidth: 1)
            let dot = CGRect(x: x - 3, y: dotY - 3, width: 6, height: 6)
            ctx.fill(Path(ellipseIn: dot), with: .color(color))
        }
        .accessibilityHidden(true)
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
            .tint(MR.active)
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
