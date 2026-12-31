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
    @State private var search = ""
    @State private var isSearching = false
    /// Das Angebot, dessen Antwort gerade eingetragen wird.
    @State private var answering: BillingDocument?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Kleines iPhone (nur für die neue Gestaltung).
    @State private var isCompact = false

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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHeader(title: T("tab.offers")) {
                        if !store.offers.isEmpty { SearchToggle(isSearching: $isSearching, text: $search) }
                    }
                    .padding(.top, 8)
                    if store.offers.isEmpty { emptyState } else { list }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.immediately)
            .onGeometryChange(for: Bool.self) { proxy in
                let insets = proxy.safeAreaInsets
                return proxy.size.height + insets.top + insets.bottom < 720
            } action: { isCompact = $0 }
            .coversStatusBar()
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

    @ViewBuilder
    private var list: some View {
        if isSearching { SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8) }
        if search.isEmpty, LookVariant.shown(lookRaw) == .bold {
            OfferBoardView(isCompact: isCompact, answering: $answering)
        } else if search.isEmpty {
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
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }
}
