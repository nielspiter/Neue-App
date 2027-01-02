import SwiftUI
import PhotoCore

/// Die Liste unter dem Hauptknopf; darin werden die Zeilen gemessen.
private let offerListSpace = "offers.list"

/// Neue Gestaltung der Angebote (`LookVariant.bold`), alles unter dem randlosen Bild (`OfferHero`): eine Aussage zum wichtigsten Auftrag
/// („1.072,41 € abrechnen“) mit ihrem Hauptknopf, darunter ruhige Gruppen: „Abrechnen“, „Wartet auf Antwort“, Entwürfe, Erledigtes. Alle
/// Zeilen sind gleich gebaut: Bild, Name und Betrag, Arbeit, Stand oder Frist. Summen stehen klein in den Überschriften.
/// Ist nichts zugesagt, steht das Angebot oben, das zuerst abläuft.
struct OfferBoardView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Environment(\.dynamicTypeSize) private var typeSize
    let board: OfferBoard
    /// Kleines iPhone.
    let isCompact: Bool
    /// Für das Bild darüber (`OfferFit`): Höhe des Textes mit dem Hauptknopf und die untere Kante jeder Zeile. Zwei getrennte Werte, damit
    /// eine Messung die andere nie überschreibt.
    @Binding var textHeight: CGFloat
    @Binding var rowEnds: [UUID: CGFloat]
    /// Fragt nach der Antwort des Kunden.
    @Binding var answering: BillingDocument?

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// So viele wartende stehen gleich bereit, damit ihre Höhen für das Bild bekannt sind; der Rest entsteht beim Rollen.
    private static let early = 5

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            lead
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { textHeight = $0 }
            list
                .coordinateSpace(.named(offerListSpace))
                // Zeilen, die beim Rollen verschwinden, behalten ihre Kante: Das Bild darf dabei nicht springen.
                .onPreferenceChange(OfferRowEnds.self) { ends in rowEnds.merge(ends) { $1 } }
        }
    }

    // MARK: Die eine Aussage

    @ViewBuilder
    private var lead: some View {
        switch board.lead {
        case .bill(let job): jobLead(job)
        case .answer(let doc): answerLead(doc)
        case .none: EmptyView()
        }
    }

    private func jobLead(_ job: OfferBoard.Job) -> some View {
        let doc = job.offer
        return VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: Self.route(job)) {
                VStack(alignment: .leading, spacing: 0) {
                    statement(T("offers.lead.bill", job.cents.euro), doc)
                    facts(job)
                }
                .leadText()
            }
            .buttonStyle(.plain)
            Button(writeTitle(job)) { write(job) }
                .buttonStyle(InkPillStyle(minHeight: isCompact ? 52 : 56))
                .padding(.top, 14)
                .accessibilityHint(name(doc))
            largePicture(doc, route: Self.route(job))
        }
        .padding(.top, 14)
        .padding(.bottom, 16)
    }

    private func answerLead(_ doc: BillingDocument) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: DocRoute(id: doc.id)) {
                VStack(alignment: .leading, spacing: 0) {
                    statement(T("offers.lead.offered", doc.totals.grossCents.euro), doc)
                    term(doc)
                }
                .leadText()
            }
            .buttonStyle(.plain)
            .contextMenu { answers(doc) }
            Button(T("offers.answer")) { answering = doc }
                .buttonStyle(InkPillStyle(minHeight: isCompact ? 52 : 56))
                .padding(.top, 14)
                .accessibilityHint(name(doc))
            if board.count == 1 {
                Text(T("offers.answer.note"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)
            }
            largePicture(doc, route: DocRoute(id: doc.id))
        }
        .padding(.top, 14)
        .padding(.bottom, 16)
    }

    /// Betrag und was damit zu tun ist, darunter Kunde und Arbeit.
    @ViewBuilder
    private func statement(_ title: String, _ doc: BillingDocument) -> some View {
        let size: CGFloat = isCompact ? 28 : 30
        Text(title)
            .font(.appSize(size, .semibold, relativeTo: .title))
            .tracking(-0.6)
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .lineLimit(isLarge ? nil : 2)
            .minimumScaleFactor(0.8)
            .accessibilityAddTraits(.isHeader)
        Text(name(doc) + ", " + work(doc))
            .font(.app(.body))
            .foregroundStyle(Palette.ink)
            .padding(.top, 2)
    }

    /// Was vom Auftrag schon bezahlt und berechnet ist; ohne Abschlag, dass noch nichts berechnet ist.
    private func facts(_ job: OfferBoard.Job) -> some View {
        let line = job.line
        return VStack(alignment: .leading, spacing: 2) {
            if job.paidCents > 0 { Text(T("offers.paidOf", job.paidCents.euro, line.offerCents.euro)) }
            if job.billedCents > 0, line.openCents > 0 || job.paidCents <= 0 {
                Text(T("offers.billedOf", job.billedCents.euro, line.offerCents.euro))
            }
            if job.apartCents > 0 { Text(T("offers.paidApart", job.apartCents.euro)) }
            if line.overdueCents > 0 {
                Text(T("start.overdueSum", line.overdueCents.euro)).font(.app(.subheadline, .semibold)).foregroundStyle(Palette.alert)
            }
            if job.hasDraft {
                Text(T("offers.invoiceDraft"))
            } else if job.paidCents <= 0, job.billedCents <= 0 {
                Text(T("offers.notBilled"))
            }
        }
        .font(.app(.subheadline))
        .monospacedDigit()
        .foregroundStyle(Palette.ink.opacity(0.78))
        .padding(.top, 4)
    }

    /// Wie lange das Angebot noch gilt und seit wann der Kunde es hat.
    private func term(_ doc: BillingDocument) -> some View {
        let sent = T("offers.sentOn", ScalePen.shortDate(doc.sentAt ?? doc.issueDate)) + ", " + T("offers.waitingOne")
        return VStack(alignment: .leading, spacing: 2) {
            if let end = doc.dueDate {
                let validity = OfferValidity(end: end, today: store.today)
                let until = validity.daysLeft > 0 ? ", " + T("tape.gap.until", ScalePen.shortDate(end)) : ""
                Text(validity.isExpired ? expired(end) : validity.text + until)
                    .font(.app(.subheadline, .semibold))
                    .foregroundStyle(validity.isExpired ? Palette.alert : Palette.ink)
            }
            Text(sent).foregroundStyle(Palette.muted)
        }
        .font(.app(.subheadline))
        .monospacedDigit()
        .padding(.top, 4)
    }

    /// Bei sehr großer Schrift stehen erst Aussage und Knopf da, dann das Bild.
    @ViewBuilder
    private func largePicture(_ doc: BillingDocument, route: DocRoute) -> some View {
        if isLarge {
            NavigationLink(value: route) { LeadPicture(picture: store.workPicture(for: doc.id), height: 220) }
                .buttonStyle(.plain)
                .accessibilityHidden(true)
                .padding(.top, 20)
        }
    }

    // MARK: Gruppen

    private var list: some View {
        let bill = board.otherToBill, waiting = board.otherWaiting, settled = board.settled
        let hasLead = board.lead != OfferBoard.Lead.none
        return VStack(alignment: .leading, spacing: 0) {
            if !bill.isEmpty {
                groupTitle(T("offers.group.bill"), total: sumText(board.billSum), meaning: T("offers.toBillSum"))
                ForEach(bill) { jobRow($0, hasLine: $0.id != bill.first?.id) }
            }
            if !waiting.isEmpty {
                groupTitle(T("offers.group.waiting"), total: sumText(board.waitingSum))
                ForEach(waiting.prefix(Self.early)) { waitingRow($0, hasLine: $0.id != waiting.first?.id) }
            }
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(waiting.dropFirst(Self.early)) { waitingRow($0, hasLine: true) }
                if !settled.isEmpty {
                    groupTitle(OfferListView.Group.accepted.title, hasLine: hasLead)
                    ForEach(settled) { jobRow($0, hasLine: $0.id != settled.first?.id) }
                }
                if !board.drafts.isEmpty {
                    groupTitle(OfferListView.Group.drafts.title, hasLine: hasLead || !settled.isEmpty)
                    ForEach(board.drafts) { quietRow($0, state: "", hasLine: $0.id != board.drafts.first?.id) }
                }
                if !board.done.isEmpty {
                    groupTitle(OfferListView.Group.done.title, hasLine: hasLead || !settled.isEmpty || !board.drafts.isEmpty)
                    ForEach(board.done) { quietRow($0, state: doneText($0), hasLine: $0.id != board.done.first?.id) }
                }
            }
        }
    }

    /// „weitere 575,96 €“, wenn ein Auftrag dieser Gruppe schon groß oben steht, sonst „insgesamt …“.
    private func sumText(_ sum: OfferBoard.GroupSum?) -> String {
        guard let sum else { return "" }
        let amount: String = sum.cents.euro.unbroken
        return sum.isRest ? T("offers.more", amount) : T("offers.total", amount)
    }

    /// Überschrift mit feiner Linie darüber. Rechts klein die Summe genau der Zeilen darunter (`OfferBoard.GroupSum`).
    /// `meaning`: was die Summe bedeutet, für VoiceOver ausgesprochen.
    private func groupTitle(_ title: String, total: String = "", meaning: String = "", hasLine: Bool = true) -> some View {
        let isOneLine: Bool = !total.isEmpty && typeSize <= .large
        let spoken = [title, total, total.isEmpty ? "" : meaning].filter { !$0.isEmpty }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 0) {
            if hasLine { Hairline() }
            GroupTitle(title: title, trailing: total, isOneLine: isOneLine)
                .padding(.top, isLarge ? 0 : -6)
                .padding(.bottom, 2)
                .accessibilityLabel(spoken)
        }
    }

    // MARK: Zeilen

    private enum Tone {
        case quiet, strong, alert

        var color: Color {
            switch self {
            case .quiet: Palette.muted
            case .strong: Palette.ink
            case .alert: Palette.alert
            }
        }
    }

    /// Tippen öffnet den Auftrag; die Rechnung steht dort als Hauptknopf und hier bei langem Druck.
    private func jobRow(_ job: OfferBoard.Job, hasLine: Bool) -> some View {
        row(job.offer, cents: job.cents, state: jobState(job), hasLine: hasLine, route: Self.route(job))
            .contextMenu { Button(writeTitle(job)) { write(job) } }
            .accessibilityAction(named: writeTitle(job)) { write(job) }
    }

    private func jobState(_ job: OfferBoard.Job) -> String {
        if job.apartCents > 0 { return T("offers.paidApart", job.apartCents.euro) }
        if job.hasDraft { return T("offers.invoiceDraft") }
        return job.isPartlyBilled ? T("offers.restAfter") : T("offers.notBilled")
    }

    /// Tippen öffnet das Angebot mit „Antwort des Kunden“; zugesagt oder abgesagt geht auch hier bei langem Druck.
    private func waitingRow(_ doc: BillingDocument, hasLine: Bool) -> some View {
        var state = ""
        var tone = Tone.quiet
        if let end = doc.dueDate {
            let validity = OfferValidity(end: end, today: store.today)
            state = validity.isExpired ? expired(end) : validity.text
            tone = validity.isExpired ? .alert : (validity.isSoon ? .strong : .quiet)
        }
        return row(doc, cents: doc.totals.grossCents, state: state, tone: tone, hasLine: hasLine, route: DocRoute(id: doc.id))
            .contextMenu { answers(doc) }
            .accessibilityActions { answers(doc) }
    }

    private func quietRow(_ doc: BillingDocument, state: String, hasLine: Bool) -> some View {
        row(doc, cents: doc.totals.grossCents, state: state, amountColor: Palette.muted, hasLine: hasLine, route: DocRoute(id: doc.id))
    }

    private func row(_ doc: BillingDocument, cents: Int, state: String, tone: Tone = .quiet, amountColor: Color = Palette.ink,
                     hasLine: Bool, route: DocRoute) -> some View {
        NavigationLink(value: route) {
            HStack(spacing: 14) {
                // Bei sehr großer Schrift braucht der Text die ganze Breite.
                if !isLarge { rowPicture(doc) }
                VStack(alignment: .leading, spacing: 0) {
                    titleAndAmount(name(doc), cents.euro, amountColor)
                    Text(work(doc)).foregroundStyle(Palette.muted).lineLimit(isLarge ? nil : 2)
                    if !state.isEmpty {
                        Text(state)
                            .font(.app(.subheadline, tone == .quiet ? .regular : .semibold))
                            .foregroundStyle(tone.color)
                    }
                }
                .font(.app(.subheadline))
                .frame(maxWidth: .infinity, alignment: .leading)
                RowArrow()
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 10)
            .overlay(alignment: .top) { if hasLine { Hairline() } }
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .background {
            GeometryReader { proxy in
                Color.clear.preference(key: OfferRowEnds.self, value: [doc.id: proxy.frame(in: .named(offerListSpace)).maxY])
            }
        }
    }

    /// Das kleine Bild einer Zeile, überall gleich groß: das Foto, sonst das Zeichen der Leistung.
    private func rowPicture(_ doc: BillingDocument) -> some View {
        WorkFigure(picture: store.workPicture(for: doc.id).inRow(title: doc.workTitle), size: CGSize(width: 56, height: 56), radius: 12)
    }

    private func titleAndAmount(_ title: String, _ amount: String, _ color: Color) -> some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(title).foregroundStyle(Palette.ink).lineLimit(isLarge ? nil : 2)
        } trailing: {
            Text(amount).monospacedDigit().foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.6).layoutPriority(1)
        }
        .font(.app(.body, .semibold))
    }

    // MARK: Worte und Wege

    private func name(_ doc: BillingDocument) -> String { doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name }

    private func work(_ doc: BillingDocument) -> String { doc.workTitle.isEmpty ? doc.number : doc.workTitle }

    private func expired(_ end: Date) -> String { T("offers.expiredOn", ScalePen.shortDate(end)) }

    /// Abgesagt oder abgerechnet.
    private func doneText(_ doc: BillingDocument) -> String {
        let status = store.status(of: doc)
        return status == .declined ? status.title : T("offer.state.billed")
    }

    static func route(_ job: OfferBoard.Job) -> DocRoute { DocRoute(id: job.id, isJob: job.hasPartials || job.hasDraft) }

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

/// Untere Kante jeder Zeile, ab dem Anfang der Liste.
private struct OfferRowEnds: PreferenceKey {
    static let defaultValue: [UUID: CGFloat] = [:]
    static func reduce(value: inout [UUID: CGFloat], nextValue: () -> [UUID: CGFloat]) {
        value.merge(nextValue()) { $1 }
    }
}

private extension View {
    /// Ganze Breite, linksbündig, jede Zeile ausgeschrieben, ein Ziel zum Tippen.
    func leadText() -> some View {
        multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
    }
}

/// Oben auf „Angebote“, randlos bis unter die Uhr: das Foto der Baustelle mit einem dunklen Verlauf für Titel und Uhr. Ohne Foto in
/// derselben Fläche die gemessene Wand im Maß, sonst ruhig das Zeichen der Leistung. Alles steht auch in den Dokumenten, darum liest
/// VoiceOver es nicht vor.
struct OfferHero: View {
    let picture: WorkPicture
    let height: CGFloat
    /// Platz für Uhr und Titel.
    let top: CGFloat
    /// Es gibt noch kein Angebot: Die Wand ist nur ein gestrichelter Umriss ohne Zahl.
    var isOutline = false
    /// Das Foto, das gerade wirklich zu sehen ist: Danach richten sich Titel und Uhr.
    @Binding var shownPhoto: String?
    /// Die Datei dieses Fotos fehlt.
    @State private var missingPhoto: String?

    var body: some View {
        content
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(Palette.soft)
            .clipped()
            .contentShape(Rectangle())
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        switch picture {
        case .photo(let name):
            if missingPhoto == name { sign(WorkDrawing.tool.symbol) } else { photo(name) }
        case .sketch(let measurement):
            WallSketch(measurement, caption: isOutline ? nil : measurement.caption, isOutline: isOutline).padding(.top, top)
        case .drawing(let drawing): sign(drawing.symbol)
        case .none: sign("doc.text")
        }
    }

    private func photo(_ name: String) -> some View {
        WorkPhoto(name: name, height: height, maxSide: 1600) { isLoaded in
            shownPhoto = isLoaded ? name : nil
            missingPhoto = isLoaded ? nil : name
        }
        .allowsHitTesting(false)
        .overlay(alignment: .top) { shade.opacity(shownPhoto == name ? 1 : 0) }
    }

    /// Dunkel genug für weiße Schrift, auch vor einer hellen Wand oder einem Fenster; darunter läuft er weich aus, der größte Teil des
    /// Fotos behält seine Farben.
    private var shade: some View {
        LinearGradient(stops: [Gradient.Stop(color: .black.opacity(0.7), location: 0),
                               Gradient.Stop(color: .black.opacity(0.62), location: 0.48),
                               Gradient.Stop(color: .black.opacity(0.26), location: 0.76),
                               Gradient.Stop(color: .black.opacity(0), location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .frame(height: min(height, top + 76))
            .allowsHitTesting(false)
    }

    private func sign(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 52, weight: .light))
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.top, top)
    }
}

/// Das Bild des großen Auftrags bei sehr großer Schrift, unter dem Knopf: das eigene Foto in voller Höhe. Ohne Foto nur ein flacher
/// Streifen mit der gemessenen Wand und ihrer Fläche oder dem Zeichen der Leistung. Alles steht auch in den Dokumenten, darum liest
/// VoiceOver es nicht vor.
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
            VStack(alignment: .leading, spacing: 0) {
                Text(measurement.caption)
                    .font(.app(.footnote))
                    .foregroundStyle(Palette.muted)
                    .lineLimit(2)
                    .minimumScaleFactor(0.5)
                if let area = measurement.areaText {
                    Text(area)
                        .font(.app(.title3, .semibold))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .padding(.vertical, 8)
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
