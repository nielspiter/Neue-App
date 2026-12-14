import Foundation
import Observation

/// Alle Daten der App, nur auf dem Gerät (eine JSON-Datei im App-Ordner, mit Dateischutz).
@MainActor
@Observable
final class BudgetStore {
    struct Snapshot: Codable {
        var entries: [Entry] = []
        var pots: [Pot] = []
        var fixed: [FixedCost] = []
        /// Tag, an dem der Abrechnungsmonat beginnt (1 = Kalendermonat, 25 = Gehalt am 25.).
        var monthStartDay = 1
        var currency = "EUR"
        /// Bon-Fotos in diesem Kalendermonat (für die Gratis-Grenze).
        var receiptCount = 0
        var receiptMonth = ""
    }

    private(set) var data = Snapshot()
    private let url: URL
    var now: () -> Date = Date.init

    init(fileName: String = "monatsrest.json") {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        url = dir.appendingPathComponent(fileName)
        if let raw = try? Data(contentsOf: url), let snap = try? JSONDecoder().decode(Snapshot.self, from: raw) {
            data = snap
        }
    }

    // MARK: Lesen

    var entries: [Entry] { data.entries }
    var pots: [Pot] { data.pots }
    var fixed: [FixedCost] { data.fixed }
    var monthStartDay: Int { data.monthStartDay }
    var currency: String { data.currency }
    var isEmpty: Bool { data.entries.isEmpty && data.fixed.isEmpty }

    var currentMonth: BudgetMonth { BudgetMonth(containing: now(), startDay: data.monthStartDay) }

    func summary(_ month: BudgetMonth? = nil) -> MonthSummary {
        MonthSummary.make(month: month ?? currentMonth, entries: data.entries, fixed: data.fixed, now: now())
    }

    func entries(in month: BudgetMonth) -> [Entry] {
        data.entries.filter { month.contains($0.date) }.sorted { $0.date > $1.date }
    }

    /// Ausgegeben in einer Kategorie im Monat (für Töpfe).
    func spent(_ category: Category, in month: BudgetMonth? = nil) -> Decimal {
        MonthSummary.spendingByCategory(month: month ?? currentMonth, entries: data.entries)[category] ?? 0
    }

    /// Kommende Fixkosten ab heute bis Monatsende, nach Datum.
    func upcomingFixed(limit: Int = 5) -> [(cost: FixedCost, due: Date)] {
        let month = currentMonth
        let today = Calendar.current.startOfDay(for: now())
        return data.fixed.flatMap { cost in cost.dues(from: today, to: month.end).map { (cost, $0) } }
            .sorted { $0.1 < $1.1 }
            .prefix(limit)
            .map { (cost: $0.0, due: $0.1) }
    }

    /// Zuletzt genutzte Kategorien (für die schnelle Eingabe, häufigste zuerst).
    var recentCategories: [Category] {
        var counts: [Category: Int] = [:]
        for e in data.entries.suffix(60) where !e.isIncome { counts[e.category, default: 0] += 1 }
        let top = counts.sorted { $0.value > $1.value }.map(\.key)
        return Array((top + [.groceries, .eating_out, .drugstore, .transport, .household, .leisure]).uniqued().prefix(8))
    }

    // MARK: Ändern

    func add(_ entry: Entry) {
        data.entries.append(entry)
        save()
    }

    func update(_ entry: Entry) {
        guard let i = data.entries.firstIndex(where: { $0.id == entry.id }) else { return }
        data.entries[i] = entry
        save()
    }

    func delete(_ entry: Entry) {
        data.entries.removeAll { $0.id == entry.id }
        save()
    }

    func setPot(_ category: Category, limit: Decimal?) {
        data.pots.removeAll { $0.category == category }
        if let limit, limit > 0 { data.pots.append(Pot(category: category, limit: limit)) }
        save()
    }

    func upsertFixed(_ cost: FixedCost) {
        if let i = data.fixed.firstIndex(where: { $0.id == cost.id }) {
            data.fixed[i] = cost
        } else {
            data.fixed.append(cost)
        }
        save()
    }

    func deleteFixed(_ cost: FixedCost) {
        data.fixed.removeAll { $0.id == cost.id }
        data.entries.removeAll { $0.fixedID == cost.id && $0.date > now() }
        save()
    }

    func setMonthStartDay(_ day: Int) {
        data.monthStartDay = min(max(day, 1), 28)
        save()
    }

    func setCurrency(_ code: String) {
        data.currency = code
        save()
    }

    /// Zählt ein Bon-Foto; gibt die Zahl in diesem Kalendermonat zurück.
    @discardableResult
    func countReceipt() -> Int {
        let key = Self.monthKey(now())
        if data.receiptMonth != key { data.receiptMonth = key; data.receiptCount = 0 }
        data.receiptCount += 1
        save()
        return data.receiptCount
    }

    var receiptsThisMonth: Int { data.receiptMonth == Self.monthKey(now()) ? data.receiptCount : 0 }

    func eraseAll() {
        data = Snapshot()
        save()
    }

    /// CSV für den Export (Datum;Betrag;Kategorie;Geschäft;Notiz), Semikolon wie in deutschen Tabellen.
    func csv(month: BudgetMonth? = nil) -> String {
        let rows = (month.map { entries(in: $0) } ?? data.entries.sorted { $0.date > $1.date })
        let fmt = ISO8601DateFormatter()
        fmt.formatOptions = [.withFullDate]
        var out = "date;amount;currency;category;merchant;note\n"
        for e in rows {
            let fields = [fmt.string(from: e.date), "\(e.signed)", data.currency, e.category.rawValue, e.merchant, e.note]
            out += fields.map { "\"" + $0.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }.joined(separator: ";") + "\n"
        }
        return out
    }

    private func save() {
        guard let raw = try? JSONEncoder().encode(data) else { return }
        try? raw.write(to: url, options: [.atomic, .completeFileProtection])
    }

    static func monthKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)"
    }
}

extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var seen = Set<Element>()
        return filter { seen.insert($0).inserted }
    }
}
