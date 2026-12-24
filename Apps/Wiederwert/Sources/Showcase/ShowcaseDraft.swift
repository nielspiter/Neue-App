import SwiftUI
import SwiftData
import PhotoCore

// Design „Schaufenster“, Seite eines Teils: direkt nach dem Foto (`ItemResultView`) und später aus der Startseite
// (`StackItemView`). Beide geben ihre Daten und Handlungen hinein, der Aufbau steht nur hier: Foto mit Preis-Ecke, Name,
// was fehlt, Börsen, ruhige Zeilen zu Angaben und Versand, ein Hauptknopf unten. Selteneres steht unter „…“.

/// Unterseiten eines Teils.
enum DraftRoute: String, Identifiable, Hashable {
    case price, facts, shipping, photos, notes
    var id: String { rawValue }
}

/// Eine fehlende Angabe, direkt auf der Seite zu ergänzen.
enum MissingField: Equatable {
    case size(shoes: Bool)
    case works(ItemFunction?)
    case dimensions(String)

    /// Größe bei Kleidung und Schuhen, Maße bei Möbeln, „Funktioniert es?“ bei Geräten.
    static func of(_ analysis: ResaleAnalysis, facts: Set<String>, dimensions: String?) -> MissingField? {
        switch ItemShape.of(analysis) {
        case .furniture: return .dimensions(dimensions ?? "")
        case .device: return .works(ItemFunction.read(facts))
        case .wearable, .other:
            guard Selling.needsSize(analysis), !Selling.backing(analysis, confirmed: facts).size, !facts.contains("size.none") else { return nil }
            return .size(shoes: isShoe(analysis))
        }
    }

    static func isShoe(_ analysis: ResaleAnalysis) -> Bool {
        let words = (analysis.itemGroup ?? "") + " " + (analysis.item.category + " " + analysis.item.title).lowercased()
        return ["shoes", "boots", "schuh", "sneaker", "stiefel", "boot"].contains { words.contains($0) }
    }

    static let letterSizes = ["XS", "S", "M", "L", "XL", "XXL"]
    static let shoeSizes = (35...47).map(String.init)
}

struct DraftPage<Menu: View, Notes: View, Destination: View, Bottom: View>: View {
    let photo: Data?
    let photos: [Data]
    let title: String
    let subtitle: String
    let price: String?
    let spokenPrice: String?
    let priceOpen: Bool
    /// Der Betrag ist nur ein Vorschlag. Bei sehr großer Schrift steht das direkt unter ihm und führt zur Preisseite; sonst sagt es die
    /// Zeile über dem Knopf (`PriceBeforeOffer`).
    var suggested = false
    /// Verkauft: Das Foto ist ganz, der Erlös steht neben dem Namen.
    var sold = false
    let shape: ItemShape
    let missing: MissingField?
    let rows: [(route: DraftRoute, title: String, value: String, open: Bool)]
    /// Zeichen oben links („Schließen“ nach dem Foto, „Zurück“ aus der Startseite).
    let closes: Bool
    let onClose: () -> Void
    let onRetake: () -> Void
    let onSize: (String?) -> Void
    let onWorks: (ItemFunction) -> Void
    @Binding var route: DraftRoute?
    @ViewBuilder let menu: () -> Menu
    /// Hinweise und Börsen zwischen Kopf und Zeilen.
    @ViewBuilder let notes: () -> Notes
    @ViewBuilder let destination: (DraftRoute) -> Destination
    @ViewBuilder let bottom: () -> Bottom

    @State private var weakness: PhotoWeakness?
    @State private var enlarged = false
    @State private var typesSize = false
    @State private var sizeText = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = SurfaceStyle.current
        GeometryReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PhotoCorner(data: photo, label: sold ? nil : price, kind: .draft, height: photoHeight(proxy.size), shape: shape,
                                onPhoto: photos.isEmpty ? nil : { enlarged = true }, onLabel: { route = .price },
                                spokenLabel: spokenPrice, onWeakness: { weakness = $0 })
                        .padding(.horizontal, 12)
                    VStack(alignment: .leading, spacing: 0) {
                        if suggested, price != nil, typeSize.isAccessibilitySize { suggestionLine }
                        if let weakness, !sold { WeakPhotoLine(weakness: weakness, onRetake: onRetake) }
                        headline.padding(.top, weakness == nil || sold ? 20 : 4)
                        if !subtitle.isEmpty {
                            Text(subtitle).font(.subheadline).foregroundStyle(style.secondaryText.color)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 4)
                        }
                        if price == nil, priceOpen {
                            Button { route = .price } label: {
                                Text(T("price.step.title")).font(.body.weight(.semibold)).foregroundStyle(style.accentText.color)
                                    .frame(minHeight: 44)
                            }
                            .buttonStyle(.plain)
                        }
                        missingRow.padding(.top, 16)
                        notes().padding(.top, 16)
                        VStack(spacing: 0) {
                            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                                Button { route = row.route } label: { ShowcaseRow(title: row.title, value: row.value, open: row.open) }
                                    .buttonStyle(.plain)
                                    .accessibilityIdentifier("draft." + row.route.rawValue)
                            }
                        }
                        .padding(.top, 16)
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 24)
                }
                .padding(.top, 4)
            }
            .scrollDismissesKeyboard(.interactively)
            .overlay(alignment: .top) { floating }
        }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) { BottomArea(content: bottom) }
        .background { SwipeBack().accessibilityHidden(true) }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(item: $route) { destination($0) }
        .fullScreenCover(isPresented: $enlarged) { OriginalPhotoSheet(photos: photos) }
        .alert(T("check.size"), isPresented: $typesSize) {
            TextField("M, 38, W32/L34", text: $sizeText)
            Button(T("size.question.add")) { onSize(sizeText) }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    /// Hoch genug zum Beurteilen, mit Platz für Name und Fehlendes darunter.
    private func photoHeight(_ size: CGSize) -> CGFloat {
        typeSize.isAccessibilitySize ? LargePhoto.height(in: size.height) : min(414, max(220, size.height * 0.56))
    }

    /// Name; nach dem Verkauf rechts daneben der Erlös.
    private var headline: some View {
        let style = SurfaceStyle.current
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            Text(title)
                .font(.title.weight(.semibold))
                .foregroundStyle(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if sold, let price {
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Text(price).font(.title.weight(.light)).foregroundStyle(style.primaryText.color).lineLimit(1).layoutPriority(1)
                    .accessibilityLabel(spokenPrice ?? price)
            }
        }
    }

    private var suggestionLine: some View {
        Button { route = .price } label: {
            Text(T("show.offer.suggested")).font(.subheadline.weight(.medium)).underline()
                .foregroundStyle(SurfaceStyle.current.secondaryText.color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityIdentifier("suggestedPrice")
    }

    private var floating: some View {
        HStack {
            Button(action: onClose) { RoundIcon(systemImage: closes ? "xmark" : "chevron.left") }
                .accessibilityLabel(T(closes ? "common.close" : "show.back"))
            Spacer()
            SwiftUI.Menu { menu() } label: { RoundIcon(systemImage: "ellipsis") }
                .accessibilityLabel(T("result.more"))
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    @ViewBuilder
    private var missingRow: some View {
        switch missing {
        case .size(let shoes)?:
            choiceRow(T("show.size.choose"), needed: true) {
                SizeChips(sizes: shoes ? MissingField.shoeSizes : MissingField.letterSizes, selected: nil, onPick: { onSize($0) })
                ChoiceChip(label: T("show.size.other")) { typesSize = true }
                ChoiceChip(label: T("size.question.skip")) { onSize(nil) }
            }
        case .works(let value)?:
            choiceRow(T("show.works.title"), needed: value == nil) {
                ForEach(ItemFunction.allCases) { option in
                    ChoiceChip(label: option.label, on: option == value) { onWorks(option) }
                }
            }
        case .dimensions(let text)?:
            Button { route = .facts } label: {
                ShowcaseRow(title: T("show.dims.title"), value: text.isEmpty ? T("show.dims.add") : text, open: text.isEmpty)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("draft.dimensions")
        case nil:
            EmptyView()
        }
    }

    private func choiceRow<Chips: View>(_ title: String, needed: Bool, @ViewBuilder chips: () -> Chips) -> some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.subheadline.weight(.semibold))
                .foregroundStyle(needed ? style.accentText.color : style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8, content: chips)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8, content: chips).padding(.horizontal, 22)
                }
                .padding(.horizontal, -22)
            }
        }
    }
}

/// Größen als Knöpfe: in der Zeile nebeneinander, bei sehr großer Schrift in drei Spalten, damit mehrere zugleich zu sehen sind.
struct SizeChips: View {
    let sizes: [String]
    let selected: String?
    let onPick: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) { chips(wide: true) }
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        } else {
            chips(wide: false)
        }
    }

    private func chips(wide: Bool) -> some View {
        ForEach(sizes, id: \.self) { size in
            ChoiceChip(label: size, on: size == selected, wide: wide) { onPick(size) }
                .accessibilityLabel(T("result.size", size))
        }
    }
}

/// Börsen mit Häkchen, ruhig nebeneinander (umbrechend). `offerMarket.<Börse>` für die Oberflächen-Tests.
struct MarketTiles: View {
    let markets: [Boerse.ID]
    let checked: [Boerse.ID]
    let onToggle: (Boerse.ID) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(FlowLayout(spacing: 8))
        layout {
            ForEach(markets, id: \.self) { id in
                let on = checked.contains(id)
                let style = SurfaceStyle.current
                Button {
                    Haptics.tick()
                    onToggle(id)
                } label: {
                    HStack(spacing: 6) {
                        Text(verbatim: Boerse.find(id).name).font(.subheadline.weight(.semibold))
                            .foregroundStyle(on ? style.primaryText.color : style.secondaryTextOnTint.color)
                            .fixedSize(horizontal: false, vertical: true)
                        Image(systemName: on ? "checkmark" : "plus")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(on ? style.accentText.color : style.secondaryTextOnTint.color)
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 12)
                    .frame(minHeight: 52)
                    .background(style.card.color, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(on ? T("ww277.offer.on") : T("ww277.offer.off"))
                .accessibilityAddTraits(on ? .isSelected : [])
                .accessibilityIdentifier("offerMarket." + id.rawValue)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("ww277.offer.title"))
    }
}

/// „Bei Vinted weitermachen“: zurück zum Veröffentlichen der übergebenen, noch nicht abgeschickten Inserate.
struct ResumeButton: View {
    let cells: [BoardCell]
    var main = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ButtonText(cells.count == 1 ? T("show.publish.continue", Boerse.find(cells[0].boerse).name) : T("show.publish.continue.many", cells.count),
                       short: cells.count == 1 ? T("show.publish.continue.short") : nil)
        }
        .buttonStyle(MainOrQuietButtonStyle(main: main))
        .accessibilityIdentifier("resumeOffers")
    }
}

/// Vor „Angebot erstellen“: was mit dem Preis ist. Ein Tipp führt zur Preisseite.
struct PriceBeforeOffer: View {
    /// Betrag, den der Knopf darunter übernimmt; `nil` = es gibt noch keinen.
    let suggested: String?
    let onChange: () -> Void

    var body: some View {
        let style = SurfaceStyle.current
        Button(action: onChange) {
            Text(suggested == nil ? T("show.offer.missing.one", BoerseAssistant.fieldName(.price)) + " · " + T("price.step.title")
                 : T("show.offer.suggested"))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(suggested == nil ? style.accentText.color : style.secondaryText.color)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(suggested.map { T("boerse.field.price") + " " + $0 + ", " + T("show.offer.suggested") }
                            ?? T("show.offer.missing.one", BoerseAssistant.fieldName(.price)) + ", " + T("price.step.title"))
        .accessibilityIdentifier("priceBeforeOffer")
    }
}

/// Häkchen „ist online“ für eine Börse (wie in der Einstell-Hilfe): Stand am Teil, Anzeige und nächste Stufe.
@MainActor
func markListed(_ item: ClosetItem, on id: Boerse.ID, context: ModelContext, now: Date = .now) {
    Haptics.tick()
    item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, id, listed: true)
    item.recordListed(id, listed: true, now: now)
    if item.stage < .listed { markOnline(item, context: context) } else { try? context.save() }
}

/// Unterseite mit Titel und Karten (Angaben, Versand, Fotos, Hinweise).
struct DraftSubpage<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20, content: content)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
        }
        .environment(\.plainCards, true)
        .scrollDismissesKeyboard(.interactively)
        .pageGround()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(SurfaceStyle.current.background.color, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .solidTopEdge()
    }
}

/// Kurze Texte der Seite eines Teils.
enum DraftText {
    /// „Grün, sehr gut“: nur Belegtes (Farbe, Zustand).
    static func subtitle(_ analysis: ResaleAnalysis) -> String {
        let color = analysis.item.color.trimmingCharacters(in: .whitespacesAndNewlines)
        let state = analysis.condition.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !color.isEmpty, !state.isEmpty else { return color + state }
        return color + ", " + state.prefix(1).lowercased() + String(state.dropFirst())
    }

    /// Woher die Schätzung kommt und wie sicher sie ist (früher unter dem Preis, jetzt im „…“ der Preisseite).
    static func priceDetails(_ analysis: ResaleAnalysis, date: Date, ownSales: Int) -> [String] {
        [PriceStep.rangeLine(analysis, origin: .chosen, preselected: true),
         PriceStep.sourceLine(date: date, ownSales: ownSales, fromTable: analysis.priceSource == "table"),
         Selling.priceReason(of: analysis), T("result.reliable.body"), T("result.orientation.honest")]
            .compactMap { $0 }.filter { !$0.isEmpty }
    }

    /// „Vinted: Dir bleiben 30 €“.
    static func keep(_ value: Double, platform: ListingPlatform, selection: ShippingSelection, currency: String) -> String? {
        guard value > 0 else { return nil }
        return PriceStep.keepText(PriceDecision(askingPrice: value, origin: .own), platform: platform, selection: selection, currency: currency)
            .map { platform.name + ": " + $0 }
    }
}

/// Maße eines Möbelstücks: drei Felder in einer Reihe, nur was der Verkäufer einträgt.
struct DimensionsCard: View {
    @Bindable var item: ClosetItem
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var length = ""
    @State private var width = ""
    @State private var height = ""

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(alignment: .leading, spacing: 10) {
            layout {
                field("show.dims.length", $length)
                field("show.dims.width", $width)
                field("show.dims.height", $height)
            }
        }
        .onAppear {
            length = ItemDimensions.fieldText(item.lengthCm)
            width = ItemDimensions.fieldText(item.widthCm)
            height = ItemDimensions.fieldText(item.heightCm)
        }
    }

    private func field(_ key: String, _ text: Binding<String>) -> some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 6) {
            Text(T(key)).font(.subheadline).foregroundStyle(style.secondaryText.color).accessibilityHidden(true)
            HStack(spacing: 4) {
                TextField("", text: text)
                    .font(.body).keyboardType(.decimalPad)
                    .foregroundStyle(style.primaryText.color)
                    .accessibilityLabel(T(key) + ", cm")
                Text(verbatim: "cm").font(.body).foregroundStyle(style.secondaryTextOnTint.color).accessibilityHidden(true)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(style.secondaryButtonFill.color, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .onChange(of: text.wrappedValue) { _, _ in
            ItemDimensions.apply(length: length, width: width, height: height, to: item)
            try? context.save()
        }
    }
}
