import Foundation

/// Ausgabe aus einem Beleg, wie sie zum Prüfen geöffnet wird, mit dem, was auf dem Beleg fehlt oder nicht passt.
struct ReceiptDraft: Identifiable, Sendable {
    var expense: Expense
    /// Auf dem Beleg steht kein lesbares Datum: Es muss gewählt werden.
    var needsDay: Bool
    /// Betrag in fremder Währung laut Beleg (Cent und Kürzel). Dann ist in `expense` kein Betrag vorbelegt.
    var foreign: Foreign?
    var id: UUID { expense.id }

    struct Foreign: Hashable, Sendable {
        var cents: Int
        var code: String
    }
}

/// Antwort der Foto-Auswertung, genau nach dem Schema in `proxy/src/recipes/pendelplan.ts` (`coparent_document`).
struct DocumentAnalysis: Codable, Sendable {
    struct Event: Codable, Hashable, Sendable {
        var title: String
        var date: String
        var startTime: String
        var endTime: String
        var allDay: Bool
        var kind: String
        var bring: [String]
        var cost: Double
        var currency: String
        var quote: String
        var uncertain: Bool
        var uncertainReason: String

        enum CodingKeys: String, CodingKey {
            case title, date, kind, bring, cost, currency, quote, uncertain
            case startTime = "start_time"
            case endTime = "end_time"
            case allDay = "all_day"
            case uncertainReason = "uncertain_reason"
        }

        var day: CivilDay? { CivilDay(iso: date) }
        var startMinutes: Int? { allDay ? nil : DocumentAnalysis.minutes(startTime) }
        var endMinutes: Int? { allDay ? nil : DocumentAnalysis.minutes(endTime) }
    }

    struct Item: Codable, Hashable, Sendable {
        var label: String
        var amount: Double
    }

    struct ExpenseInfo: Codable, Sendable {
        var present: Bool
        var merchant: String
        var date: String
        var total: Double
        var currency: String
        var category: String
        var items: [Item]
        var childHint: String
        var uncertain: Bool
        var uncertainReason: String

        enum CodingKeys: String, CodingKey {
            case present, merchant, date, total, currency, category, items, uncertain
            case childHint = "child_hint"
            case uncertainReason = "uncertain_reason"
        }
    }

    var documentKind: String
    var title: String
    var events: [Event]
    var expense: ExpenseInfo
    var note: String

    enum CodingKeys: String, CodingKey {
        case title, events, expense, note
        case documentKind = "document_kind"
    }

    /// Brauchbar: ein Dokument mit mindestens einem Termin oder einer Ausgabe.
    var isUsable: Bool {
        documentKind != "not_a_document" && (!events.isEmpty || (expense.present && expense.total > 0))
    }

    /// Währung des Belegs, wenn sie nicht zur Währung im Profil passt (sonst nil). Umgerechnet wird nicht.
    func foreignCurrency(own: String) -> String? {
        let code = expense.currency.trimmingCharacters(in: .whitespaces).uppercased()
        return code.isEmpty || code == own ? nil : code
    }

    /// Vorschlag zum Prüfen im Bogen „Ausgabe“: Ein fremder Betrag wird nicht als eigener eingetragen, ein fehlendes Datum nicht geraten.
    func receiptDraft(children: [Child], today: CivilDay, shares: [String: Int] = [:], own: String) -> ReceiptDraft? {
        guard var proposal = proposedExpense(children: children, today: today, shares: shares) else { return nil }
        let foreign = foreignCurrency(own: own).map { ReceiptDraft.Foreign(cents: proposal.amountCents, code: $0) }
        if foreign != nil { proposal.amountCents = 0 }
        return ReceiptDraft(expense: proposal, needsDay: CivilDay(iso: expense.date) == nil, foreign: foreign)
    }

    /// "HH:MM" in Minuten nach Mitternacht.
    static func minutes(_ text: String) -> Int? {
        let parts = text.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2, (0...23).contains(parts[0]), (0...59).contains(parts[1]) else { return nil }
        return parts[0] * 60 + parts[1]
    }

    /// Vorschlag für eine Ausgabe aus dem Beleg (der Nutzer prüft und ändert vor dem Speichern).
    func proposedExpense(children: [Child], today: CivilDay, shares: [String: Int] = [:]) -> Expense? {
        guard expense.present, expense.total > 0 else { return nil }
        let title = expense.merchant.isEmpty ? self.title : expense.merchant
        let hint = expense.childHint.lowercased()
        let child = hint.isEmpty ? nil : children.first { $0.name.lowercased() == hint }
        let category = ExpenseCategory.from(expense.category)
        return Expense(
            title: title,
            amountCents: Money2.cents(from: expense.total),
            day: CivilDay(iso: expense.date) ?? today,
            category: category,
            myShare: min(max(shares[category.rawValue] ?? 50, 0), 100),
            childIDs: child.map { [$0.id] } ?? []
        )
    }
}
