import XCTest
import PhotoCore
@testable import GainPlate

/// Bericht fürs Arztgespräch (Soll G-A11): „wenig gegessen“, „unvollständig“ und „nichts eingetragen“ getrennt.
final class DoctorReportTests: XCTestCase {
    private let calendar = Calendar.current

    private func plan() -> GainPlan {
        let year = calendar.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
    }

    /// Fester Zeitpunkt am heutigen Tag, 20 Uhr: `day(0)` (12 Uhr) liegt so nie in der Zukunft,
    /// egal zu welcher Uhrzeit die CI läuft.
    private var fixedNow: Date {
        calendar.date(byAdding: .hour, value: 20, to: calendar.startOfDay(for: Date()))!
    }

    private func day(_ offset: Int, hour: Int = 12, now: Date) -> Date {
        let start = calendar.startOfDay(for: now)
        return calendar.date(byAdding: .hour, value: hour, to: calendar.date(byAdding: .day, value: -offset, to: start)!)!
    }

    func testLowIncompleteAndNotLoggedAreKeptApart() {
        let now = fixedNow
        let p = plan()
        let full = p.kcalTarget(on: day(0, now: now))
        let meals = [
            Meal(date: day(0, now: now), name: "a", kcal: full, protein: 120),
            Meal(date: day(1, now: now), name: "b", kcal: full * 0.4, protein: 40),
            Meal(date: day(2, now: now), name: "c", kcal: full * 0.4, protein: 40)
        ]
        let marks = [DayCompleteness.dayKey(day(2, now: now)): false]
        let report = DoctorReport.make(meals: meals, weights: [], plan: p, marks: marks, days: 14,
                                       includeNumbers: true, now: now)
        XCTAssertEqual(report.loggedDays, 3)
        XCTAssertEqual(report.lowDays, 1)
        XCTAssertEqual(report.incompleteDays, 1)
        XCTAssertEqual(report.notLoggedDays, 11)
        XCTAssertNotNil(report.avgKcal)
    }

    func testWeightTrendNeedsAWeekBetweenWeighIns() {
        let now = fixedNow
        let weights = [WeightEntry(date: day(14, now: now), kg: 60), WeightEntry(date: day(0, hour: 0, now: now), kg: 61)]
        let report = DoctorReport.make(meals: [], weights: weights, plan: nil, marks: [:], days: 28,
                                       includeNumbers: true, now: now)
        XCTAssertEqual(report.weighIns, 2)
        XCTAssertEqual(report.changePerWeek ?? 0, 0.5, accuracy: 0.05)
        let close = DoctorReport.make(meals: [], weights: [WeightEntry(date: day(3, now: now), kg: 60),
                                                           WeightEntry(date: day(0, hour: 0, now: now), kg: 61)],
                                      plan: nil, marks: [:], days: 28, includeNumbers: true, now: now)
        XCTAssertNil(close.changePerWeek)
    }

    func testWithoutConsentNoCaloriesOrProteinAppear() {
        let now = fixedNow
        let meals = [Meal(date: day(0, now: now), name: "a", kcal: 900, protein: 50)]
        let report = DoctorReport.make(meals: meals, weights: [], plan: plan(), marks: [:], days: 14,
                                       includeNumbers: false, now: now)
        XCTAssertNil(report.avgKcal)
        XCTAssertNil(report.avgProtein)
        XCTAssertTrue(report.lines.contains { $0.text == T("doc6.food.noNumbers") })
        XCTAssertFalse(report.lines.contains { $0.text.contains("900") })
        XCTAssertGreaterThan(report.pdf().count, 500)
    }

    func testTextsExistInBothLanguages() {
        for key in ["doc6.header", "doc6.button", "doc6.footer", "doc6.title", "doc6.range", "doc6.food.low",
                    "doc6.food.none", "doc6.food.noNumbers", "doc6.period.14", "doc6.period.28", "doc6.period.90"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }
}
