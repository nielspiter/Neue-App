import SwiftUI
import PhotoCore

/// Neue Gestaltung der Angebote (`LookVariant.bold`): oben, was zugesagt und noch nicht berechnet ist, darunter der größte dieser
/// Aufträge mit seinem Bild und dem Knopf zur Rechnung. Dann die übrigen zugesagten, die wartenden mit ihrer Restzeit, Entwürfe und
/// Erledigtes, jede Gruppe unter einer kräftigen Linie. Groß steht nur eine Zahl; die Zeilen haben alle dasselbe kleine Bild.
/// Ist nichts zugesagt, steht das Angebot groß da, das zuerst abläuft.
struct OfferBoardView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Kleines iPhone: flacheres Bild.
    let isCompact: Bool
    /// Fragt nach der Antwort des Kunden.
    @Binding var answering: BillingDocument?

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let board = store.offerBoard
        LazyVStack(alignment: .leading, spacing: 0) {
            switch board.lead {
            case .bill(let job):
                amount(board.toBillCents, T("offers.toBillSum"))
                jobLead(job, board)
                ForEach(board.otherAccepted) { jobRow($0, hasLine: true) }
                if !board.waiting.isEmpty {
                    groupTitle(T("offers.group.waiting"), isFirst: false)
                    ForEach(board.waiting) { waitingRow($0, isNext: $0.id == board.waiting.first?.id) }
                }
            case .answer(let doc):
                amount(board.waitingCents, T(board.waiting.count == 1 ? "offers.waitingOne" : "offers.waitingSum"))
                answerLead(doc, board)
                ForEach(board.otherWaiting) { waitingRow($0, isNext: false) }
                paidJobs(board.otherAccepted, isFirst: false)
            case .none:
                paidJobs(board.otherAccepted, isFirst: true)
            }
            plain(.drafts, board.drafts, isFirst: board.lead == OfferBoard.Lead.none && board.otherAccepted.isEmpty)
            plain(.done, board.done, isFirst: board.lead == OfferBoard.Lead.none && board.otherAccepted.isEmpty && board.drafts.isEmpty)
        }
    }

    /// Anfang einer Gruppe: eine kräftige Linie trennt sie von dem, was darüber steht. Die Zeilen selbst trennt nur eine feine.
    private func groupTitle(_ title: String, isFirst: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if !isFirst {
                Rectangle().fill(Palette.ink).frame(height: 2).accessibilityHidden(true)
            }
            // Mit der Linie genügt weniger Abstand darüber.
            GroupTitle(title: title).padding(.top, isFirst || isLarge ? 0 : -8)
        }
    }

    private func amount(_ cents: Int, _ caption: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BigAmount(text: cents.euro)
            TapeCaption(text: caption)
        }
        .padding(.top, isCompact ? 0 : 4)
        .accessibilityElement(children: .combine)
    }

    // MARK: Der große Auftrag

    /// Höhe eines Fotos; steht sonst nichts auf der Seite, darf es groß sein.
    private func pictureHeight(_ board: OfferBoard) -> CGFloat {
        if board.count == 1 { return isCompact ? 176 : 300 }
        return isCompact ? 104 : 136
    }

    private func jobLead(_ job: OfferBoard.Job, _ board: OfferBoard) -> some View {
        let doc = job.offer
        // Ein einziger Auftrag: Sein Betrag steht schon oben.
        let trailing = board.accepted.count == 1 ? doc.number : job.cents.euro
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: route(job)) {
                VStack(alignment: .leading, spacing: 0) {
                    LeadPicture(picture: store.workPicture(for: doc.id), height: pictureHeight(board))
                        .padding(.top, isCompact ? 10 : 14)
                    leadText(doc, trailing: trailing, isAmount: board.accepted.count > 1,
                             subtitle: job.isPartlyBilled ? T("offers.restAfter", work(doc)) : work(doc))
                    if !isCompact || isLarge { shares(job) }
                }
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            Button(writeTitle(job)) { write(job) }
                .buttonStyle(InkPillStyle(minHeight: isCompact ? 50 : 54))
                .padding(.top, 10)
                // Der Knopf gehört zum Auftrag darüber: Abstand, dann beginnt mit einer Linie der nächste.
                .padding(.bottom, board.count == 1 ? 0 : 12)
                .accessibilityHint(name(doc))
        }
    }

    private func leadText(_ doc: BillingDocument, trailing: String, isAmount: Bool, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SideBySide(alignment: .firstTextBaseline) {
                Text(name(doc)).font(.app(.body, .semibold)).foregroundStyle(Palette.ink)
            } trailing: {
                Text(trailing)
                    .font(.app(.body, isAmount ? .semibold : .regular))
                    .monospacedDigit()
                    .foregroundStyle(isAmount ? Palette.ink : Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .layoutPriority(1)
            }
            Text(subtitle).font(.app(.subheadline)).foregroundStyle(Palette.muted)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 10)
    }

    /// Was vom Auftrag schon bezahlt und berechnet ist; ohne Abschlag nichts.
    @ViewBuilder
    private func shares(_ job: OfferBoard.Job) -> some View {
        if let share = JobShare(job.line) {
            VStack(alignment: .leading, spacing: 4) {
                PlainBar(parts: [PlainBar.Part(share: share.paid, color: Palette.lime),
                                 PlainBar.Part(share: share.open, color: share.isOverdue ? Palette.alert : Palette.bandTick)])
                    .padding(.bottom, 2)
                if job.line.paidCents > 0 {
                    Text(T("job.paidOf", job.line.paidCents.euro, job.line.offerCents.euro))
                }
                if job.line.openCents > 0 {
                    Text(T("offers.billedOf", job.billedCents.euro, job.line.offerCents.euro))
                }
            }
            .font(.app(.subheadline))
            .monospacedDigit()
            .foregroundStyle(Palette.muted)
            .padding(.top, 9)
        }
    }

    private func answerLead(_ doc: BillingDocument, _ board: OfferBoard) -> some View {
        let isOnly = board.waiting.count == 1
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: DocRoute(id: doc.id)) {
                VStack(alignment: .leading, spacing: 0) {
                    LeadPicture(picture: store.workPicture(for: doc.id), height: pictureHeight(board))
                        .padding(.top, isCompact ? 10 : 14)
                    leadText(doc, trailing: isOnly ? doc.number : doc.totals.grossCents.euro, isAmount: !isOnly, subtitle: work(doc))
                    term(doc)
                }
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .contextMenu { answers(doc) }
            Button(T("offers.answer")) { answering = doc }
                .buttonStyle(InkPillStyle(minHeight: isCompact ? 50 : 54))
                .padding(.top, 14)
                .accessibilityHint(name(doc))
            Text(T("offers.answer.note"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
                .padding(.bottom, board.count == 1 ? 0 : 16)
        }
    }

    /// Vom Senden bis zum letzten gültigen Tag: schwarz ist, was noch bleibt.
    @ViewBuilder
    private func term(_ doc: BillingDocument) -> some View {
        let start = doc.sentAt ?? doc.issueDate
        VStack(alignment: .leading, spacing: 6) {
            if let end = doc.dueDate, let term = OfferTerm(start: start, end: end, today: store.today) {
                PlainBar(parts: [PlainBar.Part(share: 1 - term.elapsedShare, color: Palette.button)], endsRight: true)
            }
            SideBySide(alignment: .firstTextBaseline) {
                Text(T("offers.sentOn", ScalePen.shortDate(start))).foregroundStyle(Palette.muted)
            } trailing: {
                if let end = doc.dueDate {
                    let validity = OfferValidity(end: end, today: store.today)
                    let until = validity.daysLeft > 0 ? ", " + T("tape.gap.until", ScalePen.shortDate(end)) : ""
                    Text(validity.isExpired ? expired(end) : validity.text + until)
                        .font(.app(.subheadline, .semibold))
                        .foregroundStyle(validity.isExpired ? Palette.alert : Palette.ink)
                }
            }
            .font(.app(.subheadline))
            .monospacedDigit()
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 14)
    }

    // MARK: Zeilen

    /// Abstand über und unter dem Inhalt einer Zeile.
    private var rowPadding: CGFloat { isCompact ? 8 : 10 }

    /// Das kleine Bild einer Zeile, überall gleich groß: das Foto, sonst das Zeichen der Leistung.
    private func rowPicture(_ doc: BillingDocument) -> some View {
        WorkFigure(picture: store.workPicture(for: doc.id).inRow(title: doc.workTitle))
    }

    /// Tippen öffnet den Auftrag; die Rechnung steht dort als Hauptknopf und hier bei langem Druck.
    private func jobRow(_ job: OfferBoard.Job, hasLine: Bool) -> some View {
        var parts = [job.isPartlyBilled ? T("offers.restAfter", work(job.offer)) : work(job.offer)]
        if job.hasDraft { parts.append(T("offers.invoiceDraft")) }
        return NavigationLink(value: route(job)) {
            HStack(spacing: 14) {
                if !isLarge { rowPicture(job.offer) }
                VStack(alignment: .leading, spacing: 0) {
                    titleAndAmount(name(job.offer), job.cents.euro)
                    Text(parts.joined(separator: "\n")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
                RowArrow()
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, rowPadding)
            .frame(minHeight: 60)
            .overlay(alignment: .top) { if hasLine { Hairline() } }
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .contextMenu { Button(writeTitle(job)) { write(job) } }
        .accessibilityAction(named: writeTitle(job)) { write(job) }
    }

    private func titleAndAmount(_ title: String, _ amount: String) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title).lineLimit(isLarge ? nil : 2)
        } trailing: {
            Text(amount).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
        }
        .font(.app(.body, .medium))
        .foregroundStyle(Palette.ink)
    }

    /// „Antwort“ steht bei dem Angebot, das zuerst abläuft, und bei jedem, das bald abläuft oder abgelaufen ist; bei den übrigen genügt
    /// ein langer Druck oder das Angebot selbst.
    private func waitingRow(_ doc: BillingDocument, isNext: Bool) -> some View {
        let validity = doc.dueDate.map { OfferValidity(end: $0, today: store.today) }
        let asks = isNext || (validity.map { $0.isSoon || $0.isExpired } ?? false)
        return VStack(alignment: .leading, spacing: 0) {
            // Die erste steht gleich unter der Überschrift ihrer Gruppe.
            if !isNext { Hairline() }
            NavigationLink(value: DocRoute(id: doc.id)) {
                HStack(alignment: .top, spacing: 14) {
                    // Bei sehr großer Schrift braucht der Text die ganze Breite.
                    if !isLarge { rowPicture(doc) }
                    VStack(alignment: .leading, spacing: 0) {
                        titleAndAmount(name(doc), doc.totals.grossCents.euro)
                        HStack(alignment: .top, spacing: 8) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(work(doc)).font(.app(.subheadline)).foregroundStyle(Palette.muted).lineLimit(isLarge ? nil : 2)
                                if let validity { rest(validity, end: doc.dueDate) }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            // Hält den Platz frei: Der Knopf liegt über der Zeile, nicht in ihr (kein Knopf im Knopf).
                            if asks, !isLarge { answerLabel.modifier(AnswerPillShape()).padding(.top, 3).hidden() }
                        }
                    }
                }
                .multilineTextAlignment(.leading)
                .padding(.vertical, rowPadding)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .contextMenu { answers(doc) }
            .accessibilityActions { answers(doc) }
            .overlay(alignment: .bottomTrailing) {
                if asks, !isLarge { answerButton(doc).padding(.bottom, rowPadding) }
            }
            if asks, isLarge {
                Button { answering = doc } label: { Text(T("offers.answer")).frame(maxWidth: .infinity) }
                    .buttonStyle(OutlinePillStyle(inset: 13))
                    .accessibilityHint(name(doc))
                    .padding(.bottom, 16)
            }
        }
    }

    private var answerLabel: some View { Text(T("offers.answer.short")).lineLimit(1) }

    private func answerButton(_ doc: BillingDocument) -> some View {
        Button { answering = doc } label: { answerLabel }
            .buttonStyle(OutlinePillStyle(inset: AnswerPillShape.inset))
            .accessibilityLabel(T("offers.answer"))
            .accessibilityHint(name(doc))
    }

    /// Die Restzeit in Worten.
    @ViewBuilder
    private func rest(_ validity: OfferValidity, end: Date?) -> some View {
        if validity.isExpired {
            Text(end.map(expired) ?? validity.text)
                .font(.app(.subheadline, .semibold))
                .foregroundStyle(Palette.alert)
        } else {
            Text(validity.text)
                .font(.app(.subheadline, validity.isSoon ? .semibold : .regular))
                .foregroundStyle(validity.isSoon ? Palette.ink : Palette.muted)
        }
    }

    /// Zugesagt, aber es bleibt nichts zu berechnen (der Rechnungsentwurf ist schon bezahlt): weiter erreichbar, zählt oben nicht mit.
    @ViewBuilder
    private func paidJobs(_ jobs: [OfferBoard.Job], isFirst: Bool) -> some View {
        if !jobs.isEmpty {
            groupTitle(T("offers.group.accepted"), isFirst: isFirst)
            ForEach(jobs) { jobRow($0, hasLine: $0.id != jobs.first?.id) }
        }
    }

    @ViewBuilder
    private func plain(_ group: OfferListView.Group, _ docs: [BillingDocument], isFirst: Bool) -> some View {
        if !docs.isEmpty {
            groupTitle(group.title, isFirst: isFirst)
            ForEach(docs) { doc in
                NavigationLink(value: DocRoute(id: doc.id)) {
                    LedgerRow(title: name(doc), subtitle: group == .drafts ? work(doc) : doneText(doc), amount: doc.totals.grossCents.euro,
                              amountColor: Palette.muted, showsDivider: doc.id != docs.last?.id)
                        .accessibilityElement(children: .combine)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Worte und Wege

    private func name(_ doc: BillingDocument) -> String { doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name }

    private func work(_ doc: BillingDocument) -> String { doc.workTitle.isEmpty ? doc.number : doc.workTitle }

    private func expired(_ end: Date) -> String { T("offers.expiredOn", ScalePen.shortDate(end)) }

    /// Abgesagt oder abgerechnet.
    private func doneText(_ doc: BillingDocument) -> String {
        let status = store.status(of: doc)
        return work(doc) + " · " + (status == .declined ? status.title : T("offer.state.billed"))
    }

    private func route(_ job: OfferBoard.Job) -> DocRoute { DocRoute(id: job.id, isJob: job.hasPartials || job.hasDraft) }

    private func writeTitle(_ job: OfferBoard.Job) -> String {
        if job.hasDraft { return T("offer.openInvoice") }
        return job.hasPartials ? T("job.writeFinal") : T("offers.write")
    }

    private func write(_ job: OfferBoard.Job) {
        if let invoice = store.convertToInvoice(job.id) { navigator.open(invoice) }
    }

    @ViewBuilder
    private func answers(_ doc: BillingDocument) -> some View {
        Button(T("offers.answer.yes")) { answer(.accepted, doc) }
        Button(T("offers.answer.no")) { answer(.declined, doc) }
    }

    private func answer(_ decision: OfferDecision, _ doc: BillingDocument) {
        Haptics.tap()
        withMotion { store.setDecision(decision, for: doc.id) }
    }
}

/// Maße der Kapsel „Antwort“, damit der freigehaltene Platz genau so groß ist wie der Knopf darüber.
private struct AnswerPillShape: ViewModifier {
    static let inset: CGFloat = 16

    func body(content: Content) -> some View {
        content.font(.app(.subheadline, .semibold)).padding(.horizontal, Self.inset).frame(minHeight: 44)
    }
}

/// Das Bild des großen Auftrags: das eigene Foto in voller Höhe. Ohne Foto nur ein flacher Streifen mit der gemessenen Wand und ihrer
/// Fläche oder dem Zeichen der Leistung, damit die Liste früher beginnt. Alles steht auch in den Dokumenten, darum liest VoiceOver es
/// nicht vor.
struct LeadPicture: View {
    let picture: WorkPicture
    /// Höhe eines Fotos; der Streifen ist immer gleich flach.
    let height: CGFloat

    nonisolated static let strip: CGFloat = 72

    nonisolated static func height(for picture: WorkPicture, photo: CGFloat) -> CGFloat {
        if case .photo = picture { return photo }
        return min(strip, photo)
    }

    var body: some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .accessibilityHidden(true)
    }

    private var shownHeight: CGFloat { Self.height(for: picture, photo: height) }

    @ViewBuilder
    private var content: some View {
        switch picture {
        case .photo(let name): WorkPhoto(name: name, height: shownHeight, maxSide: 1200)
        case .sketch(let measurement): wall(measurement)
        case .drawing(let drawing): sign(drawing.symbol)
        case .none: sign("doc.text")
        }
    }

    /// Die Wand im Maß mit einem Strich je Meter, daneben ihre Fläche.
    private func wall(_ measurement: SiteMeasurement) -> some View {
        HStack(spacing: 16) {
            WallMini(measurement: measurement, background: Palette.band, size: CGSize(width: 132, height: shownHeight - 20))
            if let area = measurement.areaText {
                Text(area)
                    .font(.app(.title3, .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: shownHeight)
        .background(Palette.band)
    }

    private func sign(_ symbol: String) -> some View {
        Palette.band
            .frame(height: shownHeight)
            .overlay { Image(systemName: symbol).font(.system(size: 32, weight: .light)).foregroundStyle(Palette.ink) }
    }
}

/// Schlichter Balken ohne Striche für Anteile und Zeit; Striche gehören auf dieser Seite nur zum echten Maß.
struct PlainBar: View {
    struct Part {
        let share: Double
        let color: Color
    }

    let parts: [Part]
    /// Farbe der Strecke, die kein Teil füllt.
    var ground: Color = Palette.term
    /// Der gefüllte Teil endet am rechten Rand (was noch bleibt) statt am linken zu beginnen.
    var endsRight = false

    nonisolated static let height: CGFloat = 8

    /// Breiten im Maß der Anteile; zusammen nie mehr als der ganze Balken.
    nonisolated static func widths(_ shares: [Double], in width: CGFloat) -> [CGFloat] {
        var free = max(0, width)
        return shares.map { share in
            let part = min(free, max(0, width) * CGFloat(max(0, share)))
            free -= part
            return part
        }
    }

    var body: some View {
        Canvas { context, size in
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(ground))
            let widths = Self.widths(parts.map(\.share), in: size.width)
            var x: CGFloat = endsRight ? size.width - widths.reduce(0, +) : 0
            for (part, width) in zip(parts, widths) {
                context.fill(Path(CGRect(x: x, y: 0, width: width, height: size.height)), with: .color(part.color))
                x += width
            }
        }
        .frame(height: Self.height)
        .clipShape(Capsule())
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}
