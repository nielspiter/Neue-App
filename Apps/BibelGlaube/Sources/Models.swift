import Foundation
import SwiftData
import PhotoCore

/// Markierung, Notiz und Lesezeichen zu einem Vers (gilt für jede Übersetzung, gespeichert nur auf dem iPhone).
@Model
final class VerseMark {
    var book: String = ""
    var chapter: Int = 0
    var verse: Int = 0
    /// Index in `MarkColor.all`, -1 = keine Farbe.
    var colorIndex: Int = -1
    var note: String = ""
    var bookmarked: Bool = false
    var created: Date = Date.now
    var updated: Date = Date.now

    init(ref: VerseRef) {
        book = ref.book
        chapter = ref.chapter
        verse = ref.verse
    }

    var ref: VerseRef { VerseRef(book: book, chapter: chapter, verse: verse) }
    var hasNote: Bool { !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    var isHighlighted: Bool { colorIndex >= 0 }
    /// Leere Einträge werden gelöscht.
    var isEmpty: Bool { !isHighlighted && !hasNote && !bookmarked }
}

/// Gebetsanliegen.
@Model
final class Prayer {
    var text: String = ""
    var created: Date = Date.now
    var answeredAt: Date?

    init(text: String) {
        self.text = text
    }
}

/// Ein begonnener Leseplan.
@Model
final class PlanEnrollment {
    var planID: String = ""
    var startDate: Date = Date.now
    /// Abgehakte Tage (0-basiert).
    var completedDays: [Int] = []
    var finishedAt: Date?
    /// Einzeln abgehakte Kapitel („Tag:Buch:Kapitel“), damit ein Plan-Tag auf „Heute“ stückweise abgehakt werden kann.
    var doneParts: [String] = []

    init(planID: String, startDate: Date = CoreClock.now) {
        self.planID = planID
        self.startDate = startDate
    }

    var plan: ReadingPlan? { PlanCatalog.plan(planID) }

    var progress: PlanProgress {
        PlanProgress(length: plan?.length ?? 0, startDate: startDate, completed: Set(completedDays))
    }

    func complete(day: Int) {
        if !completedDays.contains(day) { completedDays.append(day) }
        if progress.isFinished { finishedAt = .now }
    }

    /// Nimmt einen abgehakten Tag zurück (falsch getippt); der Plan läuft damit weiter.
    func reopen(day: Int) {
        completedDays.removeAll { $0 == day }
        doneParts.removeAll { $0.hasPrefix("\(day):") }
        finishedAt = nil
    }

    /// Alle Kapitel, die in diesem Plan schon gelesen sind.
    var readChapters: Set<ChapterRef> {
        guard let plan else { return [] }
        var result: Set<ChapterRef> = []
        for d in completedDays { result.formUnion(plan.days[safe: d]?.chapters ?? []) }
        for part in doneParts {
            let p = part.split(separator: ":")
            if p.count == 3, let c = Int(p[2]) { result.insert(ChapterRef(book: String(p[1]), chapter: c)) }
        }
        return result
    }

    /// Ist dieses Kapitel des Tages gelesen (einzeln abgehakt oder der ganze Tag fertig)?
    func isPartDone(day: Int, _ ref: ChapterRef) -> Bool {
        completedDays.contains(day) || doneParts.contains(PlanParts.key(day: day, ref))
    }

    /// Hakt ein Kapitel ab (oder wieder auf). `true`, wenn damit der ganze Tag geschafft ist.
    @discardableResult
    func togglePart(day: Int, _ ref: ChapterRef) -> Bool {
        guard !completedDays.contains(day) else { return false }
        let key = PlanParts.key(day: day, ref)
        if let i = doneParts.firstIndex(of: key) {
            doneParts.remove(at: i)
            return false
        }
        return markPart(day: day, ref)
    }

    /// Hakt ein Kapitel ab. `true`, wenn damit der ganze Tag geschafft ist (der Tag wird dann abgehakt).
    @discardableResult
    func markPart(day: Int, _ ref: ChapterRef) -> Bool {
        guard !completedDays.contains(day) else { return false }
        let key = PlanParts.key(day: day, ref)
        if !doneParts.contains(key) { doneParts.append(key) }
        guard let planDay = plan?.days[safe: day], PlanParts.dayComplete(planDay, done: Set(doneParts)) else { return false }
        complete(day: day)
        return true
    }
}

/// Ein Tag, an dem gelesen wurde (für die Serie „Tage in Folge“).
@Model
final class ReadingDay {
    var day: Date = Date.now

    init(day: Date) {
        self.day = day
    }

    /// Heute als Lesetag eintragen (einmal je Tag).
    static func markToday(in context: ModelContext, now: Date = CoreClock.now) {
        let start = Calendar.current.startOfDay(for: now)
        let existing = (try? context.fetch(FetchDescriptor<ReadingDay>(predicate: #Predicate { $0.day == start }))) ?? []
        if existing.isEmpty { context.insert(ReadingDay(day: start)) }
    }
}

/// Ein gelesenes (oder gehörtes) Kapitel: füllt das Bücherregal auf „Heute“, auch ohne Leseplan.
@Model
final class ReadChapter {
    var book: String = ""
    var chapter: Int = 0
    var readAt: Date = Date.now

    init(_ ref: ChapterRef, readAt: Date = CoreClock.now) {
        book = ref.book
        chapter = ref.chapter
        self.readAt = readAt
    }

    var ref: ChapterRef { ChapterRef(book: book, chapter: chapter) }
}

/// Alles, was beim Lesen gespeichert wird, an einer Stelle: Kapitel, Lesetag, Speichern.
@MainActor
enum ReadingLog {
    /// Kapitel gelesen: zählt für das Regal und macht den Tag zum Lesetag.
    static func read(_ refs: [ChapterRef], in context: ModelContext, now: Date = CoreClock.now) {
        let known = Set(((try? context.fetch(FetchDescriptor<ReadChapter>())) ?? []).map(\.ref))
        for ref in refs where !known.contains(ref) { context.insert(ReadChapter(ref, readAt: now)) }
        ReadingDay.markToday(in: context, now: now)
        try? context.save()
    }

    /// Haken zurückgenommen: Das Kapitel gilt wieder als ungelesen. Der Lesetag bleibt.
    static func unread(_ refs: [ChapterRef], in context: ModelContext) {
        let gone = Set(refs)
        for item in (try? context.fetch(FetchDescriptor<ReadChapter>())) ?? [] where gone.contains(item.ref) {
            context.delete(item)
        }
        try? context.save()
    }

    /// Gelesene Kapitel aus dem Verlauf und aus allen Plänen.
    static func allRead(chapters: [ReadChapter], enrollments: [PlanEnrollment]) -> Set<ChapterRef> {
        enrollments.reduce(into: Set(chapters.map(\.ref))) { $0.formUnion($1.readChapters) }
    }
}

/// „Alle Daten löschen“: jeder Eintrag und jede Einstellung der App. Es bleiben nur Sprache der App und das Abo (bei Apple).
@MainActor
enum AppReset {
    static func deleteEverything(in context: ModelContext, defaults: UserDefaults = .standard) {
        func wipe<T: PersistentModel>(_ type: T.Type) {
            for item in (try? context.fetch(FetchDescriptor<T>())) ?? [] { context.delete(item) }
        }
        wipe(VerseMark.self)
        wipe(Prayer.self)
        wipe(PlanEnrollment.self)
        wipe(ReadingDay.self)
        wipe(ReadChapter.self)
        try? context.save()
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("bibel.") {
            defaults.removeObject(forKey: key)
        }
    }
}

/// Einstellungen, die nur auf diesem iPhone liegen.
enum Prefs {
    static let translationKey = "bibel.translation"
    static let fontSizeKey = "bibel.fontSize"
    static let lastBookKey = "bibel.lastBook"
    static let lastChapterKey = "bibel.lastChapter"
    static let reminderOnKey = "bibel.reminderOn"
    static let reminderHourKey = "bibel.reminderHour"
    static let reminderMinuteKey = "bibel.reminderMinute"
    /// Erinnerung gewünscht, aber Mitteilungen sind in iOS verboten.
    static let reminderBlockedKey = "bibel.reminderBlocked"
    static let speechRateKey = "bibel.speechRate"

    static var translation: Translation {
        UserDefaults.standard.string(forKey: translationKey).flatMap(Translation.init(rawValue:)) ?? .standard
    }

    static var lastChapter: ChapterRef {
        let d = UserDefaults.standard
        let book = d.string(forKey: lastBookKey) ?? "JHN"
        let chapter = d.integer(forKey: lastChapterKey)
        guard let info = Bible.book(book) else { return ChapterRef(book: "JHN", chapter: 1) }
        return ChapterRef(book: book, chapter: min(max(1, chapter), info.chapters))
    }

    static func setLastChapter(_ ref: ChapterRef) {
        UserDefaults.standard.set(ref.book, forKey: lastBookKey)
        UserDefaults.standard.set(ref.chapter, forKey: lastChapterKey)
    }
}

/// Gratis-Grenzen (ehrlich: Bibeltext, Suche, Tagesvers, Markieren und Lesezeichen sind immer frei).
enum FreeLimits {
    static let notes = 5
    static let activePlans = 1
    static let prayers = 1
}
