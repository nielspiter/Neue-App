import Foundation

/// Eine Fälligkeit einer Fixkosten-Zeile im Monat.
struct FixedDue: Identifiable, Hashable {
    let cost: FixedCost
    let due: Date
    let booked: Bool
    /// Gebuchter Betrag, sonst der geplante.
    let amount: Decimal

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

    /// Der laufende Monat, als wäre `amount` schon gebucht: dieselbe Rechnung wie die große Zahl auf „Monat“.
    /// Liegt der Tag in einem anderen Monat, ändert sich an diesem nichts.
    func summary(adding amount: Decimal, income: Bool = false, on date: Date? = nil) -> MonthSummary {
        let extra = Entry(amount: amount, isIncome: income, category: .other, date: date ?? today)
        return MonthSummary.make(month: currentMonth, entries: data.entries + [extra], fixed: data.fixed, now: today)
    }

    // MARK: Fixkosten

    /// Alle Fälligkeiten von Ausgaben im Monat, nach Datum.
    func fixedDues(_ month: BudgetMonth? = nil) -> [FixedDue] {
        let m = month ?? currentMonth
        let book = FixedBook(entries: data.entries, fixed: data.fixed)
        var out: [FixedDue] = []
        for cost in data.fixed where !cost.isIncome {
            for due in cost.dues(from: m.start, to: m.end) {
                let entry = book.entry(for: cost, due: due)
                out.append(FixedDue(cost: cost, due: due, booked: entry != nil, amount: entry?.amount ?? cost.amount))
            }
        }
        return out.sorted { ($0.due, $0.cost.name) < ($1.due, $1.cost.name) }
    }

    /// Als bezahlt markieren: legt eine Buchung mit `fixedID` an (zählt nicht doppelt).
    func bookFixed(_ due: FixedDue) {
        guard !due.booked else { return }
        var entry = Entry(amount: due.cost.amount, isIncome: due.cost.isIncome, category: due.cost.category, date: due.due,
                          merchant: due.cost.name, source: .fixed, fixedID: due.cost.id)
        entry.fixedDue = due.due
        add(entry)
    }

    /// Buchung einer Fixkosten-Fälligkeit zurücknehmen.
    func unbookFixed(_ due: FixedDue) {
        guard let entry = FixedBook(entries: data.entries, fixed: data.fixed).entry(for: due.cost, due: due.due) else { return }
        delete(entry)
    }

    /// Nächste laufende Kündigungsfrist.
    var nextNotice: (cost: FixedCost, deadline: Date)? {
        data.fixed.compactMap { cost in cost.openNotice(now: today).map { (cost: cost, deadline: $0) } }
            .min { $0.deadline < $1.deadline }
    }

    /// Verträge, die sich verlängert haben und ein neues Ende brauchen.
    var renewedContracts: [FixedCost] { data.fixed.filter { $0.needsNewEnd(now: today) } }

    /// Gekündigt: Der Vertrag läuft nur noch bis zum Ende, danach wird nichts mehr abgezogen.
    func markCancelled(_ cost: FixedCost) {
        var changed = cost
        changed.renews = false
        upsertFixed(changed)
    }

    /// Abbuchungstag auf den Tag der Bank legen; schon Bezahltes bleibt bezahlt. Gibt die Zeile zurück, wie sie vorher war.
    @discardableResult
    func move(_ day: StatementSuggestion.DayMove) -> FixedCost? {
        guard let cost = data.fixed.first(where: { $0.id == day.cost }), cost.step(of: day.from) != nil else { return nil }
        upsertFixed(cost.moved(from: day.from, to: day.to))
        return cost
    }

    // MARK: Töpfe

    /// Rest im Topf (nie unter 0 angezeigt, aber zum Rechnen echt).
    func remaining(_ pot: Pot, in month: BudgetMonth? = nil) -> Decimal {
        pot.limit - spent(pot.category, in: month)
    }

    func pot(for category: Category) -> Pot? {
        data.pots.first { $0.category == category }
    }

    /// Stand eines Topfs heute.
    func level(_ pot: Pot) -> PotLevel {
        let m = currentMonth
        let days = Calendar.current.dateComponents([.day], from: m.start, to: m.end).day ?? 30
        return PotLevel(limit: pot.limit, spent: spent(pot.category), dayFraction: dayFraction, daysLeft: m.daysLeft(from: today), monthDays: days)
    }

    /// Anteil des Monats, der mit heute vergangen ist (0…1), für die Warnung „schneller als der Monat“.
    var dayFraction: Double {
        let m = currentMonth
        let total = Calendar.current.dateComponents([.day], from: m.start, to: m.end).day ?? 30
        return min(1, max(0, 1 - Double(m.daysLeft(from: today) - 1) / Double(max(total, 1))))
    }

    // MARK: Buchungen

    /// Bezeichnung einer Buchung (Geschäft, sonst Notiz, sonst Kategorie).
    func title(of entry: Entry) -> String {
        if !entry.merchant.trimmed.isEmpty { return entry.merchant }
        if !entry.note.trimmed.isEmpty { return entry.note }
        return entry.category.title
    }
}
