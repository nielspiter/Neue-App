import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Einblicke auf Fortschritt (Etappe 1B): Energieverbrauch aus Waage und Tagebuch, Durchschnitte nur über Tage mit
/// Einträgen, Energiebilanz-Tabelle und Schutzfälle. Alles mit erfundenen Zahlen und festem Datum.
final class InsightsTests: XCTestCase {
    private var container: ModelContainer?
    private let cal = Calendar.current
    /// Fester Zeitpunkt (abends), damit die Tests nicht vom Tag abhängen.
    private lazy var now: Date = cal.date(bySettingHour: 20, minute: 0, second: 0, of: Date(timeIntervalSince1970: 1_796_000_000))!

    private func day(_ offset: Int, hour: Int = 12) -> Date {
        let d = cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: now))!
        return cal.date(bySettingHour: hour, minute: 0, second: 0, of: d)!
    }

    private func intake(_ offset: Int, kcal: Double, low: Double? = nil, high: Double? = nil,
                        incomplete: Bool = false) -> IntakeDay {
        IntakeDay(day: cal.startOfDay(for: day(offset)), kcal: kcal, kcalLow: low ?? kcal, kcalHigh: high ?? kcal,
                  protein: 150, carbs: 400, fat: 90, hasEstimates: low != nil, markedIncomplete: incomplete)
    }

    private func plan(weight: String = "70", ed: String = "no") -> GainPlan {
        let year = cal.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": weight, "target": "78", "edHistory": ed
        ]))
    }

    /// Gleichmäßige Zunahme von 0,25 kg pro Woche, Wiegung jeden zweiten Morgen seit 60 Tagen.
    private var steadyWeights: [(date: Date, kg: Double)] {
        stride(from: -60, through: 0, by: 2).map { d in (date: day(d, hour: 8), kg: 70 + 0.25 / 7 * Double(d + 60)) }
    }

    /// Jeden Tag der letzten vier Wochen 3.000 kcal eingetragen (heute nicht).
    private func steadyIntake(kcal: Double = 3000, low: Double? = nil, high: Double? = nil) -> [IntakeDay] {
        (-28 ... -1).map { intake($0, kcal: kcal, low: low, high: high) }
    }

    // MARK: Energieverbrauch

    /// 3.000 kcal am Tag und 0,25 kg pro Woche mehr: Verbrauch etwa 3.000 − 0,25 × 7.700 / 7 ≈ 2.725 kcal.
    func testExpenditureFromSteadyGainIsARangeAroundTheTruth() throws {
        let e = try XCTUnwrap(Expenditure.estimate(intake: steadyIntake(), weights: steadyWeights, plan: plan(), now: now))
        XCTAssertEqual(e.source, .data)
        XCTAssertEqual(e.missing, .nothing)
        XCTAssertLessThanOrEqual(e.low, 2725)
        XCTAssertGreaterThanOrEqual(e.high, 2725)
        XCTAssertLessThan(e.low, e.high, "immer eine Spanne, nie eine genaue Zahl")
        XCTAssertLessThanOrEqual(e.high - e.low, 500)
        XCTAssertEqual(e.low.truncatingRemainder(dividingBy: 50), 0)
        XCTAssertEqual(e.high.truncatingRemainder(dividingBy: 50), 0)
        XCTAssertEqual(e.spanDays, 28)
        XCTAssertEqual(e.loggedDays, 28)
    }

    /// Wer gleich viel isst und nicht zunimmt, verbraucht etwa so viel, wie er isst.
    func testFlatWeightMeansExpenditureNearIntake() throws {
        let flat = steadyWeights.map { (date: $0.date, kg: 70.0) }
        let e = try XCTUnwrap(Expenditure.fromData(intake: steadyIntake(kcal: 2600), weights: flat, now: now).estimate)
        XCTAssertLessThan(e.low, 2600)
        XCTAssertGreaterThan(e.high, 2600)
    }

    /// Foto-Schätzungen (breite Spannen) machen auch den Verbrauch unsicherer.
    func testEstimatedIntakeWidensTheRange() throws {
        let exact = try XCTUnwrap(Expenditure.fromData(intake: steadyIntake(), weights: steadyWeights, now: now).estimate)
        let rough = try XCTUnwrap(Expenditure.fromData(intake: steadyIntake(low: 2600, high: 3400), weights: steadyWeights,
                                                       now: now).estimate)
        XCTAssertGreaterThan(rough.high - rough.low, exact.high - exact.low)
    }

    /// Unter 14 Tagen zwischen den Wiegungen: keine Rechnung, sondern die Formel aus den Angaben (breite Spanne).
    func testShortSpanFallsBackToTheFormula() throws {
        let weights = [-10, -5, 0].map { (date: day($0, hour: 8), kg: 70.0 + Double($0 + 10) * 0.03) }
        let p = plan()
        let e = try XCTUnwrap(Expenditure.estimate(intake: steadyIntake(), weights: weights, plan: p, now: now))
        XCTAssertEqual(e.source, .formula)
        XCTAssertEqual(e.missing, .span)
        let maintenance = GainPlan.bmr(sex: p.sex, weight: weights.last!.kg, heightCm: p.heightCm, age: p.age) * p.activityFactor
        XCTAssertLessThan(e.low, maintenance)
        XCTAssertGreaterThan(e.high, maintenance)
        XCTAssertGreaterThanOrEqual(e.high - e.low, maintenance * 0.25, "Formel-Schätzung ist bewusst breit")
    }

    func testTooFewLoggedDaysFallBackAndSayHowMany() throws {
        let few = (-5 ... -1).map { intake($0, kcal: 3000) }
        let e = try XCTUnwrap(Expenditure.estimate(intake: few, weights: steadyWeights, plan: plan(), now: now))
        XCTAssertEqual(e.source, .formula)
        XCTAssertEqual(e.missing, .loggedDays)
        XCTAssertEqual(e.loggedDays, 5)
        XCTAssertEqual(e.neededLoggedDays, WeeklyCheck.neededLoggedDays(periodDays: 28))
        // Ohne Plan gibt es auch keine Formel: dann gar keine Zahl.
        XCTAssertNil(Expenditure.estimate(intake: few, weights: steadyWeights, plan: nil, now: now))
        XCTAssertNil(Expenditure.estimate(intake: [], weights: [], plan: nil, now: now))
        XCTAssertEqual(Expenditure.fromData(intake: [], weights: [], now: now).missing, .weighIns)
    }

    /// Als „nicht alles eingetragen“ markierte Tage zählen nicht (G-A3); heute zählt nie.
    func testIncompleteDaysAndTodayDoNotCount() {
        var days = (-28 ... -1).map { intake($0, kcal: 3000, incomplete: $0 < -8) }
        days.append(intake(0, kcal: 200))
        let result = Expenditure.fromData(intake: days, weights: steadyWeights, now: now)
        XCTAssertNil(result.estimate)
        XCTAssertEqual(result.missing, .loggedDays)
        XCTAssertEqual(result.loggedDays, 8)
    }

    /// Zahlen, die nicht zusammenpassen (fast leere Tage bei Zunahme), ergeben keine Rechnung.
    func testImplausibleResultIsNotShown() {
        let result = Expenditure.fromData(intake: steadyIntake(kcal: 400), weights: steadyWeights, now: now)
        XCTAssertNil(result.estimate)
        XCTAssertEqual(result.missing, .implausible)
    }

    func testHistoryOnlyHasDaysWithEnoughData() {
        let history = Expenditure.history(intake: steadyIntake(), weights: steadyWeights, from: day(-6), now: now)
        XCTAssertFalse(history.isEmpty)
        XCTAssertTrue(history.allSatisfy { $0.low < $0.high })
        // Vier Wochen ohne Tagebuch davor: kein Punkt.
        XCTAssertTrue(Expenditure.history(intake: [], weights: steadyWeights, from: day(-6), now: now).isEmpty)
    }

    // MARK: Durchschnitt und Diagramm

    func testAverageCountsOnlyLoggedDaysAndNotToday() {
        let days = [intake(-3, kcal: 2000), intake(-2, kcal: 3000), intake(0, kcal: 500)]
        let start = InsightRange.week.start(now: now, earliest: nil)
        let avg = InsightMath.average(days, nutrient: .kcal, from: start, now: now)
        XCTAssertEqual(avg.loggedDays, 2)
        XCTAssertEqual(avg.value, 2500, accuracy: 0.01)
        XCTAssertFalse(avg.hasEstimates)
        XCTAssertEqual(InsightFormat.average(avg, .kcal), "≈ " + 2500.0.whole, "kcal immer gerundet und mit ≈")
        let empty = InsightMath.average([], nutrient: .protein, from: start, now: now)
        XCTAssertEqual(empty.loggedDays, 0)
        XCTAssertEqual(InsightFormat.average(empty, .protein), InsightFormat.dash())
        // Diagramm: heute ist dabei, Tage ohne Eintrag haben keinen Balken (nicht 0).
        let points = InsightMath.series(days, nutrient: .kcal, from: start, now: now)
        XCTAssertEqual(points.count, 3)
        XCTAssertFalse(points.contains { $0.value == 0 })
    }

    func testWeeklyBarsAverageTheLoggedDaysOfEachWeek() {
        let days = (-40 ... -1).filter { $0 % 2 == 0 }.map { intake($0, kcal: 2000 + Double(-$0) * 10) }
        let start = InsightRange.half.start(now: now, earliest: nil)
        XCTAssertEqual(InsightRange.half.bucketDays, 7)
        let points = InsightMath.series(days, nutrient: .kcal, from: start, now: now, bucketDays: 7)
        XCTAssertEqual(points.reduce(0) { $0 + $1.days }, days.count)
        XCTAssertTrue(points.allSatisfy { $0.days <= 4 })
        for p in points {
            XCTAssertEqual(cal.dateInterval(of: .weekOfYear, for: p.date)?.start, p.date, "Balken beginnt am Wochenanfang")
        }
    }

    func testRangesAndAll() {
        XCTAssertEqual(InsightRange.allCases.map(\.days), [7, 30, 91, 182, 365, nil])
        XCTAssertEqual(InsightRange.week.start(now: now, earliest: nil), cal.startOfDay(for: day(-6)))
        XCTAssertEqual(InsightRange.all.start(now: now, earliest: day(-100)), cal.startOfDay(for: day(-100)))
        XCTAssertEqual(InsightRange.all.start(now: now, earliest: nil), cal.startOfDay(for: now))
    }

    @MainActor
    func testIntakeDayAddsMealsAndKeepsTheirRange() throws {
        let made = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let ctx = made.mainContext
        let meals = [
            Meal(date: day(-1, hour: 8), name: "Liste", kcal: 600, protein: 30, carbs: 70, fat: 20, origin: .list),
            Meal(date: day(-1, hour: 13), name: "Foto", kcal: 800, protein: 40, carbs: 90, fat: 30, confidence: "medium",
                 origin: .photo, kcalLow: 600, kcalHigh: 1000),
            Meal(date: day(-3, hour: 13), name: "Liste", kcal: 500, protein: 20, origin: .list)
        ]
        meals.forEach { ctx.insert($0) }
        let marks: Set<String> = [DayCompleteness.dayKey(day(-3))]
        let days = IntakeDay.make(meals: meals, incompleteDays: marks)
        XCTAssertEqual(days.count, 2)
        XCTAssertEqual(days[0].day, cal.startOfDay(for: day(-3)))
        XCTAssertTrue(days[0].markedIncomplete)
        XCTAssertEqual(days[1].kcal, 1400)
        XCTAssertEqual(days[1].kcalLow, 1200)
        XCTAssertEqual(days[1].kcalHigh, 1600)
        XCTAssertEqual(days[1].carbs, 160)
        XCTAssertTrue(days[1].hasEstimates)
    }

    // MARK: Energiebilanz

    func testBalanceAgainstExpenditure() {
        let reference: (Date) -> (low: Double, high: Double)? = { _ in (low: 2500, high: 2700) }
        let surplus = (-7 ... -1).map { intake($0, kcal: 3000) } + [intake(0, kcal: 100)]
        let rows = InsightMath.balanceRows(surplus, now: now, reference: reference)
        XCTAssertEqual(rows.map(\.days), [3, 7, 14, 30, 90])
        XCTAssertEqual(rows[0].loggedDays, 3, "heute zählt nicht")
        XCTAssertEqual(rows[0].verdict, .surplus(400))
        XCTAssertEqual(rows[1].loggedDays, 7)
        XCTAssertEqual(rows[4].loggedDays, 7, "nur Tage mit Einträgen, keine Nullen")
        XCTAssertEqual(rows[4].verdict, .surplus(400))

        // Innerhalb der Unsicherheit: „Gleichgewicht“.
        let even = InsightMath.balanceRows((-7 ... -1).map { intake($0, kcal: 2600) }, now: now, reference: reference)
        XCTAssertEqual(even[1].verdict, .balanced)
        let less = InsightMath.balanceRows((-7 ... -1).map { intake($0, kcal: 2000) }, now: now, reference: reference)
        XCTAssertEqual(less[1].verdict, .deficit(600))
        // Ohne Einträge oder nur unvollständige Tage: keine Aussage.
        XCTAssertEqual(InsightMath.balanceRows([], now: now, reference: reference)[0].verdict, .noData)
        let marked = InsightMath.balanceRows((-3 ... -1).map { intake($0, kcal: 3000, incomplete: true) }, now: now, reference: reference)
        XCTAssertEqual(marked[0].verdict, .noData)
    }

    func testBalanceAgainstGoals() {
        let goal: (Date) -> (low: Double, high: Double)? = { _ in (low: 2800, high: 2800) }
        XCTAssertEqual(InsightMath.balanceRows((-7 ... -1).map { intake($0, kcal: 2850) }, now: now, reference: goal)[1].verdict, .balanced)
        XCTAssertEqual(InsightMath.balanceRows((-7 ... -1).map { intake($0, kcal: 3200) }, now: now, reference: goal)[1].verdict, .surplus(400))
        XCTAssertEqual(InsightFormat.verdict(.balanced, goals: true), T("insight.balance.onTarget"))
        XCTAssertEqual(InsightFormat.verdict(.balanced, goals: false), T("insight.balance.even"))
    }

    func testGoalProgressUsesTrendAndStaysBetweenZeroAndOne() {
        var p = plan()
        p.startWeight = 65
        p.targetWeight = 75
        XCTAssertEqual(InsightMath.goalProgress(plan: p, trendKg: 67.5) ?? -1, 0.25, accuracy: 0.001)
        XCTAssertEqual(InsightMath.goalProgress(plan: p, trendKg: 64), 0)
        XCTAssertEqual(InsightMath.goalProgress(plan: p, trendKg: 80), 1)
        XCTAssertEqual(InsightMath.goalProgress(plan: p, trendKg: nil), 0)
    }

    // MARK: Schutzfälle und Texte

    /// In jedem Schutzfall keine Energiebilanz („Überschuss“), kein Zielfortschritt, keine Ziellinie (G-14).
    func testInsightsHideBalanceAndGoalProgressInProtectionCases() {
        let none = plan(weight: "65")
        XCTAssertEqual(Protection.insightMetrics(plan: none), InsightMetric.allCases)
        XCTAssertTrue(Protection.showsInsightComparisons(plan: none))
        for p in [plan(weight: "50"), plan(weight: "65", ed: "yes"), plan(weight: "50", ed: "skip")] {
            XCTAssertTrue(Protection(plan: p).isActive)
            let metrics = Protection.insightMetrics(plan: p)
            XCTAssertFalse(metrics.contains(.energyBalance))
            XCTAssertFalse(metrics.contains(.goalProgress))
            XCTAssertTrue(metrics.contains(.weightTrend))
            XCTAssertTrue(metrics.contains(.kcal))
            XCTAssertFalse(Protection.showsInsightComparisons(plan: p))
        }
        // Ohne Plan gibt es keinen Zielfortschritt.
        XCTAssertFalse(Protection.insightMetrics(plan: nil).contains(.goalProgress))
    }

    /// Jede Kachel hat Titel und Erklärung (DE und EN prüft `scripts/check_strings.py`), der Verbrauch steht nie als
    /// einzelne Zahl da (Messlatte Nr. 38).
    func testTextsExistAndExpenditureIsAlwaysARange() throws {
        for metric in InsightMetric.allCases {
            for key in ["insight.\(metric.rawValue)", "insight.about.\(metric.rawValue)", "insight.about.\(metric.rawValue).title"] {
                XCTAssertNotEqual(T(key), key, "fehlt: \(key)")
            }
        }
        for range in InsightRange.allCases {
            XCTAssertNotEqual(range.label, "insight.range.\(range.rawValue)")
        }
        for e in [Expenditure.estimate(intake: steadyIntake(), weights: steadyWeights, plan: plan(), now: now),
                  Expenditure.estimate(intake: [], weights: [], plan: plan(), now: now)] {
            let estimate = try XCTUnwrap(e)
            XCTAssertTrue(InsightFormat.range(estimate).contains("–"))
            XCTAssertLessThan(estimate.low, estimate.high)
        }
        XCTAssertTrue(InsightFormat.verdict(.surplus(300), goals: false).contains(300.0.whole))
    }
}
