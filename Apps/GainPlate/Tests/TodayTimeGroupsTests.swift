import XCTest
@testable import GainPlate

/// GP-0034 (D205): Gruppierung von „Heute eingetragen“ nach Tageszeit.
final class TodayTimeGroupsTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }

    private func meal(hour: Int, minute: Int = 0, kcal: Double = 400, name: String = "Reis") -> Meal {
        let when = cal.date(from: DateComponents(year: 2026, month: 12, day: 6, hour: hour, minute: minute)) ?? Date()
        return Meal(date: when, name: name, kcal: kcal, protein: 10, confidence: "manual")
    }

    func testBoundariesAreConstants() {
        XCTAssertEqual(TodayTimeGroups.breakfastHours, 5..<11)
        XCTAssertEqual(TodayTimeGroups.lunchHours, 11..<15)
        XCTAssertEqual(TodayTimeGroups.dinnerHours, 17..<22)
    }

    func testBoundaryHours() {
        let expected: [(Int, TodayTimeGroups.Kind)] = [
            (0, .snack), (4, .snack), (5, .breakfast), (10, .breakfast), (11, .lunch), (14, .lunch),
            (15, .snack), (16, .snack), (17, .dinner), (21, .dinner), (22, .snack), (23, .snack)
        ]
        for (hour, kind) in expected {
            XCTAssertEqual(TodayTimeGroups.kind(forHour: hour), kind, "Stunde \(hour)")
        }
    }

    func testMinutesDoNotShiftBoundary() {
        XCTAssertEqual(TodayTimeGroups.kind(for: meal(hour: 10, minute: 59).date, calendar: cal), .breakfast)
        XCTAssertEqual(TodayTimeGroups.kind(for: meal(hour: 11, minute: 0).date, calendar: cal), .lunch)
        XCTAssertEqual(TodayTimeGroups.kind(for: meal(hour: 21, minute: 59).date, calendar: cal), .dinner)
    }

    func testEmptyGroupsAreHiddenAndOrderIsFixed() {
        let groups = TodayTimeGroups.groups(of: [meal(hour: 20), meal(hour: 8), meal(hour: 23)], calendar: cal)
        XCTAssertEqual(groups.map(\.kind), [.breakfast, .dinner, .snack])
        XCTAssertTrue(TodayTimeGroups.groups(of: [], calendar: cal).isEmpty)
    }

    func testSumsPerGroupAndOrderKept() {
        let a = meal(hour: 12, kcal: 500, name: "A")
        let b = meal(hour: 13, kcal: 250, name: "B")
        let c = meal(hour: 16, kcal: 120, name: "C")
        let groups = TodayTimeGroups.groups(of: [b, a, c], calendar: cal)
        XCTAssertEqual(groups.count, 2)
        XCTAssertEqual(groups[0].kind, .lunch)
        XCTAssertEqual(groups[0].totalKcal, 750)
        XCTAssertEqual(groups[0].meals.map(\.name), ["B", "A"])
        XCTAssertEqual(groups[1].kind, .snack)
        XCTAssertEqual(groups[1].totalKcal, 120)
    }

    func testEstimateFlag() {
        let sure = meal(hour: 8)
        XCTAssertFalse(TodayTimeGroups.groups(of: [sure], calendar: cal)[0].hasEstimate)
        let est = Meal(date: sure.date, name: "Foto", kcal: 300, protein: 10, confidence: "medium", origin: .photo)
        XCTAssertTrue(TodayTimeGroups.groups(of: [sure, est], calendar: cal)[0].hasEstimate)
    }
}
