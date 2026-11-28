import XCTest
import PhotoCore
@testable import Rasenrat

final class RasenratTests: XCTestCase {
    private func demo() throws -> LawnAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLawn", withExtension: "json"))
        return try JSONDecoder().decode(LawnAnalysis.self, from: Data(contentsOf: url))
    }

    private func profile(_ values: [String: String] = [:]) -> LawnProfile {
        LawnProfile(answers: OnboardingAnswers(values: values))
    }

    func testDemoDecodes() throws {
        let analysis = try demo().cleaned
        XCTAssertTrue(analysis.isUsable)
        XCTAssertFalse(analysis.isWeedPhoto)
        XCTAssertEqual(analysis.weeds.count, 2)
        XCTAssertEqual(analysis.problems.first?.problemKind, .moss)
        XCTAssertEqual(analysis.problems.first?.otherCauses.count, 2)
        XCTAssertEqual(analysis.confidence, "medium")
        XCTAssertEqual(LawnGrade.score(analysis.scores), 64)
    }

    func testScoreWeightsAndClamp() {
        XCTAssertEqual(LawnGrade.weights.map { $0.1 }.reduce(0, +), 100)
        XCTAssertEqual(LawnGrade.score(LawnScores(density: 10, color: 10, evenness: 10, weedFree: 10, mossFree: 10)), 100)
        XCTAssertEqual(LawnGrade.score(LawnScores(density: 0, color: 0, evenness: 0, weedFree: 0, mossFree: 0)), 0)
        XCTAssertEqual(LawnGrade.score(LawnScores(density: 15, color: -3, evenness: 10, weedFree: 10, mossFree: 10)), 80)
    }

    func testLevels() {
        XCTAssertEqual(LawnGrade.level(92), .superb)
        XCTAssertEqual(LawnGrade.level(85), .superb)
        XCTAssertEqual(LawnGrade.level(70), .good)
        XCTAssertEqual(LawnGrade.level(50), .fair)
        XCTAssertEqual(LawnGrade.level(49), .poor)
        XCTAssertEqual(LawnGrade.weakest(LawnScores(density: 8, color: 7, evenness: 9, weedFree: 8, mossFree: 3)), "mossFree")
    }

    func testNatureFirstOrdering() throws {
        let cleaned = try demo().cleaned
        let clover = try XCTUnwrap(cleaned.weeds.first)
        XCTAssertEqual(clover.solutions.map(\.kind), [.natural, .byHand, .care])
        let dandelion = cleaned.weeds[1]
        XCTAssertEqual(dandelion.solutions.first?.kind, .natural)
    }

    func testNotALawnIsNotUsable() throws {
        var analysis = try demo()
        analysis.isLawn = false
        XCTAssertFalse(analysis.isUsable)
        analysis.isLawn = true
        analysis.view = "none"
        XCTAssertFalse(analysis.isUsable)
    }

    func testHemisphereShift() {
        XCTAssertEqual(Hemisphere.shift(3, southern: false), 3)
        XCTAssertEqual(Hemisphere.shift(3, southern: true), 9)
        XCTAssertEqual(Hemisphere.shift(9, southern: true), 3)
        XCTAssertEqual(Hemisphere.shift(12, southern: true), 6)
        XCTAssertTrue(Hemisphere.isSouthern("AU"))
        XCTAssertFalse(Hemisphere.isSouthern("DE"))
    }

    func testCalendarAdaptsToProblems() {
        let plain = CareCalendar.tasks(profile: profile(["use": "family"]), problems: [], southern: false)
        XCTAssertFalse(plain.contains { $0.id == "scarify" })
        XCTAssertTrue(plain.contains { $0.id == "aerate" })
        let mossy = CareCalendar.tasks(profile: profile(["use": "family"]), problems: ["moss", "grubs"], southern: false)
        XCTAssertTrue(mossy.contains { $0.id == "scarify" && $0.isFocus })
        XCTAssertTrue(mossy.contains { $0.id == "nematodes" })
        XCTAssertTrue(mossy.contains { $0.id == "soil_test" && $0.isFocus })
        let fresh = CareCalendar.tasks(profile: profile(["use": "new", "worries": "moss"]), problems: [], southern: false)
        XCTAssertFalse(fresh.contains { $0.id == "scarify" }, "Neuer Rasen wird im ersten Jahr nicht vertikutiert")
    }

    func testCalendarSouthernAndMonths() {
        let north = CareCalendar.tasks(profile: profile(), problems: [], southern: false)
        let south = CareCalendar.tasks(profile: profile(), problems: [], southern: true)
        let feedNorth = north.first { $0.id == "feed_spring" }
        let feedSouth = south.first { $0.id == "feed_spring" }
        XCTAssertEqual(feedNorth?.months, [3, 4])
        XCTAssertEqual(feedSouth?.months, [9, 10])
        XCTAssertTrue(CareCalendar.tasks(in: 7, of: north).contains { $0.id == "water" })
        // Jeder Monat außer höchstens zwei hat etwas zu tun.
        XCTAssertGreaterThanOrEqual((1...12).filter { !CareCalendar.tasks(in: $0, of: north).isEmpty }.count, 10)
    }

    func testAmounts() throws {
        let kg = try XCTUnwrap(CareCalendar.total(.gramsPerSquareMeter(20, 30), area: 150))
        XCTAssertEqual(kg.unit, "kg")
        XCTAssertEqual(kg.low, 3, accuracy: 0.001)
        XCTAssertEqual(kg.high, 4.5, accuracy: 0.001)
        let grams = try XCTUnwrap(CareCalendar.total(.gramsPerSquareMeter(20, 30), area: 20))
        XCTAssertEqual(grams.unit, "g")
        XCTAssertEqual(grams.high, 600, accuracy: 0.001)
        let water = try XCTUnwrap(CareCalendar.total(.litersPerSquareMeterWeekly(15), area: 100))
        XCTAssertEqual(water.low, 1500, accuracy: 0.001)
        XCTAssertNil(CareCalendar.total(.none, area: 100))
    }

    func testReminderDate() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 28)))
        let spring = CareTask(id: "feed_spring", months: [3, 4], symbol: "leaf", amount: .none)
        let date = try XCTUnwrap(CareCalendar.nextReminderDate(for: spring, after: now, calendar: calendar))
        XCTAssertEqual(calendar.component(.year, from: date), 2027)
        XCTAssertEqual(calendar.component(.month, from: date), 3)
        XCTAssertEqual(calendar.component(.day, from: date), 1)
        XCTAssertEqual(calendar.component(.hour, from: date), 9)
        let winter = CareTask(id: "winter_rest", months: [12, 1], symbol: "snowflake", amount: .none)
        let next = try XCTUnwrap(CareCalendar.nextReminderDate(for: winter, after: now, calendar: calendar))
        XCTAssertEqual(calendar.component(.month, from: next), 12)
        XCTAssertEqual(calendar.component(.year, from: next), 2026)
    }

    func testEveryTaskHasTextsAndReminderID() {
        let everything = CareCalendar.tasks(
            profile: profile(["use": "ornamental", "sun": "shady", "worries": "moss,bare"]),
            problems: ["moss", "grubs", "compaction"], southern: false
        )
        XCTAssertEqual(Set(everything.map(\.id)), Set(CareReminders.allTaskIDs))
        for task in everything {
            XCTAssertNotEqual(T(task.titleKey), task.titleKey, "Text fehlt: \(task.titleKey)")
            XCTAssertNotEqual(T(task.detailKey), task.detailKey, "Text fehlt: \(task.detailKey)")
        }
        for key in ["level.superb", "level.good", "level.fair", "level.poor", "method.natural", "method.by_hand", "method.care",
                    "score.weedFree", "lever.mossFree", "use.shade", "spread.many", "confidence.unsure", "height.long", "severity.high", "certainty.medium", "certainty.unsure"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }

    func testProfileDefaultsAndRoundTrip() {
        let empty = profile()
        XCTAssertEqual(empty.use, .family)
        XCTAssertEqual(empty.area, 150)
        var changed = profile(["use": "shade", "area": "420.0", "worries": "moss,none"])
        XCTAssertEqual(changed.worries, ["moss"])
        changed.mower = .robot
        var answers = OnboardingAnswers()
        changed.apply(to: &answers)
        let back = LawnProfile(answers: answers)
        XCTAssertEqual(back.use, .shade)
        XCTAssertEqual(back.area, 420)
        XCTAssertEqual(back.mower, .robot)
    }
}
