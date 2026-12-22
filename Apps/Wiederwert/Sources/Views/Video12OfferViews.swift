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
    @State private var position = 0
    @State private var opened: PlatformOpening?
    @State private var photoNotice: QuietNotice?
    @State private var working = false
    @State private var showsFields = false
    /// WW-0083: Fenster der Börse in der App.
    @State private var window: MarketWindowRequest?
    /// WW-0084: vor dem ersten Mal je Börse der ehrliche Hinweis, danach Warnung vor Doppelten und Tagesgrenze.
    @State private var consentFor: Boerse?
    @State private var blocked: BoerseSafety.Decision?

    var body: some View {
        NavigationStack {
            Group {
                if queue.indices.contains(position), let item = items.first(where: { $0.id == queue[position].itemID }) {
                    page(item: item, cell: queue[position])
                        .id(queue[position])
                } else {
                    VStack(spacing: 24) {
                        Text(T("ww277.publish.done")).fixedSize(horizontal: false, vertical: true)
                        SurfacePrimaryButton(action: { dismiss() }) { Text(T("ww277.publish.finish")) }
                    }
                    .padding(16)
                }
            }
            .screenBackground()
            .navigationTitle(T("ww277.publish.title"))
            .navigationBarTitleDisplayMode(.inline)
            .fullScreenCover(item: $window) { request in
                MarketWindowView(boerse: request.boerse, payload: request.payload) { sent in
                    finishWindow(request, sent: sent)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                        .accessibilityIdentifier("closePublish")
                }
            }
        }
    }

    private func page(item: ClosetItem, cell: BoardCell) -> some View {
        let boerse = Boerse.find(cell.boerse)
        let steps = Video12Offer.steps(for: item, boerse: cell.boerse, showPrice: showPrice)
        let status = item.listing(on: cell.boerse)?.status
        return ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                stageHeader(boerse: boerse)
                PublishPhoto(data: item.handoverPhoto ?? item.photo)
                titleRow(item: item, steps: steps)
                actions(item: item, boerse: boerse, steps: steps, open: Video12Offer.isOpen(status))
                if !Video12Offer.isOpen(status) {
                    Label(T(Video12Offer.stateKey(status)), systemImage: "checkmark.circle.fill")
                        .foregroundStyle(SurfaceStyle.current.accentText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("publishState")
                }
                nextButton(done: !Video12Offer.isOpen(status))
                DisclosureGroup(T("ww277.publish.fields"), isExpanded: $showsFields) {
                    fields(steps).padding(.top, 12)
                }
            }
            .padding(16)
        }
        .task {
            guard TaskShots.offers == "window", window == nil else { return }
            BoerseSafety.reset()
            BoerseSafety.giveConsent(boerse.id, now: .now)
            // Kurz: Der Auslöser wartet höchstens 8 s; am 22.12. kam das Foto vor dem Ausfüllen (w72a, w72b).
            try? await Task.sleep(for: .milliseconds(300))
            openWindow(item, boerse: boerse, steps: steps)
        }
        .sheet(item: $consentFor) { boerse in
            BoerseConsentSheet(boerse: boerse) { agreed in
                consentFor = nil
                guard agreed else { return }
                BoerseSafety.giveConsent(boerse.id, now: .now)
                // Erst wenn das Blatt weg ist, sonst öffnet sich das Fenster nicht.
                Task {
                    try? await Task.sleep(for: .milliseconds(600))
                    openWindow(item, boerse: boerse, steps: steps)
                }
            }
        }
        .alert(boerse.name, isPresented: Binding(get: { blocked != nil }, set: { if !$0 { blocked = nil } }), presenting: blocked) { decision in
            if decision == .alreadyListed {
                Button(T("ww.window.again")) { openWindow(item, boerse: boerse, steps: steps, again: true) }
                Button(T("common.cancel"), role: .cancel) {}
            } else {
                Button(T("ww.window.ok"), role: .cancel) {}
            }
        } message: { decision in
            Text(decision.message ?? "")
        }
    }

    /// Titel und Preis dieses Inserats, wie sie bei der Börse stehen werden.
    private func titleRow(item: ClosetItem, steps: [BoerseStep]) -> some View {
        let title = steps.first { $0.field == .title }?.value ?? Selling.safeTitle(of: item)
        return VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: title)
                .font(.title3.weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
            if let price = steps.first(where: { $0.field == .price }).flatMap({ Selling.parsePrice($0.value) }) {
                Text(verbatim: Money.format(price, currency: item.analysis?.price.normalized.currency ?? "EUR"))
                    .font(WWFont.figure(28, relativeTo: .title))
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Ein Hauptknopf: im Fenster einstellen, wo es das gibt; sonst an App oder Webseite übergeben.
    @ViewBuilder
    private func actions(item: ClosetItem, boerse: Boerse, steps: [BoerseStep], open: Bool) -> some View {
        let ebay = EbayConnect.state(config: EbayConnect.Config.fromBundle(), token: EbayTokenStore().load(),
                                     exchangeAvailable: EbayProxyExchange().isAvailable, now: .now)
        let route = Video12Offer.route(boerse.id, ebay: ebay)
        VStack(alignment: .leading, spacing: 12) {
            if route == .ebayDirect {
                Text(T("ww277.publish.ebay")).fixedSize(horizontal: false, vertical: true)
                EbayConnectCard(item: item)
            } else {
                if MarketWindow.available, MarketWindow.supports(boerse.id) {
                    let label = Text(T("ww.window.open", boerse.name)).frame(maxWidth: .infinity)
                    Button { openWindow(item, boerse: boerse, steps: steps) } label: { label }
                        .buttonStyle(PublishButtonStyle(main: open))
                        .disabled(steps.isEmpty)
                        .accessibilityIdentifier("marketWindow." + boerse.id.rawValue)
                    Text(T("ww.window.note", boerse.name))
                        .font(.footnote).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                    handOverButton(item: item, boerse: boerse, steps: steps, main: false)
                } else {
                    handOverButton(item: item, boerse: boerse, steps: steps, main: open)
                    Text(T(Video12Offer.handOverNoteKey(steps), boerse.name))
                        .font(.footnote).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let opened {
                    Text(openedText(opened, boerse: boerse)).fixedSize(horizontal: false, vertical: true)
                    if opened != .failed, MarketWindow.available {
                        Text(T(Video12Offer.handOverNoteKey(steps), boerse.name))
                            .font(.footnote).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if let photoNotice {
                    QuietNoticeCard(notice: photoNotice, surfaced: true) { _ in self.photoNotice = nil }
                }
            }
        }
    }

    private func handOverButton(item: ClosetItem, boerse: Boerse, steps: [BoerseStep], main: Bool) -> some View {
        Button {
            Task { await handOver(item, boerse: boerse, steps: steps) }
        } label: {
            Text(T("ww277.publish.handOver", boerse.name)).frame(maxWidth: .infinity)
        }
        .buttonStyle(PublishButtonStyle(main: main))
        .disabled(working || steps.isEmpty)
        .accessibilityIdentifier("handOver." + boerse.id.rawValue)
    }

    private func nextButton(done: Bool) -> some View {
        Button {
            opened = nil
            photoNotice = nil
            showsFields = false
            if position + 1 < queue.count { position += 1 } else { dismiss() }
        } label: {
            Text(position + 1 < queue.count ? T("ww277.publish.next") : T("ww277.publish.finish")).frame(maxWidth: .infinity)
        }
        .buttonStyle(PublishButtonStyle(main: done))
        .accessibilityIdentifier("publishNext")
    }

    private func fields(_ steps: [BoerseStep]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(steps) { step in
                VStack(alignment: .leading, spacing: 2) {
                    Text(BoerseAssistant.fieldName(step.field)).font(.footnote).foregroundStyle(Color.quietText)
                    Text(step.value).fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Börse 1 von 2“, feiner Streifen je Inserat der Reihe, groß der Name der Börse.
    private func stageHeader(boerse: Boerse) -> some View {
        let stage = Video12Offer.publishStage(queue, position: position)
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 8) {
            if queue.count > 1 {
                HStack(spacing: 4) {
                    ForEach(queue.indices, id: \.self) { index in
                        Capsule()
                            .fill(index <= position ? style.accentText.color : style.lineColor.color)
                            .frame(height: 4)
                    }
                }
                Text(T("ww277.publish.stage", stage.index + 1, stage.boersen.count))
                    .font(.footnote).foregroundStyle(Color.quietText)
            }
            Text(verbatim: boerse.name)
                .font(WWFont.head(30, relativeTo: .title))
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ww277.publish.stage.a11y", stage.index + 1, stage.boersen.count, boerse.name))
        .accessibilityAddTraits(.isHeader)
    }

    private func openedText(_ opening: PlatformOpening, boerse: Boerse) -> String {
        switch opening {
        case .app: return T("ww277.publish.opened.app", boerse.name)
        case .web: return T("ww277.publish.opened.web", boerse.name)
        case .failed: return T("ww277.publish.opened.failed", boerse.name)
        }
    }

    /// Fenster der Börse öffnen, wenn die Regeln es erlauben (Zustimmung, keine Doppelten, Tagesgrenze, Schalter im Profil).
    @MainActor
    private func openWindow(_ item: ClosetItem, boerse: Boerse, steps: [BoerseStep], again: Bool = false) {
        switch BoerseSafety.check(boerse.id, itemID: item.id, listed: item.isListed(on: boerse.id), now: .now, again: again) {
        case .allowed:
            window = MarketWindowRequest(
                boerse: boerse, itemID: item.id, steps: steps,
                payload: Video12Offer.windowPayload(for: item, boerse: boerse.id, showPrice: showPrice, photos: item.boersePhotos(fresh: [])))
        case .needsConsent:
            consentFor = boerse
        case let decision:
            blocked = decision
        }
    }

    /// Fenster geschlossen: Der Nutzer hat gesagt, ob er abgeschickt hat.
    @MainActor
    private func finishWindow(_ request: MarketWindowRequest, sent: Bool) {
        guard let item = items.first(where: { $0.id == request.itemID }) else { return }
        Video12Offer.finishWindow(item, boerse: request.boerse.id, sent: sent, steps: request.steps, now: .now)
        if sent { markOnline(item, context: context) } else { try? context.save() }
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
    let itemID: UUID
    let steps: [BoerseStep]
    let payload: MarketWindow.Payload
}

/// Hauptknopf oder ruhiger zweiter Knopf (je Seite ist immer genau einer der Hauptknopf).
private struct PublishButtonStyle: ButtonStyle {
    let main: Bool

    @ViewBuilder
    func makeBody(configuration: Configuration) -> some View {
        if main {
            SurfacePrimaryButtonStyle().makeBody(configuration: configuration)
        } else {
            configuration.label
                .foregroundStyle(SurfaceStyle.current.accentText.color)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .opacity(configuration.isPressed ? 0.6 : 1)
        }
    }
}

/// Das Foto der Ware, groß über die ganze Breite.
private struct PublishPhoto: View {
    let data: Data?
    @State private var loaded: UIImage?

    var body: some View {
        if let data {
            Color(.secondarySystemBackground)
                .frame(height: 280)
                .overlay {
                    if let image = ThumbCache.cached(for: data, points: 400) ?? loaded {
                        Image(uiImage: image).resizable().scaledToFill()
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityHidden(true)
                .task(id: ThumbCache.key(data, pixels: 400)) { loaded = await ThumbCache.load(for: data, points: 400) }
        }
    }
}
