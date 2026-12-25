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
    @State private var lengthText = ""
    @State private var widthText = ""
    @State private var heightText = ""

    private var shownTitle: String { Selling.safeTitle(of: item) }

    var body: some View {
        Group {
            if NewSurface.isOn { showcase } else { oldCard }
        }
        .onAppear(perform: seedIfOtherItem)
        .onChange(of: item.id) { _, _ in seedIfOtherItem() }
    }

    /// „Schaufenster“: Überschrift ohne Zeichen, Felder mit kleinem Namen darüber. Gespeichert wird beim Verlassen des Felds.
    private var showcase: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(T("stackitem.edit.title")).font(.title2.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 8) {
                LabeledField(title: T("stackitem.edit.name")) {
                    TextField(T("stackitem.edit.name"), text: $titleText, prompt: Text(verbatim: ""))
                        .focused($titleFocused)
                        .submitLabel(.done)
                        .onSubmit(applyTitle)
                        .onChange(of: titleFocused) { _, on in if !on, titleText.trimmingCharacters(in: .whitespaces) != shownTitle { applyTitle() } }
                        .accessibilityIdentifier("editTitle")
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
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("price.kind.title")).font(.subheadline).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                        .accessibilityHidden(true)
                    SegmentSwitch(options: PriceKind.withAmount.map { (value: $0, label: $0.shownLabel) },
                                  selection: item.priceKind == .giveaway ? nil : item.priceKind) { kind in
                        StackItemEdit.applyKind(kind, to: item)
                        save()
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(T("price.kind.title"))
                    .accessibilityHint(T("price.kind.note"))
                }
            }
            PurchasePriceRow(item: item)
            measureAndQuantity
            Text(T("stackitem.edit.note")).font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onDisappear { if titleOwner == item.id, titleText.trimmingCharacters(in: .whitespaces) != shownTitle { applyTitle() } }
    }

    private var oldCard: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("stackitem.edit.title"), systemImage: "pencil")
                    .font(theme.font(.body, weight: .semibold))
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("stackitem.edit.name")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .accessibilityHidden(true)
                    LargeTypeRow {  // WW-0154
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
                Divider()
                measureAndQuantity
                Text(T("stackitem.edit.note")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// DA-Z2-0012: Menge (nur solange nicht verkauft) und Maße, beides optional und nur vom Verkäufer eingetragen.
    private var measureAndQuantity: some View {
        VStack(alignment: .leading, spacing: 10) {
            if item.stage < .sold {
                Stepper(value: Binding(get: { ItemQuantity.units(of: item, newSurface: true) },
                                       set: { ItemQuantity.setQuantity($0, on: item); save() }),
                        in: 1...ItemQuantity.maxQuantity) {
                    Text(T("stackitem.qty.label", ItemQuantity.units(of: item, newSurface: true)))
                        .font(theme.font(.body))
                }
                Text(T("stackitem.qty.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // WW-0277 (Video 10.12., C12): Maße-Felder in der neuen Oberfläche im Archiv (`measures`); eingetragene Maße bleiben.
            if !Video12Archive.hides(.measures) {
                Text(T("stackitem.dims.title")).font(theme.font(.body, weight: .semibold))
                LargeTypeRow {  // WW-0154
                    dimField("stackitem.dims.length", text: $lengthText)
                    dimField("stackitem.dims.width", text: $widthText)
                    dimField("stackitem.dims.height", text: $heightText)
                }
                Text(T("stackitem.dims.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func dimField(_ key: String, text: Binding<String>) -> some View {
        TextField(T(key), text: text)
            .font(theme.font(.body))
            .keyboardType(.decimalPad)
            .padding(.horizontal, 10).padding(.vertical, 10)
            .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .accessibilityLabel(T(key))
            .onChange(of: text.wrappedValue) { _, _ in commitDimensions() }
    }

    private func commitDimensions() {
        guard titleOwner == item.id else { return }
        ItemDimensions.apply(length: lengthText, width: widthText, height: heightText, to: item)
        save()
    }

    /// Wechselt das Teil, wird das Feld neu gefüllt (nichts vom vorigen Teil bleibt stehen, W-12).
    private func seedIfOtherItem() {
        guard titleOwner != item.id else { return }
        titleOwner = item.id
        titleText = shownTitle
        lengthText = ItemDimensions.fieldText(item.lengthCm)
        widthText = ItemDimensions.fieldText(item.widthCm)
        heightText = ItemDimensions.fieldText(item.heightCm)
    }

    private func applyTitle() {
        guard titleOwner == item.id else { return }
        if !NewSurface.isOn { Haptics.tick() }
        StackItemEdit.applyTitle(titleText, to: item)
        titleText = shownTitle
        titleFocused = false
        save()
    }

    private func save() { try? context.save() }
}

/// Feld mit kleinem Namen darüber, 52 pt hoch, ruhige Fläche.
struct LabeledField<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.subheadline).foregroundStyle(style.secondaryText.color).accessibilityHidden(true)
                .fixedSize(horizontal: false, vertical: true)
            content()
                .font(.body).foregroundStyle(style.primaryText.color)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
    }
}
