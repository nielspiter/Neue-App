import Foundation

/// Was an einem Tag der Restlinie war, in Worten. Ohne Ansicht, damit jede Art Tag prüfbar ist: Jeder Satz muss stimmen, auch wenn nur
/// das Gehalt kam oder nur die Miete abging.
struct DayStory: Equatable {
    /// Tag nach heute (oder das Ende von heute): gerechnet, nicht gewesen.
    var isAhead = false
    /// Gewöhnliche Buchungen, aus denen die Stufe der Linie besteht.
    var spent: Decimal = 0
    var earned: Decimal = 0
    /// Noch offene Fixkosten eines kommenden Tages; sie stehen als Zeilen da.
    var hasDue = false
    /// Fixkosten und feste Einnahmen, die vom ersten Tag an im Rest stecken.
    var hasCost = false
    var hasIncome = false
    /// Feste Zahlung, die zum Termin eines anderen Monats gehört und in diesem gar nicht zählt.
    var hasOther = false

    /// Bezahltes gehört an den Tag der Buchung, Offenes an den Tag, an dem es fällig ist.
    static func make(_ index: Int, of ramp: MonthRamp, in month: BudgetMonth, entries: [Entry], fixed: [FixedCost],
                     calendar: Calendar = .current) -> DayStory? {
        guard let day = ramp.day(index) else { return nil }
        let book = FixedBook(entries: entries, fixed: fixed, calendar: calendar)
        var out = DayStory(isAhead: index > ramp.todayIndex)
        var counted: Set<UUID> = []
        for cost in fixed {
            for due in cost.dues(from: month.start, to: month.end, calendar: calendar) {
                let entry = book.entry(for: cost, due: due)
                if let entry { counted.insert(entry.id) }
                guard calendar.isDate(entry?.date ?? due, inSameDayAs: day) else { continue }
                if cost.isIncome {
                    out.hasIncome = true
                } else if entry == nil && out.isAhead {
                    out.hasDue = true
                } else {
                    out.hasCost = true
                }
            }
        }
        for entry in entries where month.contains(entry.date) {
            if book.isFixed(entry) {
                if !counted.contains(entry.id), calendar.isDate(entry.date, inSameDayAs: day) { out.hasOther = true }
            } else if !out.isAhead, ramp.slot(of: entry.date, calendar: calendar) == index {
                if entry.isIncome { out.earned += entry.amount } else { out.spent += entry.amount }
            }
        }
        return out
    }

    private var isFixedDay: Bool { hasCost || hasIncome || hasOther }

    /// Satz unter der großen Zahl bei einem Tag bis heute. Ausgaben und Einnahmen stehen getrennt da, wie die Zeilen darunter.
    func headline(_ shown: (Decimal) -> String) -> String {
        if spent > 0 && earned > 0 { return T("month.dayBoth", shown(spent), shown(earned)) }
        if spent > 0 { return T("month.daySpent", shown(spent)) }
        if earned > 0 { return T("month.dayEarned", shown(earned)) }
        return T(isFixedDay ? "month.daySame" : "month.dayNothing")
    }

    /// Unter den Zeilen des Tages: was fest dazugehört und schon gerechnet ist. Nur wenn wirklich nichts war, steht das da.
    var notes: [String] {
        var out: [String] = []
        if hasCost { out.append("month.dayFixed") }
        if hasIncome { out.append("month.dayIncome") }
        if hasOther { out.append("month.dayOther") }
        if out.isEmpty && !hasDue && spent == 0 && earned == 0 { out.append(isAhead ? "month.dayNoDue" : "month.dayNone") }
        return out
    }

    /// Bleibt der gewählte Tag nach neuen Buchungen stehen? Nur wenn alle an ihm zu sehen sind; sonst geht es zurück zu heute.
    static func stays(_ index: Int, after new: [Entry], on ramp: MonthRamp, in month: BudgetMonth) -> Bool {
        new.allSatisfy { month.contains($0.date) && ramp.slot(of: $0.date) == index }
    }
}
