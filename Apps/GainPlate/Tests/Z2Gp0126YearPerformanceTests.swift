import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0126 (D288): Leistung der Stufe-2-Seiten mit einem Jahr Einträgen (365 Tage mal 4 Mahlzeiten, tägliche Wiegung).
/// Gemessen wird nur die Berechnung der Seiten-Modelle (reine Funktionen, keine Ansichten): Heute (Tagessumme,
/// Wochenleiste, Tage mit Einträgen), Verlauf (Monatspunkte und Monatsraster, D277) und Fortschritt
/// (`NewProgressSummary.make`, Gewichtsverlauf). Erzeugte Testdaten im Speicher, keine echten Nutzerdaten.
/// Gemessen wird der Median aus 5 Läufen nach einem Aufwärmlauf. Die Grenze liegt mit großem Abstand über dem
/// gemessenen Wert (Lehre 6.12.: eine knappe 50-ms-Grenze scheiterte auf den geteilten CI-Macs mit 51 bis 65 ms).
final class Z2Gp0126YearPerformanceTests: XCTestCase {
    /// Grenze je Seite und für alle zusammen (Millisekunden). Gemessen auf der CI (6.12.): Heute 8,4 ms, Verlauf 2,1 ms,
    /// Fortschritt 34,5 ms, Summe 45,1 ms; die Grenzen liegen mehr als Faktor 10 darüber.
    private let pageLimitMs: Double = 500
    private let combinedLimitMs: Double = 1000
    static var results: [String: Double] = [:]
    private let days = 365
    private let mealsPerDay = 4

    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }()

    private var now: Date { calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 20)) ?? .now }

    private func makeMeals() -> [Meal] {
        let today: Date = calendar.startOfDay(for: now)
        var meals: [Meal] = []
        meals.reserveCapacity(days * mealsPerDay)
        for d in 0..<days {
            guard let base = calendar.date(byAdding: .day, value: -d, to: today) else { continue }
            for i in 0..<mealsPerDay {
                let date = base.addingTimeInterval(Double(8 + i * 4) * 3600)
                meals.append(Meal(date: date, name: "Test \(d)-\(i)", kcal: 400 + Double(i) * 150, protein: 20 + Double(i),
                                  carbs: 50, fat: 15, confidence: i % 2 == 0 ? "medium" : "manual"))
            }
        }
        return meals
    }

    private func makeWeights() -> [WeightEntry] {
        let today: Date = calendar.startOfDay(for: now)
        return (0..<days).compactMap { d in
            calendar.date(byAdding: .day, value: -d, to: today).map {
                WeightEntry(date: $0.addingTimeInterval(7 * 3600), kg: 70 + Double((days - d) % 9) * 0.1)
            }
        }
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

    private func today() -> Double {
        let meals = makeMeals()
        let week = NewTodayWeek.stripDays(containing: now, stage2: true, calendar: calendar)
        var sink = 0.0
        let ms = medianMs {
            sink += NewTodaySummary.make(plan: nil, meals: meals, day: now, calendar: calendar).eaten.kcal
            for i in NewTodayWeek.stripInfo(for: week, plan: nil, meals: meals, calendar: calendar) {
                sink += (i.has ? 1 : 0) + i.progress
            }
            sink += Double(DaysWithEntries.count(dates: meals.map(\.date), now: now, calendar: calendar))
        }
        XCTAssertGreaterThan(sink, 0)
        return ms
    }

    private func history() -> Double {
        let dates = makeMeals().map(\.date)
        var sink = 0
        let ms = medianMs {
            for m in 0..<12 {
                guard let month = calendar.date(byAdding: .month, value: -m, to: now) else { continue }
                sink += Z2MonthDots.daysWithEntries(dates: dates, month: month, calendar: calendar).count
                sink += Z2MonthDots.grid(month: month, calendar: calendar).count
            }
        }
        XCTAssertGreaterThan(sink, 300)
        return ms
    }

    private func progress() -> Double {
        let meals = makeMeals()
        let weights = makeWeights()
        var sink = 0.0
        let ms = medianMs {
            let s = NewProgressSummary.make(plan: nil, weights: weights, meals: meals, gate: GateState(), now: now, calendar: calendar)
            sink += Double(s.weightPoints.count) + s.week.reduce(0) { $0 + $1.eaten }
            for range in NewProgressSummary.WeightRange.allCases {
                sink += Double(s.rangePoints(range, now: now, calendar: calendar).count)
                sink += s.rangeChange(range, now: now, calendar: calendar) ?? 0
            }
        }
        XCTAssertGreaterThan(sink, 0)
        return ms
    }

    func testTestDataShape() {
        XCTAssertEqual(makeMeals().count, 1460)
        XCTAssertEqual(makeWeights().count, 365)
    }

    func testTodayUnderLimit() {
        let ms = today()
        print("GP-0126 Heute (1 Jahr): \(ms) ms (Grenze \(pageLimitMs))")
        Self.results["Heute"] = ms
        XCTAssertLessThan(ms, pageLimitMs)
    }

    func testHistoryUnderLimit() {
        let ms = history()
        print("GP-0126 Verlauf, 12 Monate (1 Jahr): \(ms) ms (Grenze \(pageLimitMs))")
        Self.results["Verlauf"] = ms
        XCTAssertLessThan(ms, pageLimitMs)
    }

    func testProgressUnderLimit() {
        let ms = progress()
        print("GP-0126 Fortschritt (1 Jahr): \(ms) ms (Grenze \(pageLimitMs))")
        Self.results["Fortschritt"] = ms
        XCTAssertLessThan(ms, pageLimitMs)
    }

    func testAllPagesTogetherUnderLimit() {
        let total = today() + history() + progress()
        print("GP-0126 Summe aller Seiten (1 Jahr): \(total) ms (Grenze \(combinedLimitMs))")
        Self.results["Summe"] = total
        XCTAssertLessThan(total, combinedLimitMs)
    }
}

/// Sortiert nach den Messklassen, damit die Zeiten am Ende des CI-Logs stehen.
final class Z9Gp0126ReportTests: XCTestCase {
    func testPrintTimes() {
        for (name, ms) in Z2Gp0126YearPerformanceTests.results.sorted(by: { $0.key < $1.key }) {
            print("GP-0126 GEMESSEN \(name): \(ms) ms")
        }
    }
}
