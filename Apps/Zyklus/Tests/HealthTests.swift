import SwiftData
import XCTest
@testable import Zyklus

/// Perioden aus Apple Health: alles kommt an, nichts doppelt, Eigenes bleibt. Ohne HealthKit, mit erfundenen Tagen.
@MainActor
final class HealthTests: XCTestCase {
    private var container: ModelContainer?

    override func setUp() async throws {
        let made = try ModelContainer(for: DayLog.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        Diary.deleteAll(in: ModelContext(made))
    }

    override func tearDown() async throws {
        if let container { Diary.deleteAll(in: ModelContext(container)) }
        container = nil
    }

    private func makeContext() throws -> ModelContext { ModelContext(try XCTUnwrap(container)) }

    private func d(_ m: Int, _ day: Int) -> Date {
        CycleMath.calendar.date(from: DateComponents(year: 2026, month: m, day: day))!
    }

    private func period(_ start: Date, _ levels: [Int]) -> [HealthMerge.Entry] {
        levels.enumerated().map { HealthMerge.Entry(day: CycleMath.add($0.offset, to: start), level: $0.element) }
    }

    /// Sieben Perioden, also sechs abgeschlossene Zyklen: 28, 29, 27, 30, 28, 28 Tage. Je vier Tage, danach „keine Blutung“.
    private let cycles = [28, 29, 27, 30, 28, 28]
    private func sample(_ first: Date) -> (starts: [Date], entries: [HealthMerge.Entry]) {
        var starts = [first]
        for length in cycles { starts.append(CycleMath.add(length, to: starts[starts.count - 1])) }
        return (starts, starts.flatMap { period($0, [3, 4, 2, 1, 5]) })
    }

    func testSixCyclesArriveOnceAndDriveTheForecast() throws {
        let context = try makeContext()
        let (starts, entries) = sample(d(6, 1))
        let today = CycleMath.add(12, to: starts[6])
        // Eine zweite App hat dieselben Tage noch einmal abgelegt.
        let days = HealthMerge.days(entries + entries, today: today)
        XCTAssertEqual(Diary.importHealth(days, today: today, in: context), 28)

        let spans = Diary.periodSpans(Diary.all(context))
        XCTAssertEqual(spans.map(\.start), starts)
        XCTAssertEqual(spans.map(\.length), Array(repeating: 4, count: 7))
        XCTAssertFalse(spans.contains { $0.isLengthUnknown }, "Das Ende steht dort ausdrücklich")
        XCTAssertEqual(Diary.log(for: starts[0], in: context)?.flow, .medium)
        XCTAssertNil(Diary.log(for: CycleMath.add(3, to: starts[0]), in: context)?.flow, "ohne Angabe dort keine hier")

        let forecast = CycleMath.forecast(periods: spans, today: today, usualCycle: 40, usualPeriod: 9)
        XCTAssertTrue(forecast.basedOnHistory)
        XCTAssertEqual(forecast.recentCycles, cycles)
        XCTAssertEqual(forecast.periodLength, 4)
        XCTAssertEqual(forecast.cycleDay, 13)

        XCTAssertEqual(Diary.importHealth(days, today: today, in: context), 0, "Noch einmal: nichts doppelt")
        XCTAssertEqual(Diary.all(context).count, 28)
    }

    func testOwnEntriesAreNeverChanged() throws {
        let context = try makeContext()
        let today = d(12, 1)
        // Eigene Periode mit genanntem Ende; ein Tag mit „keine Blutung“; ein Tag nur mit Beschwerden.
        for day in 3...5 { context.insert(DayLog(day: d(9, day), isPeriod: true, flow: .light, note: "eigen")) }
        Diary.endPeriod(startedOn: d(9, 3))
        context.insert(DayLog(day: d(10, 2), declined: [.flow]))
        context.insert(DayLog(day: d(11, 1), symptoms: [.cramps], note: "Bauchweh"))
        let days = HealthMerge.days(period(d(9, 1), [4, 4, 4, 4, 4, 4, 4]) + period(d(10, 1), [3, 3]) + period(d(11, 1), [4, 3]), today: today)
        XCTAssertEqual(Diary.importHealth(days, today: today, in: context), 3, "nur der 1. Oktober, der 1. und der 2. November")

        let spans = Diary.periodSpans(Diary.all(context))
        XCTAssertEqual(spans.map(\.start), [d(9, 3), d(10, 1), d(11, 1)])
        XCTAssertEqual(spans.map(\.length), [3, 1, 2])
        XCTAssertEqual(Diary.log(for: d(9, 4), in: context)?.flow, .light)
        XCTAssertEqual(Diary.log(for: d(9, 4), in: context)?.note, "eigen")
        XCTAssertEqual(Diary.log(for: d(10, 2), in: context)?.isPeriod, false)
        let november = try XCTUnwrap(Diary.log(for: d(11, 1), in: context))
        XCTAssertTrue(november.isPeriod)
        XCTAssertEqual(november.symptoms, [.cramps])
        XCTAssertEqual(november.note, "Bauchweh")
    }

    /// Ist das Ende der eigenen Periode nicht bekannt, kommen spätere Tage dazu, frühere nie: Der Beginn gehört der Person.
    func testOpenPeriodGetsLaterDaysOnly() throws {
        let context = try makeContext()
        let today = d(12, 5)
        context.insert(DayLog(day: d(12, 3), isPeriod: true))
        let days = HealthMerge.days(period(d(12, 2), [3, 3, 3, 3]), today: today)
        XCTAssertEqual(Diary.importHealth(days, today: today, in: context), 2)
        let span = try XCTUnwrap(Diary.periodSpans(Diary.all(context)).last)
        XCTAssertEqual(span.start, d(12, 3))
        XCTAssertEqual(span.end, today)
        XCTAssertFalse(Diary.endedFlag(span.start), "Sie läuft bis heute")
    }

    func testWithoutPermissionNothingChanges() throws {
        let context = try makeContext()
        context.insert(DayLog(day: d(12, 1), isPeriod: true))
        let store = CycleStore()
        XCTAssertEqual(store.take([], in: context), .nothing(T("health.none")))
        XCTAssertEqual(Diary.all(context).count, 1)
        XCTAssertFalse(PlanView.answersQuestion(.nothing(""), last: PeriodSpan(start: store.today, length: 1), today: store.today))
    }

    /// Im Einstieg geht es nur weiter, wenn die jüngste Periode die Frage beantwortet.
    func testStartGoesOnOnlyWithARecentPeriod() throws {
        let context = try makeContext()
        let store = CycleStore()
        let recent = CycleMath.add(-20, to: store.today), old = CycleMath.add(-300, to: store.today)
        XCTAssertEqual(store.take([DayValue(day: recent, isPeriod: true)], in: context), .added(1))
        XCTAssertTrue(PlanView.answersQuestion(.added(1), last: Diary.periodSpans(Diary.all(context)).last, today: store.today))
        XCTAssertFalse(PlanView.answersQuestion(.added(1), last: PeriodSpan(start: old, length: 4), today: store.today))
    }

    func testDaysOfAnEntry() throws {
        let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = berlin
        func at(_ day: Int, _ hour: Int) -> Date { calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))! }
        XCTAssertEqual(HealthMerge.dayKeys(from: at(3, 12), to: at(3, 12), zone: berlin), [20261203])
        XCTAssertEqual(HealthMerge.dayKeys(from: at(3, 0), to: at(4, 0), zone: berlin), [20261203], "Mitternacht gehört nicht zum nächsten Tag")
        XCTAssertEqual(HealthMerge.dayKeys(from: at(3, 0), to: at(5, 9), zone: berlin), [20261203, 20261204, 20261205])
        XCTAssertEqual(HealthMerge.dayKeys(from: at(1, 0), to: at(28, 0), zone: berlin), [], "So lang ist keine Periode")
        // Zukunft, Unbekanntes und „keine Blutung“ allein ergeben keinen Periodentag.
        let entries = [HealthMerge.Entry(day: d(12, 9), level: 3), .init(day: d(12, 1), level: 5), .init(day: d(12, 2), level: 77)]
        XCTAssertEqual(HealthMerge.days(entries, today: d(12, 5)), [])
    }

    func testTextsExist() {
        for key in ["health.import", "health.detail", "health.none", "health.known", "health.failed"] { XCTAssertNotEqual(T(key), key) }
    }
}
