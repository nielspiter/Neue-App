import Foundation

/// Feste Kategorien (gleiche Schlüssel wie das Proxy-Rezept `receipt`), Anzeige über `T("cat.<raw>")`, und eigene.
/// Eine eigene trägt Zeichen und Namen im Schlüssel („own|♪|Musik“): So steht sie in Buchungen, Töpfen und Sicherung immer vollständig da.
struct Category: RawRepresentable, Codable, Hashable, Identifiable, Sendable {
    let rawValue: String

    private init(_ raw: String) { rawValue = raw }

    static let groceries = Category("groceries"), drugstore = Category("drugstore"), eating_out = Category("eating_out")
    static let transport = Category("transport"), fuel = Category("fuel"), household = Category("household")
    static let clothing = Category("clothing"), health = Category("health"), leisure = Category("leisure")
    static let kids = Category("kids"), pets = Category("pets"), electronics = Category("electronics")
    static let gifts = Category("gifts"), housing = Category("housing"), energy = Category("energy")
    static let phone = Category("phone"), insurance = Category("insurance"), subscriptions = Category("subscriptions")
    static let savings = Category("savings"), income = Category("income"), other = Category("other")

    /// Alle festen Kategorien; die eigenen kennt `BudgetStore.ownCategories`.
    static let allCases: [Category] = [
        .groceries, .drugstore, .eating_out, .transport, .fuel, .household, .clothing, .health, .leisure, .kids, .pets, .electronics,
        .gifts, .housing, .energy, .phone, .insurance, .subscriptions, .savings, .income, .other
    ]
    private static let known = Set(allCases.map(\.rawValue))

    init?(rawValue: String) {
        guard Self.known.contains(rawValue) || Self.parts(rawValue) != nil else { return nil }
        self.init(rawValue)
    }

    // In der Datei steht nur der Schlüssel, wie bisher.
    init(from decoder: Decoder) throws {
        let box = try decoder.singleValueContainer()
        let raw = try box.decode(String.self)
        // Eine unbekannte Kategorie nimmt keine Buchung mit: Der Betrag bleibt und steht unter „Sonstiges“.
        if Category(rawValue: raw) == nil { DecodeLoss.note(in: decoder) }
        self = Category(rawValue: raw) ?? .other
    }

    func encode(to encoder: Encoder) throws {
        var box = encoder.singleValueContainer()
        try box.encode(rawValue)
    }

    var id: String { rawValue }

    // MARK: Eigene

    /// Zeichen zur Auswahl, einfarbig wie die Schrift (keine Emojis).
    static let signs = ["♪", "♥\u{FE0E}", "★", "✎", "✂\u{FE0E}", "✈\u{FE0E}", "☀\u{FE0E}", "☂\u{FE0E}", "⚑", "⌂", "♣\u{FE0E}", "♦\u{FE0E}", "●", "▲", "■"]
    static let longestName = 24

    /// `nil` ohne sichtbaren Namen. Angenommen wird nur, was sich aus der Datei auch wieder lesen lässt.
    static func own(name: String, sign: String = "") -> Category? {
        // Akzent ohne Buchstabe oder unsichtbarer Verbinder am Anfang hängt sich sonst an das Trennzeichen davor.
        let visible = String(String.UnicodeScalarView(name.unicodeScalars.drop { $0.properties.isWhitespace || isAttached($0) }))
        let clean = String(visible.split(whereSeparator: \.isWhitespace).joined(separator: " ").prefix(longestName)).trimmed
        guard !clean.isEmpty else { return nil }
        let mark = String(sign.filter { !$0.unicodeScalars.contains("|") }.prefix(1))
        return Category(rawValue: "own|" + mark + "|" + clean)
    }

    private static func isAttached(_ scalar: Unicode.Scalar) -> Bool {
        scalar.properties.isGraphemeExtend || [.format, .control, .spacingMark].contains(scalar.properties.generalCategory)
    }

    /// Zeichen und Name einer eigenen Kategorie; `nil` bei den festen.
    var own: (sign: String, name: String)? { Self.parts(rawValue) }

    private static func parts(_ raw: String) -> (sign: String, name: String)? {
        // Getrennt wird nach einzelnen Unicode-Zeichen: Ein Akzent am Anfang des Namens verschmilzt sonst mit dem „|“.
        let list = raw.unicodeScalars.split(separator: "|", maxSplits: 2, omittingEmptySubsequences: false)
            .map { String(String.UnicodeScalarView($0)) }
        guard list.count == 3, list[0] == "own", !list[2].isEmpty else { return nil }
        return (sign: list[1], name: list[2])
    }

    /// Kategorien für Ausgaben (ohne Einnahme).
    static var spending: [Category] { allCases.filter { $0 != .income } }

    /// Kategorien, die typischerweise Fixkosten sind.
    static var fixed: [Category] { [.housing, .energy, .phone, .insurance, .subscriptions, .transport, .savings, .other] }

    init(receipt raw: String) {
        self = Self.known.contains(raw) ? Category(raw) : .other
    }
}

/// Zählt beim Lesen einer Datei, was sich nicht lesen ließ. Ein einzelner kaputter Eintrag fällt weg, alle anderen bleiben.
final class DecodeLoss: @unchecked Sendable {
    static let key = CodingUserInfoKey(rawValue: "quedo.loss")!
    private(set) var count = 0

    static func note(in decoder: Decoder) { (decoder.userInfo[key] as? DecodeLoss)?.count += 1 }
}

/// Ein Eintrag einer Liste, der fehlen darf, ohne die Liste mitzureißen.
struct Lossy<Value: Decodable>: Decodable {
    let value: Value?

    init(from decoder: Decoder) throws {
        value = try? Value(from: decoder)
        if value == nil { DecodeLoss.note(in: decoder) }
    }
}

/// Eine Buchung: Ausgabe (negativ wirksam) oder Einnahme.
struct Entry: Codable, Identifiable, Hashable, Sendable {
    enum Source: String, Codable, Sendable { case hand, receipt, fixed, bank }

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
    // Neue Felder sind freiwillig (`nil`), damit ältere Dateien lesbar bleiben.
    /// Fälligkeit der Fixkosten, zu der diese Buchung gehört; `nil` = am Tag der Buchung.
    var fixedDue: Date?
    /// Dateiname des Bon-Fotos (`ReceiptPhotos`), nur auf diesem iPhone.
    var photo: String?
    /// Fingerabdruck der Zeile aus dem Kontoauszug, erkennt schon übernommene Umsätze.
    var bankKey: String?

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
    /// Läuft der Vertrag nach dem Ende weiter, wenn niemand kündigt? `nil` (ältere Daten) = ja, wenn es eine Frist gibt.
    var renews: Bool?
    /// Gewünschter Tag im Monat, wenn die erste Fälligkeit in einem kürzeren Monat liegt (31. bei Beginn im Februar).
    var dueDay: Int?

    var renewsItself: Bool { renews ?? (noticeMonths > 0) }

    /// Betrag auf einen Monat umgerechnet (Jahresvertrag 120 € → 10 €).
    var monthlyShare: Decimal { amount / Decimal(rhythm.months) }
    var yearly: Decimal { amount * Decimal(12 / rhythm.months) }

    /// Fälligkeiten im Zeitraum [start, end). Ein Vertrag, der sich nicht verlängert, endet mit `contractEnd`.
    func dues(from start: Date, to end: Date, calendar: Calendar = .app) -> [Date] {
        var result: [Date] = []
        let lastDay: Date? = renewsItself ? nil : contractEnd.map { calendar.startOfDay(for: $0) }
        // Alte Fälligkeiten überspringen, statt sie einzeln durchzugehen.
        let passed = calendar.dateComponents([.month], from: firstDue, to: start).month ?? 0
        var step = max(0, passed / rhythm.months - 1)
        while step < 1200 {
            guard let date = due(step, calendar: calendar) else { break }
            if date >= end { break }
            if let lastDay, calendar.startOfDay(for: date) > lastDay { break }
            if date >= start { result.append(date) }
            step += 1
        }
        return result
    }

    /// Nächste Fälligkeit ab dem Tag `day`; `nil`, wenn der Vertrag vorher endet.
    func nextDue(from day: Date, calendar: Calendar = .app) -> Date? {
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .month, value: rhythm.months + 1, to: max(start, firstDue)) else { return nil }
        return dues(from: start, to: end, calendar: calendar).first
    }

    /// Fälligkeit Nummer `step` ab der ersten.
    func due(_ step: Int, calendar: Calendar = .app) -> Date? {
        guard let date = calendar.date(byAdding: .month, value: step * rhythm.months, to: firstDue) else { return nil }
        guard let dueDay, let days = calendar.range(of: .day, in: .month, for: date) else { return date }
        var parts = calendar.dateComponents([.year, .month, .hour, .minute], from: date)
        parts.day = min(dueDay, days.count)
        return calendar.date(from: parts) ?? date
    }

    /// Die wievielte Fälligkeit liegt an diesem Tag?
    func step(of day: Date, calendar: Calendar = .app) -> Int? {
        (0..<1200).first { step in
            guard let date = due(step, calendar: calendar) else { return false }
            return calendar.isDate(date, inSameDayAs: day)
        }
    }

    /// Verschiebt die nächste Fälligkeit von `old` auf `next`; frühere Monate rücken mit, keiner fällt weg.
    func moved(from old: Date, to next: Date, calendar: Calendar = .app) -> FixedCost {
        var out = self
        let steps = step(of: old, calendar: calendar) ?? 0
        out.firstDue = calendar.date(byAdding: .month, value: -steps * rhythm.months, to: next) ?? next
        // Vom 28. auf den 31. verschoben: In kurzen Monaten gilt der letzte Tag, danach wieder der 31.
        let day = calendar.component(.day, from: next)
        out.dueDay = calendar.component(.day, from: out.firstDue) == day ? nil : day
        return out
    }

    /// Neuer Rhythmus: die nächste Zahlung, wie sie dann wirklich fällt. Steht in der Zeile und gilt als Ausgang, wenn jemand sie verschiebt.
    func changed(to rhythm: Rhythm, today: Date, calendar: Calendar = .app) -> (cost: FixedCost, next: Date) {
        var out = self
        out.rhythm = rhythm
        return (cost: out, next: out.nextDue(from: today, calendar: calendar) ?? out.firstDue)
    }

    /// Letzter Tag, an dem gekündigt werden kann (Vertragsende minus Frist).
    func noticeDeadline(calendar: Calendar = .app) -> Date? {
        guard let end = contractEnd, noticeMonths > 0 else { return nil }
        return calendar.date(byAdding: .month, value: -noticeMonths, to: end)
    }

    /// Frist, die noch läuft: der letzte Tag selbst zählt mit. Gekündigte Verträge haben keine mehr.
    func openNotice(now: Date, calendar: Calendar = .app) -> Date? {
        guard !isIncome, renewsItself, let day = noticeDeadline(calendar: calendar) else { return nil }
        return calendar.startOfDay(for: day) >= calendar.startOfDay(for: now) ? day : nil
    }

    /// Der Vertrag ist über sein Ende hinaus weitergelaufen: Ohne neues Ende käme keine Erinnerung mehr.
    func needsNewEnd(now: Date, calendar: Calendar = .app) -> Bool {
        guard !isIncome, renewsItself, noticeMonths > 0, let end = contractEnd else { return false }
        return calendar.startOfDay(for: end) < calendar.startOfDay(for: now)
    }

    /// Fälligkeit und Vertragsende auf mittags legen: So bleibt der Tag auch in einer anderen Zeitzone derselbe.
    func atNoon(calendar: Calendar = .app) -> FixedCost {
        var out = self
        out.firstDue = firstDue.noon(calendar)
        out.contractEnd = contractEnd?.noon(calendar)
        return out
    }
}

extension Date {
    func noon(_ calendar: Calendar = .app) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: self) ?? self
    }
}

/// Ordnet gebuchte Fixkosten ihren Fälligkeiten zu, damit nichts doppelt und nichts gar nicht zählt.
/// Buchungen ohne passende Fälligkeit (Fixkosten gelöscht, zweimal gebucht) zählen als normale Ausgabe.
struct FixedBook {
    private struct Key: Hashable {
        let cost: UUID
        let day: Date
    }

    private var byDue: [Key: Entry] = [:]
    private var matched: Set<UUID> = []
    private let calendar: Calendar

    init(entries: [Entry], fixed: [FixedCost], calendar: Calendar = .app) {
        self.calendar = calendar
        let costs = Dictionary(fixed.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var open: [(entry: Entry, cost: FixedCost, day: Date)] = []
        for entry in entries {
            guard let id = entry.fixedID, let cost = costs[id] else { continue }
            let day = calendar.startOfDay(for: entry.fixedDue ?? entry.date)
            let next = calendar.date(byAdding: .day, value: 1, to: day) ?? day
            let key = Key(cost: id, day: day)
            if byDue[key] == nil, !cost.dues(from: day, to: next, calendar: calendar).isEmpty {
                byDue[key] = entry
                matched.insert(entry.id)
            } else {
                open.append((entry: entry, cost: cost, day: day))
            }
        }
        // Termin später verschoben: die nächste freie Fälligkeit im Umkreis von 15 Tagen.
        for item in open {
            guard let from = calendar.date(byAdding: .day, value: -15, to: item.day),
                  let to = calendar.date(byAdding: .day, value: 16, to: item.day) else { continue }
            let nearest = item.cost.dues(from: from, to: to, calendar: calendar)
                .map { calendar.startOfDay(for: $0) }
                .filter { byDue[Key(cost: item.cost.id, day: $0)] == nil }
                .min { abs($0.timeIntervalSince(item.day)) < abs($1.timeIntervalSince(item.day)) }
            guard let near = nearest else { continue }
            byDue[Key(cost: item.cost.id, day: near)] = item.entry
            matched.insert(item.entry.id)
        }
    }

    func entry(for cost: FixedCost, due: Date) -> Entry? {
        byDue[Key(cost: cost.id, day: calendar.startOfDay(for: due))]
    }

    func isFixed(_ entry: Entry) -> Bool { matched.contains(entry.id) }
}

/// Ein Abrechnungsmonat, der an einem frei wählbaren Tag beginnt (z. B. Gehaltstag 25.).
struct BudgetMonth: Hashable, Sendable {
    let start: Date
    let end: Date

    /// Monat, der `date` enthält, wenn Monate am Tag `startDay` (1…28) beginnen.
    init(containing date: Date, startDay: Int, calendar: Calendar = .app) {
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

    /// Der Kalendertag `day` (1…28) innerhalb dieses Monats, mittags.
    func date(day: Int, calendar: Calendar = .app) -> Date {
        let wanted = min(max(day, 1), 28)
        let hit = days(calendar: calendar).first { calendar.component(.day, from: $0) == wanted } ?? start
        return hit.noon(calendar)
    }

    func shifted(by months: Int, calendar: Calendar = .app) -> BudgetMonth {
        let s = calendar.date(byAdding: .month, value: months, to: start) ?? start
        let e = calendar.date(byAdding: .month, value: 1, to: s) ?? s
        return BudgetMonth(start: s, end: e)
    }

    /// Alle Tage des Monats (Tagesanfang).
    func days(calendar: Calendar = .app) -> [Date] {
        var out: [Date] = []
        var d = start
        while d < end {
            out.append(d)
            d = calendar.date(byAdding: .day, value: 1, to: d) ?? end
        }
        return out
    }

    /// Verbleibende Tage inklusive heute (mindestens 1).
    func daysLeft(from now: Date, calendar: Calendar = .app) -> Int {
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

    static func make(month: BudgetMonth, entries: [Entry], fixed: [FixedCost], now: Date, calendar: Calendar = .app) -> MonthSummary {
        let book = FixedBook(entries: entries, fixed: fixed, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        var income: Decimal = 0
        var fixedTotal: Decimal = 0
        var fixedOpen: Decimal = 0
        for cost in fixed {
            for due in cost.dues(from: month.start, to: month.end, calendar: calendar) {
                let booked = book.entry(for: cost, due: due)
                let amount = booked?.amount ?? cost.amount
                if cost.isIncome {
                    income += amount
                } else {
                    fixedTotal += amount
                    if booked == nil, calendar.startOfDay(for: due) > today { fixedOpen += amount }
                }
            }
        }
        var spent: Decimal = 0
        for entry in entries where month.contains(entry.date) && !book.isFixed(entry) {
            if entry.isIncome { income += entry.amount } else { spent += entry.amount }
        }
        return MonthSummary(income: income, fixed: fixedTotal, fixedOpen: fixedOpen, spent: spent,
                            daysLeft: month.daysLeft(from: now, calendar: calendar))
    }

    /// Ausgaben je Kategorie im Monat (inklusive gebuchter Fixkosten), für die Töpfe.
    static func spendingByCategory(month: BudgetMonth, entries: [Entry]) -> [Category: Decimal] {
        var out: [Category: Decimal] = [:]
        for e in entries where month.contains(e.date) && !e.isIncome {
            out[e.category, default: 0] += e.amount
        }
        return out
    }
}

/// Die Monatsrampe: wie viel an jedem Tag noch vom Monat da war. Beginnt mit allem, was nach den Fixkosten bleibt.
struct MonthRamp: Equatable, Sendable {
    let days: [Date]
    /// Einnahmen minus Fixkosten.
    let start: Decimal
    /// Rest am Ende jedes Tages, vom ersten Tag bis heute (bei vergangenen Monaten bis zum letzten).
    let rest: [Decimal]

    var todayIndex: Int { max(0, rest.count - 1) }

    /// Offene Punkte nach heute: je Tag, der noch bleibt, einer an seinem Ende. Keiner im Minus und am letzten Tag.
    var stepsAhead: Int {
        guard let today = rest.last, today > 0, todayIndex < days.count - 1 else { return 0 }
        return days.count - todayIndex
    }

    /// Stand an der Stelle `pick`: bis heute der Rest am Ende des Tages, danach der geplante am Ende jedes Tages, der noch bleibt.
    func value(_ pick: Int) -> Decimal? {
        if rest.indices.contains(pick) { return rest[pick] }
        let step = pick - todayIndex
        guard let today = rest.last, step >= 1, step <= stepsAhead else { return nil }
        return today * Decimal(stepsAhead - step) / Decimal(stepsAhead)
    }

    /// Der Tag zu `value(_:)`. Der erste Punkt nach heute ist das Ende von heute.
    func day(_ pick: Int) -> Date? {
        guard value(pick) != nil else { return nil }
        let index = pick > todayIndex ? pick - 1 : pick
        return days.indices.contains(index) ? days[index] : nil
    }

    /// Stelle der Linie, an der eine Buchung dieses Tages zählt. Vorgebuchtes zählt sofort, wie in der großen Zahl.
    func slot(of date: Date, calendar: Calendar = .app) -> Int {
        Self.slot(of: date, days: days, last: todayIndex, calendar: calendar)
    }

    private static func slot(of date: Date, days: [Date], last: Int, calendar: Calendar) -> Int {
        let day = calendar.startOfDay(for: date)
        return min(last, (days.lastIndex { $0 <= day }) ?? 0)
    }

    /// Gleichmäßiger Verbrauch: Rest, der am Ende von Tag `index` noch da wäre.
    func planned(_ index: Int) -> Double {
        guard !days.isEmpty else { return 0 }
        return max(0, start.double) * (1 - Double(index + 1) / Double(days.count))
    }

    static func make(month: BudgetMonth, entries: [Entry], fixed: [FixedCost], now: Date, calendar: Calendar = .app) -> MonthRamp {
        let summary = MonthSummary.make(month: month, entries: entries, fixed: fixed, now: now, calendar: calendar)
        let book = FixedBook(entries: entries, fixed: fixed, calendar: calendar)
        let days = month.days(calendar: calendar)
        let today = calendar.startOfDay(for: now)
        let last = max(0, (days.lastIndex { $0 <= today }) ?? 0)
        var change = [Decimal](repeating: 0, count: last + 1)
        var total: Decimal = 0
        for entry in entries where month.contains(entry.date) && !book.isFixed(entry) {
            change[slot(of: entry.date, days: days, last: last, calendar: calendar)] += entry.signed
            total += entry.signed
        }
        var running = summary.rest - total
        let start = running
        let rest = change.map { step -> Decimal in
            running += step
            return running
        }
        return MonthRamp(days: days, start: start, rest: rest)
    }
}

/// Vergleich mit dem Vormonat je Kategorie, ohne Fixkosten. Der laufende Monat wird nur bis zum gleichen Tag verglichen.
struct MonthComparison: Equatable, Sendable {
    struct Row: Equatable, Identifiable, Sendable {
        let category: Category
        let now: Decimal
        let before: Decimal
        var id: Category { category }
        var difference: Decimal { now - before }
    }

    /// Beide Monate Tag für Tag: was bis zum Ende jedes Tages ausgegeben war, gezählt wie oben, ohne Fixkosten.
    struct Curve: Equatable, Sendable {
        /// Vom ersten Tag bis zum letzten verglichenen.
        let now: [Decimal]
        /// Der ganze Vormonat.
        let before: [Decimal]
        /// Tage des längeren Monats.
        let days: Int
        /// Wievielter Tag verglichen wird: heute, bei ganzen Monaten der letzte.
        let mark: Int

        /// Stand nach `day` Tagen; ein kürzerer Monat behält seinen letzten Stand.
        static func spent(_ list: [Decimal], after day: Int) -> Decimal {
            day < 1 ? 0 : list.isEmpty ? 0 : list[min(day, list.count) - 1]
        }

        /// Abstand der Linien am verglichenen Tag: genau der Unterschied im Satz.
        var gap: Decimal { Self.spent(now, after: mark) - Self.spent(before, after: mark) }
    }

    let rows: [Row]
    let curve: Curve
    /// Letzter verglichener Tag; `nil` = ganze Monate.
    let through: Date?
    /// Gibt es im Vormonat überhaupt eine Buchung?
    let hasBefore: Bool

    var now: Decimal { rows.reduce(0) { $0 + $1.now } }
    var before: Decimal { rows.reduce(0) { $0 + $1.before } }

    static func make(month: BudgetMonth, entries: [Entry], fixed: [FixedCost], now: Date, calendar: Calendar = .app) -> MonthComparison {
        let book = FixedBook(entries: entries, fixed: fixed, calendar: calendar)
        let previous = month.shifted(by: -1, calendar: calendar)
        let running = month.contains(now)
        var cut = month.end
        var cutBefore = previous.end
        if running {
            let today = calendar.startOfDay(for: now)
            let passed = (calendar.dateComponents([.day], from: month.start, to: today).day ?? 0) + 1
            cut = calendar.date(byAdding: .day, value: passed, to: month.start) ?? month.end
            // Kurzer Vormonat (Februar): höchstens bis zu seinem Ende.
            cutBefore = min(previous.end, calendar.date(byAdding: .day, value: passed, to: previous.start) ?? previous.end)
        }
        func sums(_ from: Date, _ to: Date) -> [Category: Decimal] {
            var out: [Category: Decimal] = [:]
            for e in entries where !e.isIncome && e.date >= from && e.date < to && !book.isFixed(e) {
                out[e.category, default: 0] += e.amount
            }
            return out
        }
        let current = sums(month.start, cut)
        let earlier = sums(previous.start, cutBefore)
        func totals(_ target: BudgetMonth, until end: Date) -> [Decimal] {
            let days = target.days(calendar: calendar).filter { $0 < end }
            var perDay = [Decimal](repeating: 0, count: days.count)
            for e in entries where !e.isIncome && e.date >= target.start && e.date < end && !book.isFixed(e) {
                if let i = days.lastIndex(where: { $0 <= e.date }) { perDay[i] += e.amount }
            }
            var sum: Decimal = 0
            return perDay.map { day -> Decimal in
                sum += day
                return sum
            }
        }
        let line = totals(month, until: cut), lineBefore = totals(previous, until: previous.end)
        let longest = max(month.days(calendar: calendar).count, lineBefore.count)
        let curve = Curve(now: line, before: lineBefore, days: longest, mark: running ? line.count : longest)
        let own = Set(current.keys).union(earlier.keys).filter { $0.own != nil }
        let rows = (Category.allCases + own.sorted { $0.rawValue < $1.rawValue })
            .filter { current[$0] != nil || earlier[$0] != nil }
            .map { Row(category: $0, now: current[$0] ?? 0, before: earlier[$0] ?? 0) }
            .sorted { ($0.now, $0.before) > ($1.now, $1.before) }
        return MonthComparison(rows: rows, curve: curve, through: running ? now : nil, hasBefore: entries.contains { previous.contains($0.date) })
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

    /// Die einzige Lesefunktion für Beträge: „12,5“, „12.50“, „1.234,56“, „1 234,50“, „1’234.50“, „7 €“.
    /// Was danach noch übrig bleibt (Buchstaben, falsche Tausendergruppen), ist kein Betrag: lieber nichts als eine falsche Zahl.
    static func parse(_ text: String) -> Decimal? {
        // Leerzeichen jeder Breite und Apostroph sind Tausenderzeichen (Frankreich, Polen, Schweiz, Österreich).
        var t = text.filter { !$0.isWhitespace && !"'’‘".contains($0) }
        for word in ["€", "EUR", "CHF", "PLN", "zł", "£", "GBP", "$", "USD"] { t = t.replacingOccurrences(of: word, with: "") }
        guard t.contains(where: { "0123456789".contains($0) }), t.allSatisfy({ "0123456789.,".contains($0) }) else { return nil }
        let comma = t.lastIndex(of: ","), dot = t.lastIndex(of: ".")
        var whole = t
        var fraction = ""
        if let comma, let dot {
            // Das zuletzt stehende Zeichen ist das Dezimalzeichen, das andere trennt Tausender.
            let mark = max(comma, dot)
            fraction = String(t[t.index(after: mark)...])
            guard let joined = ungrouped(String(t[..<mark]), comma > dot ? "." : ",") else { return nil }
            whole = joined
        } else if let mark = comma ?? dot {
            // Nur eine Art Trennzeichen: mehrfach („1.234.567“) oder genau drei Ziffern dahinter („2.400“, „12,846“)
            // ist ein Tausenderzeichen, sonst das Dezimalzeichen („12,5“, „3.99“).
            let separator = t[mark]
            let parts = t.split(separator: separator, omittingEmptySubsequences: false)
            if parts.count > 2 || (parts[1].count == 3 && !parts[0].isEmpty && parts[0] != "0") {
                guard let joined = ungrouped(t, separator) else { return nil }
                whole = joined
            } else {
                whole = String(parts[0])
                fraction = String(parts[1])
            }
        }
        guard let value = Decimal(string: "\(whole.isEmpty ? "0" : whole).\(fraction.isEmpty ? "0" : fraction)",
                                  locale: Locale(identifier: "en_US_POSIX")) else { return nil }
        return value.cents
    }

    /// „1.234.567“ → „1234567“; `nil`, wenn die Gruppen nicht zu dritt sind oder ein anderes Zeichen dazwischen steht.
    private static func ungrouped(_ text: String, _ separator: Character) -> String? {
        let parts = text.split(separator: separator, omittingEmptySubsequences: false)
        guard let first = parts.first, parts.count == 1 || !first.isEmpty, parts.dropFirst().allSatisfy({ $0.count == 3 }) else { return nil }
        let joined = parts.joined()
        return joined.allSatisfy { $0.isNumber } ? joined : nil
    }
}

/// Inhalt eines Betragsfelds: einzige Vorfüllung und einziger Weg zurück zum Betrag, für alle Felder der App.
/// Wird das Feld nicht verändert, bleibt der gespeicherte Betrag bis auf die letzte Stelle derselbe.
struct AmountInput: Equatable, ExpressibleByStringLiteral {
    var text: String
    private let start: String
    private let original: Decimal?

    /// Vorgefüllt mit einem gespeicherten Betrag; `nil` und 0 zeigen ein leeres Feld.
    init(_ amount: Decimal? = nil, locale: Locale = MRLanguage.locale) {
        let known = amount.flatMap { $0 > 0 ? $0 : nil }
        original = known
        start = known.map { $0.typed(locale) } ?? ""
        text = start
    }

    /// Getippter Text ohne gespeicherten Betrag.
    init(typed: String) {
        original = nil
        start = ""
        text = typed
    }

    init(stringLiteral value: String) { self.init(typed: value) }

    var isChanged: Bool { text != start }
    var isEmpty: Bool { text.allSatisfy(\.isWhitespace) }
    var value: Decimal? { isChanged ? Decimal.parse(text) : original }
    /// Da steht etwas, das kein Betrag ist.
    var isUnreadable: Bool { !isEmpty && value == nil }
}
