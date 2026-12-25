import Foundation
import PhotoCore

/// Ein Tag eines Leseplans: welche Kapitel gelesen werden.
struct PlanDay: Hashable, Sendable {
    let index: Int
    let chapters: [ChapterRef]

    /// z. B. „Psalm 21 bis 25“ oder „Johannes 3“ oder „Psalm 23 · Johannes 14“.
    var label: String {
        guard let first = chapters.first else { return "" }
        if chapters.count > 1, chapters.allSatisfy({ $0.book == first.book }), let last = chapters.last {
            return ChapterRef.range(first.book, first.chapter, last.chapter)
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

    /// Für „Neuer Plan“: kurze Pläne zuerst.
    static let byLength: [ReadingPlan] = all.sorted { ($0.length, $0.id) < ($1.length, $1.id) }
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
    func scheduledDay(now: Date = CoreClock.now, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: startDate)
        let today = calendar.startOfDay(for: now)
        let days = calendar.dateComponents([.day], from: start, to: today).day ?? 0
        return min(max(0, days), max(0, length - 1))
    }

    /// Tage vor heute, die noch offen sind (0-basiert). Der heutige Tag selbst zählt nicht als Rückstand.
    func openDays(now: Date = CoreClock.now, calendar: Calendar = .current) -> [Int] {
        guard length > 0 else { return [] }
        return (0..<scheduledDay(now: now, calendar: calendar)).filter { !completed.contains($0) }
    }

    /// Wie viele Tage bis heute noch offen sind.
    func behind(now: Date = CoreClock.now, calendar: Calendar = .current) -> Int { openDays(now: now, calendar: calendar).count }

    /// Tag, dessen Blätter im Buch stehen: der nächste offene; ist für heute alles gelesen, der zuletzt geschaffte.
    func dayInBook(now: Date = CoreClock.now, calendar: Calendar = .current) -> Int? {
        guard let day = currentDay else { return nil }
        if isDue(now: now, calendar: calendar) { return day }
        return completed.filter { $0 >= 0 && $0 < day }.max() ?? day
    }

    /// „Heute fällig“: Der nächste offene Tag ist nach Kalender heute oder früher dran.
    /// Wer schon vorgelesen hat, hat heute nichts mehr offen; ein fertiger Plan ist nie fällig.
    func isDue(now: Date = CoreClock.now, calendar: Calendar = .current) -> Bool {
        guard let day = currentDay else { return false }
        return day <= scheduledDay(now: now, calendar: calendar)
    }

    /// Neues Startdatum für „Aufholen“: Der nächste offene Tag wird der heutige Tag.
    func caughtUpStart(now: Date = CoreClock.now, calendar: Calendar = .current) -> Date {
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

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}

/// Wochenreihe eines Plans: sieben Tage, in denen der nächste offene Tag liegt. Reine Rechnung, getestet.
enum PlanWeek {
    static func days(length: Int, current: Int?) -> Range<Int> {
        guard length > 0 else { return 0..<0 }
        let focus = min(max(current ?? (length - 1), 0), length - 1)
        let start = (focus / 7) * 7
        return start..<min(length, start + 7)
    }
}

/// Offene Tage im Klartext statt nur ihrer Anzahl: „Tag 5 und 6 offen“. Reine Rechnung, getestet.
enum OpenDays {
    static func text(_ days: [Int]) -> String {
        let numbers = days.sorted().map { $0 + 1 }
        guard let first = numbers.first, let last = numbers.last else { return "" }
        if numbers.count == 1 { return T("plans.open1", first) }
        if numbers.count == 2 { return T("plans.open2", first, last) }
        if last - first == numbers.count - 1 { return T("plans.openRange", first, last) }
        return T("plans.openMany", numbers.count, first)
    }
}

/// Das Regal mit den 66 Büchern der Bibel (Markenzeichen „Heute“ und „Tag geschafft“). Reine Rechnung, getestet.
enum Shelf {
    static let minWidth: Double = 3
    static let maxWidth: Double = 14
    static let gap: Double = 1

    /// Länge jedes Buchs in tausend Zeichen (Lutherbibel 1912, gezählt aus der Textdatei ohne Psalm-Überschriften; Reihenfolge wie `Bible.books`).
    static let lengths: [Double] = [
        190, 152, 115, 155, 140, 92, 95, 13, 125, 102, 121, 115, 103, 131, 37, 53, 29, 95, 213, 77, 27, 14, 189, 218,
        18, 194, 60, 27, 10, 22, 3, 6, 16, 7, 8, 8, 6, 32, 9,
        126, 79, 135, 101, 131, 54, 52, 34, 17, 17, 12, 11, 10, 6, 13, 9, 5, 2, 38, 13, 14, 9, 13, 2, 2, 4, 61
    ]

    /// Breiten aller Rücken, die mit je 1 pt Abstand genau in `total` passen: 3 bis 14 pt, nach Länge des Buchs.
    /// Lange Bücher wachsen etwas überproportional, sonst wären auf 350 pt fast alle Rücken gleich dünn.
    static func widths(total: Double) -> [Double] {
        let room = total - gap * Double(lengths.count - 1)
        guard room > minWidth * Double(lengths.count) else {
            return Array(repeating: max(1, room / Double(lengths.count)), count: lengths.count)
        }
        func widths(_ k: Double) -> [Double] { lengths.map { min(maxWidth, minWidth + pow($0, 1.5) * k) } }
        var low = 0.0
        var high = 1.0
        for _ in 0..<60 {
            let mid = (low + high) / 2
            if widths(mid).reduce(0, +) > room { high = mid } else { low = mid }
        }
        return widths(low)
    }

    /// Bücher, in denen mindestens ein Kapitel gelesen ist.
    static func started(read: Set<ChapterRef>) -> Int { Set(read.map(\.book)).count }

    /// Bücher, von denen jedes Kapitel gelesen ist.
    static func finished(read: Set<ChapterRef>) -> Int { fractions(read: read).filter { $0 >= 1 }.count }

    /// Welches Buch liegt unter dem Finger? Schmale Rücken sind nur 3 pt breit: Ein begonnenes Buch im Umkreis von 12 pt
    /// geht vor, sonst gilt das nächstliegende.
    static func book(at x: Double, total: Double, read: Set<ChapterRef>) -> Int? {
        let started = Set(read.map(\.book))
        var left = 0.0
        var spots: [(index: Int, distance: Double)] = []
        for (i, width) in widths(total: total).enumerated() {
            spots.append((i, max(0, max(left - x, x - left - width))))
            left += width + gap
        }
        let near = spots.filter { $0.distance <= 12 && Bible.books.indices.contains($0.index) && started.contains(Bible.books[$0.index].code) }
        return (near.min { $0.distance < $1.distance } ?? spots.min { $0.distance < $1.distance })?.index
    }

    /// Kapitel, bei dem es im Buch weitergeht: das erste ungelesene, sonst das erste.
    static func nextChapter(in code: String, read: Set<ChapterRef>) -> ChapterRef {
        Bible.chapters(of: code).first { !read.contains($0) } ?? ChapterRef(book: code, chapter: 1)
    }

    /// Einmaliges Füllen von links nach rechts (Begrüßung): Anteil des Rückens `index` beim Fortschritt `sweep` (0 bis 1).
    static func sweepShare(_ sweep: Double, index: Int) -> Double {
        let soft = 8.0
        return min(1, max(0, (sweep * (Double(lengths.count) + soft) - Double(index)) / soft))
    }

    /// Gelesener Anteil je Buch (0 bis 1), Reihenfolge wie `Bible.books`.
    static func fractions(read: Set<ChapterRef>) -> [Double] {
        var counts: [String: Int] = [:]
        for ref in read { counts[ref.book, default: 0] += 1 }
        return Bible.books.map { min(1, Double(counts[$0.code] ?? 0) / Double($0.chapters)) }
    }
}
