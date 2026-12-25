import XCTest
import PhotoCore
@testable import GainPlate

/// DA-Z2-0003: Tests für die reinen Rechenregeln in `WeekBudget.swift` (Grenzen, Ausgleich, Vorlagen, Wochentage).
/// Ohne Oberfläche. Ergänzt `GoalsBudgetTests` um Randfälle, die dort nicht stehen.
final class Z2CoverageWeekBudgetTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func date(_ month: Int, _ day: Int, hour: Int = 12) throws -> Date {
        try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour)))
    }

    private func flat(_ base: Double = 3000) -> [ClosedRange<Double>] {
        WeekBudget.limits(dayBase: Array(repeating: base, count: 7))
    }

    private func plan() -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0))
    }

    // MARK: Konstanten und Grenzen

    func testConstants() {
        XCTAssertEqual(WeekBudget.maxShift, 600)
        XCTAssertEqual(WeekBudget.step, 50)
        XCTAssertEqual(WeekBudget.order, [2, 3, 4, 5, 6, 7, 1])
        XCTAssertEqual(Set(WeekBudget.order), Set(1...7))
        XCTAssertEqual(WeekBudget.zero(), Array(repeating: 0, count: 7))
        XCTAssertEqual(WeekBudget.presets, [.weekend, .even])
    }

    func testLimitsKeepEveryDayAboveTheFloor() {
        // Reichlich Platz: volle ±600.
        XCTAssertEqual(flat(3000).count, 7)
        for r in flat(3000) {
            XCTAssertEqual(r.lowerBound, -600)
            XCTAssertEqual(r.upperBound, 600)
        }
        // Nah an der Untergrenze: nur so weit nach unten, bis die Untergrenze erreicht ist.
        let floor = WeekBudget.minDayKcal
        for r in flat(floor + 200) { XCTAssertEqual(r.lowerBound, -200) }
        // Auf oder unter der Untergrenze: gar nicht nach unten.
        for r in flat(floor) { XCTAssertEqual(r.lowerBound, 0) }
        for r in flat(floor - 100) { XCTAssertEqual(r.lowerBound, 0) }
        // Zu kurze Liste: die fehlenden Tage zählen wie ein Tag an der Untergrenze.
        let short = WeekBudget.limits(dayBase: [3000, 3000])
        XCTAssertEqual(short.count, 7)
        XCTAssertEqual(short[0].lowerBound, -600)
        XCTAssertEqual(short[6].lowerBound, 0)
    }

    // MARK: Ausgleich

    private func assertBalanced(_ shifts: [Double], keep: Set<Int> = [], limits: [ClosedRange<Double>],
                                file: StaticString = #filePath, line: UInt = #line) {
        let out = WeekBudget.balanced(shifts, keep: keep, limits: limits)
        XCTAssertEqual(out.count, 7, file: file, line: line)
        XCTAssertEqual(out.reduce(0, +), 0, accuracy: 0.001, "Summe bleibt 0", file: file, line: line)
        for (i, value) in out.enumerated() {
            XCTAssertTrue(limits[i].contains(value), "Tag \(i) liegt in den Grenzen", file: file, line: line)
            XCTAssertEqual(value.truncatingRemainder(dividingBy: 10), 0, accuracy: 0.001, "auf 10 gerundet", file: file, line: line)
        }
    }

    func testBalancedAlwaysEndsWithZeroSumInsideTheLimits() {
        assertBalanced([100, 0, 0, 0, 0, 0, 0], limits: flat())
        assertBalanced([300, -100, 0, 0, 0, 0, 0], limits: flat())
        assertBalanced([600, 600, 600, 0, 0, 0, 0], limits: flat())
        assertBalanced([-600, -600, 0, 0, 0, 0, 0], limits: flat())
        assertBalanced([900, -900, 0, 0, 0, 0, 0], limits: flat())
        assertBalanced([123, 0, -47, 0, 0, 0, 0], limits: flat())
        assertBalanced([200, 0, 0, 0, 0, 0, 0], keep: [0], limits: flat())
    }

    func testBalancedLeavesAZeroShiftAlone() {
        XCTAssertEqual(WeekBudget.balanced(WeekBudget.zero(), limits: flat()), WeekBudget.zero())
    }

    func testBalancedKeepsTheChosenDayAndSpreadsTheRestEvenly() {
        let out = WeekBudget.balanced([300, 0, 0, 0, 0, 0, 0], keep: [0], limits: flat())
        XCTAssertEqual(out, [300, -50, -50, -50, -50, -50, -50])
    }

    func testBalancedClampsToTheLimitsFirst() {
        let out = WeekBudget.balanced([900, 0, 0, 0, 0, 0, 0], limits: flat())
        XCTAssertLessThanOrEqual(out.max() ?? 0, WeekBudget.maxShift)
        XCTAssertEqual(out.reduce(0, +), 0, accuracy: 0.001)
    }

    func testBalancedNeedsSevenValuesAndSevenLimits() {
        XCTAssertEqual(WeekBudget.balanced([1, 2, 3], limits: flat()), WeekBudget.zero())
        XCTAssertEqual(WeekBudget.balanced(WeekBudget.zero(), limits: Array(flat().prefix(3))), WeekBudget.zero())
    }

    // MARK: Einen Tag ändern

    func testAdjustingStartsFromZeroAndKeepsTheChangedDay() {
        let out = WeekBudget.adjusting(nil, weekday: 7, by: 300, limits: flat())
        XCTAssertEqual(out[6], 300)
        XCTAssertEqual(out.reduce(0, +), 0, accuracy: 0.001)
        // Wochentag 1 (Sonntag) ist Index 0.
        let sunday = WeekBudget.adjusting(nil, weekday: 1, by: -100, limits: flat())
        XCTAssertEqual(sunday[0], -100)
        XCTAssertEqual(sunday.reduce(0, +), 0, accuracy: 0.001)
    }

    func testAdjustingIgnoresWrongWeekdaysAndWrongLengthInput() {
        XCTAssertEqual(WeekBudget.adjusting(nil, weekday: 0, by: 100, limits: flat()), WeekBudget.zero())
        XCTAssertEqual(WeekBudget.adjusting(nil, weekday: 8, by: 100, limits: flat()), WeekBudget.zero())
        // Eine Liste mit falscher Länge wird wie „keine Verschiebung“ behandelt.
        let out = WeekBudget.adjusting([5, 5, 5], weekday: 2, by: 100, limits: flat())
        XCTAssertEqual(out[1], 100)
        XCTAssertEqual(out.reduce(0, +), 0, accuracy: 0.001)
    }

    func testAdjustingNeverLeavesTheLimits() {
        var shifts: [Double]? = nil
        for _ in 0..<30 { shifts = WeekBudget.adjusting(shifts, weekday: 2, by: -WeekBudget.step, limits: flat()) }
        XCTAssertEqual(shifts?[1], -WeekBudget.maxShift)
        XCTAssertEqual(shifts?.reduce(0, +) ?? 1, 0, accuracy: 0.001)
    }

    // MARK: Vorlagen

    func testEvenPresetIsZero() {
        XCTAssertEqual(WeekBudget.preset(.even, amount: 300, limits: flat()), WeekBudget.zero())
    }

    func testWeekendPresetGivesSaturdayAndSundayTheSameBonus() {
        let out = WeekBudget.preset(.weekend, amount: 300, limits: flat())
        XCTAssertEqual(out[6], 300, "Samstag")
        XCTAssertEqual(out[0], 300, "Sonntag")
        for index in 1...5 { XCTAssertEqual(out[index], -120, "Wochentag \(index + 1)") }
        XCTAssertEqual(out.reduce(0, +), 0, accuracy: 0.001)
    }

    func testWeekendPresetWithTooBigAmountStaysInsideTheLimits() {
        let out = WeekBudget.preset(.weekend, amount: 1000, limits: flat())
        XCTAssertEqual(out.reduce(0, +), 0, accuracy: 0.001)
        XCTAssertLessThanOrEqual(out.max() ?? 0, WeekBudget.maxShift)
        XCTAssertGreaterThanOrEqual(out.min() ?? 0, -WeekBudget.maxShift)
        XCTAssertEqual(out[0], out[6], "Beide Wochenendtage gleich")
    }

    // MARK: Wochentage und Woche

    func testNextDateIncludesTodayAndReturnsNoon() throws {
        let monday = try date(11, 30, hour: 15)
        let sameDay = WeekBudget.nextDate(weekday: 2, from: monday, calendar: cal)
        XCTAssertEqual(sameDay, try date(11, 30, hour: 12))
        XCTAssertEqual(WeekBudget.nextDate(weekday: 7, from: monday, calendar: cal), try date(12, 5, hour: 12))
        XCTAssertEqual(WeekBudget.nextDate(weekday: 1, from: monday, calendar: cal), try date(12, 6, hour: 12))
        XCTAssertEqual(WeekBudget.nextDate(weekday: 3, from: monday, calendar: cal), try date(12, 1, hour: 12))
    }

    func testNextDateCoversEveryWeekdayWithinSevenDays() throws {
        let now = try date(11, 30, hour: 9)
        for weekday in 1...7 {
            let day = WeekBudget.nextDate(weekday: weekday, from: now, calendar: cal)
            XCTAssertEqual(cal.component(.weekday, from: day), weekday)
            let distance = cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: day)).day ?? -1
            XCTAssertTrue((0...6).contains(distance), "Wochentag \(weekday)")
        }
    }

    func testWeekRunsMondayToSundayAndSumsTheDays() throws {
        let p = plan()
        // Mittwoch und Sonntag derselben Woche (30.11. bis 6.12.2026) liefern dieselbe Woche.
        let fromWednesday = WeekBudget.week(of: try date(12, 2), plan: p, calendar: cal)
        let fromSunday = WeekBudget.week(of: try date(12, 6), plan: p, calendar: cal)
        XCTAssertEqual(fromWednesday.days.count, 7)
        XCTAssertEqual(fromWednesday.days.map { $0.date }, fromSunday.days.map { $0.date })
        XCTAssertEqual(fromWednesday.days.first?.date, cal.startOfDay(for: try date(11, 30)))
        XCTAssertEqual(fromWednesday.days.last?.date, cal.startOfDay(for: try date(12, 6)))
        XCTAssertEqual(fromWednesday.total, fromWednesday.days.reduce(0) { $0 + $1.kcal }, accuracy: 0.001)
        XCTAssertGreaterThan(fromWednesday.total, 0)
    }

    func testDayBaseIgnoresTheShift() throws {
        var p = plan()
        let now = try date(11, 30)
        let plain = WeekBudget.dayBase(plan: p, calendar: cal, now: now)
        XCTAssertEqual(plain.count, 7)
        p.weekShift = WeekBudget.preset(.weekend, amount: 300, limits: flat())
        p.weekShiftSince = Date(timeIntervalSince1970: 0)
        XCTAssertEqual(WeekBudget.dayBase(plan: p, calendar: cal, now: now), plain)
    }
}
