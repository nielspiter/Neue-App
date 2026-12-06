import SwiftUI
import SwiftData
import PhotoCore

/// WW-0041, nur mit `NewSurface.isOn`: Teil aus dem Stapel nachträglich ändern. Titel und Preisart werden am Teil gespeichert,
/// die Kategorie wie bisher in den bestätigten Angaben. Den Preis ändert die Preiskarte darüber/darunter (gab es schon).
/// Nichts davon startet eine neue Auswertung oder sendet etwas; die Regeln stehen in `StackItemEdit`.
struct StackItemEditCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Bindable var item: ClosetItem
    let analysis: ResaleAnalysis
    let platform: ListingPlatform
    @Binding var confirmed: Set<String>
    let showPrice: Bool

    @State private var titleText = ""
    @State private var titleOwner: UUID?
    @FocusState private var titleFocused: Bool

    private var shownTitle: String { Selling.safeTitle(of: item) }

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("stackitem.edit.title"), systemImage: "pencil")
                    .font(theme.font(.body, weight: .semibold))
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("stackitem.edit.name")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .accessibilityHidden(true)
                    HStack(spacing: 8) {
                        TextField(T("stackitem.edit.name"), text: $titleText)
                            .font(theme.font(.body))
                            .focused($titleFocused)
                            .submitLabel(.done)
                            .onSubmit(applyTitle)
                            .padding(.horizontal, 12).padding(.vertical, 12)
                            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .accessibilityLabel(T("stackitem.edit.name"))
                        TextButton(T("stackitem.price.apply"), action: applyTitle)
                            .disabled(titleText.trimmingCharacters(in: .whitespaces) == shownTitle)
                    }
                    if StackItemEdit.customTitle(of: item) != nil {
                        TextButton(T("stackitem.edit.reset"), strong: false) {
                            Haptics.tick()
                            StackItemEdit.applyTitle("", to: item)
                            titleText = shownTitle
                            save()
                        }
                    }
                }
                if StackItemEdit.canChooseKind(item, showPrice: showPrice) {
                    Divider()
                    PriceKindRow(selection: item.priceKind == .giveaway ? nil : item.priceKind) { kind in
                        Haptics.tick()
                        StackItemEdit.applyKind(kind, to: item)
                        save()
                    }
                }
                Divider()
                PurchasePriceRow(item: item)
                if PlatformCategory.supports(platform) {
                    Divider()
                    PlatformCategoryRow(analysis: analysis, platform: platform, confirmed: $confirmed)
                }
                Text(T("stackitem.edit.note")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onAppear(perform: seedIfOtherItem)
        .onChange(of: item.id) { _, _ in seedIfOtherItem() }
    }

    /// Wechselt das Teil, wird das Feld neu gefüllt (nichts vom vorigen Teil bleibt stehen, W-12).
    private func seedIfOtherItem() {
        guard titleOwner != item.id else { return }
        titleOwner = item.id
        titleText = shownTitle
    }

    private func applyTitle() {
        Haptics.tick()
        StackItemEdit.applyTitle(titleText, to: item)
        titleText = shownTitle
        titleFocused = false
        save()
    }

    private func save() { try? context.save() }
}
