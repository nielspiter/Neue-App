import SwiftUI
import PhotoCore

/// Startseite „Rechnungen“ (Start V4 nach Astra Runde 1): Gruppen Überfällig / Offen / Bezahlt mit Summe, „Erinnern“ direkt.
struct InvoiceListView: View {
    enum Filter: String, CaseIterable, Identifiable {
        case all, open, overdue, paid
        var id: String { rawValue }
        var title: String { T("filter.\(rawValue)") }

        func matches(_ status: DocumentStatus) -> Bool {
            switch self {
            case .all: true
            case .open: [.draft, .sent, .partlyPaid].contains(status)
            case .overdue: status == .overdue
            case .paid: status == .paid
            }
        }
    }

    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.theme) private var theme
    let onNew: () -> Void
    @State private var search = ""
    @State private var remindID: UUID?

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.invoicePath) {
            List {
                if visible.isEmpty {
                    Section {
                        emptyState
                    }
                } else {
                    ForEach(groups) { group in
                        Section {
                            ForEach(group.docs) { doc in
                                if group.filter == .overdue {
                                    // Eine Zeile: Tippen öffnet die Rechnung, der Knopf „Erinnern“ öffnet Senden mit Erinnerung.
                                    VStack(alignment: .trailing, spacing: 8) {
                                        DocumentRow(doc: doc)
                                            .contentShape(Rectangle())
                                            .onTapGesture { navigator.invoicePath.append(DocRoute(id: doc.id)) }
                                            .accessibilityAddTraits(.isButton)
                                        Button {
                                            remindID = doc.id
                                        } label: {
                                            Label(T("invoices.remind"), systemImage: "bell")
                                                .font(.subheadline.weight(.bold))
                                                .foregroundStyle(.primary)
                                                .padding(.horizontal, 10)
                                                .padding(.vertical, 6)
                                                .overlay(Rectangle().stroke(.primary, lineWidth: 1.5))
                                        }
                                        .buttonStyle(.borderless)
                                        .accessibilityHint(doc.customer.name)
                                    }
                                } else {
                                    NavigationLink(value: DocRoute(id: doc.id)) {
                                        DocumentRow(doc: doc)
                                    }
                                }
                            }
                        } header: {
                            groupHeader(group)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .searchable(text: $search, prompt: T("invoices.search"))
            .navigationTitle(T("tab.invoices"))
            .navigationDestination(for: DocRoute.self) { route in
                DocumentEditorView(documentID: route.id)
            }
            .sheet(item: Binding(get: { remindID.map { RemindTarget(id: $0) } }, set: { remindID = $0?.id })) { target in
                NavigationStack {
                    SendView(documentID: target.id)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(T("common.close")) { remindID = nil }
                            }
                        }
                }
            }
        }
    }

    private struct RemindTarget: Identifiable { let id: UUID }

    private var visible: [BillingDocument] {
        store.invoices.filter { doc in
            search.isEmpty
                || doc.customer.name.localizedCaseInsensitiveContains(search)
                || doc.number.localizedCaseInsensitiveContains(search)
        }
    }

    /// Start V4 (Astra Runde 1): nach Zustand gruppiert – Überfällig zuerst (mit „Erinnern“), dann Offen, dann Bezahlt;
    /// Anzahl und Summe stehen in der Gruppenüberschrift statt in Kacheln (kein KI-Kachelmuster).
    struct StatusGroup: Identifiable {
        let filter: Filter
        var docs: [BillingDocument]
        var id: String { filter.rawValue }
        /// Bezahlt: Summe der Rechnungen. Sonst: noch offener Betrag; Entwürfe zählen nicht (noch nicht verschickt).
        var sumCents: Int {
            if filter == .paid { return docs.reduce(0) { $0 + $1.totals.grossCents } }
            return docs.filter { DocumentStatus.of($0) != .draft }.reduce(0) { $0 + $1.totals.dueCents }
        }
    }

    private var groups: [StatusGroup] {
        [Filter.overdue, .open, .paid].compactMap { filter in
            let docs = visible.filter { filter.matches(DocumentStatus.of($0)) }
            return docs.isEmpty ? nil : StatusGroup(filter: filter, docs: docs)
        }
    }

    private func groupHeader(_ group: StatusGroup) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(group.filter.title.uppercased() + " · \(group.docs.count)")
                .font(.footnote.weight(.heavy))
                .foregroundStyle(group.filter == .overdue ? Color.red : group.filter == .paid ? Color.green : Color.primary)
            Spacer()
            Text(group.sumCents.euro)
                .font(.footnote.weight(.heavy))
                .monospacedDigit()
                .foregroundStyle(.primary)
        }
        .accessibilityElement(children: .combine)
    }

    /// Leer-Zustand linksbündig wie ein Notizzettel, ohne Symbol in der Mitte (kein KI-Leerzustand).
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(store.invoices.isEmpty ? T("invoices.empty.title") : T("invoices.none"))
                .font(.title3.weight(.heavy).width(.condensed))
                .textCase(.uppercase)
            if store.invoices.isEmpty {
                Text(T("invoices.empty.message"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button(T("invoices.empty.action"), action: onNew)
                    .buttonStyle(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 12)
    }
}

/// Bereich „Angebote“ (Entwurf Angebote-A1): Filter, Liste, Angebot öffnen mit großem Umwandeln-Knopf.
struct OfferListView: View {
    enum Filter: String, CaseIterable, Identifiable {
        case all, open, accepted, declined
        var id: String { rawValue }
        var title: String { T("ofilter.\(rawValue)") }

        func matches(_ status: DocumentStatus) -> Bool {
            switch self {
            case .all: true
            case .open: status == .draft || status == .sent
            case .accepted: status == .accepted
            case .declined: status == .declined
            }
        }
    }

    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.theme) private var theme
    let onNewOffer: () -> Void
    @State private var filter: Filter = .all
    @State private var expanded: UUID?

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.offerPath) {
            List {
                Section {
                    Picker(T("filter.title"), selection: $filter) {
                        ForEach(Filter.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
                let docs = store.offers.filter { filter.matches(DocumentStatus.of($0)) }
                if docs.isEmpty {
                    Section {
                        VStack(spacing: 12) {
                            Image(systemName: "doc.badge.clock")
                                .font(.system(size: 36))
                                .foregroundStyle(theme.accent)
                            Text(store.offers.isEmpty ? T("offers.empty.title") : T("offers.none"))
                                .font(.headline)
                            if store.offers.isEmpty {
                                Text(T("offers.empty.message"))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                Button(T("offers.empty.action"), action: onNewOffer)
                                    .buttonStyle(.primary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                    }
                } else {
                    Section {
                        ForEach(docs) { doc in
                            offerRow(doc)
                        }
                    } footer: {
                        Text(T("offers.footer"))
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(T("tab.offers"))
            .navigationDestination(for: DocRoute.self) { route in
                DocumentEditorView(documentID: route.id)
            }
        }
    }

    /// Angebote V4 (Astra Runde 1): Tippen klappt das Angebot direkt in der Zeile auf – Positionen, großer Knopf
    /// „In Rechnung umwandeln“, „Abschlag 30 %“ als Textverweis und „Öffnen“ für alle Einzelheiten.
    @ViewBuilder
    private func offerRow(_ doc: BillingDocument) -> some View {
        let isOpen = expanded == doc.id
        Button {
            withAnimation(.snappy) { expanded = isOpen ? nil : doc.id }
        } label: {
            DocumentRow(doc: doc).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(isOpen ? T("offers.collapse") : T("offers.expand"))
        if isOpen {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(doc.items.prefix(4)) { item in
                        HStack(alignment: .firstTextBaseline) {
                            Text(item.title.isEmpty ? T("item.untitled") : item.title).lineLimit(2)
                            Spacer(minLength: 8)
                            Text(item.netCents.euro).monospacedDigit()
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }
                    if doc.items.count > 4 {
                        Text("+ \(doc.items.count - 4)").font(.footnote).foregroundStyle(.secondary)
                    }
                }
                if DocumentStatus.of(doc) != .declined {
                    Button {
                        if let invoice = store.convertToInvoice(doc.id) {
                            expanded = nil
                            navigator.open(invoice)
                        }
                    } label: {
                        Text(T("offer.convert")).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    Button {
                        if let invoice = store.partialInvoice(from: doc.id, basisPoints: 3000) {
                            expanded = nil
                            navigator.open(invoice)
                        }
                    } label: {
                        Text(T("offer.partial30")).underline().font(.subheadline.weight(.semibold))
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    navigator.offerPath.append(DocRoute(id: doc.id))
                } label: {
                    Text(T("offers.open")).font(.subheadline.weight(.heavy)).textCase(.uppercase)
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 4)
        }
    }
}
