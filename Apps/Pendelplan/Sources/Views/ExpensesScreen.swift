import SwiftUI
import PhotoCore

/// Ausgaben (Astra X „Die offene Rechnung“, Abstimmung 15.12.2026): oben der offene Ausgleich als Eurobetrag „nach deinen
/// Einträgen“, darunter die Rechnung „So setzt er sich zusammen“ (je offener Posten der Anteil, der wirkt, Summe mit
/// Doppellinie), dann „Nicht im Saldo“ (bezahlt, abgelehnt, zurückgenommen). Nur Euro, keine Betreuungstage, keine Grafik:
/// Die Rechnung ist das Bild. Knöpfe Belegfoto (Koralle) und Von Hand unten in Daumennähe. Teil von Plus.
struct ExpensesScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    let onScan: () -> Void
    @State private var editing: Expense?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    if core.purchases.hasAccess {
                        balance
                            .padding(.top, 14)
                        invoice
                            .padding(.top, 24)
                        excluded
                            .padding(.top, 26)
                        Text(T("expenses.status.note"))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 16)
                    } else {
                        PlusLock(title: T("expenses.locked.title"), message: T("expenses.locked.text"))
                            .padding(.top, 12)
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 12)
                .padding(.bottom, 16)
            }
            .safeAreaInset(edge: .bottom) {
                if core.purchases.hasAccess {
                    // Feste Reihe statt ButtonPair (ViewThatFits): im unteren Randbereich schaukelte sich die Anordnung auf,
                    // der Bildschirm blieb leer (Bildschirmfoto-Lauf 50283912379). Lange Wörter brechen um.
                    HStack(spacing: 10) {
                        Button(action: onScan) { Label(T("expenses.receipt.short"), systemImage: "camera") }
                            .buttonStyle(BlockButtonStyle.ink)
                        Button { editing = newExpense() } label: { Text(T("expenses.manual")) }
                            .buttonStyle(LineButtonStyle())
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.vertical, 10)
                    .background(Style.background)
                }
            }
            .timecardBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $editing) { expense in
                ExpenseEditor(expense: expense, isNew: !store.data.expenses.contains { $0.id == expense.id })
            }
        }
    }

    private func newExpense() -> Expense {
        Expense(title: "", amountCents: 0, day: .today, category: .clothing)
    }

    // MARK: Kopf und offener Ausgleich

    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                title
                Spacer(minLength: 10)
                month
            }
            VStack(alignment: .leading, spacing: 2) {
                title
                month
            }
        }
    }

    private var title: some View {
        Text(T("tab.expenses"))
            .font(Style.hero)
            .foregroundStyle(Style.ink)
            .accessibilityAddTraits(.isHeader)
    }

    private var month: some View {
        Text(Fmt.monthYear(.today))
            .font(Style.text(.subheadline))
            .foregroundStyle(Style.ink)
    }

    private var balance: some View {
        let value = store.balance
        return VStack(alignment: .leading, spacing: 2) {
            Text(balanceLabel(value))
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if value.debtor != nil {
                Text(Money2.format(abs(value.cents)))
                    .font(Style.bigNumber(48))
                    .foregroundStyle(Style.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            Text(T("expenses.basis", Fmt.dayMonth(.today)))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    /// „Jana müsste dir ausgleichen“ / „Du müsstest Jana ausgleichen“ / „Alles ausgeglichen“: nach deinen Einträgen,
    /// kein von beiden bestätigter Schuldschein.
    private func balanceLabel(_ value: ExpenseBalance) -> String {
        switch value.debtor {
        case .other: return T("expenses.settle.other", store.name(.other))
        case .me: return T("expenses.settle.me", store.name(.other))
        case nil: return T("expenses.settle.even")
        }
    }

    // MARK: Rechnung

    private var openItems: [Expense] {
        store.data.expenses.filter { $0.status == .open }.sorted { $0.day > $1.day }
    }

    @ViewBuilder
    private var invoice: some View {
        let items = openItems
        let value = store.balance
        // Vorzeichen aus Sicht dessen, der ausgleicht: Posten in die andere Richtung stehen mit „−“.
        let direction = value.debtor == .me ? -1 : 1
        VStack(alignment: .leading, spacing: 0) {
            sectionTitle(T("expenses.invoice.title"))
            if items.isEmpty {
                Text(store.data.expenses.isEmpty ? T("expenses.empty") : T("expenses.formula.none"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
                    .padding(.vertical, 10)
            } else {
                ForEach(items) { expense in
                    Button { editing = expense } label: { invoiceRow(expense, signed: expense.balanceCents * direction) }
                        .buttonStyle(.plain)
                }
                // Summe unter einer Doppellinie.
                VStack(spacing: 2) {
                    Rectangle().fill(Style.line).frame(height: 1)
                    Rectangle().fill(Style.line).frame(height: 1)
                }
                .accessibilityHidden(true)
                HStack(alignment: .firstTextBaseline) {
                    Text(T("expenses.invoice.sum", "\(items.count)"))
                        .font(Style.text(.body, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(Money2.format(abs(value.cents)))
                        .font(Style.number(.body))
                        .fixedSize()
                }
                .foregroundStyle(Style.ink)
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(Style.head(.title3))
            .foregroundStyle(Style.ink)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .rowRule(Style.line)
            .accessibilityAddTraits(.isHeader)
    }

    /// „Winterjacke · Leo“ / „14.12. · 59,90 € · 50/50“, rechts der Anteil, der auf den Ausgleich wirkt.
    private func invoiceRow(_ expense: Expense, signed: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    titleText(expense).frame(maxWidth: .infinity, alignment: .leading)
                    share(signed)
                }
                VStack(alignment: .leading, spacing: 2) {
                    titleText(expense)
                    share(signed)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(invoiceDetail(expense))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(shareLabel(expense))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(.vertical, 10)
        .rowRule()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func titleText(_ expense: Expense) -> some View {
        Text(titleWithChildren(expense))
            .font(Style.text(.body, weight: .bold))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func share(_ signed: Int) -> some View {
        Text((signed < 0 ? "− " : "") + Money2.format(abs(signed)))
            .font(Style.number(.body))
            .foregroundStyle(Style.ink)
            .fixedSize()
    }

    /// „Winterjacke · Leo“ (Kinder aus der Ausgabe, falls eingetragen).
    private func titleWithChildren(_ expense: Expense) -> String {
        let title = expense.title.isEmpty ? T("category.\(expense.category.rawValue)") : expense.title
        let names = store.data.children.filter { expense.childIDs.contains($0.id) }.map(\.name).filter { !$0.isEmpty }
        return ([title] + names).joined(separator: " · ")
    }

    /// „14.12. · 59,90 € · 50/50“: Tag, Gesamtpreis, Aufteilung (ich/anderer Elternteil).
    private func invoiceDetail(_ expense: Expense) -> String {
        [Fmt.dayNumeric(expense.day), Money2.format(expense.amountCents), "\(expense.myShare)/\(100 - expense.myShare)"]
            .joined(separator: " · ")
    }

    /// Wessen Anteil rechts steht: „Anteil Jana“ (ich habe bezahlt) oder „dein Anteil“ (Jana hat bezahlt).
    private func shareLabel(_ expense: Expense) -> String {
        expense.paidBy == .me ? T("expenses.share.other", store.name(.other)) : T("expenses.share.mine")
    }

    // MARK: Nicht im Saldo

    @ViewBuilder
    private var excluded: some View {
        let items = store.data.expenses.filter { $0.status != .open }.sorted { $0.day > $1.day }
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                sectionTitle(T("expenses.excluded.title"))
                ForEach(items) { expense in
                    Button { editing = expense } label: { excludedRow(expense) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private func excludedRow(_ expense: Expense) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(titleWithChildren(expense))
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(T("status.\(expense.status.rawValue).title"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .multilineTextAlignment(.trailing)
            }
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(excludedDetail(expense))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let day = expense.statusDay {
                    Text(Fmt.dayNumeric(day))
                        .font(Style.number(.footnote, weight: .regular))
                        .foregroundStyle(Style.mute)
                }
            }
            if expense.status == .declined, !expense.note.isEmpty {
                Text(T("expenses.declined.reason", expense.note))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if expense.status == .declined {
                Text(T("expenses.resubmit"))
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.action)
                    .frame(minHeight: Style.tap)
            }
        }
        .padding(.vertical, 10)
        .rowRule()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// „182,00 € · Jana zahlt ganz“ bzw. „120,00 € · 60/40“.
    private func excludedDetail(_ expense: Expense) -> String {
        let amount = Money2.format(expense.amountCents)
        if expense.myShare == 0, expense.paidBy == .other {
            return T("expenses.excluded.otherFull", amount, store.name(.other))
        }
        if expense.myShare == 100, expense.paidBy == .me {
            return T("expenses.excluded.meFull", amount)
        }
        return "\(amount) · \(expense.myShare)/\(100 - expense.myShare)"
    }
}

/// Ausgabe anlegen oder ändern: Betrag, Tag, Kategorie, Aufteilung, wer hat bezahlt, Stand.
struct ExpenseEditor: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var expense: Expense
    let isNew: Bool
    /// Belegfoto aus der Auswertung (wird erst beim Speichern abgelegt).
    var receipt: UIImage?
    var onSaved: (() -> Void)?
    @State private var amountText = ""
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("expense.title"), text: $expense.title)
                    TextField(T("expense.amount"), text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(Style.number(.body))
                    DayPicker(title: T("expense.day"), day: $expense.day)
                    Picker(T("expense.category"), selection: $expense.category) {
                        ForEach(ExpenseCategory.allCases) { category in
                            Text(T("category.\(category.rawValue)")).tag(category)
                        }
                    }
                }
                Section {
                    ParentPicker(title: T("expense.paidby"), role: $expense.paidBy)
                    Stepper(T("expense.split", store.name(.me), "\(expense.myShare)", store.name(.other), "\(100 - expense.myShare)"),
                            value: $expense.myShare, in: 0...100, step: 5)
                    if let cents = Money2.parse(amountText), cents > 0 {
                        Text(T("expense.split.amounts", store.name(.me), Money2.format(Money2.percent(cents, expense.myShare)),
                               store.name(.other), Money2.format(cents - Money2.percent(cents, expense.myShare))))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                    }
                } header: {
                    Text(T("expense.split.header"))
                }
                Section {
                    Picker(T("expense.status"), selection: $expense.status) {
                        ForEach(ExpenseStatus.allCases, id: \.self) { status in
                            Text(T("status.\(status.rawValue)")).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                    if let day = expense.statusDay {
                        Text(T("expense.status.since", Fmt.day(day))).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                    if !store.data.children.isEmpty {
                        ForEach(store.data.children) { child in
                            Toggle(child.name, isOn: Binding(
                                get: { expense.childIDs.contains(child.id) },
                                set: { on in
                                    if on { expense.childIDs.append(child.id) } else { expense.childIDs.removeAll { $0 == child.id } }
                                }
                            ))
                        }
                    }
                    TextField(T("expense.note"), text: $expense.note, axis: .vertical)
                } footer: {
                    Text(T("expense.footer"))
                }
                if let image = receipt ?? store.receiptImage(expense.receiptFile) {
                    Section {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 240)
                            .accessibilityLabel(T("expense.receipt"))
                    }
                }
                if !isNew {
                    Section {
                        Button(T("common.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .navigationTitle(isNew ? T("expenses.new") : T("expense.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled((Money2.parse(amountText) ?? 0) <= 0)
                }
            }
            .confirmationDialog(T("expense.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) {
                    store.update { $0.expenses.removeAll { $0.id == expense.id } }
                    dismiss()
                }
            }
            .onAppear {
                if amountText.isEmpty, expense.amountCents > 0 {
                    amountText = (Decimal(expense.amountCents) / 100).formatted(
                        .number.precision(.fractionLength(2)).locale(LanguageSettings.locale))
                }
            }
        }
    }

    private func save() {
        guard let cents = Money2.parse(amountText), cents > 0 else { return }
        var saved = expense
        saved.amountCents = cents
        let previous = store.data.expenses.first { $0.id == saved.id }
        if previous?.status != saved.status || previous == nil { saved.statusDay = .today }
        if let receipt, saved.receiptFile == nil { saved.receiptFile = store.saveReceipt(receipt) }
        store.update { data in
            if let index = data.expenses.firstIndex(where: { $0.id == saved.id }) {
                data.expenses[index] = saved
            } else {
                data.expenses.append(saved)
            }
        }
        Haptics.success()
        onSaved?()
        dismiss()
    }
}
