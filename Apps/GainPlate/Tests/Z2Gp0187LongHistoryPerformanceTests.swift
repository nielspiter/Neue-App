import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0187 (Qualität vor dem Bau-Ziel 17.12., Leistung bei langen Verläufen): die neuen Fortschritt- und Heute-Modelle
/// aus Masterplan Nr. 1 mit drei Jahren Daten (1095 Tage, tägliche Wiegung, Taille und Körperfett je Woche).
/// Gemessen wird nur die Berechnung der Modelle (reine Funktionen): Soll und Ist (`Z2PlanCourse`, GP-0182),
/// Körperwerte (`Z2BodyValues`, GP-0171), Zähler bis zum ersten Abgleich (`Z2FirstCheck`, GP-0183),
/// Kalender-Jahre (`Z2CalendarZoom`, GP-0181). Erzeugte Daten im Speicher, fester Zeitpunkt, feste Zeitzone.
/// Median aus 5 Läufen nach einem Aufwärmlauf. Die Grenze liegt weit über jeder Erwartung (Lehre 6.12.: knappe Grenzen
/// scheitern auf den geteilten CI-Macs); sie fängt nur ein Ausreißen um Größenordnungen, etwa eine Schleife pro Tag und Punkt.
final class Z2Gp0187LongHistoryPerformanceTests: XCTestCase {
    private let limitMs: Double = 500
    private let days = 1095

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }
    private let start = Date(timeIntervalSince1970: 1_700_000_000)
    private var now: Date { cal.date(byAdding: .day, value: days, to: cal.startOfDay(for: start))! }

    private func plan() -> GainPlan {
        let input = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": "1995", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
        var p = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: start), answers: input)
        p.startDate = start
        return p
    }

    private func dates(every step: Int) -> [Date] {
        stride(from: 0, to: days, by: step).compactMap { cal.date(byAdding: .day, value: $0, to: cal.startOfDay(for: start)) }
            .map { $0.addingTimeInterval(7 * 3600) }
    }

    private func medianMs(runs: Int = 5, _ work: () -> Void) -> Double {
        work()
        let clock = ContinuousClock()
        var times: [Double] = []
        for _ in 0..<runs {
            let c = clock.measure { work() }.components
            times.append(Double(c.seconds) * 1000 + Double(c.attoseconds) / 1e15)
        }
        times.sort()
        return times[times.count / 2]
    }

    func testPlanCourseWithThreeYearsOfDailyWeights() {
        let p = plan()
        let weights: [(date: Date, kg: Double)] = dates(every: 1).enumerated().map { i, d in
            (date: d, kg: 70 + Double(i) * 0.004 + Double(i % 7) * 0.1)
        }
        XCTAssertEqual(weights.count, days)
        var model: Z2PlanCourse.Model?
        let ms = medianMs { model = Z2PlanCourse.model(plan: p, weights: weights, showsNumbers: true, now: now, calendar: cal) }
        XCTAssertNotNil(model)
        // Die Soll-Linie bleibt auf höchstens `maxWeeks` Wochenpunkte plus Endpunkt begrenzt, egal wie lang der Verlauf ist.
        XCTAssertLessThanOrEqual(model?.soll.count ?? .max, Z2PlanCourse.maxWeeks + 1)
        XCTAssertLessThan(ms, limitMs, "Soll und Ist mit \(days) Wiegungen: \(ms) ms")
    }

    func testBodyValuesWithThreeYearsOfWeeklyMeasurements() {
        let weekly = dates(every: 7)
        let waists: [(date: Date, cm: Double)] = weekly.enumerated().map { (date: $1, cm: 85 - Double($0 % 20) * 0.1) }
        let fats: [(date: Date, percent: Double, method: String, source: String)] = weekly.enumerated().map {
            (date: $1, percent: 18 + Double($0 % 10) * 0.1, method: "scale", source: $0 % 2 == 0 ? "health" : "manual")
        }
        var model: Z2BodyValues.Model?
        let ms = medianMs { model = Z2BodyValues.model(waists: waists, fats: fats, gate: .normal, showsChanges: true) }
        XCTAssertNotNil(model?.waistCm)
        XCTAssertNotNil(model?.fat)
        XCTAssertLessThan(ms, limitMs, "Körperwerte mit \(weekly.count) Messungen: \(ms) ms")
    }

    func testFirstCheckWithThreeYearsOfWeighIns() {
        let weighIns = dates(every: 1)
        var state: Z2FirstCheck.State?
        let ms = medianMs {
            state = Z2FirstCheck.state(hasPlan: true, weighIns: weighIns, alreadyHandled: false, numberFree: false,
                                       now: now, calendar: cal)
        }
        // Nach drei Jahren ist der erste Abgleich längst möglich: kein Zähler mehr.
        XCTAssertNil(state)
        XCTAssertLessThan(ms, limitMs, "Zähler mit \(weighIns.count) Wiegungen: \(ms) ms")
    }

    func testCalendarYearsBackToTheStart() {
        let c = Z2CalendarZoom.calendar(cal)
        var count = 0
        let ms = medianMs {
            count = 0
            var year = now
            for _ in 0..<3 {
                count += Z2CalendarZoom.months(ofYear: year, calendar: c).count
                year = Z2CalendarZoom.shiftYear(year, by: -1, today: now, calendar: c)
            }
        }
        XCTAssertEqual(count, 36)
        XCTAssertLessThan(ms, limitMs, "Kalender drei Jahre: \(ms) ms")
    }
}
