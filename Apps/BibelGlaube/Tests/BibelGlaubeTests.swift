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
