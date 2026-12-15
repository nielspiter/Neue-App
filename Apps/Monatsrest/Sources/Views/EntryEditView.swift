import SwiftUI
import PhotoCore

/// Buchung bearbeiten (oder einen Bon-Vorschlag ändern, dann mit `onSave`).
struct EntryEditView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var entry: Entry
    @State private var amountText: String
    @State private var confirmDelete = false
    let isNew: Bool
    /// Gesetzt: Ergebnis zurückgeben statt speichern (Bon-Vorschlag).
    let onSave: ((Entry) -> Void)?

    init(entry: Entry, isNew: Bool, onSave: ((Entry) -> Void)? = nil) {
        _entry = State(initialValue: entry)
        _amountText = State(initialValue: entry.amount > 0 ? entry.amount.plain : "")
        self.isNew = isNew
        self.onSave = onSave
    }

    private var parsed: Decimal? { Decimal.parse(amountText) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text(T("edit.amount")).mr(.body)
                        Spacer()
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .font(MR.font(.moneyLarge))
                        Text(MRCurrency.symbol(store.currency)).mr(.money)
                    }
                    Picker(selection: $entry.isIncome) {
                        Text(T("pad.expense")).tag(false)
                        Text(T("pad.income")).tag(true)
                    } label: {
                        EmptyView()
                    }
                    .pickerStyle(.segmented)
                    Picker(T("edit.category"), selection: $entry.category) {
                        ForEach(entry.isIncome ? [Category.income, .other] : Category.spending) { c in
                            Text(c.title).tag(c)
                        }
                    }
                    DatePicker(T("edit.date"), selection: $entry.date, displayedComponents: [.date, .hourAndMinute])
                }
                Section {
                    TextField(T("edit.merchant"), text: $entry.merchant)
                    TextField(T("edit.note"), text: $entry.note)
                }
                if !entry.items.isEmpty {
                    Section(T("edit.items")) {
                        ForEach(Array(entry.items.enumerated()), id: \.offset) { _, item in
                            HStack {
                                Text(item.text).mr(.note)
                                Spacer()
                                Text(item.category.title).mr(.note).foregroundStyle(MR.sub)
                                Text(item.amount.plain).mr(.moneySmall)
                            }
                        }
                    }
                }
                if !isNew && onSave == nil {
                    Section {
                        Button(T("edit.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .mrScreen()
            .tint(MR.active)
            .navigationTitle(isNew ? T("edit.titleNew") : T("edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                        .disabled((parsed ?? 0) <= 0)
                }
            }
            .confirmationDialog(T("edit.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("edit.delete"), role: .destructive) {
                    store.delete(entry)
                    dismiss()
                }
            }
            .onChange(of: entry.isIncome) { _, income in
                if income { entry.category = .income } else if entry.category == .income { entry.category = .other }
            }
        }
    }

    private func save() {
        guard let value = parsed, value > 0 else { return }
        var result = entry
        result.amount = value
        result.merchant = result.merchant.trimmed
        result.note = result.note.trimmed
        if let onSave {
            onSave(result)
        } else if isNew {
            store.add(result)
        } else {
            store.update(result)
        }
        Haptics.success()
        dismiss()
    }
}
