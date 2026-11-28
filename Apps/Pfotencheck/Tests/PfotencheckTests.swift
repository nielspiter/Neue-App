import XCTest
@testable import Pfotencheck

final class PfotencheckTests: XCTestCase {
    private func demo() throws -> PetCheckAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCheck", withExtension: "json"))
        return try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(Urgency(raw: analysis.urgency), .soon)
        XCTAssertEqual(analysis.possibleCauses.count, 3)
        XCTAssertFalse(analysis.warningSigns.isEmpty)
        XCTAssertEqual(analysis.bodyCondition.score, 0)
    }

    func testPoorPhotosAndFollowUpsDoNotCount() throws {
        var analysis = try demo()
        analysis.photoQuality = "good"
        XCTAssertTrue(Triage.countsAsCheck(analysis, isFollowUp: false))
        XCTAssertFalse(Triage.countsAsCheck(analysis, isFollowUp: true))
        analysis.photoQuality = "poor"
        XCTAssertFalse(Triage.countsAsCheck(analysis, isFollowUp: false))
        // Schlechtes Foto heißt trotzdem nie "nur beobachten".
        analysis.urgency = "watch"
        XCTAssertGreaterThanOrEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .soon)
    }

    func testAnswersTextForTheVet() {
        XCTAssertEqual(Triage.answersText(since: "", general: "", flags: ""), "")
        let text = Triage.answersText(since: "week", general: "quiet", flags: "bleeding")
        XCTAssertTrue(text.contains(T("report.since.week")))
        XCTAssertTrue(text.contains(T("report.general.quiet")))
        XCTAssertTrue(text.contains(T("flag.bleeding")))
    }

    func testRedFlagAlwaysMeansEmergency() {
        var session = CheckSession()
        session.flags = ["poison"]
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .emergency)
    }

    func testAnswersCanOnlyRaiseUrgency() throws {
        var analysis = try demo()
        analysis.urgency = "watch"
        var session = CheckSession()
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: Triage.floor(session: session, species: .dog, ageGroup: .adult)), .watch)
        session.general = "ill"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: Triage.floor(session: session, species: .dog, ageGroup: .adult)), .today)
        analysis.urgency = "emergency"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .emergency)
    }

    func testFragileAnimalsAreRatedStricter() {
        var session = CheckSession()
        session.general = "quiet"
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .soon)
        XCTAssertEqual(Triage.floor(session: session, species: .rabbit, ageGroup: .adult), .today)
        XCTAssertEqual(Triage.floor(session: session, species: .cat, ageGroup: .senior), .today)
    }

    func testLongLastingProblemAndPoorPhotoAreNeverJustWatch() throws {
        var analysis = try demo()
        analysis.urgency = "watch"
        var session = CheckSession()
        session.since = "week"
        XCTAssertEqual(Triage.floor(session: session, species: .cat, ageGroup: .adult), .soon)
        analysis.photoQuality = "poor"
        XCTAssertEqual(Triage.finalUrgency(analysis: analysis, floor: .watch), .soon)
    }

    func testUnknownUrgencyIsTreatedCarefully() {
        XCTAssertEqual(Urgency(raw: "irgendwas"), .soon)
        XCTAssertTrue(Urgency.emergency > .today && Urgency.today > .soon && Urgency.soon > .watch)
    }

    func testFollowUpDate() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertNil(Triage.followUpDate(from: start, days: 3, urgency: .emergency))
        XCTAssertNil(Triage.followUpDate(from: start, days: 0, urgency: .watch))
        let date = try? XCTUnwrap(Triage.followUpDate(from: start, days: 3, urgency: .soon))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: start, to: date ?? start).day, 3)
    }

    func testCheckupInterval() {
        let now = Date()
        XCTAssertNil(Triage.estimatedLastCheckup(answer: "unknown", now: now))
        let last = Triage.estimatedLastCheckup(answer: "lt12", now: now)
        let next = Triage.nextCheckup(last: last, ageGroup: .adult)
        XCTAssertNotNil(next)
        XCTAssertGreaterThan(next ?? now, now)
        XCTAssertEqual(Triage.checkupIntervalMonths(.senior), 6)
    }

    func testSpeciesSpecificRedFlags() {
        XCTAssertTrue(Triage.redFlags(for: .dog).contains { $0.id == "belly" })
        XCTAssertTrue(Triage.redFlags(for: .rabbit).contains { $0.id == "rabbit_food" })
        XCTAssertFalse(Triage.redFlags(for: .cat).contains { $0.id == "belly" })
    }

    func testPlanSteps() {
        let steps = CheckPlan.steps(level: .today, followUp: Date().addingTimeInterval(86_400 * 3), vetVisited: false, followUpDone: false)
        XCTAssertEqual(steps.map(\.id), ["check", "vet", "follow", "done"])
        XCTAssertEqual(steps[1].state, .current)
        let watch = CheckPlan.steps(level: .watch, followUp: nil, vetVisited: false, followUpDone: false)
        XCTAssertEqual(watch.map(\.id), ["check", "done"])
        XCTAssertEqual(watch.last?.state, .done)
    }
}
