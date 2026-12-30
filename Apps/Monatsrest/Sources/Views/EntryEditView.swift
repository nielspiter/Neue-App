import SwiftUI
import PhotoCore

/// Buchung bearbeiten (oder einen Bon-Vorschlag ändern, dann mit `onSave`).
struct EntryEditView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var entry: Entry
    @State private var amount: AmountInput
    @State private var pickingDate = false
    @State private var showPhoto = false
    private let original: Entry
    let onDelete: (Entry) -> Void
    /// Gesetzt: Ergebnis zurückgeben statt speichern (Bon-Vorschlag).
    let onSave: ((Entry) -> Void)?

    init(entry: Entry, onDelete: @escaping (Entry) -> Void = { _ in }, onSave: ((Entry) -> Void)? = nil) {
        _entry = State(initialValue: entry)
        _amount = State(initialValue: AmountInput(entry.amount))
        original = entry
        self.onDelete = onDelete
        self.onSave = onSave
    }

    private var isDraft: Bool { onSave != nil }

    var body: some View {
        MRForm(hasChanges: entry != original || amount.isChanged, canSave: (amount.value ?? 0) > 0, onCancel: { dismiss() }, onSave: save) {
            if isDraft {
                MRTitle(T("edit.titleNew"), icons: 1)
            } else {
                MRTwin(first: T("pad.expense"), second: T("pad.income"), onSecond: $entry.isIncome)
            }
        } content: {
            fields
            if let photo = store.photos.image(entry.photo) { photoRow(photo) }
            if !entry.items.isEmpty { items }
            if !isDraft {
                Button {
                    // „Rückgängig“ bringt die Buchung zurück, wie sie war, ohne halbe Änderungen.
                    onDelete(original)
                    dismiss()
                } label: { MRLink(T("edit.delete"), color: MR.over) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("deleteEntry")
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $pickingDate) { DayPicker(title: T("edit.date"), date: $entry.date) }
        .sheet(isPresented: $showPhoto) {
            if let photo = store.photos.image(entry.photo) { ReceiptPhotoSheet(images: [photo]) }
        }
        .onChange(of: entry.isIncome) { _, income in
            // Hin und wieder zurück: Die Kategorie ist wieder die, die da stand.
            if income == original.isIncome {
                entry.category = original.category
            } else {
                entry.category = income ? .income : .other
            }
        }
    }

    @ViewBuilder
    private var fields: some View {
        MRFormRow(T("edit.amount"), first: true) {
            MRAmountField(label: T("edit.amount"), text: $amount.text, currency: store.currency)
        }
        Menu {
            ForEach(entry.isIncome ? [Category.income, .other] : store.spendingCategories) { c in Button(c.title) { entry.category = c } }
        } label: { MRChoiceRow(title: T("receipt.category"), value: entry.category.title) }
        Button { pickingDate = true } label: { MRChoiceRow(title: T("edit.date"), value: entry.date.near(store.today)) }
            .buttonStyle(.plain)
        MRTextRow(title: T("edit.merchant"), prompt: T("edit.add"), text: $entry.merchant)
        MRTextRow(title: T("edit.note"), prompt: T("edit.add"), text: $entry.note)
    }

    private func photoRow(_ photo: UIImage) -> some View {
        Button { showPhoto = true } label: {
            VStack(spacing: 0) {
                MRRule()
                HStack(spacing: 14) {
                    Image(uiImage: photo).resizable().scaledToFill()
                        .frame(width: 42, height: 54, alignment: .top)
                        .clipShape(RoundedRectangle(cornerRadius: 2, style: .circular))
                        .overlay { RoundedRectangle(cornerRadius: 2, style: .circular).strokeBorder(MR.line, lineWidth: 1) }
                        .accessibilityHidden(true)
                    Text(T("receipt.viewPhoto")).mr(.text).foregroundStyle(MR.ac)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 12)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("receiptPhoto")
    }

    @ViewBuilder
    private var items: some View {
        let sum = entry.items.reduce(Decimal(0)) { $0 + $1.amount }
        let total = amount.value ?? entry.amount
        MRSectionHead(title: T("edit.items")).padding(.top, 8)
        if sum != total {
            Text(T("receipt.sumDiff", sum.balancePlain(store.currency), total.money(store.currency))).mr(.link).foregroundStyle(MR.sub).mrWrap()
                .padding(.top, 4)
        }
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(entry.items.enumerated()), id: \.offset) { _, item in
                BookingRow(title: item.text, detail: item.category.title, amount: item.amount.balancePlain(store.currency))
            }
        }
        .padding(.top, 4)
    }

    private func save() {
        guard let value = amount.value, value > 0 else { return }
        var result = entry
        result.amount = value
        // Bezahlte Fixkosten bleiben ihrem Termin zugeordnet, auch wenn der Buchungstag ein anderer ist.
        if result.fixedID != nil, result.fixedDue == nil { result.fixedDue = original.date }
        result.merchant = result.merchant.trimmed
        result.note = result.note.trimmed
        if let onSave { onSave(result) } else { store.update(result) }
        Haptics.success()
        dismiss()
    }
}
