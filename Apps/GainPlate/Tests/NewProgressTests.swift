import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Paket P12: Rechnung hinter der schlanken Fortschritt-Seite (`NewProgressSummary`), nicht das Aussehen.
@MainActor
final class NewProgressTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let cal = Calendar.current

    override func tearDown() {
        containers.removeAll()
        super.tearDown()
    }

    private func memoryContext() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    /// Mittag des Tages, `back` Tage vor heute.
    private func day(_ back: Int) -> Date {
        let start = cal.startOfDay(for: .now)
        let d = cal.date(byAdding: .day, value: -back, to: start) ?? start
        return cal.date(byAdding: .hour, value: 12, to: d) ?? d
    }

    private func meal(daysBack: Int, kcal: Double) -> Meal {
        Meal(date: day(daysBack), name: "Essen", kcal: kcal, protein: 10, carbs: 10, fat: 5)
    }

    private func plan(weight: String = "65", ed: String = "no") -> GainPlan {
        let year = cal.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": weight, "target": "75", "edHistory": ed
        ]))
    }

    private func summary(plan: GainPlan?, weights: [WeightEntry] = [], meals: [Meal] = [],
                         gate: GateState = .normal) -> NewProgressSummary {
        NewProgressSummary.make(plan: plan, weights: weights, meals: meals, gate: gate)
    }

    // MARK: Wochen-Balken

    func testWeekBarsSumPerDay() throws {
        let ctx = try memoryContext()
        let list = [meal(daysBack: 0, kcal: 500), meal(daysBack: 0, kcal: 700), meal(daysBack: 2, kcal: 900)]
        list.forEach { ctx.insert($0) }
        let s = summary(plan: plan(), meals: list)
        XCTAssertEqual(s.week.count, 7)
        XCTAssertTrue(s.week.last?.isToday ?? false)
        XCTAssertEqual(s.week.last?.eaten ?? 0, 1_200, accuracy: 0.001)
        XCTAssertEqual(s.week[4].eaten, 900, accuracy: 0.001)
        XCTAssertEqual(s.week[5].eaten, 0, accuracy: 0.001)
        XCTAssertFalse(s.week[5].hasEntries)
        XCTAssertEqual(s.daysWithEntries, 2)
        XCTAssertGreaterThan(s.week[0].target, 0)
    }

    func testWeekBarTargetComesFromPlan() {
        let p = plan()
        let s = summary(plan: p)
        XCTAssertEqual(s.week.last?.target ?? 0, p.kcalTarget(on: .now), accuracy: 0.001)
    }

    // MARK: Serie

    func testStreakCountsDaysInARow() throws {
        let ctx = try memoryContext()
        let list = [meal(daysBack: 0, kcal: 300), meal(daysBack: 1, kcal: 300), meal(daysBack: 2, kcal: 300),
                    meal(daysBack: 4, kcal: 300)]
        list.forEach { ctx.insert($0) }
        XCTAssertEqual(summary(plan: nil, meals: list).streak, 3)
    }

    func testStreakIsZeroWithoutEntries() {
        XCTAssertEqual(summary(plan: nil).streak, 0)
    }

    func testStreakHiddenInProtection() throws {
        let ctx = try memoryContext()
        let m = meal(daysBack: 0, kcal: 300)
        ctx.insert(m)
        XCTAssertNil(summary(plan: plan(), meals: [m], gate: .protectionCase).streak)
        // Plan mit niedrigem BMI: Schutzfall, auch wenn der Zustand von außen nicht gesetzt ist.
        XCTAssertNil(summary(plan: plan(weight: "50"), meals: [m]).streak)
    }

    // MARK: Schutz

    func testProtectionHidesWeightNumbers() throws {
        let ctx = try memoryContext()
        let w = WeightEntry(date: day(1), kg: 52)
        ctx.insert(w)
        let s = summary(plan: plan(weight: "50"), weights: [w], gate: .protectionCase)
        XCTAssertFalse(s.showsWeightNumbers)
        XCTAssertNil(s.currentKg)
        XCTAssertNil(s.goalKg)
        XCTAssertNil(s.targetMonth)
        XCTAssertTrue(s.weightPoints.isEmpty)
        XCTAssertFalse(s.showsWeekNumbers)
        XCTAssertFalse(s.showsWeekCard)
        XCTAssertFalse(s.hasSuggestion)
    }

    func testFewNumbersHidesWeightNumbers() throws {
        let ctx = try memoryContext()
        let w = WeightEntry(date: day(1), kg: 70)
        ctx.insert(w)
        let s = summary(plan: plan(), weights: [w], gate: .fewNumbersOnly)
        XCTAssertFalse(s.showsWeightNumbers)
        XCTAssertNil(s.currentKg)
        XCTAssertTrue(s.showsWeekCard)
    }

    // MARK: Gewicht und Zielmonat

    func testNormalShowsCurrentWeightGoalAndTargetMonth() throws {
        let ctx = try memoryContext()
        let old = WeightEntry(date: day(10), kg: 65)
        let latest = WeightEntry(date: day(1), kg: 66)
        let ancient = WeightEntry(date: day(200), kg: 60)
        [old, latest, ancient].forEach { ctx.insert($0) }
        let p = plan()
        let s = summary(plan: p, weights: [old, latest, ancient])
        XCTAssertTrue(s.showsWeightNumbers)
        XCTAssertEqual(s.currentKg, 66)
        XCTAssertEqual(s.goalKg, p.targetWeight)
        XCTAssertEqual(s.weightPoints.map(\.kg), [60, 65, 66])
        XCTAssertEqual(s.rangePoints(.quarter).map(\.kg), [65, 66])
        let month = try XCTUnwrap(s.targetMonth)
        XCTAssertEqual(cal.component(.day, from: month), 1)
        XCTAssertEqual(cal.component(.month, from: month), cal.component(.month, from: p.goalDate))
    }

    func testNoPlanHasNoTargetMonth() {
        let s = summary(plan: nil)
        XCTAssertNil(s.targetMonth)
        XCTAssertNil(s.goalKg)
        XCTAssertNil(s.currentKg)
    }

    // D14: ganz neuer Nutzer mit Plan, aber ohne Gewicht und ohne Mahlzeit. Nichts darf ausgedacht wirken.
    func testEmptyStartShowsNoInventedNumbers() {
        let s = summary(plan: plan())
        XCTAssertTrue(s.weightPoints.isEmpty)
        XCTAssertNil(s.goalProgress)
        for range in NewProgressSummary.WeightRange.allCases { XCTAssertNil(s.rangeChange(range)) }
        XCTAssertEqual(s.daysWithEntries, 0)
        XCTAssertGreaterThanOrEqual(s.weekMax, 1)
        XCTAssertFalse(s.week.contains { $0.eaten > 0 })
    }

    // D14: eine einzige Wiegung reicht nicht für eine Veränderung.
    func testSingleWeighInHasNoChange() throws {
        let ctx = try memoryContext()
        let one = WeightEntry(date: day(1), kg: 70)
        ctx.insert(one)
        let s = summary(plan: plan(), weights: [one])
        XCTAssertNil(s.rangeChange(.month))
        XCTAssertNil(s.rangeChange(.all))
    }

    // D28: Durchschnitt nur über Tage mit Einträgen, Makros je Tag.
    func testWeekAverageIgnoresEmptyDays() throws {
        let ctx = try memoryContext()
        let a = meal(daysBack: 0, kcal: 2000), b = meal(daysBack: 2, kcal: 1000)
        ctx.insert(a); ctx.insert(b)
        let s = summary(plan: plan(), meals: [a, b])
        XCTAssertEqual(s.weekAverage ?? 0, 1500, accuracy: 0.5)
        XCTAssertEqual(s.week.last?.protein ?? 0, 10, accuracy: 0.01)
        XCTAssertNil(summary(plan: plan()).weekAverage)
    }

    // D28: BMI nur mit Gewichtszahlen.
    func testBMIOnlyWithWeightNumbers() throws {
        let ctx = try memoryContext()
        let w = WeightEntry(date: day(1), kg: 72)
        ctx.insert(w)
        XCTAssertEqual(summary(plan: plan(), weights: [w]).bmi ?? 0, 22.2, accuracy: 0.05)
        XCTAssertNil(summary(plan: plan(), weights: [w], gate: .protectionCase).bmi)
        XCTAssertEqual(NewProgressSummary.bmiBand(18.4), 0)
        XCTAssertEqual(NewProgressSummary.bmiBand(24.9), 1)
        XCTAssertEqual(NewProgressSummary.bmiBand(30), 3)
    }

    // MARK: Zeitraum der Gewichtskurve

    func testWeightRangeFiltersPoints() throws {
        let ctx = try memoryContext()
        let entries = [WeightEntry(date: day(200), kg: 70), WeightEntry(date: day(100), kg: 72),
                       WeightEntry(date: day(40), kg: 74), WeightEntry(date: day(5), kg: 76)]
        for e in entries { ctx.insert(e) }
        let s = summary(plan: plan(), weights: entries, gate: .normal)
        XCTAssertEqual(s.weightPoints.map(\.kg), [70, 72, 74, 76])
        XCTAssertEqual(s.rangePoints(.all).map(\.kg), [70, 72, 74, 76])
        XCTAssertEqual(s.rangePoints(.half).map(\.kg), [72, 74, 76])
        XCTAssertEqual(s.rangePoints(.quarter).map(\.kg), [74, 76])
        XCTAssertEqual(s.rangePoints(.month).map(\.kg), [76])
        XCTAssertEqual(try XCTUnwrap(s.rangeChange(.all)), 6, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(s.rangeChange(.quarter)), 2, accuracy: 0.001)
        XCTAssertNil(s.rangeChange(.month))
    }

    func testRangeChangeFollowsTrendNotSingleWeighIns() throws {
        let ctx = try memoryContext()
        // Täglich 70 kg, am letzten Tag ein Ausreißer 72 kg (Wasser): der Trend steigt nur wenig.
        var entries = (1...20).map { WeightEntry(date: day($0 + 1), kg: 70) }
        entries.append(WeightEntry(date: day(1), kg: 72))
        for e in entries { ctx.insert(e) }
        let s = summary(plan: plan(), weights: entries, gate: .normal)
        let change = try XCTUnwrap(s.rangeChange(.month))
        XCTAssertLessThan(change, 1)
        XCTAssertGreaterThan(change, 0)
        XCTAssertEqual(change, (change * 10).rounded() / 10, accuracy: 0.0001)
    }

    // Weg zum Ziel: am Trend gemessen, nie im Schutzfall oder zahlenarm.
    func testGoalProgressHalfWayAndHiddenInProtection() throws {
        let ctx = try memoryContext()
        let p = plan()
        let w = WeightEntry(date: day(1), kg: p.startWeight + (p.targetWeight - p.startWeight) / 2)
        ctx.insert(w)
        let normal = summary(plan: p, weights: [w], gate: .normal)
        XCTAssertEqual(try XCTUnwrap(normal.goalProgress), 0.5, accuracy: 0.02)
        XCTAssertNil(summary(plan: p, weights: [w], gate: .protectionCase).goalProgress)
        XCTAssertNil(summary(plan: p, weights: [w], gate: .fewNumbersOnly).goalProgress)
        XCTAssertNil(summary(plan: nil, weights: [w]).goalProgress)
    }

    /// D18: VoiceOver liest je Tag eine Zeile; leere Tage nennen keine 0.
    func testWeekDayA11yLine() {
        let day = NewProgressSummary.DayBar(date: Date(), eaten: 2100.4, target: 2800, hasEntries: true, isToday: true)
        let line = NewProgressSummary.a11yDayLine(day, weekday: "Montag")
        XCTAssertTrue(line.hasPrefix("Montag"))
        XCTAssertTrue(line.contains("2") && line.contains("100") && line.contains("800"))
        var empty = day; empty.hasEntries = false; empty.eaten = 0
        let none = NewProgressSummary.a11yDayLine(empty, weekday: "Montag")
        XCTAssertTrue(none.hasPrefix("Montag"))
        XCTAssertNil(none.rangeOfCharacter(from: .decimalDigits))
    }

    /// D68: Änderung des Verbrauchs je Zeitraum, nur wo beide Stände rechenbar sind, auf 10 gerundet.
    func testEnergyChanges() {
        let now = Date(timeIntervalSince1970: 1_796_428_800)
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
        let list = NewProgressSummary.energyChanges(now: now, calendar: cal) { date in
            let daysAgo = Int((now.timeIntervalSince(date) / 86_400).rounded())
            return daysAgo > 30 ? nil : 2800 - Double(daysAgo) * 3.3
        }
        XCTAssertEqual(list.map(\.days), [3, 7, 14, 30])
        XCTAssertEqual(list.first?.kcal, 10)
        XCTAssertEqual(list.last?.kcal, 100)
        XCTAssertTrue(NewProgressSummary.energyChanges(now: now, calendar: cal) { _ in nil }.isEmpty)
        XCTAssertTrue(NewProgressSummary.energyText(-80).contains("\u{2212}"))
        XCTAssertNotEqual(NewProgressSummary.energyA11yLine(period: "7", kcal: 50),
                          NewProgressSummary.energyA11yLine(period: "7", kcal: -50))
    }

    /// D72: Beispieltage für den Fotolauf füllen nur leere Tage 6 bis 40; mit den Wiegungen der Beispieldaten
    /// (alle 7 Tage, ab vor 30 Tagen) entstehen damit Zeilen der Energie-Karte.
    func testEnergySampleIntake() {
        let now = Date(timeIntervalSince1970: 1_796_428_800)
        var utc = Calendar(identifier: .gregorian); utc.timeZone = TimeZone(identifier: "UTC")!
        let ownDay = utc.startOfDay(for: utc.date(byAdding: .day, value: -10, to: now)!)
        let own = IntakeDay(day: ownDay, kcal: 1800, kcalLow: 1800, kcalHigh: 1800,
                            protein: 90, carbs: 200, fat: 60, hasEstimates: false)
        let filled = NewProgressSummary.energySampleIntake([own], now: now, calendar: utc)
        XCTAssertEqual(filled.count, 35)
        XCTAssertEqual(filled.first(where: { $0.day == ownDay })?.kcal, 1800)
        XCTAssertEqual(filled.map(\.day), filled.map(\.day).sorted())
        let weights: [(date: Date, kg: Double)] = (0..<5).map { week in
            (date: utc.date(byAdding: .day, value: -30 + week * 7, to: now)!, kg: 66 + Double(week) * 0.45)
        }
        let list = NewProgressSummary.energyChanges(now: now, calendar: utc) { date in
            Expenditure.fromData(intake: filled, weights: weights, now: date, calendar: utc).estimate?.mid
        }
        XCTAssertFalse(list.isEmpty)
    }

    /// D88: Veränderung zur vorherigen Wiegung, auf 0,1 gerundet; die älteste hat keine.
    func testWeightLogDelta() {
        let list: [Double] = [70.46, 70.1, 69.5]
        XCTAssertEqual(WeightLogLogic.delta(at: 0, in: list), 0.4)
        XCTAssertEqual(WeightLogLogic.delta(at: 1, in: list), 0.6)
        XCTAssertNil(WeightLogLogic.delta(at: 2, in: list))
        XCTAssertNil(WeightLogLogic.delta(at: 5, in: list))
    }

    /// D97: nächste Essens-Erinnerung heute, sonst morgen Mittag.
    func testNextMealReminder() {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
        let midnight = Date(timeIntervalSince1970: 1_796_428_800)
        let morning = midnight.addingTimeInterval(9 * 3600)
        XCTAssertEqual(ReminderTimes.nextMeal(lunch: 780, dinner: 1170, now: morning, calendar: cal),
                       midnight.addingTimeInterval(780 * 60))
        let afternoon = midnight.addingTimeInterval(15 * 3600)
        XCTAssertEqual(ReminderTimes.nextMeal(lunch: 780, dinner: 1170, now: afternoon, calendar: cal),
                       midnight.addingTimeInterval(1170 * 60))
        let night = midnight.addingTimeInterval(22 * 3600)
        XCTAssertEqual(ReminderTimes.nextMeal(lunch: 780, dinner: 1170, now: night, calendar: cal),
                       midnight.addingTimeInterval(86_400 + 780 * 60))
    }

    /// D101: Ziel mit Rest, am Ziel ohne Rest.
    func testGoalLine() {
        let f: (Double) -> String = { String(format: "%.1f", $0) }
        let line = NewProgressSummary.goalLine(goal: 75, current: 67.5, amount: f)
        XCTAssertTrue(line.contains("75.0") && line.contains("7.5"))
        XCTAssertFalse(NewProgressSummary.goalLine(goal: 75, current: 75.02, amount: f).contains("·"))
        XCTAssertFalse(NewProgressSummary.goalLine(goal: 75, current: nil, amount: f).contains("·"))
    }

    /// D67: Veränderung in Worten, ohne Vorzeichen; fast null heißt „gleich“.
    func testChangeA11yLine() {
        let up = NewProgressSummary.a11yChangeLine(period: "7 Tage", kg: 0.4, amount: { String($0) })
        let down = NewProgressSummary.a11yChangeLine(period: "7 Tage", kg: -0.4, amount: { String($0) })
        let same = NewProgressSummary.a11yChangeLine(period: "7 Tage", kg: 0.01, amount: { String($0) })
        XCTAssertTrue(up.hasPrefix("7 Tage") && up.contains("0.4"))
        XCTAssertTrue(down.contains("0.4") && !down.contains("-0.4"))
        XCTAssertNotEqual(up, down)
        XCTAssertNil(same.rangeOfCharacter(from: CharacterSet(charactersIn: "0123456789").subtracting(CharacterSet(charactersIn: "7"))))
    }

    /// D50: Liste nur mit Zeiträumen, die zwei Wiegungen haben; im Schutzfall leer.
    func testChangesListAndProtection() throws {
        let ctx = try memoryContext()
        let entries = [WeightEntry(date: day(1), kg: 71), WeightEntry(date: day(20), kg: 70)]
        for e in entries { ctx.insert(e) }
        let s = summary(plan: plan(), weights: entries, gate: .normal)
        let days = s.changes().map { $0.days }
        XCTAssertFalse(days.contains(3))
        XCTAssertTrue(days.contains(30))
        XCTAssertTrue(days.contains(nil))
        XCTAssertTrue(summary(plan: plan(), weights: entries, gate: .protectionCase).changes().isEmpty)
    }

    /// D51: Tage bis zum Wiegetag, 0 am Wiegetag selbst.
    func testDaysUntilWeighDay() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        let saturday = Date(timeIntervalSince1970: 1_796_428_800) // 5.12.2026, Samstag
        XCTAssertEqual(cal.component(.weekday, from: saturday), 7)
        XCTAssertEqual(ReminderTimes.daysUntilWeighDay(from: saturday, weekday: 2, calendar: cal), 2)
        XCTAssertEqual(ReminderTimes.daysUntilWeighDay(from: saturday, weekday: 7, calendar: cal), 0)
        XCTAssertEqual(ReminderTimes.daysUntilWeighDay(from: saturday, weekday: 1, calendar: cal), 1)
    }

    /// D63: eine Woche zurück zeigt die sieben Tage davor, ohne „heute“.
    func testWeeksBackShiftsBars() throws {
        let now = NewProgressSummary.make(plan: plan(), weights: [], meals: [], gate: .normal)
        let last = NewProgressSummary.make(plan: plan(), weights: [], meals: [], gate: .normal, weeksBack: 1)
        XCTAssertEqual(last.week.count, 7)
        XCTAssertFalse(last.week.contains { $0.isToday })
        let gap = cal.dateComponents([.day], from: last.week.last!.date, to: now.week.last!.date).day
        XCTAssertEqual(gap, 7)
    }
}
