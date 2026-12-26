import Foundation

/// Die Reihenfolge der Kundenliste. Jeder Kunde steht in genau einer Gruppe: Wer noch zahlen muss, zuerst; dann, wo noch eine Rechnung
/// fehlt; dann, wer ein laufendes Angebot hat; dann alle übrigen. Nur Darstellung, die Beträge kommen aus `CustomerSums` und `JobTimeline`.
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

    /// Laufende Angebote ohne Antwort.
    struct Waiting: Identifiable {
        let customer: Customer
        /// Alle zusammen.
        let cents: Int
        /// Das Angebot, das zuerst abläuft.
        let offer: BillingDocument
        /// Tage, die es noch gilt; `nil` ohne Datum.
        let daysLeft: Int?
        var id: UUID { customer.id }
    }

    /// Ein Abschnitt der Liste; die Überschrift nennt den Stand aller Zeilen darunter.
    enum Section: String, CaseIterable, Identifiable {
        case owing, unbilled, waiting, others
        var id: String { rawValue }
        var title: String {
            switch self {
            case .owing: T("filter.open")
            case .unbilled: T("customers.group.toBill")
            case .waiting: T("offers.group.waiting")
            case .others: T("customers.group.others")
            }
        }
    }

    /// Eine Zeile der Liste: die Arbeit, um die es gerade geht, und was sie noch kostet.
    struct Row: Identifiable {
        enum State: Equatable {
            /// Rechnung offen; Tage bis zur frühesten Fälligkeit (negativ: überfällig), `nil` ohne Datum.
            case owing(days: Int?)
            case unbilled
            /// Die Rechnung ist geschrieben, aber noch nicht gesendet.
            case draft
            /// Angebot läuft; so viele Tage gilt es noch, `nil` ohne Datum.
            case waiting(daysLeft: Int?)
            case settled
        }

        let customer: Customer
        let work: String
        /// Das Dokument zu dieser Arbeit; aus ihm kommt die kleine Zeichnung.
        let documentID: UUID?
        let cents: Int
        let state: State
        var id: UUID { customer.id }
        var section: Section {
            switch state {
            case .owing: .owing
            case .unbilled, .draft: .unbilled
            case .waiting: .waiting
            case .settled: .others
            }
        }
    }

    let owing: [Owing]
    let unbilled: [Unbilled]
    let waiting: [Waiting]
    let settled: [Customer]

    init(_ customers: [Customer], store: BillingStore) {
        var owing: [Owing] = [], unbilled: [Unbilled] = [], waiting: [Waiting] = [], settled: [Customer] = []
        for customer in customers {
            let sums = CustomerSums(store.documents(for: customer), store: store)
            if sums.open > 0 {
                owing.append(Owing(customer: customer, sums: sums))
            } else if let work = store.unbilledWork(for: customer) {
                unbilled.append(Unbilled(customer: customer, work: work))
            } else if let entry = Self.waiting(for: customer, store: store) {
                waiting.append(entry)
            } else {
                settled.append(customer)
            }
        }
        self.owing = owing.sorted { ($0.sums.overdue, $0.sums.open) > ($1.sums.overdue, $1.sums.open) }
        self.unbilled = unbilled.sorted { $0.work.cents > $1.work.cents }
        self.waiting = waiting.sorted { ($0.daysLeft ?? .max, $1.cents) < ($1.daysLeft ?? .max, $0.cents) }
        self.settled = settled
    }

    /// Abgelaufene Angebote zählen nicht mit.
    private static func waiting(for customer: Customer, store: BillingStore) -> Waiting? {
        let offers = store.documents(for: customer).filter { $0.kind == .offer && store.status(of: $0) == .sent && !store.isExpired($0) }
        guard let next = offers.min(by: { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }) else { return nil }
        return Waiting(customer: customer, cents: offers.reduce(0) { $0 + $1.totals.grossCents }, offer: next,
                       daysLeft: next.dueDate.map { store.today.days(to: $0) })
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
        let offered = waiting.map { entry in
            Row(customer: entry.customer, work: entry.offer.workTitle, documentID: entry.offer.id, cents: entry.cents,
                state: .waiting(daysLeft: entry.daysLeft))
        }
        let rest = settled.map { customer -> Row in
            let last = store.documents(for: customer).lastJob
            return Row(customer: customer, work: last?.namedWork ?? "", documentID: last?.id, cents: 0, state: .settled)
        }
        return open + toBill + offered + rest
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
