import XCTest
@testable import GainPlate

/// GP-0123 (D285): Gewichtsverlauf Stufe 2 als reine Rechnung (Zeitraum-Filter, Trend, Schutzfall, Einheiten).
final class Z2Gp0123WeightHistoryTests: XCTestCase {
    private let cal = Calendar.current
    private var now: Date { cal.date(from: DateComponents(year: 2026, month: 6, day: 30, hour: 18)) ?? .now }

    private func weights(_ list: [(Int, Double)]) -> [(date: Date, kg: Double)] {
        list.map { (date: cal.date(byAdding: .day, value: -$0.0, to: now) ?? now, kg: $0.1) }
    }

    private let year: [(Int, Double)] = [(400, 80), (200, 78), (100, 76), (40, 75), (20, 74.5), (6, 74), (2, 73.8), (0, 73.9)]

    private func make(_ range: Z2WeightHistory.Range, goal: Double? = 70, showsGoal: Bool = true,
                      list: [(Int, Double)]? = nil) -> Z2WeightHistory.Model {
        Z2WeightHistory.make(weights: weights(list ?? year), range: range, goalKg: goal, showsGoal: showsGoal,
                             now: now, calendar: cal)
    }

    // MARK: Zeitraum-Filter

    func testRangeDaysAndOrder() {
        XCTAssertEqual(Z2WeightHistory.Range.allCases, [.week, .month, .year, .all])
        XCTAssertEqual(Z2WeightHistory.Range.allCases.map(\.days), [7, 30, 365, nil])
    }

    func testRangesFilterPointsAndTrend() {
        XCTAssertEqual(make(.week).points.count, 3)
        XCTAssertEqual(make(.month).points.count, 4)
        XCTAssertEqual(make(.year).points.count, 7)
        XCTAssertEqual(make(.all).points.count, 8)
        for range in Z2WeightHistory.Range.allCases {
            let m = make(range)
            XCTAssertEqual(m.trend.count, m.points.count)
            XCTAssertEqual(m.points.map(\.date), m.points.map(\.date).sorted())
        }
    }

    func testFutureEntriesAndInvalidValuesAreIgnored() {
        let m = make(.all, list: [(-3, 90), (5, 0), (3, 70), (1, 71)])
        XCTAssertEqual(m.points.map(\.kg), [70, 71])
    }

    func testTooFewPointsGivesNoChart() {
        XCTAssertFalse(make(.week, list: [(2, 70)]).hasChart)
        XCTAssertFalse(make(.week, list: [(2, 70), (30, 71)]).hasChart)
        XCTAssertNil(make(.week, list: [(2, 70)]).changeKg)
        XCTAssertFalse(make(.all, list: []).hasChart)
    }

    // MARK: Trend (vorhandene Rechnung, keine zweite Wahrheit)

    func testTrendEqualsWeightTrendOfWholeHistory() {
        let all = weights(year)
        let expected = WeightTrend.smooth(all)
        let m = make(.all)
        XCTAssertEqual(m.trend.map(\.kg), expected.map(\.kg))
        // Zeitraum schneidet nur aus der ganzen Glättung aus, rechnet sie nicht neu.
        let week = make(.week)
        XCTAssertEqual(week.trend.map(\.kg), Array(expected.suffix(week.trend.count)).map(\.kg))
    }

    func testChangeComesFromTrendRoundedToTenth() throws {
        let m = make(.month)
        let first = try XCTUnwrap(m.trend.first), last = try XCTUnwrap(m.trend.last)
        XCTAssertEqual(try XCTUnwrap(m.changeKg), ((last.kg - first.kg) * 10).rounded() / 10, accuracy: 0.0001)
    }

    // MARK: Schutzfall

    func testNoGoalLineWhenForecastNotShown() {
        XCTAssertNil(make(.month, showsGoal: false).goalKg)
        XCTAssertEqual(make(.month, showsGoal: true).goalKg, 70)
        XCTAssertNil(make(.month, goal: nil).goalKg)
        XCTAssertNil(make(.month, goal: 0).goalKg)
    }

    func testProtectionCaseHasNoPointsNoTrendNoGoal() {
        // Im Schutzfall übergibt der Bildschirm keine Wiegungen und kein Ziel-Recht (`weightPoints` leer).
        let m = Z2WeightHistory.make(weights: [], range: .all, goalKg: 70, showsGoal: false, now: now, calendar: cal)
        XCTAssertTrue(m.points.isEmpty)
        XCTAssertTrue(m.trend.isEmpty)
        XCTAssertNil(m.goalKg)
        XCTAssertFalse(m.hasChart)
        XCTAssertNil(m.yDomain())
        // Auch mit Ziel und Erlaubnis gibt es ohne Wiegungen keine Ziel-Linie.
        XCTAssertNil(Z2WeightHistory.make(weights: [], range: .all, goalKg: 70, showsGoal: true, now: now, calendar: cal).goalKg)
    }

    // MARK: Einheiten

    func testAxisFollowsMassUnit() throws {
        let m = make(.all)
        let kg = try XCTUnwrap(m.yDomain(unit: .kg))
        let lb = try XCTUnwrap(m.yDomain(unit: .lb))
        XCTAssertEqual(lb.lowerBound, kg.lowerBound * Units.poundsPerKg, accuracy: 0.001)
        XCTAssertEqual(lb.upperBound, kg.upperBound * Units.poundsPerKg, accuracy: 0.001)
    }

    func testAxisIncludesGoalLine() throws {
        let with = try XCTUnwrap(make(.month, goal: 60).yDomain(unit: .kg))
        XCTAssertLessThan(with.lowerBound, 60)
        let without = try XCTUnwrap(make(.month, goal: 60, showsGoal: false).yDomain(unit: .kg))
        XCTAssertGreaterThan(without.lowerBound, 60)
    }

    // MARK: Schaltung und Texte

    func testOnlyInStage2ViaSurfaceStyle() {
        let name = "z2gp0123-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2WeightHistory.isOn(defaults: d))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2WeightHistory.isOn(defaults: d))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        d.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2WeightHistory.isOn(defaults: d))
    }

    func testChipTitlesExistInGerman() {
        for range in Z2WeightHistory.Range.allCases {
            XCTAssertFalse(range.titleKey.isEmpty)
        }
        XCTAssertEqual(Z2WeightHistory.Range.week.titleKey, "gp123.range.week")
    }
}
