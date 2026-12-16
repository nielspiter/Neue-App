import Foundation

/// Ein Tag eines Leseplans: welche Kapitel gelesen werden.
struct PlanDay: Hashable, Sendable {
    let index: Int
    let chapters: [ChapterRef]

    /// z. B. „Psalm 21–25“ oder „Johannes 3“ oder „Psalm 23 · Johannes 14“.
    var label: String {
        guard let first = chapters.first else { return "" }
        if chapters.count > 1, chapters.allSatisfy({ $0.book == first.book }), let last = chapters.last {
            return "\(Bible.book(first.book)?.name ?? first.book) \(first.chapter)–\(last.chapter)"
        }
        return chapters.map(\.label).joined(separator: " · ")
    }
}

/// Ein Leseplan (eigene, schlichte Pläne: nur Bibelstellen, keine fremden Andachten).
struct ReadingPlan: Identifiable, Hashable, Sendable {
    let id: String
    let titleKey: String
    let detailKey: String
    let topic: Topic
    let days: [PlanDay]

    enum Topic: String, CaseIterable, Sendable {
        case start, comfort, hope, prayer, book, year
        var titleKey: String { "topic.\(rawValue)" }
        var symbol: String {
            switch self {
            case .start: return "leaf"
            case .comfort: return "heart"
            case .hope: return "sun.max"
            case .prayer: return "hands.sparkles"
            case .book: return "book.closed"
            case .year: return "calendar"
            }
        }
    }

    var title: String { T(titleKey) }
    var detail: String { T(detailKey) }
    var length: Int { days.count }

    static func == (a: ReadingPlan, b: ReadingPlan) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }

    /// Verteilt Kapitel gleichmäßig auf `count` Tage.
    static func spread(_ chapters: [ChapterRef], over count: Int) -> [PlanDay] {
        let n = chapters.count
        guard n > 0, count > 0 else { return [] }
        return (0..<count).map { i in
            let from = i * n / count
            let to = max(from + 1, (i + 1) * n / count)
            return PlanDay(index: i, chapters: Array(chapters[from..<min(to, n)]))
        }
    }

    /// Ein Kapitel je Tag aus einer festen Liste.
    static func list(_ refs: [(String, Int)]) -> [PlanDay] {
        refs.enumerated().map { PlanDay(index: $0.offset, chapters: [ChapterRef(book: $0.element.0, chapter: $0.element.1)]) }
    }
}

enum PlanCatalog {
    static let all: [ReadingPlan] = [
        ReadingPlan(id: "anfang5", titleKey: "plan.anfang5", detailKey: "plan.anfang5.d", topic: .start,
                    days: ReadingPlan.list([("JHN", 1), ("JHN", 3), ("LUK", 15), ("PSA", 23), ("ROM", 8)])),
        ReadingPlan(id: "trost7", titleKey: "plan.trost7", detailKey: "plan.trost7.d", topic: .comfort,
                    days: ReadingPlan.list([("PSA", 23), ("PSA", 46), ("ISA", 40), ("MAT", 11), ("JHN", 14), ("ROM", 8), ("2CO", 1)])),
        ReadingPlan(id: "hoffnung10", titleKey: "plan.hoffnung10", detailKey: "plan.hoffnung10.d", topic: .hope,
                    days: ReadingPlan.list([("PSA", 27), ("PSA", 42), ("PSA", 121), ("ISA", 43), ("LAM", 3),
                                            ("ROM", 5), ("ROM", 15), ("HEB", 11), ("1PE", 1), ("REV", 21)])),
        ReadingPlan(id: "gebet14", titleKey: "plan.gebet14", detailKey: "plan.gebet14.d", topic: .prayer,
                    days: ReadingPlan.list([("PSA", 5), ("PSA", 17), ("PSA", 51), ("PSA", 86), ("PSA", 139), ("PSA", 145),
                                            ("MAT", 6), ("LUK", 11), ("LUK", 18), ("JHN", 17), ("ACT", 4), ("EPH", 3),
                                            ("PHP", 4), ("JAS", 5)])),
        ReadingPlan(id: "psalmen30", titleKey: "plan.psalmen30", detailKey: "plan.psalmen30.d", topic: .book,
                    days: ReadingPlan.spread(Bible.chapters(of: "PSA"), over: 30)),
        ReadingPlan(id: "sprueche31", titleKey: "plan.sprueche31", detailKey: "plan.sprueche31.d", topic: .book,
                    days: ReadingPlan.spread(Bible.chapters(of: "PRO"), over: 31)),
        ReadingPlan(id: "markus16", titleKey: "plan.markus16", detailKey: "plan.markus16.d", topic: .book,
                    days: ReadingPlan.spread(Bible.chapters(of: "MRK"), over: 16)),
        ReadingPlan(id: "johannes21", titleKey: "plan.johannes21", detailKey: "plan.johannes21.d", topic: .book,
                    days: ReadingPlan.spread(Bible.chapters(of: "JHN"), over: 21)),
        ReadingPlan(id: "evangelien40", titleKey: "plan.evangelien40", detailKey: "plan.evangelien40.d", topic: .book,
                    days: ReadingPlan.spread(["MAT", "MRK", "LUK", "JHN"].flatMap { Bible.chapters(of: $0) }, over: 40)),
        ReadingPlan(id: "nt90", titleKey: "plan.nt90", detailKey: "plan.nt90.d", topic: .year,
                    days: ReadingPlan.spread(Bible.newTestament.flatMap { Bible.chapters(of: $0.code) }, over: 90)),
        ReadingPlan(id: "bibel365", titleKey: "plan.bibel365", detailKey: "plan.bibel365.d", topic: .year,
                    days: ReadingPlan.spread(Bible.allChapters, over: 365))
    ]

    static func plan(_ id: String) -> ReadingPlan? { all.first { $0.id == id } }
}

/// Fortschritt in einem Plan, ohne Speicher (reine Rechnung, getestet).
struct PlanProgress: Sendable {
    let length: Int
    let startDate: Date
    let completed: Set<Int>

    /// Erster Tag, der noch nicht abgehakt ist (`nil` = Plan fertig).
    var currentDay: Int? { (0..<length).first { !completed.contains($0) } }
    var isFinished: Bool { currentDay == nil }
    var doneCount: Int { completed.filter { $0 >= 0 && $0 < length }.count }
    var fraction: Double { length == 0 ? 0 : Double(doneCount) / Double(length) }

    /// Welcher Tag nach Kalender heute dran wäre (0-basiert, höchstens der letzte Tag).
    func scheduledDay(now: Date = .now, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: startDate)
        let today = calendar.startOfDay(for: now)
        let days = calendar.dateComponents([.day], from: start, to: today).day ?? 0
        return min(max(0, days), max(0, length - 1))
    }

    /// Wie viele Tage bis heute noch offen sind.
    func behind(now: Date = .now, calendar: Calendar = .current) -> Int {
        guard length > 0 else { return 0 }
        let upTo = scheduledDay(now: now, calendar: calendar)
        // Der heutige Tag selbst zählt nicht als Rückstand.
        return (0..<upTo).filter { !completed.contains($0) }.count
    }

    /// „Heute fällig“: Der nächste offene Tag ist nach Kalender heute oder früher dran.
    /// Wer schon vorgelesen hat, hat heute nichts mehr offen; ein fertiger Plan ist nie fällig.
    func isDue(now: Date = .now, calendar: Calendar = .current) -> Bool {
        guard let day = currentDay else { return false }
        return day <= scheduledDay(now: now, calendar: calendar)
    }

    /// Neues Startdatum für „Aufholen“: Der nächste offene Tag wird der heutige Tag.
    func caughtUpStart(now: Date = .now, calendar: Calendar = .current) -> Date {
        let day = currentDay ?? max(0, length - 1)
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: -day, to: today) ?? today
    }
}

/// Einzelne Kapitel eines Plan-Tags abhaken (reine Rechnung, getestet).
enum PlanParts {
    static func key(day: Int, _ ref: ChapterRef) -> String { "\(day):\(ref.book):\(ref.chapter)" }

    /// Sind alle Kapitel dieses Tages abgehakt?
    static func dayComplete(_ day: PlanDay, done: Set<String>) -> Bool {
        !day.chapters.isEmpty && day.chapters.allSatisfy { done.contains(key(day: day.index, $0)) }
    }
}

/// Länge eines Plans für die Auswahl „Neuer Plan · nach Länge“.
enum PlanLength: Int, CaseIterable, Sendable {
    case week, weeks, month, long

    var titleKey: String {
        switch self {
        case .week: return "plans.len.week"
        case .weeks: return "plans.len.weeks"
        case .month: return "plans.len.month"
        case .long: return "plans.len.long"
        }
    }

    /// Bis 7 Tage, bis 21 Tage, bis 45 Tage, länger.
    static func of(days: Int) -> PlanLength {
        switch days {
        case ...7: return .week
        case ...21: return .weeks
        case ...45: return .month
        default: return .long
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

/// Buchrücken-Fortschritt (Markenzeichen „Heute“ und „Tag geschafft“): je Plan-Tag ein Buchrücken, bei langen Plänen
/// höchstens `maxSlots` Rücken, die gleich große Abschnitte zusammenfassen. Reine Rechnung, getestet.
enum Spines {
    static let maxSlots = 10

    /// Wie viele Buchrücken gezeichnet werden.
    static func slots(length: Int) -> Int { min(max(length, 1), maxSlots) }

    /// Ist der Rücken `slot` gefüllt? Kurze Pläne: genau dieser Tag ist gelesen. Lange Pläne: Anteil der gelesenen Tage.
    static func isFilled(slot: Int, completed: Set<Int>, length: Int) -> Bool {
        guard length > 0, slot >= 0, slot < slots(length: length) else { return false }
        if length <= maxSlots { return completed.contains(slot) }
        let done = completed.filter { $0 >= 0 && $0 < length }.count
        let filled = Int((Double(done) / Double(length) * Double(maxSlots)).rounded(.down))
        return slot < filled
    }

    /// Rücken, zu dem ein Plan-Tag gehört.
    static func slot(ofDay day: Int, length: Int) -> Int {
        guard length > maxSlots else { return min(max(day, 0), max(length - 1, 0)) }
        return min(maxSlots - 1, max(0, day) * maxSlots / length)
    }
}

/// Tagesraster „Kalender je Plan“: kurze Pläne zeigen alle Tage, lange einen Ausschnitt von 30 Tagen um den
/// nächsten offenen Tag. Reine Rechnung, getestet.
enum PlanCalendar {
    static let page = 30

    /// Angezeigte Tage (0-basiert).
    static func window(length: Int, current: Int?) -> Range<Int> {
        guard length > 0 else { return 0..<0 }
        guard length > page + 5 else { return 0..<length }
        let focus = min(max(current ?? (length - 1), 0), length - 1)
        let start = (focus / page) * page
        return start..<min(length, start + page)
    }
}
