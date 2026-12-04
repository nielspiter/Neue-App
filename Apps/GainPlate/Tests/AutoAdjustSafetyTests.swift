import XCTest
import PhotoCore
@testable import GainPlate

/// Entscheidung des Inhabers 2.12.2026 (Fragebogen 3, Punkt 3): Das Kalorienziel passt sich nur für Erwachsene an, die
/// freiwillig zunehmen; bei ungeklärtem Gewichtsverlust oder zu wenigen Wiegungen keine Erhöhung, sondern ein Hinweis.
final class AutoAdjustSafetyTests: XCTestCase {
    private func plan() -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
    }

    private func check(perWeek: Double, every step: Int = 7) -> WeeklyCheck? {
        let now = Date()
        let p = plan()
        let entries = stride(from: 21, through: 0, by: -step).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: p.startWeight + perWeek * Double(21 - d) / 7)
        }
        let mealDates = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: p, weights: entries, mealDates: mealDates, now: now)
    }

    func testClearLossGivesHintNotRaise() throws {
        let c = try XCTUnwrap(check(perWeek: -0.5))
        XCTAssertEqual(c.kind, .unclearLoss)
        XCTAssertEqual(c.deltaKcal, 0)
        XCTAssertFalse(c.suggestsChange)
        XCTAssertEqual(c.applied(to: plan()).kcalTarget, plan().kcalTarget)
        XCTAssertTrue(TodaySituation.checkReady(kind: .unclearLoss, isDue: true, plan: plan()))
    }

    func testSmallDipStillRaises() {
        XCTAssertEqual(check(perWeek: -0.1)?.kind, .raise)
        XCTAssertEqual(check(perWeek: 0)?.kind, .raise)
    }

    func testTwoWeighInsGiveNoSuggestion() {
        // 21 und 0 Tage zurück: nur zwei Wiegungen.
        XCTAssertEqual(check(perWeek: 0, every: 21)?.kind, .tooFewWeighIns)
        XCTAssertEqual(check(perWeek: 0, every: 7)?.kind, .raise)
    }

    func testHintTextsBothLanguages() {
        for key in ["weekly.loss", "weekly.loss.d", "weekly.weighIns", "weekly.weighIns.d"] {
            XCTAssertNotEqual(T(key), key)
        }
        XCTAssertTrue(T("weekly.loss.d", "0,5").contains("0,5"))
    }
}
