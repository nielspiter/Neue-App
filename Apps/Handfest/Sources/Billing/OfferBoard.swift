import Foundation

/// Neue Gestaltung der Angebote (`LookVariant.bold`): alle Angebote nach dem, was als Nächstes dran ist, in einem Durchgang gerechnet.
/// Oben steht eine Zahl: die Summe der zugesagten, noch nicht berechneten Beträge; ist nichts zugesagt, die Summe der wartenden Angebote.
struct OfferBoard: Equatable, Sendable {
    /// Ein zugesagtes Angebot, zu dem die (Schluss-)Rechnung noch nicht gesendet ist.
    struct Job: Equatable, Identifiable, Sendable {
        let offer: BillingDocument
        let line: JobTimeline
        /// Es gibt Abschläge, auch noch nicht gesendete.
        let hasPartials: Bool
        /// Mindestens ein Abschlag ist gesendet: Zu berechnen ist nur noch der Rest.
        let isPartlyBilled: Bool
        /// Die Rechnung ist angefangen, aber nicht gesendet.
        let hasDraft: Bool

        var id: UUID { offer.id }
        /// Zugesagt und noch nicht berechnet; derselbe Betrag wie auf der Seite des Auftrags.
        var cents: Int { line.unbilledCents }
        var billedCents: Int { line.offerCents - line.unbilledCents }
    }

    /// Was groß oben steht, mit dem einen Hauptknopf der Seite.
    enum Lead: Equatable, Sendable {
        case bill(Job)
        case answer(BillingDocument)
        case none
    }

    private(set) var accepted: [Job] = []
    /// Was zuerst abläuft (oder schon abgelaufen ist), steht vorn.
    private(set) var waiting: [BillingDocument] = []
    private(set) var drafts: [BillingDocument] = []
    private(set) var done: [BillingDocument] = []

    init(documents: [BillingDocument], today: Date) {
        let invoices = Dictionary(grouping: documents.filter { $0.kind.isInvoice && $0.convertedFrom != nil }) { $0.convertedFrom }
        let offers = documents.filter { $0.kind == .offer }.sorted { ($0.issueDate, $0.number) > ($1.issueDate, $1.number) }
        for offer in offers {
            let own = invoices[offer.id] ?? []
            let valid = own.filter { $0.cancelledByNumber == nil }
            let final = valid.first { $0.kind != .partialInvoice }
            switch OfferListView.group(status: DocumentStatus.of(offer, today: today), isBilled: final?.sentAt != nil) {
            case .waiting: waiting.append(offer)
            case .drafts: drafts.append(offer)
            case .done: done.append(offer)
            case .accepted:
                let partials = valid.filter { $0.kind == .partialInvoice }
                accepted.append(Job(offer: offer, line: JobTimeline.build(offer: offer, invoices: own, today: today), hasPartials: !partials.isEmpty,
                                    isPartlyBilled: partials.contains(where: \.countsAsDeduction), hasDraft: final != nil))
            }
        }
        // Der größte offene Betrag zuerst, bei gleichem der ältere Auftrag.
        accepted.sort { ($0.cents, $1.offer.issueDate) > ($1.cents, $0.offer.issueDate) }
        waiting.sort { ($0.dueDate ?? .distantFuture, $0.number) < ($1.dueDate ?? .distantFuture, $1.number) }
    }

    /// Zugesagt und noch nicht berechnet.
    var toBillCents: Int { accepted.reduce(0) { $0 + $1.cents } }
    var waitingCents: Int { waiting.reduce(0) { $0 + $1.totals.grossCents } }
    var count: Int { accepted.count + waiting.count + drafts.count + done.count }

    var lead: Lead {
        if let first = accepted.first, first.cents > 0 { return .bill(first) }
        if let first = waiting.first { return .answer(first) }
        return .none
    }

    /// Zugesagte unter dem großen; ohne großen Auftrag alle (dann ist dort nichts mehr zu berechnen).
    var otherAccepted: [Job] {
        if case .bill = lead { return Array(accepted.dropFirst()) }
        return accepted
    }

    var otherWaiting: [BillingDocument] {
        if case .answer = lead { return Array(waiting.dropFirst()) }
        return waiting
    }
}

extension BillingStore {
    var offerBoard: OfferBoard { OfferBoard(documents: documents, today: today) }
}

/// Die Gültigkeit eines Angebots als Strecke: vom Tag des Sendens bis zum letzten gültigen Tag.
struct OfferTerm: Equatable, Sendable {
    let days: Int
    /// Tage, die noch bleiben, nie mehr als die ganze Strecke.
    let left: Int

    init?(start: Date, end: Date, today: Date) {
        let days = start.days(to: end)
        guard days > 0 else { return nil }
        self.days = days
        left = min(days, max(0, today.days(to: end)))
    }

    var elapsedShare: Double { Double(days - left) / Double(days) }
}
