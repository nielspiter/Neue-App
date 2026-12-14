import Foundation

/// Eine Fälligkeit einer Fixkosten-Zeile im Monat.
struct FixedDue: Identifiable, Hashable {
    let cost: FixedCost
    let due: Date
    let booked: Bool

    var id: String { "\(cost.id.uuidString)-\(due.timeIntervalSince1970)" }
}

/// Zusätzliche Lese- und Schreibwege für die Bildschirme. Nutzt nur die vorhandenen Bausteine von `BudgetStore`.
extension BudgetStore {
    // MARK: Einkommen

    /// Feste Einnahmen auf einen Monat umgerechnet („Geld im Monat“).
    var monthlyIncome: Decimal {
        data.fixed.filter(\.isIncome).reduce(Decimal(0)) { $0 + $1.monthlyShare }
    }

    /// Setzt „Geld im Monat“ als feste Einnahme am Monatsbeginn (0 = entfernen).
    func setMonthlyIncome(_ amount: Decimal) {
        let incomes = data.fixed.filter(\.isIncome)
        if amount <= 0 {
            for cost in incomes { deleteFixed(cost) }
            return
        }
        if var first = incomes.first {
            first.amount = amount
            first.rhythm = .monthly
            upsertFixed(first)
            for extra in incomes.dropFirst() { deleteFixed(extra) }
        } else {
            upsertFixed(FixedCost(name: T("fix.salary"), amount: amount, category: .income, rhythm: .monthly,
                                  firstDue: currentMonth.start, isIncome: true))
        }
    }

    // MARK: Plan

    /// Tagesplan des Monats: (Einnahmen − Fixkosten) / Tage im Monat.
    func dailyPlan(_ month: BudgetMonth? = nil) -> Decimal {
        let m = month ?? currentMonth
        let s = summary(m)
        let days = max(1, m.days().count)
        let free = s.income - s.fixed
        return free > 0 ? free / Decimal(days) : 0
    }

    /// „Danach pro Tag“, wenn heute zusätzlich `amount` ausgegeben (oder eingenommen) würde.
    func perDayAfter(_ amount: Decimal, income: Bool = false) -> Decimal {
        let s = summary()
        let rest = income ? s.rest + amount : s.rest - amount
        return rest > 0 ? rest / Decimal(s.daysLeft) : 0
    }

    // MARK: Fixkosten

    /// Alle Fälligkeiten von Ausgaben im Monat, nach Datum.
    func fixedDues(_ month: BudgetMonth? = nil) -> [FixedDue] {
        let m = month ?? currentMonth
        let cal = Calendar.current
        let inMonth = data.entries.filter { m.contains($0.date) && $0.fixedID != nil }
        var out: [FixedDue] = []
        for cost in data.fixed where !cost.isIncome {
            for due in cost.dues(from: m.start, to: m.end) {
                let booked = inMonth.contains { $0.fixedID == cost.id && cal.isDate($0.date, inSameDayAs: due) }
                out.append(FixedDue(cost: cost, due: due, booked: booked))
            }
        }
        return out.sorted { $0.due < $1.due }
    }

    /// „Gebucht“ markieren: legt eine Buchung mit `fixedID` an (zählt nicht doppelt).
    func bookFixed(_ due: FixedDue) {
        guard !due.booked else { return }
        add(Entry(amount: due.cost.amount, isIncome: due.cost.isIncome, category: due.cost.category, date: due.due,
                  note: due.cost.name, merchant: due.cost.name, source: .fixed, fixedID: due.cost.id))
    }

    /// Buchung einer Fixkosten-Fälligkeit zurücknehmen.
    func unbookFixed(_ due: FixedDue) {
        let cal = Calendar.current
        for e in data.entries where e.fixedID == due.cost.id && cal.isDate(e.date, inSameDayAs: due.due) {
            delete(e)
        }
    }

    // MARK: Töpfe

    /// Rest im Topf (nie unter 0 angezeigt, aber zum Rechnen echt).
    func remaining(_ pot: Pot, in month: BudgetMonth? = nil) -> Decimal {
        pot.limit - spent(pot.category, in: month)
    }

    func pot(for category: Category) -> Pot? {
        data.pots.first { $0.category == category }
    }

    /// Topf mit dem kleinsten Rest im Verhältnis (unter 25 %), für den Stempel „knapp“.
    var tightestPot: Pot? {
        data.pots.filter { $0.limit > 0 }
            .map { ($0, (remaining($0) / $0.limit).double) }
            .filter { $0.1 < 0.25 }
            .min { $0.1 < $1.1 }?.0
    }

    /// Anteil des Monats, der schon vergangen ist (0…1), für den Heute-Strich im Glas.
    var monthElapsedFraction: Double {
        let m = currentMonth
        let total = m.end.timeIntervalSince(m.start)
        guard total > 0 else { return 0 }
        return min(1, max(0, now().timeIntervalSince(m.start) / total))
    }

    // MARK: Buchungen

    func entries(on day: Date) -> [Entry] {
        let cal = Calendar.current
        return data.entries.filter { cal.isDate($0.date, inSameDayAs: day) }.sorted { $0.date > $1.date }
    }

    /// Bezeichnung einer Buchung (Geschäft, sonst Notiz, sonst Kategorie).
    func title(of entry: Entry) -> String {
        if !entry.merchant.trimmed.isEmpty { return entry.merchant }
        if !entry.note.trimmed.isEmpty { return entry.note }
        return entry.category.title
    }
}
