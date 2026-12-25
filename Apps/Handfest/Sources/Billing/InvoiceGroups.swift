import Foundation

/// Die Abschnitte der Rechnungsliste. Jede Rechnung steht in genau einem. Die große Zahl oben ist immer die Summe der
/// Zeilen unter „Überfällig“ und „Offen“; Entwürfe stehen für sich, weil sie noch niemand bezahlen kann.
enum InvoiceGroup: String, CaseIterable, Identifiable, Sendable {
    case overdue, open, drafts, paid, cancelled
    var id: String { rawValue }

    static func of(_ status: DocumentStatus) -> InvoiceGroup {
        switch status {
        case .overdue: .overdue
        case .draft: .drafts
        case .paid: .paid
        case .cancelled: .cancelled
        case .sent, .partlyPaid, .accepted, .declined: .open
        }
    }

    /// Zählt in die offene Summe und steht am Maßband.
    var countsAsOpen: Bool { self == .overdue || self == .open }
}

extension BillingStore {
    func invoiceGroup(of doc: BillingDocument) -> InvoiceGroup { .of(status(of: doc)) }

    /// Rechnungen eines Abschnitts in der Reihenfolge, in der sie gebraucht werden.
    func invoices(in group: InvoiceGroup) -> [BillingDocument] {
        let docs = invoices.filter { invoiceGroup(of: $0) == group }
        switch group {
        case .overdue, .open:
            return docs.sorted { ($0.dueDate ?? .distantFuture, $0.number) < ($1.dueDate ?? .distantFuture, $1.number) }
        case .paid:
            return docs.sorted { $0.lastPaymentDate > $1.lastPaymentDate }
        case .drafts, .cancelled:
            return docs  // schon neueste zuerst; Original und Stornorechnung stehen beieinander
        }
    }

    /// Rechnungen, die gerade Geld bringen sollen (überfällig und offen).
    var outstandingInvoices: [BillingDocument] { invoices(in: .overdue) + invoices(in: .open) }

    /// Dieselben Rechnungen für das Maßband; ihre Summe ist die große Zahl.
    var outstandingEntries: [TapeModel.Entry] { outstandingInvoices.map(TapeModel.Entry.init(due:)) }

    /// Entwürfe am Maßband: gestrichelt an dem Tag, an dem sie nach dem Senden fällig wären.
    var plannedEntries: [TapeModel.Entry] {
        invoices(in: .drafts).map { TapeModel.Entry(id: $0.id, due: $0.dueDate, cents: $0.claimCents, isPlanned: true) }
    }
}

extension TapeModel.Entry {
    /// Eine Rechnung mit dem, was noch zu zahlen ist.
    init(due doc: BillingDocument) { self.init(id: doc.id, due: doc.dueDate, cents: doc.totals.dueCents) }
}

extension BillingDocument {
    /// Tag des letzten Geldeingangs; ohne Zahlung der Tag des Versands.
    var lastPaymentDate: Date { payments.map(\.date).max() ?? sentAt ?? issueDate }

    /// Was für eine Arbeit ist das? Die erste Zeile der Notiz, wenn sie ein Titel ist (kein ganzer Satz und kein Steuerhinweis),
    /// sonst die Position mit dem höchsten Betrag, die weder Stunden noch Pauschale ist, sonst die erste Position.
    var workTitle: String {
        let named = namedWork
        if !named.isEmpty { return named }
        return items.first(where: { !$0.isSuggestion && !$0.title.isEmpty })?.title ?? ""
    }

    /// Dasselbe, aber leer, wenn nur Stunden und Pauschalen dastehen.
    var namedWork: String {
        let first = note.split(separator: "\n").first.map { $0.trimmingCharacters(in: .whitespaces) } ?? ""
        let isSentence = first.count > 60 || first.hasSuffix(".") || first.hasSuffix("!")
        let isTaxNote = TaxNote.allCases.contains { $0.knownTextKeys.flatMap(allTexts).contains(first) }
        if !first.isEmpty, !isSentence, !isTaxNote { return first }
        let items = items.filter { !$0.isSuggestion && !$0.title.isEmpty }
        let work = items.filter { $0.unit != .hour && $0.unit != .lumpSum }.max { $0.netCents < $1.netCents }
        return work?.title ?? ""
    }
}

extension Date {
    /// Ganze Tage von hier bis zu einem anderen Tag (negativ = davor).
    func days(to other: Date) -> Int {
        let cal = Calendar.current
        return cal.dateComponents([.day], from: cal.startOfDay(for: self), to: cal.startOfDay(for: other)).day ?? 0
    }
}
