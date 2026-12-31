import Foundation
import PhotoCore

/// Ein Tag eines Leseplans: welche Kapitel gelesen werden.
struct PlanDay: Hashable, Sendable {
    let index: Int
    let chapters: [ChapterRef]

    /// z. B. „Psalm 21 bis 25“ oder „Johannes 3“ oder „Psalm 23 · Johannes 14“.
    var label: String {
        guard let first = chapters.first else { return "" }
        guard chapters.count > 1, chapters.allSatisfy({ $0.book == first.book }), let last = chapters.last else {
            return chapters.map(\.label).joined(separator: " · ")
        }
        // Lücken nennt der Text: „Psalm 21, 23 und 25“ wird zu „Psalm 21 · 23 · 25“, nie zu „Psalm 21 bis 25“.
        if last.chapter - first.chapter == chapters.count - 1 { return ChapterRef.range(first.book, first.chapter, last.chapter) }
        return ([first.label] + chapters.dropFirst().map { "\($0.chapter)" }).joined(separator: " · ")
    }
}

extension PlanDay {
    /// Derselbe Tag nur mit den Kapiteln, die noch offen sind („noch Psalm 23 bis 25“).
    func left(isRead: (ChapterRef) -> Bool) -> PlanDay { PlanDay(index: index, chapters: chapters.filter { !isRead($0) }) }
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

    /// Empfehlung für Einsteiger, der erste noch nicht begonnene: fünf bekannte Kapitel, dann je ein Evangelium mit einem Kapitel am Tag.
    static func starter(known: Set<String>) -> ReadingPlan? {
        ["anfang5", "markus16", "johannes21"].first { !known.contains($0) }.flatMap(plan)
    }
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
    func scheduledDay(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let start = calendar.startOfDay(for: startDate)
        let today = calendar.startOfDay(for: now)
        let days = calendar.dateComponents([.day], from: start, to: today).day ?? 0
        return min(max(0, days), max(0, length - 1))
    }

    /// Tage vor heute, die noch offen sind (0-basiert). Der heutige Tag selbst zählt nicht als Rückstand.
    func openDays(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> [Int] {
        guard length > 0 else { return [] }
        return (0..<scheduledDay(now: now, calendar: calendar)).filter { !completed.contains($0) }
    }

    /// Wie viele Tage bis heute noch offen sind.
    func behind(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Int { openDays(now: now, calendar: calendar).count }

    /// Tag, dessen Blätter im Buch stehen: der nächste offene; ist für heute alles gelesen, der zuletzt geschaffte.
    func dayInBook(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Int? {
        guard let day = currentDay else { return nil }
        if isDue(now: now, calendar: calendar) { return day }
        return completed.filter { $0 >= 0 && $0 < day }.max() ?? day
    }

    /// Der Plan beginnt erst an einem späteren Tag: Bis dahin ist nichts fällig und nichts offen.
    func isUpcoming(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        calendar.startOfDay(for: now) < calendar.startOfDay(for: startDate)
    }

    /// „Beginnt am 1. Januar 2027“, solange der Starttag noch kommt, sonst `nil`.
    func startText(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> String? {
        guard isUpcoming(now: now, calendar: calendar) else { return nil }
        return T("plan.startsOn", startDate.text(Date.FormatStyle(date: .long, time: .omitted), device: calendar))
    }

    /// Der nächste 1. Januar nach heute, gleich welchen Kalender das iPhone führt.
    static func nextNewYear(after now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        let first = DateComponents(month: 1, day: 1)
        return calendar.inGregorian.nextDate(after: now, matching: first, matchingPolicy: .nextTime) ?? now
    }

    /// „Heute fällig“: Der nächste offene Tag ist nach Kalender heute oder früher dran.
    /// Wer schon vorgelesen hat, hat heute nichts mehr offen; ein fertiger Plan ist nie fällig.
    func isDue(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let day = currentDay, !isUpcoming(now: now, calendar: calendar) else { return false }
        return day <= scheduledDay(now: now, calendar: calendar)
    }

    /// Ist der nächste offene Tag wirklich morgen dran? (Wer vorausgelesen hat oder nachholt, bekommt kein falsches „Morgen“.)
    func isNextTomorrow(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let day = currentDay else { return false }
        // Ohne die Grenzen von `scheduledDay`: Beginnt der Plan erst nächste Woche, ist Tag 2 nicht morgen dran.
        let start = calendar.startOfDay(for: startDate)
        let passed = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: now)).day ?? 0
        return day == passed + 1
    }

    /// Neues Startdatum für „Aufholen“: Der nächste offene Tag wird der heutige Tag.
    func caughtUpStart(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        let day = currentDay ?? max(0, length - 1)
        let today = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .day, value: -day, to: today) ?? today
    }

    /// Um so viele Tage endet der Plan später, wenn er ab heute fortgesetzt wird.
    func delay(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let start = calendar.startOfDay(for: startDate)
        let days = calendar.dateComponents([.day], from: start, to: caughtUpStart(now: now, calendar: calendar)).day ?? 0
        return max(0, days)
    }
}

/// Eine Zeile zum Stand eines Plans: was heute und was danach dran ist. Reine Rechnung, getestet.
struct PlanRow: Hashable {
    enum Name: Hashable {
        case today, tomorrow
        /// „Tag 5“ (0-basiert), für offene Tage von früher und für Vorausgelesenes.
        case day(Int)
    }
    let name: Name
    /// Tag des Plans, 0-basiert; `nil` = für heute ist alles gelesen.
    let day: Int?
    /// Der nächste offene Tag, den der Hauptknopf liest.
    var isNext = false

    var title: String {
        switch name {
        case .today: return T("tab.today")
        case .tomorrow: return T("common.tomorrow")
        case .day(let index): return T("plan.day", index + 1)
        }
    }

    static func rows(_ progress: PlanProgress, now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> [PlanRow] {
        guard let current = progress.currentDay else { return [] }
        let today = progress.scheduledDay(now: now, calendar: calendar)
        let open = progress.openDays(now: now, calendar: calendar)
        // Vor dem Starttag gibt es kein „Heute“: nur der erste Tag.
        if progress.isUpcoming(now: now, calendar: calendar) { return [PlanRow(name: .day(current), day: current, isNext: true)] }
        if !open.isEmpty {
            // Der erste offene Tag, gleich danach heute: Wie viele offen sind, sagt die Zeile mit dem Rückstand.
            return [PlanRow(name: .day(current), day: current, isNext: true),
                    PlanRow(name: .today, day: progress.completed.contains(today) ? nil : today)]
        }
        if current == today {
            var rows = [PlanRow(name: .today, day: current, isNext: true)]
            if current + 1 < progress.length { rows.append(PlanRow(name: .tomorrow, day: current + 1)) }
            return rows
        }
        let next: Name = progress.isNextTomorrow(now: now, calendar: calendar) ? .tomorrow : .day(current)
        return [PlanRow(name: .today, day: nil), PlanRow(name: next, day: current)]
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

/// Stand eines Plans in Worten, über dem Balken: „Tag 5 von 30 · Psalmen“. Reine Rechnung, getestet.
enum PlanStand {
    static func text(_ plan: ReadingPlan, done: Set<Int>, current: Int?) -> String {
        guard let current, let ref = plan.days[safe: current]?.chapters.first else {
            return T("plans.daysRead", done.count, plan.length)
        }
        return "\(T("plan.dayOf", current + 1, plan.length)) · \(Bible.book(ref.book)?.name ?? ref.book)"
    }

    /// Gelesener Anteil (0 bis 1) für den Balken.
    static func fraction(_ plan: ReadingPlan, done: Set<Int>) -> Double {
        plan.length == 0 ? 0 : min(1, Double(done.count) / Double(plan.length))
    }

    /// Tage, die nach dem heutigen noch kommen, solange der heutige dran ist.
    static func toCome(length: Int, done: Int) -> Int { max(0, length - done - 1) }
}

/// Offene Tage im Klartext statt nur ihrer Anzahl: „Tag 5 und 6 offen“. Reine Rechnung, getestet.
enum OpenDays {
    /// „2 Tage offen“, auf „Heute“ und „Pläne“ mit denselben Worten.
    static func count(_ days: [Int]) -> String { days.isEmpty ? "" : T(days.count == 1 ? "plans.openCount1" : "plans.openCount", days.count) }

    static func text(_ days: [Int]) -> String {
        let numbers = days.sorted().map { $0 + 1 }
        guard let first = numbers.first, let last = numbers.last else { return "" }
        if numbers.count == 1 { return T("plans.open1", first) }
        if numbers.count == 2 { return T("plans.open2", first, last) }
        if last - first == numbers.count - 1 { return T("plans.openRange", first, last) }
        return T("plans.openMany", numbers.count, first)
    }
}

/// Stand über alle 66 Bücher der Bibel (Übersicht „Ich“). Reine Rechnung, getestet.
enum Shelf {
    /// Übliche Gruppen der Bücher, in der Reihenfolge der Bibel.
    struct Group: Identifiable {
        /// Schlüssel des Namens.
        let id: String
        /// Plätze in `Bible.books`.
        let places: Range<Int>
        var books: [BookInfo] { Array(Bible.books[places]) }
    }

    static let oldGroups = [Group(id: "group.law", places: 0..<5), Group(id: "group.history", places: 5..<17),
                            Group(id: "group.wisdom", places: 17..<22), Group(id: "group.prophets", places: 22..<39)]
    static let newGroups = [Group(id: "group.gospels", places: 39..<44), Group(id: "group.letters", places: 44..<66)]

    /// Bücher, in denen mindestens ein Kapitel gelesen ist.
    static func started(read: Set<ChapterRef>) -> Int { Set(read.map(\.book)).count }

    /// Bücher, von denen jedes Kapitel gelesen ist.
    static func finished(read: Set<ChapterRef>) -> Int { fractions(read: read).filter { $0 >= 1 }.count }

    /// Kapitel, bei dem es im Buch weitergeht: das erste ungelesene, sonst das erste.
    static func nextChapter(in code: String, read: Set<ChapterRef>) -> ChapterRef {
        Bible.chapters(of: code).first { !read.contains($0) } ?? ChapterRef(book: code, chapter: 1)
    }

    /// Die zuletzt gelesenen Bücher, die angefangen, aber noch nicht fertig sind; das neueste zuerst.
    static func recent(_ dates: [String: Date], read: Set<ChapterRef>, most: Int = 2) -> [BookInfo] {
        let shares = fractions(read: read)
        let started = Bible.books.enumerated().filter { (shares[safe: $0.offset] ?? 0) > 0 && (shares[safe: $0.offset] ?? 0) < 1 }
        let sorted = started.sorted { a, b in
            let first = dates[a.element.code] ?? .distantPast, second = dates[b.element.code] ?? .distantPast
            return first == second ? a.offset < b.offset : first > second
        }
        return sorted.prefix(most).map(\.element)
    }

    /// Gelesener Anteil je Buch (0 bis 1), Reihenfolge wie `Bible.books`.
    static func fractions(read: Set<ChapterRef>) -> [Double] {
        var counts: [String: Int] = [:]
        for ref in read { counts[ref.book, default: 0] += 1 }
        return Bible.books.map { min(1, Double(counts[$0.code] ?? 0) / Double($0.chapters)) }
    }
}
