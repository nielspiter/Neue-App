import SwiftUI
import PhotoCore

/// Bereich „Kunden“: ein Verzeichnis zum Nachschlagen. Je Kunde die Arbeit, um die es gerade geht, als Foto, gemessene
/// Wand oder Zeichen, dazu Name und Betrag. Wer noch zahlen muss, steht zuerst, mit dem Verzug als Stück Maßband; dann noch nicht
/// Abgerechnetes, dann laufende Angebote. Alle übrigen stehen ohne Bild darunter.
struct CustomersView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @State private var search = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var newCustomer: Customer?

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
            .safeAreaInset(edge: .bottom, spacing: 0) { undoBar }
            .task(id: navigator.removedCustomer?.id) {
                guard navigator.removedCustomer != nil else { return }
                try? await Task.sleep(nanoseconds: UndoBar.seconds * 1_000_000_000)
                if !Task.isCancelled { withMotion { navigator.removedCustomer = nil } }
            }
        }
    }

    @ViewBuilder
    private var undoBar: some View {
        if let customer = navigator.removedCustomer {
            UndoBar(title: customer.party.name) { withMotion { navigator.restoreCustomer(in: store) } }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Palette.canvas)
                .transition(.opacity)
        }
    }

    private var rows: some View {
        let all = CustomerGroups(list, store: store).rows(store: store)
        return ForEach(CustomerGroups.Section.allCases) { section in
            let entries = all.filter { $0.section == section }
            if !entries.isEmpty {
                sectionTitle(section, cents: entries.reduce(0) { $0 + $1.cents })
                ForEach(entries) { entry in
                    row(entry.customer, linesUpWithText: section != .others) {
                        CustomerRow(entry: entry, picture: store.workPicture(for: entry.documentID),
                                    docs: store.documents(for: entry.customer), today: store.today)
                    }
                }
            }
        }
    }

    private func sectionTitle(_ section: CustomerGroups.Section, cents: Int) -> some View {
        GroupTitle(title: section.title, trailing: cents > 0 ? cents.euro : "")
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }

    /// Ein Knopf statt eines Links: Die Liste setzte sonst einen Pfeil an den Rand.
    private func row<Content: View>(_ customer: Customer, linesUpWithText: Bool, @ViewBuilder content: () -> Content) -> some View {
        Button { navigator.customerPath.append(.customer(customer.id)) } label: { content() }
            .buttonStyle(.plain)
            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            // Eigene Linie: Die der Liste ragt rechts über den Seitenrand.
            .listRowBackground(
                ZStack(alignment: .bottom) {
                    Color.clear
                    Hairline().padding(.leading, typeSize.isAccessibilitySize || !linesUpWithText ? 20 : CustomerRow.textX).padding(.trailing, 20)
                }
            )
            .listRowSeparator(.hidden)
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button(T("editor.delete")) { withMotion { navigator.removeCustomer(customer, from: store) } }.tint(Palette.alert)
            }
    }

    private var header: some View {
        VStack(spacing: 8) {
            PageHeader(title: T("tab.customers")) {
                Button { newCustomer = Customer() } label: { RoundIcon(symbol: "person.badge.plus") }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("customer.new"))
            }
            if !store.customers.isEmpty {
                SearchBox(prompt: T("customer.search"), text: $search, isFocusedAtOnce: false)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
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

/// Ein Kunde im Verzeichnis: links die Arbeit als Bild, daneben Name und Betrag, darunter die Arbeit und ihr Stand.
struct CustomerRow: View {
    let entry: CustomerGroups.Row
    let picture: WorkPicture
    let docs: [BillingDocument]
    let today: Date
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Linke Kante der Schrift: Rand, Zeichnung, Abstand.
    static let textX: CGFloat = 108

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize { stacked } else if entry.state == .settled { settled } else { sideBySide }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var sideBySide: some View {
        HStack(spacing: 16) {
            WorkFigure(picture: picture)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    name.lineLimit(2)
                    Spacer(minLength: 0)
                    if entry.cents > 0 { amount.fixedSize() }
                }
                Text(work).font(.app(.subheadline)).foregroundStyle(Palette.muted).lineLimit(2)
                stateLine
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 14)
        .frame(minHeight: 88)
    }

    /// Hier ist nichts zu tun: nur Name und letzte Arbeit, ohne Bild.
    private var settled: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(entry.customer.party.name).font(.app(.body)).foregroundStyle(Palette.ink)
            Text(work).font(.app(.subheadline)).foregroundStyle(Palette.muted)
        }
        .lineLimit(2)
        .multilineTextAlignment(.leading)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
    }

    /// Sehr große Schrift: untereinander über die ganze Breite. Nur eine gemessene Wand oder ein Foto bleibt als Bild darüber.
    private var stacked: some View {
        VStack(alignment: .leading, spacing: 2) {
            switch entry.state == .settled ? WorkPicture.none : picture {
            case .sketch, .photo: WorkFigure(picture: picture, size: CGSize(width: 144, height: 96)).padding(.bottom, 8)
            case .drawing, .none: EmptyView()
            }
            name
            if entry.cents > 0 { amount.minimumScaleFactor(0.6) }
            stateLine
            Text(work.stackedParts).font(.app(.subheadline)).foregroundStyle(Palette.muted)
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var name: some View { Text(entry.customer.party.name).font(.app(.body, .medium)).foregroundStyle(Palette.ink) }

    private var amount: some View {
        Text(entry.cents.euro).font(.app(.body, .medium)).monospacedDigit().lineLimit(1).foregroundStyle(Palette.ink)
    }

    @ViewBuilder
    private var stateLine: some View {
        switch entry.state {
        case .owing(let days):
            term(days, text: days.map { TapeModel.dueText($0) } ?? T("customers.open"))
        case .waiting(let days):
            if let days { term(days, text: OfferValidity.text(days)) }
        case .draft: Text(T("customers.draft")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
        // Steht schon in der Überschrift.
        case .unbilled, .settled: EmptyView()
        }
    }

    /// Die Tage als Stück Maßband und in Worten; bei sehr großer Schrift nur in Worten.
    private func term(_ days: Int?, text: String) -> some View {
        let isLate = (days ?? 0) < 0
        return HStack(spacing: 9) {
            if let days, days != 0, !typeSize.isAccessibilitySize { DayTape(today: today, days: days) }
            Text(text)
                .font(.app(.subheadline, isLate ? .medium : .regular))
                .monospacedDigit()
                .foregroundStyle(isLate ? Palette.alert : Palette.muted)
        }
        .padding(.top, typeSize.isAccessibilitySize ? 0 : 5)
    }

    /// Ohne benannte Arbeit: Ort und Zahl der Dokumente.
    private var work: String {
        guard entry.work.isEmpty else { return entry.work }
        let count = docs.count == 1 ? T("customers.doc.one") : T("customers.docs", docs.count)
        return [entry.customer.party.city, count].filter { !$0.isEmpty }.joined(separator: " · ")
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
    /// Diese Rechnung.
    let documentID: UUID?

    init(_ docs: [BillingDocument], store: BillingStore) {
        let owing = docs.filter { [.sent, .overdue, .partlyPaid].contains(store.status(of: $0)) && $0.kind != .offer }
            .filter { $0.totals.dueCents > 0 }
        open = owing.reduce(0) { $0 + $1.totals.dueCents }
        let first = owing.filter { $0.dueDate != nil }.min { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) } ?? owing.first
        nextDue = first?.dueDate.map { store.today.days(to: $0) }
        work = first?.workTitle ?? ""
        documentID = first?.id
        overdue = docs.filter { store.status(of: $0) == .overdue }.reduce(0) { $0 + $1.totals.dueCents }
    }
}

/// Kunde ansehen: groß der Auftrag, um den es geht, mit Bild, offenem Betrag und Lineal; darunter Anschrift, weitere Aufträge und alle
/// Dokumente. Ist nichts offen, steht die Anschrift zuerst.
struct CustomerDetailView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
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
            let current = lead(customer)
            page(customer, current)
                .subpage(current == nil ? "" : customer.party.name) { menu(customer) }
                .sendSheet($remindID)
                .sheet(isPresented: $editing) {
                    NavigationStack { CustomerForm(customer: customer, isNew: false) }
                }
        } else {
            Text(T("customers.none")).font(.app(.body)).foregroundStyle(Palette.muted)
        }
    }

    /// Worum es bei diesem Kunden gerade geht: seine offenen Rechnungen, sonst der größte noch nicht abgerechnete Auftrag.
    private enum Lead: Equatable {
        /// `documentID`: die eine offene Rechnung; bei mehreren `nil`, dann nennt jede ihre Arbeit am Band.
        case owing(documentID: UUID?, work: String)
        case unbilled(UnbilledWork)

        var documentID: UUID? {
            switch self {
            case .owing(let id, _): id
            case .unbilled(let work): work.documentID
            }
        }
        var title: String {
            switch self {
            case .owing(_, let work): work
            case .unbilled(let work): work.title
            }
        }
    }

    private func lead(_ customer: Customer) -> Lead? {
        let docs = store.documents(for: customer)
        if CustomerSums(docs, store: store).open > 0 {
            let open = outstanding(docs)
            return open.count == 1 ? .owing(documentID: open[0].id, work: open[0].workTitle) : .owing(documentID: nil, work: "")
        }
        return store.unbilledJobs(for: customer).first.map { .unbilled($0) }
    }

    private func outstanding(_ docs: [BillingDocument]) -> [BillingDocument] {
        docs.filter { $0.kind != .offer && store.invoiceGroup(of: $0).countsAsOpen }
    }

    private func page(_ customer: Customer, _ lead: Lead?) -> some View {
        let docs = store.documents(for: customer)
        return FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                if let lead {
                    leadHeader(lead)
                    switch lead {
                    case .owing: owed(docs)
                    case .unbilled(let work): toBill(work)
                    }
                    Hairline().padding(.horizontal, 20).padding(.top, 20)
                }
                SideBySide(alignment: .top) {
                    contact(customer.party, showsName: lead == nil)
                } trailing: {
                    reach(customer.party)
                }
                .padding(.horizontal, 20)
                .padding(.top, lead == nil ? 0 : 18)
                VStack(alignment: .leading, spacing: 0) {
                    // s7: Aufträge (Angebot mit seinen Rechnungen) mit Verlauf.
                    CustomerJobsSection(customer: customer, shownAbove: shownJob(lead))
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
            // Genau ein Hauptknopf: was bei dem Auftrag oben dran ist, sonst eine neue Rechnung.
            if let draft = leadDraft(lead) {
                Button(T("offer.openInvoice")) { navigator.open(draft) }.buttonStyle(InkPillStyle())
            } else if let step = shownJob(lead).flatMap({ store.nextStep(forOffer: $0) }) ?? store.nextStep(for: customer) {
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
            Button(T("editor.delete"), systemImage: "trash", role: .destructive) {
                // Seine Angebote und Rechnungen bleiben; „Rückgängig“ steht danach im Verzeichnis.
                // Erst zurück ins Verzeichnis, dann weg: Sonst stünde hier kurz eine leere Seite.
                dismiss()
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 350_000_000)
                    withMotion { navigator.removeCustomer(customer, from: store) }
                }
            }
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

    /// Der Auftrag steht schon groß oben und fehlt darum in der Liste darunter.
    private func shownJob(_ lead: Lead?) -> UUID? {
        guard case .unbilled(let work)? = lead else { return nil }
        return work.documentID
    }

    /// Oben steht ein angefangener Entwurf ohne Angebot: dann führt der Hauptknopf zu ihm.
    private func leadDraft(_ lead: Lead?) -> BillingDocument? {
        guard let id = shownJob(lead), let doc = store.document(id), doc.kind != .offer else { return nil }
        return doc
    }

    /// Name und Bild der Arbeit; ein Tipp öffnet den Auftrag oder die Rechnung.
    @ViewBuilder
    private func leadHeader(_ lead: Lead) -> some View {
        if !lead.title.isEmpty {
            Button { open(lead) } label: {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Text(lead.title)
                            .font(.appSize(30, .semibold, relativeTo: .title))
                            .foregroundStyle(Palette.ink)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                        RowArrow()
                    }
                    .padding(.horizontal, 20)
                    WorkBanner(picture: store.workPicture(for: lead.documentID))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        }
    }

    private func open(_ lead: Lead) {
        guard let id = lead.documentID, let doc = store.document(id) else { return }
        if doc.kind == .offer { navigator.customerPath.append(.job(id)) } else { navigator.open(doc) }
    }

    /// Was von diesem Auftrag noch keine Rechnung hat; am Lineal, wie viel schon bezahlt ist.
    private func toBill(_ work: UnbilledWork) -> some View {
        let line = store.timeline(forOffer: work.documentID)
        return VStack(alignment: .leading, spacing: 0) {
            BigAmount(text: work.cents.euro)
            Text(T(work.isDraft ? "customers.draft" : "job.toBill")).font(.app(.body)).foregroundStyle(Palette.muted)
            if let line, let share = JobShare(line) {
                JobShareScale(share: share, height: 52).padding(.top, 14)
                if line.paidCents > 0 {
                    Text(T("job.paidOf", line.paidCents.euro.unbroken, max(line.offerCents, line.paidCents + line.openCents).euro.unbroken))
                        .font(.app(.subheadline))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                        .padding(.top, 8)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .accessibilityElement(children: .combine)
    }

    /// Anschrift, Telefon und E-Mail; der Name nur, wenn er nicht schon im Kopf der Seite steht.
    private func contact(_ party: Party, showsName: Bool) -> some View {
        let address = DocumentPDF.lines(party).components(separatedBy: "\n").dropFirst().filter { !$0.isEmpty }
        let lines = Array(address) + [party.phone, party.email].filter { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 4) {
            if showsName {
                Text(party.name)
                    .font(.appSize(30, .semibold, relativeTo: .title))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
            }
            Text(lines.joined(separator: "\n"))
                .font(.app(showsName ? .subheadline : .body))
                .foregroundStyle(showsName ? Palette.muted : Palette.ink)
                .textSelection(.enabled)
        }
    }

    /// Was dieser Kunde schuldet, als Zahl und am selben Maßband wie auf der Startseite.
    private func owed(_ docs: [BillingDocument]) -> some View {
        let open = outstanding(docs)
        let sums = CustomerSums(docs, store: store)
        let model = TapeModel(open.map(TapeModel.Entry.init(due:)), today: store.today)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                BigAmount(text: sums.open.euro)
                Text(sums.overdue == 0 ? T("start.outstanding")
                     : (sums.overdue == sums.open ? T("start.overdue") : T("start.overdueSum", sums.overdue.euro.unbroken)))
                    .font(.app(.body))
                    .foregroundStyle(sums.overdue > 0 ? Palette.alert : Palette.muted)
            }
            .padding(.horizontal, 20)
            .accessibilityElement(children: .combine)
            TapeList(model: model, today: store.today) { entry in
                if let doc = store.document(entry.id) { owedRow(doc, isOnly: open.count == 1) }
            }
            .padding(.top, 20)
        }
        .padding(.top, 10)
    }

    /// `isOnly`: Die Arbeit steht schon groß oben, hier genügt die Nummer.
    private func owedRow(_ doc: BillingDocument, isOnly: Bool) -> some View {
        let days = doc.dueDate.map { store.today.days(to: $0) }
        let isLate = store.invoiceGroup(of: doc) == .overdue
        return Button { navigator.open(doc) } label: {
            TapeText(title: isOnly || doc.workTitle.isEmpty ? (doc.kind.title + " " + doc.number).unbroken : doc.workTitle, amount: doc.totals.dueCents.euro,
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
    /// Wie das Blatt aufging: Nur bei Änderungen fragt es vor dem Schließen nach.
    @State private var original: Party?
    @State private var asksDiscard = false

    private var hasInput: Bool { original.map { $0 != customer.party } ?? false }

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
        .onAppear { if original == nil { original = customer.party } }
        .guardsInput(hasInput, asking: $asksDiscard) { dismiss() }
        .navigationTitle(isNew ? T("customer.new") : customer.party.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.cancel")) { if hasInput { asksDiscard = true } else { dismiss() } }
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
