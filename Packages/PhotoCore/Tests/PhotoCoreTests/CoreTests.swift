import XCTest
@testable import PhotoCore

final class StreakTests: XCTestCase {
    let calendar = Calendar(identifier: .gregorian)

    func day(_ offset: Int, from now: Date) -> Date {
        calendar.date(byAdding: .day, value: offset, to: now)!
    }

    func testEmpty() {
        let result = Streaks.compute(dates: [], calendar: calendar)
        XCTAssertEqual(result.current, 0)
        XCTAssertEqual(result.best, 0)
    }

    func testCurrentIncludesYesterdayWhenTodayMissing() {
        let now = Date()
        let dates = [day(-1, from: now), day(-2, from: now), day(-3, from: now), day(-6, from: now)]
        let result = Streaks.compute(dates: dates, now: now, calendar: calendar)
        XCTAssertEqual(result.current, 3)
        XCTAssertEqual(result.best, 3)
    }

    func testBrokenStreak() {
        let now = Date()
        let dates = [day(-3, from: now), day(-4, from: now), day(-5, from: now), day(-6, from: now)]
        let result = Streaks.compute(dates: dates, now: now, calendar: calendar)
        XCTAssertEqual(result.current, 0)
        XCTAssertEqual(result.best, 4)
    }

    func testMultipleEntriesSameDay() {
        let now = Date()
        let result = Streaks.compute(dates: [now, now, day(-1, from: now)], now: now, calendar: calendar)
        XCTAssertEqual(result.current, 2)
    }
}

final class AgeGateTests: XCTestCase {
    func testAdult() {
        let year = Calendar.current.component(.year, from: .now)
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: year - 30, minimumAge: 18))
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: year - 18, minimumAge: 18))
        XCTAssertFalse(AgeGate.isOldEnough(birthYear: year - 17, minimumAge: 18))
    }
}

final class AnswersTests: XCTestCase {
    func testTypedAccess() {
        var answers = OnboardingAnswers()
        answers["weight"] = "72.5"
        answers["year"] = "1995"
        answers["allergies"] = "nuts,milk"
        XCTAssertEqual(answers.double("weight"), 72.5)
        XCTAssertEqual(answers.int("year"), 1995)
        XCTAssertEqual(answers.int("weight"), 72)
        XCTAssertEqual(answers.list("allergies"), ["nuts", "milk"])
        XCTAssertEqual(answers.list("missing"), [])
    }
}

final class AnalysisClientTests: XCTestCase {
    struct Sample: Decodable { let name: String }

    func testDemoModeReturnsSample() async throws {
        let client = AnalysisClient(appID: "x", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: Data(#"{"name":"Demo"}"#.utf8))
        XCTAssertTrue(client.isDemo)
        let result = try await client.analyze(Sample.self, imageJPEG: Data())
        XCTAssertEqual(result.name, "Demo")
    }

    func testNotConfiguredWithoutDemo() async {
        let client = AnalysisClient(appID: "x", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""))
        do {
            _ = try await client.analyze(Sample.self, imageJPEG: Data())
            XCTFail("expected error")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
    }
}
