import Foundation
import Observation
import PhotoCore

/// Alle Daten der App, nur auf dem Gerät (eine JSON-Datei im App-Ordner, mit Dateischutz).
@MainActor
@Observable
final class BudgetStore {
    struct Snapshot: Codable, Equatable {
        var entries: [Entry] = []
        var pots: [Pot] = []
        var fixed: [FixedCost] = []
        /// Tag, an dem der Abrechnungsmonat beginnt (1 = Kalendermonat, 25 = Gehalt am 25.).
        var monthStartDay = 1
        var currency = "EUR"
        /// Bon-Fotos in diesem Kalendermonat (für die Gratis-Grenze).
        var receiptCount = 0
        var receiptMonth = ""
        /// Selbst angelegte Kategorien, in der Reihenfolge des Anlegens.
        var ownCategories: [Category] = []

        init() {}

        /// Fehlende Felder nehmen ihren Startwert: Dateien älterer und neuerer Fassungen bleiben lesbar.
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            entries = try c.decodeIfPresent([Entry].self, forKey: .entries) ?? []
            pots = try c.decodeIfPresent([Pot].self, forKey: .pots) ?? []
            fixed = try c.decodeIfPresent([FixedCost].self, forKey: .fixed) ?? []
            monthStartDay = try c.decodeIfPresent(Int.self, forKey: .monthStartDay) ?? 1
            currency = try c.decodeIfPresent(String.self, forKey: .currency) ?? "EUR"
            receiptCount = try c.decodeIfPresent(Int.self, forKey: .receiptCount) ?? 0
            receiptMonth = try c.decodeIfPresent(String.self, forKey: .receiptMonth) ?? ""
            ownCategories = try c.decodeIfPresent([Category].self, forKey: .ownCategories) ?? []
        }
    }

    enum Loaded {
        case fresh, ok
        /// Datei da, aber noch verschlossen (iPhone gerade erst eingeschaltet): nichts überschreiben, später neu lesen.
        case locked
        /// Datei nicht lesbar: liegt daneben als `….defekt`, die App beginnt leer und sagt es.
        case damaged
    }

    private(set) var data = Snapshot()
    private(set) var loaded: Loaded = .fresh
    /// Zählt hoch, wenn ein neuer Tag beginnt oder Uhr und Zeitzone wechseln; alle Seiten lesen `today` und zeichnen neu.
    private(set) var dayMark = 0
    let url: URL
    let photos: ReceiptPhotos
    @ObservationIgnored var now: () -> Date = { MRClock.now }

    init(fileName: String = "monatsrest.json") {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        url = dir.appendingPathComponent(fileName)
        photos = ReceiptPhotos(folder: dir.appendingPathComponent("bons-" + (fileName as NSString).deletingPathExtension))
        read()
    }

    private func read() {
        guard FileManager.default.fileExists(atPath: url.path) else {
            loaded = .fresh
            return
        }
        guard let raw = try? Data(contentsOf: url) else {
            loaded = .locked
            return
        }
        guard let snap = try? JSONDecoder().decode(Snapshot.self, from: raw) else {
            // Nie überschreiben, was vielleicht noch zu retten ist.
            let copy = url.appendingPathExtension("defekt")
            try? FileManager.default.removeItem(at: copy)
            try? FileManager.default.moveItem(at: url, to: copy)
            loaded = .damaged
            return
        }
        data = snap
        data.fixed = snap.fixed.map { $0.atNoon() }
        loaded = .ok
    }

    /// Beim Zurückkommen, um Mitternacht, bei neuer Uhrzeit oder Zeitzone.
    func refreshDay() {
        if loaded == .locked { read() }
        dayMark += 1
    }

    // MARK: Lesen

    /// Das „Jetzt“, mit dem alle Seiten rechnen.
    var today: Date {
        _ = dayMark
        return now()
    }

    var entries: [Entry] { data.entries }
    var pots: [Pot] { data.pots }
    var fixed: [FixedCost] { data.fixed }
    var monthStartDay: Int { data.monthStartDay }
    var currency: String { data.currency }
    var isEmpty: Bool { data.entries.isEmpty && data.fixed.isEmpty }
    var ownCategories: [Category] { data.ownCategories }
    /// Alles, was sich für eine Ausgabe wählen lässt: eigene zuerst, dann die festen.
    var spendingCategories: [Category] { data.ownCategories + Category.spending }

    var currentMonth: BudgetMonth { BudgetMonth(containing: today, startDay: data.monthStartDay) }

    func summary(_ month: BudgetMonth? = nil) -> MonthSummary {
        MonthSummary.make(month: month ?? currentMonth, entries: data.entries, fixed: data.fixed, now: today)
    }

    func ramp(_ month: BudgetMonth? = nil) -> MonthRamp {
        MonthRamp.make(month: month ?? currentMonth, entries: data.entries, fixed: data.fixed, now: today)
    }

    func comparison(_ month: BudgetMonth) -> MonthComparison {
        MonthComparison.make(month: month, entries: data.entries, fixed: data.fixed, now: today)
    }

    func entries(in month: BudgetMonth) -> [Entry] {
        data.entries.filter { month.contains($0.date) }.sorted { $0.date > $1.date }
    }

    /// Ausgegeben in einer Kategorie im Monat (für Töpfe).
    func spent(_ category: Category, in month: BudgetMonth? = nil) -> Decimal {
        MonthSummary.spendingByCategory(month: month ?? currentMonth, entries: data.entries)[category] ?? 0
    }

    /// Zuletzt genutzte Kategorien, häufigste zuerst. Bei Gleichstand die mit Topf, dann fest nach Namen, damit die Knöpfe nicht springen.
    private var usedCategories: [Category] {
        var counts: [Category: Int] = [:]
        for e in data.entries.suffix(60) where !e.isIncome && e.fixedID == nil { counts[e.category, default: 0] += 1 }
        let pots = Set(data.pots.map(\.category))
        return counts.sorted { a, b in
            if a.value != b.value { return a.value > b.value }
            if pots.contains(a.key) != pots.contains(b.key) { return pots.contains(a.key) }
            return a.key.rawValue < b.key.rawValue
        }
        .map(\.key)
    }

    /// Häufige Kategorien für den Anfang.
    private static let commonCategories: [Category] = [.groceries, .eating_out, .drugstore, .transport, .household, .leisure]

    /// Vorschläge für den nächsten Topf: genutzte zuerst, dann häufige.
    var recentCategories: [Category] { Array((usedCategories + Self.commonCategories).uniqued().prefix(8)) }

    /// Reihenfolge beim Tippen: genutzte, dann alle mit Topf, erst danach nie benutzte Vorschläge und der Rest.
    var padCategories: [Category] {
        (Array(usedCategories.prefix(8)) + data.pots.map(\.category) + data.ownCategories + Self.commonCategories + Category.spending).uniqued()
    }

    // MARK: Ändern

    func add(_ entry: Entry) { add([entry]) }

    func add(_ list: [Entry]) {
        data.entries.append(contentsOf: list)
        save()
    }

    func update(_ entry: Entry) {
        guard let i = data.entries.firstIndex(where: { $0.id == entry.id }) else { return }
        data.entries[i] = entry
        save()
    }

    func delete(_ entry: Entry) { delete([entry]) }

    func delete(_ list: [Entry]) {
        let ids = Set(list.map(\.id))
        data.entries.removeAll { ids.contains($0.id) }
        save()
    }

    func setPot(_ category: Category, limit: Decimal?) {
        if let limit, limit > 0 {
            if let i = data.pots.firstIndex(where: { $0.category == category }) {
                data.pots[i].limit = limit
            } else {
                data.pots.append(Pot(category: category, limit: limit))
            }
        } else {
            data.pots.removeAll { $0.category == category }
        }
        save()
    }

    /// Gibt es den Namen schon, bei den festen oder den eigenen Kategorien?
    func isTaken(_ name: String, except old: Category? = nil) -> Bool {
        let wanted = name.trimmed.lowercased()
        return Category.allCases.contains { $0.title.lowercased() == wanted }
            || data.ownCategories.contains { $0 != old && $0.own?.name.lowercased() == wanted }
    }

    /// Legt eine eigene Kategorie an oder ändert `old`; Buchungen, Töpfe und Fixkosten gehen mit. `nil`: Name fehlt oder ist vergeben.
    @discardableResult
    func saveCategory(name: String, sign: String, replacing old: Category? = nil) -> Category? {
        guard let new = Category.own(name: name, sign: sign), !isTaken(new.own?.name ?? "", except: old) else { return nil }
        if let old, let i = data.ownCategories.firstIndex(of: old) {
            data.ownCategories[i] = new
            swap(old, for: new)
        } else {
            data.ownCategories.append(new)
        }
        save()
        return new
    }

    /// Buchungen und Fixkosten bleiben und stehen danach unter „Sonstiges“; der Topf fällt weg.
    func deleteCategory(_ category: Category) {
        guard category.own != nil else { return }
        data.ownCategories.removeAll { $0 == category }
        data.pots.removeAll { $0.category == category }
        swap(category, for: .other)
        save()
    }

    private func swap(_ old: Category, for new: Category) {
        for i in data.entries.indices {
            if data.entries[i].category == old { data.entries[i].category = new }
            for k in data.entries[i].items.indices where data.entries[i].items[k].category == old { data.entries[i].items[k].category = new }
        }
        for i in data.pots.indices where data.pots[i].category == old { data.pots[i].category = new }
        for i in data.fixed.indices where data.fixed[i].category == old { data.fixed[i].category = new }
    }

    func upsertFixed(_ cost: FixedCost) {
        let cost = cost.atNoon()
        if let i = data.fixed.firstIndex(where: { $0.id == cost.id }) {
            rebook(from: data.fixed[i], to: cost)
            data.fixed[i] = cost
        } else {
            data.fixed.append(cost)
        }
        save()
    }

    /// Termin geändert: Schon bezahlte Monate bleiben ihrer Fälligkeit zugeordnet.
    private func rebook(from old: FixedCost, to new: FixedCost) {
        guard old.rhythm == new.rhythm,
              old.dueDay != new.dueDay || !Calendar.current.isDate(old.firstDue, inSameDayAs: new.firstDue) else { return }
        for i in data.entries.indices where data.entries[i].fixedID == old.id {
            let day = data.entries[i].fixedDue ?? data.entries[i].date
            if let step = old.step(of: day), let due = new.due(step) { data.entries[i].fixedDue = due }
        }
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

    var receiptsThisMonth: Int { data.receiptMonth == Self.monthKey(today) ? data.receiptCount : 0 }

    func eraseAll() {
        data = Snapshot()
        photos.removeAll()
        try? FileManager.default.removeItem(at: url.appendingPathExtension("defekt"))
        loaded = .ok
        save()
    }

    /// Bon-Fotos ohne Buchung entfernen (beim Start, damit „Rückgängig“ vorher noch alles zurückholt).
    func removeOrphanPhotos() {
        guard loaded != .locked else { return }
        photos.keepOnly(Set(data.entries.compactMap(\.photo)))
    }

    // MARK: Sicherung

    func replaceAll(with snapshot: Snapshot) {
        let count = receiptsThisMonth
        data = snapshot
        data.fixed = snapshot.fixed.map { $0.atNoon() }
        // Eine alte Sicherung schenkt keine neuen Gratis-Bons.
        if receiptsThisMonth < count {
            data.receiptMonth = Self.monthKey(now())
            data.receiptCount = count
        }
        save()
    }

    private func save() {
        guard loaded != .locked, let raw = try? JSONEncoder().encode(data) else { return }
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
