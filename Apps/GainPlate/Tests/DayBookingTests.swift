import PhotoCore
import SwiftData
import XCTest
@testable import GainPlate

/// Spitzenplan 30.12.: Auf einen Tag mit „Tag als Summe“ kommt auf keinem Weg still etwas dazu, und nichts geht verloren.
@MainActor
final class DayBookingTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private var suites: [String] = []

    override func tearDown() {
        for suite in suites { UserDefaults(suiteName: suite)?.removePersistentDomain(forName: suite) }
        suites = []
        containers = []
        MealUndo.shared.pending = nil
        super.tearDown()
    }

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults() throws -> UserDefaults {
        let suite = "test.gainplate.daybooking.\(UUID().uuidString)"
        suites.append(suite)
        return try XCTUnwrap(UserDefaults(suiteName: suite))
    }

    private func at(_ days: Int, _ hour: Int) -> Date {
        let calendar = Calendar.app
        let day: Date = calendar.date(byAdding: .day, value: days, to: calendar.startOfDay(for: .now)) ?? .now
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
    }

    private func addSummary(_ days: Int, kcal: Double = 2_000, in ctx: ModelContext) throws {
        ctx.insert(DaySummaryEntry(day: at(days, 0), kcal: kcal).makeMeal())
        try ctx.save()
    }

    private func kcal(_ days: Int, in ctx: ModelContext) -> [Double] {
        DayConflict.meals(on: at(days, 0), in: ctx).map(\.kcal).sorted()
    }

    private func skyr(_ days: Int, _ hour: Int = 13) -> Meal { Meal(date: at(days, hour), name: "Skyr", kcal: 180, protein: 20) }

    // MARK: Einfügen und Kopieren

    func testPasteLeavesOutDaysWithASummaryUntilItIsReplaced() throws {
        let ctx = try context()
        let store = try defaults()
        try addSummary(-3, in: ctx)
        let items: [DiaryClipboard.Item] = [DiaryClipboard.Item(skyr(-1))]
        let days: [Date] = [at(-3, 0), at(-2, 0)]
        let first = DiaryCopy.insert(items, onto: days, mode: .keep, start: .now, defaults: store, in: ctx)
        XCTAssertEqual(first.outcome, DiaryCopy.Outcome(logged: 1, planned: 0, skippedDays: 1))
        XCTAssertEqual(kcal(-3, in: ctx), [2_000], "nie zur Summe dazu")
        XCTAssertEqual(kcal(-2, in: ctx), [180])

        let second = DiaryCopy.insert(items, onto: [at(-3, 0)], mode: .keep, start: .now, resolution: .replaceSummary,
                                      defaults: store, in: ctx)
        XCTAssertEqual(second.outcome.logged, 1)
        XCTAssertEqual(second.change.removed.map(\.kcal), [2_000], "die Summe kommt mit Rückgängig zurück")
        XCTAssertEqual(kcal(-3, in: ctx), [180])
    }

    func testPastedEntriesKeepTheirMealSlot() throws {
        let ctx = try context()
        let store = try defaults()
        let dinner = skyr(-1, 16)
        dinner.slotID = "dinner"
        let items: [DiaryClipboard.Item] = [DiaryClipboard.Item(dinner)]
        let kept = DiaryCopy.insert(items, onto: [at(-2, 0), at(2, 0)], mode: .keep, start: .now, defaults: store, in: ctx)
        XCTAssertEqual(kept.meals.map(\.slotID), ["dinner"])
        XCTAssertEqual(kept.plans.map(\.slotID), ["dinner"], "auch vorgeplant")
        let moved = DiaryCopy.insert(items, onto: [at(-4, 0)], mode: .start, start: at(0, 8), defaults: store, in: ctx)
        XCTAssertEqual(moved.meals.map(\.slotID), [""], "neue Uhrzeit: der Platz folgt ihr")
    }

    // MARK: „Nochmal“, „Heute wieder“, „Gegessen“

    func testLogAsksOnASummaryDayAndBooksOnlyAfterTheAnswer() throws {
        let ctx = try context()
        try addSummary(-2, in: ctx)
        let before: Bool? = DayCompleteness.mark(for: at(-2, 0))
        defer { DayCompleteness.set(at(-2, 0), before) }
        BookingGuard.shared.reset()
        let ask = DayAsk()
        var booked = 0
        ask.log(skyr(-2), in: ctx) { _ in booked += 1 }
        XCTAssertEqual(ask.conflict?.kind, .daySummary)
        XCTAssertEqual(kcal(-2, in: ctx), [2_000])
        XCTAssertEqual(booked, 0)
        ask.answer(.replaceSummary)
        XCTAssertEqual(kcal(-2, in: ctx), [180])
        XCTAssertEqual(booked, 1)
        // Eine zweite Antwort bucht nicht noch einmal.
        ask.answer(.replaceSummary)
        XCTAssertEqual(kcal(-2, in: ctx), [180])
        MealUndo.shared.undo(in: ctx)
        XCTAssertEqual(kcal(-2, in: ctx), [2_000], "Rückgängig holt die Summe zurück")
    }

    func testLogBooksAtOnceOnAFreeDay() throws {
        let ctx = try context()
        BookingGuard.shared.reset()
        let ask = DayAsk()
        ask.log(skyr(-5), in: ctx)
        XCTAssertNil(ask.conflict)
        XCTAssertEqual(kcal(-5, in: ctx), [180])
    }

    func testPlannedMealIsNotAddedToASummary() throws {
        let ctx = try context()
        try addSummary(-1, in: ctx)
        let plan = PlannedMeal(values: MealValues(skyr(-1)), date: at(-1, 13))
        ctx.insert(plan)
        XCTAssertNil(DiaryPlanning.confirm(plan, day: at(-1, 0), in: ctx))
        XCTAssertEqual(kcal(-1, in: ctx), [2_000])
        XCTAssertNotNil(DiaryPlanning.eaten(plan, day: at(-1, 0), in: ctx), "die Ansicht kann danach fragen")
    }

    func testMovingWithinTheDayNeverAsks() throws {
        let ctx = try context()
        try addSummary(-2, in: ctx)
        let meal = skyr(-1)
        ctx.insert(meal)
        let ask = DayAsk()
        ask.move(meal, to: at(-1, 9), in: ctx)
        XCTAssertNil(ask.conflict)
        XCTAssertEqual(meal.date, at(-1, 9))
        ask.move(meal, to: at(-2, 9), in: ctx)
        XCTAssertEqual(ask.conflict?.kind, .daySummary)
        XCTAssertEqual(meal.date, at(-1, 9), "erst nach der Antwort")
    }

    // MARK: Uhr und Widget

    func testWatchEntryWaitsOnASummaryDay() throws {
        let ctx = try context()
        let store = try defaults()
        try addSummary(-1, in: ctx)
        WatchLink.shared.enqueue(WatchEntry(kind: .quickKcal, value: 300, date: at(-1, 18)), defaults: store)
        XCTAssertEqual(WatchLink.drain(into: ctx, defaults: store), 1)
        XCTAssertEqual(kcal(-1, in: ctx), [2_000], "zählt nicht doppelt")
        XCTAssertTrue(WatchLink.queue(store).isEmpty)
        let raw: String = store.string(forKey: HeldMeals.storageKey) ?? ""
        let waiting = HeldMeals.next(in: try ctx.fetch(FetchDescriptor<ReplacedMeal>()), raw: raw)
        XCTAssertEqual(waiting.map(\.kcal), [300], "aufgehoben und gefragt")

        XCTAssertFalse(HeldMeals.book(waiting, resolution: .none, in: ctx, defaults: store), "ohne Entscheidung nie zur Summe dazu")
        XCTAssertTrue(HeldMeals.book(waiting, resolution: .replaceSummary, in: ctx, defaults: store))
        XCTAssertEqual(kcal(-1, in: ctx), [300])
        XCTAssertNil(store.string(forKey: HeldMeals.storageKey))
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<ReplacedMeal>()), 0)

        MealUndo.shared.undo(in: ctx, defaults: store)
        XCTAssertEqual(kcal(-1, in: ctx), [2_000])
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<ReplacedMeal>()).map(\.kcal), [300], "wartet nach „Rückgängig“ wieder")
        XCTAssertNotNil(store.string(forKey: HeldMeals.storageKey))
    }

    func testWidgetRepeatOfAMealTheSummaryReplacedIsKept() throws {
        let ctx = try context()
        let group = try defaults()
        let store = try defaults()
        let lunch = skyr(-1)
        ctx.insert(lunch)
        try ctx.save()
        let ref: String = lunch.id.uuidString
        DaySummaryRules.save(DaySummaryEntry(day: at(-1, 0), kcal: 1_900), dayMeals: [lunch], context: ctx, defaults: store)
        WidgetActionStore.writeQueue([WidgetAction(kind: .repeatLast, refID: ref, date: at(-1, 20))], to: group)
        XCTAssertEqual(WidgetActionDrain.drain(into: ctx, group: group, defaults: store), 1)
        XCTAssertEqual(kcal(-1, in: ctx), [1_900])
        XCTAssertTrue(WidgetActionStore.queue(group).isEmpty)
        XCTAssertEqual(HeldMeals.ids(raw: store.string(forKey: HeldMeals.storageKey) ?? "").count, 1)
        // „Summe so lassen“: keine Frage mehr, der Eintrag bleibt bei der Summe und lässt sich zurückholen.
        let stored = try ctx.fetch(FetchDescriptor<ReplacedMeal>())
        HeldMeals.forget(stored.map { $0.id.uuidString }, defaults: store)
        XCTAssertNil(store.string(forKey: HeldMeals.storageKey))
        XCTAssertEqual(DaySummaryRules.replaced(on: at(-1, 0), in: stored).count, 2)
    }

    func testDeletingEverythingForgetsWaitingEntries() throws {
        let store = try defaults()
        HeldMeals.remember(["a", "b"], defaults: store)
        WatchLink.clear(store)
        XCTAssertNil(store.string(forKey: HeldMeals.storageKey))
    }

    // MARK: Wächter

    /// Keine Ansicht bucht an der Rückfrage vorbei.
    func testNoViewLogsWithoutTheQuestion() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        let names: [String] = try FileManager.default.contentsOfDirectory(atPath: views.path).filter { $0.hasSuffix(".swift") }
        XCTAssertGreaterThan(names.count, 50)
        for name in names {
            let text: String = try String(contentsOf: views.appendingPathComponent(name), encoding: .utf8)
            for call in [").logMeal(", ").repeatMeal(", "DiaryPlanning.confirm(", "DiaryCopy.paste("] {
                XCTAssertFalse(text.contains(call), "\(name) trägt mit \(call) ohne Rückfrage ein; `DayAsk` nehmen")
            }
        }
    }
}
