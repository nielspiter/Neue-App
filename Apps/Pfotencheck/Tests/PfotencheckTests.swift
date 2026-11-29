import XCTest
import PhotoCore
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

    func testToxinListFindsWholeAndCompoundWords() {
        XCTAssertEqual(FoodSafety.matches(in: ["Weintrauben, kernlos"], species: .dog).first?.id, "grapes")
        XCTAssertTrue(FoodSafety.matches(in: ["Zutaten: Traubenzucker, Schweinefleisch, Reis"], species: .dog).isEmpty)
        XCTAssertEqual(FoodSafety.matches(in: ["Kaugummi mit Xylitol"], species: .dog).first?.urgency, .emergency)
        XCTAssertEqual(FoodSafety.matches(in: ["Taglilie im Strauß"], species: .cat).map(\.id), ["lily"])
        XCTAssertTrue(FoodSafety.matches(in: ["Taglilie im Strauß"], species: .dog).isEmpty)
        XCTAssertEqual(FoodSafety.matches(in: ["Rotwein"], species: .dog).first?.id, "alcohol")
        XCTAssertTrue(FoodSafety.matches(in: ["Weinstein, Rumpsteak"], species: .dog).isEmpty, "kurze Wörter nur als ganzes Wort")
        XCTAssertEqual(FoodSafety.matches(in: ["ein Glas Wein"], species: .dog).first?.id, "alcohol")
    }

    func testListOnlyTightensTheAIVerdict() throws {
        let json = #"{"is_readable": true, "product": "Keks", "item_type": "human_food", "ingredients_read": ["Mehl", "Rosinen"], "dangers": [], "verdict": "fine", "summary": "", "note": ""}"#
        let result = try JSONDecoder().decode(FoodCheckResult.self, from: Data(json.utf8))
        let verdict = FoodVerdict.make(result: result, typed: "", species: .dog)
        XCTAssertEqual(verdict.level, .dangerous)
        XCTAssertEqual(verdict.urgency, .emergency)
        let typedOnly = FoodVerdict.make(result: nil, typed: "Gurke", species: .dog)
        XCTAssertEqual(typedOnly.level, .unclear, "Die Liste allein sagt nie „unbedenklich“")
    }

    func testDemoFoodDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFood", withExtension: "json"))
        let result = try JSONDecoder().decode(FoodCheckResult.self, from: Data(contentsOf: url))
        XCTAssertEqual(FoodVerdict.make(result: result, typed: "", species: .dog).level, .dangerous)
    }

    func testMonthlyCheckFindsChangesAgainstOwnHistory() {
        let day: TimeInterval = 24 * 3600
        let created = Date(timeIntervalSince1970: 0)
        XCTAssertFalse(MonthlyCheck.isDue([], petCreated: created, now: created.addingTimeInterval(3 * day)))
        XCTAssertTrue(MonthlyCheck.isDue([], petCreated: created, now: created.addingTimeInterval(8 * day)))

        let first = CheckIn(date: created, appetite: "less", drinking: "normal", energy: "normal", weightKg: 10)
        XCTAssertTrue(MonthlyCheck.findings([first]).isEmpty, "einmal weniger Appetit ist noch kein Muster")
        XCTAssertFalse(MonthlyCheck.isDue([first], petCreated: created, now: created.addingTimeInterval(20 * day)))

        let second = CheckIn(date: created.addingTimeInterval(31 * day), appetite: "less", drinking: "more", energy: "normal", weightKg: 8.8)
        let findings = MonthlyCheck.findings([first, second])
        XCTAssertEqual(findings.first, "checkin.find.drinking")
        XCTAssertTrue(findings.contains("checkin.find.appetite"))
        XCTAssertTrue(findings.contains("checkin.find.weightDown"))
    }

    /// Messlatte Nr. 37, fester Testfall: Ein unsicherer Befund bleibt in Ergebnis, Akte, Liste und Praxis-Bericht unsicher.
    func testUncertainFindingStaysUncertainEverywhere() throws {
        var analysis = try demo()
        analysis.confidence = "high"
        analysis.photoQuality = "limited"
        XCTAssertEqual(analysis.confidenceLevel, .medium, "Eingeschränktes Foto ist nie recht sicher")
        analysis.photoQuality = "poor"
        XCTAssertEqual(analysis.confidenceLevel, .low)

        let check = HealthCheck(pet: nil, area: .skin, urgency: .soon, analysis: analysis, photo: nil)
        XCTAssertEqual(check.confidence, .low, "Akte und Liste lesen denselben Zustand wie das Ergebnis")
        XCTAssertTrue(check.reportHeader.hasSuffix(Confidence.low.title), "Praxis-Bericht nennt die Unsicherheit")

        analysis.photoQuality = "good"
        let sure = HealthCheck(pet: nil, area: .skin, urgency: .soon, analysis: analysis, photo: nil)
        XCTAssertEqual(sure.confidence, .high)
        XCTAssertTrue(sure.reportHeader.hasSuffix(Confidence.high.title))

        // Ältere Checks ohne gespeicherte Auswertung gelten nie als sicher.
        let legacy = HealthCheck(pet: nil, area: .skin, urgency: .soon, analysis: analysis, photo: nil)
        legacy.analysisData = nil
        XCTAssertEqual(legacy.confidence, .low)
    }
}
