import SwiftUI
import PhotoCore

/// „Auftrag im Verlauf“ (Schlussfassung v2, s7): Kunde und Arbeit, Auftragssumme und „noch offen“,
/// Mengenleiste bezahlt (Limette) / im Ziel (Schwarz) / überfällig (Rot), darunter die Zeitleiste
/// Angebot → Antwort → Abschläge → Rechnung → Erinnerung. Unten ein Hauptknopf, wenn etwas zu tun ist.
struct JobTimelineView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let offerID: UUID
    @State private var remindID: UUID?
    /// Beträge und Datumsspalte wachsen mit der eingestellten Textgröße.
    @ScaledMetric(relativeTo: .title) private var amountSize: CGFloat = 30
    @ScaledMetric(relativeTo: .subheadline) private var dateWidth: CGFloat = 64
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
                    .font(.app(.headline))
                    .foregroundStyle(Palette.ink)
                    .padding(.top, 32)
                    .padding(.bottom, 12)
                ForEach(Array(line.events.enumerated()), id: \.element.id) { index, event in
                    eventRow(event, isLast: index == line.events.count - 1)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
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

    private func amounts(_ line: JobTimeline) -> some View {
        let inTarget = line.openCents - line.overdueCents
        return VStack(alignment: .leading, spacing: 12) {
            // Bei sehr großer Schrift stehen die beiden Beträge untereinander.
            let pair = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12)) : AnyLayout(HStackLayout(alignment: .top, spacing: 40))
            pair {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("job.order")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                    Text(line.offerCents.euro)
                        .font(.appFixed(amountSize, .light))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("job.open")).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                    Text(line.openCents.euro)
                        .font(.appFixed(amountSize, .light))
                        .monospacedDigit()
                        .foregroundStyle(line.overdueCents > 0 ? Palette.alert : Palette.ink)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            if line.paidCents + line.openCents > 0 {
                RulerBar(segments: [
                    RulerBar.Segment(id: "paid", cents: line.paidCents, color: Palette.ruler),
                    RulerBar.Segment(id: "target", cents: inTarget, color: Palette.inTarget),
                    RulerBar.Segment(id: "overdue", cents: line.overdueCents, color: Palette.alert)
                ], stepCents: RulerBar.step(for: line.paidCents + line.openCents))
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) { legends(line, inTarget) }.fixedSize()
                    VStack(alignment: .leading, spacing: 4) { legends(line, inTarget) }
                }
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func legends(_ line: JobTimeline, _ inTarget: Int) -> some View {
        if line.paidCents > 0 { legend(Palette.ruler, T("job.paidSum", line.paidCents.euro)) }
        if inTarget > 0 { legend(Palette.inTarget, T("start.inTarget", inTarget.euro)) }
        if line.overdueCents > 0 { legend(Palette.alert, T("start.overdueSum", line.overdueCents.euro)) }
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).monospacedDigit().minimumScaleFactor(0.8)
        }
    }

    // MARK: Zeitleiste

    private func eventRow(_ event: JobTimeline.Event, isLast: Bool) -> some View {
        let locale = LanguageSettings.shared.locale
        let date = event.date.map { $0.formatted(.dateTime.day().month(.abbreviated).locale(locale)) } ?? ""
        let isLarge = typeSize.isAccessibilitySize
        return HStack(alignment: .top, spacing: 12) {
            if !isLarge {
                Text(date)
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .frame(width: dateWidth, alignment: .trailing)
                    .padding(.top, 1)
            }
            VStack(spacing: 0) {
                dot(event.marker).padding(.top, 4)
                if !isLast {
                    Rectangle().fill(Palette.line).frame(width: 2).frame(maxHeight: .infinity)
                }
            }
            .frame(width: 14)
            VStack(alignment: .leading, spacing: 3) {
                if isLarge, !date.isEmpty { Text(date).font(.app(.subheadline)).foregroundStyle(Palette.muted) }
                Text(title(event))
                    .font(.app(.body, .medium))
                    .foregroundStyle(Palette.ink)
                if event.cents > 0 {
                    Text(event.afterPrepaid ? T("job.afterPrepaid", event.cents.euro) : event.cents.euro)
                        .font(.app(.subheadline))
                        .monospacedDigit()
                        .foregroundStyle(Palette.muted)
                }
                if let state = stateText(event.state) {
                    Text(state.text).font(.app(.subheadline)).foregroundStyle(state.color)
                }
            }
            .padding(.bottom, 24)
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if let id = event.documentID, let doc = store.document(id) { navigator.open(doc) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(event.documentID == nil ? [] : .isButton)
    }

    @ViewBuilder
    private func dot(_ marker: JobTimeline.Marker) -> some View {
        switch marker {
        case .done: Circle().fill(Palette.ink).frame(width: 12, height: 12)
        case .accepted: Circle().fill(AppRecipe.lime).frame(width: 12, height: 12)
        case .alert: Circle().fill(Palette.alert).frame(width: 12, height: 12)
        case .pending: Circle().stroke(Palette.faint, lineWidth: 2).frame(width: 11, height: 11)
        }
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
            Section(T("job.list")) {
                ForEach(offers) { offer in
                    NavigationLink {
                        JobTimelineView(offerID: offer.id)
                    } label: {
                        let line = store.timeline(forOffer: offer.id)
                        SideBySide {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(offer.number).font(.app(.body, .medium))
                                Text(offer.items.first(where: { !$0.isSuggestion })?.title ?? "")
                                    .font(.app(.footnote))
                                    .foregroundStyle(Palette.muted)
                                    .lineLimit(2)
                            }
                        } trailing: {
                            if let line, line.openCents > 0 {
                                Text(line.openCents.euro)
                                    .font(.app(.subheadline, .semibold))
                                    .monospacedDigit()
                                    .foregroundStyle(line.overdueCents > 0 ? Palette.alert : Palette.ink)
                            } else {
                                Text(offer.totals.grossCents.euro)
                                    .font(.app(.subheadline))
                                    .monospacedDigit()
                                    .foregroundStyle(Palette.muted)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
    }
}
