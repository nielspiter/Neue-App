import Foundation

/// Feste Kategorien (gleiche Schlüssel wie das Proxy-Rezept `receipt`). Anzeige über `T("cat.<raw>")`.
enum Category: String, Codable, CaseIterable, Identifiable, Sendable {
    case groceries, drugstore, eating_out, transport, fuel, household, clothing, health
    case leisure, kids, pets, electronics, gifts, housing, energy, phone, insurance, subscriptions, savings, income, other

    var id: String { rawValue }

    /// Kategorien für Ausgaben (ohne Einnahme).
    static var spending: [Category] { allCases.filter { $0 != .income } }

    /// Kategorien, die typischerweise Fixkosten sind.
    static var fixed: [Category] { [.housing, .energy, .phone, .insurance, .subscriptions, .transport, .savings, .other] }

    init(receipt raw: String) {
        self = Category(rawValue: raw) ?? .other
    }
}

/// Eine Buchung: Ausgabe (negativ wirksam) oder Einnahme.
struct Entry: Codable, Identifiable, Hashable, Sendable {
    enum Source: String, Codable, Sendable { case hand, receipt, fixed }

    var id = UUID()
    /// Betrag immer positiv; `isIncome` bestimmt die Richtung.
    var amount: Decimal
    var isIncome = false
    var category: Category
    var date: Date
    var note = ""
    var merchant = ""
    var source: Source = .hand
    /// Posten vom Bon (nur lokal).
    var items: [ReceiptItem] = []
    /// Herkunft aus einer Fixkosten-Zeile (damit sie im Monat nicht doppelt zählt).
    var fixedID: UUID?

    var signed: Decimal { isIncome ? amount : -amount }
}

struct ReceiptItem: Codable, Hashable, Sendable {
    var text: String
    var amount: Decimal
    var category: Category
}

/// Topf = Budget je Kategorie und Monat.
struct Pot: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var category: Category
    var limit: Decimal
}

/// Fixkosten oder Vertrag (von Hand, keine Bank).
struct FixedCost: Codable, Identifiable, Hashable, Sendable {
    enum Rhythm: String, Codable, CaseIterable, Sendable {
        case monthly, quarterly, halfYearly, yearly
        var months: Int {
            switch self {
            case .monthly: return 1
            case .quarterly: return 3
            case .halfYearly: return 6
            case .yearly: return 12
            }
        }
    }

    var id = UUID()
    var name: String
    var amount: Decimal
    var category: Category
    var rhythm: Rhythm = .monthly
    /// Erste Fälligkeit (Tag und Monat bestimmen alle weiteren).
    var firstDue: Date
    var isIncome = false
    /// Kündigungsfrist in Monaten (0 = keine Angabe) und Vertragsende (optional).
    var noticeMonths = 0
    var contractEnd: Date?

    /// Betrag auf einen Monat umgerechnet (Jahresvertrag 120 € → 10 €).
    var monthlyShare: Decimal { amount / Decimal(rhythm.months) }
    var yearly: Decimal { amount * Decimal(12 / rhythm.months) }

    /// Fälligkeiten im Zeitraum [start, end).
    func dues(from start: Date, to end: Date, calendar: Calendar = .current) -> [Date] {
        var result: [Date] = []
        var step = 0
        while step < 600 {
            guard let date = calendar.date(byAdding: .month, value: step * rhythm.months, to: firstDue) else { break }
            if date >= end { break }
            if date >= start { result.append(date) }
            step += 1
        }
        return result
    }

    /// Letzter Tag, an dem gekündigt werden kann (Vertragsende minus Frist).
    func noticeDeadline(calendar: Calendar = .current) -> Date? {
        guard let end = contractEnd, noticeMonths > 0 else { return nil }
        return calendar.date(byAdding: .month, value: -noticeMonths, to: end)
    }
}

/// Ein Abrechnungsmonat, der an einem frei wählbaren Tag beginnt (z. B. Gehaltstag 25.).
struct BudgetMonth: Hashable, Sendable {
    let start: Date
    let end: Date

    /// Monat, der `date` enthält, wenn Monate am Tag `startDay` (1…28) beginnen.
    init(containing date: Date, startDay: Int, calendar: Calendar = .current) {
        let day = min(max(startDay, 1), 28)
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let thisMonth = calendar.date(from: DateComponents(year: comps.year, month: comps.month, day: day)) ?? calendar.startOfDay(for: date)
        // Vor dem Starttag gehört der Tag noch zum Monat, der im Vormonat begann.
        let start = (comps.day ?? 1) < day ? (calendar.date(byAdding: .month, value: -1, to: thisMonth) ?? thisMonth) : thisMonth
        self.start = calendar.startOfDay(for: start)
        self.end = calendar.date(byAdding: .month, value: 1, to: self.start) ?? self.start
    }

    init(start: Date, end: Date) {
        self.start = start
        self.end = end
    }

    func contains(_ date: Date) -> Bool { date >= start && date < end }

    func shifted(by months: Int, calendar: Calendar = .current) -> BudgetMonth {
        let s = calendar.date(byAdding: .month, value: months, to: start) ?? start
        let e = calendar.date(byAdding: .month, value: 1, to: s) ?? s
        return BudgetMonth(start: s, end: e)
    }

    /// Alle Tage des Monats (Tagesanfang).
    func days(calendar: Calendar = .current) -> [Date] {
        var out: [Date] = []
        var d = start
        while d < end {
            out.append(d)
            d = calendar.date(byAdding: .day, value: 1, to: d) ?? end
        }
        return out
    }

    /// Verbleibende Tage inklusive heute (mindestens 1).
    func daysLeft(from now: Date, calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: now)
        guard today < end else { return 1 }
        let from = max(today, start)
        return max(1, calendar.dateComponents([.day], from: from, to: end).day ?? 1)
    }
}

/// Rechnung des Monats: die Kernzahl „Monatsrest“ und „pro Tag noch“.
struct MonthSummary: Sendable {
    /// Einnahmen des Monats (gebucht + noch fällige feste Einnahmen).
    var income: Decimal
    /// Fixkosten des Monats (alle Fälligkeiten im Monat, ob schon gebucht oder nicht).
    var fixed: Decimal
    /// Davon noch nicht fällig (kommt noch).
    var fixedOpen: Decimal
    /// Freie Ausgaben (nicht aus Fixkosten).
    var spent: Decimal
    /// Was nach Fixkosten und Ausgaben vom Monat übrig ist.
    var rest: Decimal { income - fixed - spent }
    var daysLeft: Int
    /// Wie viel pro verbleibendem Tag noch geht (nie negativ geteilt).
    var perDay: Decimal { rest > 0 ? rest / Decimal(daysLeft) : 0 }

    static func make(month: BudgetMonth, entries: [Entry], fixed: [FixedCost], now: Date, calendar: Calendar = .current) -> MonthSummary {
        let inMonth = entries.filter { month.contains($0.date) }
        var fixedTotal: Decimal = 0
        var fixedOpen: Decimal = 0
        var plannedIncome: Decimal = 0
        for cost in fixed {
            for due in cost.dues(from: month.start, to: month.end, calendar: calendar) {
                let booked = inMonth.contains { $0.fixedID == cost.id && calendar.isDate($0.date, inSameDayAs: due) }
                if cost.isIncome {
                    if !booked { plannedIncome += cost.amount }
                } else {
                    fixedTotal += cost.amount
                    if !booked && due > now { fixedOpen += cost.amount }
                }
            }
        }
        let bookedIncome = inMonth.filter(\.isIncome).reduce(Decimal(0)) { $0 + $1.amount }
        // Gebuchte Fixkosten-Zeilen zählen schon in `fixedTotal`, darum hier nur freie Ausgaben.
        let spent = inMonth.filter { !$0.isIncome && $0.fixedID == nil }.reduce(Decimal(0)) { $0 + $1.amount }
        return MonthSummary(
            income: bookedIncome + plannedIncome,
            fixed: fixedTotal,
            fixedOpen: fixedOpen,
            spent: spent,
            daysLeft: month.daysLeft(from: now, calendar: calendar)
        )
    }

    /// Ausgaben je Tag (für den Tagesstreifen), ohne Fixkosten.
    static func spendingByDay(month: BudgetMonth, entries: [Entry], calendar: Calendar = .current) -> [Date: Decimal] {
        var out: [Date: Decimal] = [:]
        for e in entries where month.contains(e.date) && !e.isIncome && e.fixedID == nil {
            out[calendar.startOfDay(for: e.date), default: 0] += e.amount
        }
        return out
    }

    /// Ausgaben je Kategorie im Monat (inklusive gebuchter Fixkosten).
    static func spendingByCategory(month: BudgetMonth, entries: [Entry]) -> [Category: Decimal] {
        var out: [Category: Decimal] = [:]
        for e in entries where month.contains(e.date) && !e.isIncome {
            out[e.category, default: 0] += e.amount
        }
        return out
    }
}

extension Decimal {
    var double: Double { NSDecimalNumber(decimal: self).doubleValue }

    /// Auf Cent runden (kaufmännisch).
    var cents: Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, 2, .plain)
        return result
    }

    /// Betrag aus Eingabe-Text („12,5“, „12.50“, „1.234,56“).
    static func parse(_ text: String) -> Decimal? {
        var t = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: " ", with: "")
        t = t.replacingOccurrences(of: "€", with: "")
        guard !t.isEmpty else { return nil }
        let hasComma = t.contains(","), hasDot = t.contains(".")
        if hasComma && hasDot {
            // Das zuletzt stehende Zeichen ist das Dezimalzeichen.
            if let c = t.lastIndex(of: ","), let d = t.lastIndex(of: "."), c > d {
                t = t.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
            } else {
                t = t.replacingOccurrences(of: ",", with: "")
            }
        } else if hasComma || hasDot {
            // Nur eine Art Trennzeichen: mehrfach („1.234.567“) oder genau drei Ziffern dahinter („2.400“, „12,846“)
            // ist ein Tausenderpunkt, sonst das Dezimalzeichen („12,5“, „3.99“).
            let sep: Character = hasComma ? "," : "."
            let parts = t.split(separator: sep, omittingEmptySubsequences: false)
            if parts.count > 2 || (parts.count == 2 && parts[1].count == 3 && !parts[0].isEmpty && parts[0] != "0") {
                t = t.replacingOccurrences(of: String(sep), with: "")
            } else {
                t = t.replacingOccurrences(of: ",", with: ".")
            }
        }
        guard let value = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")), value >= 0 else { return nil }
        return value.cents
    }
}
