import SwiftUI
import SwiftData
import PhotoCore

// Design „Schaufenster“, Seite eines Teils: direkt nach dem Foto (`ItemResultView`) und später aus der Startseite
// (`StackItemView`). Beide geben ihre Daten und Handlungen hinein, der Aufbau steht nur hier: Foto mit Preis-Ecke, Name, genau eine
// Frage im Mittelpunkt, darunter Börsen und alles Übrige als ruhige Liste, ein Hauptknopf unten. Selteneres steht unter „…“.

/// Unterseiten eines Teils.
enum DraftRoute: String, Identifiable, Hashable {
    case price, facts, shipping, photos, notes
    /// Titel und Beschreibung (nur neue Gestaltung, `BoldDraftPage`).
    case text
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

    /// Der Weg zu allen Angaben. Hat der Nutzer sie noch nicht bestätigt, steht das da, auch neben offenen Fragen (Q3); ist das Teil schon
    /// online, bleibt es beim Weg.
    static func facts(told: Bool, confirmed: Bool, published: Bool) -> DraftRow {
        let value = confirmed ? (told ? "" : T("facts.complete")) : published ? "" : T("show.facts.check")
        return DraftRow(route: .facts, title: T(told ? "show.row.facts.all" : "show.row.facts"), value: value, open: !confirmed && !published)
    }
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
    /// Ruhige Zeilen zu den Unterseiten; vor dem ersten Inserat hinter den offenen Fragen.
    let rows: [DraftRow]
    /// Zeichen oben links („Schließen“ nach dem Foto, „Zurück“ aus der Startseite).
    let closes: Bool
    let onClose: () -> Void
    let onRetake: () -> Void
    /// Was die Börsen noch wissen wollen, bevor es ein Inserat gibt; leer, sobald eines besteht.
    var asks: [DraftAsk] = []
    /// Eine Frage aus der Liste gleich beantworten.
    var onAsk: (BoerseField) -> Void = { _ in }
    let onSize: (String?) -> Void
    let onWorks: (ItemFunction) -> Void
    @Binding var route: DraftRoute?
    /// `false`: Die Seite liegt selbst schon über einer anderen; ihre Unterseiten öffnet dann der Pfad des Stapels (`ItemSteps`).
    var ownsPages = true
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
    /// „Funktioniert es?“ noch einmal gestellt, obwohl schon beantwortet.
    @State private var asksWorks = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }
    private var showsWeakness: PhotoWeakness? { price?.sold == true ? nil : weakness }
    /// Vor dem ersten Inserat: eine Frage in der Mitte, der Rest als Liste.
    private var asking: Bool { missing != nil || !asks.isEmpty }

    /// Was am Teil selbst offen ist (Größe, „Funktioniert es?“, Maße) geht den Fragen der Börsen vor.
    private var focus: MissingField? {
        switch missing {
        case .works(let value)? where value != nil && !asksWorks: return nil
        case .dimensions(let text)? where !text.isEmpty: return nil
        default: return missing
        }
    }
    private var focusAsk: DraftAsk? { focus == nil ? asks.first : nil }

    private enum Entry {
        case open(DraftAsk), works(ItemFunction), dimensions(String), page(DraftRow)
    }

    /// Alles außer der Frage in der Mitte, in einer Liste.
    private var entries: [Entry] {
        var list: [Entry] = []
        switch missing {
        case .works(let value?)? where !asksWorks: list.append(.works(value))
        case .dimensions(let text)? where !text.isEmpty: list.append(.dimensions(text))
        default: break
        }
        let sized: Bool = { if case .size? = focus { return true } else { return false } }()
        list += asks.filter { $0.field != focusAsk?.field && !(sized && $0.field == .size) }.map { Entry.open($0) }
        return list + rows.map { Entry.page($0) }
    }

    /// So viele Zeilen der Liste stehen über dem Knopf; die übrigen folgen beim Rollen.
    private var entriesAbove: Int {
        if large { return 0 }
        if !asking { return PhoneSize.isNarrow ? 0 : 1 }
        return PhoneSize.isNarrow ? 0 : PhoneSize.isShort || portrait ? 1 : 2
    }

    private var photoRange: ClosedRange<CGFloat> {
        if portrait, !large { let height: CGFloat = PhoneSize.isShort ? 210 : 342; return height...height }
        return (PhoneSize.isNarrow ? 150 : 190)...470
    }

    var body: some View {
        FoldPage(range: photoRange, ownHeight: large) {
            PhotoCorner(data: photo, label: price?.amount, kind: .draft, height: large ? 150 : nil, shape: shape,
                        note: price?.note, editable: price?.editable ?? false, sold: price?.sold ?? false, quiet: price?.empty ?? false,
                        onPhoto: photos.isEmpty ? nil : { enlarged = true }, onLabel: { route = .price },
                        spokenLabel: price?.spoken, onWeakness: { found in
                            weakness = found
                            portrait = PhotoCorner.isPortrait(photo, shape: shape) ?? false
                        })
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 0) {
                if let weakness = showsWeakness { WeakPhotoLine(weakness: weakness, onRetake: onRetake).padding(.top, 10) }
                headline.padding(.top, showsWeakness == nil ? 18 : 12)
                center
                if asking, focus != nil || focusAsk != nil { RowLine().padding(.top, large ? 16 : 6) }
                markets().padding(.top, asking && large ? 8 : 0)
                list(from: 0, to: entriesAbove)
                if entriesAbove == 0 { Color.clear.frame(height: 4) }
            }
            .padding(.horizontal, 20)
        } rest: {
            VStack(alignment: .leading, spacing: 0) {
                list(from: entriesAbove, to: .max)
                notes().padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .overlay(alignment: .top) { floating }
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) { BottomArea(content: bottom) }
        .background { SwipeBack().accessibilityHidden(true) }
        // Auch die Menüleiste: Einmal erschien sie auf einem kleinen iPhone unter dem Hauptknopf (26.12.2026).
        .toolbar(.hidden, for: .navigationBar, .tabBar)
        .modifier(DraftOwnPages(isOn: ownsPages, route: $route, destination: destination))
        .fullScreenCover(isPresented: $enlarged) { OriginalPhotoSheet(photos: photos) }
        .alert(T("check.size"), isPresented: $typesSize) {
            TextField("M, 38, W32/L34", text: $sizeText)
            Button(T("size.question.add")) { onSize(sizeText) }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .onAppear { portrait = PhotoCorner.isPortrait(photo, shape: shape) ?? portrait }
    }

    private func list(from start: Int, to end: Int) -> some View {
        let shown = Array(entries.enumerated()).filter { $0.offset >= start && $0.offset < end }
        return ForEach(shown, id: \.offset) { index, entry in
            if index > 0 { RowLine() }
            row(entry)
        }
    }

    @ViewBuilder
    private func row(_ entry: Entry) -> some View {
        switch entry {
        case .open(let ask):
            Button { onAsk(ask.field) } label: { ShowcaseRow(title: ask.title, value: ask.row, open: true) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ask." + ask.field.rawValue)
        case .works(let value):
            Button { WWMotion.change { asksWorks = true } } label: { ShowcaseRow(title: T("show.works.title"), value: value.label) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("draft.works")
        case .dimensions(let text):
            Button { route = .facts } label: { ShowcaseRow(title: T("show.dims.title"), value: text) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("draft.dimensions")
        case .page(let page):
            Button { route = page.route } label: { ShowcaseRow(title: page.title, value: page.value, open: page.open) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("draft." + page.route.rawValue)
        }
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
        .padding(.top, 12)
    }

    // MARK: Die eine Frage

    @ViewBuilder
    private var center: some View {
        switch focus {
        case .size(let shoes)?:
            question(T("show.size.choose"), why: DraftAsk.why(asks.first { $0.field == .size }?.boersen ?? [])) {
                VStack(alignment: .leading, spacing: large ? 12 : 0) {
                    SizeChips(sizes: shoes ? MissingField.shoeSizes : MissingField.letterSizes, selected: nil, onPick: { onSize($0) })
                    sizeLinks
                }
            }
        case .works(let value)?:
            question(T("show.works.title"), why: DraftAsk.why([])) {
                ChipFlow {
                    ForEach(ItemFunction.allCases) { option in
                        ChoiceChip(label: option.label, on: option == value) {
                            asksWorks = false
                            onWorks(option)
                        }
                    }
                }
                .padding(.bottom, 10)
            }
        case .dimensions?:
            question(T("show.dims.title"), why: DraftAsk.why([])) {
                AnswerButton(text: T("show.dims.add")) { route = .facts }.accessibilityIdentifier("draft.dimensions")
            }
        case nil:
            if let ask = focusAsk {
                question(ask.part?.question ?? ask.title, why: DraftAsk.why(ask.boersen)) {
                    AnswerButton(text: ask.value.isEmpty || ask.part != nil ? T("show.ask.enter") : ask.value) { onAsk(ask.field) }
                        .accessibilityIdentifier("ask." + ask.field.rawValue)
                }
            }
        }
    }

    /// Frage, wozu sie gut ist, Antwort. Sehr große Schrift: Der Grund steht unter der Antwort, damit sie ohne Rollen zu sehen ist.
    private func question<Answer: View>(_ title: String, why: String, @ViewBuilder answer: () -> Answer) -> some View {
        let style = SurfaceStyle.current
        let reason = Text(why).font(.subheadline).foregroundStyle(style.secondaryText.color).fixedSize(horizontal: false, vertical: true)
        return VStack(alignment: .leading, spacing: 0) {
            Text(title).font((large ? Font.body : PhoneSize.isNarrow ? .title3 : .title2).weight(.semibold)).foregroundStyle(style.accentText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !large { reason.padding(.top, 1) }
            answer().padding(.top, 12)
            if large { reason.padding(.top, 12) }
        }
        .padding(.top, large ? 24 : 20)
    }

    /// Unter den Größen, als ruhiger Text: Der Blick soll zuerst auf die Größen fallen.
    private var sizeLinks: some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 24))
        return layout {
            sizeLink(T("show.size.other")) { typesSize = true }
            sizeLink(T("show.size.without")) { onSize(nil) }
        }
    }

    private func sizeLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Text(title).font(.subheadline.weight(.medium)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Eine Angabe, nach der die Börsen fragen, mit dem, was Etikami schon weiß (Vorschlag, noch nicht übernommen).
struct DraftAsk: Equatable {
    let field: BoerseField
    let value: String
    let boersen: [Boerse.ID]
    /// Kategorie: nur noch diese Hälfte ist offen.
    var part: MissingFlow.CategoryPart? = nil

    var title: String { BoerseAssistant.fieldName(field) }

    /// Wert in der Liste: die offene Hälfte, der Vorschlag mit diesem Wort oder „fehlt“, wie in den Angaben je Börse.
    var row: String {
        if let part { return part.question }
        return value.isEmpty ? T("show.field.missing") : value + ", " + T("result.tag.suggested")
    }

    static func list(_ questions: [MissingQuestion], analysis: ResaleAnalysis, confirmed: Set<String>) -> [DraftAsk] {
        questions.map { question in
            DraftAsk(field: question.field, value: known(question.field, analysis: analysis, confirmed: confirmed), boersen: question.boersen,
                     part: question.field == .category ? MissingFlow.categoryPart(analysis, confirmed: confirmed) : nil)
        }
    }

    /// Derselbe Vorschlag, mit dem die Frage nachher vorbelegt ist (`MissingPage.prefill`).
    static func known(_ field: BoerseField, analysis: ResaleAnalysis, confirmed: Set<String>) -> String {
        switch field {
        case .category:
            return PlatformCategory.kind(analysis, confirmed: confirmed)
                .map { MissingFlow.categoryText($0, PlatformCategory.audience(analysis, confirmed: confirmed)) } ?? ""
        case .price:
            return Selling.orientationPrice(analysis).map { Money.exact($0, currency: analysis.price.normalized.currency) } ?? ""
        case .parcelSize:
            let size = Selling.suggestedParcel(for: analysis, profile: Selling.shipping)
            return size == .unset ? "" : size.title
        default:
            return ""
        }
    }

    /// Wozu die Frage gut ist: „Vinted und eBay fragen danach.“
    static func why(_ boersen: [Boerse.ID]) -> String {
        let names = boersen.map { Boerse.find($0).name }
        switch names.count {
        case 0: return T("show.ask.why.buyers")
        case 1: return T("show.ask.why.one", names[0])
        case 2, 3:
            let formatter = ListFormatter()
            formatter.locale = AppLanguage.locale
            return T("show.ask.why.many", formatter.string(from: names) ?? names.joined(separator: ", "))
        default: return T("show.ask.why.many", T("show.markets.count", names.count))
        }
    }
}

/// Antwort auf die Frage in der Mitte, wenn sie eine eigene Seite braucht: Vorschlag oder „Jetzt angeben“, ein Tipp öffnet die Seite.
struct AnswerButton: View {
    let text: String
    let action: () -> Void

    var body: some View {
        let style = SurfaceStyle.current
        Button {
            Haptics.tick()
            action()
        } label: {
            HStack(spacing: 12) {
                Text(text).font(.body.weight(.medium)).foregroundStyle(style.primaryText.color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(style.secondaryText.color)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, 20).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 52)
            // Mehrzeilig (sehr große Schrift) wächst der Knopf mit, statt unter seinen Text zu schrumpfen.
            .fixedSize(horizontal: false, vertical: true)
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(style.chipBorder.color, lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.bottom, 10)
    }
}

/// „Einstellen bei: Kleinanzeigen, Vinted, eBay“: die gemerkte Wahl in einer Zeile, ein Tipp klappt die Börsen auf.
struct MarketsRow: View {
    let markets: [Boerse.ID]
    let isOn: (Boerse.ID) -> Bool
    let onToggle: (Boerse.ID) -> Void
    /// Für Belegbilder mit `-shotMarkets YES` gleich offen.
    @State private var open = UserDefaults.standard.bool(forKey: "shotMarkets")
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let names = markets.filter(isOn).map { Boerse.find($0).name }
        let shows = open || names.isEmpty
        if !markets.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    Haptics.tick()
                    WWMotion.change { open.toggle() }
                } label: { face(names, shows: shows).contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("show.markets.at") + ", " + (names.isEmpty ? T("pick.choose") : names.joined(separator: ", ")))
                    .accessibilityHint(T(shows ? "show.collapse" : "show.expand"))
                    .accessibilityIdentifier("draft.markets")
                if shows {
                    MarketChips(markets: markets, isOn: isOn, onToggle: onToggle).padding(.top, 4).padding(.bottom, 14)
                }
                RowLine()
            }
        }
    }

    @ViewBuilder
    private func face(_ names: [String], shows: Bool) -> some View {
        let all = names.isEmpty ? T("pick.choose") : names.joined(separator: ", ")
        let open = names.isEmpty
        if typeSize.isAccessibilitySize {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    title
                    value(all, open: open).fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                arrow(shows)
            }
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
        } else {
            // Schmales iPhone oder viele Börsen: die Zahl statt der Namen.
            ViewThatFits(in: .horizontal) {
                line(all, open: open, shows: shows)
                line(T("show.markets.count", names.count), open: open, shows: shows)
            }
        }
    }

    private func line(_ text: String, open: Bool, shows: Bool) -> some View {
        HStack(spacing: 8) {
            title.lineLimit(1)
            Spacer(minLength: 12)
            value(text, open: open).lineLimit(1)
            arrow(shows)
        }
        .frame(minHeight: 52)
    }

    private var title: some View {
        Text(T("show.markets.at")).font(.body).foregroundStyle(SurfaceStyle.current.primaryText.color)
    }

    private func value(_ text: String, open: Bool) -> some View {
        Text(text).font(.subheadline).foregroundStyle(open ? SurfaceStyle.current.accentText.color : SurfaceStyle.current.secondaryText.color)
    }

    private func arrow(_ shows: Bool) -> some View {
        Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(SurfaceStyle.current.secondaryText.color)
            .rotationEffect(.degrees(shows ? 180 : 0))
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

/// Größen: sechs gleich breite Knöpfe in einer Zeile, Schuhgrößen in zwei Zeilen zu sieben; bei sehr großer Schrift drei Spalten. Nichts läuft seitlich aus dem Bild.
struct SizeChips: View {
    let sizes: [String]
    let selected: String?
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
        VStack(alignment: .leading, spacing: 12) {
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

/// „Noch 6 Angaben“, einmal je Teil und überall dieselbe Zahl; welche, steht bei den Fragen und in der Zeile jeder Börse. VoiceOver nennt alle.
struct MissingNamesLine: View {
    let fields: [BoerseField]
    var part: MissingFlow.CategoryPart? = nil
    /// Über einer Frage in der Farbe offener Aufgaben bleibt die Zahl grau.
    var quiet = false

    /// „Noch 6 Angaben“ auch auf der Startseite und über den Fragen, die eine nach der anderen kommen.
    static func count(_ count: Int) -> String { count == 1 ? T("missing.left.one") : T("missing.left.many", count) }

    /// „Fehlt noch: Für wen, Marke, Größe + 3“.
    static func text(_ fields: [BoerseField], part: MissingFlow.CategoryPart? = nil, all: Bool = false, most: Int = 3) -> String {
        let names = fields.map { field in field == .category ? part?.name ?? BoerseAssistant.fieldName(field) : BoerseAssistant.fieldName(field) }
        let shown = all ? names : Array(names.prefix(most))
        return T("show.missing.names", shown.joined(separator: ", ") + (names.count > shown.count ? " + \(names.count - shown.count)" : ""))
    }

    var body: some View {
        if !fields.isEmpty {
            Text(Self.count(fields.count)).font(quiet ? .subheadline : .subheadline.weight(.medium))
                .foregroundStyle(quiet ? SurfaceStyle.current.secondaryText.color : SurfaceStyle.current.accentText.color)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                .accessibilityLabel(Self.count(fields.count) + ". " + Self.text(fields, part: part, all: true))
                .accessibilityIdentifier("missingNames")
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

/// „Inserat erstellen“; fehlt danach noch etwas, heißt er „Weiter“ und führt gleich zur nächsten Frage (welche, steht in der Liste).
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
    context.keep()
    Announce.say(Boerse.find(id).name + ": " + T("show.offer.notonline"))
}

/// Häkchen „ist online“ für eine Börse (wie in der Einstell-Hilfe): Stand am Teil, Anzeige und nächste Stufe.
@MainActor
func markListed(_ item: ClosetItem, on id: Boerse.ID, context: ModelContext, now: Date = .now) {
    Haptics.tick()
    item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, id, listed: true)
    item.recordListed(id, listed: true, now: now)
    if item.stage < .listed { markOnline(item, context: context) } else { context.keep() }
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

/// Unterseiten, die die Seite selbst öffnet: nur an der Wurzel ihres Stapels.
struct DraftOwnPages<Destination: View>: ViewModifier {
    let isOn: Bool
    @Binding var route: DraftRoute?
    let destination: (DraftRoute) -> Destination

    @ViewBuilder
    func body(content: Content) -> some View {
        if isOn { content.navigationDestination(item: $route) { destination($0) } } else { content }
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
        [Revaluation.hint(analysis), PriceStep.rangeLine(analysis, origin: .chosen, preselected: true),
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
            context.keep()
        }
    }
}
