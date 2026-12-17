import XCTest
@testable import BibelGlaube

final class BibelGlaubeTests: XCTestCase {
    private func text(_ t: Translation) throws -> BibleText {
        try XCTUnwrap(Bible.text(t))
    }

    /// Wortlaut vollständig: Verszahlen wie in LIZENZ.md (66 Bücher).
    func testBibleTextsAreComplete() throws {
        XCTAssertEqual(try text(.luther1912).verseCount, 30966)
        XCTAssertEqual(try text(.bsb).verseCount, 30950)
        XCTAssertEqual(try text(.segond1910).verseCount, 31060)
        XCTAssertEqual(try text(.rv1909).verseCount, 30954)
        XCTAssertEqual(try text(.riveduta1927).verseCount, 30966)
        XCTAssertEqual(try text(.bpm).verseCount, 30959)
        XCTAssertEqual(try text(.statenvertaling).verseCount, 31100)
        XCTAssertEqual(try text(.gdanska1881).verseCount, 31073)
        XCTAssertEqual(Bible.books.count, 66)
        for book in Bible.books {
            XCTAssertEqual(try text(.luther1912).chapterCount(book.code), book.chapters, book.code)
        }
    }

    func testKnownVerse() throws {
        let ref = VerseRef(book: "JHN", chapter: 3, verse: 16)
        XCTAssertTrue(try text(.luther1912).text(ref)?.hasPrefix("Also hat Gott die Welt geliebt") == true)
        XCTAssertTrue(try text(.bsb).text(ref)?.hasPrefix("For God so loved the world") == true)
        XCTAssertTrue(try text(.segond1910).text(ref)?.hasPrefix("Car Dieu a tant aimé le monde") == true)
        XCTAssertTrue(try text(.rv1909).text(ref)?.hasPrefix("Porque de tal manera amó Dios al mundo") == true)
    }

    /// Jeder Tagesvers und jeder Themenvers steht in beiden Übersetzungen.
    func testDailyAndTopicVersesExist() throws {
        for t in Translation.allCases {
            let bible = try text(t)
            for ref in DailyVerse.list { XCTAssertNotNil(bible.text(ref), "\(t) \(ref)") }
            for topic in VerseTopic.all { for ref in topic.refs { XCTAssertNotNil(bible.text(ref), "\(t) \(ref)") } }
        }
    }

    /// Jeder Plan-Tag verweist nur auf vorhandene Kapitel, und kein Tag ist leer.
    func testPlansPointToExistingChapters() throws {
        let bible = try text(.luther1912)
        for plan in PlanCatalog.all {
            XCTAssertFalse(plan.days.isEmpty, plan.id)
            for day in plan.days {
                XCTAssertFalse(day.chapters.isEmpty, "\(plan.id) Tag \(day.index)")
                for c in day.chapters { XCTAssertFalse(bible.verses(c.book, c.chapter).isEmpty, "\(plan.id) \(c)") }
            }
        }
        XCTAssertEqual(PlanCatalog.plan("psalmen30")?.length, 30)
        XCTAssertEqual(PlanCatalog.plan("bibel365")?.days.flatMap(\.chapters).count, Bible.totalChapters)
    }

    func testSpreadCoversAllChaptersInOrder() {
        let chapters = Bible.chapters(of: "PSA")
        let days = ReadingPlan.spread(chapters, over: 30)
        XCTAssertEqual(days.flatMap(\.chapters), chapters)
        XCTAssertEqual(days.first?.label, "\(Bible.book("PSA")!.name) 1–5")
    }

    func testProgressBehindAndCatchUp() {
        let cal = Calendar(identifier: .gregorian)
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 10))!
        let start = cal.date(byAdding: .day, value: -5, to: now)!
        let p = PlanProgress(length: 30, startDate: start, completed: [0, 1])
        XCTAssertEqual(p.currentDay, 2)
        XCTAssertEqual(p.scheduledDay(now: now, calendar: cal), 5)
        XCTAssertEqual(p.behind(now: now, calendar: cal), 3)
        let caught = PlanProgress(length: 30, startDate: p.caughtUpStart(now: now, calendar: cal), completed: [0, 1])
        XCTAssertEqual(caught.scheduledDay(now: now, calendar: cal), 2)
        XCTAssertEqual(caught.behind(now: now, calendar: cal), 0)
    }

    /// „Heute fällig“: offen bis heute → fällig; vorgelesen → nicht fällig; fertig → nie fällig.
    func testDueToday() {
        let cal = Calendar(identifier: .gregorian)
        let now = cal.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 10))!
        let start = cal.date(byAdding: .day, value: -4, to: now)!
        XCTAssertTrue(PlanProgress(length: 30, startDate: start, completed: [0, 1, 2, 3]).isDue(now: now, calendar: cal))
        XCTAssertTrue(PlanProgress(length: 30, startDate: start, completed: [0, 1]).isDue(now: now, calendar: cal))
        XCTAssertFalse(PlanProgress(length: 30, startDate: start, completed: [0, 1, 2, 3, 4]).isDue(now: now, calendar: cal))
        XCTAssertFalse(PlanProgress(length: 3, startDate: start, completed: [0, 1, 2]).isDue(now: now, calendar: cal))
    }

    /// Ein Plan-Tag ist erst geschafft, wenn alle seine Kapitel einzeln abgehakt sind.
    func testPlanPartsCompleteDay() {
        let day = PlanDay(index: 4, chapters: [ChapterRef(book: "PSA", chapter: 21), ChapterRef(book: "PSA", chapter: 22)])
        let first = PlanParts.key(day: 4, day.chapters[0])
        let second = PlanParts.key(day: 4, day.chapters[1])
        XCTAssertFalse(PlanParts.dayComplete(day, done: [first]))
        XCTAssertTrue(PlanParts.dayComplete(day, done: [first, second]))
        XCTAssertFalse(PlanParts.dayComplete(day, done: [PlanParts.key(day: 3, day.chapters[0]), second]))
        XCTAssertFalse(PlanParts.dayComplete(PlanDay(index: 0, chapters: []), done: []))
    }

    func testPlanLengthBuckets() {
        XCTAssertEqual(PlanLength.of(days: 5), .week)
        XCTAssertEqual(PlanLength.of(days: 7), .week)
        XCTAssertEqual(PlanLength.of(days: 21), .weeks)
        XCTAssertEqual(PlanLength.of(days: 30), .month)
        XCTAssertEqual(PlanLength.of(days: 365), .long)
        for length in PlanLength.allCases {
            XCTAssertFalse(PlanCatalog.all.filter { PlanLength.of(days: $0.length) == length }.isEmpty, "\(length)")
        }
    }

    /// Buchrücken: kurze Pläne zeigen jeden Tag, lange höchstens 10 Rücken nach Anteil.
    func testSpinesShortAndLongPlans() {
        XCTAssertEqual(Spines.slots(length: 7), 7)
        XCTAssertEqual(Spines.slots(length: 365), Spines.maxSlots)
        XCTAssertTrue(Spines.isFilled(slot: 2, completed: [0, 2], length: 7))
        XCTAssertFalse(Spines.isFilled(slot: 1, completed: [0, 2], length: 7))
        XCTAssertFalse(Spines.isFilled(slot: 7, completed: [7], length: 7))
        // 15 von 30 Tagen = halber Plan = 5 von 10 Rücken.
        let half = Set(0..<15)
        XCTAssertTrue(Spines.isFilled(slot: 4, completed: half, length: 30))
        XCTAssertFalse(Spines.isFilled(slot: 5, completed: half, length: 30))
        XCTAssertEqual(Spines.slot(ofDay: 4, length: 7), 4)
        XCTAssertEqual(Spines.slot(ofDay: 29, length: 30), 9)
        XCTAssertEqual(Spines.slot(ofDay: 364, length: 365), 9)
        XCTAssertEqual(Spines.slot(ofDay: 0, length: 365), 0)
    }

    /// Tagesraster: kurze Pläne ganz, lange als Ausschnitt von 30 Tagen um den nächsten Tag.
    func testPlanCalendarWindow() {
        XCTAssertEqual(PlanCalendar.window(length: 7, current: 4), 0..<7)
        XCTAssertEqual(PlanCalendar.window(length: 31, current: 30), 0..<31)
        XCTAssertEqual(PlanCalendar.window(length: 365, current: 0), 0..<30)
        XCTAssertEqual(PlanCalendar.window(length: 365, current: 45), 30..<60)
        XCTAssertEqual(PlanCalendar.window(length: 365, current: nil), 360..<365)
        XCTAssertEqual(PlanCalendar.window(length: 0, current: nil), 0..<0)
    }

    func testFinishedPlan() {
        let p = PlanProgress(length: 3, startDate: .now, completed: [0, 1, 2])
        XCTAssertTrue(p.isFinished)
        XCTAssertEqual(p.fraction, 1)
    }

    func testSearchFindsShepherd() throws {
        let hits = try text(.luther1912).search("mein Hirte")
        XCTAssertTrue(hits.contains { $0.0 == VerseRef(book: "PSA", chapter: 23, verse: 1) })
    }

    func testDailyVerseChangesDaily() {
        let cal = Calendar(identifier: .gregorian)
        let a = cal.date(from: DateComponents(year: 2026, month: 12, day: 14))!
        let b = cal.date(byAdding: .day, value: 1, to: a)!
        XCTAssertNotEqual(DailyVerse.ref(for: a, calendar: cal), DailyVerse.ref(for: b, calendar: cal))
    }

    /// Sprachauswahl: Wahl wirkt sofort, „Wie das iPhone“ fällt auf eine der 8 Sprachen zurück.
    func testLanguageChoice() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        d.set("fr", forKey: AppLang.key)
        XCTAssertEqual(AppLang.current, "fr")
        XCTAssertEqual(Bible.book("JHN")?.name, T("book.JHN"))
        XCTAssertNotEqual(T("tab.today"), "tab.today", "fr.lproj fehlt im App-Paket")
        d.set("de", forKey: AppLang.key)
        XCTAssertEqual(Bible.book("JHN")?.name, "Johannes")
        XCTAssertEqual(VerseRef(book: "JHN", chapter: 3, verse: 16).label, "Johannes 3,16")
        d.set("", forKey: AppLang.key)
        XCTAssertTrue(AppLang.codes.contains(AppLang.current))
    }
}

final class RefParserTests: XCTestCase {
    func testTypedReferences() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        d.set("de", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Joh 3,16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("Joh 3,16")?.verse, 16)
        XCTAssertEqual(RefParser.parse("John 3:16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("1. Mose 1")?.chapter, ChapterRef(book: "GEN", chapter: 1))
        XCTAssertEqual(RefParser.parse("1 Kor 13")?.chapter, ChapterRef(book: "1CO", chapter: 13))
        XCTAssertEqual(RefParser.parse("Röm 8")?.chapter, ChapterRef(book: "ROM", chapter: 8))
        XCTAssertEqual(RefParser.parse("Mt 5")?.chapter, ChapterRef(book: "MAT", chapter: 5))
        XCTAssertEqual(RefParser.parse("psalm 23")?.chapter, ChapterRef(book: "PSA", chapter: 23))
        XCTAssertEqual(RefParser.parse("1 Joh 4")?.chapter, ChapterRef(book: "1JN", chapter: 4))
        XCTAssertNil(RefParser.parse("Joh 22"))
        XCTAssertNil(RefParser.parse("xyz 1"))
    }

    /// Kurzformen in den übrigen Sprachen: Name oder eindeutiger Anfang des Namens der gewählten Sprache.
    func testTypedReferencesOtherLanguages() {
        let d = UserDefaults.standard
        let before = d.string(forKey: AppLang.key)
        defer { d.set(before, forKey: AppLang.key) }
        d.set("fr", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Jean 3,16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("Jean 3,16")?.verse, 16)
        XCTAssertEqual(RefParser.parse("psau 23")?.chapter, ChapterRef(book: "PSA", chapter: 23))
        XCTAssertNil(RefParser.parse("Je 3"), "mehrdeutig: Jérémie / Jean")
        XCTAssertEqual(RefParser.parse("John 3:16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        d.set("es", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Juan 3:16")?.chapter, ChapterRef(book: "JHN", chapter: 3))
        XCTAssertEqual(RefParser.parse("Sal 23")?.chapter, ChapterRef(book: "PSA", chapter: 23))
        d.set("it", forKey: AppLang.key)
        XCTAssertEqual(RefParser.parse("Giov 3")?.chapter, ChapterRef(book: "JHN", chapter: 3))
    }
}
