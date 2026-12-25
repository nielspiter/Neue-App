import SwiftUI
import PhotoCore

/// Bereich „Kunden“: zuerst, wer noch zahlen muss (mit Summe), dann noch nicht abgerechnete Arbeit, dann alle übrigen; mit Suche; je Kunde Anschrift, Dokumente und „Neue Rechnung“.
struct CustomersView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @State private var search = ""
    @State private var isSearching = false
    @State private var newCustomer: Customer?
    @State private var deleting: Customer?

    private var list: [Customer] {
        store.customers.filter { search.isEmpty || $0.party.name.localizedCaseInsensitiveContains(search)
            || $0.party.city.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.customerPath) {
            List {
                if list.isEmpty {
                    emptyState
                        .listRowInsets(EdgeInsets(top: 20, leading: 20, bottom: 16, trailing: 20))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                } else {
                    rows
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .background(Palette.canvas.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) { header }
            .navigationTitle(T("tab.customers"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: CustomerRoute.self) { route in
                switch route {
                case .customer(let id): CustomerDetailView(customerID: id)
                case .job(let id): JobTimelineView(offerID: id)
                }
            }
            .sheet(item: $newCustomer) { customer in
                NavigationStack {
                    CustomerForm(customer: customer, isNew: true)
                }
            }
            .alert(T("customer.delete.confirm"), isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                   presenting: deleting) { customer in
                Button(T("editor.delete"), role: .destructive) { store.deleteCustomer(customer.id) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { customer in
                Text(customer.party.name)
            }
        }
    }

    /// Wer noch etwas schuldet, steht oben, mit der größten überfälligen Summe zuerst; dann, wo noch eine Rechnung zu schreiben ist.
    @ViewBuilder
    private var rows: some View {
        let groups = CustomerGroups(list, store: store)
        if groups.owing.isEmpty, groups.unbilled.isEmpty {
            settledRows(groups.settled)
        } else {
            if !groups.owing.isEmpty {
                title(T("start.outstanding"), trailing: groups.owing.reduce(0) { $0 + $1.sums.open }.euro)
                owingTape(groups)
            }
            if !groups.unbilled.isEmpty {
                title(T("job.toBill"), trailing: groups.unbilled.reduce(0) { $0 + $1.work.cents }.euro)
                ForEach(groups.unbilled) { entry in
                    row(entry.customer) {
                        LedgerRow(title: entry.customer.party.name, subtitle: entry.work.title, amount: entry.work.cents.euro, showsDivider: false)
                    }
                }
            }
            if !groups.settled.isEmpty {
                title(T("customers.settled"))
                settledRows(groups.settled)
            }
        }
    }

    /// Dasselbe Maßband wie bei den Rechnungen, hier je Kunde: am Tag, an dem seine erste offene Rechnung fällig ist oder war. Daneben
    /// linksbündig Name, Frist und Arbeit. Tippen öffnet den Kunden, langes Drücken löscht ihn (Wischen gäbe es nur für das ganze Band).
    private func owingTape(_ groups: CustomerGroups) -> some View {
        TapeList(model: TapeModel(groups.tape(today: store.today), today: store.today), today: store.today) { entry in
            if let owing = groups.owing.first(where: { $0.id == entry.id }) { owingRow(owing) }
        }
        .padding(.top, 4)
        .listRowInsets(EdgeInsets())
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }

    private func owingRow(_ entry: CustomerGroups.Owing) -> some View {
        Button { navigator.customerPath.append(.customer(entry.id)) } label: {
            TapeText(title: entry.customer.party.name, amount: entry.sums.open.euro, details: details(entry.sums))
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(T("editor.delete"), systemImage: "trash", role: .destructive) { deleting = entry.customer }
        }
    }

    private func details(_ sums: CustomerSums) -> [TapeText.Detail] {
        var details: [TapeText.Detail] = []
        if let days = sums.nextDue {
            details.append(TapeText.Detail(text: TapeModel.dueText(days), tone: days < 0 ? .alert : .quiet))
        } else {
            details.append(TapeText.Detail(text: T("customers.open")))
        }
        if !sums.work.isEmpty { details.append(TapeText.Detail(text: sums.work)) }
        return details
    }

    private func title(_ text: String, trailing: String = "") -> some View {
        GroupTitle(title: text.prefix(1).uppercased() + String(text.dropFirst()), trailing: trailing)
            .padding(.bottom, 4)
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }

    private func settledRows(_ customers: [Customer]) -> some View {
        ForEach(customers) { customer in
            row(customer) { CustomerRow(customer: customer, docs: store.documents(for: customer)) }
        }
    }

    /// Ein Knopf statt eines Links: Die Liste setzte sonst einen Pfeil an den Rand.
    private func row<Content: View>(_ customer: Customer, @ViewBuilder content: () -> Content) -> some View {
        Button { navigator.customerPath.append(.customer(customer.id)) } label: { content() }
            .buttonStyle(.plain)
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            // Eigene Linie: Die der Liste ragt rechts über den Seitenrand.
            .listRowBackground(
                ZStack(alignment: .bottom) {
                    Color.clear
                    Hairline().padding(.horizontal, 20)
                }
            )
            .listRowSeparator(.hidden)
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button(T("editor.delete")) { deleting = customer }.tint(Palette.alert)
            }
    }

    private var header: some View {
        VStack(spacing: 8) {
            PageHeader(title: T("tab.customers")) {
                HStack(spacing: 10) {
                    Button { newCustomer = Customer() } label: { RoundIcon(symbol: "person.badge.plus") }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("customer.new"))
                    if !store.customers.isEmpty { SearchToggle(isSearching: $isSearching, text: $search) }
                }
            }
            if isSearching { SearchBox(prompt: T("customer.search"), text: $search) }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Palette.canvas.ignoresSafeArea(edges: .top))
    }

    /// Leer-Zustand linksbündig wie bei Rechnungen und Angeboten.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            if store.customers.isEmpty {
                Text(T("customers.empty.title")).font(.app(.title2, .semibold)).foregroundStyle(Palette.ink)
                Text(T("customers.empty.message")).font(.app(.body)).foregroundStyle(Palette.muted)
                Button(T("customer.new")) { newCustomer = Customer() }
                    .buttonStyle(InkPillStyle())
                    .padding(.top, 12)
            } else {
                Text(T("customers.none")).font(.app(.body)).foregroundStyle(Palette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Kunde ohne offene Rechnung: die letzte Arbeit, sonst Ort und Dokumente.
struct CustomerRow: View {
    let customer: Customer
    let docs: [BillingDocument]

    var body: some View {
        let count = docs.count == 1 ? T("customers.doc.one") : T("customers.docs", docs.count)
        let place = [customer.party.city, count].filter { !$0.isEmpty }.joined(separator: " · ")
        let work = docs.lastWork
        LedgerRow(title: customer.party.name, subtitle: work.isEmpty ? place : work, showsDivider: false)
            .accessibilityElement(children: .combine)
    }
}

/// Was ein Kunde noch schuldet und wie viel davon überfällig ist.
@MainActor
struct CustomerSums {
    let open: Int
    let overdue: Int
    /// Tage bis zur frühesten offenen Fälligkeit, negativ danach; `nil`, wenn nichts offen ist.
    let nextDue: Int?
    /// Die Arbeit der Rechnung, die zuerst fällig ist oder war.
    let work: String

    init(_ docs: [BillingDocument], store: BillingStore) {
        let owing = docs.filter { [.sent, .overdue, .partlyPaid].contains(store.status(of: $0)) && $0.kind != .offer }
            .filter { $0.totals.dueCents > 0 }
        open = owing.reduce(0) { $0 + $1.totals.dueCents }
        let first = owing.filter { $0.dueDate != nil }.min { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) } ?? owing.first
        nextDue = first?.dueDate.map { store.today.days(to: $0) }
        work = first?.workTitle ?? ""
        overdue = docs.filter { store.status(of: $0) == .overdue }.reduce(0) { $0 + $1.totals.dueCents }
    }
}

/// Kunde ansehen: Anschrift, was offen ist, neue Rechnung oder neues Angebot, Aufträge und alle Dokumente.
struct CustomerDetailView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    let customerID: UUID
    @State private var editing = false
    @State private var remindID: UUID?

    /// `tel:` oder `sms:` mit der Nummer des Kunden; `nil`, wenn darin keine Ziffer steht.
    static func contactURL(_ scheme: String, _ phone: String) -> URL? {
        let plain = phone.replacingOccurrences(of: "(0)", with: "")
        let digits = plain.filter { ("0"..."9").contains($0) }
        guard !digits.isEmpty else { return nil }
        return URL(string: scheme + ":" + (plain.trimmingCharacters(in: .whitespaces).hasPrefix("+") ? "+" : "") + digits)
    }

    var body: some View {
        if let customer = store.data.customers.first(where: { $0.id == customerID }) {
            page(customer)
                .subpage("") { menu(customer) }
                .sendSheet($remindID)
                .sheet(isPresented: $editing) {
                    NavigationStack { CustomerForm(customer: customer, isNew: false) }
                }
        } else {
            Text(T("customers.none")).font(.app(.body)).foregroundStyle(Palette.muted)
        }
    }

    private func page(_ customer: Customer) -> some View {
        let docs = store.documents(for: customer)
        return FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                SideBySide(alignment: .top) {
                    contact(customer.party)
                } trailing: {
                    reach(customer.party)
                }
                .padding(.horizontal, 20)
                owed(docs)
                VStack(alignment: .leading, spacing: 0) {
                    // s7: Aufträge (Angebot mit seinen Rechnungen) mit Verlauf.
                    CustomerJobsSection(customer: customer)
                    if !docs.isEmpty {
                        GroupTitle(title: T("customer.documents"))
                        ForEach(docs) { doc in
                            Button { navigator.open(doc) } label: {
                                DocumentRow(doc: doc, today: store.today, isLast: doc.id == docs.last?.id)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
        } footer: {
            // Genau ein Hauptknopf: was bei diesem Kunden dran ist, sonst eine neue Rechnung.
            if let step = store.nextStep(for: customer) {
                Button(step.title) { take(step) }.buttonStyle(InkPillStyle())
            } else {
                Button(T("customer.newInvoice")) { start(.invoice, for: customer) }.buttonStyle(InkPillStyle())
            }
        }
    }

    private func menu(_ customer: Customer) -> some View {
        Menu {
            Button(T("customer.newInvoice"), systemImage: "doc.text") { start(.invoice, for: customer) }
            Button(T("customer.newOffer"), systemImage: "checkmark.rectangle.portrait") { start(.offer, for: customer) }
            Button(T("common.edit"), systemImage: "pencil") { editing = true }
        } label: {
            RoundIcon(symbol: "ellipsis").accessibilityLabel(T("editor.more"))
        }
    }

    private func take(_ step: NextStep) {
        switch step {
        case .remind(let id): remindID = id
        case .write(let id, _), .openDraft(let id):
            if let invoice = store.convertToInvoice(id) { navigator.open(invoice) }
        }
    }

    /// Den Kunden direkt erreichen, als zwei kleine runde Knöpfe neben dem Namen; ohne Telefonnummer steht hier nichts.
    @ViewBuilder
    private func reach(_ party: Party) -> some View {
        if let call = Self.contactURL("tel", party.phone), let message = Self.contactURL("sms", party.phone) {
            HStack(spacing: 10) {
                HeaderButton(symbol: "phone", label: T("customer.call")) { openURL(call) }
                HeaderButton(symbol: "message", label: T("customer.message")) { openURL(message) }
            }
        }
    }

    private func contact(_ party: Party) -> some View {
        let address = DocumentPDF.lines(party).components(separatedBy: "\n").dropFirst().filter { !$0.isEmpty }
        let lines = Array(address) + [party.phone, party.email].filter { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 4) {
            Text(party.name)
                .font(.appSize(30, .semibold, relativeTo: .title))
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(lines.joined(separator: "\n"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .textSelection(.enabled)
        }
    }

    /// Was dieser Kunde schuldet, als Zahl und am selben Maßband wie auf der Startseite.
    @ViewBuilder
    private func owed(_ docs: [BillingDocument]) -> some View {
        let outstanding = docs.filter { $0.kind != .offer && store.invoiceGroup(of: $0).countsAsOpen }
        let sums = CustomerSums(docs, store: store)
        if sums.open > 0 {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    BigAmount(text: sums.open.euro)
                    Text(sums.overdue == 0 ? T("start.outstanding")
                         : (sums.overdue == sums.open ? T("start.overdue") : T("start.overdueSum", sums.overdue.euro.unbroken)))
                        .font(.app(.subheadline))
                        .foregroundStyle(sums.overdue > 0 ? Palette.alert : Palette.muted)
                }
                .padding(.horizontal, 20)
                .accessibilityElement(children: .combine)
                let model = TapeModel(outstanding.map(TapeModel.Entry.init(due:)), today: store.today)
                TapeList(model: model, today: store.today) { entry in
                    if let doc = store.document(entry.id) { owedRow(doc) }
                }
                .padding(.top, 20)
            }
            .padding(.top, 14)
        }
    }

    private func owedRow(_ doc: BillingDocument) -> some View {
        let days = doc.dueDate.map { store.today.days(to: $0) }
        let isLate = store.invoiceGroup(of: doc) == .overdue
        return Button { navigator.open(doc) } label: {
            // Was für eine Arbeit es war; die Nummer steht unten bei den Dokumenten.
            TapeText(title: doc.workTitle.isEmpty ? (doc.kind.title + " " + doc.number).unbroken : doc.workTitle, amount: doc.totals.dueCents.euro,
                     details: days.map { [TapeText.Detail(text: TapeModel.dueText($0), tone: isLate ? .alert : .quiet)] } ?? [])
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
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
