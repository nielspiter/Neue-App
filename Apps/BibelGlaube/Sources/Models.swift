import Foundation
import SwiftData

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

    init(planID: String, startDate: Date = .now) {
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
    static func markToday(in context: ModelContext, now: Date = .now) {
        let start = Calendar.current.startOfDay(for: now)
        let existing = (try? context.fetch(FetchDescriptor<ReadingDay>(predicate: #Predicate { $0.day == start }))) ?? []
        if existing.isEmpty { context.insert(ReadingDay(day: start)) }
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

    static var lastChapter: ChapterRef {
        let d = UserDefaults.standard
        let book = d.string(forKey: lastBookKey) ?? "JHN"
        let chapter = d.integer(forKey: lastChapterKey)
        return ChapterRef(book: Bible.book(book) == nil ? "JHN" : book, chapter: max(1, chapter == 0 ? 1 : chapter))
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
}
