import SwiftUI
import PhotoCore

/// Buchung bearbeiten (oder einen Bon-Vorschlag ändern, dann mit `onSave`).
struct EntryEditView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var entry: Entry
    @State private var amountText: String
    @State private var pickingDate = false
    @State private var showPhoto = false
    private let original: Entry
    let onDelete: (Entry) -> Void
    /// Gesetzt: Ergebnis zurückgeben statt speichern (Bon-Vorschlag).
    let onSave: ((Entry) -> Void)?

    init(entry: Entry, onDelete: @escaping (Entry) -> Void = { _ in }, onSave: ((Entry) -> Void)? = nil) {
        _entry = State(initialValue: entry)
        _amountText = State(initialValue: entry.amount > 0 ? entry.amount.plain : "")
        original = entry
        self.onDelete = onDelete
        self.onSave = onSave
    }

    private var parsed: Decimal? { Decimal.parse(amountText) }
    private var isDraft: Bool { onSave != nil }

    var body: some View {
        MRForm(title: T(isDraft ? "edit.titleNew" : "edit.title"), canSave: (parsed ?? 0) > 0,
               onCancel: { dismiss() }, onSave: save) {
            if !isDraft {
                MRSegment(options: [(value: false, title: T("pad.expense")), (value: true, title: T("pad.income"))], selection: $entry.isIncome)
                    .padding(.bottom, 10)
            }
            MRRow {
                Text(T("edit.amount")).mr(.bodyLarge).foregroundStyle(MR.ink)
            } value: {
                MRAmountField(label: T("edit.amount"), text: $amountText, currency: store.currency)
            }
            MRRule()
            Menu {
                ForEach(entry.isIncome ? [Category.income, .other] : Category.spending) { c in
                    Button(c.title) { entry.category = c }
                }
            } label: {
                valueRow(T("receipt.category"), entry.category.title)
            }
            MRRule()
            Button { pickingDate = true } label: { valueRow(T("edit.date"), entry.date.dayMonthYear) }
                .buttonStyle(.plain)
            MRRule()
            textRow(T("edit.merchant"), $entry.merchant)
            MRRule()
            textRow(T("edit.note"), $entry.note)
            if let photo = store.photos.image(entry.photo) {
                photoRow(photo)
            }
            if !entry.items.isEmpty { items }
            if !isDraft {
                Button {
                    onDelete(entry)
                    dismiss()
                } label: {
                    MRLink(T("edit.delete"), color: MR.over)
                }
                .buttonStyle(.plain)
                .padding(.top, 28)
                .accessibilityIdentifier("deleteEntry")
            }
        }
        .sheet(isPresented: $pickingDate) { DayPicker(title: T("edit.date"), date: $entry.date) }
        .sheet(isPresented: $showPhoto) {
            if let photo = store.photos.image(entry.photo) { ReceiptPhotoSheet(images: [photo]) }
        }
        .onChange(of: entry.isIncome) { _, income in
            if income { entry.category = .income } else if entry.category == .income { entry.category = .other }
        }
    }

    private func valueRow(_ title: String, _ value: String) -> some View {
        MRRow {
            Text(title).mr(.bodyLarge).foregroundStyle(MR.ink)
        } value: {
            HStack(spacing: 6) {
                Text(value).mr(.bodyLarge).foregroundStyle(MR.ac).multilineTextAlignment(.leading)
                MRIcon(glyph: .chevronDown, size: 14).foregroundStyle(MR.ac)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private func textRow(_ title: String, _ text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).mr(.note).foregroundStyle(MR.sub).accessibilityHidden(true)
            TextField(title, text: text, prompt: Text(verbatim: "–"))
                .font(MR.font(.bodyLarge))
                .foregroundStyle(MR.ink)
                .frame(minHeight: 32)
                .submitLabel(.done)
        }
        .padding(.vertical, 10)
    }

    private func photoRow(_ photo: UIImage) -> some View {
        Button { showPhoto = true } label: {
            HStack(spacing: 14) {
                Image(uiImage: photo).resizable().scaledToFill()
                    .frame(width: 54, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .accessibilityHidden(true)
                Text(T("receipt.viewPhoto")).mr(.bodyLarge).foregroundStyle(MR.ac)
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 20)
        .accessibilityIdentifier("receiptPhoto")
    }

    private var items: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("edit.items")).padding(.top, 26).padding(.bottom, 4)
            ForEach(Array(entry.items.enumerated()), id: \.offset) { _, item in
                BookingRow(title: item.text, detail: item.category.title, amount: item.amount.balancePlain(store.currency), income: false)
            }
        }
    }

    private func save() {
        guard let value = parsed, value > 0 else { return }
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
