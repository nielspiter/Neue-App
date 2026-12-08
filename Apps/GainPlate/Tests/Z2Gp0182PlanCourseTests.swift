import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0182 (GainPlate · Masterplan Nr. 1, E14): Soll und Ist auf „Fortschritt“. Fester Zeitpunkt und feste Zeitzone.
final class Z2Gp0182PlanCourseTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: cal.startOfDay(for: start))! }

    private func plan() -> GainPlan {
        let input = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
        var p = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: start), answers: input)
        p.startDate = start
        return p
    }

    func testOnlyStage2OfNewSurface() {
        let d = UserDefaults(suiteName: "z2gp0182-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2PlanCourse.isOn(defaults: d))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2PlanCourse.isOn(defaults: d))
    }

    func testSollFollowsPaceAndStopsAtGoal() {
        let p = plan()
        XCTAssertGreaterThan(p.weeklyGainKg, 0)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(0), calendar: cal), p.startWeight, accuracy: 0.001)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(7), calendar: cal), p.startWeight + p.weeklyGainKg, accuracy: 0.001)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(7 * 500), calendar: cal), p.targetWeight, accuracy: 0.001)
        XCTAssertEqual(Z2PlanCourse.sollKg(plan: p, at: day(-10), calendar: cal), p.startWeight, accuracy: 0.001)
    }

    func testModelNeedsNumbersPlanAndTwoValues() {
        let p = plan()
        let weights: [(date: Date, kg: Double)] = [(day(1), 70.2), (day(8), 70.6), (day(15), 70.9)]
        XCTAssertNil(Z2PlanCourse.model(plan: p, weights: weights, showsNumbers: false, now: day(15), calendar: cal))
        XCTAssertNil(Z2PlanCourse.model(plan: nil, weights: weights, showsNumbers: true, now: day(15), calendar: cal))
        XCTAssertNil(Z2PlanCourse.model(plan: p, weights: [(day(1), 70.2)], showsNumbers: true, now: day(15), calendar: cal))
        let m = Z2PlanCourse.model(plan: p, weights: weights, showsNumbers: true, now: day(15), calendar: cal)
        XCTAssertNotNil(m)
        XCTAssertEqual(m?.soll.first?.date, day(0))
        XCTAssertEqual(m?.soll.first?.kg ?? 0, p.startWeight, accuracy: 0.001)
        // Der Soll-Weg reicht bis zum Zieltag (Zukunft sichtbar).
        XCTAssertGreaterThanOrEqual(m?.soll.last?.date ?? .distantPast, p.goalDate)
        XCTAssertEqual(m?.ist.count, 3)
        // Übergang heute: durchgezogen bis heute, gestrichelt danach, beide teilen den Punkt „heute“.
        XCTAssertEqual(m?.sollPast.last?.date, day(15))
        XCTAssertEqual(m?.sollFuture.first?.date, day(15))
        XCTAssertTrue(m?.sollFuture.dropFirst().allSatisfy { $0.date > day(15) } ?? false)
        XCTAssertEqual(m?.gaps.count, 3)
    }

    func testIgnoresWeighInsBeforeStart() {
        let p = plan()
        let weights: [(date: Date, kg: Double)] = [(day(-20), 68), (day(2), 70.3), (day(9), 70.7)]
        let m = Z2PlanCourse.model(plan: p, weights: weights, showsNumbers: true, now: day(9), calendar: cal)
        XCTAssertTrue(m?.ist.allSatisfy { $0.date >= day(0) } ?? false)
    }

    func testGapLineWithoutJudgement() {
        XCTAssertNil(Z2PlanCourse.gapLine(nil))
        XCTAssertEqual(Z2PlanCourse.gapLine(0.1), T("gp182.gap.on"))
        XCTAssertNotNil(Z2PlanCourse.gapLine(0.8))
        XCTAssertNotNil(Z2PlanCourse.gapLine(-0.8))
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = bundle.path(forResource: lang, ofType: "lproj")!
            let table = Bundle(path: path)!
            for key in Z2PlanCourse.keys {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(key) \(lang)")
                for word in ["gut", "good", "schlecht", "bad", "leider", "unfortunately", "zu viel", "too much"] {
                    XCTAssertFalse(value.lowercased().contains(word), "\(key) \(lang): \(word)")
                }
            }
        }
    }
}
