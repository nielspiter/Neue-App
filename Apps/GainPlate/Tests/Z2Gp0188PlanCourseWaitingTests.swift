import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0188: leerer Zustand der Karte „Soll und Ist“ (GP-0182). Fester Zeitpunkt und feste Zeitzone.
final class Z2Gp0188PlanCourseWaitingTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }
    private let start = Date(timeIntervalSince1970: 1_800_000_000)
    private func day(_ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: cal.startOfDay(for: start))!.addingTimeInterval(7 * 3600) }

    private func plan() -> GainPlan {
        let input = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
        var p = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: start), answers: input)
        p.startDate = start
        return p
    }

    func testCountsMissingWeighInsSinceStart() {
        let p = plan()
        XCTAssertEqual(Z2PlanCourseWaiting.missing(plan: p, weights: [], showsNumbers: true, calendar: cal), 2)
        XCTAssertEqual(Z2PlanCourseWaiting.missing(plan: p, weights: [(day(1), 70.2)], showsNumbers: true, calendar: cal), 1)
        // Wiegungen vor dem Start zählen nicht (wie bei der Karte).
        XCTAssertEqual(Z2PlanCourseWaiting.missing(plan: p, weights: [(day(-5), 69.8), (day(-2), 69.9)],
                                                   showsNumbers: true, calendar: cal), 2)
    }

    func testDisappearsExactlyWhenTheCardAppears() {
        let p = plan()
        let one: [(date: Date, kg: Double)] = [(day(1), 70.2)]
        let two: [(date: Date, kg: Double)] = [(day(1), 70.2), (day(8), 70.5)]
        for weights in [[], one, two] {
            let card = Z2PlanCourse.model(plan: p, weights: weights, showsNumbers: true, now: day(9), calendar: cal)
            let waiting = Z2PlanCourseWaiting.missing(plan: p, weights: weights, showsNumbers: true, calendar: cal)
            XCTAssertTrue((card == nil) != (waiting == nil), "Genau eins von beiden bei \(weights.count) Wiegungen")
        }
    }

    func testNothingInProtectionOrWithoutPlan() {
        XCTAssertNil(Z2PlanCourseWaiting.missing(plan: plan(), weights: [], showsNumbers: false, calendar: cal))
        XCTAssertNil(Z2PlanCourseWaiting.missing(plan: nil, weights: [], showsNumbers: true, calendar: cal))
    }

    func testLinePicksSingularOrPlural() {
        XCTAssertEqual(Z2PlanCourseWaiting.line(missing: 1), T("gp188.one"))
        XCTAssertEqual(Z2PlanCourseWaiting.line(missing: 2), T("gp188.two"))
        XCTAssertNotEqual(T("gp188.one"), T("gp188.two"))
    }

    func testTextsExistInBothLanguagesWithoutNumbersOrPromises() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for lang in ["de", "en"] {
            let text = try String(contentsOf: root.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for key in Z2PlanCourseWaiting.keys {
                let line = text.split(separator: "\n").first { $0.hasPrefix("\"\(key)\"") }
                XCTAssertNotNil(line, "\(key) fehlt in \(lang)")
                XCTAssertNil(line?.range(of: "kg"), "\(key) nennt keine Gewichtszahl")
            }
        }
    }
}
