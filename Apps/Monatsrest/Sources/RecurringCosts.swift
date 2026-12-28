import Foundation

/// Eine Abbuchung, die im Auszug regelmäßig wiederkehrt: Vorschlag für „Fix“, erst nach Antippen übernommen.
struct RecurringCost: Identifiable, Equatable, Sendable {
    var cost: FixedCost
    /// Zeilen im Auszug (Kennung) und die Fälligkeit, zu der jede gehört.
    let rows: [String: Date]
    /// Dasselbe für Buchungen, die schon in der App stehen.
    let booked: [UUID: Date]
    var isOn = false

    var id: UUID { cost.id }
    var count: Int { rows.count + booked.count }
    /// Tag im Monat, an dem abgebucht wird.
    var day: Int { cost.dueDay ?? cost.firstDue.dayNumber }
}

/// Erkennt gleiche Empfänger mit ähnlichem Betrag in festem Rhythmus. Im Zweifel kein Vorschlag.
enum RecurringFinder {
    private struct Payment {
        let date: Date
        let amount: Decimal
        let name: String
        let category: Category
        var row: String?
        var entry: UUID?
        /// Steht in der Datei, die gerade eingelesen wird.
        var inFile = true
    }

    /// So viele Tage darf eine Abbuchung neben ihrem Termin liegen (Wochenende, Feiertag).
    static let looseDays = 4
    /// Hier schwankt der Betrag bei jedem Einkauf: Nur auf den Cent gleiche Zahlungen zählen.
    private static let shopping: Set<Category> = [.groceries, .drugstore, .eating_out, .fuel]
    /// Bei Jahreszahlungen gibt es nur wenige Belege: nur, wo sie üblich sind.
    private static let yearly: Set<Category> = [.insurance, .subscriptions, .energy, .phone, .housing]

    static func find(_ suggestions: [StatementSuggestion], entries: [Entry], fixed: [FixedCost], calendar: Calendar = .current) -> [RecurringCost] {
        guard let newest = suggestions.map(\.row.date).max() else { return [] }
        let byKey = Dictionary(entries.compactMap { e in e.bankKey.map { ($0, e) } }, uniquingKeysWith: { first, _ in first })
        var groups: [String: [Payment]] = [:]
        // Empfänger, die schon zu Fixkosten gehören oder gehören könnten.
        var settled: Set<String> = []
        var used: Set<UUID> = []

        for s in suggestions where !s.isIncome {
            let key = payee(s.row.name)
            guard !key.isEmpty else { continue }
            var payment = Payment(date: s.row.date, amount: abs(s.row.amount), name: s.row.name, category: s.category)
            switch s.match {
            case .new:
                payment.row = s.id
                groups[key, default: []].append(payment)
            case .fixed, .ask:
                settled.insert(key)
            case .imported:
                guard let entry = byKey[s.id], entry.fixedID == nil else {
                    settled.insert(key)
                    continue
                }
                used.insert(entry.id)
                payment.entry = entry.id
                groups[key, default: []].append(payment)
            case .booked:
                let own = entries.first { e in
                    !used.contains(e.id) && e.bankKey == nil && e.fixedID == nil && StatementMatcher.isSame(e, s.row, calendar: calendar)
                }
                guard let own else {
                    settled.insert(key)
                    continue
                }
                used.insert(own.id)
                payment.entry = own.id
                groups[key, default: []].append(payment)
            case .maybe, .currency:
                continue
            }
        }
        // Frühere Auszüge: Wer jeden Monat eine Datei einliest, hat die Reihe schon in den Buchungen.
        for e in entries where !e.isIncome && !used.contains(e.id) {
            let key = payee(e.merchant)
            guard !key.isEmpty else { continue }
            if e.fixedID != nil {
                settled.insert(key)
            } else if e.source == .bank {
                groups[key, default: []].append(Payment(date: e.date, amount: e.amount, name: e.merchant, category: e.category, entry: e.id, inFile: false))
            }
        }

        let names = fixed.filter { !$0.isIncome }.map { payee($0.name) }.filter { $0.count >= 4 }
        var out: [RecurringCost] = []
        for (key, list) in groups where !settled.contains(key) && !names.contains(where: { key.contains($0) || $0.contains(key) }) {
            let parts = byAmount(list)
            for part in parts {
                let steady = Set(part.map(\.amount)).count == 1
                if !steady, parts.count > 1 || part.contains(where: { shopping.contains($0.category) }) { continue }
                if let cost = series(part, steady: steady, newest: newest, calendar: calendar) { out.append(cost) }
            }
        }
        return out.sorted { ($0.cost.amount, $1.cost.name) > ($1.cost.amount, $0.cost.name) }
    }

    /// Name ohne Ziffern, damit Filial- und Rechnungsnummern nicht trennen.
    private static func payee(_ name: String) -> String {
        let simple = StatementMatcher.simple(String(name.prefix(60)))
        let letters = simple.filter(\.isLetter)
        return letters.isEmpty ? simple : letters
    }

    /// Beträge, die höchstens 15 % auseinanderliegen, gehören zusammen.
    private static func byAmount(_ list: [Payment]) -> [[Payment]] {
        var out: [[Payment]] = []
        for p in list.sorted(by: { $0.amount < $1.amount }) {
            if let least = out.last?.first?.amount, p.amount * 100 <= least * 115 {
                out[out.count - 1].append(p)
            } else {
                out.append([p])
            }
        }
        return out
    }

    /// Eine lückenlose Reihe: Jede Zahlung liegt nah an genau ihrer Fälligkeit, und die Reihe läuft noch.
    private static func series(_ part: [Payment], steady: Bool, newest: Date, calendar: Calendar) -> RecurringCost? {
        let list = part.sorted { $0.date < $1.date }
        guard list.contains(where: \.inFile), let first = list.first, let last = list.last else { return nil }
        for rhythm in FixedCost.Rhythm.allCases {
            if rhythm == .yearly {
                guard steady, list.count >= 2, yearly.contains(last.category) else { continue }
            } else {
                guard list.count >= 3 else { continue }
            }
            guard let next = calendar.date(byAdding: .month, value: rhythm.months, to: last.date),
                  let latest = calendar.date(byAdding: .day, value: 10, to: next), latest >= newest,
                  var cost = dates(list.map(\.date), rhythm: rhythm, first: first.date, calendar: calendar) else { continue }
            cost.name = String(last.name.prefix(60)).trimmed
            cost.amount = last.amount
            cost.category = last.category
            var rows: [String: Date] = [:]
            var booked: [UUID: Date] = [:]
            for (i, p) in list.enumerated() {
                guard let due = cost.due(i, calendar: calendar) else { return nil }
                if let row = p.row { rows[row] = due }
                if let entry = p.entry { booked[entry] = due }
            }
            return RecurringCost(cost: cost, rows: rows, booked: booked)
        }
        return nil
    }

    /// Fälligkeiten, zu denen alle Zahlungen passen: der Tag, der am häufigsten genau stimmt.
    private static func dates(_ days: [Date], rhythm: FixedCost.Rhythm, first: Date, calendar: Calendar) -> FixedCost? {
        let start = calendar.dateComponents([.year, .month], from: first)
        let length = calendar.range(of: .day, in: .month, for: first)?.count ?? 28
        var best: (cost: FixedCost, missed: Int, off: Int)?
        for day in Set(days.map { calendar.component(.day, from: $0) }).sorted() {
            let parts = DateComponents(year: start.year, month: start.month, day: min(day, length), hour: 12)
            guard let due = calendar.date(from: parts) else { continue }
            var cost = FixedCost(name: "", amount: 0, category: .other, rhythm: rhythm, firstDue: due)
            if day > length { cost.dueDay = day }
            var gaps: [Int] = []
            for (i, paid) in days.enumerated() {
                guard let planned = cost.due(i, calendar: calendar) else { break }
                gaps.append(abs(calendar.dateComponents([.day], from: calendar.startOfDay(for: planned), to: calendar.startOfDay(for: paid)).day ?? 99))
            }
            guard gaps.count == days.count, gaps.allSatisfy({ $0 <= looseDays }) else { continue }
            let missed = gaps.filter { $0 > 0 }.count, off = gaps.reduce(0, +)
            if let old = best, (old.missed, old.off) <= (missed, off) { continue }
            best = (cost: cost, missed: missed, off: off)
        }
        return best?.cost
    }
}
