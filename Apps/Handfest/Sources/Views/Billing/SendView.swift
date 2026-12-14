import SwiftUI
import PhotoCore

/// Senden (Entwurf Senden-B1): PDF mit Betrag, Prüfliste der Pflichtangaben, Schalter „XRechnung (EN 16931)“,
/// Hinweis auf den Steuerberater, ein Knopf zum Teilen. Danach „Als gesendet markieren“.
struct SendView: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.theme) private var theme
    let documentID: UUID
    @AppStorage("handfest.sendXRechnung") private var withXRechnung = true
    @State private var files: [URL] = []
    @State private var showPreview = false
    @State private var showCompany = false
    @State private var buyerReference = ""
    @FocusState private var buyerReferenceFocused: Bool
    @Environment(\.dismiss) private var dismiss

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
        let okCount = checks.filter(\.ok).count
        // Fehlt eine Pflichtangabe der E-Rechnung, wird keine XML-Datei erzeugt; der Hauptknopf führt zur Lücke (siehe unten).
        let eInvoiceReady = Checklist.readyForEInvoice(doc, company: company)
        let shareXML = isInvoice && withXRechnung && eInvoiceReady
        return List {
            Section {
                Button {
                    showPreview = true
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: "doc.richtext.fill")
                            .font(.system(size: 34))
                            .foregroundStyle(theme.accent)
                            .frame(width: 56, height: 70)
                            .background(theme.accent.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(DocumentPDF.title(doc) + " " + doc.number).font(.headline).foregroundStyle(.primary)
                            Text(doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name)
                                .font(.subheadline).foregroundStyle(.secondary)
                            Text(doc.totals.grossCents.euro).font(.title3.weight(.bold)).monospacedDigit().foregroundStyle(.primary)
                        }
                        Spacer()
                        Image(systemName: "eye").foregroundStyle(.secondary)
                    }
                }
                .accessibilityHint(T("send.preview.hint"))
            }

            Section {
                ForEach(checks, id: \.key) { item in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: item.ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundStyle(item.ok ? .green : .orange)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("check.\(item.key.rawValue)"))
                            if !item.ok {
                                Text(T("check.\(item.key.rawValue).fix")).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
                if isInvoice && withXRechnung && doc.buyerReference.isEmpty {
                    HStack {
                        TextField(T("send.buyerRef.placeholder"), text: $buyerReference)
                            .focused($buyerReferenceFocused)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .submitLabel(.done)
                            .onSubmit { saveBuyerReference(doc) }
                        Button(T("send.buyerRef.save")) { saveBuyerReference(doc) }
                            .disabled(buyerReference.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                if checks.contains(where: { !$0.ok && $0.key != .buyerReference }) {
                    Button(T("send.fixCompany")) { showCompany = true }
                }
            } header: {
                Text(T("send.checks", okCount, checks.count))
            } footer: {
                Text(T("send.advice"))
            }

            if isInvoice {
                Section {
                    Toggle(isOn: $withXRechnung) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("send.xrechnung"))
                            Text(T("send.xrechnung.sub")).font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    .tint(theme.accent)
                } footer: {
                    if withXRechnung && !eInvoiceReady {
                        Text(T("send.xrechnung.incomplete"))
                    }
                }
            }

            Section {
                if files.isEmpty {
                    ProgressView().frame(maxWidth: .infinity)
                } else if isInvoice && withXRechnung && !eInvoiceReady {
                    // Astra Runde 2 (Einwand „hoch“ 1): die gewählte E-Rechnung bleibt gewählt. Der Hauptknopf führt zur fehlenden
                    // Angabe; „Nur PDF teilen“ ist eine bewusste zweite Wahl, kein stiller Ersatz.
                    Button {
                        fixMissing(doc, checks: checks)
                    } label: {
                        Label(T("send.fixMissing"), systemImage: "exclamationmark.triangle")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                    ShareLink(items: files) {
                        Text(T("send.share.pdfOnly")).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.secondary)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                } else {
                    ShareLink(items: files) {
                        Label(shareXML ? T("send.share.both") : T("send.share.pdf"), systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primary)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                }
                if let sent = doc.sentAt {
                    Label(T("send.sentOn", sent.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale))), systemImage: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                } else {
                    Button {
                        store.markSent(doc.id)
                    } label: {
                        Text(T("send.markSent")).frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.secondary)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                }
            } footer: {
                Text(T("send.footer"))
            }

            if isInvoice, DocumentStatus.of(doc) == .overdue, !files.isEmpty {
                Section {
                    ShareLink(items: files,
                              subject: Text(T("reminder.subject", doc.number)),
                              message: Text(reminderText(doc, company: company))) {
                        Label(T("reminder.share"), systemImage: "bell.badge")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.secondary)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                } header: {
                    Text(T("reminder.title"))
                } footer: {
                    Text(T("reminder.footer"))
                }
            }
        }
        .navigationTitle(T("send.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task(id: FileKey(doc: doc, company: company, xml: shareXML)) {
            files = SendFiles.write(doc: doc, company: company, includeXML: shareXML)
        }
        .sheet(isPresented: $showPreview) {
            PDFPreviewSheet(doc: doc, company: company)
        }
        .sheet(isPresented: $showCompany) {
            NavigationStack { CompanyForm() }
        }
    }

    /// Führt zur ersten fehlenden Angabe: Käuferreferenz hier, Firmendaten im Firmenblatt, sonst zurück ins Formular.
    private func fixMissing(_ doc: BillingDocument, checks: [ChecklistItem]) {
        let missing = Set(checks.filter { !$0.ok }.map(\.key))
        let companyKeys: Set<ChecklistItem.Key> = [.sellerName, .sellerAddress, .sellerTaxID, .sellerEmail, .sellerContact, .iban]
        if missing.contains(.buyerReference) {
            buyerReferenceFocused = true
        } else if !missing.isDisjoint(with: companyKeys) {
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
