import SwiftUI
import PhotoCore

/// „Fix“: Summe des Monats, nächste Kündigungsfrist, dann was noch offen und was bezahlt ist. Der Kreis rechts markiert eine
/// Zahlung als bezahlt; sie bucht eine Zeile mit `fixedID`, die `Budget.swift` nicht doppelt abzieht.
struct FixedView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @State private var editing: FixedCost?
    @State private var noticeFor: FixedCost?

    var body: some View {
        let month = store.currentMonth
        let dues = store.fixedDues(month)
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    MRTitle(T("fix.title"))
                    if dues.isEmpty && later(dues).isEmpty { empty } else { content(dues) }
                    Color.clear.frame(height: 0).id("end")
                }
                .padding(.horizontal, MRGrid.margin)
                .padding(.top, MRGrid.top)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .task { await shotScroll(proxy) }
        }
        .mrScreen()
        .sheet(item: $editing) { cost in
            FixedEditView(cost: cost, isNew: !store.fixed.contains { $0.id == cost.id }, today: store.today, onDelete: remove)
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
        .task {
            // Nur für Bildschirmfotos: Vertrag bearbeiten, sobald die Seite steht.
            guard UserDefaults.standard.string(forKey: "shotOpen") == "contract" else { return }
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            editing = store.nextNotice?.cost
        }
    }

    /// Nur für Bildschirmfotos: der untere Teil.
    private func shotScroll(_ proxy: ScrollViewProxy) async {
        guard UserDefaults.standard.bool(forKey: "shotScroll") else { return }
        try? await Task.sleep(nanoseconds: 500_000_000)
        proxy.scrollTo("end", anchor: .bottom)
    }

    @ViewBuilder
    private var empty: some View {
        Text(T("fix.empty").mrTied).mr(.text).foregroundStyle(MR.sub).mrWrap().padding(.top, 12)
        suggestions(MRGrid.isSmall ? 5 : 7, own: true).padding(.top, 16)
    }

    @ViewBuilder
    private func content(_ dues: [FixedDue]) -> some View {
        total(dues).padding(.top, 12)
        noticeCard
        renewed
        payments(dues)
        laterBlock(later(dues))
        addButton.padding(.top, 16)
        suggestions(5).padding(.top, 12)
    }

    private var addButton: some View {
        Button(action: addOwn) { Text(T("fix.add")) }
            .buttonStyle(MRButtonStyle())
            .accessibilityIdentifier("addFixed")
    }

    // MARK: Summe

    private func total(_ dues: [FixedDue]) -> some View {
        let sum = dues.reduce(Decimal(0)) { $0 + $1.amount }
        let open = dues.filter { !$0.booked }.reduce(Decimal(0)) { $0 + $1.amount }
        let state = open > 0 ? T("fix.monthOpen", open.shown(store.currency)) : T("fix.monthPaid")
        let year = T("fix.perYear", store.fixedPerYear.shown(store.currency))
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("fix.thisMonth")).mr(.text).foregroundStyle(MR.sub).mrWrap()
            BigAmount(sum, currency: store.currency, type: .figure)
            Text(state).mr(.text).foregroundStyle(MR.ink).mrWrap()
            Text(year).mr(.note).foregroundStyle(MR.sub).mrWrap()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([T("fix.thisMonth") + ": " + sum.balance(store.currency), state, year].joined(separator: ", "))
    }

    // MARK: Nächste Kündigungsfrist

    @ViewBuilder
    private var noticeCard: some View {
        if let next = store.nextNotice {
            NoticeCard(name: next.cost.name, text: deadline(next.deadline)) { editing = next.cost } onCancelled: { noticeFor = next.cost }
                .padding(.top, 16)
        }
    }

    /// „kündbar bis Sa. 2. Jan., noch 9 Tage“, am letzten Tag und am Tag davor „(Heute)“, „(Morgen)“.
    private func deadline(_ day: Date) -> String {
        let left = days(until: day)
        let date = day.day(store.today)
        if left < 2 { return T("notice.untilDay", date, T(left == 0 ? "day.today" : "day.tomorrow")) }
        return T("notice.until", date, String(left))
    }

    /// Verlängerte Verträge: Ohne neues Ende gibt es keine nächste Erinnerung. Keine zweite Farbfläche, nur Satz und Verweis.
    @ViewBuilder
    private var renewed: some View {
        ForEach(store.renewedContracts) { cost in
            VStack(alignment: .leading, spacing: 0) {
                Text(T("notice.renewed", cost.name)).mr(.text).foregroundStyle(MR.ink).mrWrap()
                Button { editing = cost } label: { MRLink(T("notice.renewed.enter")) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(cost.name + ": " + T("notice.renewed.enter"))
            }
            .padding(.top, 16)
        }
    }

    private func days(until day: Date) -> Int {
        let cal = Calendar.app
        return max(0, cal.dateComponents([.day], from: cal.startOfDay(for: store.today), to: cal.startOfDay(for: day)).day ?? 0)
    }

    // MARK: Zahlungen

    /// Was noch kommt, zuerst; Erledigtes tritt zurück.
    @ViewBuilder
    private func payments(_ dues: [FixedDue]) -> some View {
        let open = dues.filter { !$0.booked }
        let paid = dues.filter(\.booked)
        if !open.isEmpty {
            MRSectionHead(title: T("fix.open")) { Text(T("fix.tapPaid")).mr(.note).foregroundStyle(MR.sub).lineLimit(1) }
                .padding(.top, store.nextNotice == nil && !store.renewedContracts.isEmpty ? 12 : 24)
                .padding(.bottom, 4)
            ForEach(open) { payment($0) }
        }
        if !paid.isEmpty {
            MRSectionHead(title: T("fix.paid")).padding(.top, open.isEmpty ? 24 : 16).padding(.bottom, 4)
            ForEach(paid) { payment($0) }
        }
    }

    private func payment(_ due: FixedDue) -> some View {
        let today = Calendar.app.startOfDay(for: store.today)
        let isLate = !due.booked && Calendar.app.startOfDay(for: due.due) < today
        return FixedDueRow(due: due, currency: store.currency, isLate: isLate, detail: due.due.near(store.today)) {
            toggle(due)
        } onEdit: {
            editing = due.cost
        }
    }

    /// Haken weg löscht die Buchung dahinter; sie kann aus dem Kontoauszug stammen oder eine Notiz tragen. Deshalb gibt es einen Weg zurück.
    private func toggle(_ due: FixedDue) {
        guard due.booked else {
            store.bookFixed(due)
            Haptics.success()
            return
        }
        guard let entry = store.unbookFixed(due) else { return }
        Haptics.tick()
        actions.undo(T("undo.deleted"), store.title(of: entry)) { store.restore(entry, paidFixed: true) }
    }

    private func remove(_ cost: FixedCost) {
        store.deleteFixed(cost)
        actions.undo(T("undo.fixedDeleted"), cost.name) { store.upsertFixed(cost) }
    }

    /// Diesen Monat nicht fällig (z. B. Jahresverträge): mit dem nächsten Termin.
    private func later(_ dues: [FixedDue]) -> [FixedCost] {
        let now = Set(dues.map(\.cost.id))
        return store.fixed.filter { !$0.isIncome && !now.contains($0.id) }
    }

    @ViewBuilder
    private func laterBlock(_ costs: [FixedCost]) -> some View {
        if !costs.isEmpty {
            MRSectionHead(title: T("fix.later")).padding(.top, 16).padding(.bottom, 4)
            ForEach(costs) { cost in
                Button { editing = cost } label: {
                    BookingRow(title: cost.name, detail: cost.nextDue(from: store.today)?.dayInYear(store.today) ?? T("fix.ended"),
                               amount: cost.amount.shown(store.currency))
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Vorschläge

    private func addOwn() { editing = newCost(name: "", category: .other, rhythm: .monthly) }

    /// Häufige Fixkosten, die noch fehlen; mit `own` darunter eine Zeile für eigene, wie auf den leeren Töpfen.
    private func suggestions(_ count: Int, own: Bool = false) -> some View {
        let names = Set(store.fixed.map(\.name))
        // Reihenfolge der Einrichtung, dann der Rest.
        let all = (FixedSuggestion.onboarding + FixedSuggestion.allCases).uniqued()
        let open = Array(all.filter { !names.contains($0.title) }.prefix(count))
        return VStack(spacing: 0) {
            ForEach(open) { s in
                MRPlusRow(title: s.title, first: s == open.first) { editing = newCost(name: s.title, category: s.category, rhythm: s.rhythm) }
            }
            if own { MRPlusRow(title: T("fix.own"), first: open.isEmpty, action: addOwn).accessibilityIdentifier("addFixed") }
        }
    }

    private func newCost(name: String, category: Category, rhythm: FixedCost.Rhythm) -> FixedCost {
        FixedCost(name: name, amount: 0, category: category, rhythm: rhythm, firstDue: store.today.noon())
    }
}

/// Nächste Kündigungsfrist, die einzige Farbfläche der Seite: Antippen öffnet den Vertrag, der Verweis fragt nach der Kündigung.
struct NoticeCard: View {
    let name: String
    let text: String
    let onEdit: () -> Void
    let onCancelled: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onEdit) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(name).mr(.strong).foregroundStyle(MR.ink)
                    Text(text).mr(.link).foregroundStyle(MR.ink)
                }
                .mrWrap()
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("fix.edit"))
            Button(action: onCancelled) { MRLink(T("notice.done")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("cancelled")
        }
        .padding(.top, 14)
        .padding(.bottom, 2)
        .padding(.horizontal, 18)
        .background(MR.tint, in: RoundedRectangle(cornerRadius: 18, style: .circular))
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
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        HStack(alignment: .center, spacing: 14) {
            Button(action: onEdit) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 0) {
                        RowTexts(title: due.cost.name, detail: isLate ? T("fix.late", detail) : detail, quiet: due.booked)
                        if large { amount }
                    }
                    Spacer(minLength: 0)
                    if !large { amount }
                }
                .padding(.vertical, large ? 16 : 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            Button(action: onToggle) {
                Group { if due.booked { MRTick() } else { MRCircle(isOn: false) } }.mrTap(10, 10)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(due.cost.name + ", " + T("fix.status.paid"))
            .accessibilityValue(T(due.booked ? "common.yes" : "common.no"))
            .accessibilityIdentifier("paid-" + due.cost.name)
        }
    }

    private var amount: some View {
        Text(due.amount.shown(currency)).mr(.amount).foregroundStyle(due.booked ? MR.sub : MR.ink).lineLimit(1).fixedSize()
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
    /// Nächste Zahlung, bevor jemand sie verschiebt; mit einem neuen Rhythmus ist es eine andere.
    @State private var oldNext: Date
    let isNew: Bool
    private let start: FixedCost
    private let onDelete: (FixedCost) -> Void

    private enum Picking: String, Identifiable {
        case next, end
        var id: String { rawValue }
    }

    init(cost: FixedCost, isNew: Bool, today: Date, onDelete: @escaping (FixedCost) -> Void) {
        let due = cost.nextDue(from: today) ?? cost.firstDue
        _cost = State(initialValue: cost)
        _amountInput = State(initialValue: AmountInput(cost.amount))
        _hasEnd = State(initialValue: cost.contractEnd != nil)
        _end = State(initialValue: cost.contractEnd ?? Calendar.app.date(byAdding: .year, value: 1, to: today) ?? today)
        _renews = State(initialValue: cost.contractEnd == nil ? true : cost.renewsItself)
        _next = State(initialValue: due)
        _oldNext = State(initialValue: due)
        self.isNew = isNew
        start = cost
        self.onDelete = onDelete
    }

    private var amount: Decimal { amountInput.value ?? 0 }

    private var hasChanges: Bool {
        if cost != start || amountInput.isChanged || !Calendar.app.isDate(next, inSameDayAs: oldNext) { return true }
        if hasEnd != (start.contractEnd != nil) { return true }
        guard let old = start.contractEnd else { return false }
        return renews != start.renewsItself || !Calendar.app.isDate(end, inSameDayAs: old)
    }

    var body: some View {
        MRForm(hasChanges: hasChanges, canSave: amount > 0 && !cost.name.trimmed.isEmpty, onCancel: { dismiss() }, onSave: save) {
            MRTitle(isNew ? T("fix.add") : T("fix.edit"), icons: 1)
        } content: {
            payment
            contract
            if !isNew {
                Button {
                    // „Rückgängig“ bringt die Zeile zurück, wie sie war, ohne halbe Änderungen.
                    onDelete(start)
                    dismiss()
                } label: { MRLink(T("fix.delete"), color: MR.over) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("fix.delete.note"))
                    .accessibilityIdentifier("deleteFixed")
                    .padding(.top, 4)
                Text(T("fix.delete.note").mrTied).mr(.note).foregroundStyle(MR.sub).mrWrap().accessibilityHidden(true)
            }
        }
        .sheet(item: $picking) { kind in
            switch kind {
            case .next: DayPicker(title: T("fix.firstDue"), date: $next)
            case .end: DayPicker(title: T("fix.end"), date: $end)
            }
        }
    }

    @ViewBuilder
    private var payment: some View {
        MRTextRow(title: T("csv.merchant"), prompt: T("edit.add"), text: $cost.name, first: true)
        MRFormRow(T("edit.amount")) {
            MRAmountField(label: T("edit.amount"), text: $amountInput.text, currency: store.currency, type: .amount)
        }
        Menu {
            ForEach(FixedCost.Rhythm.allCases, id: \.self) { r in Button(T("rhythm.\(r.rawValue)")) { change(r) } }
        } label: { MRChoiceRow(title: T("fix.rhythm"), value: T("rhythm.\(cost.rhythm.rawValue)")) }
        Button { picking = .next } label: { MRChoiceRow(title: T("fix.firstDue"), value: next.day(store.today)) }.buttonStyle(.plain)
        Menu {
            ForEach(Category.fixed + store.ownCategories) { c in Button(c.title) { cost.category = c } }
        } label: { MRChoiceRow(title: T("receipt.category"), value: cost.category.title) }
    }

    /// Neuer Rhythmus: „Nächste Zahlung“ zeigt gleich den Tag, der dann gilt. Ein selbst gewählter Tag bleibt.
    private func change(_ rhythm: FixedCost.Rhythm) {
        let new = cost.changed(to: rhythm, today: store.today)
        cost = new.cost
        guard !isNew else { return }
        let isPicked = !Calendar.app.isDate(next, inSameDayAs: oldNext)
        oldNext = new.next
        if !isPicked { next = new.next }
    }

    // MARK: Vertrag

    @ViewBuilder
    private var contract: some View {
        MRToggleRow(title: T("fix.hasEnd"), isOn: $hasEnd)
        if hasEnd {
            Button { picking = .end } label: { MRChoiceRow(title: T("fix.end"), value: end.dayShortYear) }.buttonStyle(.plain)
            MRToggleRow(title: T("fix.renews"), isOn: $renews)
            if renews {
                Menu {
                    ForEach([0, 1, 2, 3, 6, 12], id: \.self) { months in Button(noticeText(months)) { cost.noticeMonths = months } }
                } label: { MRChoiceRow(title: T("fix.noticePeriod"), value: noticeText(cost.noticeMonths)) }
            }
            MRRule()
            Text(contractHint.mrTied).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 12)
        }
    }

    private func noticeText(_ months: Int) -> String {
        months == 0 ? T("fix.notice.none") : months == 1 ? T("fix.notice.one") : T("fix.notice.months", months)
    }

    /// Sagt vor dem Sichern, was die Angaben bewirken.
    private var contractHint: String {
        guard renews else { return T("fix.hint.ends", end.dayShortYear) }
        let preview = edited
        if let deadline = preview.openNotice(now: store.today) { return T("fix.hint.remind", deadline.day(store.today)) }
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
        } else if !Calendar.app.isDate(next, inSameDayAs: oldNext) {
            result = result.moved(from: oldNext, to: next)
        }
        return result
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
