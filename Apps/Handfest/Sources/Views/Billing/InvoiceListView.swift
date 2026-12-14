import SwiftUI
import PhotoCore

/// Startseite „Rechnungen“ (Entwurf Start-A1): Umschalter, Summenkarte, Zeilen mit Zustand.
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
    @State private var filter: Filter = .all
    @State private var search = ""

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.invoicePath) {
            List {
                Section {
                    Picker(T("filter.title"), selection: $filter) {
                        ForEach(Filter.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
                Section {
                    summaryCard
                }
                if visible.isEmpty {
                    Section {
                        emptyState
                    }
                } else {
                    ForEach(groups) { group in
                        Section(group.title) {
                            ForEach(group.docs) { doc in
                                NavigationLink(value: DocRoute(id: doc.id)) {
                                    DocumentRow(doc: doc)
                                }
                            }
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
        }
    }

    private var visible: [BillingDocument] {
        store.invoices.filter { doc in
            filter.matches(DocumentStatus.of(doc)) && (search.isEmpty
                || doc.customer.name.localizedCaseInsensitiveContains(search)
                || doc.number.localizedCaseInsensitiveContains(search))
        }
    }

    /// Nach Monat gruppiert („Dezember 2026“).
    struct MonthGroup: Identifiable {
        let title: String
        var docs: [BillingDocument]
        var id: String { title }
    }

    private var groups: [MonthGroup] {
        var result: [MonthGroup] = []
        for doc in visible {
            let title = doc.issueDate.formatted(.dateTime.month(.wide).year().locale(LanguageSettings.shared.locale))
            if let last = result.indices.last, result[last].title == title {
                result[last].docs.append(doc)
            } else {
                result.append(MonthGroup(title: title, docs: [doc]))
            }
        }
        return result
    }

    private var summaryCard: some View {
        let summary = store.openSummary()
        return HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("invoices.open").uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(summary.open.euro)
                    .font(.title.weight(.bold))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(T("invoices.overdue").uppercased())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(summary.overdue > 0 ? .red : .secondary)
                Text(summary.overdue.euro)
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(summary.overdue > 0 ? .red : .secondary)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text")
                .font(.system(size: 36))
                .foregroundStyle(theme.accent)
            Text(store.invoices.isEmpty ? T("invoices.empty.title") : T("invoices.none"))
                .font(.headline)
            if store.invoices.isEmpty {
                Text(T("invoices.empty.message"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                Button(T("invoices.empty.action"), action: onNew)
                    .buttonStyle(.primary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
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
                            NavigationLink(value: DocRoute(id: doc.id)) {
                                DocumentRow(doc: doc)
                            }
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
}
