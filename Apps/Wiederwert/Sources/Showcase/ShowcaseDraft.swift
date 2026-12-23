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
            let words = (analysis.itemGroup ?? "") + " " + (analysis.item.category + " " + analysis.item.title).lowercased()
            return .size(shoes: ["shoes", "boots", "schuh", "sneaker", "stiefel", "boot"].contains { words.contains($0) })
        }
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
                    PhotoCorner(data: photo, label: price, kind: .draft, height: photoHeight(proxy.size), shape: shape,
                                onPhoto: photos.isEmpty ? nil : { enlarged = true }, onLabel: { route = .price },
                                spokenLabel: spokenPrice, onWeakness: { weakness = $0 })
                        .padding(.horizontal, 12)
                    VStack(alignment: .leading, spacing: 0) {
                        if let weakness { WeakPhotoLine(weakness: weakness, onRetake: onRetake) }
                        Text(title)
                            .font(.title.weight(.semibold))
                            .foregroundStyle(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                            .padding(.top, weakness == nil ? 20 : 4)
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
        min(414, max(240, size.height * (typeSize.isAccessibilitySize ? 0.42 : 0.56)))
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
                ForEach(shoes ? MissingField.shoeSizes : MissingField.letterSizes, id: \.self) { size in
                    ChoiceChip(label: size) { onSize(size) }
                        .accessibilityLabel(T("result.size", size))
                }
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

/// Inserate eines Teils je Börse: Häkchen, Stand oder was fehlt, Stift zum Korrigieren, „Ist online“ nach der Übergabe.
struct OfferRows: View {
    let item: ClosetItem
    let showPrice: Bool
    @Binding var deselected: Set<BoardCell>
    let onOnline: (Boerse.ID) -> Void

    /// Angehakte, noch offene Inserate dieses Teils.
    static func chosen(_ item: ClosetItem, deselected: Set<BoardCell>) -> [BoardCell] {
        Video12Offer.cells(items: [item]).filter { !deselected.contains($0) && Video12Offer.isOpen(item.listing(on: $0.boerse)?.status) }
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Video12Offer.cells(items: [item]), id: \.self) { cell in row(cell) }
        }
    }

    private func row(_ cell: BoardCell) -> some View {
        let style = SurfaceStyle.current
        let boerse = Boerse.find(cell.boerse)
        let state = item.listing(on: cell.boerse)?.status
        let open = Video12Offer.isOpen(state)
        let on = open && !deselected.contains(cell)
        let missing = BoerseDrafts.missing(Video12Offer.steps(for: item, boerse: cell.boerse, showPrice: showPrice), boerse: boerse)
        return HStack(alignment: .center, spacing: 8) {
            Button {
                Haptics.tick()
                if deselected.contains(cell) { deselected.remove(cell) } else { deselected.insert(cell) }
            } label: {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: open && !on ? "circle" : "checkmark")
                        .font(.body.weight(.bold))
                        .foregroundStyle(open && !on ? style.secondaryText.color : style.accentText.color)
                        .frame(width: 24)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(verbatim: boerse.name).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        Text(open && !missing.isEmpty
                             ? T("ww277.offer.missing", missing.map { BoerseAssistant.fieldName($0) }.joined(separator: ", "))
                             : T(Video12Offer.stateKey(state)))
                            .font(.subheadline)
                            .foregroundStyle(open && !missing.isEmpty ? style.accentText.color : style.secondaryText.color)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!open)
            .accessibilityValue(on ? T("ww277.offer.on") : T("ww277.offer.off"))
            .accessibilityIdentifier("offerRow." + cell.boerse.rawValue)
            if open {
                NavigationLink { AdReviewView(item: item, start: cell.boerse, only: true) } label: {
                    Image(systemName: "pencil").font(.body).foregroundStyle(style.primaryText.color).frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("ww277.offer.correct") + " " + boerse.name)
            } else if state == .handedOver {
                // „Online“ setzt nur dieser Tipp des Nutzers, nie die App von selbst.
                Button { onOnline(cell.boerse) } label: {
                    Text(T("online.yes")).font(.subheadline.weight(.semibold)).foregroundStyle(style.accentText.color)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("ww277.offer.online", boerse.name))
                .accessibilityIdentifier("isOnline." + cell.boerse.rawValue)
            }
        }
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
            VStack(alignment: .leading, spacing: 16, content: content)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
        }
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

/// Maße eines Möbelstücks: drei Felder, nur was der Verkäufer einträgt.
struct DimensionsCard: View {
    @Bindable var item: ClosetItem
    @Environment(\.modelContext) private var context
    @State private var length = ""
    @State private var width = ""
    @State private var height = ""

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("show.dims.title")).font(.body.weight(.semibold)).accessibilityAddTraits(.isHeader)
                field("stackitem.dims.length", $length)
                field("stackitem.dims.width", $width)
                field("stackitem.dims.height", $height)
                Text(T("stackitem.dims.hint")).font(.footnote).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
            }
        }
        .onAppear {
            length = ItemDimensions.fieldText(item.lengthCm)
            width = ItemDimensions.fieldText(item.widthCm)
            height = ItemDimensions.fieldText(item.heightCm)
        }
    }

    private func field(_ key: String, _ text: Binding<String>) -> some View {
        TextField(T(key), text: text)
            .font(.body).keyboardType(.decimalPad)
            .padding(.horizontal, 16)
            .frame(minHeight: 48)
            .background(SurfaceStyle.current.segment.color, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityLabel(T(key))
            .onChange(of: text.wrappedValue) { _, _ in
                ItemDimensions.apply(length: length, width: width, height: height, to: item)
                try? context.save()
            }
    }
}
