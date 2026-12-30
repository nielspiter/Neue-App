import Foundation

/// Fertige Nachrichten für den anderen Elternteil. Er braucht weder App noch Konto: Alles steht im Text, mit Namen statt „du“.
enum ShareText {
    /// Offene Ausgaben mit Tag, Betrag, wer bezahlt hat und wer welchen Teil trägt, am Ende der Saldo. Ohne Notizen und Belege.
    static func balance(_ data: AppData, today: CivilDay, names: ParentNames) -> String {
        let open = data.expenses.filter { $0.status == .open }.sorted { $0.day < $1.day }
        var lines: [String] = [T("expenses.msg.head", Fmt.day(today))]
        for expense in open {
            let parts = Expense.parts(expense.amountCents, myShare: expense.myShare, paidBy: expense.paidBy)
            let debtor = expense.paidBy.opposite
            let part: Int = debtor == .me ? parts.me : parts.other
            lines.append(T("expenses.msg.line", data.title(of: expense), Fmt.day(expense.day), Money2.format(expense.amountCents),
                           names(expense.paidBy), Money2.format(part), names(debtor)))
        }
        lines.append(Fmt.balance(ExpenseBalance(open), names: names))
        return lines.joined(separator: "\n")
    }

    /// Die Übergaben der nächsten vier Wochen, je eine Zeile mit Tag, Uhrzeit, Richtung und Ort.
    static func handovers(_ calculator: PlanCalculator, today: CivilDay, names: ParentNames) -> String {
        let span = DayRange(today, today.adding(days: 27))
        var lines: [String] = [T("plan.msg.head")]
        for change in calculator.changeovers(in: span) {
            var line = Fmt.dayShort(change.day) + ", " + Fmt.time(change.minutes) + ": " + T("ics.summary", names(change.from), names(change.to))
            let place = calculator.plan(on: change.day).handoverPlace
            if !place.isEmpty { line += ", " + place }
            lines.append(line)
        }
        return lines.joined(separator: "\n")
    }
}
