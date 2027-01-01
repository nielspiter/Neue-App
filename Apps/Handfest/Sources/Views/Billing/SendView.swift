import MessageUI
import SwiftUI
import PhotoCore

/// Senden (Prüfbericht D5): oben Betrag und Empfänger, darunter über die ganze Breite ein lesbarer Auszug des Blatts mit Nummer,
/// Positionen und Summen (ein Tipp zeigt das ganze PDF) und das Zahlungsziel als Maßband. Pflichtangaben stehen nur da, wenn etwas fehlt (rot, mit dem
/// Weg dorthin); sonst liegt die Liste im „…“-Menü. Dann der Schalter für die XRechnung. Unten die E-Mail und direkt darunter EIN
/// Hauptknopf: fehlende Angabe ergänzen, senden oder erinnern. „Nur PDF teilen“ liegt im „…“-Menü.
struct SendView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let documentID: UUID
    /// Liegt als Blatt über der Liste (Erinnerung): Kreuz statt Pfeil.
    var isSheet = false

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
    /// PDF oder XRechnung ließ sich nicht schreiben (voller Speicher): Dann geht nichts Halbes hinaus.
    @State private var hasFailed = false
    @State private var showPreview = false
    @State private var showAllChecks = false
    @State private var showItems = false
    @State private var mailDraft: MailDraft?
    /// Die Mail ging nicht hinaus: Das steht da, sobald das Mailfenster zu ist.
    @State private var mailFailed = false
    @State private var showsMailFailure = false
    @State private var share: ShareTarget?
    @State private var fixing: FixTarget?
    @State private var askSent = false
    @State private var didShare = false
    /// Genau die Dateien, die zuletzt ins Teilen-Blatt gingen; sie werden beim Markieren als gesendet aufbewahrt.
    @State private var sharedFiles: [URL] = []
    @State private var confirmMark = false
    /// Der Entwurf trägt ein altes Datum: erst fragen, dann auf diesem Weg hinaus.
    @State private var askDate = false
    @State private var way = Way.send
    /// „Datum behalten“ gilt, solange diese Seite offen ist.
    @State private var keepsDate = false

    /// Wege, auf denen ein Dokument die App verlässt.
    private enum Way { case send, other, pdfOnly }
    /// Schließt die Seite über `CloseOnRequest`. Läse diese Seite `dismiss` selbst, berechnete SwiftUI sie bei jeder Bewegung im
    /// Seitenstapel neu; unter Last kam sie so nie zur Ruhe und blieb weiß.
    @State private var wantsClose = false
    /// Einmal beim Erscheinen gefragt: Die Antwort kommt vom Maildienst des Systems und ist zu langsam für jedes Neuzeichnen.
    @State private var canMail = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Kleines iPhone (SE), nur für die neue Gestaltung.
    @State private var isCompact = false

    var body: some View {
        if let doc = store.document(documentID) {
            content(doc)
        } else {
            ContentUnavailableView(T("send.missing"), systemImage: "doc.questionmark")
        }
    }

    private func content(_ doc: BillingDocument) -> some View {
        let company = store.issuer(for: doc)
        let now = SendSituation(doc: doc, checks: store.checks(for: doc), hasSentXML: SentArchive.file("xml", for: doc.id) != nil, today: store.today)
        // Neue Gestaltung: Fehlt etwas, zeigt das Blatt selbst seine Lücken. Ist alles da, gilt wieder die gewohnte Seite.
        let gaps: SendGaps? = LookVariant.shown(lookRaw) == .bold ? SendGaps(doc: doc, situation: now, company: company) : nil
        // Die Taste bleibt auch in größter Schrift stehen, sonst läge sie auf kleinen iPhones unter dem ersten Bild.
        return FooterPage(keepsFooter: true) {
            VStack(alignment: .leading, spacing: 0) {
                if let gaps {
                    GapSheet(doc: doc, gaps: gaps, isCompact: isCompact, reason: { fixHint($0, doc) }, fix: { fix($0) }, preview: { showPreview = true })
                    Hairline()
                } else {
                    excerpt(doc, now)
                    Hairline()
                    if showAllChecks || now.checks.contains(where: { !$0.ok }) { checkLines(doc, now) }
                }
                if now.skontoOnlyInNote { skontoRow }
                if now.isInvoice { attachRow(doc, now) }
            }
            .padding(.horizontal, 20)
        } footer: {
            if let gaps {
                mainButton(doc, company: company, now, fixes: gaps.first)
            } else {
                footer(doc, company: company, now)
            }
        }
        .onGeometryChange(for: Bool.self) { proxy in
            let insets = proxy.safeAreaInsets
            return proxy.size.height + insets.top + insets.bottom < 720
        } action: { isCompact = $0 }
        .modifier(SendHeader(title: now.step == .remind ? T("job.sendReminder") : sendTitle(doc), isSheet: isSheet, close: { wantsClose = true }, menu: menu(doc, now)))
        .task(id: FileKey(doc: doc, company: company, xml: now.shareXML)) {
            makeFiles(doc, xml: now.shareXML)
        }
        .sheet(isPresented: $showPreview) {
            PDFPreviewSheet(doc: doc, company: company)
        }
        .sheet(item: $mailDraft, onDismiss: {
            if mailFailed { showsMailFailure = true }
            mailFailed = false
        }) { draft in
            MailComposer(draft: draft) { result in
                mailFailed = result == .failed
                if result == .sent, doc.sentAt == nil { store.markSent(doc.id, files: draft.attachments) }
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
        .alert(T("send.ask.title"), isPresented: $askSent) {
            Button(T("send.markSent")) { store.markSent(doc.id, files: sharedFiles) }
            Button(T("send.ask.no"), role: .cancel) {}
        } message: {
            Text(naming(doc) + (now.isInvoice ? "\n" + T("send.mark.message") : ""))
        }
        .alert(T("send.mark.title"), isPresented: $confirmMark) {
            Button(T("send.markSent")) { store.markSent(doc.id, files: files) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(markMessage(doc, isOld: now.isOld))
        }
        .modifier(OldDateAlert(
            isPresented: $askDate,
            message: doc.kind == .offer ? T("send.oldDate.offer", longDate(doc.issueDate)) : T("send.oldDate.message", longDate(doc.issueDate)),
            today: { answerDate(movesToToday: true) },
            keep: { answerDate(movesToToday: false) }
        ))
        .modifier(MailFailedAlert(isPresented: $showsMailFailure))
        .background { CloseOnRequest(isRequested: $wantsClose) }
        .onAppear {
            canMail = MailComposer.canSend
            if ScreenshotSupport.shotOpen == "sendMissing" { showAllChecks = true }
        }
    }

    /// Schreibt die Dateien. Fehlt eine davon, gilt keine: Sonst ginge die Rechnung still ohne XRechnung hinaus.
    private func makeFiles(_ doc: BillingDocument, xml: Bool) {
        let made = SendFiles.write(doc: doc, company: store.issuer(for: doc), includeXML: xml)
        hasFailed = !SendFiles.isComplete(made, includeXML: xml)
        files = hasFailed ? [] : made
        pdfOnly = files.filter { $0.pathExtension.lowercased() == "pdf" }
    }

    private func menu(_ doc: BillingDocument, _ now: SendSituation) -> some View {
        Menu {
            Button(T("editor.preview"), systemImage: "eye") { showPreview = true }
            if now.isInvoice, !showAllChecks, now.checks.allSatisfy(\.ok) {
                Button(T("send.checks.line", now.checks.count, now.checks.count), systemImage: "checklist") {
                    withMotion { showAllChecks = true }
                }
            }
            if now.shareXML || now.isBlocked, now.allowsPDFOnly, !pdfOnly.isEmpty {
                Button(T("send.share.pdfOnly"), systemImage: "doc") { leave(.pdfOnly, doc, now) }
            }
            if !now.isBlocked, !files.isEmpty, canMail || now.step == .remind {
                Button(T("send.share.other"), systemImage: "square.and.arrow.up") { leave(.other, doc, now) }
            }
        } label: {
            RoundIcon(symbol: "ellipsis").accessibilityLabel(T("editor.more"))
        }
    }

    // MARK: Auszug und Empfänger

    /// Betrag und Empfänger groß, dann das Blatt mit den Positionen und die Frist. Alle Zahlen kommen aus dem Dokument, das verschickt wird.
    private func excerpt(_ doc: BillingDocument, _ now: SendSituation) -> some View {
        let issued = doc.asIssued
        let content = SendExcerpt(issued)
        let isReminder = now.step == .remind
        // Bei der Erinnerung zählt, was noch offen ist.
        let amount = isReminder ? doc.totals.dueCents : content.total.cents
        let received = isReminder ? doc.paidCents - issued.paidCents : 0
        return VStack(alignment: .leading, spacing: 0) {
            BigAmount(text: amount.euro)
            Text(doc.customer.name.isEmpty ? T("doc.noCustomer") : T("send.to", doc.customer.name))
                .font(.app(.body))
                .foregroundStyle(Palette.ink)
            address(issued, isReminder: isReminder)
            if received > 0 {
                Text(T("row.partlyPaid", received.euro.unbroken)).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
            }
            if typeSize.isAccessibilitySize {
                largeSheetRow(doc, isReminder: isReminder).padding(.top, 10)
            } else {
                dueLine(doc, isReminder: isReminder)
                sheet(doc, content).padding(.top, 20)
            }
            if !isReminder, let due = termEnd(doc) { term(doc, due: due).padding(.top, 20) }
            if !isReminder { serviceLine(issued) }
            if typeSize.isAccessibilitySize { positions(content, received: received).padding(.top, 6) }
        }
        .padding(.bottom, typeSize.isAccessibilitySize ? 0 : 20)
    }

    /// Die Anschrift unter dem Namen; im Auszug des Blatts steht sie nicht.
    @ViewBuilder
    private func address(_ doc: BillingDocument, isReminder: Bool) -> some View {
        let lines = DocumentPDF.lines(doc.customer).components(separatedBy: "\n").filter { !$0.isEmpty }
        if !isReminder, lines.count > 1 {
            Text(lines.dropFirst().joined(separator: ", "))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Der Leistungstag, wie er auf dem Blatt steht; Rechnungsdatum und Frist nennt das Maßband darüber.
    @ViewBuilder
    private func serviceLine(_ doc: BillingDocument) -> some View {
        let value: String? = doc.isServicePending ? T("pdf.servicePending") : doc.serviceText(DocumentPDF.date)
        if doc.kind.isInvoice, let value {
            SideBySide(alignment: .firstTextBaseline) {
                Text(doc.isServicePending ? T("pdf.service") : (doc.servicePeriod == nil ? T("pdf.serviceDate") : T("pdf.servicePeriod")))
                    .foregroundStyle(Palette.muted)
            } trailing: {
                Text(value).monospacedDigit().foregroundStyle(Palette.ink)
            }
            .font(.app(.subheadline))
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
        }
    }

    /// Nur bei sehr großer Schrift, wo das Blatt mit Positionen und Summen fehlt: die Positionen in einer Zeile zum Aufklappen. Ist die
    /// große Zahl nicht einfach Netto plus Steuer (Abschläge, Storno, Zahlungen), stehen die Summen immer da.
    @ViewBuilder
    private func positions(_ content: SendExcerpt, received: Int) -> some View {
        let showsTotal = content.showsTotal || received > 0
        let summary = content.summary
        let isOpen = showItems && !summary.isEmpty
        VStack(alignment: .leading, spacing: 0) {
            if !summary.isEmpty {
                Hairline()
                positionsButton(summary)
            }
            if isOpen {
                ForEach(Array(content.lines.enumerated()), id: \.offset) { _, line in excerptLine(line) }
                if content.hidden > 0 {
                    Text(T("send.more", content.hidden)).font(.app(.subheadline)).foregroundStyle(Palette.muted).padding(.vertical, 5)
                }
            }
            if isOpen || showsTotal {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(content.sums.enumerated()), id: \.offset) { _, row in sumRow(row, isTotal: false) }
                    if showsTotal { sumRow(content.total, isTotal: true).padding(.top, 4) }
                }
                .padding(.top, 2)
                .padding(.bottom, 14)
            }
        }
    }

    private func positionsButton(_ summary: String) -> some View {
        Button {
            withMotion { showItems.toggle() }
        } label: {
            HStack(spacing: 12) {
                Text(summary)
                    .font(.app(.body))
                    .monospacedDigit()
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                RowArrow(symbol: showItems ? "chevron.up" : "chevron.down")
            }
            .padding(.vertical, 11)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(showItems ? T("offers.collapse") : T("offers.expand"))
    }

    /// Sehr große Schrift: Nummer und Frist in Worten, das Blatt öffnet sich mit „Ansehen“.
    private func largeSheetRow(_ doc: BillingDocument, isReminder: Bool) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 1) {
                Text(DocumentPDF.title(doc) + " " + doc.number).font(.app(.body, .medium)).monospacedDigit().foregroundStyle(Palette.ink)
                dueLine(doc, isReminder: isReminder)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
            Button(T("send.view")) { showPreview = true }
                .buttonStyle(OutlinePillStyle())
                .accessibilityHint(T("send.preview.hint"))
        }
    }

    /// Auszug des Blatts in lesbarer Größe: Titel mit Nummer, Positionen mit Menge und Preis, Summen. Alles aus genau dem Dokument, das
    /// verschickt wird (`SendExcerpt`). Immer weiß, auch dunkel, mit einer Kante rundum. Ein Tipp öffnet das ganze PDF.
    private func sheet(_ doc: BillingDocument, _ content: SendExcerpt) -> some View {
        let paper = RoundedRectangle(cornerRadius: 6)
        return Button { showPreview = true } label: {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Text(DocumentPDF.title(doc) + " " + doc.number)
                        .font(.app(.body, .semibold))
                        .monospacedDigit()
                        .frame(maxWidth: .infinity, alignment: .leading)
                    magnifier
                }
                Rectangle().fill(Palette.onLime).frame(height: 1)
                ForEach(Array(content.lines.enumerated()), id: \.offset) { _, line in
                    VStack(alignment: .leading, spacing: 0) {
                        paperRow(line.title, line.cents.euro).font(.app(.subheadline, .medium))
                        if !line.detail.isEmpty { Text(line.detail).monospacedDigit().foregroundStyle(Self.paperMuted) }
                    }
                }
                if content.hidden > 0 { Text(T("send.more", content.hidden)).foregroundStyle(Self.paperMuted) }
                Rectangle().fill(Palette.onLime.opacity(0.2)).frame(height: 1)
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(content.sums.enumerated()), id: \.offset) { _, row in
                        paperRow(row.title, row.cents.euro)
                            .font(.app(.subheadline, row.strong ? .medium : .regular))
                            .foregroundStyle(row.strong ? Palette.onLime : Self.paperMuted)
                    }
                    // Etwas größer und kräftiger als die Posten darüber, damit die Summe als Summe zu erkennen ist.
                    paperRow(content.total.title, content.total.cents.euro).font(.app(.body, .semibold)).padding(.top, 4)
                }
            }
            .font(.app(.subheadline))
            .foregroundStyle(Palette.onLime)
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white, in: paper)
            .overlay { paper.strokeBorder(Palette.tick, lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(DocumentPDF.title(doc) + " " + doc.number)
        .accessibilityValue(content.summary)
        .accessibilityHint(T("send.preview.hint"))
        .accessibilityAction { showPreview = true }
    }

    /// Leise Schrift auf dem immer weißen Papier.
    private static let paperMuted = Palette.onLime.opacity(0.66)

    private func paperRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(value).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7).layoutPriority(1)
        }
    }

    /// Zeigt, dass ein Tipp das ganze Blatt öffnet.
    private var magnifier: some View {
        Image(systemName: "plus.magnifyingglass").font(.system(size: 17, weight: .semibold))
    }

    /// Bei der Erinnerung der Verzug; sonst die Frist in Worten, wenn es keine Strecke gibt.
    @ViewBuilder
    private func dueLine(_ doc: BillingDocument, isReminder: Bool) -> some View {
        if isReminder || termEnd(doc) == nil, let due = doc.dueDate, doc.cancelsNumber == nil {
            let date = ScalePen.shortDate(due)
            Group {
                if isReminder {
                    Text(TapeModel.dueText(store.today.days(to: due))).foregroundStyle(Palette.alert)
                } else {
                    Text(doc.kind == .offer ? T("row.validUntil", date) : T("send.payBy", date)).foregroundStyle(Palette.muted)
                }
            }
            .font(.app(.subheadline))
            .monospacedDigit()
        }
    }

    /// Das Zahlungsziel (beim Angebot die Gültigkeit), wenn es eine Strecke gibt; sonst steht es nur als Text (`dueLine`).
    private func termEnd(_ doc: BillingDocument) -> Date? {
        guard !typeSize.isAccessibilitySize, doc.cancelsNumber == nil, let due = doc.dueDate, doc.issueDate.days(to: due) > 0 else { return nil }
        return due
    }

    /// Von der Rechnung bis zum Zahlungsziel, ein Strich je Tag.
    private func term(_ doc: BillingDocument, due: Date) -> some View {
        let isToday = store.today.days(to: doc.issueDate) == 0
        let end = ScalePen.shortDate(due)
        return VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                // Links und rechts gleich breit, damit die Tage über der Mitte des Bands stehen.
                Text(isToday ? T("scale.today") : ScalePen.shortDate(doc.issueDate)).frame(maxWidth: .infinity, alignment: .leading)
                Text(TermRuler.text(doc.issueDate.days(to: due))).foregroundStyle(Palette.muted).layoutPriority(1)
                Text(doc.kind == .offer ? T("row.validUntil", end) : T("send.payBy", end)).font(.app(.subheadline, .semibold))
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .font(.app(.subheadline))
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            TermRuler(start: doc.issueDate, end: due)
        }
        .accessibilityElement(children: .combine)
    }

    private func excerptLine(_ line: SendExcerpt.Line) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 0) {
                Text(line.title).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                if !line.detail.isEmpty {
                    Text(line.detail).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
                }
            }
        } trailing: {
            Text(line.cents.euro).font(.app(.body)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6).foregroundStyle(Palette.ink)
        }
        .padding(.vertical, 5)
        .accessibilityElement(children: .combine)
    }

    private func sumRow(_ row: DocumentSums.Row, isTotal: Bool) -> some View {
        let isStrong = isTotal || row.strong
        return SideBySide(alignment: .firstTextBaseline) {
            Text(row.title)
        } trailing: {
            Text(row.cents.euro).lineLimit(1).minimumScaleFactor(0.6)
        }
        .font(isStrong ? .app(.body, .semibold) : .app(.subheadline))
        .monospacedDigit()
        .foregroundStyle(isStrong ? Palette.ink : Palette.muted)
        .padding(.vertical, 1.5)
        .accessibilityElement(children: .combine)
    }

    /// Die E-Mail gleich über dem Knopf. Ein Tipp ändert oder ergänzt sie; auf einer ausgestellten Rechnung steht sie fest.
    @ViewBuilder
    private func recipient(_ doc: BillingDocument) -> some View {
        if doc.isLocked && !doc.customer.email.isEmpty {
            recipientText(doc, canEdit: false).accessibilityElement(children: .combine)
        } else {
            Button { fixing = FixTarget(key: .buyerEmail) } label: { recipientText(doc, canEdit: true) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
        }
    }

    private func recipientText(_ doc: BillingDocument, canEdit: Bool) -> some View {
        let email = doc.customer.email
        return HStack(spacing: 14) {
            Text(email.isEmpty ? T("send.addEmail").keepsHyphen : T("send.toEmail", email))
                .font(.app(.body))
                .foregroundStyle(Palette.ink)
                .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                .minimumScaleFactor(0.7)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            if canEdit { RowArrow() }
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func footer(_ doc: BillingDocument, company: Company, _ now: SendSituation) -> some View {
        VStack(spacing: 2) {
            recipient(doc)
            mainButton(doc, company: company, now)
            if let sent = doc.sentAt {
                Text(T("send.sentOn", sent.formatted(.inApp.day().month(.abbreviated).year().locale(LanguageSettings.shared.locale))))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .frame(minHeight: 44)
            } else if !now.isBlocked {
                Button(T("send.markSentLong")) {
                    if doc.kind == .offer { store.markSent(doc.id) } else { confirmMark = true }
                }
                .buttonStyle(QuietButtonStyle())
            }
        }
    }

    private func naming(_ doc: BillingDocument) -> String {
        doc.number + " · " + (doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name)
    }

    private func markMessage(_ doc: BillingDocument, isOld: Bool) -> String {
        var lines = [naming(doc)]
        if isOld { lines.append(T("send.mark.oldDate", longDate(doc.issueDate))) }
        lines.append(T("send.mark.message"))
        return lines.joined(separator: "\n")
    }

    private func longDate(_ date: Date) -> String {
        date.formatted(.inApp.day().month(.wide).year().locale(LanguageSettings.shared.locale)).unbroken
    }

    // MARK: Altes Datum

    /// Vor jedem Weg hinaus: Liegt der Entwurf schon länger, erst nach dem Datum fragen.
    private func leave(_ way: Way, _ doc: BillingDocument, _ now: SendSituation) {
        self.way = way
        if now.isOld, !keepsDate { askDate = true } else { start(way, doc) }
    }

    private func answerDate(movesToToday: Bool) {
        if movesToToday { store.moveToToday(documentID, today: store.today) } else { keepsDate = true }
        guard let doc = store.document(documentID) else { return }
        if movesToToday {
            // Genau das neue Blatt geht hinaus, nicht das mit dem alten Datum.
            makeFiles(doc, xml: files.contains { $0.pathExtension.lowercased() == "xml" })
            if hasFailed { return }
        }
        Task { @MainActor in
            // Die Frage muss erst zu sein, bevor Mail oder Teilen aufgeht.
            try? await Task.sleep(nanoseconds: 450_000_000)
            start(way, doc)
        }
    }

    /// Sind die Dateien aus dem Zwischenspeicher verschwunden, entstehen sie neu: Ohne Anhang geht nichts hinaus.
    private func hasFiles(_ doc: BillingDocument) -> Bool {
        guard !files.isEmpty else { return false }
        if !files.allSatisfy({ FileManager.default.isReadableFile(atPath: $0.path) }) {
            makeFiles(doc, xml: files.contains { $0.pathExtension.lowercased() == "xml" })
        }
        return !hasFailed
    }

    private func start(_ way: Way, _ doc: BillingDocument) {
        guard hasFiles(doc) else { return }
        switch way {
        case .pdfOnly: startShare(pdfOnly, doc)
        case .other: startShare(files, doc)
        case .send:
            // Direkt per Mail, Kundenadresse vorbelegt, danach automatisch „gesendet“; ohne Mail-Konto über Teilen.
            guard MailComposer.canSend else { return startShare(files, doc) }
            mailDraft = MailDraft(recipient: doc.customer.email,
                                  subject: DocumentPDF.title(doc) + " " + doc.number,
                                  body: T("mail.body", DocumentPDF.title(doc), doc.number, store.issuer(for: doc).party.name),
                                  attachments: files)
        }
    }

    private func startShare(_ items: [URL], _ doc: BillingDocument) {
        sharedFiles = items
        share = ShareTarget(items: items, subject: DocumentPDF.title(doc) + " " + doc.number, message: nil)
    }

    // MARK: Pflichtangaben

    private func checkLines(_ doc: BillingDocument, _ now: SendSituation) -> some View {
        let missing = now.checks.filter { !$0.ok }
        let done = now.checks.count - missing.count
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withMotion { showAllChecks.toggle() }
            } label: {
                // Haken und erste Zeile auf einer Höhe, auch wenn der Satz in großer Schrift umbricht.
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: missing.isEmpty ? "checkmark" : "exclamationmark")
                        .font(.app(.body, .semibold))
                        .frame(minWidth: 18)
                        .accessibilityHidden(true)
                    Text(T("send.checks.line", done, now.checks.count))
                        .font(.app(.body))
                        .monospacedDigit()
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    RowArrow(symbol: showAllChecks ? "chevron.up" : "chevron.down")
                }
                .foregroundStyle(missing.isEmpty ? Palette.ink : Palette.alert)
                .padding(.vertical, 11)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(showAllChecks ? T("offers.collapse") : T("offers.expand"))

            if showAllChecks {
                ForEach(missing + now.checks.filter(\.ok), id: \.key) { item in
                    if item.ok { checkLine(item) } else { gapLine(item, more: 0, doc) }
                }
                Text(T("send.advice.short"))
                    .font(.app(.footnote))
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 6)
                    .padding(.bottom, 14)
            } else if let first = missing.first {
                gapLine(first, more: missing.count - 1, doc)
            }
            Hairline()
        }
    }

    /// Skonto steht nur frei in der Notiz: Die E-Rechnung kann es so nicht lesen. Ein Tipp öffnet das Feld dafür.
    private var skontoRow: some View {
        VStack(spacing: 0) {
            Button { fixing = FixTarget(key: .skonto) } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("send.skontoNote")).font(.app(.body)).foregroundStyle(Palette.ink)
                        Text(T("send.skontoNote.sub")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    RowArrow()
                }
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Hairline()
        }
    }

    private func attachRow(_ doc: BillingDocument, _ now: SendSituation) -> some View {
        VStack(spacing: 0) {
            Toggle(isOn: Binding(get: { now.withXML }, set: { on in
                var updated = doc
                updated.wantsEInvoice = on
                store.save(updated)
            })) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(T("send.xrechnung.attach")).font(.app(.body)).foregroundStyle(Palette.ink)
                    Text(T("send.xrechnung.sub").keepsHyphen).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
            }
            .toggleStyle(InkSwitchStyle())
            .padding(.vertical, 8)
            Hairline()
        }
    }

    private func checkLine(_ item: ChecklistItem) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "checkmark")
                .font(.app(.footnote, .semibold))
                .foregroundStyle(Palette.ink)
                .frame(minWidth: 18)
                .accessibilityHidden(true)
            Text(T("check.\(item.key.rawValue)").keepsHyphen).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("send.checkDone", T("check.\(item.key.rawValue)")))
    }

    /// Fehlende Angabe: rot, mit dem Grund oder Weg darunter; ein Tipp öffnet genau das richtige Feld.
    private func gapLine(_ item: ChecklistItem, more: Int, _ doc: BillingDocument) -> some View {
        // Auf einer ausgestellten Rechnung ist nur die E-Mail des Kunden noch zu ergänzen.
        let isFixed = isHeldByPayment(doc)
            ? !Self.companyKeys.contains(item.key) && item.key != .buyerEmail && item.key != .partialTooLate
            : doc.isLocked && item.key != .buyerEmail
        return Button { fix(item.key) } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("send.missingItem", T("check.\(item.key.rawValue)")).keepsHyphen)
                        .foregroundStyle(Palette.alert)
                    Text(isFixed ? T(isHeldByPayment(doc) ? "lock.paid" : "lock.gap") : fixHint(item.key, doc))
                        .font(.app(.subheadline))
                        .foregroundStyle(Palette.muted)
                    if more > 0 {
                        Text(T("send.moreMissing", more)).font(.app(.footnote)).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                if !isFixed { RowArrow() }
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isFixed)
    }

    private func fixHint(_ key: ChecklistItem.Key, _ doc: BillingDocument) -> String {
        if key == .taxNote, TaxNote.contradicts(doc, company: store.issuer(for: doc)) { return T("note.contradiction") }
        return T("check.\(key.rawValue).fix")
    }

    // MARK: Hauptknopf

    @ViewBuilder
    private func mainButton(_ doc: BillingDocument, company: Company, _ now: SendSituation, fixes wanted: ChecklistItem.Key? = nil) -> some View {
        if hasFailed {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("archive.failed")).font(.app(.subheadline)).foregroundStyle(Palette.alert).fixedSize(horizontal: false, vertical: true)
                Button(T("storage.retry")) { makeFiles(doc, xml: now.shareXML) }.buttonStyle(InkPillStyle())
            }
        } else if files.isEmpty {
            ProgressView().frame(maxWidth: .infinity, minHeight: 54)
        } else if case .fix(let key) = now.step {
            // Die gewählte E-Rechnung bleibt gewählt; der Hauptknopf führt zur fehlenden Angabe.
            // In der neuen Gestaltung zur Lücke Nummer 1 auf dem Blatt.
            Button(fixTitle(wanted ?? key, doc)) { fix(wanted ?? key) }
                .buttonStyle(InkPillStyle())
        } else if now.step == .remind {
            Button(canMail ? T("mail.reminder") : T("reminder.share")) {
                guard hasFiles(doc) else { return }
                let subject = T("reminder.subject", doc.number), text = reminderText(doc, company: company)
                if MailComposer.canSend {
                    mailDraft = MailDraft(recipient: doc.customer.email, subject: subject, body: text, attachments: files)
                } else {
                    share = ShareTarget(items: files, subject: subject, message: text)
                }
            }
            .buttonStyle(InkPillStyle())
        } else {
            Button(T("send.title")) { leave(.send, doc, now) }
                .buttonStyle(InkPillStyle())
        }
    }

    private func sendTitle(_ doc: BillingDocument) -> String {
        if doc.kind == .offer { return T("send.button.offer") }
        return doc.cancelsNumber == nil ? T("send.button.invoice") : T("send.button.storno")
    }

    private static let companyKeys: Set<ChecklistItem.Key> = [.sellerName, .sellerAddress, .sellerTaxID, .sellerEmail, .sellerContact, .iban]
    private static let customerKeys: Set<ChecklistItem.Key> = [.buyerName, .buyerAddress, .buyerEmail, .buyerVatID]

    private func fixTitle(_ key: ChecklistItem.Key, _ doc: BillingDocument) -> String {
        if key == .partialTooLate, let final = store.finalInvoiceBlockingSend(of: doc) { return T("cancel.blocked.open", final.number) }
        if key == .buyerReference { return T("send.fixBuyerRef") }
        if Self.customerKeys.contains(key) { return T("send.fixCustomer") }
        return Self.companyKeys.contains(key) ? T("send.fixCompany") : T("send.fixMissing")
    }

    /// Führt genau dorthin, wo die Angabe fehlt: Kunde, Betrieb, Angaben oder Hinweis; nur Positionen gehen zurück ins Formular.
    private func fix(_ key: ChecklistItem.Key) {
        // Schon bezahlt, aber nie gesendet: Das Formular erklärt, dass zuerst die Zahlung weg muss.
        if isHeldByPayment(store.document(documentID)), !Self.companyKeys.contains(key), key != .buyerEmail, key != .partialTooLate {
            backToForm()
            return
        }
        switch key {
        case .items, .taxRate:
            backToForm()
        case .partialTooLate:
            if let doc = store.document(documentID), let final = store.finalInvoiceBlockingSend(of: doc) {
                if isSheet { wantsClose = true }
                navigator.open(final)
            }
        default:
            fixing = FixTarget(key: key)
        }
    }

    /// Als Blatt über der Liste liegt das Formular nicht darunter; dann öffnet es sich.
    private func backToForm() {
        wantsClose = true
        if isSheet, let doc = store.document(documentID) { navigator.open(doc) }
    }

    private func isHeldByPayment(_ doc: BillingDocument?) -> Bool { doc.map { $0.isLocked && !$0.isIssued } ?? false }

    @ViewBuilder
    private func fixSheet(_ key: ChecklistItem.Key, _ doc: BillingDocument) -> some View {
        let binding = Binding<BillingDocument>(get: { store.document(documentID) ?? doc }, set: { store.save($0) })
        if Self.companyKeys.contains(key) {
            NavigationStack { CompanyForm().modifier(DoneButton()) }
        } else if Self.customerKeys.contains(key) {
            CustomerFixSheet(doc: binding, key: key)
        } else if key == .taxNote {
            NoteSheet(doc: binding, company: store.issuer(for: doc))
        } else {
            DocumentDetailsSheet(doc: binding, focus: key)
        }
    }

    /// Freundliche Zahlungserinnerung mit Nummer, Datum, offenem Betrag und Firmenname.
    private func reminderText(_ doc: BillingDocument, company: Company) -> String {
        let date = doc.issueDate.formatted(.inApp.day().month().year().locale(LanguageSettings.shared.locale))
        return T("reminder.text", doc.number, date, doc.totals.dueCents.euro, company.party.name)
    }

    private struct FileKey: Hashable {
        let doc: BillingDocument
        let company: Company
        let xml: Bool
    }
}

/// „Rechnungsdatum auf heute setzen?“ vor dem Senden eines alten Entwurfs.
private struct OldDateAlert: ViewModifier {
    @Binding var isPresented: Bool
    let message: String
    let today: () -> Void
    let keep: () -> Void

    func body(content: Content) -> some View {
        content.alert(T("send.oldDate.title"), isPresented: $isPresented) {
            Button(T("send.oldDate.today"), action: today)
            Button(T("send.oldDate.keep"), action: keep)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(message)
        }
    }
}

/// Die Mail-App meldet einen Fehler: Es ging nichts hinaus, der Nutzer kann es gleich noch einmal versuchen.
private struct MailFailedAlert: ViewModifier {
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.alert(T("mail.failed.title"), isPresented: $isPresented) {
            Button(T("storage.damaged.ok"), role: .cancel) {}
        } message: {
            Text(T("mail.failed.message"))
        }
    }
}

/// Liest `dismiss` abseits der Seite, damit nur diese leere Ansicht neu berechnet wird, wenn sich der Seitenstapel bewegt.
private struct CloseOnRequest: View {
    @Binding var isRequested: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Color.clear
            .accessibilityHidden(true)
            .onChange(of: isRequested) { _, wanted in
                guard wanted else { return }
                isRequested = false
                dismiss()
            }
    }
}

/// Kopf von „Senden“: als Unterseite mit Pfeil, als Blatt mit Kreuz; das Menü bleibt dabei.
private struct SendHeader<MenuButton: View>: ViewModifier {
    let title: String
    let isSheet: Bool
    let close: () -> Void
    let menu: MenuButton

    func body(content: Content) -> some View {
        if isSheet {
            content
                .safeAreaInset(edge: .top, spacing: 0) { SheetHeader(title: title, onClose: close) { menu } }
                .toolbar(.hidden, for: .navigationBar)
        } else {
            content.subpage(title) { menu }
        }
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
                    case .buyerAddress:
                        // Der Name steht schon da; gesucht ist die Anschrift.
                        TextField(T("party.street"), text: $party.street)
                            .textContentType(.fullStreetAddress)
                            .focused($focused)
                        TextField(T("party.postcode"), text: $party.postcode)
                            .textContentType(.postalCode)
                            .keyboardType(.numbersAndPunctuation)
                        TextField(T("party.city"), text: $party.city)
                            .textContentType(.addressCity)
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
/// Eine gesendete Rechnung kommt immer aus der Ablage, also genau so, wie sie verschickt wurde.
enum SendFiles {
    /// Sind alle verlangten Dateien wirklich da?
    static func isComplete(_ files: [URL], includeXML: Bool) -> Bool {
        let types = Set(files.map { $0.pathExtension.lowercased() })
        return types.contains("pdf") && (!includeXML || types.contains("xml"))
    }

    static func write(doc: BillingDocument, company: Company, includeXML: Bool) -> [URL] {
        let folder = doc.id.uuidString
        try? FileManager.default.removeItem(at: SharedFiles.root.appendingPathComponent(folder, isDirectory: true))
        return contents(doc: doc, company: company, includeXML: includeXML).compactMap { SharedFiles.write($0.data, name: $0.name, folder: folder) }
    }

    /// PDF und, wenn gewünscht, XRechnung eines Dokuments.
    static func contents(doc: BillingDocument, company: Company, includeXML: Bool) -> [(data: Data, name: String)] {
        let letter = pdf(doc: doc, company: company)
        guard includeXML else { return [letter] }
        return [letter, kept("xml", doc) { (Data(XRechnungCII.xml(for: doc.asIssued, company: company).utf8), XRechnungCII.fileName(for: doc)) }]
    }

    static func pdf(doc: BillingDocument, company: Company) -> (data: Data, name: String) {
        kept("pdf", doc) { (DocumentPDF.data(for: doc.asIssued, company: company), DocumentPDF.fileName(for: doc)) }
    }

    /// Bei gesendeten Rechnungen die abgelegte Datei. Fehlt sie (ältere Fassung der App, XRechnung erst später gewählt),
    /// entsteht sie einmal aus den festgeschriebenen Angaben und wird abgelegt.
    private static func kept(_ type: String, _ doc: BillingDocument, make: () -> (Data, String)) -> (data: Data, name: String) {
        let isSent = doc.kind.isInvoice && doc.sentAt != nil
        if isSent, let file = SentArchive.file(type, for: doc.id), let data = try? Data(contentsOf: file) {
            return (data, file.lastPathComponent)
        }
        let made = make()
        if isSent { SentArchive.keep(made.0, name: made.1, for: doc.id) }
        return (made.0, made.1)
    }
}
