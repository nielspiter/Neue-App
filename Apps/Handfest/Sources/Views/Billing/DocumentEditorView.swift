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
    let documentID: UUID

    private enum Panel: String, Identifiable {
        case customer, articles, measure, details, note, attachments, payments, preview, company
        var id: String { rawValue }
    }

    @State private var doc: BillingDocument?
    @State private var editingItem: LineItem?
    @State private var panel: Panel?
    @State private var showScan = false
    /// „Eigene Position schreiben“ nach einem Foto ohne Arbeit: öffnet sich, sobald die Kamera ganz geschlossen ist.
    @State private var writesOwnItem = false
    @State private var confirmDelete = false
    @State private var confirmCancel = false
    @State private var blockedByFinal: BillingDocument?
    @State private var partialTooMuch = false
    /// Das Angebot bleibt, weil es einen gesendeten Abschlag gibt.
    @State private var showKept = false
    /// Beim Öffnen von „Zahlungen“ gemerkt, wenn noch etwas offen war: wie viele Zahlungen es gab.
    @State private var paymentsBefore: Int?
    /// „Als bezahlt markieren“ bei vereinbartem Skonto: erst fragen, wie viel kam und wann.
    @State private var payingID: UUID?
    /// Eben gelöschte Position; einige Sekunden lang lässt sie sich zurückholen.
    @State private var removed: RemovedItem?

    private struct RemovedItem: Identifiable {
        let id = UUID()
        let item: LineItem
        let index: Int
    }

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
            case "send", "sendMissing", "sendGaps", "sendStorno": if doc?.kind.isInvoice == true { navigator.send(documentID) }
            case "pdf", "pdfFinal", "pdfStorno": panel = .preview
            case "measure": panel = .measure
            case "skonto": payingID = documentID
            case "item": editingItem = doc?.items.first
            case "payments": panel = .payments
            case "attachments": panel = .attachments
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
        .task {
            // Ebenso „Eigene Position schreiben“ nach einem Foto ohne Arbeit.
            guard navigator.writeItemFor == documentID else { return }
            navigator.writeItemFor = nil
            try? await Task.sleep(nanoseconds: 600_000_000)
            editingItem = newItem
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
            if !isStillOpen, let doc, doc.isUntouchedDraft {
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
            LineItemEditor(item: item, isSmallBusiness: store.company.isSmallBusiness,
                           onDelete: deletion(of: item.id, from: doc)) { updated, remember in
                withMotion {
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
        .sheet(item: $panel, onDismiss: {
            celebrateIfPaid(value)
            navigator.askNumberIfNeeded(store)
        }) { panelView($0, doc) }
        .modifier(PartPaymentSheet(id: $payingID))
        // Das Blatt sichert selbst; hier den neuen Stand holen, bevor ein alter ihn überschreibt.
        .onChange(of: payingID) { _, new in if new == nil { reload() } }
        .fullScreenCover(isPresented: $showScan, onDismiss: {
            guard writesOwnItem else { return }
            writesOwnItem = false
            editingItem = newItem
        }) {
            TradeGate(onClose: { showScan = false }) {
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
                        },
                        onWriteOwn: {
                            writesOwnItem = true
                            scan.close()
                        }
                    )
                }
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
            VStack(spacing: 10) {
                if let removed, store.rights(for: value).edit {
                    UndoBar(title: removed.item.title.isEmpty ? T("item.untitled") : removed.item.title) { restore(removed, to: doc) }
                        .transition(.opacity)
                }
                bottomBar(value)
            }
        }
        .task(id: removed?.id) {
            guard removed != nil else { return }
            try? await Task.sleep(nanoseconds: UndoBar.seconds * 1_000_000_000)
            if !Task.isCancelled { withMotion { removed = nil } }
        }
        .alert(T("offer.kept.title"), isPresented: $showKept) {
            Button(T("common.close"), role: .cancel) {}
        } message: {
            Text(T("offer.kept.message", store.sentPartials(of: value).map(\.number).joined(separator: ", ")))
        }
    }

    private func removeItem(_ id: UUID, from doc: Binding<BillingDocument>) {
        guard let index = doc.wrappedValue.items.firstIndex(where: { $0.id == id }) else { return }
        withMotion {
            removed = RemovedItem(item: doc.wrappedValue.items[index], index: index)
            doc.wrappedValue.items.remove(at: index)
        }
    }

    /// Der Weg zum Löschen im Blatt der Position; eine neue Position gibt es noch nicht.
    private func deletion(of id: UUID, from doc: Binding<BillingDocument>) -> (() -> Void)? {
        guard doc.wrappedValue.items.contains(where: { $0.id == id }) else { return nil }
        return { removeItem(id, from: doc) }
    }

    private func restore(_ removed: RemovedItem, to doc: Binding<BillingDocument>) {
        withMotion {
            doc.wrappedValue.restoreItem(removed.item, at: removed.index)
            self.removed = nil
        }
    }

    private var newItem: LineItem {
        LineItem(title: "", unitPriceCents: 0, tax: store.company.isSmallBusiness ? .smallBusiness : .full)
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
            deleteItem: { id in removeItem(id, from: doc) },
            newItem: { editingItem = newItem },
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
        guard store.markPaidIfClear(value.id) else {
            payingID = value.id
            return
        }
        reload()
        navigator.celebrate(value.id, in: store)
    }

    /// Unter „Zahlungen“ ganz bezahlt: dieselbe Seite, sobald das Blatt zu ist. `before` ist der Stand davor.
    private func celebrateIfPaid(_ before: BillingDocument) {
        guard let count = paymentsBefore else { return }
        paymentsBefore = nil
        // Nur neues Geld wird gefeiert, nicht ein nachträglich anerkannter Rest oder ein geänderter Tag.
        guard let now = store.document(before.id), now.payments.count > count else { return }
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
                withMotion { doc.wrappedValue.items.append(item) }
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
                Button(value.sentAt == nil ? T("editor.toSend") : T("editor.sendAgain"), systemImage: "paperplane") { navigator.send(documentID) }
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
        let date = (value.sentAt ?? value.issueDate).formatted(.inApp.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale))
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
                paymentsBefore = store.status(of: value) == .paid ? nil : value.payments.count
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
        let day = date.formatted(.inApp.day().month(.wide).locale(LanguageSettings.shared.locale)).unbroken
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
                Button(T("editor.next")) { navigator.send(documentID) }.buttonStyle(InkPillStyle())
            case .sendAgain, .settled:
                Button(T("editor.sendAgain")) { navigator.send(documentID) }.buttonStyle(InkPillStyle())
            case .remind:
                Button(T("invoices.remind")) { navigator.send(documentID) }.buttonStyle(InkPillStyle())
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
                .formGround()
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
    @Environment(BillingStore.self) private var store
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
                    DatePicker(T("editor.date"), selection: issueDate, displayedComponents: .date)
                    if isInvoice { serviceRows }
                    DatePicker(isInvoice ? T("editor.due") : T("editor.validUntil"), selection: dateBinding(\.dueDate), displayedComponents: .date)
                    if let due = doc.dueDate, doc.issueDate.days(to: due) > 1 { term(to: due) }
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
                if focus == .dueDate, doc.dueDate == nil { doc.dueDate = Calendar.inApp.date(byAdding: .day, value: 14, to: doc.issueDate) }
                focused = focus
            }
            .formGround()
            .navigationTitle(T("editor.details"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.done")) { dismiss() }
                }
            }
        }
    }

    /// Die Frist als Maßband, wie auf der Rechnung: Es wächst mit dem gewählten Tag.
    private func term(to due: Date) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(TermRuler.text(doc.issueDate.days(to: due))).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
            TermRuler(start: doc.issueDate, end: due)
        }
        .padding(.vertical, 4)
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

    /// Mit dem Rechnungsdatum rückt die Frist gleich lang mit: „14 Tage“ bleiben 14 Tage.
    private var issueDate: Binding<Date> {
        Binding(get: { doc.issueDate }, set: { day in
            doc.moveDate(to: day, paymentDays: doc.kind == .offer ? 30 : store.company.paymentDays)
        })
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
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var doc: BillingDocument
    @State private var showPayment = false
    /// Eben gelöscht: Solange sich danach nichts geändert hat, holt „Rückgängig“ den Stand davor zurück.
    @State private var removed: RemovedPayment?

    private struct RemovedPayment: Identifiable {
        let id = UUID()
        let title: String
        let before: [Payment]
        let after: [Payment]
    }

    private func remove(_ ids: Set<UUID>) {
        let before = doc.payments
        guard let first = before.first(where: { ids.contains($0.id) }) else { return }
        withMotion {
            doc.removePayments(ids)
            removed = RemovedPayment(title: first.amountCents.euro, before: before, after: doc.payments)
        }
    }

    /// Der Zahltag lässt sich auch später noch ändern.
    private func day(of payment: Payment) -> Binding<Date> {
        Binding(get: { doc.payments.first { $0.id == payment.id }?.date ?? payment.date }, set: { new in
            guard let index = doc.payments.firstIndex(where: { $0.id == payment.id }) else { return }
            doc.payments[index].date = new
        })
    }

    var body: some View {
        Form {
            Section {
                ForEach(doc.payments) { payment in
                    paymentRow(payment)
                }
                .onDelete { offsets in remove(Set(offsets.map { doc.payments[$0].id })) }
                if let rest = doc.skontoRest {
                    Button(T("pay.skonto.acceptRest", rest.euro), systemImage: "percent") { doc.acceptRestAsSkonto() }
                }
                // Erst senden, dann bezahlen: Vorher ist die Rechnung noch änderbar.
                if doc.sentAt != nil, doc.totals.dueCents > 0, doc.totals.grossCents > 0 {
                    Button(T("pay.add"), systemImage: "eurosign.circle") { showPayment = true }
                    Button(T("pay.full"), systemImage: "checkmark.circle") {
                        if doc.asksBeforePaid { showPayment = true } else { doc.settle(withSkonto: false, on: .now) }
                    }
                }
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("sum.due") + ": " + doc.totals.dueCents.euro)
                    if doc.sentAt == nil { Text(T("pay.draftHint")) }
                }
            }
        }
        .formGround()
        .navigationTitle(T("pay.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPayment) {
            PaymentSheet(doc: doc) { doc.payments = $0 }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let removed, doc.payments == removed.after {
                UndoBar(title: removed.title) {
                    withMotion {
                        doc.payments = removed.before
                        self.removed = nil
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Palette.canvas)
                .transition(.opacity)
            }
        }
        .task(id: removed?.id) {
            guard removed != nil else { return }
            try? await Task.sleep(nanoseconds: UndoBar.seconds * 1_000_000_000)
            if !Task.isCancelled { withMotion { removed = nil } }
        }
    }

    private func paymentRow(_ payment: Payment) -> some View {
        SideBySide {
            HStack {
                DatePicker(T("pay.date"), selection: day(of: payment), displayedComponents: .date).labelsHidden()
                if !payment.note.isEmpty { Text(payment.note).foregroundStyle(Palette.muted) }
            }
        } trailing: {
            HStack(spacing: 4) {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(payment.amountCents.euro).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
                    if let skonto = payment.skontoCents, skonto > 0 {
                        Text(T("editor.skonto") + ": " + skonto.euro)
                            .font(.app(.footnote)).monospacedDigit().foregroundStyle(Palette.muted)
                    }
                }
                // Sehr große Schrift: der Papierkorb am rechten Rand und nicht größer als seine Tippfläche, sonst klebt er am Betrag.
                if typeSize.isAccessibilitySize { Spacer(minLength: 20) }
                Button { remove([payment.id]) } label: {
                    Image(systemName: "trash")
                        .font(typeSize.isAccessibilitySize ? Font.system(size: 28) : Font.app(.body))
                        .foregroundStyle(Palette.muted)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(T("pay.remove", payment.amountCents.euro))
            }
        }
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
    /// Nur bei einem Eintrag, den es schon gibt.
    let onDelete: (() -> Void)?
    let onSave: (LineItem, Bool) -> Void
    /// So wurde das Blatt geöffnet: Nur bei Änderungen fragt es vor dem Schließen nach.
    private let original: LineItem
    @State private var asksDiscard = false
    @State private var item: LineItem
    @State private var quantity: String
    @State private var price: String
    @State private var remember = false

    private var net: Int? { Input.lineNet(quantity: quantity, price: price) }

    init(item: LineItem, isSmallBusiness: Bool, onDelete: (() -> Void)? = nil, onSave: @escaping (LineItem, Bool) -> Void) {
        self.isSmallBusiness = isSmallBusiness
        self.onDelete = onDelete
        self.onSave = onSave
        original = item
        _item = State(initialValue: item)
        _quantity = State(initialValue: Input.text(milli: item.quantityMilli))
        _price = State(initialValue: Self.priceText(item))
    }

    private static func priceText(_ item: LineItem) -> String { item.unitPriceCents == 0 ? "" : Input.text(cents: item.unitPriceCents) }

    private var hasInput: Bool {
        item != original || quantity != Input.text(milli: original.quantityMilli) || price != Self.priceText(original)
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
                    // Lange Bezeichnungen brechen um; die Eingabetaste fügt keinen Umbruch ein.
                    TextField(T("item.title"), text: $item.title, axis: .vertical)
                        .lineLimit(1...4)
                        .onChange(of: item.title) { _, new in
                            if new.contains("\n") { item.title = new.replacingOccurrences(of: "\n", with: "") }
                        }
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
                if let onDelete {
                    Section {
                        Button(T("editor.delete"), role: .destructive) {
                            dismiss()
                            onDelete()
                        }
                    }
                }
            }
            .formGround()
            // Kurz, die Bezeichnung steht im ersten Feld ganz.
            .navigationTitle(original.title.isEmpty ? T("item.new") : T("item.add"))
            .navigationBarTitleDisplayMode(.inline)
            .guardsInput(hasInput, asking: $asksDiscard) { dismiss() }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if hasInput { asksDiscard = true } else { dismiss() } }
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
    private let original: Party
    @State private var current: Party
    @State private var search = ""
    @State private var newParty = Party()
    @State private var asksDiscard = false

    private var hasInput: Bool { current != original || newParty != Party() }

    init(current: Party = Party(), onPick: @escaping (Party) -> Void) {
        self.onPick = onPick
        original = current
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
            .formGround()
            .searchable(text: $search, prompt: T("customer.search"))
            .navigationTitle(T("editor.customer"))
            .navigationBarTitleDisplayMode(.inline)
            .guardsInput(hasInput, asking: $asksDiscard) { dismiss() }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.cancel")) { if hasInput { asksDiscard = true } else { dismiss() } }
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
            .formGround()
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

/// Zahlung erfassen (auch Teilzahlung). War Skonto vereinbart, fragt das Blatt zuerst: voller Betrag, mit Skonto oder ein anderer
/// Betrag, jeweils mit dem Zahltag. Nichts ist vorausgewählt. Fehlt bei einem anderen Betrag nur ein kleiner Rest, fragt es, ob er
/// Skonto ist oder offen bleibt.
///
/// Eigenes, deckendes Blatt: Auf dem durchscheinenden von iOS schien der schwarze Knopf der Seite darunter als dunkler Fleck durch.
struct PaymentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let doc: BillingDocument
    /// Bekommt alle Zahlungen der Rechnung, wie sie danach sind.
    let onSave: ([Payment]) -> Void
    @State private var choice: Choice?
    @State private var amount = ""
    @State private var date = Date.now
    /// Einen selbst gewählten Tag ändert das Blatt nicht mehr.
    @State private var hasPickedDate = false
    @State private var note = ""
    /// Zahlung, bei der ein kleiner Rest fehlt.
    @State private var short: Payment?
    @State private var asksDiscard = false
    @FocusState private var typesAmount: Bool

    private var hasInput: Bool { hasPickedDate || !amount.isEmpty || !note.isEmpty }

    enum Choice: Hashable { case full, skonto, other }

    private var dueCents: Int { doc.totals.dueCents }

    /// Der eingetippte Betrag; ein leeres Feld heißt nur ohne Rückfrage „alles“.
    private var typedCents: Int? {
        if doc.openSkonto != nil, amount.trimmingCharacters(in: .whitespaces).isEmpty { return nil }
        return Input.payment(amount, dueCents: dueCents)
    }

    /// Der Rest wird nur anerkannt, das Geld ist schon eingetragen: Einen Zahltag braucht es dann nicht.
    private var isOnlyAccepting: Bool { choice == .skonto && doc.openSkonto == dueCents }

    private var canSave: Bool {
        if doc.openSkonto != nil, choice != .other { return choice != nil }
        return typedCents != nil
    }

    private func save() {
        if doc.openSkonto != nil, let choice, choice != .other {
            var paid = doc
            paid.settle(withSkonto: choice == .skonto, on: date, note: note)
            onSave(paid.payments)
            dismiss()
            return
        }
        guard let cents = typedCents else { return }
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
        onSave(doc.payments + [payment])
        dismiss()
    }

    /// So viel ist nach dieser Zahlung eingegangen; solange nichts gewählt oder eingetippt ist, das bisherige Geld.
    private var receivedCents: Int {
        let added: Int
        if doc.openSkonto != nil, choice != .other {
            switch choice {
            case .full: added = dueCents
            case .skonto: added = dueCents - (doc.openSkonto ?? 0)
            default: added = 0
            }
        } else {
            added = amount.isEmpty ? 0 : (typedCents ?? 0)
        }
        return doc.paidCents + added
    }

    /// Die ganze Länge ist der Betrag der Rechnung, Limette das eingegangene Geld samt dieser Zahlung.
    private var share: JobShare {
        let whole = Double(max(1, doc.paidCents + dueCents))
        return JobShare(paid: Double(receivedCents) / whole, open: 0, isOverdue: false)
    }

    @ViewBuilder
    private func question(_ skonto: Int) -> some View {
        Text(T("pay.how"))
            .font(.app(.title3, .semibold))
            .foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 24)
        if let terms = doc.skonto {
            // Das Datum mit Jahr: „27.12.“ am Satzende ergäbe zwei Punkte.
            Text(T("pay.how.terms", terms.percentText, DocumentPDF.date(terms.lastDay(from: doc.issueDate))))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        VStack(spacing: 0) {
            choiceRow(.full, title: T("pay.how.full"), amount: dueCents.euro)
            if skonto == dueCents {
                choiceRow(.skonto, title: T("pay.skonto.acceptRest", skonto.euro), amount: "")
            } else {
                choiceRow(.skonto, title: T("pay.how.skonto"), amount: (dueCents - skonto).euro)
            }
            choiceRow(.other, title: T("pay.how.other"), amount: "")
        }
        .padding(.top, 8)
    }

    private func choiceRow(_ value: Choice, title: String, amount: String) -> some View {
        let isOn = choice == value
        return Button {
            Haptics.tick()
            withMotion(.snappy(duration: 0.2)) { choice = value }
        } label: {
            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    Circle()
                        .strokeBorder(isOn ? Palette.button : Palette.faint, lineWidth: isOn ? 7 : 1.5)
                        .frame(width: 22, height: 22)
                        .accessibilityHidden(true)
                    SideBySide(alignment: .firstTextBaseline) {
                        Text(title).multilineTextAlignment(.leading)
                    } trailing: {
                        if !amount.isEmpty { Text(amount).monospacedDigit() }
                    }
                }
                .font(.app(.body, isOn ? .semibold : .regular))
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 10)
                .frame(minHeight: 55)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private var amountRow: some View {
        let isWhole = doc.openSkonto == nil
        return VStack(spacing: 0) {
            SideBySide(alignment: .firstTextBaseline) {
                Text(T("pay.amount"))
            } trailing: {
                HStack(spacing: 4) {
                    // Leer heißt ohne Rückfrage „alles“; der Betrag steht dann schon da.
                    TextField("", text: $amount, prompt: Text(verbatim: isWhole ? Input.text(cents: dueCents) : Input.text(cents: 0)).foregroundColor(Palette.muted))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                        .monospacedDigit()
                        .focused($typesAmount)
                        .accessibilityLabel(T("pay.amount"))
                    Text(verbatim: "€").accessibilityHidden(true)
                }
                .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : 180)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 55)
            Hairline()
        }
        .onAppear { if choice == .other { typesAmount = true } }
    }

    private var dateRow: some View {
        VStack(spacing: 0) {
            SideBySide {
                Text(T("pay.date")).accessibilityHidden(true)
            } trailing: {
                DatePicker(T("pay.date"), selection: Binding(get: { date }, set: { date = $0; hasPickedDate = true }), displayedComponents: .date)
                    .labelsHidden()
            }
            .padding(.vertical, 8)
            .frame(minHeight: 55)
            Hairline()
        }
    }

    private var noteRow: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("pay.note")).font(.app(.subheadline)).foregroundStyle(Palette.muted).accessibilityHidden(true)
            TextField("", text: $note)
                .frame(minHeight: 32)
                .accessibilityLabel(T("pay.note"))
            Rectangle().fill(Palette.tick).frame(height: 1).accessibilityHidden(true)
        }
        .padding(.top, 14)
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigAmount(text: dueCents.euro)
            Text(T("sum.due")).font(.app(.body)).foregroundStyle(Palette.muted)
            JobShareScale(share: share).padding(.top, 12)
            if let skonto = doc.openSkonto { question(skonto) }
            if doc.openSkonto == nil || choice == .other { amountRow.transition(.opacity) }
            if !isOnlyAccepting {
                dateRow
                noteRow
            }
        }
        .font(.app(.body))
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 20)
        .padding(.top, 4)
    }

    var body: some View {
        FooterPage(keepsFooter: true) {
            form
        } footer: {
            Button(T("common.save")) { save() }
                .buttonStyle(InkPillStyle())
                .disabled(!canSave)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) { SheetHeader(title: T("pay.add"), subtitle: doc.number) { if hasInput { asksDiscard = true } else { dismiss() } } }
        .guardsInput(hasInput, asking: $asksDiscard) { dismiss() }
        .onChange(of: choice) { _, new in
            if !hasPickedDate { date = new == .skonto ? doc.suggestedSkontoDay(today: .now) : .now }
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
                Text(T("pay.skonto.ask.message", (dueCents - payment.amountCents).euro, skonto.percentText, DocumentPDF.date(skonto.lastDay(from: doc.issueDate))))
            }
        }
        .presentationDetents(doc.openSkonto == nil && !typeSize.isAccessibilitySize ? [.fraction(0.75), .large] : [.large])
        .presentationBackground(Palette.canvas)
    }
}

/// PDF-Vorschau mit demselben Kopf wie die übrigen Seiten; die Lupe vergrößert Anschrift, Tage und Spalten zum Prüfen.
struct PDFPreviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    let doc: BillingDocument
    let company: Company
    @State private var isZoomed = false

    var body: some View {
        PDFKitView(data: SendFiles.pdf(doc: doc, company: company).data, isZoomed: isZoomed)
            .ignoresSafeArea(edges: .bottom)
            .safeAreaInset(edge: .top, spacing: 0) {
                SheetHeader(title: DocumentPDF.title(doc) + " " + doc.number, onClose: { dismiss() }) {
                    HeaderButton(symbol: isZoomed ? "minus.magnifyingglass" : "plus.magnifyingglass",
                                 label: isZoomed ? T("pdf.zoomOut") : T("pdf.zoomIn")) { isZoomed.toggle() }
                }
            }
    }
}

struct PDFKitView: UIViewRepresentable {
    let data: Data
    var isZoomed = false

    final class Coordinator { var isZoomed = false }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.backgroundColor = .secondarySystemBackground
        view.document = PDFDocument(data: data)
        return view
    }

    /// Vergrößert auf das Doppelte der Seitenbreite und beginnt links oben bei der Anschrift; zurück zeigt wieder die ganze Breite.
    func updateUIView(_ view: PDFView, context: Context) {
        guard context.coordinator.isZoomed != isZoomed else { return }
        context.coordinator.isZoomed = isZoomed
        guard isZoomed else {
            view.autoScales = true
            return
        }
        let fit = view.scaleFactorForSizeToFit
        guard fit > 0 else { return }
        view.autoScales = false
        view.maxScaleFactor = max(view.maxScaleFactor, fit * 4)
        view.scaleFactor = fit * 2
        if let page = view.currentPage {
            view.go(to: PDFDestination(page: page, at: CGPoint(x: 0, y: page.bounds(for: .mediaBox).maxY)))
        }
    }
}
