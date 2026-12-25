import Foundation

/// Die Abschnitte der Kundenliste. Jeder Kunde steht in genau einem: Wer noch zahlen muss, zuerst; dann, wo noch eine Rechnung
/// fehlt; dann alle übrigen. Nur Darstellung, die Beträge kommen aus `CustomerSums` und `JobTimeline`.
@MainActor
struct CustomerGroups {
    struct Owing: Identifiable {
        let customer: Customer
        let sums: CustomerSums
        var id: UUID { customer.id }
    }

    struct Unbilled: Identifiable {
        let customer: Customer
        let work: UnbilledWork
        var id: UUID { customer.id }
    }

    let owing: [Owing]
    let unbilled: [Unbilled]
    let settled: [Customer]

    init(_ customers: [Customer], store: BillingStore) {
        var owing: [Owing] = [], unbilled: [Unbilled] = [], settled: [Customer] = []
        for customer in customers {
            let sums = CustomerSums(store.documents(for: customer), store: store)
            if sums.open > 0 {
                owing.append(Owing(customer: customer, sums: sums))
            } else if let work = store.unbilledWork(for: customer) {
                unbilled.append(Unbilled(customer: customer, work: work))
            } else {
                settled.append(customer)
            }
        }
        self.owing = owing.sorted { ($0.sums.overdue, $0.sums.open) > ($1.sums.overdue, $1.sums.open) }
        self.unbilled = unbilled.sorted { $0.work.cents > $1.work.cents }
        self.settled = settled
    }

    /// Je Kunde, der noch zahlen muss, ein Eintrag am Maßband: seine ganze offene Summe am Tag der frühesten Fälligkeit.
    func tape(today: Date) -> [TapeModel.Entry] {
        owing.map { entry in
            let due = entry.sums.nextDue.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: today) }
            return TapeModel.Entry(id: entry.id, due: due, cents: entry.sums.open)
        }
    }
}

/// Zugesagte oder schon in einem Entwurf stehende Arbeit, für die noch keine Rechnung unterwegs ist.
struct UnbilledWork: Equatable, Sendable {
    let cents: Int
    /// Die Arbeit mit dem höchsten Betrag.
    let title: String
}

extension BillingStore {
    /// Je Auftrag der Betrag, den auch seine eigene Seite „noch abzurechnen“ nennt, dazu Entwürfe ohne zugesagtes Angebot.
    /// `nil`, wenn nichts abzurechnen ist.
    func unbilledWork(for customer: Customer) -> UnbilledWork? {
        let docs = documents(for: customer)
        var found: [UnbilledWork] = []
        var counted: Set<UUID> = []
        for offer in docs where offer.kind == .offer {
            guard let line = timeline(forOffer: offer.id), case .unbilled(let cents, _, _) = line.headline else { continue }
            counted.insert(offer.id)
            found.append(UnbilledWork(cents: cents, title: offer.workTitle))
        }
        for draft in docs where draft.kind.isInvoice && status(of: draft) == .draft {
            // Der Entwurf zu einem zugesagten Angebot steckt schon in dessen Betrag.
            if let offerID = draft.convertedFrom, counted.contains(offerID) { continue }
            let cents = draft.totals.dueCents
            if cents > 0 { found.append(UnbilledWork(cents: cents, title: draft.workTitle)) }
        }
        guard let largest = found.max(by: { $0.cents < $1.cents }) else { return nil }
        return UnbilledWork(cents: found.reduce(0) { $0 + $1.cents }, title: largest.title)
    }
}

extension [BillingDocument] {
    /// Die jüngste Arbeit mit einem Namen; Abgesagtes und Storniertes zählt nicht. Leer, wenn es keine gibt.
    var lastWork: String {
        let done = filter { $0.decision != .declined && $0.cancelsNumber == nil && $0.cancelledByNumber == nil && !$0.namedWork.isEmpty }
        return done.max { $0.issueDate < $1.issueDate }?.namedWork ?? ""
    }
}
