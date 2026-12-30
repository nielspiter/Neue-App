import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Welle 3: Kopieren und Einfügen, Vorplanen (zählt erst nach „Gegessen“), Tagesnotiz, „Heute wieder“,
/// Schnellaktionen und Hilfe (Abgleich Nr. 101–113, 185, 198, 199).
@MainActor
final class DiaryPlanningTests: XCTestCase {
    private var calendar: Calendar { Calendar.current }

    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, PlannedMeal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return ModelContext(made)
    }

    private func at(_ dayOffset: Int, _ hour: Int, _ minute: Int = 0, from now: Date = .now) -> Date {
        let day = calendar.date(byAdding: .day, value: dayOffset, to: calendar.startOfDay(for: now)) ?? now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    private func plan(ed: String) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "65", "target": "75", "edHistory": ed
        ]))
    }

    private func estimate(at date: Date) -> Meal {
        let meal = Meal(date: date, name: "Hähnchen mit Reis", kcal: 700, protein: 50, carbs: 80, fat: 20, confidence: "medium",
                        items: [MealItem(name: "Reis", grams: 200, kcal: 260, protein: 5, carbs: 56, fat: 1)],
                        origin: .photo, kcalLow: 560, kcalHigh: 900, proteinLow: 40, proteinHigh: 60)
        meal.micros = ["fiber": 4]
        return meal
    }

    // MARK: Werte und Menge

    func testValuesKeepOriginRangeAndMicros() {
        let original = estimate(at: at(-1, 13))
        let copy = MealValues(original).makeMeal(at: at(0, 9))
        XCTAssertEqual(copy.kcal, 700)
        XCTAssertEqual(copy.kcalLow, 560)
        XCTAssertEqual(copy.kcalHigh, 900)
        XCTAssertEqual(copy.origin, .photo)
        XCTAssertTrue(copy.isEstimate, "Eine kopierte Schätzung bleibt eine Schätzung")
        XCTAssertEqual(copy.micros["fiber"], 4)
        XCTAssertEqual(copy.items.count, 1)
        XCTAssertNotEqual(copy.id, original.id)
    }

    func testScaledValuesMoveEverything() {
        let values = MealValues(estimate(at: .now)).scaled(by: 1.5)
        XCTAssertEqual(values.kcal, 1050, accuracy: 0.01)
        XCTAssertEqual(values.kcalLow, 840, accuracy: 0.01)
        XCTAssertEqual(values.kcalHigh, 1350, accuracy: 0.01)
        XCTAssertEqual(values.proteinHigh, 90, accuracy: 0.01)
        XCTAssertEqual(NutrientStorage.decode(values.microsData)["fiber"] ?? 0, 6, accuracy: 0.01)
        let items = (try? JSONDecoder().decode([MealItem].self, from: values.itemsData ?? Data())) ?? []
        XCTAssertEqual(items.first?.grams ?? 0, 300, accuracy: 0.01)
        // Ungültige Faktoren ändern nichts.
        XCTAssertEqual(MealValues(estimate(at: .now)).scaled(by: 0).kcal, 700)
    }

    // MARK: Vorplanen

    func testPlanningStates() {
        let now = at(0, 12)
        XCTAssertTrue(DiaryPlanning.isFutureDay(at(1, 8, from: now), now: now))
        XCTAssertFalse(DiaryPlanning.isFutureDay(at(0, 23, from: now), now: now), "Später am selben Tag ist kein Vorplanen")
        XCTAssertEqual(DiaryPlanning.state(of: at(2, 8, from: now), now: now), .upcoming)
        XCTAssertEqual(DiaryPlanning.state(of: at(0, 18, from: now), now: now), .due)
        XCTAssertEqual(DiaryPlanning.state(of: at(-1, 18, from: now), now: now), .overdue)
        XCTAssertFalse(DiaryPlanning.canConfirm(at(1, 8, from: now), now: now))
        XCTAssertTrue(DiaryPlanning.canConfirm(at(0, 18, from: now), now: now))
        // Bestätigt um 12 Uhr für 18 Uhr geplant: nie in der Zukunft eingetragen.
        XCTAssertEqual(DiaryPlanning.confirmedDate(planned: at(0, 18, from: now), now: now), now)
        XCTAssertEqual(DiaryPlanning.confirmedDate(planned: at(0, 8, from: now), now: now), at(0, 8, from: now))
        XCTAssertEqual(DiaryPlanning.lastDay(now: now), calendar.date(byAdding: .day, value: DiaryPlanning.horizonDays, to: calendar.startOfDay(for: now)))
    }

    func testPlannedEntriesNeverCountUntilConfirmed() throws {
        let ctx = try context()
        let tomorrow = PlannedMeal(values: MealValues(estimate(at: .now)), date: at(1, 13))
        let today = PlannedMeal(values: MealValues(estimate(at: .now)), date: at(0, 0, 1))
        ctx.insert(tomorrow)
        ctx.insert(today)
        try ctx.save()
        // Kein einziger Eintrag in den Mahlzeiten: Summen, Verbrauch, Serien und Abgleich lesen nur `Meal`.
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0)
        // Morgen lässt sich nicht bestätigen.
        XCTAssertNil(DiaryPlanning.confirm(tomorrow, in: ctx))
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0)
        // Heute schon: dann wird es eine echte Mahlzeit. Die Planposition bleibt (V2) und ist für heute erledigt.
        let meal = DiaryPlanning.confirm(today, in: ctx)
        XCTAssertNotNil(meal)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 1)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 2)
        XCTAssertEqual(today.state(on: at(0, 12), mealIDs: Set([meal?.id].compactMap { $0 })), .done)
        // Ein zweites Mal geht nicht: kein zweiter Eintrag aus derselben Planposition.
        XCTAssertNil(DiaryPlanning.confirm(today, in: ctx))
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 1)
        XCTAssertLessThanOrEqual(meal?.date ?? .distantFuture, .now)
        XCTAssertTrue(meal?.isEstimate ?? false)
    }

    func testPlanFromLogSheetCreatesPlannedNotMeal() throws {
        let ctx = try context()
        let meal = Meal(date: at(3, 8), name: "Porridge", kcal: 500, protein: 20, origin: .own)
        DiaryPlanning.plan(meal, in: ctx)
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 0)
        let planned = try ctx.fetch(FetchDescriptor<PlannedMeal>())
        XCTAssertEqual(planned.count, 1)
        XCTAssertEqual(planned.first?.date, at(3, 8))
    }

    func testPlannedSumsHiddenInProtection() {
        XCTAssertTrue(Protection.showsPlannedSums(plan: plan(ed: "no")))
        XCTAssertFalse(Protection.showsPlannedSums(plan: plan(ed: "yes")))
    }

    // MARK: Kopieren und Einfügen

    func testTargetsKeepTimesOrStartAtChosenTime() {
        let sources = [at(-1, 8, 15), at(-1, 13, 0), at(-1, 19, 30)]
        let day = at(2, 0)
        let kept = DiaryCopy.targets(for: sources, onto: day, mode: .keep, start: .now, calendar: calendar)
        XCTAssertEqual(kept, [at(2, 8, 15), at(2, 13, 0), at(2, 19, 30)])
        let moved = DiaryCopy.targets(for: sources, onto: day, mode: .start, start: at(0, 10, 0), calendar: calendar)
        XCTAssertEqual(moved, [at(2, 10, 0), at(2, 14, 45), at(2, 21, 15)])
        // Nichts rutscht über Mitternacht: spätestens 23:59 am Zieltag.
        let late = DiaryCopy.targets(for: sources, onto: day, mode: .start, start: at(0, 20, 0), calendar: calendar)
        XCTAssertEqual(late.last, at(2, 23, 59))
        XCTAssertTrue(late.allSatisfy { calendar.isDate($0, inSameDayAs: day) })
    }

    func testCopyScopesSkipDaySummaries() {
        let summary = DaySummaryEntry(day: at(-1, 0), kcal: 2500).makeMeal()
        let breakfast = Meal(date: at(-1, 8, 10), name: "Brot", kcal: 300, protein: 10)
        let snack = Meal(date: at(-1, 8, 50), name: "Apfel", kcal: 80, protein: 0)
        let lunch = Meal(date: at(-1, 13), name: "Nudeln", kcal: 700, protein: 25)
        let all = [summary, lunch, snack, breakfast]
        XCTAssertEqual(DiaryCopy.day(at(-1, 0), in: all).map(\.name), ["Brot", "Apfel", "Nudeln"])
        XCTAssertEqual(DiaryCopy.hour(8, on: at(-1, 0), in: all).map(\.name), ["Brot", "Apfel"])
        XCTAssertTrue(DiaryCopy.copyable([summary]).isEmpty)
    }

    func testPasteLogsPastDaysAndPlansFutureDays() throws {
        let ctx = try context()
        let original = estimate(at: at(-1, 13))
        ctx.insert(original)
        try ctx.save()
        let clipboard = DiaryClipboard()
        clipboard.copy([original], label: "x")
        let outcome = DiaryCopy.paste(clipboard.items, onto: [at(-2, 0), at(1, 0), at(5, 0)], mode: .keep, start: .now, in: ctx)
        XCTAssertEqual(outcome, DiaryCopy.Outcome(logged: 1, planned: 2))
        let meals = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(meals.count, 2, "Original plus der vergangene Tag")
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<PlannedMeal>()), 2)
        // Das Original bleibt unverändert, heute zählt nichts dazu.
        XCTAssertEqual(original.date, at(-1, 13))
        XCTAssertEqual(original.kcal, 700)
        XCTAssertTrue(meals.on(.now).isEmpty)
    }

    func testClipboardClears() {
        let clipboard = DiaryClipboard()
        clipboard.copy([Meal(date: .now, name: "A", kcal: 100, protein: 1)], label: "A")
        XCTAssertFalse(clipboard.isEmpty)
        clipboard.clear()
        XCTAssertTrue(clipboard.isEmpty)
        XCTAssertEqual(clipboard.label, "")
    }

    // MARK: Heute wieder

    func testAgainTodayCopiesWithAmountAndLeavesOriginal() {
        let now = at(0, 12)
        let original = estimate(at: at(-3, 19))
        let copy = RepeatToday.make(from: original, factor: 0.5, at: at(0, 9, from: now), now: now)
        XCTAssertEqual(copy.kcal, 350, accuracy: 0.01)
        XCTAssertEqual(copy.kcalLow, 280, accuracy: 0.01)
        XCTAssertEqual(copy.date, at(0, 9, from: now))
        XCTAssertEqual(original.kcal, 700)
        XCTAssertEqual(original.date, at(-3, 19))
        // Gewählte Zeit in der Zukunft oder an einem anderen Tag: jetzt.
        XCTAssertEqual(RepeatToday.date(at(0, 20, from: now), now: now), now)
        XCTAssertEqual(RepeatToday.date(at(-1, 8, from: now), now: now), now)
    }

    // MARK: Tagesnotiz

    func testDayNotesSetReadTrimAndDelete() {
        var raw = ""
        raw = DayNotes.setting("  Geburtstag  ", for: at(0, 10), in: raw)
        XCTAssertEqual(DayNotes.note(for: at(0, 22), in: raw), "Geburtstag")
        XCTAssertNil(DayNotes.note(for: at(1, 10), in: raw))
        raw = DayNotes.setting(String(repeating: "x", count: 800), for: at(1, 0), in: raw)
        XCTAssertEqual(DayNotes.note(for: at(1, 0), in: raw)?.count, DayNotes.maxLength)
        raw = DayNotes.setting("   ", for: at(0, 0), in: raw)
        XCTAssertNil(DayNotes.note(for: at(0, 0), in: raw))
        XCTAssertNotNil(DayNotes.note(for: at(1, 0), in: raw))
        XCTAssertTrue(DayNotes.decode("kaputt").isEmpty)
    }

    // MARK: Leiste, Schnellaktionen, Hilfe

    func testWeekShiftMayGoIntoPlanningHorizon() {
        let now = at(0, 12)
        let latest = DiaryPlanning.lastDay(now: now)
        let next = DiaryWeek.shift(now, weeks: 1, now: now, latest: latest)
        XCTAssertEqual(next, calendar.date(byAdding: .day, value: 7, to: calendar.startOfDay(for: now)))
        let far = DiaryWeek.shift(now, weeks: 30, now: now, latest: latest)
        XCTAssertEqual(far, calendar.startOfDay(for: latest))
        // Ohne Grenze wie bisher: nie über heute.
        XCTAssertEqual(DiaryWeek.shift(now, weeks: 1, now: now), calendar.startOfDay(for: now))
    }

    func testQuickActionsRespectProtection() {
        XCTAssertEqual(QuickActions.kinds(plan: plan(ed: "no")), [.scan, .log, .weight])
        XCTAssertEqual(QuickActions.kinds(plan: plan(ed: "yes")), [.scan, .log])
        XCTAssertEqual(QuickActions.Kind.log.request, .quickAdd)
        XCTAssertEqual(QuickActions.Kind.weight.request, .weight)
    }

    func testHelpSearchIsCaseAndUmlautInsensitive() {
        let items: [(id: String, title: String, body: String)] = [
            ("a", "Warum eine Spanne?", "Fotos zeigen kein Öl."),
            ("b", "Wochen-Abgleich", "Die Spanne der Waage."),
            ("c", "Daten", "Ohne Konto.")
        ]
        XCTAssertEqual(HelpCenter.search("", in: items), ["a", "b", "c"])
        XCTAssertEqual(HelpCenter.search("spanne", in: items), ["a", "b"], "Treffer im Titel zuerst")
        XCTAssertEqual(HelpCenter.search("OL", in: items), ["a"])
        XCTAssertEqual(HelpCenter.search("konto daten", in: items), ["c"])
        XCTAssertTrue(HelpCenter.search("Pizza", in: items).isEmpty)
        // Alle Artikel haben Titel und Text in beiden Sprachen (sonst stünde der Schlüssel da).
        for article in HelpCenter.Article.allCases {
            XCTAssertFalse(article.title.hasPrefix("help3."), article.rawValue)
            XCTAssertFalse(article.body.hasPrefix("help3."), article.rawValue)
        }
    }

    func testMailButtonsNeedARealAddress() {
        XCTAssertNil(HelpCenter.mailURL(.wish, address: nil))
        XCTAssertNil(HelpCenter.mailURL(.bug, address: ""))
        let url = HelpCenter.mailURL(.bug, address: "hilfe@example.com", version: "1.2")
        XCTAssertEqual(url?.scheme, "mailto")
        XCTAssertTrue(url?.absoluteString.contains("hilfe@example.com") ?? false)
        XCTAssertTrue(url?.absoluteString.contains("subject=") ?? false)
    }

    func testResetTipsRemovesDismissals() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "gain.test.tips"))
        defaults.set(true, forKey: HelpTips.diaryTipKey)
        defaults.set(true, forKey: HealthOfferCard.dismissedKey)
        XCTAssertEqual(HelpTips.healthOfferKey, HealthOfferCard.dismissedKey)
        HelpTips.reset(defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: HelpTips.diaryTipKey))
        XCTAssertFalse(defaults.bool(forKey: HealthOfferCard.dismissedKey))
        defaults.removePersistentDomain(forName: "gain.test.tips")
    }

    // MARK: Tag „nichts gegessen“

    /// Kommt doch ein Eintrag auf den Tag (eingefügt oder geplant und gegessen), gilt „nichts gegessen“ nicht mehr.
    func testNewEntryEndsNothingEaten() throws {
        let day = at(-3, 0)
        let before = DayCompleteness.mark(for: day)
        defer { DayCompleteness.set(day, before) }

        let pasted = try context()
        DayStatusRules.apply(.nothingEaten, day: day, dayMeals: [], context: pasted)
        let clipboard = DiaryClipboard()
        clipboard.copy([estimate(at: at(-1, 13))], label: "x")
        DiaryCopy.paste(clipboard.items, onto: [day], mode: .keep, start: .now, in: pasted)
        let first = try pasted.fetch(FetchDescriptor<Meal>()).on(day)
        XCTAssertEqual(first.map(\.kcal), [700])
        XCTAssertEqual(DayStatusRules.status(dayMeals: first, mark: DayCompleteness.mark(for: day)), .partial)

        let eaten = try context()
        DayStatusRules.apply(.nothingEaten, day: day, dayMeals: [], context: eaten)
        let item = PlannedMeal(values: MealValues(estimate(at: at(-3, 13))), date: at(-3, 13))
        eaten.insert(item)
        XCTAssertNotNil(DiaryPlanning.confirm(item, day: day, in: eaten))
        let second = try eaten.fetch(FetchDescriptor<Meal>()).on(day)
        XCTAssertEqual(second.map(\.kcal), [700])
        XCTAssertEqual(DayStatusRules.status(dayMeals: second, mark: DayCompleteness.mark(for: day)), .partial)
    }
}
