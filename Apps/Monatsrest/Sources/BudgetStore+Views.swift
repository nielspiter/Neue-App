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

    /// Alle Fälligkeiten von Ausgaben im Monat, nach Datum, am selben Tag die größte zuerst.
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
        return out.sorted { ($0.due, -$0.amount, $0.cost.name) < ($1.due, -$1.amount, $1.cost.name) }
    }

    /// Als bezahlt markieren: legt eine Buchung mit `fixedID` an (zählt nicht doppelt).
    func bookFixed(_ due: FixedDue) {
        guard !due.booked else { return }
        var entry = Entry(amount: due.cost.amount, isIncome: due.cost.isIncome, category: due.cost.category, date: due.due,
                          merchant: due.cost.name, source: .fixed, fixedID: due.cost.id)
        entry.fixedDue = due.due
        add(entry)
    }

    /// Buchung einer Fixkosten-Fälligkeit zurücknehmen. Gibt sie zurück: Sie kann aus einem Auszug stammen oder eine Notiz tragen.
    @discardableResult
    func unbookFixed(_ due: FixedDue) -> Entry? {
        guard let entry = FixedBook(entries: data.entries, fixed: data.fixed).entry(for: due.cost, due: due.due) else { return nil }
        delete(entry)
        return entry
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

    /// Was die laufenden Fixkosten im Jahr kosten. Beendete Verträge kosten nichts mehr.
    var fixedPerYear: Decimal {
        data.fixed.filter { !$0.isIncome && $0.nextDue(from: today) != nil }.reduce(Decimal(0)) { $0 + $1.yearly }
    }

    /// Übernimmt einen geprüften Auszug: Buchungen, Betrag und Kennung der Bank an schon Abgehaktem (sonst fragte jeder weitere
    /// Auszug wieder danach), neue Abbuchungstage und die angetippten neuen Fixkosten. Gibt den Weg zurück.
    func take(_ draft: StatementDraft) -> @MainActor () -> Void {
        let entries = draft.chosen
        let adopted = draft.adopted
        var linked: [Entry] = []
        for item in adopted {
            upsertFixed(draft.cost(of: item))
            linked += link(item)
        }
        add(entries)
        let marked = draft.paid.compactMap { mark($0.option, amount: $0.amount, key: $0.key) }
        let old = draft.dayMoves.compactMap { move($0) }
        return { [self] in
            delete(entries)
            for cost in old { upsertFixed(cost) }
            for entry in marked { update(entry) }
            // Erst die Buchungen lösen, dann die Fixkosten entfernen: So bleibt jede Buchung, wie sie vorher war.
            for entry in linked { update(entry) }
            for item in adopted { deleteFixed(item.cost) }
        }
    }

    /// Schon gebuchte Zahlungen dieser Reihe gehören ab jetzt zu den neuen Fixkosten und zählen nicht noch einmal.
    /// Gibt sie zurück, wie sie vorher waren.
    private func link(_ item: RecurringCost) -> [Entry] {
        let before = entries.filter { item.booked[$0.id] != nil && $0.fixedID == nil }
        for old in before {
            var entry = old
            entry.fixedID = item.cost.id
            entry.fixedDue = item.booked[old.id]
            update(entry)
        }
        return before
    }

    /// Schon Abgehaktes, das die Bank bestätigt: Es gilt ihr Betrag, und die Buchung merkt sich ihre Zeile im Auszug.
    /// Gibt die Buchung zurück, wie sie vorher war.
    private func mark(_ option: StatementSuggestion.Option, amount: Decimal, key: String) -> Entry? {
        guard let cost = fixed.first(where: { $0.id == option.cost }),
              let old = FixedBook(entries: entries, fixed: fixed).entry(for: cost, due: option.due), old.bankKey == nil else { return nil }
        var entry = old
        entry.amount = amount
        entry.bankKey = key
        update(entry)
        return old
    }

    // MARK: Töpfe

    /// Rest im Topf (nie unter 0 angezeigt, aber zum Rechnen echt).
    func remaining(_ pot: Pot, in month: BudgetMonth? = nil) -> Decimal {
        pot.limit - spent(pot.category, in: month)
    }

    func pot(for category: Category) -> Pot? {
        data.pots.first { $0.category == category }
    }

    /// Topf dieser Kategorie beim Tippen, `nil` ohne Topf: Sprengt der getippte Betrag ihn, steht da schon, wie viel dann zu viel ist.
    /// Ein Tag aus einem anderen Monat belastet den Topf von jetzt nicht.
    func padLevel(_ category: Category, adding amount: Decimal = 0, on date: Date? = nil) -> PotLevel? {
        pot(for: category).map { level($0).warned(adding: currentMonth.contains(date ?? today) ? amount : 0) }
    }

    /// Stand des Topfs, sobald `amount` gebucht ist; `nil` ohne Topf.
    func padLevel(_ category: Category, booking amount: Decimal, on date: Date) -> PotLevel? {
        pot(for: category).map { level($0).booked(currentMonth.contains(date) ? amount : 0) }
    }

    /// Reihenfolge auf „Töpfe“: überzogene zuerst, sonst wie angelegt.
    var potsOverFirst: [Pot] {
        let over = data.pots.filter { remaining($0) < 0 }
        return over + data.pots.filter { remaining($0) >= 0 }
    }

    /// Stand eines Topfs heute.
    func level(_ pot: Pot) -> PotLevel {
        let m = currentMonth
        return PotLevel(limit: pot.limit, spent: spent(pot.category), daysLeft: m.daysLeft(from: today), monthDays: m.days().count)
    }

    // MARK: Buchungen

    /// Buchungen, die an der Stelle `index` der Restlinie zählen, neueste zuerst: zusammen genau die Stufe der Linie an diesem Tag.
    /// Bezahlte Fixkosten gehören nicht dazu, sie sind schon vom ersten Tag an abgezogen.
    func entries(at index: Int, of ramp: MonthRamp, in month: BudgetMonth) -> [Entry] {
        let book = FixedBook(entries: entries, fixed: fixed)
        return entries(in: month).filter { !book.isFixed($0) && ramp.slot(of: $0.date) == index }
    }

    /// Bezeichnung einer Buchung (Geschäft, sonst Notiz, sonst Kategorie).
    func title(of entry: Entry) -> String {
        if !entry.merchant.trimmed.isEmpty { return entry.merchant }
        if !entry.note.trimmed.isEmpty { return entry.note }
        return entry.category.title
    }
}
