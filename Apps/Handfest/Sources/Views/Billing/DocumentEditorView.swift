import SwiftUI
import PDFKit
import PhotoCore

/// Rechnung oder Angebot schreiben (Schlussfassung v2, s2): oben Nummer und „Vorschau“, Kundenkarte mit Leistung und
/// Zahlungsziel, Positionen als Liste ohne Karte, „+ Position hinzufügen“ als Zeile, „Positionen aus Foto vorschlagen“
/// als hellgrüner Knopf, Summen ohne Karte mit großer leichter Zahl, unten ein schwarzer Knopf „Weiter zum Senden“.
/// Seltene Angaben (Nummer, Daten, Rabatt, Notiz, Fotos, Zahlungen) liegen eine Ebene tiefer. Änderungen werden sofort gesichert.
struct DocumentEditorView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss
    @Environment(\.shellClearance) private var shellClearance
    let documentID: UUID

    @State private var doc: BillingDocument?
    @State private var editingItem: LineItem?
    @State private var showCustomerPicker = false
    @State private var showArticles = false
    @State private var showScan = false
    @State private var showPreview = false
    @State private var showSend = false
    @State private var showDetails = false
    @State private var confirmDelete = false
    @State private var confirmCancel = false

    var body: some View {
        Group {
            if let binding = Binding($doc) {
                editor(binding)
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
            if !showSend, !showScan, !showDetails, let doc, doc.items.isEmpty, doc.customer.name.isEmpty, doc.sentAt == nil {
                store.delete(doc.id)
            }
        }
    }

    private func editor(_ doc: Binding<BillingDocument>) -> some View {
        let value = doc.wrappedValue
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if value.kind == .offer { offerActions(value).padding(.bottom, 16) }
                // Abgleich mit 46 Videos: Zahlung mit einem Tipp oben statt unten in „Zahlungen“ (wie beim Leitbild).
                if value.kind.isInvoice, value.sentAt != nil, value.totals.dueCents > 0 {
                    Button(T("pay.full")) {
                        store.markPaid(value.id)
                        self.doc = store.document(value.id)
                    }
                    .buttonStyle(OutlinePillStyle())
                    .padding(.bottom, 16)
                }
                customerCard(doc)
                itemsBlock(doc)
                photoButton
                    .padding(.top, 22)
                totalsBlock(value)
                    .padding(.top, 24)
                moreBlock(doc)
                    .padding(.top, 20)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            Button(T("editor.toSend")) { showSend = true }
                .buttonStyle(InkPillStyle())
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 8 + shellClearance)
                .background(Palette.canvas.opacity(0.96).ignoresSafeArea())
        }
        .navigationTitle(value.number)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button(T("editor.preview")) { showPreview = true }
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                Menu {
                    Button(T("editor.duplicate"), systemImage: "plus.square.on.square") {
                        if let copy = store.duplicate(value.id) { navigator.open(copy) }
                    }
                    if value.kind.isInvoice, value.sentAt != nil, value.cancelledByNumber == nil, value.cancelsNumber == nil {
                        Button(T("editor.cancelInvoice"), systemImage: "arrow.uturn.backward") { confirmCancel = true }
                    }
                    Button(T("editor.delete"), systemImage: "trash", role: .destructive) { confirmDelete = true }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Palette.ink)
                        .accessibilityLabel(T("editor.more"))
                }
            }
        }
        .confirmationDialog(T("editor.cancelInvoice.confirm"), isPresented: $confirmCancel, titleVisibility: .visible) {
            Button(T("editor.cancelInvoice"), role: .destructive) {
                if let storno = store.cancel(value.id) {
                    self.doc = store.document(value.id)
                    navigator.open(storno)
                }
            }
        } message: {
            Text(T("editor.cancelInvoice.message"))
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
        .sheet(isPresented: $showDetails) {
            DocumentDetailsSheet(doc: doc)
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
                    image: scan.image, analysis: scan.output, isDemo: scan.isDemo,
                    isSmallBusiness: store.company.isSmallBusiness, onRetake: scan.retake,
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

    /// Angebot: Umwandeln als Hauptknopf, Abschlag und Duplizieren als Textwege, Antwort des Kunden als Menü.
    private func offerActions(_ offer: BillingDocument) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Button(T("offer.convert")) {
                if let invoice = store.convertToInvoice(offer.id) {
                    self.doc = store.document(offer.id)
                    navigator.open(invoice)
                }
            }
            .buttonStyle(InkPillStyle())
            .disabled(offer.items.filter { !$0.isSuggestion }.isEmpty)
            HStack {
                Button(T("offer.partialFirstN", DepositSetting.percent)) {
                    if let invoice = store.partialInvoice(from: offer.id, basisPoints: DepositSetting.basisPoints) {
                        self.doc = store.document(offer.id)
                        navigator.open(invoice)
                    }
                }
                .disabled(offer.totals.grossCents <= 0)
                Spacer()
                Picker(T("offer.decision"), selection: Binding(
                    get: { offer.decision?.rawValue ?? "open" },
                    set: { store.setDecision(OfferDecision(rawValue: $0), for: offer.id); self.doc = store.document(offer.id) }
                )) {
                    Text(T("ofilter.open")).tag("open")
                    Text(T("ofilter.accepted")).tag("accepted")
                    Text(T("ofilter.declined")).tag("declined")
                }
                .pickerStyle(.menu)
                .tint(Palette.ink)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .buttonStyle(.plain)
            .frame(minHeight: 44)
            Text(T("offer.convert.footer"))
                .font(.footnote)
                .foregroundStyle(Palette.muted)
        }
    }

    /// Kundenkarte: Name und Anschrift, darunter zwei Angaben (Leistung, Zahlbar in / Gültig bis).
    private func customerCard(_ doc: Binding<BillingDocument>) -> some View {
        let d = doc.wrappedValue
        let address = DocumentPDF.lines(d.customer).components(separatedBy: "\n").dropFirst().joined(separator: ", ")
        let locale = LanguageSettings.shared.locale
        let short = Date.FormatStyle.dateTime.day().month(.abbreviated).locale(locale)
        return VStack(alignment: .leading, spacing: 0) {
            Button { showCustomerPicker = true } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(d.customer.name.isEmpty ? T("editor.customer.choose") : d.customer.name)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                    if !address.isEmpty {
                        Text(address).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("editor.customer"))
            Button { showDetails = true } label: {
                HStack(alignment: .top, spacing: 36) {
                    if d.kind.isInvoice {
                        fact(T("editor.service"), (d.serviceDate ?? d.issueDate).formatted(short))
                    } else {
                        fact(T("editor.date"), d.issueDate.formatted(short))
                    }
                    if d.kind.isInvoice {
                        fact(T("editor.payableIn"), paymentDaysText(d))
                    } else if let due = d.dueDate {
                        fact(T("editor.validUntil"), due.formatted(short))
                    }
                    Spacer(minLength: 0)
                }
                .padding(.top, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("editor.details"))
        }
        .softCard()
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline).foregroundStyle(Palette.muted)
            Text(value).font(.body).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
    }

    private func paymentDaysText(_ d: BillingDocument) -> String {
        guard let due = d.dueDate else { return "–" }
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: d.issueDate), to: cal.startOfDay(for: due)).day ?? 0
        return days <= 0 ? T("editor.payableNow") : T("editor.payableDays", days)
    }

    private func itemsBlock(_ doc: Binding<BillingDocument>) -> some View {
        let items = doc.wrappedValue.items
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("editor.items"))
                    .font(.headline)
                    .foregroundStyle(Palette.ink)
                Spacer()
                if items.contains(where: \.isSuggestion) {
                    Button {
                        for i in doc.wrappedValue.items.indices { doc.wrappedValue.items[i].isSuggestion = false }
                    } label: {
                        // Tippfläche 44 pt hoch, ohne die Zeile höher zu machen.
                        Text(T("item.acceptAll"))
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.limeInk)
                    .padding(.vertical, -12)
                }
            }
            .padding(.top, 28)
            .padding(.bottom, 4)
            ForEach(items) { item in
                Button { editingItem = item } label: {
                    VStack(spacing: 0) {
                        LineItemRow(item: item, isSmallBusiness: store.company.isSmallBusiness)
                            .padding(.vertical, 12)
                        Rectangle().fill(Palette.line).frame(height: 1)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .contextMenu {
                    if item.isSuggestion {
                        Button(T("item.accept"), systemImage: "checkmark") { accept(item.id, in: doc) }
                    }
                    Button(T("editor.delete"), systemImage: "trash", role: .destructive) {
                        doc.wrappedValue.items.removeAll { $0.id == item.id }
                    }
                }
            }
            if items.contains(where: \.isSuggestion) {
                Text(T("item.suggestion.footer"))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 8)
            }
            // „+ Position hinzufügen“ als Zeile, Artikel als leiser zweiter Weg rechts.
            HStack(alignment: .firstTextBaseline) {
                Button {
                    editingItem = LineItem(title: "", unitPriceCents: 0,
                                           tax: store.company.isSmallBusiness ? .smallBusiness : .full)
                } label: {
                    Text("+ " + T("item.addLong"))
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                }
                Spacer(minLength: 8)
                Button(T("item.orArticles")) { showArticles = true }
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
            }
            .buttonStyle(.plain)
            .frame(minHeight: 48)
        }
    }

    private var photoButton: some View {
        Button { showScan = true } label: {
            Label(T("item.photoSuggest"), systemImage: "camera")
        }
        .buttonStyle(LimeSoftStyle())
    }

    /// Summen ohne Karte: kleine graue Zeilen, darunter „Gesamt“ mit großer leichter Zahl.
    private func totalsBlock(_ doc: BillingDocument) -> some View {
        let totals = doc.totals
        let small = store.company.isSmallBusiness
        return VStack(alignment: .leading, spacing: 6) {
            if totals.allowanceCents != 0 {
                quietRow(T("sum.netAfterDiscount", String(doc.discountBasisPoints / 100)), totals.lineNetCents - totals.allowanceCents)
            } else {
                quietRow(T("sum.net"), totals.lineNetCents)
            }
            if small {
                Text(T("sum.smallBusiness")).font(.footnote).foregroundStyle(Palette.muted)
            } else {
                ForEach(totals.breakdown.filter { $0.rate.category == .standard }, id: \.rate) { part in
                    quietRow(T("sum.vat.short", part.rate.percentText), part.taxCents)
                }
                if totals.breakdown.contains(where: { $0.rate.category == .reverseCharge }) {
                    Text(T("sum.reverseCharge")).font(.footnote).foregroundStyle(Palette.muted)
                }
            }
            if totals.prepaidCents != 0 {
                quietRow(T("sum.paid"), -totals.prepaidCents)
            }
            HStack(alignment: .lastTextBaseline) {
                Text(totals.prepaidCents != 0 ? T("sum.due") : T("sum.total"))
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                BigAmount(text: (totals.prepaidCents != 0 ? totals.dueCents : totals.grossCents).euro, size: 40)
            }
            .padding(.top, 10)
            .accessibilityElement(children: .combine)
        }
    }

    private func quietRow(_ title: String, _ cents: Int) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(cents.euro).monospacedDigit()
        }
        .font(.subheadline)
        .foregroundStyle(Palette.muted)
    }

    /// Seltene Angaben eine Ebene tiefer, als leise Liste ohne Karte.
    private func moreBlock(_ doc: Binding<BillingDocument>) -> some View {
        let d = doc.wrappedValue
        return VStack(spacing: 0) {
            Rectangle().fill(Palette.line).frame(height: 1)
            Button { showDetails = true } label: {
                moreRow(T("editor.details"), detail: d.discountBasisPoints > 0 ? T("editor.discount.value", d.discountBasisPoints / 100) : "")
            }
            NavigationLink {
                Form {
                    Section(T("editor.note")) {
                        TextField(T("editor.note.placeholder"), text: doc.note, axis: .vertical)
                            .lineLimit(3...10)
                    }
                }
                .navigationTitle(T("editor.note"))
                .navigationBarTitleDisplayMode(.inline)
            } label: {
                moreRow(T("editor.note"), detail: d.note.isEmpty ? "" : "✓")
            }
            NavigationLink {
                Form { AttachmentsSection(doc: doc) }
                    .navigationTitle(T("attach.title"))
                    .navigationBarTitleDisplayMode(.inline)
            } label: {
                moreRow(T("attach.title"), detail: d.photoFileNames.isEmpty && !d.hasSignature
                        ? "" : "\(d.photoFileNames.count + (d.hasSignature ? 1 : 0))")
            }
            if d.kind.isInvoice {
                NavigationLink {
                    PaymentsView(doc: doc)
                } label: {
                    moreRow(T("pay.title"), detail: d.payments.isEmpty ? "" : d.totals.prepaidCents.euro)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func moreRow(_ title: String, detail: String) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title).foregroundStyle(Palette.ink)
                Spacer()
                Text(detail).font(.subheadline).foregroundStyle(Palette.muted).monospacedDigit()
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.faint)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 14)
            Rectangle().fill(Palette.line).frame(height: 1)
        }
        .contentShape(Rectangle())
    }

    private func accept(_ id: UUID, in doc: Binding<BillingDocument>) {
        if let index = doc.wrappedValue.items.firstIndex(where: { $0.id == id }) {
            doc.wrappedValue.items[index].isSuggestion = false
        }
    }
}

/// Belegdaten als Blatt: Nummer, Datum, Leistung, Ziel, Leitweg-ID/Bestellnummer, Rabatt.
struct DocumentDetailsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var doc: BillingDocument

    var body: some View {
        let isInvoice = doc.kind.isInvoice
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text(T("editor.number"))
                        Spacer()
                        TextField(T("editor.number"), text: $doc.number)
                            .multilineTextAlignment(.trailing)
                            .autocorrectionDisabled()
                    }
                    DatePicker(T("editor.date"), selection: $doc.issueDate, displayedComponents: .date)
                    if isInvoice {
                        DatePicker(T("editor.serviceDate"), selection: dateBinding(\.serviceDate), displayedComponents: .date)
                    }
                    DatePicker(isInvoice ? T("editor.due") : T("editor.validUntil"), selection: dateBinding(\.dueDate), displayedComponents: .date)
                    TextField(T("editor.reference"), text: $doc.buyerReference)
                        .autocorrectionDisabled()
                } footer: {
                    Text(T("editor.reference.footer"))
                }
                Section(T("editor.discount")) {
                    Stepper(value: Binding(get: { doc.discountBasisPoints / 100 },
                                           set: { doc.discountBasisPoints = $0 * 100 }), in: 0...50) {
                        Text(T("editor.discount.value", doc.discountBasisPoints / 100))
                    }
                }
                if !doc.customer.name.isEmpty {
                    Section(T("editor.customer")) {
                        PartyFields(party: $doc.customer, showsTax: true)
                    }
                }
            }
            .navigationTitle(T("editor.details"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
        }
    }

    private func dateBinding(_ path: WritableKeyPath<BillingDocument, Date?>) -> Binding<Date> {
        Binding(get: { doc[keyPath: path] ?? .now }, set: { doc[keyPath: path] = $0 })
    }
}

/// Zahlungen einer Rechnung (eine Ebene tiefer).
struct PaymentsView: View {
    @Binding var doc: BillingDocument
    @State private var showPayment = false

    var body: some View {
        Form {
            Section {
                ForEach(doc.payments) { payment in
                    HStack {
                        Text(payment.date.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale)))
                        if !payment.note.isEmpty { Text(payment.note).foregroundStyle(.secondary) }
                        Spacer()
                        Text(payment.amountCents.euro).monospacedDigit()
                    }
                }
                .onDelete { doc.payments.remove(atOffsets: $0) }
                if doc.totals.dueCents > 0, doc.totals.grossCents > 0 {
                    Button(T("pay.add"), systemImage: "eurosign.circle") { showPayment = true }
                    Button(T("pay.full"), systemImage: "checkmark.circle") {
                        doc.payments.append(Payment(date: .now, amountCents: doc.totals.dueCents))
                    }
                }
            } footer: {
                Text(T("sum.due") + ": " + doc.totals.dueCents.euro)
            }
        }
        .navigationTitle(T("pay.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPayment) {
            PaymentSheet(dueCents: doc.totals.dueCents) { payment in
                doc.payments.append(payment)
            }
        }
    }
}

/// Eine Position in der Liste: Titel, Menge × Preis, Netto; KI-Vorschläge deutlich markiert.
struct LineItemRow: View {
    @Environment(\.theme) private var theme
    let item: LineItem
    let isSmallBusiness: Bool

    private var detailLine: String {
        let quantity: String = Input.text(milli: item.quantityMilli) + " " + DocumentPDF.unitText(item.unit)
        let price: String = T("item.qtyAt", quantity, item.unitPriceCents.euro)
        if isSmallBusiness { return price }
        return price + " · " + T("item.taxShort", item.tax.percentText)
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                if item.isSuggestion {
                    Text(T("item.suggestion"))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(Palette.limeInk)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Palette.limeSoft, in: Capsule())
                }
                Text(item.title.isEmpty ? T("item.untitled") : item.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                Text(detailLine)
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                if !item.detail.isEmpty {
                    Text(item.detail).font(.footnote).foregroundStyle(Palette.muted).lineLimit(2)
                }
            }
            Spacer(minLength: 8)
            Text(item.netCents.euro)
                .font(.body.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(item.isSuggestion ? Palette.muted : Palette.ink)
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
                // Abgleich mit 46 Videos: bekannte Kunden zuerst, neuer Kunde auch aus den Kontakten.
                Section(T("customer.new")) {
                    ContactImportButton { newParty = $0 }
                    PartyFields(party: $newParty, showsTax: true)
                    Button(T("customer.use")) {
                        onPick(newParty)
                        dismiss()
                    }
                    .disabled(newParty.name.trimmingCharacters(in: .whitespaces).isEmpty)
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
