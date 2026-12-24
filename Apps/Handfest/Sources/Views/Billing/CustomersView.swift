import SwiftUI
import PhotoCore

/// Bereich „Kunden“: Verzeichnis mit Suche; je Kunde Anschrift, Dokumente und „Neue Rechnung“.
struct CustomersView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @State private var search = ""
    @State private var newCustomer: Customer?

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.customerPath) {
            List {
                let list = store.customers.filter { search.isEmpty || $0.party.name.localizedCaseInsensitiveContains(search)
                    || $0.party.city.localizedCaseInsensitiveContains(search) }
                if list.isEmpty {
                    // Leer-Zustand linksbündig wie bei Rechnungen und Angeboten.
                    VStack(alignment: .leading, spacing: 10) {
                        Text(store.customers.isEmpty ? T("customers.empty.title") : T("customers.none"))
                            .font(.app(.title3, .semibold))
                        if store.customers.isEmpty {
                            Text(T("customers.empty.message"))
                                .font(.app(.subheadline))
                                .foregroundStyle(Palette.muted)
                            Button(T("customer.new")) { newCustomer = Customer() }
                                .buttonStyle(InkPillStyle())
                                .padding(.top, 8)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .listRowInsets(EdgeInsets(top: 12, leading: 4, bottom: 16, trailing: 4))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(list) { customer in
                        NavigationLink(value: customer.id) {
                            CustomerRow(customer: customer, docs: store.documents(for: customer))
                        }
                    }
                    .onDelete { offsets in
                        let ids = offsets.map { list[$0].id }
                        ids.forEach(store.deleteCustomer)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .background(Palette.canvas.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: 8) {
                    PageHeader(title: T("tab.customers")) {
                        Button {
                            newCustomer = Customer()
                        } label: {
                            Image(systemName: "person.badge.plus")
                                .font(.app(.title3))
                                .foregroundStyle(Palette.ink)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                                .accessibilityLabel(T("customer.new"))
                        }
                        .buttonStyle(.plain)
                    }
                    SearchBox(prompt: T("customer.search"), text: $search)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Palette.canvas.ignoresSafeArea(edges: .top))
            }
            .navigationTitle(T("tab.customers"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in
                CustomerDetailView(customerID: id)
            }
            .sheet(item: $newCustomer) { customer in
                NavigationStack {
                    CustomerForm(customer: customer, isNew: true)
                }
            }
        }
    }
}

struct CustomerRow: View {
    @Environment(BillingStore.self) private var store
    let customer: Customer
    let docs: [BillingDocument]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let open = docs.filter { [.sent, .overdue, .partlyPaid].contains(store.status(of: $0)) }.reduce(0) { $0 + $1.totals.dueCents }
        SideBySide {
            VStack(alignment: .leading, spacing: 2) {
                Text(customer.party.name).font(.app(.body, .semibold))
                Text([customer.party.city, (docs.count == 1 ? T("customers.doc.one") : T("customers.docs", docs.count))].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.app(.footnote))
                    .foregroundStyle(Palette.muted)
            }
        } trailing: {
            if open > 0 {
                VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                    Text(open.euro).font(.app(.subheadline, .semibold)).monospacedDigit()
                    Text(T("customers.open")).font(.app(.caption)).foregroundStyle(Palette.muted)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Kunde ansehen: Anschrift, Dokumente, neue Rechnung oder neues Angebot für diesen Kunden.
struct CustomerDetailView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(CoreServices.self) private var core
    let customerID: UUID
    @State private var editing = false
    @State private var showsShotJob = false

    var body: some View {
        if let customer = store.data.customers.first(where: { $0.id == customerID }) {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(DocumentPDF.lines(customer.party))
                        if !customer.party.email.isEmpty { Text(customer.party.email).foregroundStyle(Palette.muted) }
                        if !customer.party.phone.isEmpty { Text(customer.party.phone).foregroundStyle(Palette.muted) }
                    }
                    .textSelection(.enabled)
                }
                Section {
                    VStack(spacing: 4) {
                        Button(T("customer.newInvoice")) { start(.invoice, for: customer) }
                            .buttonStyle(InkPillStyle())
                        Button(T("customer.newOffer")) { start(.offer, for: customer) }
                            .buttonStyle(.plain)
                            .font(.app(.body, .semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                // s7: Aufträge (Angebot mit seinen Rechnungen) mit Verlauf.
                CustomerJobsSection(customer: customer)
                let docs = store.documents(for: customer)
                if !docs.isEmpty {
                    Section(T("customer.documents")) {
                        ForEach(docs) { doc in
                            Button { navigator.open(doc) } label: { DocumentRow(doc: doc, today: store.today) }
                                .foregroundStyle(.primary)
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle(customer.party.name)
            .navigationDestination(isPresented: $showsShotJob) {
                if let offerID = navigator.shotJob { JobTimelineView(offerID: offerID) }
            }
            .task { showsShotJob = navigator.shotJob != nil }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(T("common.edit")) { editing = true }
                }
            }
            .sheet(isPresented: $editing) {
                NavigationStack { CustomerForm(customer: customer, isNew: false) }
            }
        } else {
            ContentUnavailableView(T("customers.none"), systemImage: "person.crop.circle.badge.questionmark")
        }
    }

    private func start(_ kind: DocumentKind, for customer: Customer) {
        guard NewDocument.mayCreate(store: store, core: core) else { return }
        var doc = store.draft(kind)
        doc.customer = customer.party
        store.save(doc)
        navigator.open(doc)
    }
}

/// Kunde anlegen oder ändern.
struct CustomerForm: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var customer: Customer
    let isNew: Bool

    var body: some View {
        Form {
            if isNew {
                Section {
                    ContactImportButton { picked in
                        let taxNumber = customer.party.taxNumber
                        customer.party = picked
                        customer.party.taxNumber = taxNumber
                    }
                }
            }
            PartyFields(party: $customer.party, showsTax: true)
            Section {
                TextField(T("party.taxNumber"), text: $customer.party.taxNumber)
            } footer: {
                Text(T("customer.form.footer"))
            }
        }
        .navigationTitle(isNew ? T("customer.new") : customer.party.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.cancel")) { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(T("common.save")) {
                    store.saveCustomer(customer)
                    dismiss()
                }
                .disabled(customer.party.name.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }
}
