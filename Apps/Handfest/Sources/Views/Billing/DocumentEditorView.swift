import SwiftUI
import PDFKit
import PhotoCore

/// Rechnung oder Angebot schreiben (Prüfbericht D1, D2): Kunde, Daten, Positionen und Summen als ruhige Zeilen, darunter
/// Rabatt, Notiz, Fotos und Zahlungen. Unten fest: Summe und EIN Hauptknopf. Änderungen werden sofort gesichert.
/// Ausgestellte Rechnungen sind gesperrt: ansehen, bezahlen, kopieren, stornieren.
struct DocumentEditorView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let documentID: UUID

    private enum Panel: String, Identifiable {
        case customer, articles, measure, details, note, attachments, payments, preview, company
        var id: String { rawValue }
    }

    @State private var doc: BillingDocument?
    @State private var editingItem: LineItem?
    @State private var panel: Panel?
    @State private var showScan = false
    @State private var showSend = false
    @State private var confirmDelete = false
    @State private var confirmCancel = false
    @State private var blockedByFinal: BillingDocument?
    @State private var partialTooMuch = false
    /// Das Angebot bleibt, weil es einen gesendeten Abschlag gibt.
    @State private var showKept = false
    /// Beim Öffnen von „Zahlungen“ gemerkt: War schon alles bezahlt?
    @State private var paidBefore: Bool?
    /// „Als bezahlt markieren“ innerhalb der Skontofrist: erst fragen, welcher Betrag kam.
    @State private var askPaid: PaidQuestion?

    var body: some View {
        Group {
            if let binding = Binding($doc) {
                editor(binding)
            } else {
                ProgressView()
            }
        }
        .alert(T("partial.tooMuch.title"), isPresented: $partialTooMuch) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("partial.tooMuch.message"))
        }
        .onAppear {
            // Immer frisch laden: „Senden“ oder „Umwandeln“ ändern das Dokument im Speicher.
            doc = store.document(documentID)
            // Bildschirmfotos: `-shotOpen send` öffnet gleich „Senden“, `pdf` die Vorschau.
            switch ScreenshotSupport.shotOpen {
            case "send", "sendMissing", "sendStorno": if doc?.kind.isInvoice == true { showSend = true }
            case "pdf", "pdfFinal", "pdfStorno": panel = .preview
            case "measure": panel = .measure
            default: break
            }
        }
        .task {
            // „Mit Aufmaß beginnen“: Erst ist das neue Dokument da, dann kommt das Aufmaß darüber.
            guard navigator.measureFor == documentID else { return }
            navigator.measureFor = nil
            try? await Task.sleep(nanoseconds: 600_000_000)
            panel = .measure
        }
        .onChange(of: doc) { _, new in
            guard let new, new != store.document(documentID) else { return }
            store.save(new)
        }
        .onChange(of: navigator.paid) { _, new in
            // „Rückgängig“ auf „… hat bezahlt.“ ändert die Zahlungen im Speicher; ein alter Stand hier brächte sie zurück.
            if new == nil { reload() }
        }
        .onDisappear {
            // Ein nie ausgefülltes neues Dokument nicht als leere Leiche liegen lassen – aber nur, wenn die Seite
            // wirklich verlassen wurde (nicht, wenn nur „Senden“ oder die Kamera darüber liegt).
            let isStillOpen = (navigator.invoicePath + navigator.offerPath).contains(DocRoute(id: documentID))
            if !isStillOpen, let doc, doc.items.isEmpty, doc.customer.name.isEmpty, doc.sentAt == nil {
                store.delete(doc.id)
            }
        }
    }

    private func reload() { doc = store.document(documentID) }

    private func editor(_ doc: Binding<BillingDocument>) -> some View {
        let value = doc.wrappedValue
        return page(doc)
        .subpage("") { menu(value) }
        .alert(T("editor.cancelInvoice.confirm"), isPresented: $confirmCancel) {
            Button(T("editor.cancelInvoice"), role: .destructive) {
                if let storno = store.cancel(value.id) {
                    reload()
                    navigator.open(storno)
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(naming(value) + "\n" + cancelMessage(value))
        }
        .alert(T("editor.delete.confirm"), isPresented: $confirmDelete) {
            Button(T("editor.delete"), role: .destructive) {
                if store.delete(value.id) {
                    self.doc = nil
                    dismiss()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(naming(value))
        }
        .alert(T("cancel.blocked.title"), isPresented: Binding(get: { blockedByFinal != nil }, set: { if !$0 { blockedByFinal = nil } }),
               presenting: blockedByFinal) { final in
            Button(T("cancel.blocked.open", final.number)) { navigator.open(final) }
            Button(T("common.close"), role: .cancel) {}
        } message: { final in
            Text(T("cancel.blocked.message", final.number))
        }
        .sheet(item: $editingItem) { item in
            LineItemEditor(item: item, isSmallBusiness: store.company.isSmallBusiness) { updated, remember in
                withAnimation(reduceMotion ? nil : .snappy) {
                    if let index = doc.wrappedValue.items.firstIndex(where: { $0.id == updated.id }) {
                        doc.wrappedValue.items[index] = updated
                    } else {
                        doc.wrappedValue.items.append(updated)
                    }
                }
                if remember {
                    var saved = updated
                    saved.id = UUID()
                    saved.isSuggestion = false
                    saved.measurement = nil
                    store.saveArticle(Article(item: saved))
                }
            }
        }
        .sheet(item: $panel, onDismiss: { celebrateIfPaid(value) }) { panelView($0, doc) }
        .paidQuestion($askPaid, today: { _, withSkonto in
            recordPaid(value, withSkonto: withSkonto)
        }, other: { _ in
            paidBefore = false
            panel = .payments
        })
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
                    onClose: { scan.close() },
                    onRetake: {
                        // Keine Auswertung mehr frei: erst schließen, dann die eigene Bezahlseite zeigen.
                        if core.gate.canScan { scan.retake() } else { scan.close(); core.offerPaywallSoon() }
                    },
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

    // MARK: Die Seite

    private func page(_ doc: Binding<BillingDocument>) -> some View {
        let value = doc.wrappedValue
        return FooterPage {
            VStack(alignment: .leading, spacing: 0) {
                notices(value)
                DocumentForm(doc: value.asIssued, company: store.issuer(for: value),
                             actions: store.rights(for: value).edit ? sheetActions(doc) : nil)
                belowForm(value)
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
        } footer: {
            bottomBar(value)
        }
        .alert(T("offer.kept.title"), isPresented: $showKept) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("offer.kept.message", store.sentPartials(of: value).map(\.number).joined(separator: ", ")))
        }
    }

    private func sheetActions(_ doc: Binding<BillingDocument>) -> DocumentForm.Actions {
        DocumentForm.Actions(
            company: { panel = .company },
            customer: { panel = .customer },
            details: { panel = .details },
            item: { editingItem = $0 },
            acceptItem: { id in
                if let index = doc.wrappedValue.items.firstIndex(where: { $0.id == id }) {
                    doc.wrappedValue.items[index].accept()
                }
            },
            acceptAll: { for i in doc.wrappedValue.items.indices where doc.wrappedValue.items[i].isSuggestion { doc.wrappedValue.items[i].accept() } },
            deleteItem: { id in withAnimation { doc.wrappedValue.items.removeAll { $0.id == id } } },
            newItem: {
                editingItem = LineItem(title: "", unitPriceCents: 0, tax: store.company.isSmallBusiness ? .smallBusiness : .full)
            },
            articles: { panel = .articles },
            photo: {
                if core.gate.canScan { showScan = true } else { core.isPaywallPresented = true }
            },
            measure: { panel = .measure },
            note: { panel = .note }
        )
    }

    /// Der beste Moment: Die Seite „… hat bezahlt.“ legt sich darüber.
    private func markPaid(_ value: BillingDocument) {
        if value.skontoOffer(on: .now) != nil {
            askPaid = PaidQuestion(doc: value, name: value.customer.name.isEmpty ? T("doc.noCustomer") : value.customer.name)
        } else {
            recordPaid(value, withSkonto: false)
        }
    }

    private func recordPaid(_ value: BillingDocument, withSkonto: Bool) {
        store.markPaid(value.id, withSkonto: withSkonto)
        reload()
        navigator.celebrate(value.id, in: store)
    }

    /// Unter „Zahlungen“ ganz bezahlt: dieselbe Seite, sobald das Blatt zu ist. `before` ist der Stand davor.
    private func celebrateIfPaid(_ before: BillingDocument) {
        guard paidBefore == false else { return }
        paidBefore = nil
        navigator.celebrate(before.id, in: store)
    }

    @ViewBuilder
    private func panelView(_ panel: Panel, _ doc: Binding<BillingDocument>) -> some View {
        switch panel {
        case .customer:
            CustomerPicker(current: doc.wrappedValue.customer) { party in doc.wrappedValue.customer = party }
        case .articles:
            ArticlePicker { item in
                var copy = item
                copy.id = UUID()
                if store.company.isSmallBusiness { copy.tax = .smallBusiness }
                doc.wrappedValue.items.append(copy)
            }
        case .measure:
            MeasureSheet(start: ScreenshotSupport.measurement, kind: doc.wrappedValue.kind, customer: doc.wrappedValue.customer.name) { item, remember in
                withAnimation(reduceMotion ? nil : .snappy) { doc.wrappedValue.items.append(item) }
                if remember {
                    var saved = item
                    saved.id = UUID()
                    saved.quantityMilli = 1000
                    saved.detail = ""
                    saved.measurement = nil
                    store.saveArticle(Article(item: saved))
                }
            }
        case .details:
            DocumentDetailsSheet(doc: doc)
        case .note:
            NoteSheet(doc: doc, company: store.issuer(for: doc.wrappedValue))
        case .attachments:
            PanelSheet(title: T("attach.title")) { Form { AttachmentsSection(doc: doc) } }
        case .payments:
            NavigationStack { PaymentsView(doc: doc).modifier(DoneButton()) }
        case .preview:
            PDFPreviewSheet(doc: doc.wrappedValue, company: store.issuer(for: doc.wrappedValue))
        case .company:
            NavigationStack { CompanyForm().modifier(DoneButton()) }
        }
    }

    // MARK: Kopfleiste

    private func menu(_ value: BillingDocument) -> some View {
        let rights = store.rights(for: value)
        return Menu {
            Button(T("editor.preview"), systemImage: "eye") { panel = .preview }
            if primary(value) != .send {
                Button(value.sentAt == nil ? T("editor.toSend") : T("editor.sendAgain"), systemImage: "paperplane") { showSend = true }
            }
            if value.kind == .offer {
                let billed = store.finalInvoice(for: value.id)
                if billed == nil, primary(value) != .convert {
                    Button(T("offer.convert"), systemImage: "doc.on.doc") { convert(value) }
                        .disabled(value.items.allSatisfy(\.isSuggestion))
                }
                if billed == nil {
                    Button(T("offer.partialFirstN", DepositSetting.percent), systemImage: "percent") {
                        if let invoice = store.partialInvoice(from: value.id, basisPoints: DepositSetting.basisPoints) {
                            reload()
                            navigator.open(invoice)
                        } else {
                            partialTooMuch = true
                        }
                    }
                    .disabled(value.totals.grossCents <= 0)
                }
                Picker(T("offer.decision"), selection: Binding(
                    get: { value.decision?.rawValue ?? "open" },
                    set: { store.setDecision(OfferDecision(rawValue: $0), for: value.id); reload() }
                )) {
                    Text(T("ofilter.open")).tag("open")
                    Text(T("ofilter.accepted")).tag("accepted")
                    Text(T("ofilter.declined")).tag("declined")
                }
                .pickerStyle(.menu)
            }
            if rights.pay, primary(value) != .paid {
                Button(T("pay.full"), systemImage: "checkmark.circle") { markPaid(value) }
            }
            Button(!rights.edit ? T("editor.copyAsNew") : T("editor.duplicate"), systemImage: "plus.square.on.square") {
                guard NewDocument.mayDuplicate(value.id, store: store, core: core) else { return }
                if let copy = store.duplicate(value.id) { navigator.open(copy) }
            }
            if rights.edit {
                Button(T("more.letterhead.edit"), systemImage: "building.2") { panel = .company }
            }
            if rights.cancel {
                Button(T("editor.cancelInvoice"), systemImage: "arrow.uturn.backward") {
                    blockedByFinal = store.finalInvoiceBlockingCancel(of: value.id)
                    if blockedByFinal == nil { confirmCancel = true }
                }
            }
            // Ausgestellte Rechnungen lassen sich nicht löschen, nur stornieren (Prüfbericht P4).
            if rights.delete {
                Button(T("editor.delete"), systemImage: "trash", role: .destructive) { confirmDelete = true }
            } else if !store.sentPartials(of: value).isEmpty {
                // Statt eines fehlenden Knopfs der Grund: Ohne das Angebot zöge die Schlussrechnung den Abschlag nicht mehr ab.
                Button(T("editor.delete"), systemImage: "trash") { showKept = true }
            }
        } label: {
            RoundIcon(symbol: "ellipsis").accessibilityLabel(T("editor.more"))
        }
    }

    // MARK: Hinweise über dem Formular

    @ViewBuilder
    private func notices(_ value: BillingDocument) -> some View {
        if store.isLocked(value) {
            NoticeLine(symbol: "lock", text: lockText(value))
        } else if let final = store.finalInvoiceBlockingSend(of: value) {
            NoticeLine(symbol: "exclamationmark.circle", text: T("partial.tooLate", final.number))
        }
        let open = value.sentAt == nil ? store.openDeductions(of: value) : []
        if !open.isEmpty {
            NoticeLine(symbol: "exclamationmark.circle", text: T("final.openDeduction", open.map(\.number).joined(separator: ", ")))
        }
        let drafts = store.undeductedPartials(of: value)
        if !drafts.isEmpty {
            NoticeLine(symbol: "exclamationmark.circle", text: T("final.draftPartial", drafts.map(\.number).joined(separator: ", ")))
        }
        let paid = store.paidCancelledInvoices(before: value)
        if !paid.isEmpty {
            let cents = paid.reduce(0) { $0 + $1.paidCents }
            NoticeLine(symbol: "exclamationmark.circle", text: T("copy.paidOriginal", paid.map(\.number).joined(separator: ", "), cents.euro))
        }
        if value.hasMixedTaxStatus {
            NoticeLine(symbol: "exclamationmark.circle", text: T("final.mixedTax"))
        }
    }

    /// Worum es geht: Nummer und Kunde, damit nichts verwechselt wird.
    private func naming(_ value: BillingDocument) -> String {
        value.number + " · " + (value.customer.name.isEmpty ? T("doc.noCustomer") : value.customer.name)
    }

    private func cancelMessage(_ value: BillingDocument) -> String {
        let message = T("editor.cancelInvoice.message")
        guard value.paidCents > 0 else { return message }
        return message + " " + T("editor.cancelInvoice.paid", value.paidCents.euro)
    }

    private func lockText(_ value: BillingDocument) -> String {
        if let original = value.cancelsNumber { return T("lock.storno", original) }
        if let storno = value.cancelledByNumber { return T("lock.cancelled", storno) }
        if value.sentAt == nil {
            if let final = store.finalInvoiceBlockingCancel(of: value.id) { return T("cancel.blocked.message", final.number) }
            return T("lock.paid")
        }
        let date = (value.sentAt ?? value.issueDate).formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale))
        return T("lock.sent", date)
    }

    // MARK: Fotos und Zahlungen

    @ViewBuilder
    private func belowForm(_ value: BillingDocument) -> some View {
        let attached = value.photoFileNames.count + (value.hasSignature ? 1 : 0)
        if store.rights(for: value).edit {
            FormRow(action: { panel = .attachments }, minHeight: 53) {
                DetailLine(title: T("attach.title"), detail: attached == 0 ? "" : "\(attached)")
            }
        }
        if value.kind.isInvoice, value.cancelsNumber == nil, value.cancelledByNumber == nil {
            FormRow(action: {
                paidBefore = store.status(of: value) == .paid
                panel = .payments
            }, minHeight: 53) {
                DetailLine(title: T("pay.title"), detail: value.payments.isEmpty ? "" : value.paidCents.euro)
            }
        }
        if value.kind == .offer {
            Text(T("offer.convert.footer"))
                .font(.app(.footnote))
                .foregroundStyle(Palette.muted)
                .padding(.top, 12)
        }
    }

    // MARK: Unterer Bereich: Summe und ein Hauptknopf

    private enum Primary { case send, convert, openInvoice, remind, paid, settled, sendAgain }

    private func primary(_ value: BillingDocument) -> Primary {
        if value.kind == .offer {
            if store.finalInvoice(for: value.id) != nil { return .openInvoice }
            // Gesendet oder angenommen: jetzt ist das Umwandeln dran; ein Entwurf wird erst gesendet.
            return value.decision == .accepted || (value.decision == nil && value.sentAt != nil) ? .convert : .send
        }
        if store.rights(for: value).pay { return store.status(of: value) == .overdue ? .remind : .paid }
        // Bezahlt: Es ist nichts mehr zu tun; „Erneut senden“ steht im Menü.
        if value.sentAt != nil, store.status(of: value) == .paid, !value.payments.isEmpty { return .settled }
        return value.sentAt == nil && value.cancelledByNumber == nil ? .send : .sendAgain
    }

    @ViewBuilder
    private func bottomBar(_ value: BillingDocument) -> some View {
        if primary(value) == .settled { settledLine(value) } else { sumAndButton(value) }
    }

    /// Bezahlt: nur noch die gute Nachricht, ohne Knopf.
    private func settledLine(_ value: BillingDocument) -> some View {
        let date = value.payments.map(\.date).max() ?? value.issueDate
        let day = date.formatted(.dateTime.day().month(.wide).locale(LanguageSettings.shared.locale)).unbroken
        return SideBySide(alignment: .firstTextBaseline) {
            Text(value.isPaidWithSkonto ? T("pay.receivedSkonto", day) : T("pay.received", day)).font(.app(.body)).foregroundStyle(Palette.muted)
        } trailing: {
            Text(value.paidCents.euro)
                .font(.appSize(32, .regular, relativeTo: .title))
                .monospacedDigit()
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(minHeight: 56)
        .accessibilityElement(children: .combine)
    }

    private func sumAndButton(_ value: BillingDocument) -> some View {
        let sums = DocumentSums(value) { $0.euroInText }
        return SumAndButton(title: sums.total.title, amount: sums.total.cents.euro) {
            switch primary(value) {
            case .send:
                Button(T("editor.next")) { showSend = true }.buttonStyle(InkPillStyle())
            case .sendAgain, .settled:
                Button(T("editor.sendAgain")) { showSend = true }.buttonStyle(InkPillStyle())
            case .remind:
                Button(T("invoices.remind")) { showSend = true }.buttonStyle(InkPillStyle())
            case .paid:
                Button(T("pay.full")) { markPaid(value) }.buttonStyle(InkPillStyle())
            case .convert:
                Button(T("offer.convert")) { convert(value) }
                    .buttonStyle(InkPillStyle())
                    .disabled(value.items.allSatisfy(\.isSuggestion))
            case .openInvoice:
                Button(T("offer.openInvoice")) {
                    if let invoice = store.finalInvoice(for: value.id) { navigator.open(invoice) }
                }
                .buttonStyle(InkPillStyle())
            }
        }
    }

    /// Ein Tipp: Das Angebot gilt als angenommen, die Rechnung öffnet sich.
    private func convert(_ offer: BillingDocument) {
        guard let invoice = store.convertToInvoice(offer.id) else { return }
        Haptics.tap()
        reload()
        navigator.open(invoice)
    }
}

/// Eine leise Zeile mit Zeichen über dem Formular (gesperrt, Abschlag noch offen).
struct NoticeLine: View {
    let symbol: String
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: symbol).font(.app(.footnote, .semibold)).accessibilityHidden(true)
            Text(text).font(.app(.footnote))
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.muted)
        .padding(.bottom, 12)
        .accessibilityElement(children: .combine)
    }
}

/// „Fertig“ oben rechts für Seiten, die als Blatt von unten kommen.
struct DoneButton: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(T("common.done")) { dismiss() }
            }
        }
    }
}

struct PanelSheet<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        NavigationStack {
            content()
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .modifier(DoneButton())
        }
    }
}

/// Notiz auf dem Dokument; fehlende Steuerhinweise (§ 19, § 13b) mit einem Tipp einsetzen.
struct NoteSheet: View {
    @Binding var doc: BillingDocument
    let company: Company

    var body: some View {
        let missing = TaxNote.missing(in: doc, company: company)
        PanelSheet(title: T("editor.note")) {
            Form {
                Section {
                    TextField(T("editor.note.placeholder"), text: $doc.note, axis: .vertical)
                        .lineLimit(3...10)
                } footer: {
                    if doc.kind.isInvoice, TaxNote.contradicts(doc, company: company) {
                        Text(T("note.contradiction")).foregroundStyle(Palette.alert)
                    }
                }
                if doc.kind.isInvoice {
                    ForEach(missing.filter { !doc.note.contains(T($0.textKey)) }, id: \.self) { note in
                        Section {
                            Button(T("note.insert")) { doc.addNote(T(note.textKey)) }
                        } footer: {
                            Text(T(note.textKey))
                        }
                    }
                }
                if doc.kind.isInvoice, doc.cancelsNumber == nil {
                    Section {
                        Toggle(T("hint.toggle"), isOn: Binding(get: { doc.showsHomeownerHints }, set: { doc.homeownerHints = $0 }))
                            .toggleStyle(InkSwitchStyle())
                        ForEach(doc.hintTexts(DocumentPDF.euro), id: \.self) { text in
                            Text(text).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                        }
                    } footer: {
                        Text(T("hint.footer"))
                    }
                }
            }
        }
    }
}

/// Belegdaten als Blatt: Nummer, Datum, Leistung, Ziel, Leitweg-ID/Bestellnummer, Rabatt.
struct DocumentDetailsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var doc: BillingDocument
    /// Aus der Prüfliste: dieses Feld ist gemeint und gleich aktiv.
    var focus: ChecklistItem.Key?
    @FocusState private var focused: ChecklistItem.Key?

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
                            .focused($focused, equals: .number)
                    }
                    DatePicker(T("editor.date"), selection: $doc.issueDate, displayedComponents: .date)
                    if isInvoice { serviceRows }
                    DatePicker(isInvoice ? T("editor.due") : T("editor.validUntil"), selection: dateBinding(\.dueDate), displayedComponents: .date)
                    TextField(T("editor.reference"), text: $doc.buyerReference)
                        .autocorrectionDisabled()
                        .focused($focused, equals: .buyerReference)
                } footer: {
                    Text(T("editor.reference.footer").keepsHyphen)
                }
                if isInvoice, doc.cancelsNumber == nil { skontoSection }
                Section(T("editor.discount")) {
                    Stepper(value: Binding(get: { doc.discountBasisPoints / 100 },
                                           set: { doc.discountBasisPoints = $0 * 100 }), in: 0...50) {
                        Text(T("editor.discount.value", doc.discountBasisPoints / 100))
                    }
                }
            }
            .onAppear {
                // Die Felder zeigen immer ein Datum; fehlt es im Dokument, wird das gezeigte auch wirklich eingetragen.
                // Ein Abschlag vor der Arbeit hat keines, und das ist keine Lücke.
                if isInvoice, doc.serviceDate == nil, !doc.isServicePending { doc.serviceDate = doc.issueDate }
                if focus == .dueDate, doc.dueDate == nil { doc.dueDate = Calendar.current.date(byAdding: .day, value: 14, to: doc.issueDate) }
                focused = focus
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

    // MARK: Leistung und Skonto

    @ViewBuilder
    private var serviceRows: some View {
        if doc.kind == .partialInvoice {
            Toggle(T("editor.servicePending"), isOn: Binding(get: { doc.isServicePending }, set: { setPending($0) }))
                .toggleStyle(InkSwitchStyle())
        }
        if !doc.isServicePending {
            DatePicker(doc.serviceEnd == nil ? T("editor.serviceDate") : T("editor.serviceStart"), selection: serviceStart, displayedComponents: .date)
            Toggle(T("editor.serviceDays"), isOn: Binding(get: { doc.serviceEnd != nil }, set: { on in
                doc.serviceEnd = on ? (doc.serviceDate ?? doc.issueDate) : nil
            }))
            .toggleStyle(InkSwitchStyle())
            if doc.serviceEnd != nil {
                DatePicker(T("editor.serviceEnd"), selection: dateBinding(\.serviceEnd), displayedComponents: .date)
            }
        }
    }

    private func setPending(_ on: Bool) {
        doc.servicePending = on ? true : nil
        doc.serviceDate = on ? nil : doc.issueDate
        doc.serviceEnd = nil
    }

    /// Rückt der Beginn hinter das Ende, geht das Ende mit.
    private var serviceStart: Binding<Date> {
        Binding(get: { doc.serviceDate ?? .now }, set: { start in
            doc.serviceDate = start
            if let end = doc.serviceEnd, end < start { doc.serviceEnd = start }
        })
    }

    private var skontoSection: some View {
        Section {
            Toggle(T("editor.skonto"), isOn: Binding(get: { doc.skonto != nil }, set: { on in
                doc.skonto = on ? Skonto.suggested(for: doc) : nil
            }))
            .toggleStyle(InkSwitchStyle())
            if let skonto = doc.skonto {
                Stepper(value: Binding(get: { skonto.basisPoints }, set: { doc.skonto?.basisPoints = $0 }), in: 50...1_000, step: 50) {
                    Text(T("editor.skonto.percent", skonto.percentText))
                }
                Stepper(value: Binding(get: { skonto.days }, set: { doc.skonto?.days = $0 }), in: 1...90) {
                    Text(T("editor.skonto.days", skonto.days))
                }
            }
        } footer: {
            Text(doc.skontoText(money: DocumentPDF.euro, date: DocumentPDF.date) ?? T("editor.skonto.footer"))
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
    @State private var askPaid: PaidQuestion?

    var body: some View {
        Form {
            Section {
                ForEach(doc.payments) { payment in
                    HStack {
                        Text(payment.date.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale)))
                        if !payment.note.isEmpty { Text(payment.note).foregroundStyle(Palette.muted) }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(payment.amountCents.euro).monospacedDigit()
                            if let skonto = payment.skontoCents, skonto > 0 {
                                Text(T("editor.skonto") + ": " + skonto.euro)
                                    .font(.app(.footnote)).monospacedDigit().foregroundStyle(Palette.muted)
                            }
                        }
                    }
                }
                .onDelete { offsets in doc.removePayments(Set(offsets.map { doc.payments[$0].id })) }
                if let rest = doc.skontoRest {
                    Button(T("pay.skonto.acceptRest", rest.euro), systemImage: "percent") { doc.acceptRestAsSkonto() }
                }
                // Erst senden, dann bezahlen: Vorher ist die Rechnung noch änderbar.
                if doc.sentAt != nil, doc.totals.dueCents > 0, doc.totals.grossCents > 0 {
                    Button(T("pay.add"), systemImage: "eurosign.circle") { showPayment = true }
                    Button(T("pay.full"), systemImage: "checkmark.circle") {
                        if doc.skontoOffer(on: .now) != nil {
                            askPaid = PaidQuestion(doc: doc, name: doc.number)
                        } else {
                            doc.payments.append(Payment(date: .now, amountCents: doc.totals.dueCents))
                        }
                    }
                }
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("sum.due") + ": " + doc.totals.dueCents.euro)
                    if doc.sentAt == nil { Text(T("pay.draftHint")) }
                }
            }
        }
        .navigationTitle(T("pay.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPayment) {
            PaymentSheet(doc: doc) { payment in
                doc.payments.append(payment)
            }
        }
        .paidQuestion($askPaid, today: { _, withSkonto in
            let day = Date.now
            if withSkonto, let offer = doc.skontoOffer(on: day) {
                doc.payments.append(Payment(date: day, amountCents: offer.payCents, skontoCents: offer.skontoCents))
            } else {
                doc.payments.append(Payment(date: day, amountCents: doc.totals.dueCents))
            }
        }, other: { _ in showPayment = true })
    }
}

/// Eine Position in der Liste: Titel, Menge × Preis, Netto; KI-Vorschläge deutlich markiert.
struct LineItemRow: View {
    let item: LineItem
    let isSmallBusiness: Bool
    /// Steht schon auf der Seite, dass alles Vorschläge sind, braucht nicht jede Zeile den Hinweis.
    var showsBadge = true
    /// Beim Schreiben: Eine gemessene Wand steht größer da, daneben ihre Fläche mal Preis. Artikel und Vorschläge zeigen sie klein.
    var isCalm = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Die gemessene Wand, wenn sie groß unter der Position steht.
    private var largeSketch: SiteMeasurement? { isCalm && !item.isSuggestion ? item.sketch : nil }

    private var detailLine: String {
        if item.unit == .lumpSum, item.quantityMilli == 1000 { return DocumentPDF.unitText(item.unit) + taxText }
        return T("item.qtyAt", item.quantityText, item.unitPriceCents.euro.unbroken) + taxText
    }

    /// Der Regelsatz versteht sich von selbst und steht unter den Positionen; nur Abweichungen stehen an der Zeile.
    private var taxText: String {
        if isSmallBusiness || item.tax == .full { return "" }
        if item.tax.category == .reverseCharge { return " · § 13b" }
        return " · " + T("item.taxShort", item.tax.percentText)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            words
            if let sketch = largeSketch { figure(sketch) }
        }
        .accessibilityElement(children: .combine)
    }

    /// Die Wand im Maß ist die Menge: „10,11 m²“, daneben mal Preis.
    private func figure(_ sketch: SiteMeasurement) -> some View {
        SideBySide {
            WallMini(measurement: sketch, size: CGSize(width: 126, height: 64))
        } trailing: {
            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 0) {
                Text(item.quantityText).font(.appSize(24, .light, relativeTo: .title2)).foregroundStyle(Palette.ink)
                Text("× " + item.unitPriceCents.euro.unbroken + taxText).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            }
            .monospacedDigit()
        }
    }

    private var words: some View {
        SideBySide(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 3) {
                if item.isSuggestion, showsBadge {
                    Text(T("item.suggestion"))
                        .font(.app(.footnote, .semibold))
                        .foregroundStyle(Palette.muted)
                }
                Text(item.title.isEmpty ? T("item.untitled") : item.title)
                    .font(.app(.body, .medium))
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                // Mit großer Skizze steht die Menge mal Preis dort.
                if largeSketch == nil {
                    Text(detailLine)
                        .font(.app(.subheadline))
                        .foregroundStyle(Palette.muted)
                }
                // Der Rechenweg steht schon in der kleinen Skizze (und im PDF).
                if !item.detail.isEmpty, item.detail != item.sketch?.text {
                    Text(item.detail).font(.app(.footnote)).foregroundStyle(Palette.muted).lineLimit(4)
                }
            }
        } trailing: {
            // Unter dem Betrag die gemessene Wand, groß genug, um sie wiederzuerkennen.
            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 8) {
                Text(item.netCents.euro)
                    .font(.app(.body, item.isSuggestion ? .regular : .medium))
                    .monospacedDigit()
                    .foregroundStyle(item.isSuggestion ? Palette.muted : Palette.ink)
                if largeSketch == nil, let sketch = item.sketch {
                    WallMini(measurement: sketch, background: item.isSuggestion ? Palette.soft : Palette.canvas, size: CGSize(width: 104, height: 63))
                }
            }
        }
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

    private var net: Int? { Input.lineNet(quantity: quantity, price: price) }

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
                            .font(.app(.subheadline))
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
                    if let net {
                        Text(T("item.netPreview", net.euro))
                    } else {
                        Text(T("item.invalid"))
                    }
                }
                Section {
                    Toggle(T("item.labour"), isOn: Binding(get: { item.countsAsLabour }, set: { item.isLabour = $0 }))
                        .toggleStyle(InkSwitchStyle())
                } footer: {
                    Text(T("item.labour.footer"))
                }
                Section {
                    Toggle(T("item.remember"), isOn: $remember)
                        .toggleStyle(InkSwitchStyle())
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
                        saved.accept()
                        onSave(saved, remember)
                        dismiss()
                    }
                    .disabled(item.title.trimmingCharacters(in: .whitespaces).isEmpty || net == nil)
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
    @State private var current: Party
    @State private var search = ""
    @State private var newParty = Party()

    init(current: Party = Party(), onPick: @escaping (Party) -> Void) {
        self.onPick = onPick
        _current = State(initialValue: current)
    }

    var body: some View {
        NavigationStack {
            Form {
                // Steht schon ein Kunde auf dem Blatt, lässt sich seine Anschrift hier direkt berichtigen.
                if !current.name.isEmpty, search.isEmpty {
                    Section(T("editor.customer.edit")) {
                        PartyFields(party: $current, showsTax: true)
                        Button(T("customer.use")) {
                            onPick(current)
                            dismiss()
                        }
                        .disabled(current.name.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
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
                                        Text(customer.party.city).font(.app(.footnote)).foregroundStyle(Palette.muted)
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
                        .foregroundStyle(Palette.muted)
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

/// Zahlung erfassen (auch Teilzahlung). In der Skontofrist steht der Betrag mit Abzug zum Antippen da; passt er genau, gilt die
/// Rechnung als bezahlt mit Skonto. Fehlt sonst ein kleiner Rest, fragt das Blatt, ob er Skonto ist oder offen bleibt.
struct PaymentSheet: View {
    @Environment(\.dismiss) private var dismiss
    let doc: BillingDocument
    let onSave: (Payment) -> Void
    @State private var amount = ""
    @State private var date = Date.now
    @State private var note = ""
    /// Zahlung, bei der ein kleiner Rest fehlt.
    @State private var short: Payment?

    private var dueCents: Int { doc.totals.dueCents }

    private func save() {
        guard let cents = Input.payment(amount, dueCents: dueCents) else { return }
        var payment = Payment(date: date, amountCents: cents, note: note)
        switch doc.skontoOutcome(paying: cents, on: date) {
        case .ask:
            short = payment
            return
        case .granted(let skonto):
            payment.skontoCents = skonto
        case .none:
            break
        }
        finish(payment)
    }

    private func finish(_ payment: Payment) {
        onSave(payment)
        dismiss()
    }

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
                if let offer = doc.skontoOffer(on: date) {
                    Button(T("pay.skonto.fill", offer.payCents.euro)) { amount = Input.text(cents: offer.payCents) }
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
                    Button(T("common.save")) { save() }
                    .disabled(Input.payment(amount, dueCents: dueCents) == nil)
                }
            }
            .alert(T("pay.skonto.ask"), isPresented: Binding(get: { short != nil }, set: { if !$0 { short = nil } }), presenting: short) { payment in
                Button(T("pay.skonto.accept")) {
                    var accepted = payment
                    accepted.skontoCents = dueCents - payment.amountCents
                    finish(accepted)
                }
                Button(T("pay.skonto.keep")) { finish(payment) }
                Button(T("common.cancel"), role: .cancel) {}
            } message: { payment in
                if let skonto = doc.skonto {
                    Text(T("pay.skonto.ask.message", (dueCents - payment.amountCents).euro, skonto.percentText, ScalePen.shortDate(skonto.lastDay(from: doc.issueDate))))
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// PDF-Vorschau.
struct PDFPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let doc: BillingDocument
    let company: Company

    var body: some View {
        NavigationStack {
            PDFKitView(data: SendFiles.pdf(doc: doc, company: company).data)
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
