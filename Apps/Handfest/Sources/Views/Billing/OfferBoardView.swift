import SwiftUI
import PhotoCore

/// Neue Gestaltung der Angebote (`LookVariant.bold`): oben, was zugesagt und noch nicht berechnet ist, darunter der größte dieser
/// Aufträge mit seinem Bild und dem Knopf zur Rechnung. Dann die übrigen zugesagten, die wartenden mit ihrer Restzeit, Entwürfe und
/// Erledigtes. Ist nichts zugesagt, steht das Angebot groß da, das zuerst abläuft.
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
                ForEach(board.otherAccepted) { jobRow($0) }
                if !board.waiting.isEmpty {
                    GroupTitle(title: T("offers.group.waiting"), trailing: board.waitingCents.euro).padding(.bottom, 9)
                    ForEach(board.waiting) { waitingRow($0, isNext: $0.id == board.waiting.first?.id) }
                }
            case .answer(let doc):
                amount(board.waitingCents, T(board.waiting.count == 1 ? "offers.waitingOne" : "offers.waitingSum"))
                answerLead(doc, board)
                ForEach(board.otherWaiting) { waitingRow($0, isNext: false) }
                paidJobs(board.otherAccepted)
            case .none:
                paidJobs(board.otherAccepted)
            }
            plain(.drafts, board.drafts)
            plain(.done, board.done)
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

    /// Steht sonst nichts auf der Seite, darf das Bild groß sein.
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
                JobShareScale(share: share, height: 18)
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
                .padding(.bottom, board.otherWaiting.isEmpty ? 0 : 16)
        }
    }

    /// Vom Senden bis zum letzten gültigen Tag: schwarz ist, was noch bleibt.
    @ViewBuilder
    private func term(_ doc: BillingDocument) -> some View {
        let start = doc.sentAt ?? doc.issueDate
        VStack(alignment: .leading, spacing: 6) {
            if let end = doc.dueDate, let term = OfferTerm(start: start, end: end, today: store.today) {
                OfferTermBand(term: term, start: start)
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

    /// Tippen öffnet den Auftrag; die Rechnung steht dort als Hauptknopf und hier bei langem Druck.
    private func jobRow(_ job: OfferBoard.Job) -> some View {
        var parts = [job.isPartlyBilled ? T("offers.restAfter", work(job.offer)) : work(job.offer)]
        if job.hasDraft { parts.append(T("offers.invoiceDraft")) }
        return NavigationLink(value: route(job)) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    titleAndAmount(name(job.offer), job.cents.euro)
                    Text(parts.joined(separator: "\n")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
                RowArrow()
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 9)
            .frame(minHeight: 60)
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
            Hairline()
            NavigationLink(value: DocRoute(id: doc.id)) {
                HStack(alignment: .top, spacing: 14) {
                    // Bei sehr großer Schrift braucht der Text die ganze Breite.
                    if !isLarge { WorkFigure(picture: store.workPicture(for: doc.id)) }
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
                .padding(.vertical, 11)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .contextMenu { answers(doc) }
            .accessibilityActions { answers(doc) }
            .overlay(alignment: .bottomTrailing) {
                if asks, !isLarge { answerButton(doc).padding(.bottom, 11) }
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

    /// Restzeit als Stück Maßband und in Worten; reicht die Breite nicht, nur in Worten.
    @ViewBuilder
    private func rest(_ validity: OfferValidity, end: Date?) -> some View {
        if validity.isExpired {
            Text(end.map(expired) ?? validity.text)
                .font(.app(.subheadline, .semibold))
                .foregroundStyle(Palette.alert)
        } else {
            let words = Text(validity.text)
                .font(.app(.subheadline, validity.isSoon ? .semibold : .regular))
                .foregroundStyle(validity.isSoon ? Palette.ink : Palette.muted)
            if isLarge || validity.daysLeft == 0 {
                words
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 9) {
                        DayTape(today: store.today, days: validity.daysLeft)
                        words.lineLimit(1).fixedSize()
                    }
                    words
                }
            }
        }
    }

    /// Zugesagt, aber es bleibt nichts zu berechnen (der Rechnungsentwurf ist schon bezahlt): weiter erreichbar, zählt oben nicht mit.
    @ViewBuilder
    private func paidJobs(_ jobs: [OfferBoard.Job]) -> some View {
        if !jobs.isEmpty {
            GroupTitle(title: T("offers.group.accepted"))
            ForEach(jobs) { jobRow($0) }
        }
    }

    @ViewBuilder
    private func plain(_ group: OfferListView.Group, _ docs: [BillingDocument]) -> some View {
        if !docs.isEmpty {
            GroupTitle(title: group.title)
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

/// Das Bild des großen Auftrags: eigenes Foto, sonst die gemessene Wand im Maß, sonst das Zeichen der Leistung. Alles steht auch in
/// den Dokumenten, darum liest VoiceOver es nicht vor.
private struct LeadPicture: View {
    let picture: WorkPicture
    let height: CGFloat

    var body: some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch picture {
        case .photo(let name): WorkPhoto(name: name, height: height, maxSide: 1200)
        // Die Zeichnung braucht Platz für ihre Meterzahlen.
        case .sketch(let measurement): WallSketch(measurement).frame(height: max(height, 176))
        case .drawing(let drawing): sign(drawing.symbol)
        case .none: sign("doc.text")
        }
    }

    private func sign(_ symbol: String) -> some View {
        Palette.band
            .frame(height: min(height, 136))
            .overlay { Image(systemName: symbol).font(.system(size: 44, weight: .light)).foregroundStyle(Palette.ink) }
    }
}

/// Die Gültigkeit als Maßband: ein Strich je Tag, Montage länger; schwarz ist, was noch bleibt.
private struct OfferTermBand: View {
    let term: OfferTerm
    let start: Date

    var body: some View {
        Canvas { context, size in
            let split = size.width * term.elapsedShare
            context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.band))
            context.fill(Path(CGRect(x: split, y: 0, width: size.width - split, height: size.height)), with: .color(Palette.button))
            for day in TermRuler.ticks(start, days: term.days, width: size.width) {
                let x = size.width * CGFloat(day) / CGFloat(term.days)
                let length: CGFloat = TapePen.isMonday(start, plus: day) ? size.height - 2 : 11
                ScalePen.tick(context, x: x, y: 0, length: length, color: x > split ? Palette.onButton : Palette.bandTick)
            }
        }
        .frame(height: 26)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}
