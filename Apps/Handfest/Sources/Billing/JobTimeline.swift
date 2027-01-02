import Foundation

/// Ein Auftrag im Verlauf (Schlussfassung v2, s7): Angebot → Antwort → Abschläge → (Schluss-)Rechnung → Erinnerung.
/// Reine Rechenlogik ohne Oberfläche, damit sie getestet werden kann.
struct JobTimeline: Equatable, Sendable {
    enum Marker: Equatable, Sendable { case done, accepted, alert, pending }

    enum Kind: Equatable, Sendable {
        case offerWritten(number: String), offerSent(number: String), accepted, declined
        case partial(number: String), invoice(number: String), finalInvoice(number: String)
        case reminderPending
    }

    enum State: Equatable, Sendable {
        case none, draft, cancelled, paid(Date), overdue(days: Int), due(Date), partlyPaid(Int)
    }

    struct Event: Equatable, Identifiable, Sendable {
        var id: String
        var date: Date?
        var kind: Kind
        var marker: Marker
        /// Betrag in Cent (0 = keiner).
        var cents = 0
        /// Für die Schlussrechnung: bereits durch Abschläge gedeckt.
        var afterPrepaid = false
        var state: State = .none
        var documentID: UUID?
    }

    var offerCents: Int
    var paidCents: Int
    var openCents: Int
    var overdueCents: Int
    /// Vom Angebot noch nicht berechnet: Angebotssumme minus alle gesendeten, nicht stornierten Rechnungen. Entwürfe zählen
    /// als nicht berechnet; mit der gesendeten (Schluss-)Rechnung ist der Auftrag ganz berechnet.
    var unbilledCents: Int
    /// Wirklich in Rechnung gestellt: alle gesendeten, nicht stornierten Rechnungen.
    var billedCents: Int
    var events: [Event]
    /// Die überfällige Rechnung, an die erinnert werden kann.
    var overdueInvoiceID: UUID?

    /// Die eine große Zahl des Auftrags: zuerst, was der Kunde noch zahlen muss, dann, was noch zu berechnen ist.
    enum Headline: Equatable, Sendable {
        /// Noch keine Rechnung unterwegs und nichts zugesagt: der Betrag des Angebots.
        case order(Int)
        case open(Int, of: Int)
        case unbilled(Int, paid: Int, of: Int)
        case allPaid(Int)
    }

    var headline: Headline {
        if openCents > 0 { return .open(openCents, of: paidCents + openCents) }
        if unbilledCents > 0 {
            return paidCents > 0 || isAccepted ? .unbilled(unbilledCents, paid: paidCents, of: offerCents) : .order(offerCents)
        }
        return paidCents > 0 ? .allPaid(paidCents) : .order(offerCents)
    }

    private var isAccepted: Bool { events.contains { $0.kind == .accepted } }

    static func build(offer: BillingDocument, invoices: [BillingDocument], today: Date = .now) -> JobTimeline {
        let cal = Calendar.inApp
        var events: [Event] = []
        if let sent = offer.sentAt {
            events.append(Event(id: "offer", date: sent, kind: .offerSent(number: offer.number), marker: .done, cents: offer.totals.grossCents))
        } else {
            events.append(Event(id: "offer", date: offer.issueDate, kind: .offerWritten(number: offer.number), marker: .pending,
                                cents: offer.totals.grossCents))
        }
        let sorted = invoices.sorted { $0.issueDate < $1.issueDate }
        switch offer.decision {
        case .accepted:
            // Das Datum der Zusage speichert die App nicht; ohne Datum steht sie vor der ersten Rechnung.
            events.append(Event(id: "decision", date: nil, kind: .accepted, marker: .accepted))
        case .declined:
            events.append(Event(id: "decision", date: nil, kind: .declined, marker: .alert))
        case nil:
            break
        }
        var paid = 0, open = 0, overdue = 0, billed = 0
        var isFullyBilled = false
        var overdueID: UUID?
        for doc in sorted {
            let status = DocumentStatus.of(doc, today: today)
            let totals = doc.totals
            let ownPaid = doc.payments.reduce(0) { $0 + $1.amountCents }
            paid += ownPaid
            if status != .cancelled, doc.sentAt != nil {
                billed += doc.claimCents
                if doc.kind != .partialInvoice { isFullyBilled = true }
            }
            let state: State
            var marker = Marker.done
            switch status {
            case .draft:
                state = .draft
                marker = .pending
            case .paid:
                state = .paid(doc.payments.map(\.date).max() ?? doc.sentAt ?? doc.issueDate)
            case .overdue:
                let due = doc.dueDate ?? doc.issueDate
                let days = max(1, cal.dateComponents([.day], from: cal.startOfDay(for: due), to: cal.startOfDay(for: today)).day ?? 1)
                state = .overdue(days: days)
                marker = .alert
                open += totals.dueCents
                overdue += totals.dueCents
                if overdueID == nil { overdueID = doc.id }
            case .partlyPaid:
                state = .partlyPaid(ownPaid)
                open += totals.dueCents
            case .cancelled:
                // Storno: weder offen noch bezahlt.
                state = .cancelled
                marker = .done
            default:
                state = doc.dueDate.map { .due($0) } ?? .none
                open += totals.dueCents
            }
            let kind: Kind = switch doc.kind {
            case .partialInvoice: .partial(number: doc.number)
            case .finalInvoice: .finalInvoice(number: doc.number)
            default: .invoice(number: doc.number)
            }
            let showsDue = doc.prepaidCents > 0
            events.append(Event(id: doc.id.uuidString, date: doc.sentAt ?? doc.issueDate, kind: kind, marker: marker,
                                cents: showsDue ? totals.grossCents - doc.prepaidCents : totals.grossCents,
                                afterPrepaid: showsDue, state: state, documentID: doc.id))
        }
        if overdueID != nil {
            events.append(Event(id: "reminder", date: nil, kind: .reminderPending, marker: .pending))
        }
        // Mit einer gesendeten Rechnung oder Schlussrechnung ist alles berechnet, auch wenn sie vom Angebot abweicht.
        let isClosed = isFullyBilled || offer.decision == .declined
        // Geld auf einem noch nicht gesendeten Entwurf ist schon da und muss nicht mehr verlangt werden.
        let covered = max(billed, paid)
        return JobTimeline(offerCents: offer.totals.grossCents, paidCents: paid, openCents: open, overdueCents: overdue,
                           unbilledCents: isClosed ? 0 : max(0, offer.totals.grossCents - covered), billedCents: billed, events: events, overdueInvoiceID: overdueID)
    }
}

/// Anteile eines Auftrags für den Maßstab beim Kunden (0 bis 1): bezahlt und in Rechnung gestellt.
struct JobShare: Equatable {
    let paid: Double
    let open: Double
    let isOverdue: Bool

    /// Anteile, die schon gerechnet sind; auf 0 bis 1 begrenzt, zusammen höchstens das Ganze.
    init(paid: Double, open: Double, isOverdue: Bool) {
        self.paid = min(1, max(0, paid))
        self.open = min(1 - self.paid, max(0, open))
        self.isOverdue = isOverdue
    }

    /// `nil`, solange nichts bezahlt und nichts in Rechnung gestellt ist.
    init?(_ line: JobTimeline) {
        let paidCents = max(0, line.paidCents), openCents = max(0, line.openCents)
        guard paidCents + openCents > 0 else { return nil }
        let whole = Double(max(line.offerCents, paidCents + openCents))
        paid = Double(paidCents) / whole
        open = Double(openCents) / whole
        isOverdue = line.overdueCents > 0
    }
}

extension BillingStore {
    /// Alle Rechnungen (Abschläge, Rechnung, Schlussrechnung), die aus diesem Angebot entstanden sind.
    func invoices(fromOffer offerID: UUID) -> [BillingDocument] {
        documents.filter { $0.convertedFrom == offerID && $0.kind.isInvoice }
    }

    func timeline(forOffer offerID: UUID, today: Date? = nil) -> JobTimeline? {
        guard let offer = document(offerID), offer.kind == .offer else { return nil }
        return JobTimeline.build(offer: offer, invoices: invoices(fromOffer: offerID), today: today ?? self.today)
    }
}

/// Was bei einem Auftrag oder Kunden als Nächstes zu tun ist: der eine Hauptknopf seiner Seite.
enum NextStep: Equatable {
    /// Rechnung überfällig: erinnern.
    case remind(UUID)
    /// Angebot (Kennung) abrechnen; `isFinal`, wenn es schon Abschläge gab.
    case write(offer: UUID, isFinal: Bool)
    /// Die Rechnung zum Angebot ist angefangen, aber nicht gesendet.
    case openDraft(offer: UUID)

    var title: String {
        switch self {
        case .remind: T("job.sendReminder")
        case .write(_, let isFinal): T(isFinal ? "job.writeFinal" : "offer.convert")
        case .openDraft: T("offer.openInvoice")
        }
    }
}

extension BillingStore {
    func nextStep(forOffer offerID: UUID) -> NextStep? {
        guard let offer = document(offerID), let line = timeline(forOffer: offerID) else { return nil }
        if let overdue = line.overdueInvoiceID { return .remind(overdue) }
        guard offer.decision != .declined else { return nil }
        if let last = finalInvoice(for: offerID) { return last.sentAt == nil ? .openDraft(offer: offerID) : nil }
        return .write(offer: offerID, isFinal: !partialInvoices(for: offerID).isEmpty)
    }

    /// Beim Kunden zählt zuerst eine überfällige Rechnung, dann ein zugesagter Auftrag, der noch abzurechnen ist. `nil`: nichts offen.
    func nextStep(for customer: Customer) -> NextStep? {
        let docs = documents(for: customer)
        let overdue = docs.filter { $0.kind.isInvoice && status(of: $0) == .overdue }
        if let oldest = overdue.min(by: { ($0.dueDate ?? .distantPast) < ($1.dueDate ?? .distantPast) }) { return .remind(oldest.id) }
        for offer in docs where offer.kind == .offer && (offer.decision == .accepted || !partialInvoices(for: offer.id).isEmpty) {
            if let step = nextStep(forOffer: offer.id) { return step }
        }
        return nil
    }
}
