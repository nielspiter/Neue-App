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

/// Eine ruhige Zeile der Seite: öffnet eine Unterseite.
struct DraftRow {
    let route: DraftRoute
    let title: String
    let value: String
    let open: Bool
}

/// Die Angabe in der Ecke: Betrag, was für einer es ist und ob ein Tipp ihn ändert.
struct DraftPrice: Equatable {
    let amount: String
    let note: String?
    var editable = true
    var sold = false
    /// Noch kein Betrag („– €“ mit „Preis festlegen“).
    var empty = false

    var spoken: String {
        if empty { return T("boerse.field.price") + ", " + T("price.step.title") }
        return ([(sold ? "" : T("boerse.field.price") + " ") + amount, note].compactMap { $0 }).joined(separator: ", ")
    }

    /// „– €“, solange nichts festgelegt ist.
    static func open(currency: String) -> DraftPrice {
        DraftPrice(amount: "– " + Selling.symbol(for: currency), note: T("price.step.title"), empty: true)
    }

    /// Wort unter dem Betrag: „Vorschlag“, solange er nur vorgeschlagen ist, sonst die Preisart. Der Stift fehlt, sobald ein Inserat
    /// online ist.
    static func of(_ amount: String, suggested: Bool, kind: PriceKind?, online: Bool) -> DraftPrice {
        let note: String
        switch kind {
        case _ where suggested: note = T("result.tag.suggested")
        case .negotiable?: note = T("show.price.negotiable")
        case .fixed?: note = T("price.kind.fixed")
        default: note = T("result.ownPrice.title")
        }
        return DraftPrice(amount: amount, note: note, editable: !online)
    }
}

struct DraftPage<Menu: View, Head: View, Markets: View, Notes: View, Destination: View, Bottom: View>: View {
    let photo: Data?
    let photos: [Data]
    let title: String
    let subtitle: String
    /// `nil`: keine Ecke (Preisanzeige aus).
    let price: DraftPrice?
    let shape: ItemShape
    let missing: MissingField?
    /// Die erste Zeile (Angaben) steht noch über der Faltkante, die übrigen darunter.
    let rows: [DraftRow]
    /// Zeichen oben links („Schließen“ nach dem Foto, „Zurück“ aus der Startseite).
    let closes: Bool
    let onClose: () -> Void
    let onRetake: () -> Void
    let onSize: (String?) -> Void
    let onWorks: (ItemFunction) -> Void
    @Binding var route: DraftRoute?
    @ViewBuilder let menu: () -> Menu
    /// Direkt unter dem Namen: wie viele Angaben fehlen, wo verkauft wurde.
    @ViewBuilder let head: () -> Head
    /// Zeilen je Börse und die Wahl der Börsen.
    @ViewBuilder let markets: () -> Markets
    /// Hinweise unter den Zeilen.
    @ViewBuilder let notes: () -> Notes
    @ViewBuilder let destination: (DraftRoute) -> Destination
    @ViewBuilder let bottom: () -> Bottom

    @State private var weakness: PhotoWeakness?
    @State private var enlarged = false
    @State private var typesSize = false
    @State private var sizeText = ""
    @State private var portrait = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }
    private var showsWeakness: PhotoWeakness? { price?.sold == true ? nil : weakness }
    /// Auf den schmalsten iPhones stehen die Börsen ganz über dem Knopf, die Zeile „Angaben“ beginnt darunter.
    private var firstRowBelow: Bool { PhoneSize.isNarrow && !large }

    private var photoRange: ClosedRange<CGFloat> {
        if portrait, !large { let height: CGFloat = PhoneSize.isShort ? 210 : 342; return height...height }
        return (PhoneSize.isNarrow ? 150 : 190)...420
    }

    var body: some View {
        FoldPage(range: photoRange, ownHeight: large) {
            PhotoCorner(data: photo, label: price?.amount, kind: .draft, height: large ? LargePhoto.limit : nil, shape: shape,
                        note: price?.note, editable: price?.editable ?? false, sold: price?.sold ?? false, quiet: price?.empty ?? false,
                        whole: portrait, onPhoto: photos.isEmpty ? nil : { enlarged = true }, onLabel: { route = .price },
                        spokenLabel: price?.spoken, onWeakness: { found in
                            weakness = found
                            portrait = PhotoCorner.isPortrait(photo, shape: shape) ?? false
                        })
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 0) {
                if let weakness = showsWeakness { WeakPhotoLine(weakness: weakness, onRetake: onRetake).padding(.top, 10) }
                headline.padding(.top, showsWeakness == nil ? 18 : 12)
                missingRow
                markets()
                if let first = rows.first, !firstRowBelow { row(first) } else { Color.clear.frame(height: 4) }
            }
            .padding(.horizontal, 20)
        } rest: {
            VStack(alignment: .leading, spacing: 0) {
                if firstRowBelow, let first = rows.first { row(first) }
                ForEach(Array(rows.dropFirst().enumerated()), id: \.offset) { _, entry in
                    RowLine()
                    row(entry)
                }
                notes().padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .overlay(alignment: .top) { floating }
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
        .onAppear { portrait = PhotoCorner.isPortrait(photo, shape: shape) ?? portrait }
    }

    private func row(_ entry: DraftRow) -> some View {
        Button { route = entry.route } label: { ShowcaseRow(title: entry.title, value: entry.value, open: entry.open) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("draft." + entry.route.rawValue)
    }

    private var headline: some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 3) {
            Balanced {
                Text(title)
                    .font(.title.weight(.semibold))
                    .foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityAddTraits(.isHeader)
            if !subtitle.isEmpty {
                Text(subtitle).font(.subheadline).foregroundStyle(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            head()
        }
    }

    private var floating: some View {
        let onGround = portrait && !large
        return HStack {
            Button(action: onClose) { RoundIcon(systemImage: closes ? "xmark" : "chevron.left") }
                .accessibilityLabel(T(closes ? "common.close" : "show.back"))
            Spacer()
            SwiftUI.Menu { menu() } label: { RoundIcon(systemImage: "ellipsis", onPage: onGround) }
                .accessibilityLabel(T("result.more"))
                .padding(.trailing, onGround ? -4 : 0)
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    // MARK: Fehlende Angabe

    @ViewBuilder
    private var missingRow: some View {
        switch missing {
        case .size(let shoes)?: sizeQuestion(shoes: shoes).padding(.top, large ? 20 : 12)
        case .works(let value)?:
            VStack(alignment: .leading, spacing: 10) {
                question(T("show.works.title"), needed: value == nil)
                ChipFlow {
                    ForEach(ItemFunction.allCases) { option in
                        ChoiceChip(label: option.label, on: option == value) { onWorks(option) }
                    }
                }
            }
            .padding(.top, 18)
        case .dimensions(let text)?:
            Button { route = .facts } label: {
                ShowcaseRow(title: T("show.dims.title"), value: text.isEmpty ? T("show.dims.add") : text, open: text.isEmpty)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("draft.dimensions")
            .padding(.top, 11)
        case nil:
            EmptyView()
        }
    }

    private func question(_ title: String, needed: Bool) -> some View {
        let style = SurfaceStyle.current
        return Text(title).font(PhoneSize.isNarrow && !large ? .subheadline.weight(.semibold) : .body.weight(.semibold))
            .foregroundStyle(needed ? style.accentText.color : style.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// „Größe wählen“ mit „Andere“ und „Ohne Größe“ in der Zeile, darunter die üblichen Größen.
    private func sizeQuestion(shoes: Bool) -> some View {
        let sizes = shoes ? MissingField.shoeSizes : MissingField.letterSizes
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(spacing: PhoneSize.isNarrow ? 6 : 8))
        return VStack(alignment: .leading, spacing: large ? 12 : 6) {
            layout {
                question(T("show.size.choose"), needed: true)
                if !large { Spacer(minLength: 0) }
                if !shoes { QuietPill(label: T("show.size.other"), growsUp: true) { typesSize = true } }
                QuietPill(label: T("show.size.without"), growsUp: true) { onSize(nil) }
            }
            .frame(minHeight: 44)
            SizeChips(sizes: sizes, selected: nil, onOther: shoes ? { typesSize = true } : nil, onPick: { onSize($0) })
        }
    }
}

/// Knöpfe nebeneinander mit Umbruch, bei sehr großer Schrift untereinander.
struct ChipFlow<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                                                  : AnyLayout(FlowLayout(spacing: PhoneSize.isNarrow ? 6 : 8))
        layout { content() }
    }
}

/// Größen: sechs gleich breite Knöpfe in einer Zeile, Schuhgrößen in zwei Zeilen zu sieben mit „Andere“ im letzten Feld; bei sehr großer
/// Schrift drei Spalten. Nichts läuft seitlich aus dem Bild.
struct SizeChips: View {
    let sizes: [String]
    let selected: String?
    /// „Andere“ als letztes Feld.
    var onOther: (() -> Void)? = nil
    let onPick: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Spalten: Buchstaben alle in eine Zeile, Zahlen zu sieben.
    static func columns(_ count: Int, large: Bool) -> Int { large ? 3 : count <= 7 ? count : 7 }

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let gap: CGFloat = large ? 8 : PhoneSize.isNarrow ? 5 : 7
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(minimum: 0), spacing: gap), count: Self.columns(sizes.count, large: large)), spacing: 8) {
            ForEach(sizes, id: \.self) { size in
                ChoiceChip(label: size, on: size == selected, wide: true) { onPick(size) }
                    .accessibilityLabel(T("result.size", size))
            }
            if let onOther {
                ChoiceChip(label: large ? T("show.size.other") : "…", wide: true, action: onOther).accessibilityLabel(T("show.size.other"))
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Börsen als Auswahlknöpfe wie überall. `offerMarket.<Börse>` für die Oberflächen-Tests.
struct MarketChips: View {
    var title: String? = nil
    let markets: [Boerse.ID]
    let isOn: (Boerse.ID) -> Bool
    var label: (Boerse.ID) -> String = { Boerse.find($0).name }
    let onToggle: (Boerse.ID) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let title {
                Text(title).font(.body.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            ChipFlow {
                ForEach(markets, id: \.self) { id in
                    ChoiceChip(label: label(id), on: isOn(id)) { onToggle(id) }
                        .accessibilityValue(isOn(id) ? T("ww277.offer.on") : T("ww277.offer.off"))
                        .accessibilityIdentifier("offerMarket." + id.rawValue)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title ?? T("ww277.offer.title"))
    }
}

/// „Noch 6 Angaben“ in der Farbe offener Aufgaben, einmal je Teil.
struct MissingCountLine: View {
    let count: Int

    static func text(_ count: Int) -> String { count == 1 ? T("missing.left.one") : T("missing.left.many", count) }

    var body: some View {
        if count > 0 {
            Text(Self.text(count)).font(.subheadline.weight(.medium)).foregroundStyle(SurfaceStyle.current.accentText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("missingCount")
        }
    }
}

/// „Weitermachen (3)“: alle begonnenen, noch nicht abgeschickten Inserate der Reihe nach.
struct ResumeButton: View {
    let cells: [BoardCell]
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ButtonText(cells.count == 1 ? T("show.publish.continue.short") : T("show.publish.continue.many", cells.count),
                       short: T("show.publish.continue.short"))
        }
        .buttonStyle(SurfacePrimaryButtonStyle())
        .accessibilityIdentifier("resumeOffers")
    }
}

/// „Inserat erstellen“; fehlt danach noch etwas, nennt der Knopf die Zahl und führt gleich dorthin.
struct CreateButton: View {
    let missing: Int
    /// „Alle der Reihe nach“: danach kommt sofort das nächste Teil.
    var next = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ButtonText(Video12Offer.createTitle(missing: missing, next: next), short: T(missing > 0 && !next ? "missing.next" : "show.offer.create.short"))
        }
        .buttonStyle(SurfacePrimaryButtonStyle())
        .accessibilityIdentifier("createOffers")
    }
}

/// „Doch nicht online“ (H3): Das Inserat bleibt mit seinen Angaben, beim nächsten Öffnen kommt die Warnung vor einer doppelten Anzeige. Ist
/// das Teil nirgends mehr online, geht es eine Stufe zurück, und die Erinnerung an Ladenhüter entfällt.
@MainActor
func markNotOnline(_ item: ClosetItem, on id: Boerse.ID, context: ModelContext, now: Date = .now) {
    Haptics.tick()
    Video12Offer.undoOnline(item, on: id, now: now)
    if item.stage == .listed, !Video12Offer.isOnlineSomewhere(item) {
        item.stage = .priced
        item.listedAt = nil
        Selling.cancelStaleReminder(for: item.id)
    }
    try? context.save()
    Announce.say(Boerse.find(id).name + ": " + T("show.offer.notonline"))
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
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28, content: content)
                .padding(.horizontal, 20)
                .padding(.top, 4)
                .padding(.bottom, 24)
        }
        .environment(\.plainCards, true)
        .scrollDismissesKeyboard(.interactively)
        .pageGround()
        .pageBar(title) { dismiss() }
    }
}

/// Kurze Texte der Seite eines Teils.
enum DraftText {
    /// „Grün, sehr gut, M“: nur Belegtes (Farbe, Zustand, Größe).
    static func subtitle(_ analysis: ResaleAnalysis, confirmed: Set<String> = []) -> String {
        func trimmed(_ value: String) -> String { value.trimmingCharacters(in: .whitespacesAndNewlines) }
        let color = trimmed(analysis.item.color), state = trimmed(analysis.condition.title)
        let size = Selling.backing(analysis, confirmed: confirmed).size ? trimmed(analysis.item.size) : ""
        let grade = color.isEmpty ? state : state.prefix(1).lowercased() + String(state.dropFirst())
        return [color, grade, size].filter { !$0.isEmpty }.joined(separator: ", ")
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
