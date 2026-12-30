import Foundation

/// Eine Änderung an einem Eintrag: wann, was, vorher und danach. Die Werte stehen roh da (Cent, „2027-03-06“, Kennwort),
/// damit der Bericht sie in seiner Sprache schreibt. Nur auf diesem iPhone; es ist eine eigene Aufzeichnung, kein Beweis.
struct EntryChange: Codable, Hashable, Sendable {
    enum Field: String, Codable, Sendable {
        case title, amount, day, category, share, paidBy, status
        case outcome, note
        case days, caretaker, returnDays, response
    }

    var at: Date
    var field: Field
    var old: String
    var new: String

    /// Nur die Felder, die sich wirklich unterscheiden.
    static func differences(_ pairs: [(Field, String, String)], at date: Date) -> [EntryChange] {
        pairs.filter { $0.1 != $0.2 }.map { EntryChange(at: date, field: $0.0, old: $0.1, new: $0.2) }
    }

    static func between(_ old: Expense, _ new: Expense, at date: Date) -> [EntryChange] {
        differences([(.title, old.title, new.title),
                     (.amount, "\(old.amountCents)", "\(new.amountCents)"),
                     (.day, old.day.iso, new.day.iso),
                     (.category, old.category.rawValue, new.category.rawValue),
                     (.share, "\(old.myShare)", "\(new.myShare)"),
                     (.paidBy, old.paidBy.rawValue, new.paidBy.rawValue),
                     (.status, old.status.rawValue, new.status.rawValue)], at: date)
    }

    static func between(_ old: SwapRequest, _ new: SwapRequest, at date: Date) -> [EntryChange] {
        differences([(.days, raw(old.range), raw(new.range)),
                     (.caretaker, old.newCaretaker.rawValue, new.newCaretaker.rawValue),
                     (.returnDays, old.returnRange.map(raw) ?? "", new.returnRange.map(raw) ?? ""),
                     (.response, old.response.rawValue, new.response.rawValue),
                     (.note, old.note, new.note)], at: date)
    }

    static func between(_ old: HandoverNote, _ new: HandoverNote, at date: Date) -> [EntryChange] {
        differences([(.outcome, raw(old), raw(new)), (.note, old.text, new.text)], at: date)
    }

    private static func raw(_ range: DayRange) -> String { range.start.iso + "/" + range.end.iso }
    private static func raw(_ note: HandoverNote) -> String { note.outcome.rawValue + ":" + "\(note.minutesLate)" }
}

extension AppData {
    /// Hält fest, wann Ausgaben, Absprachen und Übergabe-Notizen angelegt und geändert wurden. „Angelegt“ und die
    /// bisherigen Änderungen kommen immer aus dem gespeicherten Stand, nie aus einer älteren Kopie einer Eingabeseite.
    mutating func recordTimes(since old: AppData, at date: Date) {
        let oldExpenses = Dictionary(old.expenses.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for index in expenses.indices {
            guard let before = oldExpenses[expenses[index].id] else {
                if expenses[index].createdAt == nil { expenses[index].createdAt = date }
                continue
            }
            expenses[index].createdAt = before.createdAt
            let list: [EntryChange] = (before.history ?? []) + EntryChange.between(before, expenses[index], at: date)
            expenses[index].history = list.isEmpty ? nil : list
        }
        let oldSwaps = Dictionary(old.swaps.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for index in swaps.indices {
            guard let before = oldSwaps[swaps[index].id] else { continue }
            swaps[index].createdAt = before.createdAt
            let list: [EntryChange] = (before.history ?? []) + EntryChange.between(before, swaps[index], at: date)
            swaps[index].history = list.isEmpty ? nil : list
        }
        let oldNotes = Dictionary(old.handoverNotes.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for index in handoverNotes.indices {
            guard let before = oldNotes[handoverNotes[index].id] else { continue }
            handoverNotes[index].createdAt = before.createdAt
            let list: [EntryChange] = (before.history ?? []) + EntryChange.between(before, handoverNotes[index], at: date)
            handoverNotes[index].history = list.isEmpty ? nil : list
        }
    }
}
