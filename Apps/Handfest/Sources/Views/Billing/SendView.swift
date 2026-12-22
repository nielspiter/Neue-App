import SwiftUI
import PhotoCore

/// Senden (Prüfbericht D5): das Blatt groß und lesbar, darunter die Pflichtangaben als grüne Zeile (oder rot die Lücke
/// mit dem Weg dorthin) und der Schalter für die XRechnung. Unten fest EIN Hauptknopf: fehlende Angabe ergänzen, senden
/// oder erinnern. „Nur PDF teilen“ und die Vorschau liegen im „…“-Menü.
struct SendView: View {
    @Environment(BillingStore.self) private var store
    let documentID: UUID

    private struct ShareTarget: Identifiable {
        let id = UUID()
        let items: [URL]
        let subject: String
        let message: String?
    }

    private struct FixTarget: Identifiable {
        let key: ChecklistItem.Key
        var id: String { key.rawValue }
    }

    @State private var files: [URL] = []
    @State private var pdfOnly: [URL] = []
    @State private var showPreview = false
    @State private var showAllChecks = false
    @State private var mailDraft: MailDraft?
    @State private var share: ShareTarget?
    @State private var fixing: FixTarget?
    @State private var askSent = false
    @State private var didShare = false
    @State private var confirmMark = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if let doc = store.document(documentID) {
            content(doc)
        } else {
            ContentUnavailableView(T("send.missing"), systemImage: "doc.questionmark")
        }
    }

    /// Was diese Seite gerade zeigt, einmal gerechnet.
    private struct Situation {
        var isInvoice: Bool
        var checks: [ChecklistItem]
        var withXML: Bool
        /// Die gewählte Ausgabe ist vollständig; sonst führt der Hauptknopf zur Lücke.
        var isBlocked: Bool
        var isOverdue: Bool
        /// Die XML-Datei geht nur mit, wenn wirklich alles da ist.
        var shareXML: Bool
    }

    private func situation(_ doc: BillingDocument, _ company: Company) -> Situation {
        let isInvoice = doc.kind.isInvoice
        // XRechnung je Rechnung statt eines Schalters für alle: ohne eigene Wahl an, wenn der Kunde eine Firma oder
        // Behörde ist (USt-IdNr. oder Käuferreferenz), sonst aus. Privatkunden brauchen nur das PDF.
        let withXML = isInvoice && (doc.wantsEInvoice ?? EInvoiceDefault.suggested(for: doc))
        let checks = isInvoice
            ? Checklist.check(doc, company: company, otherNumbers: store.otherNumbers(than: doc.id)).filter { withXML || !$0.eInvoiceOnly }
            : []
        // Eine schon ausgestellte Rechnung ist gesperrt: Ihr PDF geht immer noch einmal raus, nur die XML braucht alles.
        // Nachtragen lässt sich dort nur die E-Mail des Kunden.
        let missing = checks.filter { !$0.ok }.map(\.key)
        let blocked = doc.isLocked ? missing == [.buyerEmail] : !missing.isEmpty
        return Situation(isInvoice: isInvoice, checks: checks, withXML: withXML, isBlocked: blocked,
                         isOverdue: isInvoice && DocumentStatus.of(doc) == .overdue, shareXML: withXML && missing.isEmpty)
    }

    private func content(_ doc: BillingDocument) -> some View {
        let company = store.issuer(for: doc)
        let now = situation(doc, company)
        return ScrollView {
            VStack(spacing: 0) {
                Button { showPreview = true } label: {
                    MiniSheet(doc: doc, company: company, showsXML: now.shareXML)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("send.preview.hint"))
                .padding(.top, 12)

                if now.isInvoice {
                    checkCard(doc, now).padding(.top, 24)
                }

                Text(T("send.advice.short"))
                    .font(.system(size: adviceSize))
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                    .padding(.top, 14)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ActionBar {
                VStack(spacing: 2) {
                    mainButton(doc, company: company, now)
                    if let sent = doc.sentAt {
                        Text(T("send.sentOn", sent.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale))))
                            .font(.subheadline)
                            .foregroundStyle(Palette.ok)
                            .frame(minHeight: 44)
                    } else if !now.isBlocked {
                        Button(T("send.markSentLong")) {
                            if doc.kind == .offer { store.markSent(doc.id) } else { confirmMark = true }
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .buttonStyle(.plain)
                        .frame(minHeight: 44)
                    }
                }
            }
        }
        .navigationTitle(T("send.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(T("editor.preview"), systemImage: "doc.richtext") { showPreview = true }
                    if now.shareXML || now.isBlocked, !pdfOnly.isEmpty {
                        Button(T("send.share.pdfOnly"), systemImage: "doc") { startShare(pdfOnly, doc) }
                    }
                    if !now.isBlocked, !files.isEmpty, MailComposer.canSend || now.isOverdue {
                        Button(T("send.share.other"), systemImage: "square.and.arrow.up") { startShare(files, doc) }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Palette.ink)
                        .accessibilityLabel(T("editor.more"))
                }
            }
        }
        .task(id: FileKey(doc: doc, company: company, xml: now.shareXML)) {
            files = SendFiles.write(doc: doc, company: company, includeXML: now.shareXML)
            pdfOnly = files.filter { $0.pathExtension.lowercased() == "pdf" }
        }
        .sheet(isPresented: $showPreview) {
            PDFPreviewSheet(doc: doc, company: company)
        }
        .sheet(item: $mailDraft) { draft in
            MailComposer(draft: draft) { sent in
                if sent, doc.sentAt == nil { store.markSent(doc.id) }
                mailDraft = nil
            }
            .ignoresSafeArea()
        }
        .sheet(item: $share, onDismiss: {
            // Ob der Empfänger etwas bekommen hat, weiß nur der Nutzer: nach dem Teilen kurz fragen.
            if didShare, store.document(documentID)?.sentAt == nil { askSent = true }
            didShare = false
        }) { target in
            ShareSheet(items: target.items, subject: target.subject, message: target.message) { done in
                didShare = done
                share = nil
            }
            .ignoresSafeArea()
            .presentationDetents([.medium, .large])
        }
        .sheet(item: $fixing) { target in
            fixSheet(target.key, doc)
        }
        .confirmationDialog(T("send.ask.title"), isPresented: $askSent, titleVisibility: .visible) {
            Button(T("send.markSent")) { store.markSent(doc.id) }
            Button(T("send.ask.no"), role: .cancel) {}
        } message: {
            Text(now.isInvoice ? T("send.mark.message") : "")
        }
        .confirmationDialog(T("send.mark.title"), isPresented: $confirmMark, titleVisibility: .visible) {
            Button(T("send.markSent")) { store.markSent(doc.id) }
        } message: {
            Text(T("send.mark.message"))
        }
        .onAppear {
            if ScreenshotSupport.shotOpen == "sendMissing" { showAllChecks = true }
        }
    }

    @ScaledMetric(relativeTo: .footnote) private var adviceSize: CGFloat = 13

    private func startShare(_ items: [URL], _ doc: BillingDocument) {
        share = ShareTarget(items: items, subject: DocumentPDF.title(doc) + " " + doc.number, message: nil)
    }

    // MARK: Pflichtangaben

    private func checkCard(_ doc: BillingDocument, _ now: Situation) -> some View {
        let missing = now.checks.filter { !$0.ok }
        let done = now.checks.count - missing.count
        return VStack(spacing: 0) {
            Button {
                withAnimation(.snappy) { showAllChecks.toggle() }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: missing.isEmpty ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .accessibilityHidden(true)
                    Text(T("send.checks.line", done, now.checks.count))
                        .font(.body.weight(.semibold))
                        .monospacedDigit()
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Image(systemName: showAllChecks ? "chevron.up" : "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.faint)
                        .accessibilityHidden(true)
                }
                .foregroundStyle(missing.isEmpty ? Palette.ok : Palette.alert)
                .padding(.vertical, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(showAllChecks ? T("offers.collapse") : T("offers.expand"))

            if showAllChecks {
                ForEach(missing + now.checks.filter(\.ok), id: \.key) { item in
                    divider
                    if item.ok {
                        checkLine(item)
                    } else {
                        gapLine(item, more: 0, isLocked: doc.isLocked)
                    }
                }
            } else if let first = missing.first {
                divider
                gapLine(first, more: missing.count - 1, isLocked: doc.isLocked)
            }

            if now.isInvoice {
                divider
                Toggle(T("send.xrechnung.attach"), isOn: Binding(get: { now.withXML }, set: { on in
                    var updated = doc
                    updated.wantsEInvoice = on
                    store.save(updated)
                }))
                .tint(Palette.ok)
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 12)
            }
        }
        .padding(.horizontal, 16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }

    private func checkLine(_ item: ChecklistItem) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Palette.ok)
                .frame(width: 20)
                .accessibilityHidden(true)
            Text(T("check.\(item.key.rawValue)")).font(.subheadline).foregroundStyle(Palette.muted)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("send.checkDone", T("check.\(item.key.rawValue)")))
    }

    /// Fehlende Angabe: rot, mit dem Grund oder Weg darunter; ein Tipp öffnet genau das richtige Feld.
    private func gapLine(_ item: ChecklistItem, more: Int, isLocked: Bool) -> some View {
        // Auf einer ausgestellten Rechnung ist nur die E-Mail des Kunden noch zu ergänzen.
        let isFixed = isLocked && item.key != .buyerEmail
        return Button { fix(item.key) } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("send.missingItem", T("check.\(item.key.rawValue)")))
                        .foregroundStyle(Palette.alert)
                    Text(isFixed ? T("lock.gap") : T("check.\(item.key.rawValue).fix"))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                    if more > 0 {
                        Text(T("send.moreMissing", more)).font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if !isFixed { Image(systemName: "chevron.right").foregroundStyle(Palette.faint).accessibilityHidden(true) }
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isFixed)
    }

    private var divider: some View {
        Rectangle().fill(Palette.line).frame(height: 1).padding(.horizontal, -16)
    }

    // MARK: Hauptknopf

    @ViewBuilder
    private func mainButton(_ doc: BillingDocument, company: Company, _ now: Situation) -> some View {
        if files.isEmpty {
            ProgressView().frame(maxWidth: .infinity, minHeight: 56)
        } else if now.isBlocked, let first = now.checks.first(where: { !$0.ok }) {
            // Die gewählte E-Rechnung bleibt gewählt; der Hauptknopf führt zur fehlenden Angabe.
            Button(fixTitle(first.key)) { fix(first.key) }
                .buttonStyle(InkPillStyle())
        } else if now.isOverdue {
            Button(MailComposer.canSend ? T("mail.reminder") : T("reminder.share")) {
                let subject = T("reminder.subject", doc.number), text = reminderText(doc, company: company)
                if MailComposer.canSend {
                    mailDraft = MailDraft(recipient: doc.customer.email, subject: subject, body: text, attachments: files)
                } else {
                    share = ShareTarget(items: files, subject: subject, message: text)
                }
            }
            .buttonStyle(InkPillStyle())
        } else {
            // Direkt per Mail, Kundenadresse vorbelegt, danach automatisch „gesendet“; ohne Mail-Konto über Teilen.
            Button(sendTitle(doc)) {
                if MailComposer.canSend {
                    mailDraft = MailDraft(recipient: doc.customer.email,
                                          subject: DocumentPDF.title(doc) + " " + doc.number,
                                          body: T("mail.body", DocumentPDF.title(doc), doc.number, company.party.name),
                                          attachments: files)
                } else {
                    startShare(files, doc)
                }
            }
            .buttonStyle(InkPillStyle())
        }
    }

    private func sendTitle(_ doc: BillingDocument) -> String {
        if doc.kind == .offer { return T("send.button.offer") }
        return doc.cancelsNumber == nil ? T("send.button.invoice") : T("send.button.storno")
    }

    private static let companyKeys: Set<ChecklistItem.Key> = [.sellerName, .sellerAddress, .sellerTaxID, .sellerEmail, .sellerContact, .iban]
    private static let customerKeys: Set<ChecklistItem.Key> = [.buyerName, .buyerAddress, .buyerEmail, .buyerVatID]

    private func fixTitle(_ key: ChecklistItem.Key) -> String {
        if key == .buyerReference { return T("send.fixBuyerRef") }
        if Self.customerKeys.contains(key) { return T("send.fixCustomer") }
        return Self.companyKeys.contains(key) ? T("send.fixCompany") : T("send.fixMissing")
    }

    /// Führt genau dorthin, wo die Angabe fehlt: Kunde, Betrieb, Angaben oder Hinweis; nur Positionen gehen zurück aufs Blatt.
    private func fix(_ key: ChecklistItem.Key) {
        if key == .items { dismiss() } else { fixing = FixTarget(key: key) }
    }

    @ViewBuilder
    private func fixSheet(_ key: ChecklistItem.Key, _ doc: BillingDocument) -> some View {
        let binding = Binding<BillingDocument>(get: { store.document(documentID) ?? doc }, set: { store.save($0) })
        if Self.companyKeys.contains(key) {
            NavigationStack { CompanyForm().modifier(DoneButton()) }
        } else if Self.customerKeys.contains(key) {
            CustomerFixSheet(doc: binding, key: key)
        } else if key == .taxNote {
            NoteSheet(doc: binding, missing: TaxNote.missing(in: doc, company: store.issuer(for: doc)))
        } else {
            DocumentDetailsSheet(doc: binding, focus: key)
        }
    }

    /// Freundliche Zahlungserinnerung mit Nummer, Datum, offenem Betrag und Firmenname.
    private func reminderText(_ doc: BillingDocument, company: Company) -> String {
        let date = doc.issueDate.formatted(.dateTime.day().month().year().locale(LanguageSettings.shared.locale))
        return T("reminder.text", doc.number, date, doc.totals.dueCents.euro, company.party.name)
    }

    private struct FileKey: Equatable {
        let doc: BillingDocument
        let company: Company
        let xml: Bool
    }
}

/// Fehlende Angaben des Kunden ergänzen; das gesuchte Feld steht oben und ist gleich aktiv.
struct CustomerFixSheet: View {
    @Binding var doc: BillingDocument
    let key: ChecklistItem.Key
    /// Erst beim Schließen übernommen: Sonst entstünde im Kundenverzeichnis für jeden getippten Buchstaben ein Eintrag.
    @State private var party: Party
    @FocusState private var focused: Bool

    init(doc: Binding<BillingDocument>, key: ChecklistItem.Key) {
        _doc = doc
        self.key = key
        _party = State(initialValue: doc.wrappedValue.customer)
    }

    var body: some View {
        PanelSheet(title: party.name.isEmpty ? T("editor.customer") : party.name) {
            Form {
                Section {
                    switch key {
                    case .buyerEmail:
                        TextField(T("party.email"), text: $party.email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .focused($focused)
                    case .buyerVatID:
                        TextField(T("party.vatID"), text: $party.vatID)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .focused($focused)
                    default:
                        TextField(T("party.name"), text: $party.name).focused($focused)
                    }
                } footer: {
                    Text(T("check.\(key.rawValue).fix"))
                }
                if !doc.isLocked {
                    Section(T("editor.customer.edit")) {
                        PartyFields(party: $party, showsTax: true)
                    }
                }
            }
            .onAppear { focused = true }
            .onDisappear { if party != doc.customer { doc.customer = party } }
        }
    }
}

/// Das Blatt in klein, 240 pt breit (immer hell wie Papier): Kunde, Positionen und Summe bleiben lesbar.
struct MiniSheet: View {
    let doc: BillingDocument
    let company: Company
    let showsXML: Bool

    private var items: [LineItem] { doc.items.filter { !$0.isSuggestion } }
    private static let shown = 4

    var body: some View {
        let sums = DocumentSums(doc, isSmallBusiness: company.isSmallBusiness)
        VStack(alignment: .leading, spacing: 0) {
            Text(company.party.name.isEmpty ? " " : company.party.name)
                .font(.system(size: 13, weight: .semibold))
                .lineLimit(1)
            Rectangle().fill(Palette.line).frame(height: 1).padding(.top, 10).padding(.bottom, 14)
            Text(doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name)
                .font(.system(size: 14, weight: .semibold))
                .lineLimit(2)
            Text(address)
                .font(.system(size: 11))
                .foregroundStyle(Palette.muted)
                .lineLimit(2)
                .padding(.top, 2)
            Text(DocumentPDF.title(doc) + " " + doc.number)
                .font(.system(size: 12, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, 18)
            Rectangle().fill(Palette.ink).frame(height: 1).padding(.top, 6)
            ForEach(items.prefix(Self.shown)) { item in itemRow(item) }
            if items.count > Self.shown {
                Text("+ \(items.count - Self.shown)").font(.system(size: 11)).foregroundStyle(Palette.muted).padding(.top, 5)
            }
            Spacer(minLength: 16)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(sums.total.title).font(.system(size: 11)).foregroundStyle(Palette.muted).lineLimit(2)
                Spacer(minLength: 0)
                Text(sums.total.cents.euro)
                    .font(.system(size: 20, weight: .semibold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .layoutPriority(1)
            }
            RulerLine(height: 3).padding(.top, 4)
            Text(showsXML ? T("send.format.both") : T("send.format.pdf"))
                .font(.system(size: 10.5))
                .foregroundStyle(Palette.muted)
                .padding(.top, 8)
        }
        .foregroundStyle(Palette.ink)
        .padding(18)
        .frame(width: 240, alignment: .topLeading)
        .frame(minHeight: 320)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 4, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        .environment(\.colorScheme, .light)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(T("send.headline", sums.total.cents.euro, doc.customer.name) + ", " + DocumentPDF.title(doc) + " " + doc.number))
    }

    private var address: String {
        [doc.customer.street, [doc.customer.postcode, doc.customer.city].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    private func itemRow(_ item: LineItem) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(item.title).lineLimit(1)
            Spacer(minLength: 6)
            Text(Money.germanText(item.netCents)).monospacedDigit()
        }
        .font(.system(size: 11))
        .padding(.top, 6)
    }
}

/// Teilen-Blatt des iPhones mit Rückmeldung, ob wirklich etwas geteilt wurde.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [URL]
    let subject: String
    let message: String?
    let onFinish: (Bool) -> Void

    func makeUIViewController(context: Context) -> UIActivityViewController {
        var content: [Any] = items.map { SharedFileItem(url: $0, subject: subject) }
        if let message { content.insert(message, at: 0) }
        let controller = UIActivityViewController(activityItems: content, applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, _ in onFinish(completed) }
        return controller
    }

    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}

/// Datei zum Teilen mit Betreff (für Mail).
private final class SharedFileItem: NSObject, UIActivityItemSource {
    let url: URL
    let subject: String

    init(url: URL, subject: String) {
        self.url = url
        self.subject = subject
    }

    func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any { url }

    func activityViewController(_ controller: UIActivityViewController, itemForActivityType type: UIActivity.ActivityType?) -> Any? { url }

    func activityViewController(_ controller: UIActivityViewController, subjectForActivityType type: UIActivity.ActivityType?) -> String { subject }
}

/// Schreibt PDF und XRechnung in den Ordner zum Teilen; frühere Fassungen dieses Dokuments werden ersetzt.
enum SendFiles {
    static func write(doc: BillingDocument, company: Company, includeXML: Bool) -> [URL] {
        let folder = doc.id.uuidString
        try? FileManager.default.removeItem(at: SharedFiles.root.appendingPathComponent(folder, isDirectory: true))
        var urls: [URL] = []
        if let pdf = SharedFiles.write(DocumentPDF.data(for: doc, company: company), name: DocumentPDF.fileName(for: doc), folder: folder) {
            urls.append(pdf)
        }
        if includeXML, let xml = SharedFiles.write(Data(XRechnungCII.xml(for: doc, company: company).utf8),
                                                   name: XRechnungCII.fileName(for: doc), folder: folder) {
            urls.append(xml)
        }
        return urls
    }
}
