import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0071 (D241): Leistung der Heute-Seite. Die reinen Berechnungen (Tagessummen, Wochenleiste mit Punkten und Ringen,
/// Tage mit Einträgen, Wochenrückblick) bleiben mit 60 Einträgen am Tag und 90 Tagen Verlauf (5400 Einträge) unter 50 ms.
/// Nur Logik, keine Ansichten. Erzeugte Testdaten im Speicher, keine echten Nutzerdaten. Gemessen wird der Median aus
/// 5 Läufen nach einem Aufwärmlauf; die Grenze bleibt 50 ms. Auf einem langsameren Rechner wächst sie nur so weit, wie eine
/// feste Vergleichsarbeit dort länger dauert (`slowness`).
final class Z2Gp0071PerformanceTests: XCTestCase {
    private let limitMs: Double = 50
    /// Alle vier Berechnungen zusammen: je 50 ms, gemeinsam 100 ms. Auf den geteilten CI-Macs schwankte die Summe
    /// zwischen 42 und 61 ms (6.12.), eine gemeinsame Grenze von 50 ms war darum Zufall.
    private let combinedLimitMs: Double = 100
    /// Gemessene Zeiten; `Z9Gp0071ReportTests` gibt sie als letzte Testklasse aus (die CI zeigt nur das Ende des Logs).
    static var results: [String: Double] = [:]
    /// Dauer der Vergleichsarbeit auf den üblichen CI-Macs (macos-26, Apple-Chip). Die Tagessumme enthält dieselbe Arbeit und
    /// brauchte dort in vier Läufen vom 16. bis 22.12.2026 zwischen 11,6 und 17,8 ms; 18 ms ist also schon der langsamste Fall.
    private let referenceMs: Double = 18
    private let entriesPerDay = 60
    private let days = 90

    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }()

    /// Montag, 30.11.2026, 08:00: Wochenrückblick ist an diesem Tag sichtbar.
    private var now: Date { calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 8)) ?? .now }

    /// Eine volle Woche in der Vergangenheit (Mo 23.11. bis So 29.11.): alle sieben Tage haben Einträge.
    private var fullWeek: [Date] {
        let past: Date = calendar.date(byAdding: .day, value: -3, to: now) ?? now
        return NewTodayWeek.stripDays(containing: past, stage2: true, calendar: calendar)
    }

    private func makeMeals() -> [Meal] {
        let today: Date = calendar.startOfDay(for: now)
        var meals: [Meal] = []
        meals.reserveCapacity(entriesPerDay * days)
        for d in 0..<days {
            guard let base = calendar.date(byAdding: .day, value: -d, to: today) else { continue }
            for i in 0..<entriesPerDay {
                let date = base.addingTimeInterval(Double(i) * 60 * 10 + 60)
                meals.append(Meal(date: date, name: "Test \(d)-\(i)", kcal: 30 + Double(i), protein: 1 + Double(i % 5),
                                  carbs: 3, fat: 1, confidence: i % 2 == 0 ? "medium" : "manual"))
            }
        }
        return meals
    }

    /// Median in Millisekunden aus `runs` Läufen nach einem Aufwärmlauf.
    private func medianMs(runs: Int = 5, _ work: () -> Void) -> Double {
        work()
        let clock = ContinuousClock()
        var times: [Double] = []
        for _ in 0..<runs {
            let d = clock.measure { work() }
            let c = d.components
            times.append(Double(c.seconds) * 1000 + Double(c.attoseconds) / 1e15)
        }
        times.sort()
        return times[times.count / 2]
    }

    /// Wie viel langsamer ist dieser Rechner als der übliche? Nie unter 1. Gemessen mit Arbeit, die nur hier im Test steht
    /// (Datum jedes Eintrags lesen und mit einem Tag vergleichen): Wird die App langsamer, wächst die Grenze nicht mit.
    /// `allowsFaster` nur für die Gegenprobe (T3): Auf einem schnelleren Rechner ist auch die gebremste App schneller.
    private func slowness(_ meals: [Meal], allowsFaster: Bool = false) -> Double {
        var sink = 0
        let ms = medianMs {
            for meal in meals where calendar.isDate(meal.date, inSameDayAs: now) { sink += 1 }
        }
        XCTAssertEqual(sink, 6 * entriesPerDay)
        print("GP-0071 Vergleichsarbeit: \(ms) ms (üblich höchstens \(referenceMs))")
        Self.results["Vergleichsarbeit"] = ms
        return allowsFaster ? ms / referenceMs : max(ms / referenceMs, 1)
    }

    func testTestDataShape() {
        let meals = makeMeals()
        XCTAssertEqual(meals.count, 5400)
        XCTAssertEqual(meals.on(calendar.startOfDay(for: now), calendar: calendar).count, 60)
    }

    /// Der Durchgang für die Wochenleiste liefert dieselben Werte wie Punkt und Ring je Tag.
    func testStripInfoMatchesPerDayFunctions() {
        let meals = makeMeals().filter { m in calendar.component(.day, from: m.date) % 3 != 0 }
        let week = fullWeek
        let info = NewTodayWeek.stripInfo(for: week, plan: nil, meals: meals, calendar: calendar)
        XCTAssertEqual(info.count, 7)
        for (d, i) in zip(week, info) {
            XCTAssertEqual(i.has, NewTodayWeek.hasEntries(d, meals: meals, calendar: calendar))
            XCTAssertEqual(i.progress, NewTodayWeek.progress(d, plan: nil, meals: meals, calendar: calendar), accuracy: 1e-9)
        }
        XCTAssertTrue(info.contains { !$0.has })
        XCTAssertTrue(info.contains { $0.has })
    }

    func testDaySummaryUnderLimit() {
        let meals = makeMeals()
        let limit: Double = limitMs * slowness(meals)
        var sink = 0.0
        let ms = medianMs { sink += NewTodaySummary.make(plan: nil, meals: meals, day: now, calendar: calendar).eaten.kcal }
        print("GP-0071 Tagessumme: \(ms) ms (Grenze \(limit))")
        Self.results["Tagessumme"] = ms
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limit)
    }

    func testWeekStripUnderLimit() {
        let meals = makeMeals()
        let week = fullWeek
        let limit: Double = limitMs * slowness(meals)
        var sink = 0.0
        let ms = medianMs {
            for i in NewTodayWeek.stripInfo(for: week, plan: nil, meals: meals, calendar: calendar) {
                sink += (i.has ? 1 : 0) + i.progress
            }
        }
        print("GP-0071 Wochenleiste (Punkte und Ringe): \(ms) ms (Grenze \(limit))")
        Self.results["Wochenleiste (Punkte und Ringe)"] = ms
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limit)
    }

    /// Gegenprobe (T2, 28.12.2026): Die Vergleichsarbeit darf eine echte Verlangsamung nicht verdecken. Dieselben Berechnungen der App
    /// mit eingebauter Bremse (mehrfach ausgeführt) müssen auf jedem Rechner über derselben, dort geltenden Grenze liegen.
    /// Die Bremsen folgen dem Abstand auf dem Apple-Chip: Tagessumme ab 11,6 ms, Wochenleiste ab 7,6 ms, alles zusammen ab 35,5 ms.
    func testRealSlowdownExceedsTheLimit() {
        let meals = makeMeals()
        let week = fullWeek
        let factor: Double = slowness(meals, allowsFaster: true)
        var sink = 0.0
        func day() { sink += NewTodaySummary.make(plan: nil, meals: meals, day: now, calendar: calendar).eaten.kcal }
        func strip() {
            for i in NewTodayWeek.stripInfo(for: week, plan: nil, meals: meals, calendar: calendar) { sink += i.progress + 1 }
        }
        func whole() {
            day()
            strip()
            sink += Double(DaysWithEntries.count(dates: meals.map(\.date), now: now, calendar: calendar))
            sink += Double(WeekReview.content(meals: meals, weights: [(date: now, kg: 70)], plan: nil, state: .normal, now: now,
                                              calendar: calendar).loggedDays)
        }
        let cases: [(name: String, brake: Int, limit: Double, work: () -> Void)] = [
            ("Tagessumme", 6, limitMs, day), ("Wochenleiste", 9, limitMs, strip), ("Alles zusammen", 4, combinedLimitMs, whole)
        ]
        for c in cases {
            let ms = medianMs(runs: 3) { for _ in 0..<c.brake { c.work() } }
            print("GP-0071 \(c.name) mit Bremse ×\(c.brake): \(ms) ms (Grenze \(c.limit * factor))")
            Self.results["Bremse ×\(c.brake) \(c.name)"] = ms
            XCTAssertGreaterThan(ms, c.limit * factor, "\(c.name): Eine \(c.brake)-fach langsamere App fiele nicht auf")
        }
        XCTAssertGreaterThan(sink, 0)
    }

    func testDaysWithEntriesUnderLimit() {
        let dates = makeMeals().map(\.date)
        var sink = 0
        let ms = medianMs { sink += DaysWithEntries.count(dates: dates, now: now, calendar: calendar) }
        print("GP-0071 Tage mit Einträgen: \(ms) ms (Grenze \(limitMs))")
        Self.results["Tage mit Einträgen"] = ms
        XCTAssertEqual(sink / 6, 7)
        XCTAssertLessThan(ms, limitMs)
    }

    func testWeekReviewUnderLimit() {
        let meals = makeMeals()
        let weights: [(date: Date, kg: Double)] = (0..<days).compactMap { d in
            calendar.date(byAdding: .day, value: -d, to: now).map { (date: $0, kg: 70 + Double(d % 7) * 0.1) }
        }
        var sink = 0
        let ms = medianMs {
            sink += WeekReview.content(meals: meals, weights: weights, plan: nil, state: .normal, now: now,
                                       calendar: calendar).loggedDays
        }
        print("GP-0071 Wochenrückblick: \(ms) ms (Grenze \(limitMs))")
        Self.results["Wochenrückblick"] = ms
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limitMs)
    }

    func testWholeTodayPageUnderLimit() {
        let meals = makeMeals()
        let weights: [(date: Date, kg: Double)] = [(date: now, kg: 70)]
        let week = fullWeek
        let limit: Double = combinedLimitMs * slowness(meals)
        var sink = 0.0
        let ms = medianMs {
            sink += NewTodaySummary.make(plan: nil, meals: meals, day: now, calendar: calendar).eaten.kcal
            for i in NewTodayWeek.stripInfo(for: week, plan: nil, meals: meals, calendar: calendar) {
                sink += (i.has ? 1 : 0) + i.progress
            }
            sink += Double(DaysWithEntries.count(dates: meals.map(\.date), now: now, calendar: calendar))
            sink += Double(WeekReview.content(meals: meals, weights: weights, plan: nil, state: .normal, now: now,
                                              calendar: calendar).loggedDays)
        }
        print("GP-0071 Alles zusammen: \(ms) ms (Grenze \(limit))")
        Self.results["Alles zusammen"] = ms
        XCTAssertGreaterThan(sink, 0)
        XCTAssertLessThan(ms, limit)
    }
}

/// Sortiert nach den Messklassen, damit die Zeiten am Ende des CI-Logs stehen.
final class Z9Gp0071ReportTests: XCTestCase {
    func testPrintTimes() {
        for (name, ms) in Z2Gp0071PerformanceTests.results.sorted(by: { $0.key < $1.key }) {
            print("GP-0071 GEMESSEN \(name): \(ms) ms (Grenze auf dem Apple-Chip 50 ms, zusammen 100 ms)")
        }
    }
}
