import SwiftUI
import PhotoCore

/// „Fix“: Summe des Monats, nächste Kündigungsfrist, dann die Zahlungen nach Tagen. Der Kreis rechts markiert eine
/// Zahlung als bezahlt; sie bucht eine Zeile mit `fixedID`, die `Budget.swift` nicht doppelt abzieht.
struct FixedView: View {
    @Environment(BudgetStore.self) private var store
    @State private var editing: FixedCost?
    @State private var noticeFor: FixedCost?

    var body: some View {
        let month = store.currentMonth
        let dues = store.fixedDues(month)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                MRTitle(T("fix.title"))
                if dues.isEmpty && later(dues).isEmpty {
                    Text(T("fix.empty")).mr(.bodyLarge).foregroundStyle(MR.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                } else {
                    total(dues).padding(.top, 14)
                    noticeCard
                    renewed
                    payments(dues).padding(.top, 22)
                    laterBlock(later(dues))
                }
                Button { editing = newCost(name: "", category: .other, rhythm: .monthly) } label: { Text(T("fix.add")) }
                    .buttonStyle(MRButtonStyle(kind: store.fixed.contains { !$0.isIncome } ? .frame : .primary))
                    .padding(.top, 26)
                    .accessibilityIdentifier("addFixed")
                suggestions.padding(.top, 14)
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 36)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .mrScreen()
        .sheet(item: $editing) { cost in
            FixedEditView(cost: cost, isNew: !store.fixed.contains { $0.id == cost.id }, today: store.today)
        }
        .confirmationDialog(noticeFor?.name ?? "", isPresented: Binding(get: { noticeFor != nil }, set: { if !$0 { noticeFor = nil } }),
                            titleVisibility: .visible) {
            if let cost = noticeFor {
                Button(T("notice.done")) {
                    store.markCancelled(cost)
                    Haptics.success()
                }
                Button(T("fix.edit")) { editing = cost }
            }
        } message: {
            Text(T("notice.done.hint"))
        }
        .onAppear {
            // Nur für Bildschirmfotos: Vertrag bearbeiten.
            if UserDefaults.standard.string(forKey: "shotOpen") == "contract" { editing = store.nextNotice?.cost }
        }
    }

    // MARK: Summe

    private func total(_ dues: [FixedDue]) -> some View {
        let sum = dues.reduce(Decimal(0)) { $0 + $1.amount }
        let open = dues.filter { !$0.booked }.reduce(Decimal(0)) { $0 + $1.amount }
        let yearly = store.fixed.filter { !$0.isIncome }.reduce(Decimal(0)) { $0 + $1.yearly }
        return VStack(alignment: .leading, spacing: 2) {
            Text(sum.shown(store.currency)).mr(.figure).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
            Text(open > 0 ? T("fix.openOf", open.shown(store.currency)) : T("fix.allPaid")).mr(.bodyLarge).foregroundStyle(MR.ink)
            Text(T("fix.perYear", yearly.shown(store.currency))).mr(.note).foregroundStyle(MR.sub)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Nächste Kündigungsfrist

    @ViewBuilder
    private var noticeCard: some View {
        if let next = store.nextNotice {
            Button { noticeFor = next.cost } label: {
                NoticeCard(name: next.cost.name, deadline: next.deadline.dayAndMonthName, days: days(until: next.deadline))
            }
            .buttonStyle(.plain)
            .padding(.top, 22)
        }
    }

    /// Verlängerte Verträge: Ohne neues Ende gibt es keine nächste Erinnerung. Keine zweite Farbfläche, nur eine Zeile.
    @ViewBuilder
    private var renewed: some View {
        let list = store.renewedContracts
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(list) { cost in
                    Button { editing = cost } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("notice.renewed", cost.name)).mr(.bodyLarge).foregroundStyle(MR.ink)
                            Text(T("notice.renewed.enter")).mr(.body).foregroundStyle(MR.ac)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                }
            }
            .padding(.top, 16)
        }
    }

    private func days(until day: Date) -> Int {
        let cal = Calendar.current
        return max(0, cal.dateComponents([.day], from: cal.startOfDay(for: store.today), to: cal.startOfDay(for: day)).day ?? 0)
    }

    // MARK: Zahlungen

    private func payments(_ dues: [FixedDue]) -> some View {
        let open = dues.filter { !$0.booked }
        let paid = dues.filter(\.booked)
        return VStack(alignment: .leading, spacing: 0) {
            // Was noch kommt, zuerst; Erledigtes tritt zurück.
            ForEach(open) { payment($0) }
            if !paid.isEmpty {
                Text(T("fix.paid")).mr(.dayHead).foregroundStyle(MR.sub)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, open.isEmpty ? 0 : 20)
                    .padding(.bottom, 2)
                ForEach(paid) { payment($0) }
            }
        }
    }

    private func payment(_ due: FixedDue) -> some View {
        let today = Calendar.current.startOfDay(for: store.today)
        let isLate = !due.booked && Calendar.current.startOfDay(for: due.due) < today
        return FixedDueRow(due: due, currency: store.currency, isLate: isLate, detail: due.due.near(store.today)) {
            if due.booked { store.unbookFixed(due) } else { store.bookFixed(due) }
            if due.booked { Haptics.tick() } else { Haptics.success() }
        } onEdit: {
            editing = due.cost
        }
    }

    /// Diesen Monat nicht fällig (z. B. Jahresverträge): mit dem nächsten Termin.
    private func later(_ dues: [FixedDue]) -> [FixedCost] {
        let now = Set(dues.map(\.cost.id))
        return store.fixed.filter { !$0.isIncome && !now.contains($0.id) }
    }

    @ViewBuilder
    private func laterBlock(_ costs: [FixedCost]) -> some View {
        if !costs.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                MRSectionHead(title: T("fix.later")).padding(.top, 24)
                ForEach(costs) { cost in
                    Button { editing = cost } label: {
                        BookingRow(title: cost.name, detail: cost.nextDue(from: store.today)?.dayMonthYear ?? T("fix.ended"),
                                   amount: cost.amount.shown(store.currency), income: false)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: Vorschläge

    /// Häufige Fixkosten, die noch fehlen.
    private var suggestions: some View {
        let names = Set(store.fixed.map(\.name))
        let open = FixedSuggestion.allCases.filter { !names.contains($0.title) }.prefix(5)
        return FlowLayout(spacing: 8) {
            ForEach(Array(open)) { s in
                Button { editing = newCost(name: s.title, category: s.category, rhythm: s.rhythm) } label: {
                    MRPill(title: s.title, glyph: .plus).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func newCost(name: String, category: Category, rhythm: FixedCost.Rhythm) -> FixedCost {
        FixedCost(name: name, amount: 0, category: category, rhythm: rhythm, firstDue: store.today.noon())
    }
}

/// Hinweis „Handyvertrag: kündigen bis 1. Januar“.
struct NoticeCard: View {
    let name: String
    let deadline: String
    let days: Int

    var body: some View {
        MRRow(minHeight: 60) {
            VStack(alignment: .leading, spacing: 2) {
                Text(name).mr(.bodyLarge).foregroundStyle(MR.ink)
                Text(T("notice.until", deadline)).mr(.body).foregroundStyle(MR.ac)
            }
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.leading)
        } value: {
            Text(days == 0 ? T("day.today") : days == 1 ? T("day.tomorrow") : T("notice.days", days)).mr(.bodyStrong).foregroundStyle(MR.ac)
                .fixedSize()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
        .background(MR.tint, in: RoundedRectangle(cornerRadius: MR.radius, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Eine Zahlung: antippen öffnet sie, der Kreis markiert sie als bezahlt.
struct FixedDueRow: View {
    let due: FixedDue
    let currency: String
    /// Termin vorbei, aber noch nicht als bezahlt markiert.
    let isLate: Bool
    let detail: String
    let onToggle: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 6) {
            Button(action: onEdit) {
                BookingRow(title: due.cost.name, detail: isLate ? T("fix.late", detail) : detail, amount: due.amount.shown(currency), income: false,
                           quiet: due.booked)
            }
            .buttonStyle(.plain)
            Button(action: onToggle) {
                PaidMark(isOn: due.booked).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.trailing, -10)
            .accessibilityLabel(due.cost.name + ", " + T("fix.status.paid"))
            .accessibilityValue(T(due.booked ? "common.yes" : "common.no"))
            .accessibilityIdentifier("paid-" + due.cost.name)
        }
    }
}

/// Fixkosten: offen als Kreis, bezahlt nur noch als feiner Haken.
struct PaidMark: View {
    let isOn: Bool

    var body: some View {
        if isOn {
            MRGlyphShape(glyph: .check).stroke(MR.ac, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .frame(width: 16, height: 16)
                .accessibilityHidden(true)
        } else {
            PaidCircle(isOn: false)
        }
    }
}

/// Kreis zum Abhaken in der Prüfliste des Kontoauszugs und bei den Tarifen.
struct PaidCircle: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            if isOn {
                Circle().fill(MR.btn)
                MRGlyphShape(glyph: .check).stroke(MR.onBtn, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)).padding(4)
            } else {
                Circle().strokeBorder(MR.mute, lineWidth: 1.5)
            }
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }
}

/// Fixkosten anlegen oder bearbeiten: Betrag, Rhythmus, Tag, Vertrag.
struct FixedEditView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var cost: FixedCost
    @State private var amountInput: AmountInput
    @State private var hasEnd: Bool
    @State private var end: Date
    @State private var renews: Bool
    @State private var next: Date
    @State private var picking: Picking?
    @State private var confirmDelete = false
    let isNew: Bool
    private let oldNext: Date

    private enum Picking: String, Identifiable {
        case next, end
        var id: String { rawValue }
    }

    init(cost: FixedCost, isNew: Bool, today: Date) {
        let due = cost.nextDue(from: today) ?? cost.firstDue
        _cost = State(initialValue: cost)
        _amountInput = State(initialValue: AmountInput(cost.amount))
        _hasEnd = State(initialValue: cost.contractEnd != nil)
        _end = State(initialValue: cost.contractEnd ?? Calendar.current.date(byAdding: .year, value: 1, to: today) ?? today)
        _renews = State(initialValue: cost.contractEnd == nil ? true : cost.renewsItself)
        _next = State(initialValue: due)
        oldNext = due
        self.isNew = isNew
    }

    private var amount: Decimal { amountInput.value ?? 0 }

    var body: some View {
        MRForm(title: isNew ? T("fix.add") : T("fix.edit"), canSave: amount > 0 && !cost.name.trimmed.isEmpty,
               onCancel: { dismiss() }, onSave: save) {
            TextField(T("fix.name"), text: $cost.name, prompt: MRPrompt(T("fix.name")))
                .font(MR.font(.bodyLarge))
                .foregroundStyle(MR.ink)
                .frame(minHeight: 60)
                .submitLabel(.done)
            MRRule()
            MRRow { label(T("edit.amount")) } value: {
                MRAmountField(label: T("edit.amount"), text: $amountInput.text, currency: store.currency)
            }
            MRRule()
            Menu {
                ForEach(FixedCost.Rhythm.allCases, id: \.self) { r in Button(T("rhythm.\(r.rawValue)")) { cost.rhythm = r } }
            } label: { choice(T("fix.rhythm"), T("rhythm.\(cost.rhythm.rawValue)")) }
            MRRule()
            Button { picking = .next } label: { choice(T("fix.firstDue"), next.dayMonthYear) }.buttonStyle(.plain)
            MRRule()
            Menu {
                ForEach(Category.fixed) { c in Button(c.title) { cost.category = c } }
            } label: { choice(T("receipt.category"), cost.category.title) }
            MRRule()
            contract
            if !isNew {
                Button { confirmDelete = true } label: { MRLink(T("fix.delete"), color: MR.over) }
                    .buttonStyle(.plain)
                    .padding(.top, 24)
            }
        }
        .sheet(item: $picking) { kind in
            switch kind {
            case .next: DayPicker(title: T("fix.firstDue"), date: $next)
            case .end: DayPicker(title: T("fix.end"), date: $end)
            }
        }
        .confirmationDialog(T("fix.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("fix.delete"), role: .destructive) {
                store.deleteFixed(cost)
                dismiss()
            }
        }
    }

    // MARK: Vertrag

    @ViewBuilder
    private var contract: some View {
        toggle(T("fix.hasEnd"), $hasEnd)
        if hasEnd {
            MRRule()
            Button { picking = .end } label: { choice(T("fix.end"), end.dayMonthYear) }.buttonStyle(.plain)
            MRRule()
            toggle(T("fix.renews"), $renews)
            if renews {
                MRRule()
                Menu {
                    ForEach([0, 1, 2, 3, 6, 12], id: \.self) { months in Button(noticeText(months)) { cost.noticeMonths = months } }
                } label: { choice(T("fix.noticePeriod"), noticeText(cost.noticeMonths)) }
            }
            MRRule()
            Text(contractHint).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    private func noticeText(_ months: Int) -> String {
        months == 0 ? T("fix.notice.none") : months == 1 ? T("fix.notice.one") : T("fix.notice.months", months)
    }

    /// Sagt vor dem Sichern, was die Angaben bewirken.
    private var contractHint: String {
        guard renews else { return T("fix.hint.ends", end.dayMonthYear) }
        let preview = edited
        if let deadline = preview.openNotice(now: store.today) { return T("fix.hint.remind", deadline.dayMonthYear) }
        if cost.noticeMonths > 0 { return T("fix.hint.past") }
        return T("fix.hint.renews")
    }

    /// Der Vertrag mit den Angaben dieses Blatts.
    private var edited: FixedCost {
        var result = cost
        result.amount = amount
        result.name = cost.name.trimmed
        result.contractEnd = hasEnd ? end : nil
        result.renews = hasEnd ? renews : nil
        if !hasEnd { result.noticeMonths = 0 }
        if isNew {
            result.firstDue = next
        } else if !Calendar.current.isDate(next, inSameDayAs: oldNext) {
            result = result.moved(from: oldNext, to: next)
        }
        return result
    }

    private func label(_ text: String) -> some View {
        Text(text).mr(.bodyLarge).foregroundStyle(MR.ink).fixedSize(horizontal: false, vertical: true)
    }

    private func choice(_ title: String, _ value: String) -> some View {
        MRRow { label(title) } value: {
            HStack(spacing: 6) {
                Text(value).mr(.bodyLarge).multilineTextAlignment(.leading)
                MRIcon(glyph: .chevronDown, size: 14)
            }
            .foregroundStyle(MR.ac)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func toggle(_ title: String, _ isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { label(title) }
            .toggleStyle(MRToggleStyle())
            .frame(minHeight: 60)
    }

    private func save() {
        let result = edited
        guard result.amount > 0, !result.name.isEmpty else { return }
        store.upsertFixed(result)
        Haptics.success()
        // Erst jetzt gibt es eine Frist, an die sich erinnern lässt: der passende Moment für die Frage.
        if result.openNotice(now: store.today) != nil { Task { await NoticeReminders.askAndRefresh(store) } }
        dismiss()
    }
}
