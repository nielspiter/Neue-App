import SwiftUI
import PhotoCore

/// „Auftrag im Verlauf“: Kunde und Arbeit, groß was noch offen ist, darunter das Maßband – dunkel, was bezahlt ist, Limette
/// im Ziel, Rot überfällig. Der Verlauf (Angebot → Antwort → Abschläge → Rechnung → Erinnerung) hängt an einem
/// senkrechten Band. Unten ein Hauptknopf, wenn etwas zu tun ist.
struct JobTimelineView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let offerID: UUID
    @State private var remindID: UUID?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let offer = store.document(offerID), let line = store.timeline(forOffer: offerID) {
            content(offer, line)
        } else {
            ContentUnavailableView(T("send.missing"), systemImage: "doc.questionmark")
        }
    }

    private func content(_ offer: BillingDocument, _ line: JobTimeline) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(offer)
                amounts(line).padding(.top, 24)
                Text(T("job.history"))
                    .font(.app(.title3, .semibold))
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 30)
                    .padding(.bottom, 12)
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(line.events) { event in eventRow(event) }
                }
                .background(alignment: .leading) { TapeColumn() }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Palette.canvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let action = mainAction(offer, line) {
                ActionBar { action }
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: Binding(get: { remindID.map { Target(id: $0) } }, set: { remindID = $0?.id })) { target in
            NavigationStack {
                SendView(documentID: target.id)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button(T("common.close")) { remindID = nil }
                        }
                    }
            }
        }
    }

    private struct Target: Identifiable { let id: UUID }

    private func header(_ offer: BillingDocument) -> some View {
        let subject = offer.note.split(separator: "\n").first.map(String.init)?.trimmingCharacters(in: .whitespaces)
            ?? offer.items.first(where: { !$0.isSuggestion })?.title ?? offer.number
        let detail = [subject, offer.customer.street].filter { !$0.isEmpty }.joined(separator: " · ")
        return VStack(alignment: .leading, spacing: 4) {
            Text(offer.customer.name.isEmpty ? T("doc.noCustomer") : offer.customer.name)
                .font(.app(.largeTitle, .bold))
                .foregroundStyle(Palette.ink)
            Text(detail)
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Eine Hauptzahl: was noch offen ist. Ist alles bezahlt, steht das da, mit dem Betrag des Auftrags.
    private func amounts(_ line: JobTimeline) -> some View {
        let total = line.paidCents + line.openCents
        let inTarget = line.openCents - line.overdueCents
        return VStack(alignment: .leading, spacing: 0) {
            if total == 0 {
                BigAmount(text: line.offerCents.euro, size: 46)
                Text(T("job.order")).font(.app(.body)).foregroundStyle(Palette.muted)
            } else if line.openCents == 0 {
                BigAmount(text: line.paidCents.euro, size: 46)
                Text(T("job.allPaid")).font(.app(.body)).foregroundStyle(Palette.ok)
            } else {
                BigAmount(text: line.openCents.euro, size: 46)
                Text(T("job.openOf", total.euro.unbroken)).font(.app(.body)).foregroundStyle(Palette.muted)
            }
            if total > 0 {
                VStack(alignment: .leading, spacing: 8) {
                    MoneyTape(segments: [
                        MoneyTape.Segment(id: "paid", cents: line.paidCents, color: Palette.tapePaid, ink: .white),
                        MoneyTape.Segment(id: "overdue", cents: line.overdueCents, color: Palette.tapeOverdue, ink: .white),
                        MoneyTape.Segment(id: "target", cents: inTarget, color: Palette.tape, ink: Palette.tapeInk)
                    ])
                    .padding(.leading, -20)
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 18) { legends(line, inTarget) }.fixedSize()
                        VStack(alignment: .leading, spacing: 4) { legends(line, inTarget) }
                    }
                    .font(.app(.subheadline))
                }
                .padding(.top, 16)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Nur was die große Zahl nicht schon sagt.
    @ViewBuilder
    private func legends(_ line: JobTimeline, _ inTarget: Int) -> some View {
        if line.paidCents > 0, line.openCents > 0 {
            Text(T("job.paidSum", line.paidCents.euro.unbroken)).foregroundStyle(Palette.muted)
        }
        if line.overdueCents > 0 {
            Text(T("start.overdueSum", line.overdueCents.euro.unbroken)).foregroundStyle(Palette.alert)
        }
        if inTarget > 0, line.overdueCents > 0 {
            Text(T("start.inTarget", inTarget.euro.unbroken)).foregroundStyle(Palette.muted)
        }
    }

    // MARK: Zeitleiste

    private func eventRow(_ event: JobTimeline.Event) -> some View {
        let date = event.date.map { $0.formatted(.dateTime.day().month(.abbreviated).locale(LanguageSettings.shared.locale)).unbroken } ?? ""
        let isPending = event.marker == .pending
        return HStack(alignment: .top, spacing: 16) {
            notch(event.marker)
            SideBySide(alignment: .top) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title(event))
                        .font(.app(.body, isPending ? .regular : .medium))
                        .foregroundStyle(isPending ? Palette.muted : Palette.ink)
                    if event.cents > 0 {
                        Text(event.afterPrepaid ? T("job.afterPrepaid", event.cents.euro.unbroken) : event.cents.euro)
                            .font(.app(.subheadline))
                            .monospacedDigit()
                            .foregroundStyle(Palette.muted)
                    }
                    if let state = stateText(event.state) {
                        Text(state.text).font(.app(.subheadline)).foregroundStyle(state.color)
                    }
                }
                .multilineTextAlignment(.leading)
            } trailing: {
                if !date.isEmpty {
                    Text(date).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted).lineLimit(1).padding(.top, 1)
                }
            }
        }
        .padding(.vertical, 13)
        .contentShape(Rectangle())
        .onTapGesture {
            if let id = event.documentID, let doc = store.document(id) { navigator.open(doc) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(event.documentID == nil ? [] : .isButton)
    }

    /// Ein kräftiger Strich auf dem Band je Schritt; was noch aussteht, ist nur angedeutet.
    private func notch(_ marker: JobTimeline.Marker) -> some View {
        Rectangle()
            .fill(marker == .alert ? Palette.tapeOverdue : Palette.tapeInk.opacity(marker == .pending ? 0.35 : 1))
            .frame(width: marker == .pending ? 18 : TapeColumn.width, height: 4)
            .frame(width: TapeColumn.width, alignment: .leading)
            .padding(.top, 8)
            .accessibilityHidden(true)
    }

    private func title(_ event: JobTimeline.Event) -> String {
        switch event.kind {
        case .offerWritten(let number): T("job.offerWritten", number)
        case .offerSent(let number): T("job.offerSent", number)
        case .accepted: T("job.accepted")
        case .declined: T("job.declined")
        case .partial(let number): T("job.partial", number)
        case .invoice(let number): T("job.invoice", number)
        case .finalInvoice(let number): T("job.final", number)
        case .reminderPending: T("job.reminder")
        }
    }

    private func stateText(_ state: JobTimeline.State) -> (text: String, color: Color)? {
        let locale = LanguageSettings.shared.locale
        let short = Date.FormatStyle.dateTime.day().month(.abbreviated).locale(locale)
        switch state {
        case .none: return nil
        case .draft: return (T("row.draft"), Palette.muted)
        case .cancelled: return (T("status.cancelled"), Palette.muted)
        case .paid(let date): return (T("job.paidOn", date.formatted(short)), Palette.limeInk)
        case .overdue(let days): return (days == 1 ? T("start.overdueOne") : T("start.overdueDays", days), Palette.alert)
        case .due(let date): return (T("row.dueOn", date.formatted(short)), Palette.muted)
        case .partlyPaid(let cents): return (T("row.partlyPaid", cents.euro), Palette.muted)
        }
    }

    /// Was jetzt zu tun ist: erinnern (überfällig) oder aus dem angenommenen Angebot die Rechnung machen.
    private func mainAction(_ offer: BillingDocument, _ line: JobTimeline) -> AnyView? {
        if let overdue = line.overdueInvoiceID {
            return AnyView(Button(T("job.sendReminder")) { remindID = overdue }.buttonStyle(InkPillStyle()))
        }
        if offer.decision != .declined, store.finalInvoice(for: offer.id) == nil {
            return AnyView(Button(T("offer.convert")) {
                if let invoice = store.convertToInvoice(offer.id) { navigator.open(invoice) }
            }
            .buttonStyle(InkPillStyle()))
        }
        return nil
    }
}

/// Aufträge eines Kunden (Angebote mit ihren Rechnungen) als Liste ohne Karten; Tippen öffnet den Verlauf.
struct CustomerJobsSection: View {
    @Environment(BillingStore.self) private var store
    let customer: Customer

    var body: some View {
        let offers = store.documents(for: customer).filter { $0.kind == .offer }.sorted { $0.issueDate > $1.issueDate }
        if !offers.isEmpty {
            GroupTitle(title: T("job.list"))
            ForEach(offers) { offer in
                NavigationLink {
                    JobTimelineView(offerID: offer.id)
                } label: {
                    row(offer, isLast: offer.id == offers.last?.id)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func row(_ offer: BillingDocument, isLast: Bool) -> some View {
        let line = store.timeline(forOffer: offer.id)
        let open = line?.openCents ?? 0
        let isOverdue = (line?.overdueCents ?? 0) > 0
        let subject = offer.items.first(where: { !$0.isSuggestion })?.title ?? ""
        return LedgerRow(title: subject.isEmpty ? offer.number : subject, subtitle: subject.isEmpty ? "" : offer.number,
                         amount: open > 0 ? open.euro : offer.totals.grossCents.euro,
                         amountColor: isOverdue ? Palette.alert : (open > 0 ? Palette.ink : Palette.muted), showsDivider: !isLast) {
            if open > 0 {
                Text(isOverdue ? T("start.overdue") : T("customers.open"))
                    .font(.app(.subheadline))
                    .foregroundStyle(isOverdue ? Palette.alert : Palette.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
