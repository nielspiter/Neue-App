import SwiftUI
import SwiftData
import PhotoCore

// WW-0277 (Video 10.12., Teil C, Punkte 8–14): Ansichten „Angebot erstellen“, Inserate je Börse und „Veröffentlichen“.
// Nur mit neuer Oberfläche (`Video12Offer.isOn`). Logik in `Video12Offer` (Video12.swift). Keine Anmeldung bei Börsen,
// keine Passwort-Felder, nichts wird von selbst eingestellt: Übergeben öffnet App oder Webseite der Börse, abgeschickt wird dort.

/// Börsen aus dem Profil mit Häkchen (alle gewählten vorgewählt) und Knopf „Angebot erstellen“: je angehakter Börse ein
/// Inserat für dieses Teil. Auf der Ergebnisseite ist das Teil noch nicht abgelegt; `onNeedItem` legt es dann zuerst ab.
struct OfferCreateCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    /// Das Teil, sobald es abgelegt ist; `nil` auf der Ergebnisseite vor dem Ablegen.
    let item: ClosetItem?
    /// Ergebnisseite: Teil ablegen und zurückgeben (über den bisherigen Weg `saveOnly`).
    var onNeedItem: (() -> ClosetItem?)? = nil
    /// „Alle der Reihe nach auswerten“: nach dem Erstellen gleich zum nächsten Teil.
    var onNext: (() -> Void)? = nil
    @AppStorage(BoerseSetup.chosenKey) private var chosenRaw = ""
    @AppStorage(BoerseSetup.doneKey) private var setupDone = false
    @AppStorage(Video12Offer.checkedKey) private var checkedRaw = ""
    @State private var created: Int?

    var body: some View {
        // Liest die gespeicherten Werte, damit die Karte nach einer Änderung im Profil neu zeichnet.
        let _ = (chosenRaw, setupDone)
        let chosen: [Boerse.ID] = BoerseSetup.load().chosen
        let checked: [Boerse.ID] = Video12Offer.checked(chosen: chosen, stored: checkedRaw)
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("ww277.offer.title"))
                    .font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(T("ww277.offer.lead"))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(chosen, id: \.self) { id in
                        checkRow(id, on: checked.contains(id), checked: checked)
                    }
                }
                Button {
                    create(checked)
                } label: {
                    Text(T(onNext == nil ? "ww277.offer.create" : "ww277.offer.createNext"))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .planPrimaryButton()
                .disabled(checked.isEmpty || (item == nil && onNeedItem == nil))
                .accessibilityIdentifier("createOffers")
                if let created {
                    Text(T("ww277.offer.created", created))
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func checkRow(_ id: Boerse.ID, on: Bool, checked: [Boerse.ID]) -> some View {
        Button {
            Haptics.tick()
            checkedRaw = Video12Offer.raw(Video12Offer.toggled(checked, id))
        } label: {
            HStack(spacing: 12) {
                Image(systemName: on ? "checkmark.square.fill" : "square")
                    .foregroundStyle(on ? theme.accent : Color.quietText)
                    .accessibilityHidden(true)
                Text(verbatim: Boerse.find(id).name)
                    .font(theme.font(.body))
                    .foregroundStyle(Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(on ? T("ww277.offer.on") : T("ww277.offer.off"))
        // Fester Name für die Oberflächen-Tests (WW-0277), unabhängig vom sichtbaren Namen der Börse.
        .accessibilityIdentifier("offerMarket." + id.rawValue)
    }

    private func create(_ checked: [Boerse.ID]) {
        guard !checked.isEmpty else { return }
        let target: ClosetItem? = item ?? onNeedItem?()
        guard let target else { return }
        Haptics.tick()
        checkedRaw = Video12Offer.raw(checked)
        let cells = Video12Offer.create(on: target, boersen: checked, now: .now)
        try? context.save()
        created = cells.count
        Announce.say(T("ww277.offer.created", cells.count))
        onNext?()
    }
}

/// Inserate je Börse eines oder mehrerer Teile: je Inserat ein Häkchen (ab Werk alle offenen), „Korrigieren“ öffnet die
/// Felder der Börse (`AdReviewView`), darunter „Veröffentlichen“ für die angehakten.
struct OfferListSection: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    let items: [ClosetItem]
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Abgewählte Inserate (ab Werk ist jedes offene angehakt).
    @State private var deselected: Set<BoardCell> = []
    @State private var publishing: [BoardCell]?

    var body: some View {
        let cells: [BoardCell] = Video12Offer.cells(items: items)
        if !cells.isEmpty {
            let chosen: [BoardCell] = cells.filter { cell in
                !deselected.contains(cell) && Video12Offer.isOpen(status(cell))
            }
            Card(padding: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    let list = Video12Offer.checklist(cells, needsWork: needsWork)
                    header(cells: cells, ready: Set(list.ready))
                    // Prüfliste: erst was fehlt, dann was fertig ist (Design Platz 1, 14.12.2026).
                    if !list.open.isEmpty {
                        groupTitle(T("ww277.offer.check.open", list.open.count))
                        ForEach(list.open, id: \.self) { cell in
                            row(cell)
                            Divider()
                        }
                    }
                    if !list.ready.isEmpty {
                        groupTitle(T("ww277.offer.check.ready", list.ready.count))
                        ForEach(list.ready, id: \.self) { cell in
                            row(cell)
                            Divider()
                        }
                    }
                    Button {
                        publishing = Video12Offer.publishOrder(chosen)
                    } label: {
                        Text(T("ww277.offer.publish", chosen.count))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                    .planPrimaryButton()
                    .disabled(chosen.isEmpty)
                    .accessibilityIdentifier("publishOffers")
                    Text(T("ww277.offer.publish.note"))
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .sheet(isPresented: Binding(get: { publishing != nil }, set: { if !$0 { publishing = nil } })) {
                OfferPublishSheet(queue: publishing ?? [], items: items)
            }
            .task {
                guard let shot = TaskShots.offers, shot != "list", publishing == nil else { return }
                try? await Task.sleep(for: .milliseconds(300))
                publishing = Video12Offer.publishOrder(chosen)
            }
        }
    }

    private func itemFor(_ cell: BoardCell) -> ClosetItem? { items.first { $0.id == cell.itemID } }

    /// Fehlt diesem Inserat noch eine Angabe der Börse?
    private func needsWork(_ cell: BoardCell) -> Bool {
        guard let item = itemFor(cell) else { return false }
        let steps = Video12Offer.steps(for: item, boerse: cell.boerse, showPrice: showPrice)
        return !BoerseDrafts.missing(steps, boerse: Boerse.find(cell.boerse)).isEmpty
    }

    /// Kopf der Prüfliste: wie viele Inserate; für VoiceOver auch, wie viele davon fertig sind.
    private func header(cells: [BoardCell], ready: Set<BoardCell>) -> some View {
        // Wort und Zahl getrennt (keine Mehrzahl-Formen nötig): „Inserate 4“.
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("ww277.offer.check.count"))
                .font(WWFont.head(28, relativeTo: .title))
                .fixedSize(horizontal: false, vertical: true)
            Text(verbatim: String(cells.count))
                .font(WWFont.figure(28, relativeTo: .title))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ww277.offer.check.a11y", cells.count, ready.count))
        .accessibilityAddTraits(.isHeader)
    }

    private func groupTitle(_ text: String) -> some View {
        Text(text)
            .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(Color.quietText)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
            .accessibilityAddTraits(.isHeader)
    }

    private func status(_ cell: BoardCell) -> BoerseListing.Status? { itemFor(cell)?.listing(on: cell.boerse)?.status }

    @ViewBuilder
    private func row(_ cell: BoardCell) -> some View {
        if let item = itemFor(cell) {
            let state = status(cell)
            let open = Video12Offer.isOpen(state)
            let on = open && !deselected.contains(cell)
            let boerse = Boerse.find(cell.boerse)
            let steps = Video12Offer.steps(for: item, boerse: cell.boerse, showPrice: showPrice)
            let missing = BoerseDrafts.missing(steps, boerse: boerse)
            VStack(alignment: .leading, spacing: 6) {
                Button {
                    Haptics.tick()
                    if deselected.contains(cell) { deselected.remove(cell) } else { deselected.insert(cell) }
                } label: {
                    // Größte Schrift: Foto und Häkchen oben, der Text darunter über die ganze Breite.
                    let large = typeSize.isAccessibilitySize
                    let mark = Image(systemName: open ? (on ? "checkmark.circle.fill" : "circle") : "checkmark")
                        .font(.title3)
                        .foregroundStyle(on ? theme.accent : Color.quietText)
                        .accessibilityHidden(true)
                    let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
                                       : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
                    layout {
                        HStack {
                            ItemThumb(data: item.photo, size: large ? 96 : 56)
                            if large { Spacer(); mark }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: boerse.name)
                                .font(theme.font(.body, weight: .semibold))
                                .foregroundStyle(Color.primary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(verbatim: Selling.safeTitle(of: item))
                                .font(theme.font(.footnote)).foregroundStyle(Color.primary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(missing.isEmpty ? T(Video12Offer.stateKey(state))
                                 : T("ww277.offer.missing", missing.map { BoerseAssistant.fieldName($0) }.joined(separator: ", ")))
                                .font(theme.font(.footnote))
                                .foregroundStyle(missing.isEmpty ? Color.quietText : Color.openText)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if !large {
                            Spacer(minLength: 0)
                            mark
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!open)
                .accessibilityValue(on ? T("ww277.offer.on") : T("ww277.offer.off"))
                .accessibilityIdentifier("offerRow." + cell.boerse.rawValue)
                if open {
                    NavigationLink {
                        AdReviewView(item: item, start: cell.boerse, only: true)
                    } label: {
                        Label(T("ww277.offer.correct"), systemImage: "pencil")
                            .font(theme.font(.footnote))
                            .frame(minHeight: 44, alignment: .leading)
                    }
                } else if state == .handedOver {
                    // „Online“ setzt nur dieser Tipp des Nutzers, nie die App von selbst.
                    Button {
                        markListed(item, cell.boerse)
                    } label: {
                        Label(T("ww277.offer.online", boerse.name), systemImage: "megaphone")
                            .font(theme.font(.footnote))
                            .frame(minHeight: 44, alignment: .leading)
                    }
                    .accessibilityIdentifier("isOnline." + cell.boerse.rawValue)
                }
            }
        }
    }

    /// Wie das Häkchen „eingestellt“ der Einstell-Hilfe (`BoerseAssistantView.setListed`).
    private func markListed(_ item: ClosetItem, _ id: Boerse.ID) {
        Haptics.tick()
        item.listedBoersenRaw = BoerseListed.setting(item.listedBoersenRaw, id, listed: true)
        item.recordListed(id, listed: true, now: .now)
        if item.stage < .listed {
            markOnline(item, context: context)
        } else {
            try? context.save()
        }
    }
}

/// Alle Inserate je Börse über alle Teile (aus der Übersicht), ein Knopf fest unten. Ein Teil steht groß mit seinem Preis in der Ecke, mehrere
/// je mit kleinem Foto; darunter eine Zeile je Börse (`OfferRows`).
struct OfferListSheet: View {
    let items: [ClosetItem]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @State private var deselected: Set<BoardCell> = []
    @State private var publishing: PublishRun?
    @State private var completing: MissingRun?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var shown: [ClosetItem] { items.filter { !Video12Offer.cells(items: [$0]).isEmpty } }

    var body: some View {
        let shown = self.shown
        let chosen = shown.flatMap { Video12Offer.openCells($0, deselected: deselected) }
        NavigationStack {
            content(shown, chosen: chosen)
                .pageGround()
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    if !shown.isEmpty { BottomArea { buttons(shown, chosen: chosen) } }
                }
                .pageBar(T("ww277.offer.list.title"), short: T("ww277.offer.check.count"), closes: true, sheet: true) { dismiss() }
                .sheet(item: $publishing) { OfferPublishSheet(queue: $0.cells, items: items) }
                .sheet(item: $completing) { MissingSheet(items: items, run: $0) }
                .task {
                    guard let shot = TaskShots.offers, shot != "list", publishing == nil else { return }
                    try? await Task.sleep(for: .milliseconds(300))
                    if shot == "missing" { return completing = MissingRun(cells: chosen) }
                    publish(chosen.isEmpty ? shown.flatMap { Video12Offer.resumable($0) } : chosen)
                }
        }
        .environment(\.inSheet, true)
        .solidSheet()
    }

    @ViewBuilder
    private func content(_ shown: [ClosetItem], chosen: [BoardCell]) -> some View {
        if shown.count == 1, let item = shown.first {
            single(item, chosen: chosen)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    if shown.isEmpty {
                        Text(T("ww277.offer.empty")).font(.body).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(shown) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            OfferItemHeader(item: item, showPrice: showPrice, missing: missing(item))
                            rows(item)
                        }
                    }
                    anyway(shown, chosen: chosen)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
        }
    }

    private func single(_ item: ClosetItem, chosen: [BoardCell]) -> some View {
        let row = StackRowContent(item: item, showPrice: showPrice)
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        let large = typeSize.isAccessibilitySize
        return FoldPage(range: 104...400, ownHeight: large, top: 7) {
            PhotoCorner(data: item.showcasePhoto, label: row.priceOpen ? DraftPrice.open(currency: currency).amount : row.price, kind: .hero,
                        height: large ? LargePhoto.list : nil, shape: ItemShape.of(item.analysis), quiet: row.priceOpen,
                        spokenLabel: row.price.map { T("boerse.field.price") + " " + $0 })
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 0) {
                Text(row.title).font(.title2.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    .accessibilityAddTraits(.isHeader)
                MissingNamesLine(fields: missing(item), part: MissingFlow.categoryPart(item)).padding(.top, 2)
                rows(item).padding(.top, 6)
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 8)
        } rest: {
            anyway([item], chosen: chosen).padding(.horizontal, 20).padding(.bottom, 16)
        }
    }

    private func missing(_ item: ClosetItem) -> [BoerseField] {
        MissingFlow.open(item, deselected: deselected, showPrice: showPrice).map(\.field)
    }

    private func rows(_ item: ClosetItem) -> some View {
        OfferRows(item: item, showPrice: showPrice, deselected: $deselected,
                  onOnline: { markListed(item, on: $0, context: context) },
                  onNotOnline: { markNotOnline(item, on: $0, context: context) },
                  onResume: { publishing = PublishRun(cells: [$0]) })
    }

    @ViewBuilder
    private func anyway(_ shown: [ClosetItem], chosen: [BoardCell]) -> some View {
        if typeSize.isAccessibilitySize {
            AnywayButton(action: OfferAction.of(chosen, items: shown, showPrice: showPrice)) { publish(chosen) }
        }
    }

    @ViewBuilder
    private func buttons(_ shown: [ClosetItem], chosen: [BoardCell]) -> some View {
        let waiting = shown.flatMap { Video12Offer.resumable($0) }
        if chosen.isEmpty, !waiting.isEmpty {
            ResumeButton(cells: waiting) { publish(waiting) }
        } else {
            OfferButtons(action: OfferAction.of(chosen, items: shown, showPrice: showPrice),
                         onComplete: { completing = MissingRun(cells: chosen) }, onPublish: { publish(chosen) })
        }
    }

    private func publish(_ cells: [BoardCell]) { publishing = PublishRun(cells: Video12Offer.publishOrder(cells)) }
}

/// Ein Teil über seinen Inseraten: kleines Foto, Name, Preis und einmal, welche Angaben fehlen.
private struct OfferItemHeader: View {
    let item: ClosetItem
    let showPrice: Bool
    let missing: [BoerseField]

    var body: some View {
        let style = SurfaceStyle.current
        let content = StackRowContent(item: item, showPrice: showPrice)
        HStack(spacing: 14) {
            WareThumb(data: item.photo, side: 64, shape: ItemShape.of(item.analysis))
            VStack(alignment: .leading, spacing: 2) {
                Text([content.title, content.priceOpen ? nil : content.price].compactMap { $0 }.joined(separator: ", "))
                    .font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                MissingNamesLine(fields: missing, part: MissingFlow.categoryPart(item))
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Namen unter ihren Balken: Jeder beginnt an der linken Kante seines Balkens und bleibt in dessen Breite. Steht nur einer da (schmales
/// iPhone, mehrere Teile je Börse), darf er breiter sein und rückt höchstens so weit nach links, dass er ganz zu lesen ist.
struct BarNames: Layout {
    static let gap: CGFloat = 6
    let columns: Int

    struct Column: LayoutValueKey { static let defaultValue = 0 }

    static func width(of total: CGFloat, columns: Int) -> CGFloat {
        let count = CGFloat(max(columns, 1))
        return max((total - gap * (count - 1)) / count, 1)
    }

    static func x(_ column: Int, columns: Int, total: CGFloat) -> CGFloat { CGFloat(column) * (width(of: total, columns: columns) + gap) }

    private func proposal(_ total: CGFloat, _ subviews: Subviews) -> ProposedViewSize {
        ProposedViewSize(width: subviews.count == 1 ? total : Self.width(of: total, columns: columns), height: nil)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let total = proposal.width ?? 0
        let inner = self.proposal(total, subviews)
        return CGSize(width: total, height: subviews.map { $0.sizeThatFits(inner).height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let inner = self.proposal(bounds.width, subviews)
        for view in subviews {
            let x = Self.x(view[Column.self], columns: columns, total: bounds.width)
            let shown = view.sizeThatFits(inner).width
            view.place(at: CGPoint(x: bounds.minX + min(x, max(bounds.width - shown, 0)), y: bounds.minY), proposal: inner)
        }
    }
}

/// „Veröffentlichen“: die angehakten Inserate der Reihe nach, je Seite ein Inserat mit großem Foto und einem Hauptknopf.
/// Wo es das Fenster der Börse gibt (WW-0083, heute nur Test-Fassungen), füllt es das Formular ohne Abtippen aus; sonst
/// übergibt ein Tipp das fertige Inserat an App oder Webseite der Börse. Abgeschickt wird immer dort, vom Nutzer.
/// eBay direkt nur über die vorhandene Verbindung (und nur mit `BoerseSafety.connectingAvailable`).
struct OfferPublishSheet: View {
    let queue: [BoardCell]
    let items: [ClosetItem]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    /// Für Belegbilder mit `-shotPosition 1` gleich beim zweiten Inserat.
    @State private var position = UserDefaults.standard.integer(forKey: "shotPosition")
    @State private var opened: PlatformOpening?
    @State private var photoNotice: QuietNotice?
    @State private var working = false
    @State private var showsFields = false
    /// WW-0083: Fenster der Börse in der App.
    @State private var window: MarketWindowRequest?
    /// WW-0084: vor dem ersten Mal je Börse der ehrliche Hinweis, danach Warnung vor Doppelten und Tagesgrenze.
    @State private var consentFor: Boerse?
    @State private var blocked: BoerseSafety.Decision?
    /// Wohin „Trotzdem öffnen“ nach der Warnung führt: ins Fenster oder in die App der Börse.
    @State private var blockedApp = false

    @State private var reviews = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    private var large: Bool { typeSize.isAccessibilitySize }

    /// Balken und Namen der Börsen, großes Foto mit dem Namen der Börse in der Ecke, ein Hauptknopf. Nach dem Einstellen gleitet die
    /// Seite zur nächsten Börse.
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if queue.indices.contains(position), let item = items.first(where: { $0.id == queue[position].itemID }) {
                    progress(item: item)
                    ZStack {
                        page(item: item, cell: queue[position])
                            .id(queue[position])
                            .transition(reduceMotion ? AnyTransition.opacity : AnyTransition.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
                    }
                    .clipped()
                } else {
                    VStack(spacing: 24) {
                        Text(T("ww277.publish.done")).font(.title2.weight(.semibold)).multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        SurfacePrimaryButton(action: { dismiss() }) { ButtonText(T("ww277.publish.finish")) }
                    }
                    .padding(24)
                    .frame(maxHeight: .infinity)
                }
            }
            .pageGround()
            .toolbar(.hidden, for: .navigationBar)
            .fullScreenCover(item: $window) { request in
                MarketWindowView(boerse: request.boerse, payload: request.payload, photo: request.photo, onFilled: { windowFilled(request) },
                                 onFinish: { sent in finishWindow(request, sent: sent) })
                    .environment(\.inSheet, false)
            }
        }
        .environment(\.inSheet, true)
        .solidSheet()
    }

    /// Ein Balken je Börse, darunter die Namen: erledigte mit Haken, die aktuelle halbfett.
    private func progress(item: ClosetItem) -> some View {
        let stage = Video12Offer.publishStage(queue, position: position)
        let style = SurfaceStyle.current
        let current = queue[position].boerse
        let part = (stage.cells.firstIndex(of: queue[position]) ?? 0) + 1
        let count = stage.cells.count > 1 ? " \(part)/\(stage.cells.count)" : ""
        let named = !count.isEmpty || stage.boersen.count > 3 ? [current] : stage.boersen
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: BarNames.gap) {
                ForEach(stage.boersen, id: \.self) { id in
                    Capsule()
                        .fill((stage.boersen.firstIndex(of: id) ?? 0) <= stage.index ? style.accent.color : style.cardBorder.color)
                        .frame(height: 4)
                }
            }
            // Sehr große Schrift: Der Name steht schon unter dem Foto; hier bleibt nur der Balken.
            if !large {
                BarNames(columns: stage.boersen.count) {
                    ForEach(named, id: \.self) { id in
                        name(id, item: item, current: id == current, count: id == current ? count : "")
                            .layoutValue(key: BarNames.Column.self, value: stage.boersen.firstIndex(of: id) ?? 0)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ww277.publish.stage.a11y", stage.index + 1, stage.boersen.count, Boerse.find(current).name))
        .accessibilityAddTraits(.isHeader)
    }

    /// Name mit Haken, wo die Anzeige wirklich online ist; übersprungen oder nur begonnen ist nicht fertig.
    private func name(_ id: Boerse.ID, item: ClosetItem, current: Bool, count: String) -> some View {
        let style = SurfaceStyle.current
        let word = Text(verbatim: Boerse.find(id).name + count).fontWeight(current ? .semibold : .regular)
            .foregroundColor(current ? style.primaryText.color : style.secondaryText.color)
        let mark = Text(verbatim: " ") + Text(Image(systemName: "checkmark")).font(.caption2.weight(.bold)).foregroundColor(style.accentText.color)
        return (item.listing(on: id)?.status == .listed ? word + mark : word)
            // 320 breit: etwas kleiner, damit „Kleinanzeigen“ unter seinen eigenen Balken passt.
            .font(PhoneSize.isNarrow ? .footnote : .subheadline)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }

    private struct Way {
        let steps: [BoerseStep]
        let status: BoerseListing.Status?
        let direct: Bool
        let doubt: Bool
        let buttons: [Video12Offer.Step]
        let menu: [Video12Offer.Step]
    }

    private func way(_ item: ClosetItem, _ cell: BoardCell) -> Way {
        let status = item.listing(on: cell.boerse)?.status
        let ebay = EbayConnect.state(config: EbayConnect.Config.fromBundle(), token: EbayTokenStore().load(),
                                     exchangeAvailable: EbayProxyExchange().isAvailable, now: .now)
        let direct = Video12Offer.route(cell.boerse, ebay: ebay) == .ebayDirect
        let window = MarketWindow.available && MarketWindow.supports(cell.boerse)
        let doubt = Video12Offer.mayBeOnline(item, on: cell.boerse)
        return Way(steps: Video12Offer.steps(for: item, boerse: cell.boerse, showPrice: showPrice), status: status, direct: direct, doubt: doubt,
                   buttons: Video12Offer.publishSteps(status: status, window: window, direct: direct, viaApp: doubt),
                   menu: Video12Offer.publishMenu(status: status, window: window, direct: direct, viaApp: doubt, last: position + 1 >= queue.count))
    }

    private func page(item: ClosetItem, cell: BoardCell) -> some View {
        let boerse = Boerse.find(cell.boerse)
        let way = self.way(item, cell)
        return FoldPage(range: 100...560, ownHeight: large) {
            PhotoCorner(data: item.showcasePhoto, label: boerse.name, kind: .market, height: large ? LargePhoto.limit : nil,
                        shape: ItemShape.of(item.analysis))
                .accessibilityHidden(true)
                .padding(.horizontal, 12)
        } fold: {
            VStack(alignment: .leading, spacing: 5) {
                titleRow(item: item, steps: way.steps)
                missingPrice(item: item, steps: way.steps, done: way.status == .listed)
                if way.status != .listed, let mismatch = PriceLine.mismatch(way.steps) { otherPrice(mismatch, item: item) }
                state(boerse: boerse, way: way)
                if way.direct {
                    Text(T("ww277.publish.ebay")).fixedSize(horizontal: false, vertical: true)
                    EbayConnectCard(item: item)
                }
                if let photoNotice {
                    QuietNoticeCard(notice: photoNotice, surfaced: true) { _ in self.photoNotice = nil }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 14)
        } rest: {
            // Sehr große Schrift: Fest unten bleibt nur der Hauptknopf, sonst wäre kaum Platz für den Inhalt.
            if large {
                otherActions(item: item, boerse: boerse, way: way).padding(.horizontal, 20).padding(.bottom, 12)
            }
        }
        .overlay(alignment: .top) { floating(item: item, boerse: boerse, way: way) }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            BottomArea {
                if let first = way.buttons.first { action(first, main: true, item: item, boerse: boerse, steps: way.steps) }
                if !large { otherActions(item: item, boerse: boerse, way: way) }
            }
        }
        .navigationDestination(isPresented: $reviews) { AdReviewView(item: item, start: cell.boerse, only: true) }
        .sheet(isPresented: $showsFields) {
            DetailLines(title: T("ww277.publish.fields"),
                        lines: way.steps.map { BoerseAssistant.fieldName($0.field) + ": " + AdFieldList.shownValue($0, boerse: boerse, currency: item.analysis?.price.normalized.currency ?? "EUR") }).solidSheet()
        }
        .task { await onOpen(item, boerse: boerse, steps: way.steps) }
        .sheet(item: $consentFor) { boerse in
            BoerseConsentSheet(boerse: boerse) { agreed in
                consentFor = nil
                guard agreed else { return }
                BoerseSafety.giveConsent(boerse.id, now: .now)
                // Erst wenn das Blatt weg ist, sonst öffnet sich das Fenster nicht.
                Task {
                    try? await Task.sleep(for: .milliseconds(600))
                    openWindow(item, boerse: boerse, steps: way.steps)
                }
            }
        }
        .alert(boerse.name, isPresented: Binding(get: { blocked != nil }, set: { if !$0 { blocked = nil } }), presenting: blocked) { decision in
            if decision == .alreadyListed {
                Button(T("ww.window.again")) {
                    if blockedApp { Task { await handOver(item, boerse: boerse, steps: way.steps) } } else {
                        openWindow(item, boerse: boerse, steps: way.steps, again: true)
                    }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } else {
                Button(T("ww.window.ok"), role: .cancel) {}
            }
        } message: { decision in
            Text(decision.message ?? "")
        }
    }

    /// Nur für Belegbilder: gleich weiter zu dem, was das Bild zeigt.
    @MainActor
    private func onOpen(_ item: ClosetItem, boerse: Boerse, steps: [BoerseStep]) async {
        switch TaskShots.offers {
        case "fields": reviews = true
        case "handed": opened = .app
        case "warning":
            try? await Task.sleep(for: .milliseconds(300))
            blocked = .alreadyListed
        case "window", "offline":
            guard window == nil else { return }
            BoerseSafety.reset()
            BoerseSafety.giveConsent(boerse.id, now: .now)
            // Kurz: Der Auslöser wartet höchstens 8 s; am 22.12. kam das Foto vor dem Ausfüllen (w72a, w72b).
            try? await Task.sleep(for: .milliseconds(300))
            openWindow(item, boerse: boerse, steps: steps)
        default: break
        }
    }

    private func floating(item: ClosetItem, boerse: Boerse, way: Way) -> some View {
        HStack {
            Button { dismiss() } label: { RoundIcon(systemImage: "xmark") }
                .accessibilityLabel(T("common.close"))
                .accessibilityIdentifier("closePublish")
            Spacer()
            Menu {
                ForEach(way.menu, id: \.self) { menuItem($0, item: item, boerse: boerse, steps: way.steps) }
                Divider()
                Button { showsFields = true } label: { Label(T("ww277.publish.fields"), systemImage: "list.bullet") }
                if way.status != .listed {
                    Button { reviews = true } label: { Label(T("ww277.offer.correct"), systemImage: "pencil") }
                }
            } label: { RoundIcon(systemImage: "ellipsis") }
                .accessibilityLabel(T("result.more"))
                .accessibilityIdentifier("publishMenu")
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    @ViewBuilder
    private func menuItem(_ step: Video12Offer.Step, item: ClosetItem, boerse: Boerse, steps: [BoerseStep]) -> some View {
        switch step {
        case .handOver:
            Button { startHandOver(item, boerse: boerse, steps: steps) } label: { Label(T("ww277.publish.handOver", boerse.name), systemImage: "iphone") }
                .disabled(working || steps.isEmpty)
        case .undo:
            Button { opened = nil; markNotOnline(item, on: boerse.id, context: context) } label: {
                Label(T("online.undo"), systemImage: "arrow.uturn.backward")
            }
        case .next:
            Button { advance() } label: { Label(T("ww277.publish.next"), systemImage: "arrow.right") }
        case .window, .continueWindow, .online, .notYet:
            EmptyView()
        }
    }

    /// Titel und Preis dieses Inserats, wie sie bei der Börse stehen werden.
    private func titleRow(item: ClosetItem, steps: [BoerseStep]) -> some View {
        let title = steps.first { $0.field == .title }?.value ?? Selling.safeTitle(of: item)
        let price = steps.first(where: { $0.field == .price }).flatMap { Selling.parsePrice($0.value) }
            .map { Money.exact($0, currency: item.analysis?.price.normalized.currency ?? "EUR") }
        return Text(verbatim: [title, price].compactMap { $0 }.joined(separator: ", "))
            .font(.title2.weight(.semibold))
            .foregroundStyle(SurfaceStyle.current.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Fehlt der Preis ohne Absicht, steht das vor dem Öffnen da, mit dem Weg zum Eintragen.
    @ViewBuilder
    private func missingPrice(item: ClosetItem, steps: [BoerseStep], done: Bool) -> some View {
        if !done, !steps.contains(where: { $0.field == .price }), !Video12Offer.leavesPriceOut(item) {
            HStack(spacing: 12) {
                Text(T("show.offer.missing.one", BoerseAssistant.fieldName(.price)))
                    .font(.subheadline.weight(.medium)).foregroundStyle(SurfaceStyle.current.accentText.color)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                QuietPill(label: T("price.step.title")) { reviews = true }
                    .accessibilityIdentifier("publishPriceMissing")
            }
            .frame(minHeight: 44)
        }
    }

    /// Der Nutzer hat die Preiszeile selbst umgeschrieben, und sie nennt einen anderen Betrag als das Preisfeld: vor dem Formular sagen.
    private func otherPrice(_ mismatch: PriceLine.Mismatch, item: ClosetItem) -> some View {
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(T("show.price.conflict", Money.exact(mismatch.inText, currency: currency), Money.exact(mismatch.inField, currency: currency)))
                .font(.subheadline.weight(.medium)).foregroundStyle(SurfaceStyle.current.accentText.color)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("publishPriceConflict")
            if !large { Spacer(minLength: 0) }
            QuietPill(label: T("result.ownPrice.change")) { reviews = true }
        }
        .frame(minHeight: 44)
    }

    /// Ein Satz zum jetzigen Stand. Weiß Etikami nicht, ob die Anzeige dort steht, fragt es, statt etwas zu behaupten.
    @ViewBuilder
    private func state(boerse: Boerse, way: Way) -> some View {
        let style = SurfaceStyle.current
        if Video12Offer.saysFailure(opened, status: way.status, doubt: way.doubt) {
            // P5: Dass sich die Börse nicht öffnen ließ, geht dem alten Stand vor.
            line(openedText(.failed, boerse: boerse), small: true)
        } else if way.status == .listed {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "checkmark").font(.subheadline.weight(.bold)).foregroundStyle(style.accentText.color).accessibilityHidden(true)
                line(T("show.publish.online"))
            }
        } else if way.status == .handedOver, way.doubt {
            VStack(alignment: .leading, spacing: 8) {
                if let opened { line(openedText(opened, boerse: boerse), small: true) }
                Text(T(Video12Offer.handedKey(mayBeOnline: true))).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("publishState")
            }
        } else if way.status == .handedOver {
            line(T(Video12Offer.handedKey(mayBeOnline: false)))
        } else if !Video12Offer.isOpen(way.status) {
            line(T(Video12Offer.stateKey(way.status)))
        } else if let opened {
            line(openedText(opened, boerse: boerse), small: true)
        } else if MarketWindow.available, MarketWindow.supports(boerse.id) {
            line(T("show.publish.note"))
        } else {
            line(T(Video12Offer.handOverNoteKey(way.steps), boerse.name), small: true)
        }
    }

    private func line(_ text: String, small: Bool = false) -> some View {
        Text(text).font(small ? .subheadline : .body).foregroundStyle(SurfaceStyle.current.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("publishState")
    }

    /// Der zweite Weg unter dem Hauptknopf (Reihenfolge aus `Video12Offer.publishSteps`, höchstens zwei Knöpfe).
    private func otherActions(item: ClosetItem, boerse: Boerse, way: Way) -> some View {
        ForEach(way.buttons.dropFirst(), id: \.self) { action($0, main: false, item: item, boerse: boerse, steps: way.steps) }
    }

    @ViewBuilder
    private func action(_ step: Video12Offer.Step, main: Bool, item: ClosetItem, boerse: Boerse, steps: [BoerseStep]) -> some View {
        switch step {
        case .window:
            // Sehr große Schrift: Der Name der Börse steht schon unter dem Foto.
            Button { openWindow(item, boerse: boerse, steps: steps) } label: {
                ButtonText(T("show.publish.open", boerse.name), short: T("show.publish.open.short"))
            }
            .buttonStyle(MainOrQuietButtonStyle(main: main))
            .disabled(steps.isEmpty)
            .accessibilityIdentifier("marketWindow." + boerse.id.rawValue)
        case .continueWindow:
            // Ob gewarnt wird, entscheidet `openWindow`: nicht nach „Noch nicht“ im Fenster, aber nach der Übergabe an die App (G1).
            Button { openWindow(item, boerse: boerse, steps: steps) } label: { ButtonText(T("show.publish.continue.short")) }
                .buttonStyle(MainOrQuietButtonStyle(main: main))
                .disabled(steps.isEmpty)
                .accessibilityLabel(T("show.publish.continue", boerse.name))
                .accessibilityIdentifier("marketWindowAgain." + boerse.id.rawValue)
        case .notYet:
            Button { notYet(item, boerse: boerse, steps: steps) } label: {
                ButtonText(T("show.publish.notyet"), short: T("show.publish.continue.short"))
            }
            .buttonStyle(MainOrQuietButtonStyle(main: main))
            .disabled(working || steps.isEmpty)
            .accessibilityIdentifier("publishNotYet." + boerse.id.rawValue)
        case .online:
            Button { opened = nil; markListed(item, on: boerse.id, context: context) } label: {
                ButtonText(T(main ? "online.yes" : "show.menu.online"), short: T("show.publish.online.short"))
            }
            .buttonStyle(MainOrQuietButtonStyle(main: main))
            .accessibilityLabel(T("ww277.offer.online", boerse.name))
            .accessibilityIdentifier("publishOnline." + boerse.id.rawValue)
        case .handOver:
            handOverButton(item: item, boerse: boerse, steps: steps, main: main)
        case .next:
            nextButton(main: main)
        case .undo:
            EmptyView()
        }
    }

    private func handOverButton(item: ClosetItem, boerse: Boerse, steps: [BoerseStep], main: Bool) -> some View {
        Button { startHandOver(item, boerse: boerse, steps: steps) } label: {
            ButtonText(T("ww277.publish.handOver", boerse.name), short: T("show.publish.app.short"))
        }
        .buttonStyle(MainOrQuietButtonStyle(main: main))
        .disabled(working || steps.isEmpty)
        .accessibilityIdentifier("handOver." + boerse.id.rawValue)
    }

    /// Auch die App der Börse öffnet ein leeres Formular: Steht das Teil dort vielleicht schon, kommt erst die Warnung.
    private func startHandOver(_ item: ClosetItem, boerse: Boerse, steps: [BoerseStep]) {
        if Video12Offer.mayBeOnline(item, on: boerse.id) {
            blockedApp = true
            blocked = .alreadyListed
        } else {
            Task { await handOver(item, boerse: boerse, steps: steps) }
        }
    }

    /// „Noch nicht“: Der Nutzer hat die Frage gerade verneint, also öffnet das Formular ohne Warnung.
    @MainActor
    private func notYet(_ item: ClosetItem, boerse: Boerse, steps: [BoerseStep]) {
        Haptics.tick()
        opened = nil
        Video12Offer.notYet(item, on: boerse.id)
        try? context.save()
        if MarketWindow.available, MarketWindow.supports(boerse.id) {
            openWindow(item, boerse: boerse, steps: steps)
        } else {
            startHandOver(item, boerse: boerse, steps: steps)
        }
    }

    private func nextButton(main: Bool) -> some View {
        Button { advance() } label: {
            ButtonText(position + 1 < queue.count ? T("ww277.publish.next") : T("ww277.publish.finish"))
        }
        .buttonStyle(MainOrQuietButtonStyle(main: main))
        .accessibilityIdentifier("publishNext")
    }

    /// Weiter zum nächsten Inserat (gleitet seitlich; mit „Bewegung reduzieren“ nur überblendet), am Ende schließen.
    private func advance() {
        opened = nil
        photoNotice = nil
        showsFields = false
        guard position + 1 < queue.count else { dismiss(); return }
        withAnimation(.easeInOut(duration: reduceMotion ? 0.2 : 0.35)) { position += 1 }
    }

    private func openedText(_ opening: PlatformOpening, boerse: Boerse) -> String {
        switch opening {
        case .app: return T("show.publish.app.guide", boerse.name)
        case .web: return T("ww277.publish.opened.web", boerse.name)
        case .failed: return T("ww277.publish.opened.failed", boerse.name)
        }
    }

    /// Fenster der Börse öffnen, wenn die Regeln es erlauben (Zustimmung, keine Doppelten, Tagesgrenze, Schalter im Profil).
    @MainActor
    private func openWindow(_ item: ClosetItem, boerse: Boerse, steps: [BoerseStep], again: Bool = false) {
        let doubt = Video12Offer.mayBeOnline(item, on: boerse.id)
        switch BoerseSafety.check(boerse.id, itemID: item.id, listed: doubt, now: .now, again: again || !doubt) {
        case .allowed:
            window = MarketWindowRequest(
                boerse: boerse, itemID: item.id, steps: steps, doubt: doubt, photo: item.showcasePhoto,
                payload: Video12Offer.windowPayload(for: item, boerse: boerse.id, showPrice: showPrice, photos: item.boersePhotos(fresh: [])))
        case .needsConsent:
            consentFor = boerse
        case let decision:
            blockedApp = false
            blocked = decision
        }
    }

    /// Ab jetzt kann abgeschickt werden: sofort festhalten, falls die App beendet wird, bevor der Nutzer antwortet.
    @MainActor
    private func windowFilled(_ request: MarketWindowRequest) {
        guard let item = items.first(where: { $0.id == request.itemID }) else { return }
        Video12Offer.windowFilled(item, boerse: request.boerse.id, steps: request.steps, now: .now)
        try? context.save()
    }

    /// Fenster geschlossen: Der Nutzer hat gesagt, ob das Teil dort online ist.
    @MainActor
    private func finishWindow(_ request: MarketWindowRequest, sent: Bool) {
        guard let item = items.first(where: { $0.id == request.itemID }) else { return }
        Video12Offer.finishWindow(item, boerse: request.boerse.id, sent: sent, steps: request.steps, now: .now, doubt: request.doubt)
        guard sent else { try? context.save(); return }
        markOnline(item, context: context)
        // Eingestellt: weiter zur nächsten Börse, sobald das Fenster zu ist.
        guard position + 1 < queue.count else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            advance()
        }
    }

    /// Ein Tipp: Fotos in Fotos ablegen, Titel und Beschreibung kopieren, App oder Webseite der Börse öffnen. Stand
    /// „begonnen“ nur, wenn sie wirklich aufging. Abschicken tut der Nutzer bei der Börse.
    @MainActor
    private func handOver(_ item: ClosetItem, boerse: Boerse, steps: [BoerseStep]) async {
        working = true
        defer { working = false }
        Haptics.tick()
        BoerseClipboard.copy(Video12Offer.clipboardText(steps), owner: boerse.clipboardOwner(itemID: item.id))
        let outcome = await BoersePhotoHook.prepare(item: item)
        photoNotice = outcome.notice()
        let result = await PlatformOpening.openOnDevice(boerse: boerse)
        opened = result
        if result != .failed {
            // Wie „Inserat weitergeben“ (`markReady`/`handOver` im Teil): ab jetzt „Begonnen“, der Filter dazu zählt es.
            Video12Offer.handedToApp(item, boerse: boerse.id, steps: steps, now: .now)
            try? context.save()
        } else {
            Announce.say(openedText(result, boerse: boerse))
        }
    }
}

/// WW-0083: was das Fenster der Börse braucht.
struct MarketWindowRequest: Identifiable {
    let id = UUID()
    let boerse: Boerse
    let itemID: UUID
    let steps: [BoerseStep]
    /// Schon vor dem Öffnen war offen, ob dort eine Anzeige steht (`Video12Offer.mayBeOnline`).
    let doubt: Bool
    /// Foto des Teils für die Seite ohne Netz.
    let photo: Data?
    let payload: MarketWindow.Payload
}

/// Hauptknopf oder ruhiger zweiter Knopf (je Seite ist immer genau einer der Hauptknopf).
struct MainOrQuietButtonStyle: ButtonStyle {
    let main: Bool

    @ViewBuilder
    func makeBody(configuration: Configuration) -> some View {
        if main {
            SurfacePrimaryButtonStyle().makeBody(configuration: configuration)
        } else {
            QuietTextButtonStyle().makeBody(configuration: configuration)
        }
    }
}
