import SwiftUI
import SwiftData
import PhotoCore

/// DA-Z2-0011, nur mit `NewSurface.isOn`: Einkaufspreis zum Teil (freiwillig). Bleibt am Teil gespeichert, geht in keine Anfrage
/// und in kein Inserat; er dient nur dem Gewinn unter Einnahmen. Regeln in `StackItemEdit.applyPurchase`.
struct PurchasePriceRow: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Bindable var item: ClosetItem

    @State private var text = ""
    @State private var owner: UUID?
    @State private var invalid = false
    @FocusState private var focused: Bool

    private var stored: String { StackItemEdit.purchaseText(of: item) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if NewSurface.isOn {
                LabeledField(title: T("purchase.title")) {
                    HStack(spacing: 8) {
                        TextField(T("purchase.title"), text: $text, prompt: Text(T("purchase.placeholder")).foregroundStyle(SurfaceStyle.current.secondaryTextOnTint.color))
                            .keyboardType(.decimalPad)
                            .focused($focused)
                            .accessibilityHint(T("purchase.note"))
                            .onChange(of: focused) { _, on in if !on, text.trimmingCharacters(in: .whitespaces) != stored { apply() } }
                        Text("€").accessibilityHidden(true)
                    }
                }
            } else {
            Text(T("purchase.title")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .accessibilityHidden(true)
            LargeTypeRow {  // WW-0154
                // WW-0159: „€“ bleibt bei größter Schrift am Feld.
                HStack(spacing: 8) {
                    TextField(T("purchase.placeholder"), text: $text)
                        .font(theme.font(.body))
                        .keyboardType(.decimalPad)
                        .focused($focused)
                        .padding(.horizontal, 12).padding(.vertical, 12)
                        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .accessibilityLabel(T("purchase.title"))
                        .accessibilityHint(T("purchase.note"))
                    Text("€").font(theme.font(.body)).foregroundStyle(Color.quietText)
                }
                TextButton(T("stackitem.price.apply"), action: apply)
                    .disabled(text.trimmingCharacters(in: .whitespaces) == stored)
            }
            }
            // WW-0258 (Koordination, nur Vorschau „Nach dem Übergeben“): Bei mehreren Stück sagen, dass der Einkaufspreis für alle
            // zusammen gilt; beim Verkauf eines Stücks wird er geteilt (`StackItemEdit.splitPurchase`), nichts still angenommen.
            if let note = SaleHonest.purchaseTotalNote(units: ItemQuantity.units(of: item), on: PreviewFlag.after.isOn) {
                Text(note).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if invalid {
                Text(T("purchase.invalid")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if item.purchasePrice > 0 {
                TextButton(T("purchase.remove"), strong: false) {
                    Haptics.tick()
                    StackItemEdit.applyPurchase("", to: item)
                    text = ""
                    invalid = false
                    save()
                }
            }
            Text(T("purchase.note")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear(perform: seedIfOtherItem)
        .onChange(of: item.id) { _, _ in seedIfOtherItem() }
        // Verlässt der Nutzer die Seite aus dem Feld heraus, gilt, was darin steht.
        .onDisappear { if NewSurface.isOn, owner == item.id, text.trimmingCharacters(in: .whitespaces) != stored { apply() } }
    }

    /// Wechselt das Teil, wird das Feld neu gefüllt (nichts vom vorigen Teil bleibt stehen).
    private func seedIfOtherItem() {
        guard owner != item.id else { return }
        owner = item.id
        text = stored
        invalid = false
    }

    private func apply() {
        Haptics.tick()
        if StackItemEdit.applyPurchase(text, to: item) {
            invalid = false
            text = stored
            focused = false
            save()
        } else {
            invalid = true
        }
    }

    private func save() { try? context.save() }
}
