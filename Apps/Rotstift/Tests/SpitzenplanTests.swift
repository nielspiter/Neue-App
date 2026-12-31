import XCTest
import SwiftData
import PhotoCore
@testable import Rotstift

/// Spitzenplan vom 30.12.2026: Kalender, Ziffern anderer Tastaturen, Rückgängig statt Nachfrage, stilles Speichern.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private var store: ModelContainer!

    override func setUp() async throws {
        store = try ModelContainer(for: Correction.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        GoalLog.clear()
    }

    private func demo() throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoRechnen", withExtension: "json"))
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    func testDatesStayGregorian() {
        // 15. Januar 2027; im islamischen Kalender wäre es das Jahr 1448.
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let islamic = Date.FormatStyle(calendar: Calendar(identifier: .islamicUmmAlQura)).year()
        XCTAssertTrue(date.local(islamic).contains("2027"))
    }

    func testAnswerReadsOtherDigits() {
        XCTAssertFalse(AnswerCheck.readings(of: "56").isEmpty)
        XCTAssertEqual(AnswerCheck.readings(of: "\u{0665}\u{0666}"), AnswerCheck.readings(of: "56"))
        XCTAssertEqual(AnswerCheck.readings(of: "\u{0661}\u{066B}\u{0665}"), AnswerCheck.readings(of: "1.5"))
        XCTAssertEqual(SumReader.plain("5\u{00B2}"), "5\u{00B2}", "Hochzahlen bleiben")
    }

    func testSolveMomentTakesAboutOneSecond() {
        // 120 ms vor der ersten Stufe (`ThinkPage.check`).
        XCTAssertLessThanOrEqual(120 + SolveStep.timeline.map(\.wait).reduce(0, +), 1000)
    }

    func testDeletedWorkComesBack() throws {
        let context = store.mainContext
        let work = Correction(analysis: try demo(), photo: Data([1]), learner: .tortoise, pages: [Data([2])])
        work.understoodAt = Date(timeIntervalSince1970: 1_800_000_000)
        context.insert(work)
        try context.save()
        let id = work.id
        let center = UndoCenter()

        center.delete(work, in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Correction>()).count, 0)
        XCTAssertNotNil(center.offer)

        center.undo(in: context)
        let back = try XCTUnwrap(try context.fetch(FetchDescriptor<Correction>()).first)
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.learner, .tortoise)
        XCTAssertEqual(back.photo, Data([1]))
        XCTAssertEqual(back.pages, [Data([2])])
        XCTAssertEqual(back.understoodAt, Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertNil(center.offer)
    }

    /// Lässt sich das Löschen nicht sichern, bleiben die Arbeit und ihre Erinnerung.
    func testDeleteThatFailsKeepsTheWork() throws {
        struct Full: Error {}
        let context = store.mainContext
        let work = Correction(analysis: try demo(), photo: nil, learner: .hare)
        context.insert(work)
        try context.save()
        var cancelled: [String] = []
        let isGone = FollowUp.delete([work], in: context, cancel: { cancelled += $0 }, saving: { _ in throw Full() })
        XCTAssertFalse(isGone)
        XCTAssertEqual(cancelled, [])
        XCTAssertEqual(try context.fetch(FetchDescriptor<Correction>()).count, 1)
    }

    func testNoUndoInsideTheFreshResult() throws {
        let context = store.mainContext
        let work = Correction(analysis: try demo(), photo: nil, learner: .hare)
        context.insert(work)
        let center = UndoCenter()
        center.delete(work, in: context, offers: false)
        XCTAssertNil(center.offer)
    }

    func testFailedSaveIsReported() {
        struct Full: Error {}
        XCTAssertFalse(ResultDraft.persist { throw Full() })
        XCTAssertTrue(ResultDraft.persist {})
    }
}
