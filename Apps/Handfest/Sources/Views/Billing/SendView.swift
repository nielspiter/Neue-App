import SwiftUI
import PhotoCore

/// Senden (Schlussfassung v2, s5): kleines Beleg-Blatt als Vorschau (mit „+ XML“), Betrag und Empfänger,
/// Prüfliste als eine Karte („7 von 8“, fehlende Angabe rot mit Pfeil, Schalter XRechnung), Hinweis auf den Steuerberater.
/// Unten nur EIN Hauptknopf (fehlende Angabe eintragen bzw. teilen; bei Überfälligkeit: erinnern) und der Textweg
/// „Als gesendet markieren“. „Nur PDF teilen“ und die Vorschau liegen im „…“-Menü.
struct SendView: View {
    @Environment(BillingStore.self) private var store
    let documentID: UUID
    /// XRechnung je Rechnung statt eines Schalters für alle (Abgleich mit 46 Videos): ohne eigene Wahl an, wenn der Kunde
    /// eine Firma oder Behörde ist (USt-IdNr. oder Käuferreferenz), sonst aus. Privatkunden brauchen nur das PDF.
    private var withXRechnung: Bool {
        guard let doc = store.document(documentID) else { return false }
        return doc.wantsEInvoice ?? EInvoiceDefault.suggested(for: doc)
    }

    private var withXRechnungBinding: Binding<Bool> {
        Binding(get: { withXRechnung }, set: { on in
            guard var doc = store.document(documentID) else { return }
            doc.wantsEInvoice = on
            store.save(doc)
        })
    }
    @State private var files: [URL] = []
    @State private var pdfOnly: [URL] = []
    @State private var showPreview = false
    @State private var showCompany = false
    @State private var showAllChecks = false
    @State private var mailDraft: MailDraft?
    @State private var buyerReference = ""
    @FocusState private var buyerReferenceFocused: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.shellClearance) private var shellClearance

    var body: some View {
        if let doc = store.document(documentID) {
            content(doc)
        } else {
            ContentUnavailableView(T("send.missing"), systemImage: "doc.questionmark")
        }
    }

    private func content(_ doc: BillingDocument) -> some View {
        let company = store.issuer(for: doc)
        let isInvoice = doc.kind.isInvoice
        let checks = Checklist.check(doc, company: company).filter { isInvoice && withXRechnung ? true : !$0.eInvoiceOnly }
        // Fehlt eine Pflichtangabe der E-Rechnung, wird keine XML-Datei erzeugt; der Hauptknopf führt zur Lücke.
        let eInvoiceReady = Checklist.readyForEInvoice(doc, company: company)
        let shareXML = isInvoice && withXRechnung && eInvoiceReady
        let blocked = isInvoice && withXRechnung && !eInvoiceReady
        let overdue = isInvoice && DocumentStatus.of(doc) == .overdue
        return ScrollView {
            VStack(spacing: 0) {
                Button { showPreview = true } label: {
                    MiniSheet(doc: doc, company: company, showsXML: shareXML)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("send.preview.hint"))
                .padding(.top, 12)

                VStack(spacing: 4) {
                    Text(headline(doc))
                        .font(.title3.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                    Text(shareXML ? T("send.format.both") : T("send.format.pdf"))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                }
                .padding(.top, 24)

                checkCard(doc, checks: checks, isInvoice: isInvoice)
                    .padding(.top, 24)

                Text(T("send.advice.short"))
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                    .padding(.top, 12)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 6) {
                mainButton(doc, checks: checks, company: company, blocked: blocked, overdue: overdue, shareXML: shareXML)
                if let sent = doc.sentAt {
                    Text(T("send.sentOn", sent.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale))))
                        .font(.subheadline)
                        .foregroundStyle(Palette.limeInk)
                        .frame(minHeight: 44)
                } else {
                    Button(T("send.markSentLong")) { store.markSent(doc.id) }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .buttonStyle(.plain)
                        .frame(minHeight: 44)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, shellClearance)
            .background(Palette.canvas.opacity(0.96).ignoresSafeArea())
        }
        .navigationTitle(T("send.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(T("editor.preview"), systemImage: "doc.richtext") { showPreview = true }
                    if !pdfOnly.isEmpty {
                        ShareLink(items: pdfOnly) { Label(T("send.share.pdfOnly"), systemImage: "doc") }
                    }
                    if !overdue, MailComposer.canSend, !files.isEmpty {
                        ShareLink(items: files) { Label(T("send.share.other"), systemImage: "square.and.arrow.up") }
                    }
                    if overdue, !files.isEmpty {
                        ShareLink(items: files) { Label(shareXML ? T("send.share.both") : T("send.share.pdf"), systemImage: "square.and.arrow.up") }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .foregroundStyle(Palette.ink)
                        .accessibilityLabel(T("editor.more"))
                }
            }
        }
        .task(id: FileKey(doc: doc, company: company, xml: shareXML)) {
            files = SendFiles.write(doc: doc, company: company, includeXML: shareXML)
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
        .sheet(isPresented: $showCompany) {
            NavigationStack { CompanyForm() }
        }
    }

    private func headline(_ doc: BillingDocument) -> String {
        let name: String = doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name
        let amount: String = doc.totals.grossCents.euro
        return T("send.headline", amount, name)
    }

    // MARK: Prüfliste als eine Karte

    private func checkCard(_ doc: BillingDocument, checks: [ChecklistItem], isInvoice: Bool) -> some View {
        let missing = checks.filter { !$0.ok }
        return VStack(spacing: 0) {
            Button {
                withAnimation(.snappy) { showAllChecks.toggle() }
            } label: {
                HStack {
                    Text(T("send.checks.title")).foregroundStyle(Palette.ink)
                    Spacer()
                    Text(T("send.checks.count", checks.count - missing.count, checks.count))
                        .font(.body.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                    Image(systemName: showAllChecks ? "chevron.up" : "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.faint)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(showAllChecks ? T("offers.collapse") : T("offers.expand"))

            if showAllChecks {
                ForEach(checks, id: \.key) { item in
                    divider
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: item.ok ? "checkmark" : "exclamationmark")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(item.ok ? Palette.limeInk : Palette.alert)
                            .frame(width: 16)
                            .accessibilityHidden(true)
                        Text(T("check.\(item.key.rawValue)"))
                            .font(.subheadline)
                            .foregroundStyle(item.ok ? Palette.muted : Palette.alert)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(item.ok ? T("send.checkDone", T("check.\(item.key.rawValue)"))
                                                : T("send.missingItem", T("check.\(item.key.rawValue)")))
                }
            } else if let first = missing.first {
                divider
                Button { fix(first.key) } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("send.missingItem", T("check.\(first.key.rawValue)")))
                                .foregroundStyle(Palette.alert)
                                .multilineTextAlignment(.leading)
                            Text(T("check.\(first.key.rawValue).fix"))
                                .font(.subheadline)
                                .foregroundStyle(Palette.muted)
                                .multilineTextAlignment(.leading)
                            if missing.count > 1 {
                                Text(T("send.moreMissing", missing.count - 1))
                                    .font(.footnote)
                                    .foregroundStyle(Palette.muted)
                            }
                        }
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right").foregroundStyle(Palette.faint).accessibilityHidden(true)
                    }
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            if isInvoice && withXRechnung && doc.buyerReference.isEmpty && (buyerReferenceFocused || missing.first?.key == .buyerReference) {
                divider
                HStack {
                    TextField(T("send.buyerRef.placeholder"), text: $buyerReference)
                        .focused($buyerReferenceFocused)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .submitLabel(.done)
                        .onSubmit { saveBuyerReference(doc) }
                    Button(T("send.buyerRef.save")) { saveBuyerReference(doc) }
                        .font(.subheadline.weight(.semibold))
                        .disabled(buyerReference.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(.vertical, 12)
            }

            if isInvoice {
                divider
                Toggle(T("send.xrechnung.attach"), isOn: withXRechnungBinding)
                    .tint(AppRecipe.ink)
                    .foregroundStyle(Palette.ink)
                    .padding(.vertical, 12)
            }
        }
        .padding(.horizontal, 20)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.04), radius: 8, y: 2)
    }

    private var divider: some View {
        Rectangle().fill(Palette.line).frame(height: 1).padding(.horizontal, -20)
    }

    // MARK: Hauptknopf

    @ViewBuilder
    private func mainButton(_ doc: BillingDocument, checks: [ChecklistItem], company: Company,
                            blocked: Bool, overdue: Bool, shareXML: Bool) -> some View {
        if files.isEmpty {
            ProgressView().frame(maxWidth: .infinity, minHeight: 54)
        } else if blocked, let first = checks.first(where: { !$0.ok }) {
            // Astra Runde 2: die gewählte E-Rechnung bleibt gewählt; der Hauptknopf führt zur fehlenden Angabe.
            Button(first.key == .buyerReference ? T("send.fixBuyerRef") : T("send.fixMissing")) { fix(first.key) }
                .buttonStyle(InkPillStyle())
        } else if overdue {
            if MailComposer.canSend {
                Button(T("mail.reminder")) {
                    mailDraft = MailDraft(recipient: doc.customer.email, subject: T("reminder.subject", doc.number),
                                          body: reminderText(doc, company: company), attachments: files)
                }
                .buttonStyle(InkPillStyle())
            } else {
                ShareLink(items: files,
                          subject: Text(T("reminder.subject", doc.number)),
                          message: Text(reminderText(doc, company: company))) {
                    Text(T("reminder.share"))
                }
                .buttonStyle(InkPillStyle())
            }
        } else if MailComposer.canSend {
            // Abgleich mit 46 Videos: direkt per Mail, Kundenadresse vorbelegt, danach automatisch „gesendet“.
            Button(T("mail.send")) {
                mailDraft = MailDraft(recipient: doc.customer.email,
                                      subject: DocumentPDF.title(doc) + " " + doc.number,
                                      body: T("mail.body", DocumentPDF.title(doc), doc.number, company.party.name),
                                      attachments: files)
            }
            .buttonStyle(InkPillStyle())
        } else {
            ShareLink(items: files) {
                Text(shareXML ? T("send.share.both") : T("send.share.pdf"))
            }
            .buttonStyle(InkPillStyle())
        }
    }

    /// Führt zu einer fehlenden Angabe: Käuferreferenz hier, Firmendaten im Firmenblatt, sonst zurück ins Formular.
    private func fix(_ key: ChecklistItem.Key) {
        let companyKeys: Set<ChecklistItem.Key> = [.sellerName, .sellerAddress, .sellerTaxID, .sellerEmail, .sellerContact, .iban]
        if key == .buyerReference {
            buyerReferenceFocused = true
        } else if companyKeys.contains(key) {
            showCompany = true
        } else {
            dismiss()
        }
    }

    private func saveBuyerReference(_ doc: BillingDocument) {
        let value = buyerReference.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        var updated = doc
        updated.buyerReference = value
        store.save(updated)
        buyerReference = ""
        buyerReferenceFocused = false
    }

    /// Freundliche Zahlungserinnerung (Leitbild K4) mit Nummer, Datum, offenem Betrag und Firmenname.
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

/// Kleines Beleg-Blatt als Vorschau (immer hell wie Papier, ohne Schatten-Effekte).
struct MiniSheet: View {
    let doc: BillingDocument
    let company: Company
    let showsXML: Bool

    // In kleine Teile zerlegt: ein einziger großer Ausdruck überfordert die Typprüfung des Compilers.
    private static let paperInk = Color(hex: 0x0B0B0F)
    private static let paperMuted = Color(hex: 0x6B7280)
    private static let paperFaint = Color(hex: 0xA1A7B0)
    private static let paperLine = Color(hex: 0xE8EAEE)

    private var headLine: String {
        let date: String = doc.issueDate.formatted(.dateTime.day().month(.twoDigits).year().locale(LanguageSettings.shared.locale))
        let parts: [String] = [DocumentPDF.title(doc), doc.number, "·", date]
        return parts.joined(separator: " ")
    }

    private var items: [LineItem] { Array(doc.items.filter { !$0.isSuggestion }.prefix(4)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            Rectangle().fill(Self.paperLine).frame(height: 1).padding(.vertical, 10)
            ForEach(items) { item in
                itemRow(item)
            }
            totalRow
            Spacer(minLength: 8)
            if showsXML { xmlBadge }
        }
        .foregroundStyle(Self.paperInk)
        .padding(14)
        .frame(width: 150, height: 200, alignment: .topLeading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 10, y: 3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(DocumentPDF.title(doc) + " " + doc.number))
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(company.party.name.isEmpty ? " " : company.party.name)
                .font(.system(size: 11, weight: .semibold))
            Text(headLine)
                .font(.system(size: 8))
                .foregroundStyle(Self.paperFaint)
                .padding(.top, 2)
            Text(DocumentPDF.lines(doc.customer))
                .font(.system(size: 8))
                .foregroundStyle(Self.paperMuted)
                .lineLimit(3)
                .padding(.top, 12)
        }
    }

    private func itemRow(_ item: LineItem) -> some View {
        HStack {
            Text(item.title).lineLimit(1)
            Spacer(minLength: 4)
            Text(Input.text(cents: item.netCents)).monospacedDigit()
        }
        .font(.system(size: 8))
        .padding(.bottom, 2)
    }

    private var totalRow: some View {
        HStack {
            Text(T("sum.total"))
            Spacer()
            Text(doc.totals.grossCents.euro).monospacedDigit()
        }
        .font(.system(size: 9, weight: .semibold))
        .padding(.top, 8)
    }

    private var xmlBadge: some View {
        HStack {
            Spacer()
            Text("+ XML")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 7)
                .padding(.vertical, 4)
                .background(Self.paperInk, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }
}

/// Schreibt PDF und XRechnung in einen temporären Ordner zum Teilen (wird vom System geleert).
enum SendFiles {
    static func write(doc: BillingDocument, company: Company, includeXML: Bool) -> [URL] {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("send-" + doc.id.uuidString, isDirectory: true)
        try? FileManager.default.removeItem(at: dir)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        var urls: [URL] = []
        let pdf = dir.appendingPathComponent(DocumentPDF.fileName(for: doc))
        if (try? DocumentPDF.data(for: doc, company: company).write(to: pdf)) != nil { urls.append(pdf) }
        if includeXML {
            let xml = dir.appendingPathComponent(XRechnungCII.fileName(for: doc))
            if (try? Data(XRechnungCII.xml(for: doc, company: company).utf8).write(to: xml)) != nil { urls.append(xml) }
        }
        return urls
    }
}
