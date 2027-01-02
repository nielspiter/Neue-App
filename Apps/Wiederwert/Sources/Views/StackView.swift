import SwiftUI
import SwiftData
import PhotoCore

/// Haupteinstieg: der Stapel als Arbeitsliste. Teile nacheinander fotografieren, je Teil genau eine nächste Aufgabe,
/// Inserate als Liste mit Stand (Pilot, docs/KOMPROMISS.md; Astra 4, E9).
struct StackView: View {
    @Environment(\.dynamicTypeSize) private var stackTypeSize
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    /// WW-0054: Ladenhüter-Hinweis der neuen Oberfläche nur bei eingeschalteter Erinnerung (Profil).
    @AppStorage(Selling.staleReminderKey) private var staleReminder = false
    @Environment(\.theme) private var theme
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    /// WW-0192: Abfrage hängt am Zähler `reloadToken` (nach „Sicherung einlesen“ neu gestellt, siehe `StackReload`).
    @Query private var items: [ClosetItem]
    let onScan: () -> Void
    /// WW-0019 (nahe Fassung): ruhiger Hinweis nach einer fehlgeschlagenen Auswertung, mit nächstem Schritt.
    var failureNotice: QuietNotice? = nil
    var onFailureNotice: (QuietNotice.Action) -> Void = { _ in }
    /// „Selbst ausfüllen“ (F3): ein Teil ohne Foto-Erkennung anlegen; danach öffnet `openRequest` es.
    var onManual: () -> Void = {}
    @Binding var openRequest: UUID?
    /// WW-0111: Fotostapel aus der Galerie sortieren (nur neue Oberfläche; `nil` = Eintrag fehlt).
    var onPhotoStack: (() -> Void)? = nil
    /// WW-0210: gewählte, noch nicht ausgewertete Fotos aus „Fotos sortieren“ (für die Schrittliste der Startseite).
    var pendingPhotos = 0
    /// WW-0263 (N2, nur mit `PreviewFlag.earnings`): Kachel „Verkauft“ öffnet den Reiter „Einnahmen“ (`nil` = nicht antippbar).
    var onEarnings: (() -> Void)? = nil
    /// WW-0241: EIN Blatt-Zustand für die Schritte „Börsen wählen“, „Anzeigen prüfen“ (WW-0212) und „Übergeben“ (WW-0214).
    /// Der Wechsel von einem Schritt zum nächsten setzt nur den Zustand um, ohne Warten.
    @State private var flowSheet: FlowSheet?
    private var showAssignment: Bool {
        get { flowSheet == .assign }
        nonmutating set { setFlowSheet(.assign, newValue) }
    }
    private var showAdReview: Bool {
        get { flowSheet == .check }
        nonmutating set { setFlowSheet(.check, newValue) }
    }
    private var showHandOver: Bool {
        get { flowSheet == .handOver }
        nonmutating set { setFlowSheet(.handOver, newValue) }
    }
    /// WW-0246: aus der Liste „Ohne Auswertung“ gewählt; geöffnet bzw. Kamera erst, wenn das Blatt zu ist.
    @State private var afterFlowSheet: AfterFlowSheet?
    private func setFlowSheet(_ sheet: FlowSheet, _ open: Bool) {
        if open { flowSheet = sheet } else if flowSheet == sheet { flowSheet = nil }
    }

    init(onScan: @escaping () -> Void, failureNotice: QuietNotice? = nil,
         onFailureNotice: @escaping (QuietNotice.Action) -> Void = { _ in }, onManual: @escaping () -> Void = {},
         openRequest: Binding<UUID?> = .constant(nil), onPhotoStack: (() -> Void)? = nil,
         reloadToken: Int = 0, pendingPhotos: Int = 0, onEarnings: (() -> Void)? = nil) {
        self.pendingPhotos = pendingPhotos
        self.onEarnings = onEarnings
        self.onScan = onScan
        self.failureNotice = failureNotice
        self.onFailureNotice = onFailureNotice
        self.onManual = onManual
        _openRequest = openRequest
        self.onPhotoStack = onPhotoStack
        _items = Query(StackReload.descriptor(token: reloadToken, newestFirst: true))
    }

    @State private var search = ""
    /// Langer Druck auf eine Zeile › „Teil löschen“: erst nach Rückfrage (Leitfaden Frage 5, Löschen am Ort des Eintrags).
    @State private var deleteCandidate: ClosetItem?

    /// Saison-Hinweis angetippt: nur die passenden Teile zeigen.
    @State private var seasonOnly = false
    /// WW-0036 (nahe Fassung): gewählter Filter nach Stand über der Liste, wie „Meine Anzeigen“.
    @State private var stageFilter: StackFilter = .all
    /// WW-0082: Häkchen-Tafel Teile × Börsen.
    @State private var showBoard = false
    /// WW-0092: Reihenfolge für „Alle prüfen“ (`nil` = Blatt zu).
    @State private var allCheckQueue: [ClosetItem]?
    /// WW-0094: Karte „Deine Handschrift“ noch zeigen (nach Antwort sofort weg).
    @State private var signatureAsk = true
    /// WW-0091: Blatt „Preise anpassen“.
    @State private var showBulkPrice = false
    /// WW-0277 (C13): Blatt „Deine Inserate je Börse“.
    @State private var showOffers = false
    /// „Schaufenster“: Zeitraum der Einnahmen in der Gruppe „Verkauft“, Wechsel zum Profil.
    @State private var soldPeriod: EarningsPeriod = .month
    /// Neue Gestaltung zum Testen (`LookVariant`): freigestellte Teile; dazu Höhe der Seite über der Suchleiste.
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var pageHeight: CGFloat = 0
    @Environment(\.showcaseGo) private var go
    /// WW-0113: „Nicht jetzt“ beim Sammel-Vorschlag (14 Tage).
    @State private var bulkSuggestDismissed = BulkSuggest.dismissedAt()
    /// WW-0032 (nahe Fassung): Je Teil einmal gerechnet und gemerkt, damit der Stapel mit vielen Teilen flott bleibt.
    @State private var cache = StackDerivedCache()
    private var seasonHint: SeasonHint? { newSurface ? cache.season() : Selling.seasonHint(items) }

    private var filtered: [ClosetItem] {
        if newSurface { return cache.current.filtered(query: search, onlyIDs: seasonOnlyIDs).map(\.item) }
        var base = items
        if seasonOnly, let hint = seasonHint {
            let ids = Set(hint.items.map(\.id))
            base = items.filter { ids.contains($0.id) }
        }
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return base }
        // Gesucht wird in dem, was die Liste zeigt: Name und Marke nach der Belegregel.
        return base.filter {
            Selling.safeTitle(of: $0).localizedCaseInsensitiveContains(query) || Selling.safeBrand(of: $0).localizedCaseInsensitiveContains(query)
        }
    }
    /// Abschnitte der Liste; „Inserat fertig“ ist geteilt: erst die Teile, die noch auf eine Angabe bei der Plattform warten (W-13).
    private var sections: [StackSection] {
        guard newSurface else { return Selling.stackSections(filtered, showPrice: showPrice) }
        let all = cache.current.sections(query: search, onlyIDs: seasonOnlyIDs)
        // WW-0277 (Video 10.12., B6): „Angaben prüfen“ und „bei der Plattform ergänzen“ als ein Abschnitt (Archiv holt sie zurück).
        return stageFilter.apply(mergesSections ? Video12Overview.merged(all) : all)
    }
    /// WW-0277 (Video 10.12., B4/B6): neue Einteilung der vier Kacheln (nur neue Oberfläche, Archiv `checkSections` aus).
    private var mergesSections: Bool { Video12Overview.merges() }
    /// Nur mit angetipptem Saison-Hinweis: Kennungen der passenden Teile.
    private var seasonOnlyIDs: Set<UUID>? {
        guard seasonOnly, let hint = seasonHint else { return nil }
        return Set(hint.items.map(\.id))
    }
    /// Teile, die in Wiederwert fertig sind, deren Übergabe aber noch nicht vollständig ist.
    private var atPlatform: Int { newSurface ? cache.current.atPlatform : items.filter { Selling.awaitsPlatform($0, showPrice: showPrice) }.count }
    private var stale: [ClosetItem] { newSurface ? cache.current.stale() : items.filter { Selling.staleSuggestion(of: $0) != nil } }
    /// Teile, bei denen jetzt etwas zu tun ist, in der Reihenfolge der Liste.
    private var needing: [ClosetItem] { newSurface ? cache.current.needing : Selling.needingYou(items, showPrice: showPrice) }
    /// Geöffnetes Teil: über die Kopfzeile „… brauchen dich“ oder für Belegbilder.
    private var opened: ClosetItem? {
        get { if case .item(let item)? = steps.path.first { return item } else { return nil } }
        nonmutating set { steps.path = newValue.map { [ItemStep.item($0)] } ?? [] }
    }
    /// Offene Unterseiten dieses Stapels.
    @State private var steps = ItemSteps()
    /// Nahe Fassung (WW-0008): Stapel-Zeilen wie „meine Inserate“. Aus: alte Zeilen unverändert.
    private var newSurface: Bool { NewSurface.isOn }

    /// „Inserat fertig“ zählt nur vollständige Übergaben; was noch auf die Plattform wartet, steht in einer eigenen Zeile darunter.
    private func count(_ status: StackStatus) -> Int {
        if newSurface { return cache.current.count(status) }
        let all = items.filter { Selling.stackStatus(of: $0, showPrice: showPrice) == status }.count
        return status == .ready ? all - atPlatform : all
    }

    /// WW-0210: Knopf des Schritts, der dran ist. „Anzeigen prüfen“ und „Übergeben“ führen bis zur neuen Ansicht „Anzeige je
    /// Börse“ (nach der Wahl des Inhabers) in die heutige Häkchen-Tafel.
    /// WW-0218: Mit Vorschau „Anzeige je Börse“ zählt „geprüft“ wie der Durchlauf „Übergeben“ (aktuelle Werte geprüft).
    private var flowCounts: FlowCounts {
        guard PreviewFlag.ads.isOn else { return FlowSteps.counts(items: items, pendingPhotos: pendingPhotos) }
        let setup = BoerseSetup.load()
        let price = showPrice
        return FlowSteps.counts(items: items, pendingPhotos: pendingPhotos) { item, id in
            item.adIsChecked(boerse: Boerse.find(id), setup: setup, showPrice: price)
        }
    }

    private func startStep(_ step: FlowStep) {
        switch step {
        case .photos: onScan()
        case .collect: if let onPhotoStack { onPhotoStack() } else { onScan() }
        case .assign: showAssignment = true
        case .check: if PreviewFlag.ads.isOn { showAdReview = true } else { showBoard = true }
        case .handOver: if PreviewFlag.ads.isOn { showHandOver = true } else { showBoard = true }
        }
    }

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        // WW-0032: einmal je Neuzeichnen die gemerkten Werte auffrischen; nur geänderte Teile werden neu gerechnet.
        let _ = newSurface ? cache.refresh(items, showPrice: showPrice) : nil
        NavigationStack(path: $steps.path) {
            Group {
            if usesShowcase {
                showcasePage
            } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // WW-0210: neue Startseite (Zahlen und Schrittliste) hinter `NewFlow`; Liste und Filter bleiben darunter.
                    if NewFlow.isOn {
                        StartOverviewCard(overview: StandOverview.make(items),
                                          counts: flowCounts,
                                          // WW-0267 (A3, nur neuer Ablauf): Werte immer zeigen; sie stammen nur aus deinen
                                          // bestätigten Preisen und Erlösen, nie aus der Orientierung (wie WW-0255 beim Preis).
                                          currency: cache.current.confirmedCurrency, showValues: StartNumbers.valuesOn(showPrice: showPrice),
                                          onStep: startStep, onLibrary: onPhotoStack,
                                          onWithoutAnalysis: { flowSheet = .withoutAnalysis },
                                          // WW-0261/0263 (nur Vorschau „Einnahmen neu“): Erlös immer zeigen, Kachel antippbar.
                                          soldValueAlways: PreviewFlag.earnings.isOn,
                                          onSold: PreviewFlag.earnings.isOn ? onEarnings : nil)
                    } else {
                        hero
                    }
                    // WW-0135/0166: Den Fehler sagt die App schon beim Erscheinen der Fehlerseite an (`RootView.failureHandler`);
                    // die Karte im Stapel bleibt still (sonst bei jeder Rückkehr neu).
                    if newSurface, let failureNotice { QuietNoticeCard(notice: failureNotice, announces: false, onAction: onFailureNotice) }
                    if let hint = seasonHint, hint.season.showsCard(surfaceOn: newSurface) { seasonCard(hint) }
                    // WW-0094: einmal nach dem festen Satz am Ende jedes Inserats fragen (ab dem 3. übergebenen Teil).
                    // WW-0277 (Video 10.12., B5): auf der Übersicht im Archiv; der feste Satz bleibt im Profil.
                    if signatureAsk, !Video12Archive.hides(.signatureCard), ListingSignature.shouldAsk(handedOver: ListingSignature.handedOverCount(items), surfaceOn: newSurface) {
                        SignatureCard { signatureAsk = false }
                    }
                    // WW-0113: mehrere Ladenhüter: Vorschlag, die Preise auf einmal anzupassen (Kaskade „Preise bewegen“).
                    if BulkSuggest.shows(staleCount: stale.count, surfaceOn: newSurface, showPrice: showPrice,
                                         dismissedAt: bulkSuggestDismissed, now: .now) {
                        BulkSuggestCard(count: stale.count, onOpen: { showBulkPrice = true }, onDismiss: {
                            BulkSuggest.dismiss(now: .now)
                            WWMotion.change { bulkSuggestDismissed = BulkSuggest.dismissedAt() }
                        })
                    } else if newSurface {
                        if let item = stale.first,
                           let notice = QuietNotice.stale(of: item, wanted: staleReminder, showPrice: showPrice, withAction: true) {
                            QuietNoticeCard(notice: notice, surfaced: true, announces: false, onAction: { _ in opened = item })
                        }
                    } else if showPrice, let item = stale.first, let lower = Selling.staleSuggestion(of: item) {
                        NavigationLink(value: ItemStep.item(item)) {
                            Card(padding: 16) {
                                HStack(spacing: 12) {
                                    ItemThumb(data: item.photo, size: 44)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(T("stale.title")).font(theme.font(.footnote)).foregroundStyle(Color.openText)
                                        Text(T("stale.body", Selling.safeTitle(of: item), Money.format(lower, currency: item.analysis?.price.normalized.currency ?? "EUR")))
                                            .font(theme.font(.body)).multilineTextAlignment(.leading)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                    Spacer(minLength: 0)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    if items.isEmpty, newSurface, !NewFlow.isOn {
                        // WW-0019: erster Start ohne Teile, mit dem ersten Schritt als Knopf. WW-0223: Im neuen Ablauf zeigt die
                        // Schrittliste den ersten Schritt schon (vorher zwei Karten mit zwei Kamera-Knöpfen).
                        QuietNoticeCard(notice: .firstStart(), announces: false, onAction: { _ in onScan() })
                    } else if items.isEmpty, !newSurface {
                        Card(padding: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(T("stack.empty.title")).font(theme.font(.body, weight: .semibold))
                                Text(T("stack.empty.body")).font(theme.font(.body)).foregroundStyle(Color.quietText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    if newSurface, !items.isEmpty {
                        // WW-0036/WW-0079: Filter nach Stand sitzen jetzt in den Zahlen im Kopf (`StackCountFilters`).
                        if stageFilter != .all, sections.isEmpty, search.trimmingCharacters(in: .whitespaces).isEmpty {
                            Text(T("stack.filter.empty.again")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if newSurface {
                        // WW-0032: Nur die gezeigten Zeilen aufbauen, nicht alle 500 auf einmal.
                        LazyVStack(alignment: .leading, spacing: 16) { sectionList }
                    } else {
                        sectionList
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 110)
            }
            .pageGround()
            // WW-0193 (Inhaber, Video 9.12.): oben steht „Wiederwert“ als Kopfzeile; der Name des Bereichs („Stapel“) ist offen.
            // WW-0277 (Video 10.12., A1): Name aus einer Stelle (`AppName`).
            .navigationTitle(newSurface ? AppName.display : T("stack.title"))
            // WW-0277 (Video 10.12., B3): „Teil suchen“ in der neuen Oberfläche (gesucht wird weiter auch in der Marke).
            .searchable(text: $search, prompt: newSurface ? T("ww277.search") : T("stack.search"))
            .toolbar {
                // WW-0277 (Video 10.12., A1): Name links (Titel), Platz für das Logo rechts (Platzhalter, nur Bild).
                if newSurface {
                    ToolbarItem(placement: .topBarTrailing) {
                        Group {
                            Image(systemName: AppName.logoSymbol)
                                .foregroundStyle(theme.accent)
                                .accessibilityHidden(true)
                        }
                        .barInk()
                    }
                }
                // Design-Prüfung Punkt 9, Astra 4: kein Symbol ohne Wort. Das Menü heißt sichtbar „Mehr“.
                if !items.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Group {
                            Menu {
                                moreItems
                            } label: {
                                Label(T("stack.more"), systemImage: "ellipsis.circle")
                                    .labelStyle(.titleAndIcon)
                            }
                            .accessibilityLabel(T("stack.more"))
                            // WW-0104: Der Hinweis nennt, was das Menü inzwischen enthält.
                            .accessibilityHint(T(newSurface ? "stack.more.hint" : "csv.export"))
                        }
                        .barInk()
                    }
                }
            }
            }
            }
            .itemSteps()
            // Eben selbst ausgefüllt: gleich öffnen, dort geht es mit „Angebot erstellen“ weiter.
            .onChange(of: openRequest) { _, wanted in
                guard let wanted else { return }
                openRequest = nil
                Task { @MainActor in
                    // Das neue Teil steht erst nach dem nächsten Lesen in der Liste.
                    for _ in 0..<10 {
                        if let item = items.first(where: { $0.id == wanted }) { return opened = item }
                        try? await Task.sleep(for: .milliseconds(100))
                    }
                }
            }
            // WW-0082: Häkchen-Tafel.
            .sheet(isPresented: $showBoard) {
                BoerseBoardSheet(items: items)
            }
            .sheet(item: $flowSheet, onDismiss: {
                switch afterFlowSheet {
                case .open(let item)?: opened = item
                case .scan?: onScan()
                case nil: break
                }
                afterFlowSheet = nil
            }) { sheet in
                switch sheet {
                case .assign:
                    // WW-0210: Zuordnung „Welche Sache auf welche Börse?“ (nur mit `NewFlow`).
                    AssignmentSheet(items: BoerseBoard.eligible(items), boersen: BoerseSetup.load().chosen)
                case .check:
                    // WW-0212: „Anzeige je Börse prüfen und ändern“ (nur Vorschau). WW-0218/0241: weiter zum Übergeben,
                    // leer zurück zu „Börsen wählen“.
                    AdReviewListSheet(items: items, onHandOver: { flowSheet = .handOver }, onAssign: { flowSheet = .assign })
                case .handOver:
                    HandOverQueueSheet(items: items, onCheck: { flowSheet = .check }, onAssign: { flowSheet = .assign })
                case .withoutAnalysis:
                    WithoutAnalysisSheet(items: FlowSteps.withoutAnalysis(items),
                                         onOpen: { item in afterFlowSheet = .open(item); flowSheet = nil },
                                         onScan: { afterFlowSheet = .scan; flowSheet = nil })
                }
            }
            // WW-0092: „Alle prüfen“.
            .sheet(isPresented: Binding(get: { allCheckQueue != nil }, set: { if !$0 { allCheckQueue = nil } })) {
                AllCheckSheet(queue: allCheckQueue ?? [])
            }
            // WW-0091: „Preise anpassen“.
            .sheet(isPresented: $showBulkPrice) {
                BulkPriceSheet(items: items, now: .now)
            }
            // WW-0277 (C13): Inserate je Börse über alle Teile.
            .sheet(isPresented: $showOffers) {
                OfferListSheet(items: items)
            }
            // Bildfolgen echter Aufgaben: Der Bestand wird beim Start neu angelegt; sobald er da ist, das Teil der Szene öffnen.
            .onChange(of: items.map(\.id), initial: true) { _, _ in
                // Belegbilder „Schaufenster“ (`-shotStock … -shotStackItem YES`): erst öffnen, wenn der Bestand steht.
                if TaskShots.stock != nil, UserDefaults.standard.bool(forKey: "shotStackItem"), opened == nil {
                    opened = items.max { $0.createdAt < $1.createdAt }
                }
                guard steps.path.isEmpty, let target = TaskShots.target(in: items) else { return }
                if TaskShots.opensPlan { steps.path = [.plan(target, sell: false)] } else { opened = target }
            }
            .task {
                // Nur für Belegbilder (`-shotOffers …`): Inserate je Börse gleich öffnen.
                if let shot = TaskShots.offers, shot != "create" {
                    try? await Task.sleep(for: .seconds(1))
                    showOffers = true
                }
                if TaskShots.board != nil {
                    try? await Task.sleep(for: .seconds(1))
                    showBoard = true
                }
                // WW-0247: einmal beim Laden Altdaten reparieren (vorbereitet ohne Anzeige je Börse); nichts wird gelöscht.
                if items.reduce(0, { $0 + $1.repairMissingDrafts() }) > 0 { context.keep() }
            }
            .onAppear {
                // Nur für Belegbilder (`-shotStackItem YES`): das erste Teil mit offenem Preis öffnen;
                // mit `-shotStackAtPlatform YES` ist es schon ohne Preis übergeben („In Wiederwert fertig, Preis … ergänzen“).
                let defaults = UserDefaults.standard
                if defaults.bool(forKey: "shotStackAtPlatform"),
                   let item = items.first(where: { PriceOrigin(rawValue: $0.priceOrigin) == .orientation }) {
                    Selling.handOverWithoutPrice(item)
                }
                if defaults.bool(forKey: "shotStackItem"), opened == nil {
                    opened = items.first { PriceOrigin(rawValue: $0.priceOrigin) == .orientation }
                        ?? items.first { Selling.awaitsPlatform($0, showPrice: showPrice) }
                }
            }
            .confirmationDialog(T("plan.delete.confirm"), isPresented: Binding(get: { deleteCandidate != nil }, set: { if !$0 { deleteCandidate = nil } }),
                                titleVisibility: .visible) {
                Button(T("plan.delete"), role: .destructive) {
                    if let item = deleteCandidate {
                        ResultDrafts.forget(item: item.id)
                        CutoutStore.shared.forget(item.id)
                        Selling.cancelStaleReminder(for: item.id)  // WW-0256
                        context.delete(item)
                        context.keep()
                    }
                    deleteCandidate = nil
                }
            }
        }
        .environment(steps)
    }

    /// Inhalt des Menüs „Mehr“ (alte Kopfzeile und „…“ der Startseite „Schaufenster“).
    @ViewBuilder
    private var moreItems: some View {
        ShareLink(item: StackTable(text: newSurface ? cache.csv() : Selling.csv(items)), preview: SharePreview(T("csv.share"))) {
            Label(T("csv.export"), systemImage: "square.and.arrow.up")
        }
        // WW-0168: ab 2 Teilen und 2 Börsen (Masterplan), nicht erst nach der Einrichtung.
        // WW-0174: tafelfähige Teile aus dem Gemerkten (`cache`, schon einmal gerechnet), nicht nur
        // nicht verkaufte; sonst erschien der Punkt mit 0–1 Teilen auf der Tafel.
        if BoerseBoard.menuShown(eligibleCount: cache.current.boardEligibleCount,
                                 boersenCount: BoerseSetup.load().chosen.count, surfaceOn: newSurface) {
            // WW-0082: mehrere Teile bei mehreren Börsen einstellen (Häkchen-Tafel).
            Button { showBoard = true } label: {
                Label(T("board.menu"), systemImage: "square.grid.3x3")
            }
        }
        if AllCheck.menuShown(itemCount: items.count, surfaceOn: newSurface) {
            // WW-0092: Teile mit offenen Angaben nacheinander prüfen.
            Button { allCheckQueue = AllCheck.queue(items) } label: {
                Label(T("allcheck.title"), systemImage: "checklist")
            }
        }
        if newSurface, let onPhotoStack {
            // WW-0111: viele Fotos aus der Galerie auf einmal, die App sortiert sie zu Artikeln.
            Button(action: onPhotoStack) {
                Label(T("photoStack.menu"), systemImage: "photo.stack")
            }
        }
        if newSurface, !BulkPrice.candidates(items).isEmpty {
            // WW-0091: Preise für mehrere Teile anpassen.
            Button { showBulkPrice = true } label: {
                Label(T("bulkPrice.title"), systemImage: "tag")
            }
        }
    }

    // MARK: Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026)

    /// Startseite „Schaufenster“; die Vorschau „Neuer Ablauf“ behält ihre Schrittliste.
    private var usesShowcase: Bool { newSurface && !NewFlow.isOn }
    private var searching: Bool { !search.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Teile der Ansicht: Suche über alles; sonst der gewählte Stand; ohne Wahl alles, was noch nicht verkauft ist.
    private var shownItems: [ClosetItem] {
        if searching { return filtered }
        if stageFilter == .sold {
            return sections.flatMap(\.items).sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }
        }
        if stageFilter != .all { return sections.flatMap(\.items) }
        let all = sections
        let open = all.filter { $0.status != .sold }.flatMap(\.items)
        return open.isEmpty ? all.flatMap(\.items) : open
    }

    private var showcasePage: some View {
        let shown = shownItems
        let sold = stageFilter == .sold && !searching
        let free = usesFreeLook
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                if free { freePage(shown) } else { classicPage(shown) }
                if !searching, stageFilter == .all, !items.isEmpty { showcaseNotes.padding(.horizontal, 20).padding(.top, 24) }
            }
            .padding(.bottom, 24)
        }
        // Nur für Belegbilder (`-shotFreeEnd YES`): das untere Ende der Seite.
        .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotFreeEnd") ? .bottom : nil)
        .background { if free { FreeProbe { pageHeight = $0 } } }
        .task(id: free) {
            guard free, !items.isEmpty else { return }
            let ids = Set(items.map(\.id))
            Task.detached(priority: .utility) { CutoutStore.shared.keepOnly(ids) }
        }
        .scrollIndicatorsFlash(onAppear: PhoneSize.isShort)
        .scrollDismissesKeyboard(.immediately)
        .pageGround()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if items.isEmpty {
                EmptyStartBar(freeLeft: core.purchases.hasAccess ? nil : core.gate.freeScansLeft, onScan: onScan)
            } else {
                StartBar(search: $search, searches: true,
                         onSell: sold && !EarningsOne.sellable(items).isEmpty ? { steps.open(.sellable(newestFirst: true)) } : nil, onScan: onScan)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            // Nur für Belegbilder (`-shotFilter sold`): Gruppe gleich wählen.
            if let shot = UserDefaults.standard.string(forKey: "shotFilter"),
               let filter = StackFilter.heroFilters.first(where: { "\($0)" == shot }) { stageFilter = filter }
            // Nur für Belegbilder (`-shotSearch uhr`): schon gesucht.
            if let shot = UserDefaults.standard.string(forKey: "shotSearch") { search = shot }
        }
    }

    /// Bisherige Gestaltung: Summe groß, vier Zahlen, ein Teil groß, die übrigen als Kacheln oder Zeilen.
    @ViewBuilder
    private func classicPage(_ shown: [ClosetItem]) -> some View {
        let sold = stageFilter == .sold && !searching
        let hero: Int? = StartLayout.hero(shown, showsAll: stageFilter == .all && !searching) { cache.content(for: $0, showPrice: showPrice).isOpen }
        let rest = shown.enumerated().filter { $0.offset != hero }.map(\.element)
        let large = stackTypeSize.isAccessibilitySize
        let rows = StartLayout.style(count: shown.count, searching: searching, sold: sold, height: PhoneSize.size.height) == .rows
        startHeader.padding(.horizontal, 20)
        if !items.isEmpty, !searching {
            StatusFilterRow(counts: filterCounts, selection: stageFilter) { stageFilter = $0 }
                .padding(.top, 4).padding(.bottom, 8)
        }
        failureBlock
        if items.isEmpty {
            EmptyShowcase(onScan: onScan).padding(.top, 14)
        } else if shown.isEmpty {
            nothingFound(T(searching ? "show.search.none" : "stack.filter.empty.again"))
        }
        if stageFilter != .all, !searching, !shown.isEmpty {
            // Sehr große Schrift: Die gewählte Gruppe steht schon in der Menüzeile.
            groupTitle(shows: !large).padding(.horizontal, 20).padding(.top, 6).padding(.bottom, sold ? 16 : 9)
        }
        if let hero {
            showcaseLink(shown[hero]) {
                WareTile(item: shown[hero], content: $0, hero: true, heroHeight: StartLayout.heroHeight(count: shown.count, size: PhoneSize.size))
            }
            .padding(.horizontal, 12).padding(.bottom, large ? 24 : !rows ? 20 : PhoneSize.isShort ? 2 : 14)
        }
        if rows {
            ForEach(rest) { item in
                showcaseLink(item) { WareRow(item: item, content: $0, begun: stageFilter == .ready && !searching) }
                    .padding(.horizontal, 20).padding(.vertical, 6)
            }
        } else {
            let columns = large ? [GridItem(.flexible(), alignment: .topLeading)]
                : [GridItem(.flexible(), spacing: 8, alignment: .topLeading), GridItem(.flexible(), alignment: .topLeading)]
            LazyVGrid(columns: columns, alignment: .leading, spacing: large ? 24 : 20) {
                ForEach(rest) { item in
                    showcaseLink(item) { WareTile(item: item, content: $0) }
                }
            }
            .padding(.horizontal, 12)
        }
    }

    private var filterCounts: [StackFilter: Int] { StackFilter.counts(in: cache.current, merged: mergesSections) }

    @ViewBuilder
    private var failureBlock: some View {
        if let failureNotice {
            VStack(alignment: .leading, spacing: 0) {
                QuietNoticeCard(notice: failureNotice, surfaced: true, announces: false, onAction: onFailureNotice)
                // Ohne Foto-Erkennung geht es trotzdem weiter.
                TextButton(T("manual.title"), action: onManual).padding(.horizontal, 16)
                    .accessibilityIdentifier("manualFromNotice")
            }
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
    }

    private func nothingFound(_ text: String) -> some View {
        Text(text)
            .font(.body).foregroundStyle(SurfaceStyle.current.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .padding(20)
    }

    /// Voller Wortlaut des Inhabers als Überschrift der gewählten Gruppe.
    private func groupTitle(shows: Bool) -> some View {
        let style = SurfaceStyle.current
        return VStack(alignment: .leading, spacing: 3) {
            if shows {
                Text(stageFilter.tileLabel(merged: mergesSections))
                    .font(.title2.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
            }
            if stageFilter == .ready {
                Text(T("show.started.note")).font(.subheadline).foregroundStyle(style.secondaryText.color)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Neue Gestaltung zum Testen (`LookVariant.bold`)

    private var usesFreeLook: Bool { FreeStartPlan.isUsed(LookVariant.shown(lookRaw)) }

    /// Gesamtansicht: das dringendste Teil als Überschrift; mit Filter oder Suche eine Liste.
    @ViewBuilder
    private func freePage(_ shown: [ClosetItem]) -> some View {
        if !searching, stageFilter == .all, !shown.isEmpty {
            freeStart(shown)
        } else {
            freeHeader.padding(.horizontal, 20)
            if items.isEmpty {
                failureBlock.padding(.top, 12)
                FreeEmpty(onScan: onScan).padding(.top, PhoneSize.isShort ? 10 : 22)
            } else {
                if !searching { freeGroup.padding(.horizontal, 20).padding(.top, 14).padding(.bottom, 8) }
                if shown.isEmpty { nothingFound(T(searching ? "show.search.none" : "stack.filter.empty")) }
                ForEach(shown) { item in
                    showcaseLink(item) { WareRow(item: item, content: $0, begun: stageFilter == .ready && !searching, cutout: true) }
                        .padding(.horizontal, 20).padding(.vertical, 6)
                }
            }
        }
    }

    /// Name der gewählten Gruppe und der Weg zurück zu allen Teilen.
    private var freeGroup: some View {
        let large = stackTypeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        let back = T("stack.filter.all") + " " + String(items.count)
        return layout {
            groupTitle(shows: true)
            if !large { Spacer(minLength: 0) }
            QuietPill(label: back, spoken: StackFilter.all.accessibilityLabel(count: items.count)) {
                WWMotion.change { stageFilter = .all }
            }
            .accessibilityHint(T("stack.filter.hint.again"))
            .accessibilityIdentifier("filterAll")
        }
    }

    /// Das dringendste Teil groß mit seinem Schritt, darunter die übrigen klein.
    @ViewBuilder
    private func freeStart(_ shown: [ClosetItem]) -> some View {
        let first = freeHero(shown)
        let item = shown[first]
        let content = cache.content(for: item, showPrice: showPrice)
        let step = FreeStep.make(content, item: item, allSold: shown.allSatisfy { $0.stage.isSold })
        let others: [ClosetItem] = shown.enumerated().filter { $0.offset != first }.map(\.element)
        let large = stackTypeSize.isAccessibilitySize
        let rows: [[ClosetItem]] = large ? [] : freeRows(others)
        // Vor dem ersten Messen: Bildschirm ohne die Ränder oben und unten.
        let height: CGFloat = pageHeight > 0 ? pageHeight : PhoneSize.size.height - 190
        FreeFold(height: height, range: FreeStartPlan.pictureRange(alone: others.isEmpty, large: large, short: PhoneSize.isShort)) {
            VStack(alignment: .leading, spacing: 0) {
                freeHeader.padding(.horizontal, 20)
                failureBlock.padding(.top, 12)
                showcaseLink(item) { _ in FreeHeadline(step: step) }
                    .padding(.horizontal, 20)
                    .padding(.top, PhoneSize.isShort ? 6 : 18).padding(.bottom, PhoneSize.isShort ? 10 : 16)
            }
            showcaseLink(item) { FreeHeroPicture(item: item, content: $0) }
            VStack(alignment: .leading, spacing: 0) {
                freeButton(step, item: item)
                    .padding(.horizontal, 20).padding(.top, PhoneSize.isShort ? 14 : 20)
                if let row = rows.first {
                    freeOthersTitle.padding(.top, PhoneSize.isShort ? 14 : 22)
                    freeRow(row, of: rows).padding(.top, 8)
                }
            }
            .padding(.bottom, 14)
        }
        ForEach(Array(rows.dropFirst().enumerated()), id: \.offset) { _, row in
            freeRow(row, of: rows).padding(.top, FreeStartPlan.gap)
        }
        if large, !others.isEmpty {
            freeOthersTitle.padding(.top, 20)
            ForEach(others) { item in
                showcaseLink(item) { WareRow(item: item, content: $0, cutout: true) }
                    .padding(.horizontal, 20).padding(.top, 20)
            }
        }
    }

    /// Trennt das große Teil von den übrigen.
    private var freeOthersTitle: some View {
        Text(T("free.others")).font(.headline).foregroundStyle(SurfaceStyle.current.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .accessibilityAddTraits(.isHeader)
    }

    private func freeHero(_ shown: [ClosetItem]) -> Int {
        let allSold = shown.allSatisfy { $0.stage.isSold }
        let index = FreeStartPlan.hero(shown, needs: { item in
            allSold ? item.stage == .sold : cache.content(for: item, showPrice: showPrice).isOpen
        }, date: { item in
            allSold ? item.soldAt ?? item.createdAt : item.createdAt
        })
        return index ?? 0
    }

    private func freeRows(_ others: [ClosetItem]) -> [[ClosetItem]] {
        let titles: [String] = others.map { FreeSmall.title(cache.content(for: $0, showPrice: showPrice)) }
        let widest = WordWidth.widest(titles, style: .callout, weight: .semibold, type: stackTypeSize)
        let columns = FreeStartPlan.columns(count: others.count, width: PhoneSize.size.width - 40,
                                             widest: widest + 2 * FreeStartPlan.inset)
        return FreeStartPlan.rows(others, columns: columns)
    }

    /// `rows`: Auch in der letzten, kürzeren Reihe bleiben die Spalten gleich breit.
    private func freeRow(_ row: [ClosetItem], of rows: [[ClosetItem]]) -> some View {
        let empty = (rows.first?.count ?? row.count) - row.count
        return HStack(alignment: .top, spacing: FreeStartPlan.gap) {
            ForEach(row) { item in
                showcaseLink(item) { FreeSmall(item: item, content: $0) }
            }
            ForEach(0..<max(empty, 0), id: \.self) { _ in Color.clear.frame(maxWidth: .infinity).frame(height: 1) }
        }
        // Alle Kacheln einer Reihe gleich hoch.
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
    }

    private func freeButton(_ step: FreeStep, item: ClosetItem) -> some View {
        Button {
            Haptics.tick()
            switch step.goal {
            case .item: steps.open(.item(item))
            case .sell: steps.open(.plan(item, sell: true))
            case .ship: steps.open(.plan(item, sell: false))
            case .scan: onScan()
            }
        } label: { ButtonText(step.button) }
            .buttonStyle(SurfacePrimaryButtonStyle())
            .accessibilityHint(step.goal == .scan ? "" : step.spoken)
            .accessibilityIdentifier("freeStep")
    }

    /// Oben links, was noch zu verkaufen ist und was gratis bleibt; in der Gruppe „Verkauft“ die Einnahmen.
    private var freeHeader: some View {
        let style = SurfaceStyle.current
        let large = stackTypeSize.isAccessibilitySize
        let earned = stageFilter == .sold && !searching
        let sold = items.filter { $0.stage.isSold }.count
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 8) {
                Group {
                    if earned {
                        SoldHeader(items: items, period: $soldPeriod)
                    } else {
                        // Klein, aber in kräftiger Schrift: Die Überschrift der Seite ist das Teil darunter.
                        VStack(alignment: .leading, spacing: 1) {
                            Text(items.isEmpty ? AppName.display
                                 : FreeWords.total(open: items.count - sold, sold: sold, money: showPrice ? confirmedTotal : nil,
                                                   pricesOpen: cache.current.openPriceCount > 0))
                                .font((items.isEmpty ? Font.body : Font.subheadline).weight(.semibold))
                                .foregroundStyle(style.primaryText.color)
                            // Sehr große Schrift: Das steht dann unter den Teilen, damit diese oben bleiben.
                            if !items.isEmpty, !large, !core.purchases.hasAccess {
                                Text(T("stack.free", core.gate.freeScansLeft)).foregroundStyle(style.secondaryText.color)
                                    .accessibilityIdentifier("freeLeft")
                            }
                        }
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .frame(minHeight: 44, alignment: .leading)
                        .padding(.top, 9)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                headerButtons(filters: true)
            }
            if large, earned { SoldCaption(period: soldPeriod) }
        }
    }

    /// Oben: Summe groß auf eigener Zeile, rechts „…“ und das Profil.
    private var startHeader: some View {
        let style = SurfaceStyle.current
        let large = stackTypeSize.isAccessibilitySize
        let total = showPrice ? confirmedTotal : nil
        let wide = large && !items.isEmpty
        return VStack(alignment: .leading, spacing: 0) {
        HStack(alignment: .top, spacing: 8) {
            Group {
                if stageFilter == .sold, !searching {
                    SoldHeader(items: items, period: $soldPeriod)
                } else if items.isEmpty {
                    Text(AppName.display).font(.largeTitle.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 9)
                } else {
                    let open = cache.current.rows.filter { !$0.item.stage.isSold }.count
                    VStack(alignment: .leading, spacing: 0) {
                        BigNumber(text: total ?? String(open), size: 56)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel((total ?? String(open)) + " " + T(total == nil ? "show.total.items" : "show.total.money"))
                    .accessibilityAddTraits(.isHeader)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            headerButtons(filters: false)
        }
        // Über die volle Breite unter den runden Knöpfen.
        if wide, stageFilter == .sold, !searching {
            SoldCaption(period: soldPeriod)
        } else if !items.isEmpty, stageFilter != .sold || searching {
            // Sehr große Schrift: Wie viele Teile gratis sind, steht dann unter den Teilen, damit diese oben bleiben.
            TotalCaption(text: T(total == nil ? "show.total.items" : "show.total.money"),
                         freeLeft: large || core.purchases.hasAccess ? nil : core.gate.freeScansLeft)
        }
        }
    }

    /// „…“ und das Profil. `filters`: Die Stände stehen im Menü statt als Zeile auf der Seite.
    private func headerButtons(filters: Bool) -> some View {
        let style = SurfaceStyle.current
        return HStack(spacing: 8) {
            if !items.isEmpty || onPhotoStack != nil {
                Menu {
                    if filters, !items.isEmpty { filterPicker }
                    Button(action: onManual) { Label(T("manual.title"), systemImage: "square.and.pencil") }
                        .accessibilityIdentifier("manualFromMenu")
                    if Video12Offer.isOn, !items.isEmpty {
                        Button { showOffers = true } label: { Label(T("ww277.offer.open"), systemImage: "paperplane") }
                            .accessibilityIdentifier("openOffers")
                    }
                    moreItems
                    // Aus dem Archiv zurückgeholte Bereiche (früher Reiter).
                    if !Video12Archive.hides(.earningsTab) {
                        Button { go("earnings") } label: { Label(T("tab.earnings"), systemImage: "banknote") }
                    }
                    if !Video12Archive.hides(.bargainTab) {
                        Button { go("bargain") } label: { Label(T("tab.bargain"), systemImage: "magnifyingglass") }
                    }
                } label: { RoundIcon(systemImage: "ellipsis", onPage: true) }
                    .accessibilityLabel(T("stack.more"))
                    .accessibilityHint(T("stack.more.hint"))
            }
            Button { go("profile") } label: {
                Image(systemName: "person").font(.system(size: 18, weight: .medium)).foregroundStyle(style.primaryText.color)
                    .frame(width: 44, height: 44)
                    .background(style.secondaryButtonFill.color, in: Circle())
            }
            .accessibilityLabel(T("tab.profile"))
        }
        .buttonStyle(.plain)
        .padding(.top, 9)
    }

    private var filterPicker: some View {
        let counts = filterCounts
        return Picker(T("stack.filter.title"), selection: Binding(get: { stageFilter }, set: { new in WWMotion.change { stageFilter = new } })) {
            ForEach([StackFilter.all] + StackFilter.heroFilters) { filter in
                Text(StatusFilterRow.short(filter) + " " + String(counts[filter] ?? 0)).tag(filter)
            }
        }
        .pickerStyle(.inline)
    }

    private func showcaseLink<Label: View>(_ item: ClosetItem, @ViewBuilder label: (StackRowContent) -> Label) -> some View {
        NavigationLink(value: ItemStep.item(item)) { label(cache.content(for: item, showPrice: showPrice)) }
            .buttonStyle(.plain)
            .contextMenu { surfaceMenu(item) }
            .accessibilityActions { surfaceMenu(item) }
            .accessibilityIdentifier("item")
    }

    /// Ruhige Hinweise unter den Teilen statt darüber: Saison, Ladenhüter, offene Preise; Gratis-Teile nur bei sehr großer Schrift.
    @ViewBuilder
    private var showcaseNotes: some View {
        let style = SurfaceStyle.current
        VStack(alignment: .leading, spacing: 16) {
            if signatureAsk, !Video12Archive.hides(.signatureCard),
               ListingSignature.shouldAsk(handedOver: ListingSignature.handedOverCount(items), surfaceOn: newSurface) {
                SignatureCard { signatureAsk = false }
            }
            if BulkSuggest.shows(staleCount: stale.count, surfaceOn: newSurface, showPrice: showPrice, dismissedAt: bulkSuggestDismissed, now: .now) {
                BulkSuggestCard(count: stale.count, onOpen: { showBulkPrice = true }, onDismiss: {
                    BulkSuggest.dismiss(now: .now)
                    WWMotion.change { bulkSuggestDismissed = BulkSuggest.dismissedAt() }
                })
            } else if let item = stale.first,
                      let notice = QuietNotice.stale(of: item, wanted: staleReminder, showPrice: showPrice, withAction: true) {
                QuietNoticeCard(notice: notice, surfaced: true, announces: false) { _ in opened = item }
            }
            if let hint = seasonHint, hint.season.showsCard(surfaceOn: newSurface) { seasonCard(hint) }
            VStack(alignment: .leading, spacing: 6) {
                if showPrice, cache.current.openPriceCount > 0 { Text(T("stack.total.open", cache.current.openPriceCount)) }
                if !core.purchases.hasAccess, stackTypeSize.isAccessibilitySize { Text(T("stack.free", core.gate.freeScansLeft)) }
                if let capHint { Text(capHint) }
            }
            .font(.footnote).foregroundStyle(style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Die Abschnitte der Liste mit ihren Zeilen.
    @ViewBuilder
    private var sectionList: some View {
        ForEach(sections) { section in
            VStack(alignment: .leading, spacing: 8) {
                Label("\(section.title) · \(section.items.count)", systemImage: section.status.systemImage)
                    .font(theme.font(.body, weight: .semibold))
                    // Farbe nur mit Bedeutung: Orange heißt „offen“, alles andere steht in ruhigem Schwarz.
                    .foregroundStyle(section.status == .toCheck || section.atPlatform ? Color.openText : Color.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .sectionHeader()
                ForEach(section.items) { item in
                    stackRow(item)
                }
            }
        }
    }

    /// Eine Zeile des Stapels. Schalter aus: die bisherige Zeile, unverändert.
    /// WW-0008, Schalter an: Zeile wie „meine Inserate“; langes Drücken mit Bearbeiten, Als verkauft, Löschen.
    @ViewBuilder
    private func stackRow(_ item: ClosetItem) -> some View {
        if newSurface {
            NavigationLink(value: ItemStep.item(item)) {
                SurfaceStackRow(content: cache.content(for: item, showPrice: showPrice))
            }
            .buttonStyle(.plain)
            .contextMenu { surfaceMenu(item) }
            // WW-0104: Bearbeiten, Als verkauft und Löschen auch ohne langes Drücken (VoiceOver-Aktionen).
            .accessibilityActions { surfaceMenu(item) }
        } else {
            NavigationLink(value: ItemStep.item(item)) { StackRow(item: item, showPrice: showPrice) }
                .buttonStyle(.plain)
                .contextMenu {
                    Button(role: .destructive) {
                        deleteCandidate = item
                    } label: {
                        Label(T("plan.delete"), systemImage: "trash")
                    }
                }
        }
    }

    /// WW-0008: Menü beim langen Drücken auf eine Zeile der nahen Fassung. Nutzt nur, was es schon gibt:
    /// Bearbeiten öffnet das Teil, „Als verkauft eintragen“ das Blatt im Fahrplan, Löschen die bestehende Rückfrage.
    @ViewBuilder
    private func surfaceMenu(_ item: ClosetItem) -> some View {
        Button {
            opened = item
        } label: {
            Label(T("stack.row.edit"), systemImage: "pencil")
        }
        if StackRowContent.canMarkSold(item) {
            Button {
                steps.open(.plan(item, sell: true))
            } label: {
                Label(T("stack.row.sold"), systemImage: "banknote")
            }
        }
        Button(role: .destructive) {
            deleteCandidate = item
        } label: {
            Label(T("plan.delete"), systemImage: "trash")
        }
    }

    /// Ruhiger Hinweis zur Saison. Antippen zeigt nur die passenden Teile, noch einmal antippen wieder alle.
    private func seasonCard(_ hint: SeasonHint) -> some View {
        Button {
            Haptics.tick()
            // Leitfaden Stufe C: Auswahl und Wertwechsel 0,18 Sekunden, ohne Nachfedern.
            WWMotion.change { seasonOnly.toggle() }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: hint.season.systemImage).font(.title3).foregroundStyle(theme.accent).frame(width: 28)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(hint.season.title).font(theme.font(.body, weight: .semibold))
                    Text(seasonOnly ? T("season.showAll") : Selling.seasonText(hint))
                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: seasonOnly ? "xmark.circle.fill" : "line.3.horizontal.decrease.circle")
                    .foregroundStyle(seasonOnly ? AnyShapeStyle(theme.accent) : AnyShapeStyle(.secondary))
                    .accessibilityHidden(true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(selected: seasonOnly)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(seasonOnly ? .isSelected : [])
    }

    /// „Bestätigte Inseratspreise“: nur Preise, die der Verkäufer gesetzt hat. Kein Marktwert, keine erwarteten Einnahmen.
    private var confirmedTotal: String? {
        let total = newSurface ? cache.current.confirmedSum : Selling.confirmedListingSum(items)
        guard total > 0 else { return nil }
        let currency = newSurface ? cache.current.confirmedCurrency
            : items.first(where: { !$0.stage.isSold })?.analysis?.price.normalized.currency ?? "EUR"
        return Money.exact(total, currency: currency)
    }

    /// „Heute noch 5 Auswertungen“: nur mit Abo oder Testwoche und nur kurz vor der Grenze (`FairCap.showsHint`).
    private var capHint: String? {
        if FairCap.shotHint { return FairCap.hintText(left: 5) }
        let inTrial: Bool = WiederwertTrial.isInTrial
        let usage: AnalysisUsage = AnalysisQuota.standard.usage()
        guard FairCap.showsHint(hasAccess: core.purchases.hasAccess, inTrial: inTrial, usage: usage) else { return nil }
        return FairCap.hintText(left: FairCap.left(inTrial: inTrial, usage: usage))
    }

    /// Zeile, wenn gerade nichts zu tun ist.
    private var idleLine: String {
        count(.online) > 0 ? T("stack.next.sold") : T("stack.next.scan")
    }

    /// Kassenzettel „diese Woche verkauft“ (`SoldReceipt`): gestrichelte Abrisskante, Zeilen in der Zahlenschrift.
    @ViewBuilder
    private var soldReceipt: some View {
        let lines = SoldReceipt.lines(items, now: .now)
        if !lines.isEmpty {
            let style = SurfaceStyle.current
            let currency = items.first(where: { $0.stage.isSold })?.analysis?.price.normalized.currency ?? "EUR"
            VStack(alignment: .leading, spacing: 6) {
                Rectangle()
                    .stroke(style.lineColor.color, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
                    .frame(height: 1)
                    .accessibilityHidden(true)
                Text(T("stack.receipt.title")).textRole(.note).fontWeight(.bold).foregroundStyle(Color.quietText)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(verbatim: line.place.isEmpty ? line.title : line.title + " · " + line.place)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        if line.price > 0 {
                            Text(verbatim: Money.exact(line.price, currency: currency))
                        }
                    }
                    .font(WWFont.figure(15, relativeTo: .body))
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 16) {
            // WW-0096 (Soll Fassung 3, „eine große Zahl“): oben, was bereitliegt (nur selbst bestätigte Preise).
            if newSurface, showPrice, let total = confirmedTotal {
                VStack(alignment: .leading, spacing: 4) {
                    // Grundstil „Preisauszeichner“: Überzeile oben, Summe groß in der Auszeichner-Schrift (Entwurf „Laufband und Etiketten“).
                    if SurfaceStyle.current.ownFonts {
                        Text(T("stack.ready.money")).textRole(.note).fontWeight(.bold).foregroundStyle(Color.quietText)
                        Text(total).font(WWFont.figure(56, relativeTo: .largeTitle))
                            .lineLimit(1).minimumScaleFactor(0.5)
                    } else {
                        Text(total).textRole(.figure).monospacedDigit()
                        Text(T("stack.ready.money")).textRole(.note).foregroundStyle(Color.quietText)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            // Astra 4, E9: eine Zeile, die sagt, wie viele Teile jetzt jemanden brauchen. Antippen öffnet das erste davon.
            if items.isEmpty {
                Text(T("stack.hero.empty"))
                    .font(theme.font(.body))
                    .foregroundStyle(Color.quietText)
            } else if let first = needing.first {
                Button {
                    Haptics.tick()
                    opened = first
                } label: {
                    HStack(spacing: 8) {
                        Text(needing.count == 1 ? T("stack.needs.one") : T("stack.needs.many", needing.count))
                            .font(theme.font(.body, weight: .semibold))
                            .foregroundStyle(Color.openText)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(Color.quietText)
                            .accessibilityHidden(true)
                    }
                    .frame(minHeight: PremiumMetrics.tapTarget)  // WW-0155
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("stack.needs.hint"))
            } else {
                Text(idleLine)
                    .font(theme.font(.body))
                    .foregroundStyle(Color.quietText)
            }
            if !items.isEmpty, newSurface {
                // WW-0079: Zahlen sind die Filter (Zahlen aus dem gemerkten Überblick, `StackDigest`).
                // WW-0277 (Video 10.12., B4): „Angebot prüfen und einstellen“, „Übergeben“, „Online“, „Verkauft“.
                StackCountFilters(counts: StackFilter.counts(in: cache.current, merged: mergesSections), selection: stageFilter,
                                  merged: mergesSections) { stageFilter = $0 }
            } else if !items.isEmpty {
                // Bei sehr großer Schrift untereinander, sonst brechen die Wörter mitten im Wort um (Bild 16d, 4.12.).
                let large = stackTypeSize.isAccessibilitySize
                let rows = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 0))
                rows {
                    ForEach([StackStatus.toCheck, .ready, .online], id: \.self) { status in
                        let cell = large ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
                                         : AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                        cell {
                            Text("\(count(status))")
                                .textRole(.figure)
                                .foregroundStyle(status == .toCheck && count(status) > 0 ? Color.openText : Color.primary)
                            Text(status.title).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityElement(children: .combine)
                    }
                }
            }
            if newSurface, SurfaceStyle.current.ownFonts {
                soldReceipt
            }
            // W-13: eigener Zustand, bleibt offen, bis der Verkäufer „Ist online“ bestätigt (Messlatte Nr. 37).
            // WW-0277 (Video 10.12., B6): Diese Teile stehen jetzt unter „Angebot prüfen und einstellen“ (Zeile im Archiv).
            if atPlatform > 0, !mergesSections {
                Text(atPlatform == 1 ? T("stack.atPlatform.one") : T("stack.atPlatform.many", atPlatform))
                    .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if showPrice, let total = confirmedTotal {
                // WW-0096: In der neuen Oberfläche steht die Summe schon groß oben; hier nur noch der Hinweis zu offenen Preisen.
                if !newSurface {
                    Divider()
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("stack.total")).font(theme.font(.body)).foregroundStyle(Color.quietText)
                        Spacer()
                        Text(total).font(theme.font(.body, weight: .semibold)).monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }
                // Nur Teile, deren Preis wirklich noch offen ist; „bewusst ohne Preis“ ist nicht offen.
                let openPrices = newSurface ? cache.current.openPriceCount : items.filter { !$0.stage.isSold && Selling.priceUnconfirmed($0) }.count
                if openPrices > 0 {
                    Text(T("stack.total.open", openPrices)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                }
            }
            if !core.purchases.hasAccess {
                Label(T("stack.free", core.gate.freeScansLeft), systemImage: "tag")
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Faire Obergrenze (`FairCap`): erst kurz vor der Grenze ein kleiner, ruhiger Satz.
            if let capHint {
                Label(capHint, systemImage: "camera")
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // WW-0277 (Video 10.12., B7): „Angebot einstellen +“ führt direkt zum Fotografieren. In der neuen Oberfläche steht
            // er immer, auch bei leerer Liste, und ersetzt dort „Teil fotografieren“ (Koordination 10.12.); fester Name
            // `createListing` für die Oberflächen-Tests.
            if newSurface {
                Button(action: onScan) {
                    HStack(spacing: 8) {
                        Text(T("ww277.create"))
                        Image(systemName: "plus").accessibilityHidden(true)
                    }
                    .frame(maxWidth: .infinity)
                }
                .planPrimaryButton()
                .accessibilityHint(T("ww277.create.hint"))
                .accessibilityIdentifier("createListing")
                // WW-0277 (C13): alle Inserate je Börse über alle Teile prüfen und veröffentlichen.
                if Video12Offer.isOn, !items.isEmpty {
                    Button { showOffers = true } label: {
                        Label(T("ww277.offer.open"), systemImage: "paperplane")
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                    .planSecondaryButton()
                    .accessibilityIdentifier("openOffers")
                }
            }
            // Ein einziger Weg zur Kamera: der Mittelknopf der Menüleiste. Nur der leere Stapel zeigt zusätzlich einen großen Knopf.
            // Er ist neutral (Leitfaden Fragen 2 und 14): Die eine Akzent-Taste der Ansicht bleibt die Kamera in der Menüleiste.
            if items.isEmpty {
                // WW-0277: In der neuen Oberfläche steht hier „Angebot einstellen +“ (oben); der Knopf bleibt für die alte.
                if !newSurface {
                    Button(action: onScan) {
                        // WW-0049: neue Oberfläche „Teil fotografieren“, alte wie bisher.
                        // WW-0271: bei größter Schrift Wort für Wort statt „fotografieren“ mitten im Wort zu brechen.
                        WholeWordLabel(title: NewSurface.isOn ? T("stack.scan.first.new") : T("stack.scan.first"), systemImage: "camera")
                    }
                    .planSecondaryButton()
                }
                Text(T("stack.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

private struct StackRow: View {
    @Environment(\.theme) private var theme
    let item: ClosetItem
    let showPrice: Bool

    private var nextTask: StackTask? { Selling.nextTask(of: item, showPrice: showPrice) }

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 12) {
                ItemThumb(data: item.photo, size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    // Nichts mit „…“ abschneiden (Checkliste Punkt 1): lieber eine zweite Zeile.
                    Text(Selling.safeTitle(of: item)).font(theme.font(.body, weight: .semibold)).lineLimit(2)
                        .multilineTextAlignment(.leading)
                    // Genau eine nächste Aufgabe je Zeile; der Preis steht nur als Zusatz dahinter.
                    Text(subtitle).font(theme.font(.footnote))
                        .foregroundStyle(isOpen ? AnyShapeStyle(Color.openText) : AnyShapeStyle(.secondary))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 4)
                Image(systemName: "chevron.right").font(.footnote.weight(.bold)).foregroundStyle(Color.quietText)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Offen (orange) sind Teile im Stand „zu prüfen“ und Teile, deren Übergabe noch nicht vollständig ist (W-13).
    private var isOpen: Bool { Selling.isOpenInStack(item, showPrice: showPrice) }

    private var subtitle: String {
        let currency = item.analysis?.price.normalized.currency ?? "EUR"
        guard let task = nextTask else {
            // Abgeschlossen: kein Auftrag mehr, nur der erzielte Erlös.
            return item.soldPrice > 0 ? "\(StackStatus.sold.title) · \(Money.exact(item.soldPrice, currency: currency))" : StackStatus.sold.title
        }
        // W-13: Die fehlende Angabe und die Plattform beim Namen nennen; dahinter steht keine Zahl.
        if task == .completeAtPlatform { return Selling.taskTitle(of: item, showPrice: showPrice) ?? task.title }
        guard showPrice else { return task.title }
        if task == .setPrice {
            // Nr. 38: offene Orientierung nur als Spanne mit „etwa“.
            // W-A1: Die Zahl trägt ihre Herkunft („nur geschätzt“).
            return [task.title, Selling.orientationRangeText(of: item).map { T("price.estimated", $0) }].compactMap { $0 }.joined(separator: " · ")
        }
        if task == .ship, item.soldPrice > 0 { return "\(task.title) · \(Money.exact(item.soldPrice, currency: currency))" }
        if let entry = Selling.stackPrice(of: item) { return "\(task.title) · \(Money.exact(entry.price, currency: currency))" }
        return task.title
    }
}

/// Ein Teil aus dem Stapel: Angaben bestätigen, Preis festlegen oder bewusst weglassen, an die Plattform übergeben,
/// als online bestätigen (Astra 4, E1 und E9).
struct StackItemView: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    /// WW-0054: Ladenhüter-Hinweis der neuen Oberfläche nur bei eingeschalteter Erinnerung (Profil).
    @AppStorage(Selling.staleReminderKey) private var staleReminder = false
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @AppStorage(Selling.lastPlatformKey) private var lastPlatform = ""
    @Bindable var item: ClosetItem
    @State private var confirmed: Set<String> = []
    @State private var platform: ListingPlatform = .vinted
    @State private var shareItems: [Any]?
    /// WW-0070 (nur mit `NewSurface.isOn`): einmalige Einrichtung der Börsen beim dritten Weitergeben (WW-0163).
    @State private var showBoerseSetup = false
    @State private var boerseSetupFinished = false
    /// WW-0059 (nur mit `NewSurface.isOn`): ruhiger Hinweis nach abgebrochenem Teilen; Stand „Inserat fertig“ vor dem Teilen.
    @State private var shareNotice: QuietNotice?
    @State private var readyBeforeShare: Date?
    @State private var edits: [String: String] = [:]
    @State private var priceText = ""
    @State private var editingPrice = false
    @FocusState private var priceFocused: Bool
    /// Zu welchem Teil die Eingaben dieser Ansicht gehören (W-12): Wechselt das Teil, wird alles verworfen.
    @State private var stateOwner: UUID?
    /// DA-Z2-0013: Zuschnitt-Ansicht (nur mit `NewSurface.isOn`).
    @State private var showCrop = false

    /// Ins Inserat nur ein selbst festgelegter Preis (die Tabelle ist nur grobe Orientierung), und nur bei eingeschalteter Preisanzeige.
    private var price: Double? { Selling.inseratPrice(of: item, showPrice: showPrice) }
    private var nextTask: StackTask? { Selling.nextTask(of: item, showPrice: showPrice) }

    private func requiredConfirmed(_ analysis: ResaleAnalysis) -> Bool {
        Selling.requiredFacts(analysis).allSatisfy { confirmed.contains($0.id) }
    }

    /// Alles, was bei der Übergabe das Gerät verlässt: gebaut nur aus diesem Teil, mit den eigenen Änderungen des
    /// Verkäufers an genau diesem Teil (W-12, `Selling.handoverPayload`).
    private func payload(confirmed: Set<String>) -> HandoverPayload? {
        Selling.handoverPayload(for: item, platform: platform, showPrice: showPrice, confirmed: confirmed, edits: edits, editsOwner: stateOwner)
    }

    private var clipboardOwner: String { Selling.clipboardOwner(itemID: item.id, platform: platform) }

    /// WW-0012: Antwort-Bausteine für Käufer (eigene Funktion, damit der Körper der Ansicht schnell übersetzt wird).
    private func repliesCard(_ analysis: ResaleAnalysis) -> BuyerRepliesCard {
        let templates = BuyerReplies.templates(
            price: price,
            kind: Selling.inseratPriceKind(of: item, showPrice: showPrice),
            shipping: item.shippingSelection,
            platform: platform,
            currency: analysis.price.normalized.currency)
        return BuyerRepliesCard(templates: templates, clipboardOwner: clipboardOwner)
    }

    /// Eingaben eines anderen Teils verwerfen (eigene Textänderungen, Preisfeld, Teilen-Inhalt).
    private func resetIfOtherItem() {
        guard stateOwner != item.id else { return }
        edits = [:]
        shareItems = nil
        priceText = ""
        editingPrice = false
        stateOwner = item.id
    }

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        Group {
        if usesShowcase, let analysis = item.analysis {
            showcasePage(analysis)
        } else {
        ScrollViewReader { reader in
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    ItemThumb(data: item.photo, size: 72)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Selling.safeTitle(of: item)).font(theme.font(.body, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                        // Die eine nächste Aufgabe dieses Teils, wie in der Stapelzeile; beim Zustand „In Wiederwert fertig“
                        // mit der Angabe, die bei der Plattform noch fehlt (W-13).
                        Text(Selling.platformStateText(of: item, showPrice: showPrice) ?? nextTask?.title ?? Selling.stackTitle(of: item, showPrice: showPrice))
                            .font(theme.font(.body))
                            .foregroundStyle(Selling.isOpenInStack(item, showPrice: showPrice) ? AnyShapeStyle(Color.openText) : AnyShapeStyle(.secondary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                // WW-0088: Fotos des Teils, mit Galerie-Mehrfachwahl bis 10.
                if NewSurface.isOn { ItemPhotosCard(item: item) }
                // WW-0212: „Nach dem Übergeben“ je Börse (nur Vorschau).
                if PreviewFlag.after.isOn { AfterEditCard(item: item) }
                if NewSurface.isOn, let shareNotice {
                    QuietNoticeCard(notice: shareNotice, surfaced: true) { action in
                        if action == .openSettings { ShareFailure.openSettings() } else { self.shareNotice = nil }
                    }
                }
                // WW-0054: „liegt lange, Preis senken?“ im Teil, nur mit der neuen Oberfläche und eingeschalteter Erinnerung.
                if NewSurface.isOn, let notice = QuietNotice.stale(of: item, wanted: staleReminder, showPrice: showPrice, withAction: false) {
                    QuietNoticeCard(notice: notice, surfaced: true, announces: false, onAction: { _ in })
                }
                // WW-0277 (Video 10.12., C8–C10, C13): Börsen jetzt am Anfang: Häkchen, „Angebot erstellen“ und darunter die
                // Inserate je Börse mit Korrigieren und „Veröffentlichen“ (nur neue Oberfläche).
                if Video12Offer.isOn, item.analysis != nil, item.stage < .sold {
                    OfferCreateCard(item: item)
                    OfferListSection(items: [item])
                }
                if let analysis = item.analysis {
                    // WW-0277 (C12): „Dein Inserat“ mit Ändern/Kopieren je Feld im Archiv (`singleSteps`).
                    if !Video12Archive.hides(.singleSteps) {
                    ListingCheckCard(
                        analysis: analysis,
                        price: price,
                        priceHint: false,
                        canCorrect: false,
                        confirmed: $confirmed,
                        platform: $platform,
                        edits: $edits,
                        onChange: {},
                        shipping: $item.shippingSelection,
                        parcelSuggestion: Selling.suggestedParcel(for: analysis, profile: Selling.shipping),
                        priceKind: Selling.inseratPriceKind(of: item, showPrice: showPrice),
                        titleOverride: NewSurface.isOn ? StackItemEdit.customTitle(of: item) : nil,
                        dimensionsLine: NewSurface.isOn ? ItemDimensions.line(of: item) : nil,
                        onCopied: {
                            // Die Karte hat gerade den Text dieses Teils kopiert: merken, wem er gehört.
                            HandoverClipboard.noteCopied(owner: clipboardOwner)
                            markReady()
                        }
                    )
                    .id("listing")
                    }
                    // WW-0041: Titel, Preisart und Kategorie nachträglich ändern, ohne neue Auswertung; nur mit der neuen Oberfläche.
                    if NewSurface.isOn {
                        StackItemEditCard(item: item, analysis: analysis, platform: platform, confirmed: $confirmed, showPrice: showPrice)
                    }
                    // WW-0012: feste Antwort-Bausteine für Käufer, nur mit der neuen Oberfläche; Preis nur der gewählte.
                    // WW-0260 (N-4, nur Vorschau): nicht mehr nach dem Verkauf („Ja, das Teil ist noch da“ stimmt dann nicht).
                    // WW-0277 (C12): im Archiv (`replies`).
                    if NewSurface.isOn, SaleHonest.showsReplies(stage: item.stage, on: PreviewFlag.after.isOn) {
                        if !Video12Archive.hides(.replies) { repliesCard(analysis) }
                    }
                    if item.stage < .listed {
                        if showPrice { priceCard(analysis) }
                        // WW-0277 (C12): Teilen für eine Plattform Schritt für Schritt im Archiv (`singleSteps`). „Ist online“
                        // bleibt erreichbar: eigene Karte, sobald das Inserat übergeben ist.
                        if !Video12Archive.hides(.singleSteps) {
                            handoverSection(analysis)
                        } else if item.listingReadyAt != nil {
                            onlineCard
                        }
                    }
                    // WW-0071: je gewählter Börse Feld für Feld kopieren und die Börse öffnen; nur mit der neuen Oberfläche.
                    // WW-0277 (C12): Börsen-Wahl am Ende im Archiv (`boerseChoiceEnd`); sie steht jetzt oben.
                    if NewSurface.isOn, item.stage < .sold, !Video12Archive.hides(.boerseChoiceEnd) {
                        BoerseAssistantCard(item: item, confirmed: confirmed, edits: edits, editsOwner: stateOwner)
                    }
                }
                // WW-0277 (C12): ab Werk nur ein Knopf „Weiter fotografieren“ am Ende; die Gruppe „Als Nächstes“ im Archiv.
                if Video12Archive.hides(.nextUp) {
                    Button {
                        // Derselbe Weg wie der Mittelknopf der Menüleiste (Kamera über der aktuellen Ansicht).
                        core.wantsImmediateScan = true
                    } label: {
                        Label(T("stack.keepScanning"), systemImage: "camera")
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }
                    .planSecondaryButton()
                    .accessibilityIdentifier("keepScanning")
                } else {
                // Leitfaden Frage 14: eine Haupttaste (Teilen) und darunter eine ruhige Gruppe „Als Nächstes“ statt heller Tasten.
                Card(padding: 16) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(T("stack.nextUp")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .accessibilityAddTraits(.isHeader)
                        // Nach Speichern oder Übergabe: gleich weiter zum nächsten offenen Teil oder zur Kamera.
                        if item.listingReadyAt != nil { NextUpCard(current: item, framed: false) }
                        // Leitfaden Frage 10: Plattform, Versand und Tempo dieses Teils für das nächste Foto übernehmen.
                        Button {
                            Haptics.tick()
                            RepeatStore.pending = RepeatTemplate.make(title: Selling.safeTitle(of: item), marketplace: platform.rawValue,
                                                                     shipping: item.shippingSelection, strategy: item.strategy)
                            core.wantsImmediateScan = true
                        } label: {
                            QuietRowLabel(title: T("repeat.button"), systemImage: "plus.square.on.square")
                        }
                        .buttonStyle(.plain)
                        .accessibilityHint(T("repeat.hint"))
                        NavigationLink(value: ItemStep.plan(item, sell: false)) {
                            QuietRowLabel(title: T("stack.plan"), systemImage: "list.bullet.clipboard")
                        }
                        .buttonStyle(.plain)
                        // Kaskaden-Prinzip (Messlatte Nr. 41c): Die Tiefe kündigt ihren Inhalt an.
                        Text(T("stack.plan.purpose")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                }
            }
            .padding(.horizontal, 16)
            // Luft am Ende, damit der letzte Knopf frei über der Menüleiste steht (Design-Prüfung Punkt 2).
            .padding(.bottom, 24)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            // Nur für Belegbilder (`-shotStackItem YES`): zur Preiswahl scrollen, mit `-shotStackScroll handover` zur Übergabe.
            if UserDefaults.standard.bool(forKey: "shotStackItem") {
                let target = UserDefaults.standard.string(forKey: "shotStackScroll") ?? "price"
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(target, anchor: .center) }
            } else if let target = TaskShots.itemScroll {
                // Bildfolgen echter Aufgaben: zur Übergabe mit „Ist das Inserat online?“.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(target, anchor: .center) }
            }
        }
        }
        .pageGround()
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.visible, for: .navigationBar)
        .solidTopEdge()
        }
        }
        .onAppear {
            resetIfOtherItem()
            platform = Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: item.marketplace)
            // W-12: Liegt noch ein Text des vorigen Teils in der Zwischenablage, wird sie geleert.
            HandoverClipboard.enter(owner: clipboardOwner)
            // Was der Verkäufer an diesem Teil schon bestätigt hat, bleibt bestätigt (auch einzeln angetippte unsichere Angaben).
            var known = item.confirmedFacts
            if item.listingReadyAt != nil, let analysis = item.analysis {
                known = Selling.bulkConfirm(analysis, alreadyConfirmed: known)
            }
            confirmed = known
        }
        .onChange(of: confirmed) { _, now in
            guard item.confirmedFacts != now else { return }
            item.confirmedFacts = now
            context.keep()
        }
        // Auf einer Unterseite (`StackItemPage`) geändert: hier übernehmen, sonst schriebe die nächste Antwort den alten Stand zurück.
        .onChange(of: item.confirmedFacts) { _, now in
            if confirmed != now { confirmed = now }
        }
        // W-12: Andere Plattform heißt anderer Text. Ein offener Teilen-Inhalt und ein kopierter Text der alten Plattform gelten nicht mehr.
        .onChange(of: platform) { _, _ in
            shareItems = nil
            HandoverClipboard.enter(owner: clipboardOwner)
        }
        .onChange(of: item.id) { _, _ in
            resetIfOtherItem()
            HandoverClipboard.enter(owner: clipboardOwner)
        }
        .sheet(isPresented: $showBoerseSetup, onDismiss: {
            // WW-0070: Erst nach dem Schließen teilen, sonst kollidieren die zwei Blätter. Abbrechen teilt nicht.
            if boerseSetupFinished, let analysis = item.analysis {
                boerseSetupFinished = false
                handOver(analysis)
            }
            boerseSetupFinished = false
        }) {
            NavigationStack {
                BoerseSetupView(onFinish: { boerseSetupFinished = true; showBoerseSetup = false },
                                onCancel: { showBoerseSetup = false })
            }
            .presentationDetents([.large]).solidSheet()
        }
        .sheet(isPresented: Binding(get: { shareItems != nil }, set: { if !$0 { shareItems = nil } })) {
            if let shareItems {
                ShareSheet(items: shareItems) { completed in shareClosed(completed: completed) }
                    .presentationDetents([.medium, .large]).solidSheet()
            }
        }
    }

    // MARK: Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026)

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(ItemSteps.self) private var steps: ItemSteps?
    /// Unterseiten liegen als Schritte im Pfad des Stapels, nicht auf dieser schon geöffneten Seite.
    private var route: Binding<DraftRoute?> {
        Binding(get: { nil }, set: { if let page = $0 { steps?.open(.page(item, page)) } })
    }
    @State private var deselected: Set<BoardCell> = []
    /// Weitere Börsen, die der Nutzer hier antippt („Auch einstellen bei“); anfangs keine.
    @State private var also: Set<Boerse.ID> = []
    @State private var publishing: PublishRun?
    @State private var completing: MissingRun?
    @State private var showsRetake = false
    @State private var confirmDelete = false
    @Environment(\.dismiss) private var dismiss
    @AppStorage(BoerseSetup.chosenKey) private var chosenRaw = ""
    @AppStorage(Video12Offer.checkedKey) private var checkedRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    private var usesBold: Bool { LookVariant.shown(lookRaw) == .bold }

    private func openPlan(sell: Bool) { steps?.open(.plan(item, sell: sell)) }

    /// Neue Seite ab Werk. Holt der Inhaber im Archiv (oder in der Vorschau) einen der alten Abschnitte zurück, erscheint die
    /// Seite, zu der er gehört.
    private var usesShowcase: Bool {
        let old: [Video12Archive.Item] = [.singleSteps, .nextUp, .boerseChoiceEnd, .replies]
        return NewSurface.isOn && !PreviewFlag.after.isOn && old.allSatisfy { Video12Archive.hides($0) }
    }

    private func showcasePage(_ analysis: ResaleAnalysis) -> some View {
        Group {
            if usesBold { boldDraft(analysis) } else { classicDraft(analysis) }
        }
        .onAppear {
            // Nur für Belegbilder (`-shotRoute price`): Unterseite gleich öffnen.
            if let shot = UserDefaults.standard.string(forKey: "shotRoute").flatMap(DraftRoute.init(rawValue:)) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { route.wrappedValue = shot }
            }
            // Nur für Belegbilder (`-shotAlso YES`): eine weitere Börse ist schon angehakt.
            if UserDefaults.standard.bool(forKey: "shotAlso"), let first = newMarkets.first { also = [first] }
        }
        .sheet(item: $publishing) { run in OfferPublishSheet(queue: run.cells, items: [item]) }
        .sheet(item: $completing, onDismiss: { confirmed = item.confirmedFacts }) { MissingSheet(items: [item], run: $0) }
        .fullScreenCover(isPresented: $showsRetake) {
            RetakeCamera { image in replaceMainPhoto(image) }.ignoresSafeArea()
        }
        .confirmationDialog(T("plan.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("plan.delete"), role: .destructive) {
                ResultDrafts.forget(item: item.id)
                Selling.cancelStaleReminder(for: item.id)
                CutoutStore.shared.forget(item.id)
                context.delete(item)
                context.keep()
                dismiss()
            }
        }
    }

    private func classicDraft(_ analysis: ResaleAnalysis) -> some View {
        let cells = Video12Offer.cells(items: [item])
        let online = Video12Offer.isOnlineSomewhere(item)
        // Gibt es schon Inserate, fragt „Fehlendes ergänzen“; davor steht die nächste Frage hier.
        let asksHere = firstTime
        let asks = asksHere ? DraftAsk.list(createQuestions, analysis: analysis, confirmed: item.confirmedFacts) : []
        let rows = showcaseRows(analysis, asks: asks)
        return DraftPage(
            photo: item.showcasePhoto, photos: item.scanPhotos.isEmpty ? [item.photo].compactMap { $0 } : item.scanPhotos,
            title: Selling.safeTitle(of: item), subtitle: DraftText.subtitle(analysis, confirmed: item.confirmedFacts),
            price: showcaseCorner(analysis, online: online), shape: ItemShape.of(analysis),
            missing: asksHere ? MissingField.of(analysis, facts: item.confirmedFacts, dimensions: ItemDimensions.line(of: item)) : nil,
            rows: rows, closes: false, onClose: { dismiss() },
            onRetake: { retake() },
            asks: asks, onAsk: { createOffers(createMarkets, first: $0) },
            onSize: { takeSize($0, analysis) },
            onWorks: { confirmed = ItemFunction.set($0, in: confirmed) }, route: route, ownsPages: false,
            menu: { showcaseMenu },
            head: {
                let left = MissingFlow.open(item, deselected: deselected, showPrice: showPrice).map(\.field)
                if item.stage.isSold {
                    Text(WareLine.soldText(item)).font(.subheadline).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
                } else {
                    MissingNamesLine(fields: left, part: MissingFlow.categoryPart(item), quiet: firstTime)
                    // FM1: Neu auswerten geht hier nicht mehr (die Fotos der Aufnahme hat nur der Ablauf im Kern), darum nur der Hinweis.
                    if Revaluation.hint(analysis) != nil, Revaluation.concerns(item, showPrice: showPrice) {
                        RevalueNote(analysis: analysis).padding(.top, 6)
                    }
                }
            },
            markets: { if item.stage < .sold { showcaseMarkets(cells) } },
            notes: { showcaseNotes(cells) },
            destination: { _ in EmptyView() },
            bottom: { showcaseButton })
    }

    private func retake() {
        if RetakeCamera.isAvailable { showsRetake = true } else { route.wrappedValue = .photos }
    }

    /// `nil`: bewusst ohne Größe.
    private func takeSize(_ size: String?, _ analysis: ResaleAnalysis) {
        if let size {
            item.analysisData = try? JSONEncoder().encode(PriceStep.withSize(analysis, size: size))
            confirmed.remove(FactPick.noneID(.size))
        } else {
            confirmed.insert(FactPick.noneID(.size))
        }
        context.keep()
    }

    // MARK: Neue Gestaltung zum Testen (`LookVariant.bold`)

    /// Preis noch nicht entschieden (auch: nur vorgeschlagen).
    private var priceOpen: Bool { showPrice && Selling.stackPrice(of: item) == nil && !Video12Offer.leavesPriceOut(item) }

    /// Es gibt noch etwas zu teilen; sonst zeigt die Seite den Stand und seinen Knopf.
    private var sharesHere: Bool {
        guard item.stage < .sold else { return false }
        return !createMarkets.isEmpty || !openOffers.isEmpty || firstTime
    }

    private func boldDraft(_ analysis: ResaleAnalysis) -> some View {
        let cells = Video12Offer.cells(items: [item])
        let shares = sharesHere
        let questions: [MissingQuestion] = shares ? boldQuestions(analysis) : []
        let asks = DraftAsk.list(questions, analysis: analysis, confirmed: item.confirmedFacts)
        let missing: MissingField? = item.stage.isSold ? nil
            : MissingField.of(analysis, facts: item.confirmedFacts, dimensions: ItemDimensions.line(of: item))
        let suggestion = Video12Offer.suggestedPrice(of: item, showPrice: showPrice).map { Money.exact($0, currency: analysis.price.normalized.currency) }
        let photos = item.scanPhotos.isEmpty ? [item.photo].compactMap { $0 } : item.scanPhotos
        return BoldDraftPage(
            picture: { size, onWeakness in CutoutPicture(item: item, photo: item.showcasePhoto, box: size, onWeakness: onWeakness) },
            photos: photos, title: Selling.safeTitle(of: item),
            focus: shares ? boldFocus(analysis, missing: missing, asks: asks) : .state(boldState),
            analysis: analysis, confirmed: item.confirmedFacts, price: boldPrice(analysis), suggestion: suggestion,
            missing: missing, asks: asks, rows: boldRows(photos: photos.count, asks: asks), sold: item.stage.isSold,
            closes: false, onClose: { dismiss() }, onRetake: { retake() },
            onAsk: { ask($0) }, onSize: { takeSize($0, analysis) },
            onWorks: { confirmed = ItemFunction.set($0, in: confirmed) },
            onGrade: { grade in
                item.analysisData = try? JSONEncoder().encode(FactPick.withCondition(analysis, grade: grade))
                confirmed.insert(FactPick.Field.condition.rawValue)
                context.keep()
            },
            onBrand: { confirmed.insert($0 ? FactPick.Field.brand.rawValue : FactPick.noneID(.brand)) },
            onPrice: { takesSuggestion in
                if takesSuggestion {
                    Video12Offer.takeSuggestedPrice(item, showPrice: showPrice)
                } else {
                    PriceStep.apply(PriceStep.withoutPrice(), to: item)
                }
                context.keep()
            },
            share: shares ? boldShare(analysis, asks: asks) : nil, route: route, ownsPages: false,
            menu: { showcaseMenu },
            head: { boldHead(analysis) },
            markets: { if item.stage < .sold { showcaseMarkets(cells) } },
            notes: AnyView(showcaseNotes(cells)),
            destination: { _ in EmptyView() },
            bottom: { showcaseButton })
    }

    @ViewBuilder
    private func boldHead(_ analysis: ResaleAnalysis) -> some View {
        if item.stage.isSold {
            Text(WareLine.soldText(item)).font(.subheadline).foregroundStyle(Color.quietText).fixedSize(horizontal: false, vertical: true)
        } else if Revaluation.hint(analysis) != nil, Revaluation.concerns(item, showPrice: showPrice) {
            RevalueNote(analysis: analysis).padding(.top, 6)
        }
    }

    private func boldFocus(_ analysis: ResaleAnalysis, missing: MissingField?, asks: [DraftAsk]) -> DraftFocus {
        BoldDraftRule.focus(missing: missing, sizes: SizeChoice.sizes(for: analysis, confirmed: item.confirmedFacts),
                            conditionUnsure: BoldDraftRule.conditionUnsure(analysis, confirmed: item.confirmedFacts),
                            brand: BoldDraftRule.unsureBrand(analysis, confirmed: item.confirmedFacts), priceOpen: priceOpen, asks: asks)
    }

    private var boldState: String {
        if item.stage.isSold { return T("stack.filter.sold") }
        if item.stage == .listed || Video12Offer.isOnlineSomewhere(item) { return T("stack.filter.online") }
        return Video12Offer.resumable(item).isEmpty ? T("online.title") : T("show.state.started")
    }

    /// Dasselbe wie in der bisherigen Ecke, dazu das bewusste „Ohne Preis“.
    private func boldPrice(_ analysis: ResaleAnalysis) -> DraftPrice? {
        if showPrice, !item.stage.isSold, Selling.stackPrice(of: item) == nil, Video12Offer.leavesPriceOut(item) {
            let kind = Selling.inseratPriceKind(of: item, showPrice: showPrice)
            return DraftPrice(amount: T(kind == .giveaway ? "price.kind.giveaway" : "show.price.none"), note: nil)
        }
        return showcaseCorner(analysis, online: Video12Offer.isOnlineSomewhere(item))
    }

    private func boldRows(photos: Int, asks: [DraftAsk]) -> [DraftRow] {
        var rows: [DraftRow] = []
        if item.stage < .sold, !asks.contains(where: { $0.field == .shipping || $0.field == .parcelSize }) {
            rows.append(DraftRow(route: .shipping, title: T("boerse.field.shipping"),
                                 value: item.shippingSelection.size == .unset ? "" : item.shippingSelection.size.title, open: false))
        }
        rows.append(DraftRow(route: .photos, title: T("boerse.field.photos"), value: String(photos), open: false))
        return rows
    }

    /// Was den Inseraten fehlt, die der Knopf teilt. Ein nur vorgeschlagener Preis zählt als fehlend.
    private func boldQuestions(_ analysis: ResaleAnalysis) -> [MissingQuestion] {
        let decision = PriceDecision(askingPrice: item.askingPrice, origin: item.origin, kind: item.priceKind)
        let fresh = MissingFlow.questionsBefore(analysis, confirmed: item.confirmedFacts, shipping: item.shippingSelection, decision: decision,
                                                boersen: createMarkets, showPrice: showPrice)
        let open = MissingFlow.questions(openOffers, items: [item], showPrice: showPrice)
        return open + fresh.filter { question in !open.contains { $0.field == question.field } }
    }

    private func boldShare(_ analysis: ResaleAnalysis, asks: [DraftAsk]) -> BoldShare {
        let priced = Selling.stackPrice(of: item) != nil && showPrice
        let giveaway = Selling.inseratPriceKind(of: item, showPrice: showPrice) == .giveaway
        let known = requiredConfirmed(analysis)
        let sizeOpen = Selling.needsSize(analysis) && !Selling.backing(analysis, confirmed: item.confirmedFacts).size
        return BoldShare(title: PriceStep.handoverTitle(hasPrice: priced || giveaway, needsConfirm: !known),
                         enabled: !createMarkets.isEmpty || !openOffers.isEmpty,
                         confirms: known ? nil : Selling.bulkSummary(analysis),
                         gaps: BoldDraftRule.gaps(asks: asks, sizeOpen: sizeOpen, priceOpen: showPrice && !priced && !giveaway),
                         action: { shareBold(analysis) })
    }

    /// Bestätigt die sicheren Angaben und teilt an die gewählten Börsen. Ein nur vorgeschlagener Preis bleibt draußen, wie der Knopf sagt.
    private func shareBold(_ analysis: ResaleAnalysis) {
        let markets = createMarkets
        guard !markets.isEmpty || !openOffers.isEmpty else { return }
        Haptics.tick()
        let all = Selling.bulkConfirm(analysis, alreadyConfirmed: confirmed)
        confirmed = all
        item.confirmedFacts = all
        if priceOpen { Selling.handOverWithoutPrice(item) }
        if !markets.isEmpty { Video12Offer.create(on: item, boersen: markets, now: .now) }
        also = []
        context.keep()
        publishOffers()
    }

    /// Eine Frage aus der Liste gleich beantworten.
    private func ask(_ field: BoerseField) {
        if field == .price { return route.wrappedValue = .price }
        if createMarkets.isEmpty { completing = MissingRun(cells: openOffers, first: field) } else { createOffers(createMarkets, first: field) }
    }

    /// Betrag in der Ecke: Erlös, eigener Preis, Vorschlag oder „– €“; ohne Preisanzeige nur, was der Verkäufer selbst eingetragen hat.
    private func showcaseCorner(_ analysis: ResaleAnalysis, online: Bool) -> DraftPrice? {
        let currency = analysis.price.normalized.currency
        if item.stage.isSold {
            return item.soldPrice > 0 ? DraftPrice(amount: Money.exact(item.soldPrice, currency: currency), note: nil, editable: false, sold: true) : nil
        }
        let kind = Selling.inseratPriceKind(of: item, showPrice: showPrice)
        if let own = Selling.stackPrice(of: item) {
            return .of(Money.exact(own.price, currency: currency), suggested: false, kind: kind, online: online || item.stage >= .listed)
        }
        if let suggested = Video12Offer.suggestedPrice(of: item, showPrice: showPrice) {
            return .of(Money.exact(suggested, currency: currency), suggested: true, kind: kind, online: false)
        }
        return showPrice && item.stage < .listed ? .open(currency: currency) : nil
    }

    private func showcaseRows(_ analysis: ResaleAnalysis, asks: [DraftAsk]) -> [DraftRow] {
        let known = Selling.requiredFacts(analysis).allSatisfy { item.confirmedFacts.contains($0.id) }
        let photos = max(item.scanPhotos.count, item.photo == nil ? 0 : 1)
        // Was fehlt, steht als Frage und Liste oder je Börse da; hier nur, ob vorhandene Angaben noch unbestätigt sind (Q3).
        let told = !asks.isEmpty || !MissingFlow.open(item, deselected: deselected, showPrice: showPrice).isEmpty
        var rows = [DraftRow.facts(told: told, confirmed: known, published: item.stage >= .listed)]
        if item.stage < .sold, !asks.contains(where: { $0.field == .shipping || $0.field == .parcelSize }) {
            rows.append(DraftRow(route: .shipping, title: T("boerse.field.shipping"),
                                 value: item.shippingSelection.size == .unset ? "" : item.shippingSelection.size.title, open: false))
        }
        rows.append(DraftRow(route: .photos, title: T("boerse.field.photos"), value: String(photos), open: false))
        return rows
    }

    /// Erst die Wahl der Börsen; gibt es Inserate, ihre Zeilen und darunter, wo es noch hin kann.
    @ViewBuilder
    private func showcaseMarkets(_ cells: [BoardCell]) -> some View {
        if firstTime {
            MarketsRow(markets: newMarkets, isOn: { checkedMarkets.contains($0) }) { id in
                checkedRaw = Video12Offer.raw(Video12Offer.toggled(checkedMarkets, id))
            }
        } else if cells.isEmpty {
            alsoMarkets.padding(.top, 18).padding(.bottom, 12)
        } else {
            OfferRows(item: item, showPrice: showPrice, deselected: $deselected, lastLine: true, isStrong: usesBold,
                      onOnline: { markListed(item, on: $0, context: context) }, onNotOnline: { markNotOnline(item, on: $0, context: context) },
                      onResume: { publishing = PublishRun(cells: [$0]) })
                .padding(.top, 11)
            if offerAction != .complete { alsoMarkets.padding(.top, 16).padding(.bottom, 12) }
        }
    }

    @ViewBuilder
    private var alsoMarkets: some View {
        if !newMarkets.isEmpty {
            MarketChips(title: T("show.also"), markets: newMarkets, isOn: { also.contains($0) }) { id in
                if also.contains(id) { also.remove(id) } else { also.insert(id) }
            }
        }
    }

    private func showcaseNotes(_ cells: [BoardCell]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            if let notice = QuietNotice.stale(of: item, wanted: staleReminder, showPrice: showPrice, withAction: false) {
                QuietNoticeCard(notice: notice, surfaced: true, announces: false, onAction: { _ in })
            }
            if item.stage < .sold, !cells.isEmpty, offerAction == .complete { alsoMarkets }
            if typeSize.isAccessibilitySize, !usesBold { AnywayButton(action: offerAction) { publishOffers() } }
        }
    }

    private var checkedMarkets: [Boerse.ID] {
        let _ = chosenRaw
        return Video12Offer.checked(chosen: BoerseSetup.load().chosen, stored: checkedRaw)
    }
    /// Gewählte Börsen, für die es noch kein Inserat gibt.
    private var newMarkets: [Boerse.ID] {
        let have = Set(Video12Offer.cells(items: [item]).map(\.boerse))
        return BoerseSetup.load().chosen.filter { !have.contains($0) && !item.isAlreadyOn($0) }
    }
    /// Wo jetzt ein Inserat entstehen soll: beim ersten Mal die gemerkte Wahl, danach nur, was der Nutzer hier antippt.
    private var createMarkets: [Boerse.ID] {
        newMarkets.filter { firstTime ? checkedMarkets.contains($0) : also.contains($0) }
    }
    private var firstTime: Bool { MissingFlow.startsFresh(item) }

    /// Was den neuen Inseraten nach dem Anlegen fehlen würde.
    private var createQuestions: [MissingQuestion] { MissingFlow.before(item, boersen: createMarkets, showPrice: showPrice) }

    /// Welche Knöpfe unten stehen (reine Regel, testbar): höchstens ein schwarzer und ein ruhiger.
    enum MainStep: Equatable {
        case ship, scan, create, complete, publish, resume, sell, markOnline
    }

    /// `create`: neue Börsen angehakt; `open`: vorbereitete Inserate; `waiting`: begonnene.
    static func mainStep(stage: SaleStage, create: Bool, action: OfferAction, waiting: Int, ready: Bool) -> MainStep {
        if stage == .sold { return .ship }
        if stage == .done { return .scan }
        // Eine weitere Börse angehakt: Das gilt in jedem Stand vor dem Verkauf, auch wenn das Teil schon online ist (H2).
        if create { return .create }
        if action != .nothing { return action == .complete ? .complete : .publish }
        if waiting > 0 { return .resume }
        if stage == .listed { return .sell }
        return ready ? .markOnline : .create
    }

    @ViewBuilder
    private var showcaseButton: some View {
        let create = createMarkets
        let waiting = Video12Offer.publishOrder(Video12Offer.resumable(item))
        let step = Self.mainStep(stage: item.stage, create: !create.isEmpty, action: offerAction, waiting: waiting.count, ready: item.listingReadyAt != nil)
        switch step {
        case .ship: Button { openPlan(sell: false) } label: { ButtonText(T("stack.task.ship")) }.buttonStyle(SurfacePrimaryButtonStyle())
        case .scan: Button { core.wantsImmediateScan = true } label: { ButtonText(T("stack.keepScanning")) }.buttonStyle(SurfaceSecondaryButtonStyle())
        case .create:
            CreateButton(missing: createQuestions.count) { createOffers(create) }.disabled(create.isEmpty)
            if item.stage == .listed { sellButton.buttonStyle(QuietTextButtonStyle()) }
        case .complete, .publish:
            // Ein nur vorgeschlagener Preis zählt als fehlend; „Fehlendes ergänzen“ zeigt ihn vorbelegt.
            OfferButtons(action: offerAction, onComplete: { completing = MissingRun(cells: openOffers) }, onPublish: { publishOffers() })
        case .resume:
            ResumeButton(cells: waiting) { publishing = PublishRun(cells: waiting) }
            if item.stage == .listed { sellButton.buttonStyle(QuietTextButtonStyle()) }
        case .sell: sellButton.buttonStyle(SurfacePrimaryButtonStyle())
        case .markOnline: Button { markOnline(item, context: context) } label: { ButtonText(T("online.yes")) }.buttonStyle(SurfacePrimaryButtonStyle())
        }
    }

    private var sellButton: some View {
        Button { openPlan(sell: true) } label: { ButtonText(T("plan.s3.action"), short: T("ads.fill")) }.accessibilityIdentifier("sellItem")
    }

    /// Angehakte, noch offene Inserate und was der Hauptknopf mit ihnen tut.
    private var openOffers: [BoardCell] { Video12Offer.openCells(item, deselected: deselected) }
    private var offerAction: OfferAction { OfferAction.of(openOffers, items: [item], showPrice: showPrice) }
    private func publishOffers() { publishing = PublishRun(cells: Video12Offer.publishOrder(openOffers)) }

    /// `first`: die Frage, die der Nutzer in der Liste angetippt hat.
    private func createOffers(_ boersen: [Boerse.ID], first: BoerseField? = nil) {
        guard !boersen.isEmpty else { return }
        Haptics.tick()
        // Neue Gestaltung: Der Vorschlag wird nur mit einem eigenen Tipp zum Preis.
        if !usesBold { Video12Offer.takeSuggestedPrice(item, showPrice: showPrice) }
        let cells = Video12Offer.create(on: item, boersen: boersen, now: .now)
        also = []
        context.keep()
        Announce.say(T("ww277.offer.created", cells.count))
        // Fehlt noch etwas, gleich zur ersten Frage, ohne Zwischenhalt.
        if MissingFlow.count(cells, items: [item], showPrice: showPrice) > 0 { completing = MissingRun(cells: cells, first: first) }
    }

    @ViewBuilder
    private var showcaseMenu: some View {
        // „Als verkauft eintragen“ fehlt unten, solange dort etwas anderes ansteht (z. B. nach „Doch nicht online“). Das Blatt ändert den
        // Stand erst mit „Verkauft“; Abbrechen lässt ihn, wie er war (P3).
        if item.stage < .listed, item.listingReadyAt != nil {
            Button { openPlan(sell: true) } label: { Label(T("plan.s3.action"), systemImage: "banknote") }
                .accessibilityIdentifier("sellFromMenu")
        } else if item.stage == .listed, offerAction != .nothing {
            Button { openPlan(sell: true) } label: { Label(T("plan.s3.action"), systemImage: "banknote") }
                .accessibilityIdentifier("sellFromMenu")
        }
        Button { openPlan(sell: false) } label: { Label(T("stack.plan"), systemImage: "list.bullet.clipboard") }
        Button {
            RepeatStore.pending = RepeatTemplate.make(title: Selling.safeTitle(of: item), marketplace: platform.rawValue,
                                                     shipping: item.shippingSelection, strategy: item.strategy)
            core.wantsImmediateScan = true
        } label: { Label(T("repeat.button"), systemImage: "plus.square.on.square") }
        Button { core.wantsImmediateScan = true } label: { Label(T("stack.keepScanning"), systemImage: "camera") }
            .accessibilityIdentifier("keepScanning")
        // Selten: außerhalb von Etikami eingestellt. Wartet ein begonnenes Inserat, gibt es dafür „Ja“ in seiner Zeile (G2).
        if item.stage < .listed, Video12Offer.resumable(item).isEmpty {
            Button { markOnline(item, context: context) } label: { Label(T("show.menu.online"), systemImage: "megaphone") }
                .accessibilityIdentifier("alreadyOnline")
        }
        Button(role: .destructive) { confirmDelete = true } label: { Label(T("plan.delete"), systemImage: "trash") }
    }

    /// Neues Hauptfoto; die alten Fotos bleiben dahinter, Zuschnitt und freigestelltes Bild gehörten zum alten.
    private func replaceMainPhoto(_ image: UIImage) {
        let old = item.scanPhotos.isEmpty ? [item.photo].compactMap { $0 } : item.scanPhotos
        item.scanPhotos = Array((ItemPhotos.stored(from: [image]) + old).prefix(ItemPhotos.maxPhotos))
        item.photo = ImagePrep.thumbnailJPEG(image)
        item.croppedPhoto = nil
        item.useStudioPhoto = false
        context.keep()
    }

    // MARK: Preis: eine bewusste Wahl (Astra 4, E5)

    private func priceCard(_ analysis: ResaleAnalysis) -> some View {
        let currency = analysis.price.normalized.currency
        let own = Selling.stackPrice(of: item)
        return Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("plan.listing.price")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                if let own, !editingPrice {
                    LargeTypeRow(alignment: .firstTextBaseline) {  // WW-0154
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Money.exact(own.price, currency: currency))
                                .textRole(.figure)
                            Text(item.origin.label).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 8)
                        TextButton(T("stackitem.price.change")) {
                            priceText = ""
                            editingPrice = true
                        }
                        .accessibilityLabel(T("plan.listing.price") + ": " + T("stackitem.price.change"))
                    }
                    // W-A2: Einstellpreis und Spielraum zum Handeln, nur aus dem eigenen Preis.
                    if let haggle = Selling.haggleText(ownPrice: own.price, currency: currency) {
                        Text(haggle).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    // Vor der Wahl keine einzelne Zahl: die Orientierung nur als Spanne mit „etwa“ und Herkunft (Nr. 38).
                    Text(openPriceLine(analysis))
                        .font(theme.font(.body, weight: .semibold))
                        .foregroundStyle(Selling.priceUnconfirmed(item) ? AnyShapeStyle(Color.openText) : AnyShapeStyle(.primary))
                        .fixedSize(horizontal: false, vertical: true)
                    if let middle = Selling.orientationPrice(analysis) {
                        Button {
                            setPrice(middle, origin: .chosen)
                        } label: {
                            Text(T("stackitem.price.choose", Money.format(middle, currency: currency)))
                                .font(theme.font(.body, weight: .semibold))
                                .multilineTextAlignment(.center)
                                .frame(maxWidth: .infinity, minHeight: 32)
                        }
                        .buttonStyle(.bordered)
                        .tint(theme.link)
                    }
                    LargeTypeRow {  // WW-0154
                        // WW-0159: Währung bleibt bei größter Schrift am Feld.
                        HStack(spacing: 8) {
                            TextField(T("stackitem.price.own"), text: $priceText)
                                .keyboardType(.decimalPad)
                                .font(theme.font(.body, weight: .semibold))
                                .focused($priceFocused)
                                // Dasselbe ruhige Feld wie im Ergebnis, ohne Rahmen.
                                .padding(.horizontal, 12).padding(.vertical, 12)
                                .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                                .accessibilityLabel(T("stackitem.price.own"))
                            Text(Selling.symbol(for: currency)).font(theme.font(.body)).foregroundStyle(Color.quietText)
                        }
                        TextButton(T("stackitem.price.apply")) {
                            if let value = Selling.parsePrice(priceText) { setPrice(value, origin: .own) }
                        }
                        .disabled(Selling.parsePrice(priceText) == nil)
                    }
                    Text(T("stackitem.price.optional", platform.name)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .id("price")
    }

    private func openPriceLine(_ analysis: ResaleAnalysis) -> String {
        if item.priceOrigin == PriceOrigin.none.rawValue { return PriceOrigin.none.label }
        let range = Selling.orientationRangeText(analysis).map { T("stackitem.price.orientation", $0) }
        return [T("stackitem.price.open"), range].compactMap { $0 }.joined(separator: " ")
    }

    /// Eigener Preis oder bewusst gewählte Mitte der Orientierung: ab jetzt bestätigt, zählt in Inserat, „Dir bleiben“ und Summe.
    private func setPrice(_ value: Double, origin: PriceOrigin) {
        Haptics.tick()
        item.takePrice(value, origin: origin)
        editingPrice = false
        priceFocused = false
        priceText = ""
        context.keep()
    }

    // MARK: Übergabe je Plattform am Teil (Astra 4, E1)

    @ViewBuilder
    private func handoverSection(_ analysis: ResaleAnalysis) -> some View {
        let ready = requiredConfirmed(analysis)
        let withoutPrice = showPrice && price == nil
        let current = payload(confirmed: confirmed)
        let gaps = current?.gaps ?? []
        // W-13: übergeben, Preis nicht mehr offen, aber der gewählten Plattform fehlt noch eine Pflichtangabe.
        let waiting = item.listingReadyAt != nil && !(showPrice && Selling.priceUnconfirmed(item)) && !gaps.isEmpty
        VStack(alignment: .leading, spacing: 8) {
            // W-13: Was der Plattform fehlt, wird vor der Übergabe benannt und nicht erfunden.
            if !gaps.isEmpty, !waiting {
                Label(T("stackitem.gap.before", platform.name, Selling.gapText(gaps)), systemImage: "exclamationmark.circle")
                    .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // W-A9: Gibt es ein freigestelltes Bild, wählt der Verkäufer, welches Foto übergeben wird. Das Original bleibt immer.
            if item.studioPhoto != nil {
                Picker(T("photo.choice"), selection: Binding(get: { item.useStudioPhoto }, set: { value in
                    item.useStudioPhoto = value
                    context.keep()
                })) {
                    Text(T("photo.choice.original")).tag(false)
                    Text(T("photo.choice.studio")).tag(true)
                }
                .adaptiveSegments()
            }
            // DA-Z2-0013: Foto zuschneiden. Das Original bleibt gespeichert, der Zuschnitt lässt sich zurücksetzen.
            if NewSurface.isOn, let data = item.photo, let original = UIImage(data: data) {
                LargeTypeRow(spacing: 12) {  // WW-0155: bei größter Schrift untereinander, je 44 pt hoch
                    Button { showCrop = true } label: {
                        Label(T("crop.button"), systemImage: "crop").font(theme.font(.footnote))
                            .frame(minHeight: PremiumMetrics.tapTarget)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityLabel(T("crop.button.a11y"))
                    if item.croppedPhoto != nil {
                        Button {
                            item.croppedPhoto = nil
                            context.keep()
                        } label: {
                            Label(T("crop.reset"), systemImage: "arrow.uturn.backward").font(theme.font(.footnote))
                                .frame(minHeight: PremiumMetrics.tapTarget)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                Text(T(item.croppedPhoto != nil ? "crop.state.cropped" : "crop.state.original"))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                    .sheet(isPresented: $showCrop) {
                        PhotoCropView(image: original) { result in
                            item.croppedPhoto = ImagePrep.thumbnailJPEG(result)
                            context.keep()
                        }
                    }
            }
            // W-A8: Der Mangel steht im Text; das Foto davon lädt der Verkäufer bei der Plattform selbst hoch.
            let flaws = Selling.flawsText(analysis)
            if !flaws.isEmpty {
                Text(T("handover.flawPhoto", flaws, platform.name))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            // Der Knopf direkt darunter bestätigt genau das, was hier steht (sichere Angaben, Zustand mit Mängeln).
            if !ready {
                Text(T("result.handover.summary", Selling.bulkSummary(analysis)))
                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button {
                // WW-0070/0163: Beim dritten Weitergeben einmal die Börsen einrichten; vorher und danach geht es von selbst weiter.
                if BoerseSetup.needsSetup(item: item.id) {  // WW-0173: schon gezähltes Teil fragt nicht
                    showBoerseSetup = true
                } else {
                    if NewSurface.isOn { BoerseSetup.noteHandover(item: item.id) }  // WW-0166: je Teil einmal
                    handOver(analysis)
                }
            } label: {
                Label(handoverLabel(ready: ready, withoutPrice: withoutPrice), systemImage: "square.and.arrow.up")
                    .largeTypeLineLimit(3, minimumScale: 0.8).multilineTextAlignment(.center)  // WW-0154
            }
            .planPrimaryButton()
            HandoverSteps(platform: platform, title: current?.title ?? "", text: current?.text ?? "",
                          photo: current?.photo.flatMap(UIImage.init(data:)), enabled: ready && current != nil,
                          owner: clipboardOwner, onCopied: markReady)
                .id("handover")
            // „Ist online“ setzt nur der Verkäufer selbst, nie die App nach dem Teilen.
            if item.listingReadyAt != nil {
                Card(padding: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        if !waiting {
                            Text(T("online.title")).font(theme.font(.body, weight: .semibold))
                            Text(T("stackitem.online.body", platform.name)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        } else {
                            // W-13: In Wiederwert fertig, die Übergabe aber noch nicht vollständig.
                            Text(T("stackitem.atPlatform.title")).font(theme.font(.body, weight: .semibold))
                            Text(T("stackitem.atPlatform.body", platform.name, Selling.gapText(gaps)))
                                .font(theme.font(.footnote)).foregroundStyle(Color.openText)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(T("stackitem.online.body", platform.name)).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        // Schlichter Textknopf: Die eine Akzent-Taste dieser Ansicht bleibt „Inserat teilen“.
                        TextButton(T("online.yes"), systemImage: "megaphone") {
                            markOnline(item, on: platform, context: context)  // WW-0178
                        }
                    }
                }
            }
        }
    }

    /// WW-0277 (C12): „Ist das Inserat online?“ ohne die Teilen-Schritte (diese liegen im Archiv). Online setzt nur dieser Tipp.
    private var onlineCard: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("online.title")).font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                TextButton(T("online.yes"), systemImage: "megaphone") {
                    markOnline(item, context: context)
                }
            }
        }
    }

    private func handoverLabel(ready: Bool, withoutPrice: Bool) -> String {
        if withoutPrice { return T(ready ? "stackitem.handover.noPrice" : "stackitem.handover.noPrice.confirm", platform.name) }
        return T(ready ? "result.handover" : "result.handover.confirm", platform.name)
    }

    /// „Angaben stimmen, Inserat für … teilen“: zählt als Bestätigung aller sicheren Angaben (der Knopf nennt sie darüber).
    private func handOver(_ analysis: ResaleAnalysis) {
        Haptics.success()
        readyBeforeShare = item.listingReadyAt
        shareNotice = nil
        let all = Selling.bulkConfirm(analysis, alreadyConfirmed: confirmed)
        confirmed = all
        lastPlatform = platform.rawValue
        item.marketplace = platform.rawValue
        // Ohne eigenen Preis übergeben ist eine bewusste Wahl. Bei ausgeschalteter Preisanzeige bleibt der Preis unberührt.
        if showPrice { Selling.handOverWithoutPrice(item) }
        if item.listingReadyAt == nil { item.listingReadyAt = .now }
        context.keep()
        // W-12: Teilen-Inhalt und Zwischenablage jedes Mal neu aus diesem Teil; nichts wird wiederverwendet.
        guard let handover = payload(confirmed: all) else { return }
        HandoverClipboard.copy(handover.shareText, owner: handover.owner)
        var share: [Any] = [handover.shareText]
        if let photo = handover.photo.flatMap(UIImage.init(data:)) { share.insert(photo, at: 0) }
        shareItems = share
    }

    /// WW-0059: Das Teilen-Menü ist zu. Nur mit neuer Oberfläche: Nach Abbruch gilt „Inserat fertig“ wie vorher, mit ruhigem Hinweis.
    /// Der Stand des Teils (`stage`) ändert das Teilen nie.
    private func shareClosed(completed: Bool) {
        let outcome = ShareFailure.afterShare(completed: completed, wasHandedOver: true)
        guard let failure = outcome.failure else { return }
        item.listingReadyAt = ShareFailure.readyAt(previous: readyBeforeShare, current: item.listingReadyAt, completed: completed)
        context.keep()
        shareItems = nil
        shareNotice = failure.notice(platformName: platform.name)
    }

    private func markReady() {
        guard item.listingReadyAt == nil else { return }
        item.listingReadyAt = .now
        context.keep()
    }
}

/// Übergabe Schritt für Schritt am Teil, falls das Teilen-Menü nicht alles in die Ziel-App bringt:
/// Titel kopieren, Text kopieren, Foto sichern, Plattform öffnen (Astra 4, E1).
struct HandoverSteps: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let platform: ListingPlatform
    let title: String
    let text: String
    let photo: UIImage?
    /// Kopieren und Sichern erst, wenn die Angaben bestätigt sind. Öffnen geht immer.
    let enabled: Bool
    /// Zu welchem Teil und welcher Plattform Titel und Text gehören (`Selling.clipboardOwner`). Wechselt das,
    /// gelten die Haken „kopiert“ nicht mehr (W-12).
    var owner: String = ""
    /// Wird beim Kopieren von Titel oder Text aufgerufen (Zeitpunkt „Inserat fertig“ merken).
    var onCopied: () -> Void = {}

    @State private var done: Set<String> = []
    @State private var photoFailed = false
    /// WW-0059 (nur mit `NewSurface.isOn`): ruhiger Hinweis bei fehlender Plattform-App oder verweigertem Fotozugriff.
    @State private var notice: QuietNotice?

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("steps.title", platform.name)).font(theme.font(.body, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T(enabled ? "steps.body" : "steps.locked")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                step("title", label: T("steps.copyTitle"), systemImage: "textformat") {
                    HandoverClipboard.copy(title, owner: owner)
                    // Kopiert ist immer nur eines: Der Haken am Text gilt nicht mehr.
                    done.remove("text")
                    onCopied()
                    Announce.say(Announce.copiedText(field: T("plan.listing.title")))  // WW-0153
                }
                step("text", label: T("steps.copyText"), systemImage: "doc.on.doc") {
                    HandoverClipboard.copy(text, owner: owner)
                    done.remove("title")
                    onCopied()
                    Announce.say(Announce.copiedText(field: T("plan.listing.text")))  // WW-0153
                }
                if let photo, Handover.canSaveToPhotos {
                    step("photo", label: T(photoFailed ? "steps.photoFailed" : "steps.savePhoto"), systemImage: "square.and.arrow.down", marksDone: false) {
                        Task {
                            let saved = await Handover.saveToPhotos([photo])
                            if saved {
                                Haptics.success()
                                photoFailed = false
                                done.insert("photo")
                            } else {
                                Haptics.warning()
                                notice = ShareFailure.afterSaveFailed()?.notice(platformName: platform.name)
                                photoFailed = true
                            }
                        }
                    }
                }
                step("open", label: T("plan.open", platform.name), systemImage: "arrow.up.forward.app", locked: false) {
                    if NewSurface.isOn {
                        Task {
                            let opened = await PlatformOpening.openOnDevice(platform)
                            notice = opened.failure()?.notice(platformName: platform.name)
                        }
                    } else {
                        openURL(platform.sellURL)
                    }
                }
                if NewSurface.isOn, let notice {
                    QuietNoticeCard(notice: notice, surfaced: true) { action in
                        if action == .openSettings { ShareFailure.openSettings() } else { self.notice = nil }
                    }
                }
            }
        }
        // W-12: Anderes Teil, andere Plattform oder geänderter Text: Die Haken zeigen nie einen alten Stand.
        .onChange(of: owner) { _, _ in
            done = []
            photoFailed = false
        }
        .onChange(of: title) { _, _ in done.remove("title") }
        .onChange(of: text) { _, _ in done.remove("text") }
    }

    private func step(_ id: String, label: String, systemImage: String, marksDone: Bool = true, locked: Bool = true,
                      action: @escaping () -> Void) -> some View {
        let isDone = done.contains(id)
        return Button {
            Haptics.tick()
            action()
            if marksDone { done.insert(id) }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: isDone ? "checkmark.circle.fill" : systemImage)
                    .foregroundStyle(isDone ? Color.doneMark : theme.accent)
                    .frame(width: 26)
                    .accessibilityHidden(true)
                Text(label).font(theme.font(.body)).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            // Leitfaden Stufe B: jede Tippfläche mindestens 44 hoch.
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(locked && !enabled)
        .opacity(locked && !enabled ? 0.45 : 1)
        .accessibilityValue(isDone ? T("steps.done") : "")
    }
}

/// Unterseite eines Teils (Preis, Angaben, Versand, Fotos). Steht für sich im Pfad (`ItemStep.page`) und liest alles aus dem Teil.
struct StackItemPage: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @AppStorage(Selling.lastPlatformKey) private var lastPlatform = ""
    @Environment(\.modelContext) private var context
    @Bindable var item: ClosetItem
    let route: DraftRoute
    @State private var confirmed: Set<String>
    @State private var textPlatform: ListingPlatform = .vinted
    @State private var edits: [String: String] = [:]
    @State private var originals: [String: String] = [:]
    @State private var editsLoaded = false

    init(item: ClosetItem, route: DraftRoute) {
        _item = Bindable(wrappedValue: item)
        self.route = route
        _confirmed = State(initialValue: item.confirmedFacts)
    }

    private var platform: ListingPlatform { Selling.preselectedPlatform(lastUsed: lastPlatform, recommended: item.marketplace) }

    var body: some View {
        Group {
            if let analysis = item.analysis { page(analysis) }
        }
        .onChange(of: confirmed) { _, now in
            guard item.confirmedFacts != now else { return }
            item.confirmedFacts = now
            context.keep()
        }
    }

    @ViewBuilder
    private func page(_ analysis: ResaleAnalysis) -> some View {
        switch route {
        case .price:
            if item.stage < .listed { price(analysis) } else { SellPlanView(item: item) }
        case .facts:
            DraftSubpage(title: T("show.row.facts")) {
                if ItemShape.of(analysis) == .furniture {
                    Text(T("show.dims.title")).font(.title3.weight(.semibold)).accessibilityAddTraits(.isHeader)
                    DimensionsCard(item: item)
                    RowLine()
                }
                FactsCheckSection(analysis: analysis, canCorrect: false, confirmed: $confirmed, onChange: {},
                                  pickCondition: { grade in
                                      item.analysisData = try? JSONEncoder().encode(FactPick.withCondition(analysis, grade: grade))
                                      context.keep()
                                  }, platform: platform)
                StackItemEditCard(item: item, analysis: analysis, platform: platform, confirmed: $confirmed, showPrice: showPrice)
            }
        case .shipping:
            DraftSubpage(title: T("boerse.field.shipping")) {
                Card { ShippingSection(selection: $item.shippingSelection, suggestion: Selling.suggestedParcel(for: analysis, profile: Selling.shipping), platform: platform) }
            }
        case .photos:
            DraftSubpage(title: T("boerse.field.photos")) { ItemPhotosCard(item: item) }
        case .notes:
            EmptyView()
        case .text:
            text(analysis)
        }
    }

    // Eigene Änderungen am Text gehen beim Verlassen der Seite in die Inserate.
    private func text(_ analysis: ResaleAnalysis) -> some View {
        let price = Selling.inseratPrice(of: item, showPrice: showPrice)
        let kind = Selling.inseratPriceKind(of: item, showPrice: showPrice)
        let owner = Selling.clipboardOwner(itemID: item.id, platform: textPlatform)
        return DraftTextPage(
            analysis: analysis, confirmed: confirmed, price: price, priceKind: price != nil || kind == .giveaway ? kind : nil,
            shipping: item.shippingSelection, titleOverride: StackItemEdit.customTitle(of: item), dimensions: ItemDimensions.line(of: item),
            platform: $textPlatform, edits: $edits,
            onConfirm: { confirmed = Selling.bulkConfirm(analysis, alreadyConfirmed: confirmed) },
            onCopied: {
                HandoverClipboard.noteCopied(owner: owner)
                guard item.listingReadyAt == nil else { return }
                item.listingReadyAt = .now
                context.keep()
            })
        .onAppear {
            guard !editsLoaded else { return }
            editsLoaded = true
            textPlatform = platform
            let known = DraftEdits.load(item, showPrice: showPrice)
            originals = known
            edits = known
        }
        .onChange(of: edits) { old, new in originals = DraftEdits.originals(originals, old: old, new: new) }
        .onDisappear {
            let changed = DraftEdits.changed(edits, originals: originals)
            guard !changed.isEmpty, item.modelContext != nil else { return }
            DraftEdits.keep(changed, in: item, showPrice: showPrice)
            originals.merge(changed) { _, new in new }
            context.keep()
        }
    }

    private func price(_ analysis: ResaleAnalysis) -> some View {
        let range = analysis.price.normalized
        let suggestion = Selling.orientationPrice(analysis)
        let own = Selling.stackPrice(of: item)?.price
        return PricePage(
            input: PricePageInput(photo: item.showcasePhoto, shape: ItemShape.of(analysis), currency: range.currency, low: range.low, high: range.high,
                                  value: own ?? suggestion ?? 0, kind: item.priceKind, suggestion: suggestion, lastSale: nil,
                                  soldSearch: Selling.soldSearchQuery(analysis, confirmed: item.confirmedFacts),
                                  details: analysis.isOwnEntry ? [] : DraftText.priceDetails(analysis, date: item.createdAt, ownSales: 0),
                                  keep: { DraftText.keep($0, platform: platform, selection: item.shippingSelection, currency: range.currency) },
                                  graded: analysis),
            onTake: { value, origin, kind in
                Haptics.tick()
                item.takePrice(value, origin: origin)
                item.priceKind = kind
                context.keep()
            },
            onNoPrice: { PriceStep.apply(PriceStep.withoutPrice(), to: item); context.keep() },
            onGiveaway: { PriceStep.apply(PriceStep.giveaway(), to: item); context.keep() })
    }
}

/// Nach Speichern oder Übergabe: „Nächstes offenes Teil“ und „Weiter fotografieren“ (Astra 4, E9).
struct NextUpCard: View {
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @Environment(CoreServices.self) private var core
    @Query(sort: \ClosetItem.createdAt, order: .reverse) private var items: [ClosetItem]
    let current: ClosetItem
    /// Eigene Karte mit der Überschrift „Als Nächstes“. `false`: nur die Zeilen, für eine Gruppe des Aufrufers.
    var framed = true

    var body: some View {
        if framed {
            Card(padding: 16) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("stack.nextUp")).font(.system(.footnote)).foregroundStyle(Color.quietText)
                        .accessibilityAddTraits(.isHeader)
                    rows
                }
            }
        } else {
            rows
        }
    }

    /// Ruhige Zeilen statt heller Tasten (Leitfaden Frage 14).
    @ViewBuilder
    private var rows: some View {
        if let next = Selling.nextOpen(items, after: current, showPrice: showPrice) {
            NavigationLink(value: ItemStep.item(next)) {
                QuietRowLabel(title: T("stack.nextOpen"), systemImage: "arrow.right.circle")
            }
            .buttonStyle(.plain)
            .accessibilityHint(Selling.safeTitle(of: next))
        }
        Button {
            // Derselbe Weg wie der Mittelknopf der Menüleiste: Die Kamera öffnet sich über der aktuellen Ansicht.
            core.wantsImmediateScan = true
        } label: {
            QuietRowLabel(title: T("stack.keepScanning"), systemImage: "camera")
        }
        .buttonStyle(.plain)
    }
}


/// Zwischenablage bei der Übergabe (W-12). Wiederwert merkt sich nur im Arbeitsspeicher, für welches Teil und welche
/// Plattform es zuletzt selbst etwas kopiert hat. Öffnet der Verkäufer ein anderes Teil oder wechselt die Plattform und
/// liegt noch dieser alte Text darin, wird die Zwischenablage geleert: So landet kein Titel des vorigen Teils im neuen
/// Entwurf. Die Zwischenablage wird dafür nie gelesen (kein Einfüge-Hinweis des iPhones), nur ihr Zählerstand verglichen;
/// was der Verkäufer inzwischen anderswo kopiert hat, bleibt unberührt.
@MainActor
enum HandoverClipboard {
    private static var note: ClipboardNote?

    /// Text dieses Teils kopieren und merken, wem er gehört. WW-0076: über `BoerseClipboard` (nur dieses Gerät, 10 Minuten).
    static func copy(_ text: String, owner: String) {
        BoerseClipboard.write(text)
        noteCopied(owner: owner)
    }

    /// Gerade wurde an anderer Stelle der App etwas für `owner` kopiert.
    static func noteCopied(owner: String) {
        note = ClipboardNote(owner: owner, changeCount: BoerseClipboard.changeCount)
    }

    /// WW-0071: „Alle Daten löschen“ leert die Zwischenablage, wenn darin noch steht, was Wiederwert zuletzt kopiert hat.
    static func clearIfOwn() {
        guard BoerseClipboard.stillOwn(note: note, changeCount: BoerseClipboard.changeCount) else { return }
        BoerseClipboard.clear()
        note = nil
    }

    /// Ein Teil oder eine Plattform wird geöffnet: Alten eigenen Text eines anderen Teils entfernen.
    static func enter(owner: String) {
        guard Selling.clipboardIsStale(note: note, currentOwner: owner, changeCount: BoerseClipboard.changeCount) else { return }
        BoerseClipboard.clear()
        note = nil
    }
}

/// WW-0178/0182: „Ist online? Ja“ für eine bekannte Plattform: Plattform am Teil, Häkchen „eingestellt“ und Anzeige dort
/// festhalten (damit Tafel, Karte und Einstell-Hilfe dasselbe sagen), dann wie `markOnline(_:context:)`.
@MainActor
func markOnline(_ item: ClosetItem, on platform: ListingPlatform, context: ModelContext, now: Date = .now) {
    BoerseOnline.mark(item, on: platform, now: now)
    markOnline(item, context: context)
}

/// Teil als online markieren. An den Ladenhüter erinnert die App nur auf Wunsch (Schalter im Profil), nie von selbst:
/// Ohne den Schalter wird keine Mitteilung geplant und auch nicht nach der Erlaubnis für Mitteilungen gefragt.
@MainActor
func markOnline(_ item: ClosetItem, context: ModelContext) {
    Haptics.success()
    if item.listingReadyAt == nil { item.listingReadyAt = .now }
    if item.stage < .listed {
        item.stage = .listed
        item.listedAt = .now
    }
    context.keep()
    if PreviewFlag.after.isOn { scheduleStaleReminder(item); return }  // WW-0257 (N-1): ab dem Tag „online“
    guard Selling.staleReminderWanted() else { return }
    let title = Selling.safeTitle(of: item)
    let id = Selling.staleReminderID(for: item.id)
    Task {
        guard await Reminders.requestPermission() else { return }
        // WW-0256: Inzwischen verkauft, gelöscht oder nicht mehr online? Dann nicht planen (Absagen lief schon).
        // Erst prüfen, ob das Objekt noch lebt: ein gelöschtes Objekt zu lesen stürzt unter iOS 17 ab.
        guard item.modelContext != nil, !item.isDeleted, item.stage == .listed else { return }
        await Reminders.scheduleOnce(id: id, afterDays: Selling.staleDays,
                                     title: T("stale.push.title"), body: T("stale.push.body", title))
    }
}

/// WW-0257 (N-1, nur Vorschau „Nach dem Übergeben“): Ladenhüter-Mitteilung planen, 14 Tage nach dem Tag „online“
/// (`Selling.staleReminderDate`). Auch nach einem zurückgenommenen Verkauf (wieder online). Nur mit dem Schalter im Profil;
/// ist der Zeitpunkt vorbei, kommt keine Mitteilung (dann steht der Hinweis in der App).
@MainActor
func scheduleStaleReminder(_ item: ClosetItem) {
    guard Selling.staleReminderWanted(), let fireAt = Selling.staleReminderDate(listedAt: item.listedAt) else { return }
    let title = Selling.safeTitle(of: item)
    let id = Selling.staleReminderID(for: item.id)
    Task {
        guard await Reminders.requestPermission() else { return }
        // Inzwischen verkauft, gelöscht oder nicht mehr online? Dann nicht planen (Absagen lief schon).
        // Erst prüfen, ob das Objekt noch lebt (wie in markOnline, WW-0256): sonst Absturz unter iOS 17.
        guard item.modelContext != nil, !item.isDeleted, item.stage == .listed else { return }
        await Reminders.scheduleOnce(id: id, at: fireAt, title: T("stale.push.title"), body: T("stale.push.body", title))
    }
}

/// Unter der oberen Leiste darf kein Inhalt durchschimmern (Gegenprüfung Runde 7). Ab iOS 26 blendet die Leiste
/// Inhalte nur weich aus; die harte Kante deckt sie ganz ab. Davor reicht `toolbarBackground(.visible)`.
private struct SolidTopEdge: ViewModifier {
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.scrollEdgeEffectStyle(.hard, for: .top)
        } else {
            content
        }
        #else
        content
        #endif
    }
}

extension View {
    func solidTopEdge() -> some View { modifier(SolidTopEdge()) }
}

/// WW-0241: Blätter der Schrittliste (eines zur Zeit).
enum FlowSheet: String, Identifiable {
    case assign, check, handOver, withoutAnalysis
    var id: String { rawValue }
}

/// WW-0246: was nach dem Schließen der Liste „Ohne Auswertung“ geschieht.
enum AfterFlowSheet {
    case open(ClosetItem)
    case scan
}
