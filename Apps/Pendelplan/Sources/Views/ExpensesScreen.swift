import SwiftUI
import PhotoCore

/// Ausgaben: Saldo groß, Liste mit Stand, neu von Hand oder per Beleg-Foto. Teil von Plus.
struct ExpensesScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    let onScan: () -> Void
    @State private var editing: Expense?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if core.purchases.hasAccess {
                        balance
                        HStack(spacing: 10) {
                            Button { editing = newExpense() } label: { Label(T("expenses.new"), systemImage: "plus") }
                                .buttonStyle(LineButtonStyle())
                            Button(action: onScan) { Label(T("expenses.receipt"), systemImage: "doc.text.viewfinder") }
                                .buttonStyle(BlockButtonStyle())
                        }
                        list
                    } else {
                        PlusLock(title: T("expenses.locked.title"), message: T("expenses.locked.text"))
                    }
                }
                .padding(16)
            }
            .timecardBackground()
            .navigationTitle(T("tab.expenses"))
            .sheet(item: $editing) { expense in
                ExpenseEditor(expense: expense, isNew: !store.data.expenses.contains { $0.id == expense.id })
            }
        }
    }

    private func newExpense() -> Expense {
        Expense(title: "", amountCents: 0, day: .today, category: .clothing)
    }

    private var balance: some View {
        let value = store.balance
        return VStack(alignment: .leading, spacing: 10) {
            FieldLabel(T("expenses.balance"))
            Text(Fmt.balance(value, names: store.names))
                .font(Style.head(.title))
                .foregroundStyle(value.debtor.map { Style.home($0.opposite) } ?? Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            BalanceScale(expenses: store.openExpenses, names: store.names)
            Text(T("expenses.balance.note", "\(value.openCount)"))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
        }
        .ticket()
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            FieldLabel(T("expenses.list"))
                .padding(.bottom, 8)
            let items = store.data.expenses.sorted { $0.day > $1.day }
            if items.isEmpty {
                Text(T("expenses.empty")).font(Style.text(.body)).foregroundStyle(Style.mute)
            }
            ForEach(items) { expense in
                Button { editing = expense } label: { row(expense) }
                    .buttonStyle(.plain)
                Divider().overlay(Style.line.opacity(0.3))
            }
        }
        .ticket(punched: false)
    }

    private func row(_ expense: Expense) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: expense.category.symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Style.ink)
                .frame(width: 22)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(expense.title.isEmpty ? T("category.\(expense.category.rawValue)") : expense.title)
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
                Text(T("expenses.row", Fmt.dayShort(expense.day), store.name(expense.paidBy),
                       "\(expense.myShare)", "\(100 - expense.myShare)"))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
            }
            Spacer(minLength: 6)
            VStack(alignment: .trailing, spacing: 4) {
                Text(Money2.format(expense.amountCents))
                    .font(Style.number(.body))
                    .foregroundStyle(Style.ink)
                Stamp(text: T("status.\(expense.status.rawValue)"), color: statusColor(expense.status))
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private func statusColor(_ status: ExpenseStatus) -> Color {
        switch status {
        case .open: return Style.warning
        case .paid: return Style.homeB
        case .declined: return Style.mute
        }
    }
}

/// Waage der offenen Ausgaben: was ich vorgestreckt habe gegen das, was der andere Elternteil vorgestreckt hat.
struct BalanceScale: View {
    let expenses: [Expense]
    let names: ParentNames

    var body: some View {
        let mine = expenses.filter { $0.paidBy == .me }.reduce(0) { $0 + $1.amountCents }
        let theirs = expenses.filter { $0.paidBy == .other }.reduce(0) { $0 + $1.amountCents }
        let total = max(mine + theirs, 1)
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { proxy in
                HStack(spacing: 0) {
                    Rectangle().fill(Style.homeA).frame(width: proxy.size.width * CGFloat(mine) / CGFloat(total))
                    Rectangle().fill(Style.homeB)
                }
            }
            .frame(height: 8)
            HStack {
                Text(T("expenses.paidby", names(.me), Money2.format(mine)))
                Spacer()
                Text(T("expenses.paidby", names(.other), Money2.format(theirs)))
            }
            .font(Style.text(.caption))
            .foregroundStyle(Style.mute)
        }
        .accessibilityElement(children: .combine)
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
