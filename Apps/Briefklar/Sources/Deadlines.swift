import Foundation

/// Fristen rechnet Briefklar auf dem Gerät nach fester Regel. Die KI liefert nur, was im Brief steht:
/// Briefdatum, den Zeitraum ("innerhalb eines Monats") und die wörtliche Stelle.
/// So ist jede Frist nachvollziehbar, gleich bei gleichem Brief und vom Nutzer prüfbar.
enum DeadlineRules {
    /// Stand der Regeln. Bei Gesetzesänderungen hier und in den Texten anpassen.
    static let asOf = "11/2026"

    /// Tage nach dem Briefdatum, an denen ein normal verschickter Brief als angekommen gilt.
    /// Deutschland: 4 Tage (§ 41 VwVfG, § 122 AO, seit 1.1.2025). Österreich und Schweiz: Briefe gelten erst
    /// mit der Zustellung; ohne bekanntes Datum schlagen wir 3 Tage vor, der Nutzer bestätigt das echte Datum.
    static func receiptOffsetDays(country: String) -> Int { country == "DE" ? 4 : 3 }

    /// Vorschlag für den Tag, an dem der Brief angekommen ist.
    static func suggestedReceipt(letterDate: Date?, country: String, now: Date = .now, calendar: Calendar = .current) -> Date {
        guard let letterDate,
              let guess = calendar.date(byAdding: .day, value: receiptOffsetDays(country: country), to: letterDate) else { return now }
        return min(guess, now)
    }

    /// Fristende: Beginn plus Zeitraum. Fällt das Ende auf Samstag oder Sonntag, gilt der nächste Montag
    /// (§ 193 BGB, § 31 VwVfG; in AT und CH ebenso). Feiertage werden nicht verschoben, darauf weist die App hin.
    static func end(start: Date, amount: Int, unit: String, calendar: Calendar = .current) -> (date: Date, movedFromWeekend: Bool)? {
        guard amount >= 1 else { return nil }
        let component: Calendar.Component
        var value = amount
        switch unit {
        case "days": component = .day
        case "weeks": component = .day; value = amount * 7
        case "months": component = .month
        default: return nil
        }
        guard var date = calendar.date(byAdding: component, value: value, to: calendar.startOfDay(for: start)) else { return nil }
        var moved = false
        while calendar.isDateInWeekend(date) {
            guard let next = calendar.date(byAdding: .day, value: 1, to: date) else { break }
            date = next
            moved = true
        }
        return (calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date, moved)
    }

    /// Ergebnis: Datum, ob es geschätzt ist, und wie gerechnet wurde.
    struct Plan: Equatable {
        var date: Date?
        var isEstimated: Bool
        /// Nachvollziehbare Rechnung, z. B. "Angekommen 24.11. + 1 Monat = 24.12."; leer, wenn nicht gerechnet.
        var calculation: String
        /// Ob der Nutzer das Ankunftsdatum angeben sollte.
        var asksForReceipt: Bool
    }

    static func plan(for analysis: LetterAnalysis, receivedAt: Date?, country: String = Letters.country,
                     now: Date = .now, calendar: Calendar = .current) -> Plan {
        let d = analysis.deadline
        if d.basis == "none" || d.kind == "none" {
            return Plan(date: nil, isEstimated: false, calculation: "", asksForReceipt: false)
        }
        let amount = Int(d.periodAmount.rounded())
        if d.hasPeriod, d.basis == "after_receipt" {
            let start = receivedAt ?? suggestedReceipt(letterDate: analysis.dateOfLetter, country: country, now: now, calendar: calendar)
            if let end = end(start: start, amount: amount, unit: d.periodUnit, calendar: calendar) {
                return Plan(date: end.date, isEstimated: receivedAt == nil,
                            calculation: calculationText(startLabel: T("calc.received"), start: start, amount: amount,
                                                         unit: d.periodUnit, end: end.date, moved: end.movedFromWeekend),
                            asksForReceipt: true)
            }
        }
        if d.hasPeriod, d.basis == "after_letter_date", let start = analysis.dateOfLetter,
           let end = end(start: start, amount: amount, unit: d.periodUnit, calendar: calendar) {
            return Plan(date: end.date, isEstimated: false,
                        calculation: calculationText(startLabel: T("calc.dated"), start: start, amount: amount,
                                                     unit: d.periodUnit, end: end.date, moved: end.movedFromWeekend),
                        asksForReceipt: false)
        }
        // Festes Datum aus dem Brief, oder Rückfall auf das Datum der KI.
        let date = analysis.deadlineDate
        let estimated = d.basis != "fixed_date" || d.isEstimated
        return Plan(date: date, isEstimated: date != nil && estimated,
                    calculation: date != nil && d.basis == "fixed_date" ? T("calc.fixed") : "", asksForReceipt: false)
    }

    static func periodText(amount: Int, unit: String) -> String {
        switch unit {
        case "days": return amount == 1 ? T("period.day") : T("period.days", amount)
        case "weeks": return amount == 1 ? T("period.week") : T("period.weeks", amount)
        case "months": return amount == 1 ? T("period.month") : T("period.months", amount)
        default: return ""
        }
    }

    private static func calculationText(startLabel: String, start: Date, amount: Int, unit: String, end: Date, moved: Bool) -> String {
        let day = Date.FormatStyle.dateTime.day().month(.abbreviated).year()
        var text = T("calc.line", startLabel, start.formatted(day), periodText(amount: amount, unit: unit), end.formatted(day))
        if moved { text += " " + T("calc.weekend") }
        return text
    }
}
