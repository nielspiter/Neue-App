import XCTest
import PhotoCore
@testable import Formwerk

final class FormwerkTests: XCTestCase {
    private func demo() throws -> PhysiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCheckIn", withExtension: "json"))
        return try JSONDecoder().decode(PhysiqueAnalysis.self, from: Data(contentsOf: url))
    }

    private func plan(_ values: [String: String]) -> BodyPlan {
        BodyPlan.make(from: OnboardingAnswers(values: values))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.focus.count, 3)
        // Rücken und Gesäß sind ohne Rückenfoto nicht sichtbar (0) und zählen nicht.
        XCTAssertEqual(analysis.visibleRegions.map(\.region), ["shoulders", "chest", "arms", "core", "legs"])
        XCTAssertEqual(analysis.formIndex, (3.5 + 6.5 + 6 + 3.5 + 7.5) / 5, accuracy: 0.001)
        XCTAssertEqual(analysis.bodyFat.mid, 18)
    }

    func testUnusableIssues() throws {
        var analysis = try demo()
        analysis.issue = "looks_underage"
        XCTAssertFalse(analysis.isUsable)
        analysis.issue = "none"
        analysis.usable = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testPlanFromAnswers() {
        let year = Calendar.current.component(.year, from: .now) - 30
        let p = plan(["goal": "muscle", "sex": "male", "birthYear": String(year), "height": "180", "weight": "80",
                      "trainingDays": "4", "rhythm": "2", "bodyFeel": "good", "numbers": "show", "focusWish": "arms,back"])
        XCTAssertEqual(p.goal, .muscle)
        XCTAssertEqual(p.age, 30)
        XCTAssertEqual(p.trainingDays, 4)
        XCTAssertEqual(p.focusWish, ["arms", "back"])
        XCTAssertFalse(p.hideBodyFat)
        XCTAssertFalse(p.wellbeingCaution)
        XCTAssertEqual(p.proteinLow, 130)
        XCTAssertEqual(p.proteinHigh, 160)
        // Startbild + alle zwei Wochen bis Woche 12 = 7 Termine.
        XCTAssertEqual(p.checkInDates.count, 7)
    }

    func testBodyImageStruggleHidesNumbers() {
        let p = plan(["bodyFeel": "struggle"])
        XCTAssertTrue(p.hideBodyFat)
        XCTAssertTrue(p.wellbeingCaution)
        XCTAssertTrue(plan(["bodyFeel": "skip"]).wellbeingCaution)
    }

    func testCareForLowBMIAndVeryLowBodyFat() {
        let lean = plan(["sex": "male", "height": "180", "weight": "75"])
        XCTAssertFalse(lean.needsCare(bodyFat: BodyFatRange(low: 13, high: 17)))
        XCTAssertTrue(lean.needsCare(bodyFat: BodyFatRange(low: 6, high: 9)))
        let female = plan(["sex": "female", "height": "168", "weight": "60"])
        XCTAssertTrue(female.needsCare(bodyFat: BodyFatRange(low: 14, high: 18)))
        let underweight = plan(["sex": "female", "height": "175", "weight": "52"])
        XCTAssertTrue(underweight.lowBMI)
        XCTAssertTrue(underweight.needsCare(bodyFat: nil))
    }

    func testRhythmAndTooSoon() {
        let p = plan(["rhythm": "4"])
        let last = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(p.nextCheckIn(after: last).timeIntervalSince(last), 28 * 24 * 3600, accuracy: 3700)
        XCTAssertTrue(CheckInMath.isTooSoon(last: Date().addingTimeInterval(-24 * 3600)))
        XCTAssertFalse(CheckInMath.isTooSoon(last: Date().addingTimeInterval(-5 * 24 * 3600)))
        XCTAssertFalse(CheckInMath.isTooSoon(last: nil))
        XCTAssertEqual(plan(["rhythm": "3"]).rhythmWeeks, 2)
    }

    func testRegionDeltasOnlyForRegionsSeenTwice() throws {
        let before = try demo()
        var after = before
        after.regions = after.regions.map { rating in
            var r = rating
            if r.region == "shoulders" { r.score = 7 }
            if r.region == "back" { r.score = 6 }
            return r
        }
        let deltas = CheckInMath.regionDeltas(from: before, to: after)
        XCTAssertNil(deltas.first { $0.region == "back" })
        XCTAssertEqual(deltas.first { $0.region == "shoulders" }?.after, 7)
    }

    func testContextForAI() {
        let p = plan(["sex": "female", "height": "170", "weight": "64.5", "bodyFeel": "struggle"])
        let context = AppRecipe.analysisContext(plan: p, previous: nil)
        XCTAssertEqual(context["sex"], "female")
        XCTAssertEqual(context["weight_kg"], "64.5")
        XCTAssertEqual(context["hide_body_fat"], "yes")
        XCTAssertNil(context["previous_body_fat"])
        // Nur Schlüssel, die der Vermittler annimmt.
        for key in context.keys { XCTAssertNotNil(key.range(of: "^[a-z_]{1,40}$", options: .regularExpression)) }
    }

    func testLevelsInWordsNotNumbers() {
        XCTAssertEqual(RegionLevel(score: 2), .room)
        XCTAssertEqual(RegionLevel(score: 4), .balanced)
        XCTAssertEqual(RegionLevel(score: 6.5), .balanced)
        XCTAssertEqual(RegionLevel(score: 7), .ahead)
        XCTAssertFalse(RegionLevel.ahead.title.contains("10"))
    }

    func testSmallChangesCountAsSame() {
        // Eine Stufe Unterschied ist Schwankung der Schätzung, keine Veränderung (F4).
        for after in [4.5, 5, 6.5, 7, 7.5] { XCTAssertEqual(Trend(before: 6, after: after), .same) }
        XCTAssertEqual(Trend(before: 6, after: 8), .up)
        XCTAssertEqual(Trend(before: 6, after: 4), .down)
        let a = BodyFatRange(low: 16, high: 20)
        XCTAssertEqual(BodyFatChange.text(before: a, after: BodyFatRange(low: 15, high: 20)), T("bfchange.same"))
        // Spannen, die sich überlappen oder berühren, können denselben Wert meinen (F3).
        for low in 12...20 { XCTAssertEqual(BodyFatChange.step(before: a, after: BodyFatRange(low: Double(low), high: Double(low) + 4)), 0, "\(low)") }
        XCTAssertEqual(BodyFatChange.text(before: a, after: BodyFatRange(low: 13, high: 17)), T("bfchange.same"))
        XCTAssertEqual(BodyFatChange.text(before: a, after: BodyFatRange(low: 11, high: 15)), T("bfchange.lower"))
        // Innerhalb der Schwankung keine zwei Spannen mit Pfeil.
        XCTAssertEqual(BodyFatChange.spans(before: BodyFatRange(low: 17, high: 21), after: BodyFatRange(low: 16, high: 20)), T("bfchange.same"))
        XCTAssertTrue(BodyFatChange.spans(before: BodyFatRange(low: 21, high: 25), after: BodyFatRange(low: 16, high: 20)).contains("→"))
        XCTAssertEqual(BodyFatChange.text(before: a, after: BodyFatRange(low: 8, high: 12)), T("bfchange.muchLower"))
        XCTAssertEqual(BodyFatChange.text(before: a, after: BodyFatRange(low: 21, high: 25)), T("bfchange.higher"))
    }

    func testReminderFollowsRhythm() {
        var p = plan(["rhythm": "4"])
        p.rhythmWeeks = 4
        let last = Calendar.current.date(byAdding: .day, value: -1, to: .now)!
        let date = CheckInReminder.date(plan: p, last: last)
        let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: last), to: Calendar.current.startOfDay(for: date)).day
        XCTAssertEqual(days, 28)
        XCTAssertEqual(Calendar.current.component(.hour, from: date), 9)
        // Überfälliger Termin: morgen früh, nie in der Vergangenheit.
        let old = Calendar.current.date(byAdding: .day, value: -60, to: .now)!
        XCTAssertGreaterThan(CheckInReminder.date(plan: p, last: old), .now)
    }
}
