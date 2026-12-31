import XCTest
import PhotoCore
@testable import BibelGlaube

/// Neue Gestaltung: ein Plan mit offenen Tagen und eine Suche ohne Treffer.
final class BoldStatesTests: XCTestCase {
    private let calendar = TextLanguage.calendar

    private func day(_ month: Int, _ day: Int, _ year: Int = 2026) throws -> Date {
        try XCTUnwrap(calendar.inGregorian.date(from: DateComponents(year: year, month: month, day: day)))
    }

    /// Psalmen in 30 Tagen: Tag 5 und 6 sind offen, heute ist Tag 7, Psalm 21 und 22 sind gelesen.
    func testBacklogNamesBothWays() throws {
        let plan = try XCTUnwrap(PlanCatalog.plan("psalmen30"))
        let progress = PlanProgress(length: plan.length, startDate: try day(12, 21), completed: [0, 1, 2, 3])
        let read: Set<Int> = [21, 22]
        let made = PlanBacklog.make(plan: plan, progress: progress, now: try day(12, 27)) { index, ref in
            index == 4 && read.contains(ref.chapter)
        }
        let backlog = try XCTUnwrap(made)
        XCTAssertEqual(backlog.current, 4)
        XCTAssertEqual(backlog.passage, ChapterRef.range("PSA", 23, 25))
        XCTAssertEqual(backlog.days, [4, 5, 6])
        XCTAssertEqual(backlog.chapters, 13)
        XCTAssertEqual(backlog.delay, 2)
        XCTAssertEqual(backlog.end, try day(1, 19, 2027))
        XCTAssertEqual(backlog.laterEnd, try day(1, 21, 2027))
    }

    func testBacklogOnlyWithOpenDaysAndNoPastEnd() throws {
        let plan = try XCTUnwrap(PlanCatalog.plan("anfang5"))
        let start = try day(12, 1)
        let onTime = PlanProgress(length: plan.length, startDate: start, completed: [0])
        XCTAssertNil(PlanBacklog.make(plan: plan, progress: onTime, now: try day(12, 2)) { _, _ in false })
        // Heute schon gelesen, gestern fehlt: Der heutige Tag zählt nicht mit.
        let gap = PlanProgress(length: plan.length, startDate: start, completed: [0, 2])
        let one = try XCTUnwrap(PlanBacklog.make(plan: plan, progress: gap, now: try day(12, 3)) { _, _ in false })
        XCTAssertEqual(one.days, [1])
        XCTAssertEqual(one.chapters, 1)
        // Der Plan ist nach Kalender längst vorbei: kein Ende in der Vergangenheit versprechen.
        let late = try XCTUnwrap(PlanBacklog.make(plan: plan, progress: onTime, now: try day(12, 20)) { _, _ in false })
        XCTAssertNil(late.end)
        XCTAssertEqual(late.days, [1, 2, 3, 4])
        XCTAssertEqual(late.laterEnd, try day(12, 23))
    }

    func testSuggestedWay() {
        XCTAssertEqual(BacklogWay.suggested(delay: 0), .catchUp)
        XCTAssertEqual(BacklogWay.suggested(delay: 1), .catchUp)
        XCTAssertEqual(BacklogWay.suggested(delay: 2), .shift)
    }

    private var bible: BibleText {
        BibleText(translation: .luther1912, contents: [
            "PSA\t25\t17\tDie Angst meines Herzens ist groß.",
            "PSA\t48\t6\tZittern und Ängste.",
            "PSA\t130\t4\tDenn bei dir ist die Vergebung.",
            "PSA\t111\t4\tDer barmherzige HERR.",
            "PRO\t1\t1\tWein und Brot in Zukunft."
        ].joined(separator: "\n"))
    }

    func testNearCutsTheWordBackToOneInTheBible() {
        XCTAssertEqual(bible.search("Angstzustände").total, 0)
        XCTAssertEqual(bible.near("Angstzustände"), [SearchNear(part: "Angst", rest: "zustände", count: 2)])
        XCTAssertEqual(bible.near("Vergebungsbereitschaft").first?.part, "Vergebung")
        // Vertippt: mindestens die Hälfte des Worts.
        XCTAssertEqual(bible.near("barmhärzig").first?.part, "barmh")
    }

    func testNearOffersNothingSilly() {
        XCTAssertTrue(bible.near("Computer").isEmpty)
        XCTAssertTrue(bible.near("Zitronenkuchen").isEmpty, "„Zit“ hilft niemandem")
        XCTAssertTrue(bible.near("99").isEmpty)
        XCTAssertTrue(bible.near("  ").isEmpty)
    }

    func testNearSplitsSeveralWordsRarestFirst() {
        let found = bible.near("Angst Zukunft Zukunft")
        XCTAssertEqual(found.map(\.part), ["Zukunft", "Angst"])
        XCTAssertEqual(found.map(\.count), [1, 2])
        XCTAssertTrue(found.allSatisfy { $0.rest.isEmpty })
    }

    @MainActor
    func testTopicWithTheWordComesFirst() {
        let near = [SearchNear(part: "Angst", rest: "zustände", count: 128)]
        let topics = NoHitsView.topics(for: near) { $0.id == "peace" ? "Gegen die Angst" : $0.id }
        XCTAssertEqual(topics.map(\.id), ["peace", "comfort", "fear"])
        XCTAssertEqual(NoHitsView.topics(for: []).count, 3)
    }
}
