import XCTest
import PhotoCore
@testable import Briefklar

final class BriefklarTests: XCTestCase {
    private func demo() throws -> LetterAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        return try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.sender.kind, "tax_office")
        XCTAssertEqual(analysis.steps.count, 4)
        XCTAssertEqual(analysis.urgencyLevel, .medium)
        XCTAssertTrue(analysis.reply.needed)
        XCTAssertNotNil(analysis.deadlineDate)
    }

    func testDemoDataMovesDeadlineIntoFuture() throws {
        let data = try XCTUnwrap(BriefklarApp.demoData())
        let analysis = try JSONDecoder().decode(LetterAnalysis.self, from: data)
        let deadline = try XCTUnwrap(analysis.deadlineDate)
        XCTAssertEqual(Letters.daysLeft(until: deadline), 21)
    }

    func testParseDay() {
        XCTAssertNotNil(Letters.parseDay("2026-12-24"))
        XCTAssertNil(Letters.parseDay(""))
        XCTAssertNil(Letters.parseDay("24.12.2026"))
        XCTAssertNil(Letters.parseDay("2026-13-01"))
        let date = Letters.parseDay("2026-02-03")!
        XCTAssertEqual(Letters.dayString(date), "2026-02-03")
    }

    func testDaysLeft() {
        let now = Letters.parseDay("2026-11-27")!
        XCTAssertEqual(Letters.daysLeft(until: Letters.parseDay("2026-11-27")!, now: now), 0)
        XCTAssertEqual(Letters.daysLeft(until: Letters.parseDay("2026-12-04")!, now: now), 7)
        XCTAssertEqual(Letters.daysLeft(until: Letters.parseDay("2026-11-25")!, now: now), -2)
    }

    func testRoadmapStates() {
        XCTAssertEqual(Letters.roadmapStates(stepCount: 3, completed: 1), [.done, .current, .upcoming])
        XCTAssertEqual(Letters.roadmapStates(stepCount: 2, completed: 2), [.done, .done])
    }

    func testTint() {
        XCTAssertEqual(Letters.tint(days: 2, urgency: .low), .red)
        XCTAssertEqual(Letters.tint(days: 10, urgency: .low), .orange)
        XCTAssertEqual(Letters.tint(days: 30, urgency: .high), .green)
        XCTAssertEqual(Letters.tint(days: nil, urgency: .high), .red)
    }

    func testUnusableWhenNoLetter() throws {
        var analysis = try demo()
        analysis.isLetter = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testAdviceCentersPerCountry() {
        let de = AdviceCenters.list(topic: "debt", level: "lawyer", country: "DE")
        XCTAssertTrue(de.contains { $0.url?.host == "www.meine-schulden.de" })
        XCTAssertTrue(de.contains { $0.url?.host == "anwaltauskunft.de" })
        let at = AdviceCenters.list(topic: "tenancy", level: "advice_center", country: "AT")
        XCTAssertTrue(at.contains { $0.name == "Arbeiterkammer" })
        XCTAssertFalse(AdviceCenters.all(country: "DE").isEmpty)
        XCTAssertEqual(Set(AdviceCenters.all(country: "DE").map(\.name)).count, AdviceCenters.all(country: "DE").count)
    }
}
