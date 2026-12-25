import Foundation

/// Die Reihenfolge der Kundenliste. Jeder Kunde steht in genau einer Gruppe: Wer noch zahlen muss, zuerst; dann, wo noch eine Rechnung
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

    /// Eine Zeile der Liste: die Arbeit, um die es gerade geht, und was sie noch kostet.
    struct Row: Identifiable {
        enum State: Equatable {
            /// Rechnung offen; Tage bis zur frühesten Fälligkeit (negativ: überfällig), `nil` ohne Datum.
            case owing(days: Int?)
            case unbilled
            /// Die Rechnung ist geschrieben, aber noch nicht gesendet.
            case draft
            case settled
        }

        let customer: Customer
        let work: String
        /// Das Dokument zu dieser Arbeit; aus ihm kommt die kleine Zeichnung.
        let documentID: UUID?
        let cents: Int
        let state: State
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

    /// Alle Kunden in einer Liste, in der Reihenfolge der Gruppen. Bei den übrigen steht ihr letzter Auftrag.
    func rows(store: BillingStore) -> [Row] {
        let open = owing.map { entry in
            Row(customer: entry.customer, work: entry.sums.work, documentID: entry.sums.documentID, cents: entry.sums.open,
                state: .owing(days: entry.sums.nextDue))
        }
        let toBill = unbilled.map { entry in
            Row(customer: entry.customer, work: entry.work.title, documentID: entry.work.documentID, cents: entry.work.cents,
                state: entry.work.isDraft ? .draft : .unbilled)
        }
        let rest = settled.map { customer -> Row in
            let last = store.documents(for: customer).lastJob
            return Row(customer: customer, work: last?.namedWork ?? "", documentID: last?.id, cents: 0, state: .settled)
        }
        return open + toBill + rest
    }
}

/// Zugesagte oder schon in einem Entwurf stehende Arbeit, für die noch keine Rechnung unterwegs ist.
struct UnbilledWork: Equatable, Sendable {
    let cents: Int
    /// Die Arbeit mit dem höchsten Betrag.
    let title: String
    /// Das Angebot oder der Entwurf dazu.
    let documentID: UUID
    /// `documentID` ist eine geschriebene, noch nicht gesendete Rechnung; sie heißt überall „noch nicht gesendet“.
    var isDraft = false
}

extension BillingStore {
    /// Alles zusammen, benannt nach der Arbeit mit dem höchsten Betrag; `nil`, wenn nichts abzurechnen ist.
    func unbilledWork(for customer: Customer) -> UnbilledWork? {
        let found = unbilledJobs(for: customer)
        guard let largest = found.first else { return nil }
        return UnbilledWork(cents: found.reduce(0) { $0 + $1.cents }, title: largest.title, documentID: largest.documentID,
                            isDraft: largest.isDraft)
    }

    /// Je Auftrag der Betrag, den auch seine eigene Seite „noch abzurechnen“ nennt, dazu Entwürfe ohne zugesagtes Angebot; der
    /// höchste Betrag zuerst.
    func unbilledJobs(for customer: Customer) -> [UnbilledWork] {
        let docs = documents(for: customer)
        var found: [UnbilledWork] = []
        var counted: Set<UUID> = []
        for offer in docs where offer.kind == .offer {
            guard let line = timeline(forOffer: offer.id), case .unbilled(let cents, _, _) = line.headline else { continue }
            counted.insert(offer.id)
            found.append(UnbilledWork(cents: cents, title: offer.workTitle, documentID: offer.id))
        }
        for draft in docs where draft.kind.isInvoice && status(of: draft) == .draft {
            // Der Entwurf zu einem zugesagten Angebot steckt schon in dessen Betrag.
            if let offerID = draft.convertedFrom, counted.contains(offerID) { continue }
            let cents = draft.totals.dueCents
            if cents > 0 { found.append(UnbilledWork(cents: cents, title: draft.workTitle, documentID: draft.id, isDraft: true)) }
        }
        return found.sorted { $0.cents > $1.cents }
    }
}

extension [BillingDocument] {
    /// Der Name der jüngsten Arbeit; leer, wenn es keine gibt.
    var lastWork: String { lastJob?.namedWork ?? "" }

    /// Das jüngste Dokument mit einer benannten Arbeit; Abgesagtes und Storniertes zählt nicht.
    var lastJob: BillingDocument? {
        let done = filter { $0.decision != .declined && $0.cancelsNumber == nil && $0.cancelledByNumber == nil && !$0.namedWork.isEmpty }
        return done.max { $0.issueDate < $1.issueDate }
    }
}
