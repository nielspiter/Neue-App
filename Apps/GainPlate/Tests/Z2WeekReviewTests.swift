import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0040 (D211): Wochenrückblick-Karte. Rechnung über `WeeklyDigest.summary`, hier Auswahl und Schutz.
final class Z2WeekReviewTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }()

    private func day(_ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 11, day: d, hour: h)) ?? .now
    }

    /// Montag, 30.11.2026: Woche davor = 23.11. bis 29.11.
    private var monday: Date { day(30, 8) }

    func testShowsOnlySundayAndMonday() {
        XCTAssertTrue(WeekReview.shows(now: day(29), calendar: calendar))   // Sonntag
        XCTAssertTrue(WeekReview.shows(now: day(30), calendar: calendar))   // Montag
        for d in 24...28 { XCTAssertFalse(WeekReview.shows(now: day(d), calendar: calendar)) }
        XCTAssertEqual(calendar.dateComponents([.day], from: WeekReview.range(now: monday, calendar: calendar).from,
                                               to: WeekReview.range(now: monday, calendar: calendar).to).day, 7)
    }

    func testCardValues() {
        let meals = [Meal(date: day(24), name: "A", kcal: 2000, protein: 100),
                     Meal(date: day(25), name: "B", kcal: 3000, protein: 100),
                     Meal(date: day(30, 9), name: "Heute", kcal: 9999, protein: 1)]
        let weights: [(date: Date, kg: Double)] = [(date: day(20, 7), kg: 65.0), (date: day(28, 7), kg: 65.6)]
        let c = WeekReview.content(meals: meals, weights: weights, plan: nil, state: .normal, now: monday, calendar: calendar)
        XCTAssertTrue(c.showsNumbers)
        XCTAssertEqual(c.loggedDays, 2)
        XCTAssertEqual(c.averageKcal, 2500, accuracy: 0.1)
        XCTAssertNotNil(c.weightChangeKg)
        XCTAssertEqual(c.sentence, T("s2.weekReview.few"))
    }

    func testEmptyWeek() {
        let c = WeekReview.content(meals: [], weights: [], plan: nil, state: .normal, now: monday, calendar: calendar)
        XCTAssertFalse(c.showsNumbers)
        XCTAssertEqual(c.loggedDays, 0)
        XCTAssertEqual(c.sentence, T("s2.weekReview.empty"))
    }

    func testProtectionAndFewNumbersHideNumbers() {
        let meals = (23...29).map { Meal(date: day($0), name: "M", kcal: 2000, protein: 80) }
        let weights: [(date: Date, kg: Double)] = [(date: day(20, 7), kg: 50.0), (date: day(28, 7), kg: 50.6)]
        for state in [GateState.protectionCase, GateState.fewNumbersOnly] {
            let c = WeekReview.content(meals: meals, weights: weights, plan: nil, state: state, now: monday, calendar: calendar)
            XCTAssertFalse(c.showsNumbers)
            XCTAssertNil(c.weightChangeKg)
            XCTAssertEqual(c.averageKcal, 0)
            XCTAssertEqual(c.sentence, T("p5.report.neutral"))
            XCTAssertFalse(c.sentence.contains(where: \.isNumber))
        }
        let normal = WeekReview.content(meals: meals, weights: weights, plan: nil, state: .normal, now: monday, calendar: calendar)
        XCTAssertEqual(normal.loggedDays, 7)
        XCTAssertEqual(normal.sentence, T("s2.weekReview.most"))
    }

    func testStage2GateUsesFactoryDefault() {
        let suite = UserDefaults(suiteName: "Z2WeekReviewTests")!
        suite.removePersistentDomain(forName: "Z2WeekReviewTests")
        XCTAssertEqual(WeekReview.isAvailable(defaults: suite), SurfaceStyle.stage2Default)
        suite.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(WeekReview.isAvailable(defaults: suite))
        suite.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(WeekReview.isAvailable(defaults: suite))
    }
}
