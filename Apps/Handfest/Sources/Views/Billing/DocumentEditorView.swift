import SwiftUI
import PDFKit
import PhotoCore

/// Rechnung oder Angebot schreiben (Entwurf Rechnung-B1): ein Formular wie beim Leitbild,
/// unten „Vorschau“ und „Weiter zum Senden“. Änderungen werden sofort gesichert.
struct DocumentEditorView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let documentID: UUID

    @State private var doc: BillingDocument?
    @State private var editingItem: LineItem?
    @State private var showCustomerPicker = false
    @State private var showArticles = false
    @State private var showScan = false
    @State private var showPreview = false
    @State private var showSend = false
    @State private var showPayment = false
    @State private var confirmDelete = false

    var body: some View {
        Group {
            if let binding = Binding($doc) {
                form(binding)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            // Immer frisch laden: „Senden“ oder „Umwandeln“ ändern das Dokument im Speicher.
            doc = store.document(documentID)
            // Bildschirmfotos: `-shotOpen send` öffnet gleich „Senden“.
            if UserDefaults.standard.string(forKey: "shotOpen") == "send", doc?.kind.isInvoice == true { showSend = true }
        }
        .onChange(of: doc) { _, new in
            guard let new, new != store.document(documentID) else { return }
            store.save(new)
        }
        .onDisappear {
            // Ein nie ausgefülltes neues Dokument nicht als leere Leiche liegen lassen.
            if !showSend, !showScan, let doc, doc.items.isEmpty, doc.customer.name.isEmpty, doc.sentAt == nil { store.delete(doc.id) }
        }
    }

    private func form(_ doc: Binding<BillingDocument>) -> some View {
        let value = doc.wrappedValue
        return Form {
            if value.kind == .offer { offerActions(value) }
            customerSection(doc)
            detailsSection(doc)
            itemsSection(doc)
            Section(T("editor.discount")) {
                Stepper(value: Binding(get: { doc.wrappedValue.discountBasisPoints / 100 },
                                       set: { doc.wrappedValue.discountBasisPoints = $0 * 100 }), in: 0...50) {
                    Text(T("editor.discount.value", doc.wrappedValue.discountBasisPoints / 100))
                }
            }
            totalsSection(value)
            Section(T("editor.note")) {
                TextField(T("editor.note.placeholder"), text: doc.note, axis: .vertical)
                    .lineLimit(2...6)
            }
            AttachmentsSection(doc: doc)
            if value.kind.isInvoice { paymentsSection(value) }
            Section {
                Button {
                    showPreview = true
                } label: {
                    Label(T("editor.preview"), systemImage: "doc.richtext")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondary)
                .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                .listRowBackground(Color.clear)
                Button {
                    showSend = true
                } label: {
                    Label(T("editor.toSend"), systemImage: "paperplane.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
                .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                .listRowBackground(Color.clear)
            }
        }
        .navigationTitle(value.kind.title + " " + value.number)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(T("editor.duplicate"), systemImage: "plus.square.on.square") {
                        if let copy = store.duplicate(value.id) { navigator.open(copy) }
                    }
                    Button(T("editor.delete"), systemImage: "trash", role: .destructive) { confirmDelete = true }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .accessibilityLabel(T("editor.more"))
                }
            }
        }
        .confirmationDialog(T("editor.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("editor.delete"), role: .destructive) {
                store.delete(value.id)
                self.doc = nil
                dismiss()
            }
        }
        .sheet(item: $editingItem) { item in
            LineItemEditor(item: item, isSmallBusiness: store.company.isSmallBusiness) { updated, remember in
                if let index = doc.wrappedValue.items.firstIndex(where: { $0.id == updated.id }) {
                    doc.wrappedValue.items[index] = updated
                } else {
                    doc.wrappedValue.items.append(updated)
                }
                if remember {
                    var saved = updated
                    saved.id = UUID()
                    saved.isSuggestion = false
                    store.saveArticle(Article(item: saved))
                }
            }
        }
        .sheet(isPresented: $showCustomerPicker) {
            CustomerPicker { party in doc.wrappedValue.customer = party }
        }
        .sheet(isPresented: $showArticles) {
            ArticlePicker { item in
                var copy = item
                copy.id = UUID()
                if store.company.isSmallBusiness { copy.tax = .smallBusiness }
                doc.wrappedValue.items.append(copy)
            }
        }
        .sheet(isPresented: $showPreview) {
            PDFPreviewSheet(doc: value, company: store.issuer(for: value))
        }
        .sheet(isPresented: $showPayment) {
            PaymentSheet(dueCents: value.totals.dueCents) { payment in
                doc.wrappedValue.payments.append(payment)
            }
        }
        .navigationDestination(isPresented: $showSend) {
            SendView(documentID: value.id)
        }
        .fullScreenCover(isPresented: $showScan) {
            ScanFlowView<RepairAnalysis, PhotoSuggestionView>(
                config: AppRecipe.photoItemsConfig(),
                countsAsScan: { $0.isUsable },
                onClose: { showScan = false }
            ) { scan in
                PhotoSuggestionView(
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo, onRetake: scan.retake,
                    onAdd: { items in
                        doc.wrappedValue.items.append(contentsOf: items.map { item in
                            var item = item
                            if store.company.isSmallBusiness { item.tax = .smallBusiness }
                            return item
                        })
                        scan.close()
                    }
                )
            }
        }
    }

    // MARK: Abschnitte

    private func offerActions(_ offer: BillingDocument) -> some View {
        Section {
            Button {
                if let invoice = store.convertToInvoice(offer.id) {
                    self.doc = store.document(offer.id)
                    navigator.open(invoice)
                }
            } label: {
                Label(T("offer.convert"), systemImage: "arrow.right.doc.on.clipboard")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            .disabled(offer.items.filter { !$0.isSuggestion }.isEmpty)
            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
            .listRowBackground(Color.clear)
            HStack(spacing: 10) {
                Button {
                    if let invoice = store.partialInvoice(from: offer.id, basisPoints: 3000) {
                        self.doc = store.document(offer.id)
                        navigator.open(invoice)
                    }
                } label: {
                    Text(T("offer.partial30")).frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondary)
                .disabled(offer.totals.grossCents <= 0)
                Button {
                    if let copy = store.duplicate(offer.id) { navigator.open(copy) }
                } label: {
                    Text(T("editor.duplicate")).frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondary)
            }
            .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
            .listRowBackground(Color.clear)
            Picker(T("offer.decision"), selection: Binding(
                get: { offer.decision?.rawValue ?? "open" },
                set: { store.setDecision(OfferDecision(rawValue: $0), for: offer.id); self.doc = store.document(offer.id) }
            )) {
                Text(T("ofilter.open")).tag("open")
                Text(T("ofilter.accepted")).tag("accepted")
                Text(T("ofilter.declined")).tag("declined")
            }
        } footer: {
            Text(T("offer.convert.footer"))
        }
    }

    private func customerSection(_ doc: Binding<BillingDocument>) -> some View {
        Section(T("editor.customer")) {
            Button {
                showCustomerPicker = true
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(doc.wrappedValue.customer.name.isEmpty ? T("editor.customer.choose") : doc.wrappedValue.customer.name)
                            .font(.body.weight(.semibold))
                            .foregroundStyle(doc.wrappedValue.customer.name.isEmpty ? theme.accent : .primary)
                        let address = DocumentPDF.lines(doc.wrappedValue.customer)
                            .components(separatedBy: "\n").dropFirst().joined(separator: ", ")
                        if !address.isEmpty {
                            Text(address).font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Image(systemName: "person.crop.circle.badge.plus")
                        .foregroundStyle(theme.accent)
                }
            }
            if !doc.wrappedValue.customer.name.isEmpty {
                NavigationLink(T("editor.customer.edit")) {
                    Form { PartyFields(party: doc.customer, showsTax: true) }
                        .navigationTitle(T("editor.customer"))
                }
            }
        }
    }

    private func detailsSection(_ doc: Binding<BillingDocument>) -> some View {
        let isInvoice = doc.wrappedValue.kind.isInvoice
        let d = doc.wrappedValue
        let fmt = Date.FormatStyle.dateTime.day().month(.twoDigits).year().locale(LanguageSettings.shared.locale)
        let head = [d.number, d.issueDate.formatted(fmt),
                    d.dueDate.map { (isInvoice ? T("editor.due") : T("editor.validUntil")) + " " + $0.formatted(fmt) }]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
        return Section {
            // Belegkopf als eine offene Datenzeile (Astra Runde 1): Nummer, Datum, Ziel auf einen Blick.
            Text(head)
                .font(.footnote.weight(.semibold).monospacedDigit())
                .lineLimit(2)
                .accessibilityLabel(head)
            HStack {
                Text(T("editor.number"))
                Spacer()
                TextField(T("editor.number"), text: doc.number)
                    .multilineTextAlignment(.trailing)
                    .autocorrectionDisabled()
            }
            DatePicker(T("editor.date"), selection: doc.issueDate, displayedComponents: .date)
            if isInvoice {
                DatePicker(T("editor.serviceDate"), selection: dateBinding(doc, \.serviceDate), displayedComponents: .date)
            }
            DatePicker(isInvoice ? T("editor.due") : T("editor.validUntil"), selection: dateBinding(doc, \.dueDate), displayedComponents: .date)
            TextField(T("editor.reference"), text: doc.buyerReference)
                .autocorrectionDisabled()
        } header: {
            Text(T("editor.details"))
        } footer: {
            Text(T("editor.reference.footer"))
        }
    }

    private func itemsSection(_ doc: Binding<BillingDocument>) -> some View {
        Section {
            ForEach(doc.wrappedValue.items) { item in
                Button {
                    editingItem = item
                } label: {
                    LineItemRow(item: item, isSmallBusiness: store.company.isSmallBusiness)
                }
                .swipeActions(edge: .leading) {
                    if item.isSuggestion {
                        Button(T("item.accept")) { accept(item.id, in: doc) }
                            .tint(.green)
                    }
                }
            }
            .onDelete { doc.wrappedValue.items.remove(atOffsets: $0) }
            .onMove { doc.wrappedValue.items.move(fromOffsets: $0, toOffset: $1) }
            if doc.wrappedValue.items.contains(where: \.isSuggestion) {
                Button(T("item.acceptAll")) {
                    for i in doc.wrappedValue.items.indices { doc.wrappedValue.items[i].isSuggestion = false }
                }
                .font(.subheadline.weight(.semibold))
            }
            // Astra Runde 1 (Rechnung V2): „+ Position“ ist die Hauptaktion; Artikel und Foto sind zweite Wege.
            Button {
                editingItem = LineItem(title: "", unitPriceCents: 0,
                                       tax: store.company.isSmallBusiness ? .smallBusiness : .full)
            } label: {
                Label(T("item.add"), systemImage: "plus").frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 2, trailing: 0))
            .listRowBackground(Color.clear)
            HStack(spacing: 18) {
                Button(T("item.fromArticles")) { showArticles = true }
                Button(T("item.fromPhoto")) { showScan = true }
                Spacer(minLength: 0)
            }
            .buttonStyle(.borderless)
            .font(.subheadline.weight(.semibold))
            .underline()
            .foregroundStyle(.primary)
            .listRowBackground(Color.clear)
        } header: {
            Text(T("editor.items"))
        } footer: {
            if doc.wrappedValue.items.contains(where: \.isSuggestion) { Text(T("item.suggestion.footer")) }
        }
    }

    private func totalsSection(_ doc: BillingDocument) -> some View {
        let totals = doc.totals
        let small = store.company.isSmallBusiness
        return Section(T("editor.totals")) {
            SumRow(title: T("sum.net"), cents: totals.lineNetCents)
            if totals.allowanceCents != 0 {
                SumRow(title: T("sum.discount", Input.text(cents: doc.discountBasisPoints)), cents: totals.allowanceCents, negative: true)
            }
            if small {
                Text(T("sum.smallBusiness")).font(.footnote).foregroundStyle(.secondary)
            } else {
                ForEach(totals.breakdown.filter { $0.rate.category == .standard }, id: \.rate) { part in
                    SumRow(title: T("sum.vat.short", part.rate.percentText), cents: part.taxCents)
                }
                if totals.breakdown.contains(where: { $0.rate.category == .reverseCharge }) {
                    Text(T("sum.reverseCharge")).font(.footnote).foregroundStyle(.secondary)
                }
            }
            SumRow(title: doc.kind.isInvoice ? T("sum.gross") : T("sum.offerTotal"), cents: totals.grossCents, bold: true)
            if totals.prepaidCents != 0 {
                SumRow(title: T("sum.paid"), cents: totals.prepaidCents, negative: true)
                SumRow(title: T("sum.due"), cents: totals.dueCents, bold: true)
            }
        }
    }

    private func paymentsSection(_ doc: BillingDocument) -> some View {
        Section {
            ForEach(doc.payments) { payment in
                HStack {
                    Text(payment.date.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale)))
                    if !payment.note.isEmpty { Text(payment.note).foregroundStyle(.secondary) }
                    Spacer()
                    Text(payment.amountCents.euro).monospacedDigit()
                }
            }
            .onDelete { offsets in self.doc?.payments.remove(atOffsets: offsets) }
            if doc.totals.dueCents > 0, doc.totals.grossCents > 0 {
                Button(T("pay.add"), systemImage: "eurosign.circle") { showPayment = true }
                Button(T("pay.full"), systemImage: "checkmark.circle") {
                    self.doc?.payments.append(Payment(date: .now, amountCents: doc.totals.dueCents))
                }
            }
        } header: {
            Text(T("pay.title"))
        }
    }

    private func accept(_ id: UUID, in doc: Binding<BillingDocument>) {
        if let index = doc.wrappedValue.items.firstIndex(where: { $0.id == id }) {
            doc.wrappedValue.items[index].isSuggestion = false
        }
    }

    private func dateBinding(_ doc: Binding<BillingDocument>, _ path: WritableKeyPath<BillingDocument, Date?>) -> Binding<Date> {
        Binding(get: { doc.wrappedValue[keyPath: path] ?? .now }, set: { doc.wrappedValue[keyPath: path] = $0 })
    }
}

/// Eine Position in der Liste: Titel, Menge × Preis, Netto; KI-Vorschläge deutlich markiert.
struct LineItemRow: View {
    @Environment(\.theme) private var theme
    let item: LineItem
    let isSmallBusiness: Bool

    private var detailLine: String {
        let quantity: String = Input.text(milli: item.quantityMilli) + " " + DocumentPDF.unitText(item.unit)
        let price: String = quantity + " × " + item.unitPriceCents.euro
        if isSmallBusiness { return price }
        return price + " · " + T("item.taxShort", item.tax.percentText)
    }

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 3) {
                if item.isSuggestion {
                    Text(T("item.suggestion"))
                        .font(.caption2.weight(.heavy))
                        .textCase(.uppercase)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .overlay(Rectangle().stroke(.primary, lineWidth: 1))
                }
                Text(item.title.isEmpty ? T("item.untitled") : item.title)
                    .foregroundStyle(.primary)
                Text(detailLine)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if !item.detail.isEmpty {
                    Text(item.detail).font(.footnote).foregroundStyle(.secondary).lineLimit(2)
                }
            }
            Spacer()
            Text(item.netCents.euro)
                .monospacedDigit()
                .foregroundStyle(item.isSuggestion ? .secondary : .primary)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Blatt zum Bearbeiten einer Position.
struct LineItemEditor: View {
    @Environment(\.dismiss) private var dismiss
    let isSmallBusiness: Bool
    let onSave: (LineItem, Bool) -> Void
    @State private var item: LineItem
    @State private var quantity: String
    @State private var price: String
    @State private var remember = false

    init(item: LineItem, isSmallBusiness: Bool, onSave: @escaping (LineItem, Bool) -> Void) {
        self.isSmallBusiness = isSmallBusiness
        self.onSave = onSave
        _item = State(initialValue: item)
        _quantity = State(initialValue: Input.text(milli: item.quantityMilli))
        _price = State(initialValue: item.unitPriceCents == 0 ? "" : Input.text(cents: item.unitPriceCents))
    }

    static let rates: [TaxRate] = [.full, .reduced, .zero, .reverseCharge]

    var body: some View {
        NavigationStack {
            Form {
                if item.isSuggestion {
                    Section {
                        Label(T("item.suggestion.hint"), systemImage: "exclamationmark.triangle")
                            .font(.subheadline)
                    }
                }
                Section {
                    TextField(T("item.title"), text: $item.title)
                    TextField(T("item.detail"), text: $item.detail, axis: .vertical)
                        .lineLimit(1...4)
                }
                Section {
                    HStack {
                        Text(T("item.quantity"))
                        Spacer()
                        TextField("1", text: $quantity)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 100)
                    }
                    Picker(T("item.unit"), selection: $item.unit) {
                        ForEach(BillingUnit.allCases, id: \.self) { Text(DocumentPDF.unitText($0)).tag($0) }
                    }
                    HStack {
                        Text(T("item.price"))
                        Spacer()
                        TextField("0,00", text: $price)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 120)
                        Text("€")
                    }
                    if isSmallBusiness {
                        LabeledContent(T("item.tax"), value: T("tax.exempt19"))
                    } else {
                        Picker(T("item.tax"), selection: $item.tax) {
                            ForEach(Self.rates, id: \.self) { Text(Self.title(for: $0)).tag($0) }
                        }
                    }
                } footer: {
                    if let q = Input.milli(quantity), let p = Input.cents(price) {
                        Text(T("item.netPreview", Money.roundDiv(q * p, 1000).euro))
                    } else {
                        Text(T("item.invalid"))
                    }
                }
                Section {
                    Toggle(T("item.remember"), isOn: $remember)
                }
            }
            .navigationTitle(item.title.isEmpty ? T("item.new") : item.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(item.isSuggestion ? T("item.accept") : T("common.done")) {
                        var saved = item
                        saved.quantityMilli = Input.milli(quantity) ?? 1000
                        saved.unitPriceCents = Input.cents(price) ?? 0
                        saved.isSuggestion = false
                        onSave(saved, remember)
                        dismiss()
                    }
                    .disabled(item.title.trimmingCharacters(in: .whitespaces).isEmpty || Input.cents(price) == nil || Input.milli(quantity) == nil)
                }
            }
        }
    }

    static func title(for rate: TaxRate) -> String {
        switch rate.category {
        case .standard: T("tax.percent", rate.percentText)
        case .zeroRated: T("tax.zero")
        case .exempt: T("tax.exempt19")
        case .reverseCharge: T("tax.reverse")
        }
    }
}

/// Kunde wählen oder neu anlegen.
struct CustomerPicker: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onPick: (Party) -> Void
    @State private var search = ""
    @State private var newParty = Party()

    var body: some View {
        NavigationStack {
            Form {
                Section(T("customer.new")) {
                    PartyFields(party: $newParty, showsTax: true)
                    Button(T("customer.use")) {
                        onPick(newParty)
                        dismiss()
                    }
                    .disabled(newParty.name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                let list = store.customers.filter { search.isEmpty || $0.party.name.localizedCaseInsensitiveContains(search) }
                if !list.isEmpty {
                    Section(T("customer.existing")) {
                        ForEach(list) { customer in
                            Button {
                                onPick(customer.party)
                                dismiss()
                            } label: {
                                VStack(alignment: .leading) {
                                    Text(customer.party.name).foregroundStyle(.primary)
                                    if !customer.party.city.isEmpty {
                                        Text(customer.party.city).font(.footnote).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .searchable(text: $search, prompt: T("customer.search"))
            .navigationTitle(T("editor.customer"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
    }
}

/// Gespeicherten Artikel einfügen.
struct ArticlePicker: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onPick: (LineItem) -> Void

    var body: some View {
        NavigationStack {
            List {
                if store.articles.isEmpty {
                    Text(T("articles.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.articles) { article in
                        Button {
                            onPick(article.item)
                            dismiss()
                        } label: {
                            LineItemRow(item: article.item, isSmallBusiness: store.company.isSmallBusiness)
                        }
                    }
                }
            }
            .navigationTitle(T("articles.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
            }
        }
    }
}

/// Zahlung erfassen (auch Teilzahlung).
struct PaymentSheet: View {
    @Environment(\.dismiss) private var dismiss
    let dueCents: Int
    let onSave: (Payment) -> Void
    @State private var amount = ""
    @State private var date = Date.now
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    Text(T("pay.amount"))
                    Spacer()
                    TextField(Input.text(cents: dueCents), text: $amount)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                    Text("€")
                }
                DatePicker(T("pay.date"), selection: $date, displayedComponents: .date)
                TextField(T("pay.note"), text: $note)
            }
            .navigationTitle(T("pay.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        let cents = amount.isEmpty ? dueCents : (Input.cents(amount) ?? 0)
                        if cents > 0 { onSave(Payment(date: date, amountCents: cents, note: note)) }
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

/// PDF-Vorschau.
struct PDFPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let doc: BillingDocument
    let company: Company

    var body: some View {
        NavigationStack {
            PDFKitView(data: DocumentPDF.data(for: doc, company: company))
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(DocumentPDF.title(doc) + " " + doc.number)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.done")) { dismiss() }
                    }
                }
        }
    }
}

struct PDFKitView: UIViewRepresentable {
    let data: Data

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.backgroundColor = .secondarySystemBackground
        view.document = PDFDocument(data: data)
        return view
    }

    func updateUIView(_ view: PDFView, context: Context) {}
}
