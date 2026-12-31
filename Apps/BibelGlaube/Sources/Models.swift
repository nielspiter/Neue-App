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
    /// Zuletzt geändert. Nicht wieder `updated` nennen: Unter diesem Namen kam auf dem GitHub-Mac immer der 1.1.2001 zurück (Wert 0),
    /// wohl weil der Speicher von Apple selbst ein `isUpdated` hat. Auf dem Mac des Inhabers trat es nicht auf.
    @Attribute(originalName: "updated") var changedAt: Date = Date.now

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
    /// Kalendertag des Beginns („2026-12-21“): Auf Reisen in eine andere Zeitzone rückt der Plan nicht um einen Tag.
    /// Leer nur bei Einträgen der alten Fassung (`Upgrade` füllt ihn beim ersten Start).
    var startKey: String = ""
    /// Abgehakte Tage (0-basiert).
    var completedDays: [Int] = []
    var finishedAt: Date?
    /// Einzeln abgehakte Kapitel („Tag:Buch:Kapitel“), damit ein Plan-Tag auf „Heute“ stückweise abgehakt werden kann.
    var doneParts: [String] = []

    init(planID: String, startDate: Date = CoreClock.now) {
        self.planID = planID
        self.startDate = startDate
        startKey = DayKey.string(startDate)
    }

    /// Mitternacht des Starttags in der Zeitzone, in der das iPhone gerade ist.
    func start(in zone: TimeZone = .current) -> Date { DayKey.midnight(startKey, zone: zone) ?? startDate }

    /// „Aufholen“: Der nächste offene Tag wird der heutige.
    func catchUp(now: Date = CoreClock.now) {
        startDate = progress.caughtUpStart(now: now)
        startKey = DayKey.string(startDate)
    }

    var plan: ReadingPlan? { PlanCatalog.plan(planID) }

    /// Der Durchgang, den die App zu einem Plan zeigt: der laufende, sonst der zuletzt beendete. So bleibt ein fertiger Plan
    /// sichtbar, und ein versehentlich abgehakter letzter Tag lässt sich zurücknehmen.
    static func shown(_ planID: String, in all: [PlanEnrollment]) -> PlanEnrollment? {
        let own = all.filter { $0.planID == planID }
        return own.first { $0.finishedAt == nil }
            ?? own.max { ($0.finishedAt ?? .distantPast) < ($1.finishedAt ?? .distantPast) }
    }

    /// Der Plan für „Heute“: zuerst einer, der heute fällig ist, sonst der erste laufende.
    static func forToday(_ all: [PlanEnrollment], now: Date) -> PlanEnrollment? {
        let running = all.filter { $0.finishedAt == nil && $0.plan != nil }
        return running.first { $0.progress.isDue(now: now) } ?? running.first
    }

    var progress: PlanProgress {
        PlanProgress(length: plan?.length ?? 0, startDate: start(), completed: Set(completedDays))
    }

    func complete(day: Int) {
        if !completedDays.contains(day) { completedDays.append(day) }
        if progress.isFinished { finishedAt = CoreClock.now }
    }

    /// Kapitel, mit dem ein Plan-Tag beginnt: das erste offene, auch an einem halb gelesenen Tag; ist alles gelesen, das erste.
    static func entry(_ plan: ReadingPlan, day: Int, _ enrollment: PlanEnrollment?) -> ChapterRef? {
        let chapters = plan.days[safe: day]?.chapters ?? []
        return chapters.first { enrollment?.isPartDone(day: day, $0) != true } ?? chapters.first
    }

    /// Nimmt einen abgehakten Tag zurück (falsch getippt); der Plan läuft damit weiter.
    func reopen(day: Int) {
        completedDays.removeAll { $0 == day }
        doneParts.removeAll { $0.hasPrefix("\(day):") }
        finishedAt = nil
    }

    /// Nimmt ein einzelnes Kapitel eines geschafften Tages zurück; die übrigen bleiben abgehakt.
    private func reopenPart(day: Int, _ ref: ChapterRef) {
        let others = (plan?.days[safe: day]?.chapters ?? []).filter { $0 != ref }
        reopen(day: day)
        doneParts.append(contentsOf: others.map { PlanParts.key(day: day, $0) })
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
        if completedDays.contains(day) {
            reopenPart(day: day, ref)
            return false
        }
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

/// Kalendertag als Text („2026-12-21“), unabhängig von der Zeitzone: Wer in Berlin am 21. liest und am 22. in New York,
/// hat an zwei aufeinanderfolgenden Tagen gelesen.
enum DayKey {
    private static func gregorian(_ zone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        return calendar
    }

    /// Tag, der in dieser Zeitzone gerade im Kalender steht.
    static func string(_ date: Date, zone: TimeZone = .current) -> String {
        let c = gregorian(zone).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Alte Einträge speicherten Mitternacht als Zeitpunkt. Liest man sie in einer anderen Zeitzone, ist es dort noch der Vortag
    /// oder schon Morgen; der Mittag danach (12 Stunden später) trifft fast überall den gemeinten Tag.
    static func fromMidnight(_ date: Date, zone: TimeZone = .current) -> String {
        string(date.addingTimeInterval(12 * 3600), zone: zone)
    }

    /// Fester Rechen-Kalender (Weltzeit) für Abstände zwischen Kalendertagen.
    static let calendar: Calendar = gregorian(TimeZone(secondsFromGMT: 0) ?? .current)

    /// Beginn dieses Kalendertags in einer Zeitzone.
    static func midnight(_ key: String, zone: TimeZone = .current) -> Date? {
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return nil }
        return gregorian(zone).date(from: DateComponents(year: p[0], month: p[1], day: p[2]))
    }

    static func date(_ key: String) -> Date? {
        let p = key.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: p[0], month: p[1], day: p[2]))
    }
}

/// Ein Tag, an dem gelesen wurde (für die Serie „Tage in Folge“).
@Model
final class ReadingDay {
    /// Zeitpunkt des Eintrags. Alte Fassung: Mitternacht des Lesetags.
    var day: Date = Date.now
    /// Kalendertag „2026-12-21“; leer nur bei Einträgen der alten Fassung (`Upgrade` füllt ihn beim ersten Start).
    var key: String = ""

    init(day: Date, zone: TimeZone = .current) {
        self.day = day
        key = DayKey.string(day, zone: zone)
    }

    /// Kalendertag, auch für alte Einträge.
    var dayKey: String { key.isEmpty ? DayKey.fromMidnight(day) : key }

    /// Heute als Lesetag eintragen (einmal je Kalendertag).
    static func markToday(in context: ModelContext, now: Date = CoreClock.now, zone: TimeZone = .current) {
        let today = DayKey.string(now, zone: zone)
        let known = ((try? context.fetch(FetchDescriptor<ReadingDay>())) ?? []).contains { $0.dayKey == today }
        if !known { context.insert(ReadingDay(day: now, zone: zone)) }
    }
}

/// Ein gelesenes (oder gehörtes) Kapitel: füllt das Bücherregal auf „Heute“, auch ohne Leseplan.
@Model
final class ReadChapter {
    var book: String = ""
    var chapter: Int = 0
    /// Zuletzt gelesen, gleich ob frei oder im Plan.
    var readAt: Date = Date.now
    /// Nur durch einen Haken im Plan eingetragen: Wird der Haken zurückgenommen, verschwindet auch der Eintrag.
    var onlyTicked: Bool = false
    /// Tag, an dem das Kapitel vor einem Haken im Plan schon gelesen war; kommt zurück, wenn der Haken zurückgenommen wird.
    var readBeforeTick: Date?

    init(_ ref: ChapterRef, readAt: Date = CoreClock.now, onlyTicked: Bool = false) {
        book = ref.book
        chapter = ref.chapter
        self.readAt = readAt
        self.onlyTicked = onlyTicked
    }

    var ref: ChapterRef { ChapterRef(book: book, chapter: chapter) }
}

/// Alles, was beim Lesen gespeichert wird, an einer Stelle: Kapitel, Lesetag, Speichern.
@MainActor
enum ReadingLog {
    /// Kapitel gelesen: zählt für das Regal und macht den Tag zum Lesetag. Nochmals gelesen erneuert das Datum.
    /// `ticked`: nur im Plan abgehakt. Das lässt sich mit `untick` zurücknehmen, ohne frei Gelesenes zu verlieren.
    /// `false`: Es ließ sich nicht sichern, auch der Haken im Plan ist dann zurückgenommen.
    @discardableResult
    static func read(_ refs: [ChapterRef], ticked: Bool = false, in context: ModelContext, now: Date = CoreClock.now, zone: TimeZone = .current) -> Bool {
        let known = Dictionary(((try? context.fetch(FetchDescriptor<ReadChapter>())) ?? []).map { ($0.ref, $0) }, uniquingKeysWith: { a, _ in a })
        for ref in refs {
            guard let item = known[ref] else {
                context.insert(ReadChapter(ref, readAt: now, onlyTicked: ticked))
                continue
            }
            if !ticked {
                item.onlyTicked = false
                item.readBeforeTick = nil
            } else if !item.onlyTicked && item.readBeforeTick == nil {
                item.readBeforeTick = item.readAt
            }
            item.readAt = now
        }
        ReadingDay.markToday(in: context, now: now, zone: zone)
        return context.keep()
    }

    /// Haken im Plan zurückgenommen (der Plan selbst weiß es schon): Das Kapitel gilt wieder als ungelesen, außer es wurde auch
    /// unabhängig davon gelesen oder ist in einem anderen Durchgang abgehakt. Der Lesetag bleibt.
    @discardableResult
    static func untick(_ refs: [ChapterRef], in context: ModelContext) -> Bool {
        let elsewhere = ((try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? []).reduce(into: Set<ChapterRef>()) { $0.formUnion($1.readChapters) }
        let gone = Set(refs).subtracting(elsewhere)
        for item in (try? context.fetch(FetchDescriptor<ReadChapter>())) ?? [] where gone.contains(item.ref) {
            if item.onlyTicked {
                context.delete(item)
            } else if let before = item.readBeforeTick {
                item.readAt = before
                item.readBeforeTick = nil
            }
        }
        return context.keep()
    }

    /// Plan beendet: Sein Fortschritt geht, die gelesenen Kapitel bleiben gelesen und hängen an keinem Haken mehr.
    static func stop(_ enrollment: PlanEnrollment, in context: ModelContext) {
        let read = enrollment.readChapters
        context.delete(enrollment)
        for item in (try? context.fetch(FetchDescriptor<ReadChapter>())) ?? [] where read.contains(item.ref) {
            item.onlyTicked = false
            item.readBeforeTick = nil
        }
        context.keep()
    }

    /// Gelesene Kapitel aus dem Verlauf und aus allen Plänen.
    static func allRead(chapters: [ReadChapter], enrollments: [PlanEnrollment]) -> Set<ChapterRef> {
        enrollments.reduce(into: Set(chapters.map(\.ref))) { $0.formUnion($1.readChapters) }
    }

    /// Je Buch der Tag, an dem zuletzt darin gelesen wurde. Kapitel aus Plänen ohne eigenen Eintrag zählen am Kalendertag ihres Plan-Tags.
    static func lastRead(chapters: [ReadChapter], enrollments: [PlanEnrollment], calendar: Calendar = TextLanguage.calendar) -> [String: Date] {
        var result: [String: Date] = [:]
        func note(_ book: String, _ date: Date) { result[book] = max(result[book] ?? .distantPast, date) }
        for item in chapters { note(item.book, item.readAt) }
        for enrollment in enrollments {
            guard let plan = enrollment.plan else { continue }
            let parts = enrollment.doneParts.compactMap { part in part.split(separator: ":").first.flatMap { Int($0) } }
            let days = Set(enrollment.completedDays + parts)
            for day in days {
                let date = calendar.date(byAdding: .day, value: day, to: enrollment.progress.startDate) ?? enrollment.progress.startDate
                for ref in plan.days[safe: day]?.chapters ?? [] { note(ref.book, min(date, CoreClock.now)) }
            }
        }
        return result
    }
}

/// Einmalige Umstellungen alter Daten beim ersten Start einer neuen Fassung. Nichts geht verloren.
@MainActor
enum Upgrade {
    /// Bewusst ohne „bibel.“ am Anfang: „Alle Daten löschen“ lässt den Merker stehen, sonst würden danach gesetzte
    /// Markierungen beim nächsten Start noch einmal umgerechnet.
    static let numberingKey = "lucevia.numbering"
    static let numbering = 2

    static func run(in context: ModelContext, defaults: UserDefaults = .standard, translation: Translation = Prefs.translation) {
        fillDayKeys(in: context)
        guard defaults.integer(forKey: numberingKey) < numbering else { return }
        do {
            // Lassen sich die Einträge gerade nicht lesen, gilt die Umrechnung nicht als erledigt.
            try renumberMarks(in: context, translation: translation)
            try context.save()
            // Erst nach dem Speichern merken: Bricht der Start ab, läuft die Umrechnung beim nächsten Mal von vorn.
            defaults.set(numbering, forKey: numberingKey)
        } catch {
            context.rollback()
        }
    }

    private static func fillDayKeys(in context: ModelContext) {
        let old = ((try? context.fetch(FetchDescriptor<ReadingDay>())) ?? []).filter { $0.key.isEmpty }
        let plans = ((try? context.fetch(FetchDescriptor<PlanEnrollment>())) ?? []).filter { $0.startKey.isEmpty }
        guard !old.isEmpty || !plans.isEmpty else { return }
        for day in old { day.key = day.dayKey }
        for plan in plans { plan.startKey = DayKey.string(plan.startDate) }
        // Geht das nicht, ist nichts verloren: Beim nächsten Start läuft es noch einmal, bis dahin rechnet die App mit den alten Angaben.
        try? context.save()
    }

    /// Setzt alte Markierungen auf denselben Vers in der heutigen Zählung. Alt gezählt wurde wie in der Ausgabe, die
    /// eingestellt ist. Fallen zwei Einträge auf einen Vers, werden sie zusammengeführt.
    static func renumberMarks(in context: ModelContext, translation: Translation) throws {
        let table = Renumbering.load(translation)
        let marks = try context.fetch(FetchDescriptor<VerseMark>())
            // Bei gleichem Zeitpunkt entscheidet die alte Stelle: Der Speicher liefert keine feste Reihenfolge.
            .sorted { ($0.changedAt, $0.ref, $0.created) < ($1.changedAt, $1.ref, $1.created) }
        guard !table.isEmpty, !marks.isEmpty else { return }
        var kept: [VerseRef: VerseMark] = [:]
        for mark in marks {
            let ref = Renumbering.convert(mark.ref, table: table)
            guard let other = kept[ref] else {
                mark.chapter = ref.chapter
                mark.verse = ref.verse
                kept[ref] = mark
                continue
            }
            if mark.isHighlighted { other.colorIndex = mark.colorIndex }
            if mark.hasNote { other.note = other.hasNote ? other.note + "\n" + mark.note : mark.note }
            other.bookmarked = other.bookmarked || mark.bookmarked
            other.created = min(other.created, mark.created)
            other.changedAt = max(other.changedAt, mark.changedAt)
            context.delete(mark)
        }
    }
}

/// „Alle Daten löschen“: jeder Eintrag und jede Einstellung der App. Es bleiben nur Sprache der App und das Abo (bei Apple).
@MainActor
enum AppReset {
    /// `false`: Es ließ sich nicht löschen, dann bleibt alles, auch die Einstellungen.
    @discardableResult
    static func deleteEverything(in context: ModelContext, defaults: UserDefaults = .standard,
                                 by write: @escaping (ModelContext) throws -> Void = { try $0.save() }) -> Bool {
        func wipe<T: PersistentModel>(_ type: T.Type) throws {
            for item in try context.fetch(FetchDescriptor<T>()) { context.delete(item) }
        }
        // Lässt sich eine Art von Einträgen nicht lesen, wäre sie sonst noch da, obwohl „gelöscht“ dasteht.
        let isGone = context.keep { context in
            try wipe(VerseMark.self)
            try wipe(Prayer.self)
            try wipe(PlanEnrollment.self)
            try wipe(ReadingDay.self)
            try wipe(ReadChapter.self)
            try write(context)
        }
        guard isGone else { return false }
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix("bibel.") {
            defaults.removeObject(forKey: key)
        }
        defaults.set(Upgrade.numbering, forKey: Upgrade.numberingKey)
        defaults.removeObject(forKey: LookVariant.storageKey)
        return true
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

    static func setLastChapter(_ ref: ChapterRef, defaults: UserDefaults = .standard) {
        defaults.set(ref.book, forKey: lastBookKey)
        defaults.set(ref.chapter, forKey: lastChapterKey)
    }
}

/// Gratis-Grenzen (ehrlich: Bibeltext, Suche, Tagesvers, Markieren und Lesezeichen sind immer frei).
enum FreeLimits {
    static let notes = 5
    static let activePlans = 1
    static let prayers = 1

    /// Ist die Grenze erreicht? Dann steht „Plus“ schon da, bevor jemand tippt.
    static func isReached(_ count: Int, _ limit: Int, hasAccess: Bool) -> Bool { !hasAccess && count >= limit }
}
