import SwiftUI
import PhotoCore

/// Ausgaben (Entwurf ausgaben-2 „Waage als Mitte“): wer schuldet wem groß, darunter die Waage und der Rechenweg in
/// einer Zeile, Liste nach Offen / Erledigt / Abgelehnt mit Aufteilung je Posten und Stempel (Idee aus ausgaben-3),
/// Beleg-Knopf unten in Daumennähe. Teil von Plus.
struct ExpensesScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    let onScan: () -> Void
    @State private var editing: Expense?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if core.purchases.hasAccess {
                        balance
                        list
                            .padding(.top, 22)
                        Text(T("expenses.stamp.note"))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                            .padding(.top, 14)
                    } else {
                        PlusLock(title: T("expenses.locked.title"), message: T("expenses.locked.text"))
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 12)
                .padding(.bottom, 16)
            }
            .safeAreaInset(edge: .bottom) {
                if core.purchases.hasAccess {
                    ButtonPair {
                        Button(action: onScan) { Label(T("expenses.receipt"), systemImage: "camera") }
                            .buttonStyle(BlockButtonStyle.ink)
                            .layoutPriority(1)
                    } second: {
                        Button { editing = newExpense() } label: { Label(T("expenses.new.short"), systemImage: "plus") }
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

    // MARK: Saldo

    private var balance: some View {
        let value = store.balance
        let open = store.openExpenses
        let mine = ExpenseBalance.advanced(store.data.expenses, by: .me)
        let theirs = ExpenseBalance.advanced(store.data.expenses, by: .other)
        return VStack(alignment: .leading, spacing: 0) {
            Text(balanceLabel(value))
                .font(Style.text(.title3, weight: .semibold))
                .foregroundStyle(Style.ink)
            Text(Money2.format(abs(value.cents)))
                .font(Style.bigNumber(48))
                .foregroundStyle(Style.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .accessibilityLabel(Fmt.balance(value, names: store.names))
            Text(T("expenses.asof", Fmt.dayMonth(.today)))
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
            BalanceBeam(tilt: tilt(mine: mine, theirs: theirs), pans: true)
                .padding(.top, 12)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top) {
                    advanced(T("expenses.advanced.me"), mine, alignment: .leading)
                    Spacer(minLength: 10)
                    advanced(T("expenses.advanced.other", store.name(.other)), theirs, alignment: .trailing)
                }
                VStack(alignment: .leading, spacing: 6) {
                    advanced(T("expenses.advanced.me"), mine, alignment: .leading)
                    advanced(T("expenses.advanced.other", store.name(.other)), theirs, alignment: .leading)
                }
            }
            .padding(.top, 6)
            DashedRule()
                .padding(.vertical, 8)
            Text(formula(open, total: value.cents))
                .font(Style.number(.footnote, weight: .regular))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func balanceLabel(_ value: ExpenseBalance) -> String {
        switch value.debtor {
        case .other: return T("expenses.owes.other", store.name(.other))
        case .me: return T("expenses.owes.me", store.name(.other))
        case nil: return T("balance.even")
        }
    }

    /// Links schwerer, wenn ich mehr vorgestreckt habe.
    private func tilt(mine: Int, theirs: Int) -> Double {
        let total = mine + theirs
        guard total > 0 else { return 0 }
        return Double(theirs - mine) / Double(total)
    }

    private func advanced(_ label: String, _ cents: Int, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(label)
                .font(Style.text(.footnote))
                .foregroundStyle(Style.mute)
            Text(Money2.format(cents))
                .font(Style.number(.body))
                .foregroundStyle(Style.ink)
        }
        .multilineTextAlignment(alignment == .leading ? .leading : .trailing)
    }

    /// Rechenweg: „29,95 € + 13,20 € = 43,15 €“ – je offener Posten der Anteil, der auf den Saldo wirkt.
    private func formula(_ open: [Expense], total: Int) -> String {
        let terms = ExpenseBalance.formulaTerms(open)
        guard !terms.isEmpty else { return T("expenses.formula.none") }
        var text = ""
        for (index, term) in terms.enumerated() {
            if index == 0 {
                text = (term < 0 ? "− " : "") + Money2.format(abs(term))
            } else {
                text += (term < 0 ? " − " : " + ") + Money2.format(abs(term))
            }
        }
        return T("expenses.formula", text, Money2.format(abs(total)))
    }

    // MARK: Liste

    private var list: some View {
        let items = store.data.expenses.sorted { $0.day > $1.day }
        let open = items.filter { $0.status == .open }
        let paid = items.filter { $0.status == .paid }
        let declined = items.filter { $0.status == .declined }
        return VStack(alignment: .leading, spacing: 18) {
            if items.isEmpty {
                Text(T("expenses.empty")).font(Style.text(.body)).foregroundStyle(Style.mute)
            }
            group(T("expenses.group.open"), open)
            group(T("expenses.group.paid"), paid)
            group(T("expenses.group.declined"), declined, resubmit: true)
        }
    }

    @ViewBuilder
    private func group(_ title: String, _ items: [Expense], resubmit: Bool = false) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(title)
                        .font(Style.text(.body, weight: .bold))
                        .foregroundStyle(Style.ink)
                    Text(T("expenses.group.count", "\(items.count)"))
                        .font(Style.number(.footnote, weight: .regular))
                        .foregroundStyle(Style.mute)
                }
                .padding(.bottom, 6)
                .rowRule(Style.line)
                .accessibilityAddTraits(.isHeader)
                ForEach(items) { expense in
                    Button { editing = expense } label: { row(expense, resubmit: resubmit) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private func row(_ expense: Expense, resubmit: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    title(expense)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    splitBox(expense)
                    amount(expense)
                }
                VStack(alignment: .leading, spacing: 4) {
                    title(expense)
                    HStack(spacing: 10) {
                        splitBox(expense)
                        amount(expense)
                    }
                }
            }
            HStack(alignment: .center, spacing: 10) {
                Text(detail(expense))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.ink.opacity(0.8))
                    .frame(maxWidth: .infinity, alignment: .leading)
                stamp(expense)
            }
            if resubmit {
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

    private func title(_ expense: Expense) -> some View {
        Text(expense.title.isEmpty ? T("category.\(expense.category.rawValue)") : expense.title)
            .font(Style.text(.body))
            .foregroundStyle(Style.ink)
    }

    /// Aufteilung als Fahrkarten-Feld: „50/50“.
    private func splitBox(_ expense: Expense) -> some View {
        Text("\(expense.myShare)/\(100 - expense.myShare)")
            .font(Style.number(.footnote, weight: .regular))
            .foregroundStyle(Style.ink)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(Style.mute, lineWidth: 1))
            .fixedSize()
            .accessibilityLabel(T("expenses.split.a11y", "\(expense.myShare)", "\(100 - expense.myShare)"))
    }

    private func amount(_ expense: Expense) -> some View {
        Text(Money2.format(expense.amountCents))
            .font(Style.number(.body))
            .foregroundStyle(Style.ink)
            .fixedSize()
    }

    /// „14.12. · Jana trägt 29,95 €“ bzw. „zahlt Jana ganz“.
    private func detail(_ expense: Expense) -> String {
        let day = Fmt.dayNumeric(expense.day)
        if expense.myShare == 0, expense.paidBy == .other {
            return T("expenses.detail.otherFull", day, store.name(.other))
        }
        if expense.myShare == 100, expense.paidBy == .me {
            return T("expenses.detail.meFull", day)
        }
        if expense.paidBy == .me {
            return T("expenses.detail.otherCarries", day, store.name(.other), Money2.format(expense.otherShareCents))
        }
        return T("expenses.detail.iCarry", day, Money2.format(expense.amountCents - expense.otherShareCents))
    }

    /// Stempel wie in ausgaben-3: offen (Linie), bezahlt (doppelt, mit Datum), abgelehnt (gestrichelt, mit Datum).
    private func stamp(_ expense: Expense) -> some View {
        let date = expense.statusDay.map(Fmt.dayNumeric)
        switch expense.status {
        case .open:
            return Stamp(text: T("status.open"), color: Style.warning)
        case .paid:
            return Stamp(text: T("status.paid"), color: Style.homeB, detail: date, kind: .double)
        case .declined:
            return Stamp(text: T("status.declined"), color: Style.mute, detail: date, kind: .dashed)
        }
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
