import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0145 (D299): Leistungstest „Start“ (Heute) bei 1 Jahr Daten. Der Aufbau aller Seiten-Modelle mit den neuen Karten
/// (Tageszusammenfassung, Serie, Tageswertung, Essensvorschläge, Mahlzeit-Gruppen, Aktivität, Mikro-Ringe, Wochenleiste
/// mit Ringen und Punkten, Wochenrückblick, Gewichtsverlauf) bleibt mit 365 Tagen × 4 Mahlzeiten und täglichen Wiegungen
/// unter einer großzügigen Grenze. Nur reine Funktionen, keine Ansichten. Erzeugte Testdaten im Speicher, keine echten
/// Nutzerdaten. Gemessen wird der Median aus 5 Läufen nach einem Aufwärmlauf. Die Grenzen liegen weit über dem Messwert
/// (mindestens Faktor 10), damit Schwankungen der geteilten CI-Macs nie zufällig rot werden; sie fangen nur grobe
/// Einbrüche (z. B. eine Rechnung, die je Eintrag die ganze Liste durchläuft).
final class Z2Gp0145StartYearPerformanceTests: XCTestCase {
    private let limitMs: Double = 250
    private let combinedLimitMs: Double = 1000
    private let weightLimitMs: Double = 7000
    /// Gemessene Zeiten; `Z9Gp0145ReportTests` gibt sie als letzte Testklasse aus (die CI zeigt nur das Ende des Logs).
    static var results: [String: Double] = [:]
    private let days = 365
    private let mealHours = [8, 12, 15, 19]

    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }()

    /// Sonntag, 6.12.2026, 20:00.
    private var now: Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: 6, hour: 20)) ?? .now }
    private var today: Date { calendar.startOfDay(for: now) }

    private func makePlan(goal: String) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": "75",
            "activity": "medium", "trainingDays": "3", "edHistory": "no"
        ]))
    }

    private func makeMeals() -> [Meal] {
        var meals: [Meal] = []
        meals.reserveCapacity(days * mealHours.count)
        for d in 0..<days {
            guard let base = calendar.date(byAdding: .day, value: -d, to: today) else { continue }
            for (i, hour) in mealHours.enumerated() {
                let date = base.addingTimeInterval(Double(hour) * 3600 + 60)
                let meal = Meal(date: date, name: "Gericht \((d + i) % 14)", kcal: 400 + Double(i * 90),
                                protein: 20 + Double(i * 4), carbs: 45, fat: 15,
                                confidence: i % 2 == 0 ? "medium" : "manual")
                meal.micros = ["fiber": 6, "sugars": 9, "sodium": 500]
                meals.append(meal)
            }
        }
        return meals
    }

    private func makeWeights() -> [(date: Date, kg: Double)] {
        (0..<days).compactMap { d in
            calendar.date(byAdding: .day, value: -d, to: now).map { (date: $0, kg: 75 + Double(d % 9) * 0.1) }
        }
    }

    private var week: [Date] { NewTodayWeek.stripDays(containing: now, stage2: true, calendar: calendar) }

    /// Median in Millisekunden aus `runs` Läufen nach einem Aufwärmlauf.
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

    private func record(_ name: String, _ ms: Double, limit: Double) {
        print("GP-0145 \(name): \(ms) ms (Grenze \(limit))")
        Self.results[name] = ms
    }

    // MARK: Testdaten

    func testTestDataShape() {
        let meals = makeMeals()
        XCTAssertEqual(meals.count, 365 * 4)
        XCTAssertEqual(meals.on(today, calendar: calendar).count, 4)
        XCTAssertEqual(makeWeights().count, 365)
        XCTAssertEqual(NewTodayMicros.make(meals: meals.on(today, calendar: calendar)).values.count, 3)
    }

    // MARK: Einzelne Karten

    func testSummaryAndScoreUnderLimit() {
        let meals = makeMeals()
        let plan = makePlan(goal: "gain")
        var sink = 0.0
        let ms = medianMs {
            let s = NewTodaySummary.make(plan: plan, meals: meals, day: now, calendar: calendar, extraKcal: 200)
            sink += s.eaten.kcal + Double(NewDayScore.score(summary: s, hasPlan: true) ?? 0)
        }
        record("Tageszusammenfassung und Tageswertung", ms, limit: limitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limitMs)
    }

    func testStreakUnderLimit() {
        let dates = makeMeals().map(\.date)
        let weekDays = week
        var sink = 0
        let ms = medianMs {
            let r = Z2Streak.result(dates: dates, now: now, calendar: calendar)
            sink += r.days + Z2Streak.badgeCount(dates: dates, stage2: true, now: now, calendar: calendar)
            sink += Z2Streak.marks(for: weekDays, dates: dates, now: now, calendar: calendar).count
        }
        record("Serie", ms, limit: limitMs)
        XCTAssertGreaterThanOrEqual(sink, 365)
        XCTAssertLessThan(ms, limitMs)
    }

    func testMealGroupsAndMicroRingsUnderLimit() {
        let meals = makeMeals()
        var sink = 0
        let ms = medianMs {
            let dayMeals = meals.on(today, calendar: calendar)
            sink += TodayTimeGroups.groups(of: dayMeals, calendar: calendar).count
            let micros = NewTodayMicros.make(meals: dayMeals)
            sink += Z2MicroRings.rings(from: micros, showsTargets: true).count
            sink += Z2MicroRings.rings(from: micros, showsTargets: false).count
        }
        record("Mahlzeit-Gruppen und Mikro-Ringe", ms, limit: limitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limitMs)
    }

    func testIdeasUnderLimit() {
        let meals = makeMeals()
        let plan = makePlan(goal: "gain")
        let protection = Protection(plan: plan)
        let favorites: [FavoriteMeal] = meals.prefix(10).map { FavoriteMeal(from: $0) }
        var sink = 0
        let ms = medianMs {
            let dayMeals = meals.on(today, calendar: calendar)
            let targets = DayTargets.make(plan: plan, on: now, calendar: calendar)
            let remaining = targets.kcal - dayMeals.totals.kcal
            let own = TodayIdeas.ownCandidates(favorites: favorites, meals: meals, ownFoods: [], ownDishes: [],
                                               tolerableFirst: false)
            let list = TodayIdeas.list(remainingKcal: remaining, remainingProtein: targets.protein - dayMeals.totals.protein,
                                       appetite: nil, excluding: [], withinBudget: false)
            if case .ideas(let ideas) = NewTodayIdeas.state(stage2: true, isToday: true, own: own, list: list,
                                                            remainingKcal: remaining, withinBudget: false,
                                                            paused: false, skippedDay: "", now: now,
                                                            protection: protection, calendar: calendar) {
                sink += ideas.count
            }
            sink += own.count + list.count
        }
        record("Essensvorschläge", ms, limit: limitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limitMs)
    }

    func testActivityBonusUnderLimit() {
        var sink = 0.0
        let ms = medianMs {
            for kcal in stride(from: 0.0, through: 1500.0, by: 5.0) {
                sink += Z2Activity.goalBonus(burnedKcal: kcal, optedIn: true, protection: false, active: true)
            }
        }
        record("Aktivität", ms, limit: limitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limitMs)
    }

    func testWeekStripAndReviewUnderLimit() {
        let meals = makeMeals()
        let weights = makeWeights()
        let plan = makePlan(goal: "gain")
        let weekDays = week
        var sink = 0.0
        let ms = medianMs {
            for i in NewTodayWeek.stripInfo(for: weekDays, plan: plan, meals: meals, calendar: calendar) {
                sink += (i.has ? 1 : 0) + i.progress
                if let ring = Z2WeekRings.ring(stage2: true, showsNumbers: true, has: i.has, progress: i.progress) {
                    sink += ring.fill ?? 0
                }
            }
            sink += Double(DaysWithEntries.count(dates: meals.map(\.date), now: now, calendar: calendar))
            sink += Double(WeekReview.content(meals: meals, weights: weights, plan: plan, state: .normal, now: now,
                                              calendar: calendar).loggedDays)
        }
        record("Wochenleiste, Ringe und Wochenrückblick", ms, limit: limitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limitMs)
    }

    /// Der Gewichtsverlauf (Fortschritt, nicht Heute) war mit einem Jahr täglicher Wiegungen der langsamste Teil
    /// (gemessen auf der CI: rund 670 ms für alle vier Zeiträume zusammen). Darum eine eigene, weitere Grenze
    /// (mindestens Faktor 10 über dem Messwert) und getrennte Messwerte für Verlauf und Wochenkurve.
    func testWeightHistoryUnderLimit() {
        let weights = makeWeights()
        var sink = 0
        let ms = medianMs {
            for range in Z2WeightHistory.Range.allCases {
                let model = Z2WeightHistory.make(weights: weights, range: range, goalKg: 80, showsGoal: true,
                                                 now: now, calendar: calendar)
                sink += model.points.count + model.trend.count
            }
        }
        record("Gewichtsverlauf (4 Zeiträume)", ms, limit: weightLimitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, weightLimitMs)
    }

    func testWeightWeekCurveUnderLimit() {
        let weights = makeWeights()
        var sink = 0
        let ms = medianMs { sink += WeightWeekCurve.make(weights, calendar: calendar).count }
        record("Gewichts-Wochenkurve", ms, limit: weightLimitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, weightLimitMs)
    }

    // MARK: Ganze Seite

    /// Alles, was „Heute“ beim Aufbau rechnet, in einem Durchgang: Stufe 2 mit Plan (Zunehmen) und mit Budget-Ziel (Halten).
    func testWholeStartPageUnderLimit() {
        let meals = makeMeals()
        let weights = makeWeights()
        let weekDays = week
        let favorites: [FavoriteMeal] = meals.prefix(10).map { FavoriteMeal(from: $0) }
        let plans = [makePlan(goal: "gain"), makePlan(goal: "maintain")]
        var sink = 0.0
        let ms = medianMs {
            for plan in plans {
                let dayMeals = meals.on(today, calendar: calendar)
                let summary = NewTodaySummary.make(plan: plan, meals: meals, day: now, calendar: calendar,
                                                   extraKcal: Z2Activity.goalBonus(burnedKcal: 450, optedIn: true,
                                                                                  protection: false, active: true))
                sink += summary.eaten.kcal + Double(NewDayScore.score(summary: summary, hasPlan: true) ?? 0)
                sink += Double(Z2Streak.result(dates: meals.map(\.date), now: now, calendar: calendar).days)
                sink += Double(Z2Streak.marks(for: weekDays, dates: meals.map(\.date), now: now, calendar: calendar).count)
                sink += Double(TodayTimeGroups.groups(of: dayMeals, calendar: calendar).count)
                sink += Double(Z2MicroRings.rings(from: NewTodayMicros.make(meals: dayMeals), showsTargets: true).count)
                for i in NewTodayWeek.stripInfo(for: weekDays, plan: plan, meals: meals, calendar: calendar) {
                    sink += (i.has ? 1 : 0) + i.progress
                }
                let remaining = summary.targets.kcal - dayMeals.totals.kcal
                let budget = summary.isBudget
                let own = TodayIdeas.ownCandidates(favorites: favorites, meals: meals, ownFoods: [], ownDishes: [],
                                                   tolerableFirst: false)
                let list = TodayIdeas.list(remainingKcal: remaining, remainingProtein: summary.targets.protein
                                           - dayMeals.totals.protein, appetite: nil, excluding: [], withinBudget: budget)
                if case .ideas(let ideas) = NewTodayIdeas.state(stage2: true, isToday: true, own: own, list: list,
                                                                remainingKcal: remaining, withinBudget: budget,
                                                                paused: false, skippedDay: "", now: now,
                                                                protection: Protection(plan: plan), calendar: calendar) {
                    sink += Double(ideas.count)
                }
                sink += Double(DaysWithEntries.count(dates: meals.map(\.date), now: now, calendar: calendar))
                sink += Double(WeekReview.content(meals: meals, weights: weights, plan: plan, state: .normal, now: now,
                                                  calendar: calendar).loggedDays)
            }
        }
        record("Ganze Start-Seite (2 Pläne)", ms, limit: combinedLimitMs)
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, combinedLimitMs)
    }
}

/// Sortiert nach den Messklassen, damit die Zeiten am Ende des CI-Logs stehen.
final class Z9Gp0145ReportTests: XCTestCase {
    func testPrintTimes() {
        for (name, ms) in Z2Gp0145StartYearPerformanceTests.results.sorted(by: { $0.key < $1.key }) {
            print("GP-0145 GEMESSEN \(name): \(ms) ms")
        }
    }
}
