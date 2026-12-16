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
                .buttonStyle(.primary)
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
                    Text(T("ww277.offer.list.lead"))
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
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
                    .buttonStyle(.primary)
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
        }
    }

    private func itemFor(_ cell: BoardCell) -> ClosetItem? { items.first { $0.id == cell.itemID } }

    /// Fehlt diesem Inserat noch eine Angabe der Börse?
    private func needsWork(_ cell: BoardCell) -> Bool {
        guard let item = itemFor(cell) else { return false }
        let steps = Video12Offer.steps(for: item, boerse: cell.boerse, showPrice: showPrice)
        return !BoerseDrafts.missing(steps, boerse: Boerse.find(cell.boerse)).isEmpty
    }

    /// Kopf der Prüfliste: „2 Teile × 2 Börsen“, groß die Zahl der Inserate, daneben je Inserat ein Kästchen
    /// (gefüllt = fertig, leer = es fehlt noch etwas).
    private func header(cells: [BoardCell], ready: Set<BoardCell>) -> some View {
        let scope = Video12Offer.scope(cells)
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("ww277.offer.check.scope", scope.items, scope.boersen))
                .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .lastTextBaseline, spacing: 12) {
                    countTitle(cells.count)
                    boxes(cells: cells, ready: ready, style: style)
                }
                VStack(alignment: .leading, spacing: 6) {
                    countTitle(cells.count)
                    boxes(cells: cells, ready: ready, style: style)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ww277.offer.check.a11y", cells.count, ready.count))
        .accessibilityAddTraits(.isHeader)
    }

    private func countTitle(_ count: Int) -> some View {
        // Wort und Zahl getrennt (keine Mehrzahl-Formen nötig): „Inserate 4“, die Zahl wie vom Auszeichner.
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("ww277.offer.check.count"))
                .font(WWFont.head(28, relativeTo: .title))
                .fixedSize(horizontal: false, vertical: true)
            Text(verbatim: String(count))
                .font(WWFont.figure(28, relativeTo: .title))
        }
    }

    private func boxes(cells: [BoardCell], ready: Set<BoardCell>, style: SurfaceStyle) -> some View {
        HStack(spacing: 4) {
            ForEach(cells.prefix(12), id: \.self) { cell in
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(ready.contains(cell) ? theme.accent : Color.clear)
                    .overlay(RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .strokeBorder(style.lineColor.color, lineWidth: max(style.lineWidth, 1)))
                    .frame(width: 18, height: 18)
            }
        }
        .padding(.bottom, 4)
    }

    private func groupTitle(_ text: String) -> some View {
        Text(text)
            .font(theme.font(.footnote, weight: .semibold)).foregroundStyle(Color.quietText)
            .textCase(.uppercase)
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
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Image(systemName: on ? "checkmark.square.fill" : "square")
                            .foregroundStyle(on ? theme.accent : Color.quietText)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: boerse.name + " · " + Selling.safeTitle(of: item))
                                .font(theme.font(.body, weight: .semibold))
                                .foregroundStyle(Color.primary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T(Video12Offer.stateKey(state)))
                                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(!open)
                .accessibilityValue(on ? T("ww277.offer.on") : T("ww277.offer.off"))
                .accessibilityIdentifier("offerRow." + cell.boerse.rawValue)
                if !steps.isEmpty {
                    Text(T("ww277.offer.fields", steps.map { BoerseAssistant.fieldName($0.field) }.joined(separator: ", ")))
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !missing.isEmpty {
                    Text(T("ww277.offer.missing", missing.map { BoerseAssistant.fieldName($0) }.joined(separator: ", ")))
                        .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                        .fixedSize(horizontal: false, vertical: true)
                }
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

/// Alle Inserate je Börse über alle Teile (aus der Übersicht).
struct OfferListSheet: View {
    let items: [ClosetItem]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.theme) private var theme

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if Video12Offer.cells(items: items).isEmpty {
                        Text(T("ww277.offer.empty"))
                            .font(theme.font(.body)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    OfferListSection(items: items)
                }
                .padding(16)
            }
            .screenBackground()
            .navigationTitle(T("ww277.offer.list.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
    }
}

/// „Veröffentlichen“: die angehakten Inserate der Reihe nach. eBay direkt nur über die vorhandene Verbindung (und nur mit
/// `BoerseSafety.connectingAvailable`); sonst übergibt ein Tipp das fertige Inserat an App oder Webseite der Börse
/// (Fotos in Fotos, Titel und Beschreibung kopiert), abgeschickt wird dort.
struct OfferPublishSheet: View {
    let queue: [BoardCell]
    let items: [ClosetItem]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @State private var position = 0
    @State private var opened: PlatformOpening?
    @State private var photoNotice: QuietNotice?
    @State private var working = false
    /// WW-0083: Fenster der Börse in der App (nur TestFlight, willhaben und Kleinanzeigen).
    @State private var window: MarketWindowRequest?

    var body: some View {
        NavigationStack {
            Group {
                if queue.indices.contains(position), let item = items.first(where: { $0.id == queue[position].itemID }) {
                    page(item: item, cell: queue[position])
                        .id(queue[position])
                } else {
                    List {
                        Text(T("ww277.publish.done")).fixedSize(horizontal: false, vertical: true)
                        Button(T("ww277.publish.finish")) { dismiss() }
                    }
                }
            }
            .navigationTitle(T("ww277.publish.title"))
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(item: $window) { request in
                MarketWindowView(boerse: request.boerse, payload: request.payload)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                        .accessibilityIdentifier("closePublish")
                }
            }
        }
    }

    @ViewBuilder
    private func page(item: ClosetItem, cell: BoardCell) -> some View {
        let boerse = Boerse.find(cell.boerse)
        let steps = Video12Offer.steps(for: item, boerse: cell.boerse, showPrice: showPrice)
        let ebay = EbayConnect.state(config: EbayConnect.Config.fromBundle(), token: EbayTokenStore().load(),
                                     exchangeAvailable: EbayProxyExchange().isAvailable, now: .now)
        let route = Video12Offer.route(cell.boerse, ebay: ebay)
        List {
            Section {
                stageHeader(boerse: boerse)
            }
            Section {
                ForEach(steps) { step in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(BoerseAssistant.fieldName(step.field)).font(.footnote).foregroundStyle(Color.quietText)
                        Text(step.value).lineLimit(6).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Section {
                if route == .ebayDirect {
                    Text(T("ww277.publish.ebay")).fixedSize(horizontal: false, vertical: true)
                    EbayConnectCard(item: item)
                } else {
                    Text(T("ww277.publish.handOver.note", boerse.name)).fixedSize(horizontal: false, vertical: true)
                    Button {
                        Task { await handOver(item, boerse: boerse, steps: steps) }
                    } label: {
                        Text(T("ww277.publish.handOver", boerse.name)).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    .disabled(working || steps.isEmpty)
                    .accessibilityIdentifier("handOver." + boerse.id.rawValue)
                    if let opened {
                        Text(openedText(opened, boerse: boerse)).fixedSize(horizontal: false, vertical: true)
                    }
                    if let photoNotice {
                        QuietNoticeCard(notice: photoNotice, surfaced: true) { _ in self.photoNotice = nil }
                    }
                    // WW-0083 (Inhaber 14.12.2026): selbst anmelden im Fenster, Wiederwert füllt das Formular aus.
                    if MarketWindow.available, MarketWindow.supports(boerse.id) {
                        Button {
                            window = MarketWindowRequest(
                                boerse: boerse,
                                payload: MarketWindow.payload(steps: steps, photos: item.boersePhotos(fresh: []), boerse: boerse.id))
                        } label: {
                            Text(T("ww.window.open", boerse.name)).frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .disabled(steps.isEmpty)
                        .accessibilityIdentifier("marketWindow." + boerse.id.rawValue)
                        Text(T("ww.window.note", boerse.name))
                            .font(.footnote)
                            .foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Section {
                Button(position + 1 < queue.count ? T("ww277.publish.next") : T("ww277.publish.finish")) {
                    opened = nil
                    photoNotice = nil
                    if position + 1 < queue.count { position += 1 } else { dismiss() }
                }
                .accessibilityIdentifier("publishNext")
            }
        }
    }

    /// Kopf der geführten Reihe: „Börse 1 von 2“, Streifen je Börse, groß der Name der Börse, darunter ihre Inserate
    /// mit Häkchen (übergeben), Pfeil (jetzt dran) oder leer (kommt noch). Die Zeilen sind nur Anzeige.
    @ViewBuilder
    private func stageHeader(boerse: Boerse) -> some View {
        let stage = Video12Offer.publishStage(queue, position: position)
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 8) {
            Text(T("ww277.publish.stage", stage.index + 1, stage.boersen.count))
                .font(.footnote.weight(.semibold)).foregroundStyle(Color.quietText)
            HStack(spacing: 6) {
                ForEach(Array(stage.boersen.enumerated()), id: \.offset) { index, _ in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(index <= stage.index ? style.accentText.color : Color.clear)
                        .overlay(RoundedRectangle(cornerRadius: 2, style: .continuous)
                            .strokeBorder(style.lineColor.color, lineWidth: max(style.lineWidth, 1)))
                        .frame(height: 8)
                }
            }
            Text(verbatim: boerse.name)
                .font(WWFont.head(30, relativeTo: .title))
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ww277.publish.stage.a11y", stage.index + 1, stage.boersen.count, boerse.name))
        .accessibilityAddTraits(.isHeader)
        ForEach(stage.cells, id: \.self) { cell in
            let state = rowState(cell)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: state == .done ? "checkmark.square.fill" : (state == .now ? "arrow.right.square" : "square"))
                    .foregroundStyle(state == .later ? Color.quietText : style.accentText.color)
                    .accessibilityHidden(true)
                Text(verbatim: items.first { $0.id == cell.itemID }.map { Selling.safeTitle(of: $0) } ?? "")
                    .fontWeight(state == .now ? .semibold : .regular)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .combine)
            .accessibilityValue(T(state.key))
        }
    }

    private enum RowState {
        case done, now, later
        var key: String {
            switch self {
            case .done: return "ww277.publish.row.done"
            case .now: return "ww277.publish.row.now"
            case .later: return "ww277.publish.row.later"
            }
        }
    }

    /// Übergeben oder online = Häkchen; die aktuelle Seite = jetzt dran; sonst kommt noch.
    private func rowState(_ cell: BoardCell) -> RowState {
        if queue.indices.contains(position), queue[position] == cell { return .now }
        let status = items.first { $0.id == cell.itemID }?.listing(on: cell.boerse)?.status
        return Video12Offer.isOpen(status) ? .later : .done
    }

    private func openedText(_ opening: PlatformOpening, boerse: Boerse) -> String {
        switch opening {
        case .app: return T("ww277.publish.opened.app", boerse.name)
        case .web: return T("ww277.publish.opened.web", boerse.name)
        case .failed: return T("ww277.publish.opened.failed", boerse.name)
        }
    }

    /// Ein Tipp: Fotos in Fotos ablegen, Titel und Beschreibung kopieren, App oder Webseite der Börse öffnen. Stand
    /// „an <Börse> übergeben“ nur, wenn sie wirklich aufging. Abschicken tut der Nutzer bei der Börse.
    @MainActor
    private func handOver(_ item: ClosetItem, boerse: Boerse, steps: [BoerseStep]) async {
        working = true
        defer { working = false }
        Haptics.tick()
        BoerseClipboard.copy(Video12Offer.clipboardText(steps), owner: boerse.clipboardOwner(itemID: item.id))
        var snapshot = BoerseChanges.snapshot(steps)
        snapshot[BoerseChanges.photosKey] = item.photoFingerprint
        let outcome = await BoersePhotoHook.prepare(item: item)
        photoNotice = outcome.notice()
        let result = await PlatformOpening.openOnDevice(boerse: boerse)
        opened = result
        if result != .failed {
            item.recordHandedOver(boerse.id, now: .now, values: snapshot)
            // Wie „Inserat weitergeben“ (`markReady`/`handOver` im Teil): ab jetzt „Inserat fertig“, die Kachel „Übergeben“ zählt es.
            if item.listingReadyAt == nil { item.listingReadyAt = .now }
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
    let payload: MarketWindow.Payload
}
