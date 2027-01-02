import SwiftUI
import PhotoCore

/// Bereich „Angebote“: oben die Summe der Angebote, auf die der Betrieb wartet, darunter genau diese am
/// Maßband, jedes an dem Tag, an dem es abläuft.
/// Dann „Zugesagt“ (daraus wird die Rechnung), Entwürfe und Erledigtes. Beim Suchen eine flache Liste mit Zustand.
struct OfferListView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    let onNewOffer: () -> Void
    let onMeasure: () -> Void
    /// „Aus Foto“ liegt als Vollbild über allem.
    var isScanOpen = false
    @State private var search = ""
    @State private var isSearching = false
    /// Das Angebot, dessen Antwort gerade eingetragen wird.
    @State private var answering: BillingDocument?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(CoreServices.self) private var core
    /// Nur für die neue Gestaltung: gemessene Seite, die Höhen unter dem Bild, das gerade sichtbare Foto und ob das Bild hinter der Uhr steht.
    @State private var page = OfferPage()
    @State private var textHeight: CGFloat = 0
    @State private var rowEnds: [UUID: CGFloat] = [:]
    @Environment(\.shellBarCover) private var barCover
    @State private var shownPhoto: String?
    @State private var isHeroUp = true

    /// Wer ist dran? Danach sind die Angebote sortiert.
    enum Group: String, CaseIterable, Identifiable {
        case waiting, accepted, drafts, done
        var id: String { rawValue }
        var title: String { T("offers.group.\(rawValue)") }
    }

    nonisolated static func group(status: DocumentStatus, isBilled: Bool) -> Group {
        if isBilled { return .done }
        switch status {
        case .accepted: return .accepted
        case .draft: return .drafts
        case .declined, .cancelled: return .done
        default: return .waiting
        }
    }

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.offerPath) {
            pageContent
                .background(Palette.canvas.ignoresSafeArea())
                .navigationTitle(T("tab.offers"))
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: DocRoute.self) { DocDestination(route: $0) }
                .confirmationDialog(answering.map { T("offers.answer.title", name($0)) } ?? "",
                                    isPresented: Binding(get: { answering != nil }, set: { if !$0 { answering = nil } }),
                                    titleVisibility: .visible, presenting: answering) { doc in
                    answers(doc)
                    Button(T("common.cancel"), role: .cancel) {}
                }
        }
    }

    private var pageContent: some View {
        let edges: Edge.Set = isNew ? .top : []
        let hero = heroPicture
        let isUnderClock: Bool = hero != nil && isHeroUp
        let isLight: Bool = isUnderClock && isPhotoShown(hero) && page.clock > 0 && !isCovered
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isNew { newContent(hero) } else { classicContent }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.immediately)
            .ignoresSafeArea(.container, edges: edges)
        }
        .onGeometryChange(for: OfferPage.self) { proxy in
            let insets = proxy.safeAreaInsets
            return OfferPage(width: proxy.size.width, visible: proxy.size.height + insets.top, clock: insets.top)
        } action: { new in
            // Auf Unterseiten fehlt die Menüleiste: Das Bild soll darunter nicht wachsen.
            if navigator.offerPath.isEmpty { page = new }
        }
        .coversStatusBar(isOn: !isUnderClock)
        // Nur die neue Gestaltung ändert die Farbe der Uhr.
        .background { if isNew { Color.clear.clockTone(isLight ? .light : .system) } }
    }

    @ViewBuilder
    private var classicContent: some View {
        PageHeader(title: T("tab.offers")) {
            if !store.offers.isEmpty { SearchToggle(isSearching: $isSearching, text: $search) }
        }
        .padding(.top, 8)
        if store.offers.isEmpty { emptyState } else { list }
    }

    // MARK: Neue Gestaltung

    private var isNew: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Etwas anderes liegt vor den Angeboten: Dann bestimmen sie die Farbe der Uhr nicht.
    private var isCovered: Bool {
        navigator.tab != "offers" || !navigator.offerPath.isEmpty || navigator.paid != nil || isScanOpen || core.isPaywallPresented
            || store.loadProblem == .unavailable
    }

    /// Das Bild oben: vom Auftrag, um den es dort geht; ohne Angebote der Umriss einer Wand, ohne Zahl. Beim Suchen und bei sehr großer
    /// Schrift keines.
    private var heroPicture: WorkPicture? {
        guard isNew, !typeSize.isAccessibilitySize, !isSearching else { return nil }
        if store.offers.isEmpty { return .sketch(.example) }
        switch store.offerBoard.lead {
        case .bill(let job): return store.workPicture(for: job.id)
        case .answer(let doc): return store.workPicture(for: doc.id)
        case .none: return nil
        }
    }

    private func isPhotoShown(_ picture: WorkPicture?) -> Bool {
        guard case .photo(let name)? = picture else { return false }
        return name == shownPhoto
    }

    /// Ganze Bildschirmhöhe und der Teil bis zur Menüleiste. Beides steht fest, die gemessene Seite endet etwas über der Leiste.
    private var screen: CGFloat { UIScreen.main.bounds.height }
    private var visibleHeight: CGFloat { barCover > 0 ? screen - barCover : page.visible }

    /// Abstand des Titels vom oberen Rand; iPhones mit Home-Taste haben unter der Uhr keinen freien Streifen.
    private var headTop: CGFloat { page.clock + (page.clock > 24 ? 2 : 8) }

    @ViewBuilder
    private func newContent(_ hero: WorkPicture?) -> some View {
        let board = store.offerBoard
        if let hero {
            ZStack(alignment: .top) {
                heroLink(hero, board)
                newHeader(onPhoto: isPhotoShown(hero), ground: Palette.canvas).padding(.horizontal, 20)
            }
            .padding(.horizontal, -20)
        } else if typeSize.isAccessibilitySize {
            PageHeader(title: T("tab.offers")) {
                if !store.offers.isEmpty { SearchToggle(isSearching: $isSearching, text: $search) }
            }
            .padding(.top, headTop)
        } else {
            newHeader(onPhoto: false, ground: Palette.soft)
        }
        if store.offers.isEmpty {
            newEmptyState
        } else if isSearching {
            SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8)
            found
        } else {
            OfferBoardView(board: board, isCompact: OfferFit.isShort(screen), textHeight: $textHeight, rowEnds: $rowEnds, answering: $answering)
        }
    }

    private func newHeader(onPhoto: Bool, ground: Color) -> some View {
        HStack(spacing: 8) {
            Text(T("tab.offers"))
                .font(.app(.title3, .semibold))
                .foregroundStyle(onPhoto ? Color.white : Palette.ink)
                .shadow(color: .black.opacity(onPhoto ? 0.35 : 0), radius: 5)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            if !store.offers.isEmpty {
                // Auf dem Foto hell und dunkel gleich: weißer Kreis, schwarzes Zeichen.
                SearchToggle(isSearching: $isSearching, text: $search, ground: onPhoto ? Color.white : ground, ink: onPhoto ? Palette.onLime : Palette.ink)
            }
        }
        .frame(minHeight: 44)
        .padding(.top, headTop)
    }

    /// Ein Tipp auf das Bild öffnet denselben Auftrag wie der Text darunter.
    @ViewBuilder
    private func heroLink(_ picture: WorkPicture, _ board: OfferBoard) -> some View {
        switch board.lead {
        case .bill(let job):
            NavigationLink(value: OfferBoardView.route(job)) { heroView(picture, board) }.buttonStyle(.plain).accessibilityHidden(true)
        case .answer(let doc):
            NavigationLink(value: DocRoute(id: doc.id)) { heroView(picture, board) }.buttonStyle(.plain).accessibilityHidden(true)
        case .none:
            heroView(picture, board)
        }
    }

    private func heroView(_ picture: WorkPicture, _ board: OfferBoard) -> some View {
        let edge: CGFloat = page.clock + 12
        return OfferHero(picture: picture, height: heroHeight(picture, board), top: heroTop, isOutline: store.offers.isEmpty, shownPhoto: $shownPhoto)
            .onGeometryChange(for: Bool.self) { $0.frame(in: .global).maxY > edge } action: { isHeroUp = $0 }
    }

    /// Platz für Uhr und Titel auf dem Bild.
    private var heroTop: CGFloat { headTop + 48 }

    private func heroHeight(_ picture: WorkPicture, _ board: OfferBoard) -> CGFloat {
        let ends: [CGFloat] = board.rowEnds(rowEnds)
        var isQuiet = false
        var sketch: ClosedRange<CGFloat>?
        switch picture {
        case .drawing, .none: isQuiet = true
        case .sketch(let measurement): sketch = WallSketch.heights(measurement, width: page.width, top: heroTop)
        case .photo: break
        }
        return OfferFit.height(screen: screen, visible: visibleHeight, text: textHeight, rowEnds: ends, isQuiet: isQuiet,
                               isAlone: board.count == 1, sketch: sketch)
    }

    private var newEmptyState: some View {
        VStack(alignment: .leading, spacing: 8) { emptyWords }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 20)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { textHeight = $0 }
    }

    // MARK: Bisherige Gestaltung

    @ViewBuilder
    private var list: some View {
        if isSearching { SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8) }
        if search.isEmpty {
            summary
            ForEach(Group.allCases.filter { $0 != .waiting }) { group in section(group) }
        } else {
            found
        }
    }

    private var visible: [BillingDocument] {
        store.offers
            .filter { doc in
                search.isEmpty
                    || doc.customer.name.localizedCaseInsensitiveContains(search)
                    || doc.number.localizedCaseInsensitiveContains(search)
            }
            .sorted { $0.issueDate > $1.issueDate }
    }

    /// Abgerechnet ist ein Angebot erst mit der gesendeten Rechnung; ein Entwurf liegt noch beim Betrieb.
    private func isBilled(_ doc: BillingDocument) -> Bool { store.finalInvoice(for: doc.id)?.sentAt != nil }

    private func group(of doc: BillingDocument) -> Group { Self.group(status: store.status(of: doc), isBilled: isBilled(doc)) }

    private func docs(in group: Group) -> [BillingDocument] {
        let docs = store.offers.filter { self.group(of: $0) == group }
        // Wartende: Was zuerst abläuft, steht oben. Sonst das Neueste zuerst.
        if group == .waiting { return docs.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) } }
        return docs.sorted { $0.issueDate > $1.issueDate }
    }

    @ViewBuilder
    private var summary: some View {
        let waiting = docs(in: .waiting)
        if !waiting.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                BigAmount(text: waiting.reduce(0) { $0 + $1.totals.grossCents }.euro)
                TapeCaption(text: T("offers.waitingSum"))
            }
            .padding(.top, 10)
            .accessibilityElement(children: .combine)
            waitingTape(waiting)
        }
    }

    // MARK: Gruppen

    @ViewBuilder
    private func section(_ group: Group) -> some View {
        let docs = self.docs(in: group)
        if !docs.isEmpty {
            GroupTitle(title: group.title)
            ForEach(docs) { doc in
                let isLast = doc.id == docs.last?.id
                switch group {
                case .waiting: EmptyView()  // stehen am Maßband
                case .accepted: acceptedRow(doc, isLast: isLast)
                case .drafts: plainRow(doc, subtitle: work(doc), color: Palette.muted, isLast: isLast)
                case .done: plainRow(doc, subtitle: doneText(doc), color: Palette.muted, isLast: isLast)
                }
            }
        }
    }

    private func name(_ doc: BillingDocument) -> String { doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name }

    /// Was für eine Arbeit es ist, sonst die Nummer.
    private func work(_ doc: BillingDocument) -> String { doc.workTitle.isEmpty ? doc.number : doc.workTitle }

    private func doneText(_ doc: BillingDocument) -> String {
        work(doc) + " · " + (isBilled(doc) ? T("offer.state.billed") : store.status(of: doc).title)
    }

    private func plainRow(_ doc: BillingDocument, subtitle: String, color: Color, isLast: Bool) -> some View {
        NavigationLink(value: DocRoute(id: doc.id)) {
            LedgerRow(title: name(doc), subtitle: subtitle, amount: doc.totals.grossCents.euro, amountColor: color, showsDivider: !isLast)
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
    }

    /// Angebote laufen Wochen: 8 Punkte je Tag, bis 30 Tage am Stück. Abgelaufenes ist grau, nicht rot: Hier schuldet niemand etwas.
    private func waitingTape(_ docs: [BillingDocument]) -> some View {
        let entries = docs.map { TapeModel.Entry(id: $0.id, due: $0.dueDate, cents: $0.totals.grossCents) }
        return TapeList(model: TapeModel(entries, today: store.today, pace: 8, longest: 30), today: store.today, showsLate: false) { entry in
            if let doc = store.document(entry.id) { waitingRow(doc, isNext: doc.id == docs.first?.id) }
        }
        .padding(.horizontal, -20)
        .padding(.top, 20)
    }

    /// Bei dem Angebot, das zuerst abläuft, und bei jedem, das bald abläuft oder abgelaufen ist, steht „Antwort eintragen“
    /// darunter; bei den übrigen genügt ein langer Druck oder das Angebot selbst.
    private func waitingRow(_ doc: BillingDocument, isNext: Bool) -> some View {
        let validity = doc.dueDate.map { OfferValidity(end: $0, today: store.today) }
        let isUrgent = validity.map { $0.isSoon || $0.isExpired } ?? false
        return VStack(alignment: .leading, spacing: 10) {
            NavigationLink(value: DocRoute(id: doc.id)) {
                TapeText(title: name(doc), amount: doc.totals.grossCents.euro, details: waitingDetails(doc))
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .contextMenu { answers(doc) }
            if isNext || isUrgent {
                Button { answering = doc } label: {
                    Text(T("offers.answer")).frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : nil)
                }
                .buttonStyle(OutlinePillStyle(inset: 13))
                .accessibilityHint(name(doc))
            }
        }
    }

    /// Zugesagt oder abgesagt; ändern lässt es sich im Angebot unter „Antwort des Kunden“.
    @ViewBuilder
    private func answers(_ doc: BillingDocument) -> some View {
        Button(T("offers.answer.yes")) { answer(.accepted, doc) }
        Button(T("offers.answer.no")) { answer(.declined, doc) }
    }

    private func answer(_ decision: OfferDecision, _ doc: BillingDocument) {
        Haptics.tap()
        withMotion { store.setDecision(decision, for: doc.id) }
    }

    private func waitingDetails(_ doc: BillingDocument) -> [TapeText.Detail] {
        var details = [TapeText.Detail(text: work(doc))]
        if let end = doc.dueDate {
            let validity = OfferValidity(end: end, today: store.today)
            details.append(TapeText.Detail(text: validity.text, tone: validity.isExpired ? .alert : (validity.isSoon ? .strong : .quiet)))
        }
        return details
    }

    /// Zugesagt: Der Betrag ist, was noch zu berechnen ist. Tippen öffnet den Auftrag oder das Angebot, der Knopf die Rechnung.
    private func acceptedRow(_ doc: BillingDocument, isLast: Bool) -> some View {
        let line = store.timeline(forOffer: doc.id)
        let hasPartials = !store.partialInvoices(for: doc.id).isEmpty
        let draft = store.finalInvoice(for: doc.id)
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: DocRoute(id: doc.id, isJob: hasPartials || draft != nil)) {
                LedgerRow(title: name(doc), subtitle: acceptedText(doc, hasPartials: hasPartials, line: line),
                          amount: (hasPartials ? line?.unbilledCents ?? 0 : doc.totals.grossCents).euro, showsDivider: false) {
                    if hasPartials { Text(T("offers.rest")).font(.app(.subheadline)).foregroundStyle(Palette.muted) }
                }
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            Button(draft != nil ? T("offer.openInvoice") : (hasPartials ? T("job.writeFinal") : T("offers.write"))) {
                if let invoice = store.convertToInvoice(doc.id) { navigator.open(invoice) }
            }
            .buttonStyle(OutlinePillStyle())
            .padding(.bottom, 12)
            if !isLast { Hairline() }
        }
    }

    private func acceptedText(_ doc: BillingDocument, hasPartials: Bool, line: JobTimeline?) -> String {
        guard hasPartials, let line else { return work(doc) }
        let isPaid = line.paidCents > 0 && line.openCents == 0
        return work(doc) + " · " + (isPaid ? T("job.step.partialPaid") : T("kind.partialInvoice"))
    }

    // MARK: Suche

    @ViewBuilder
    private var found: some View {
        let docs = visible
        if docs.isEmpty {
            Text(T("offers.none"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .padding(.top, 24)
        }
        ForEach(docs) { doc in
            let billed = isBilled(doc)
            NavigationLink(value: DocRoute(id: doc.id)) {
                LedgerRow(title: name(doc), subtitle: work(doc), amount: doc.totals.grossCents.euro, showsDivider: doc.id != docs.last?.id) {
                    StatusWord(doc: doc, isBilled: billed, isExpired: !billed && store.isExpired(doc))
                }
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
        }
    }

    /// Noch kein Angebot: eine gemessene Wand als Beispiel und zwei Wege zum ersten Angebot.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            WallSketch(walls: [CGSize(width: 4.8, height: 2.5)], openings: [CGSize(width: 0.9, height: 2.1)], quantityMilli: 10_110)
                .frame(height: typeSize.isAccessibilitySize ? 226 : 240)
                .padding(.horizontal, -20)
                .padding(.bottom, 20)
            emptyWords
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }

    @ViewBuilder
    private var emptyWords: some View {
        Text(T("offers.empty.title"))
            .font(.app(.title2, .semibold))
            .foregroundStyle(Palette.ink)
        Text(T("offers.empty.message"))
            .font(.app(.body))
            .foregroundStyle(Palette.muted)
        Button(T("offers.empty.action"), action: onNewOffer)
            .buttonStyle(InkPillStyle())
            .padding(.top, 16)
        Button(T("new.measure"), action: onMeasure)
            .buttonStyle(QuietButtonStyle())
    }
}

/// Gemessene Seite der neuen Gestaltung: Breite, sichtbare Höhe (falls die Menüleiste noch nicht gemessen ist) und der Streifen der Uhr.
struct OfferPage: Equatable, Sendable {
    var width: CGFloat = 0
    var visible: CGFloat = 0
    var clock: CGFloat = 0
}
