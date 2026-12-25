import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Robustheit: kleine Portionen per Tipp (Tagebuch und Plan rechnen gleich mit), Fehlerfälle ohne Doppeleintrag und
/// ohne Zählung, Wege ohne KI, und ein Tagebuch, das ein App-Update übersteht.
@MainActor
final class RobustnessTests: XCTestCase {
    private var defaults: UserDefaults!
    private var containers: [ModelContainer] = []
    private var folders: [URL] = []

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "RobustnessTests")
        defaults.removePersistentDomain(forName: "RobustnessTests")
        MealUndo.shared.pending = nil
        BookingGuard.shared.reset()
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: "RobustnessTests")
        MealUndo.shared.pending = nil
        BookingGuard.shared.reset()
        containers = []
        folders.forEach { try? FileManager.default.removeItem(at: $0) }
        folders = []
        super.tearDown()
    }

    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, PlannedMeal.self, ReplacedMeal.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        containers.append(made)
        return ModelContext(made)
    }

    private func plan() -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 27
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "both", "sex": "male", "birthYear": String(year), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]))
    }

    private var slots: [MealSlotDef] { MealSlots.standard }

    /// Foto-Schätzung einer kleinen Bowl (ca. 300 kcal) mit Spanne und zwei Posten.
    private func photoMeal(at date: Date) -> Meal {
        let rice = MealItem(name: "Reis", grams: 150, kcal: 200, protein: 4, carbs: 30, fat: 1)
        let chicken = MealItem(name: "Hähnchen", grams: 80, kcal: 100, protein: 16, carbs: 0, fat: 9)
        return Meal(date: date, name: "Bowl", kcal: 300, protein: 20, carbs: 30, fat: 10, confidence: "medium",
                    items: [rice, chicken], origin: .photo, kcalLow: 220, kcalHigh: 380, proteinLow: 15, proteinHigh: 25)
    }

    // MARK: 1. Kleine Portionen per Tipp

    func testSmallPortionRowOnlyForSmallFoodEstimates() {
        XCTAssertTrue(SmallPortionRow.isSmall(servedKcal: 280, isFood: true))
        XCTAssertTrue(SmallPortionRow.isSmall(servedKcal: 349, isFood: true))
        XCTAssertFalse(SmallPortionRow.isSmall(servedKcal: 350, isFood: true), "ab etwa 350 kcal die ruhige Zeile")
        XCTAssertFalse(SmallPortionRow.isSmall(servedKcal: 650, isFood: true))
        XCTAssertFalse(SmallPortionRow.isSmall(servedKcal: 0, isFood: true), "ohne Schätzung nichts hervorheben")
        XCTAssertFalse(SmallPortionRow.isSmall(servedKcal: 200, isFood: false))
        XCTAssertFalse(SmallPortionRow.isSmall(servedKcal: .nan, isFood: true))
        // „Kleiner Teller“ nicht doppelt, wenn die eine Rückfrage schon die Tellergröße ist.
        XCTAssertFalse(SmallPortionRow.offersSmallPlate(question: .plate))
        XCTAssertTrue(SmallPortionRow.offersSmallPlate(question: .portion))
        XCTAssertTrue(SmallPortionRow.offersSmallPlate(question: .fat))
        XCTAssertTrue(SmallPortionRow.offersSmallPlate(question: .none))
        // Ein Tipp setzt ¾ ×, der zweite nimmt es zurück; gleiche Stufe wie die Antwort „Klein“ auf die Tellerfrage.
        XCTAssertEqual(SmallPortionRow.smallPlatePortion, PlateSizeAnswer.small.scale)
        XCTAssertEqual(SmallPortionRow.toggledPortion(1), PlateSizeAnswer.small.scale)
        XCTAssertEqual(SmallPortionRow.toggledPortion(PlateSizeAnswer.small.scale), 1)
        XCTAssertEqual(SmallPortionRow.toggledPortion(1.5), PlateSizeAnswer.small.scale)
    }

    func testHalfFromResultCanBeUndoneInTheDiaryWithOneTap() {
        // Im Ergebnis „Etwa die Hälfte“: gebucht mit Anteil 0,5 und halben Werten.
        let meal = photoMeal(at: .now)
        meal.scaleAmount(by: EatenShare.half.factor)
        meal.servedShare = EatenShare.half.factor
        XCTAssertEqual(meal.kcal, 150, accuracy: 0.001)
        // Im Tagebuch „Alles“: wieder der ganze Teller, Spanne und Posten gehen mit.
        ServedShare.apply(1, to: meal)
        XCTAssertEqual(meal.kcal, 300, accuracy: 0.001)
        XCTAssertEqual(meal.kcalSpan.low, 220, accuracy: 0.001)
        XCTAssertEqual(meal.kcalSpan.high, 380, accuracy: 0.001)
        XCTAssertEqual(meal.items.first?.grams ?? 0, 150, accuracy: 0.001)
        XCTAssertEqual(meal.servedShare, 1)
        XCTAssertTrue(meal.isEstimate, "eine Schätzung bleibt eine Schätzung")
    }

    func testAmountChangeOnBookedPhotoMealKeepsDiaryTodayWeekAndPlanInStep() throws {
        let ctx = try context()
        let p = plan()
        let now = Date.now
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        let lunch = MealSlots.slot(id: "lunch", in: slots) ?? slots[0]

        // Planzeile für heute Mittag mit Werten; gegessen wird sie mit einem Foto.
        let plannedValues = MealValues(Meal(date: now, name: "Bowl", kcal: 300, protein: 20, origin: .own))
        let item = DiaryPlanning.makeItem(name: "Bowl", values: plannedValues, day: today, slot: lunch, weekly: false)
        ctx.insert(item)
        try ctx.save()

        // Feste Zahl am Morgen und die Foto-Schätzung als Erledigung der Planzeile.
        let skyr = Meal(date: now, name: "Skyr", kcal: 200, protein: 10, origin: .package)
        Booking.commit([skyr], day: today, slotID: "breakfast", date: now, context: ctx, slots: slots,
                       defaults: defaults, registerUndo: false)
        let booked = Booking.commit([photoMeal(at: now)], day: today, slotID: "lunch", date: now, planItemID: item.id,
                                    planDay: today, context: ctx, slots: slots, defaults: defaults, registerUndo: false)
        XCTAssertEqual(booked.count, 1)
        let entryID: UUID = booked[0].id
        let weekBefore = WeekBudget.week(of: now, plan: p)
        let before = try ctx.fetch(FetchDescriptor<Meal>()).on(today)
        XCTAssertEqual(before.totals.kcal, 500, accuracy: 0.001)

        // Ein Tipp im Tagebuch: „Hälfte“ vom servierten Teller.
        ServedShare.apply(0.5, to: booked[0])
        try ctx.save()

        let all = try ctx.fetch(FetchDescriptor<Meal>())
        let dayMeals = all.on(today)
        let entry = try XCTUnwrap(all.first { $0.id == entryID })
        // Eintrag: Werte, Spanne, Posten und Anteil zusammen.
        XCTAssertEqual(entry.kcal, 150, accuracy: 0.001)
        XCTAssertEqual(entry.protein, 10, accuracy: 0.001)
        XCTAssertEqual(entry.servedShare, 0.5)
        XCTAssertEqual(entry.kcalSpan.low, 110, accuracy: 0.001)
        XCTAssertEqual(entry.kcalSpan.high, 190, accuracy: 0.001)
        XCTAssertEqual(entry.items.reduce(0.0) { $0 + $1.grams }, 115, accuracy: 0.001)
        XCTAssertTrue(entry.isEstimate)

        // Platzsumme (Mittag) und Tagessumme.
        let lunchMeals = dayMeals.filter { MealSlots.resolvedID(slotID: $0.slotID, date: $0.date, in: slots) == "lunch" }
        XCTAssertEqual(lunchMeals.count, 1)
        XCTAssertEqual(lunchMeals.totals.kcal, 150, accuracy: 0.001)
        XCTAssertEqual(dayMeals.totals.kcal, 350, accuracy: 0.001)
        XCTAssertEqual(dayMeals.totals.protein, 20, accuracy: 0.001)
        let span = dayMeals.kcalSpan
        XCTAssertEqual(span.low, 310, accuracy: 0.001)
        XCTAssertEqual(span.high, 390, accuracy: 0.001)

        // „Heute“: Rest aus derselben Tagessumme.
        let targets = DayTargets.make(plan: p, on: now)
        XCTAssertGreaterThan(targets.kcal, 1200)
        let rest = RemainingValue.make(value: dayMeals.totals.kcal, target: targets.kcal, low: span.low, high: span.high, step: 100)
        XCTAssertEqual(rest, RemainingValue.make(value: 350, target: targets.kcal, low: 310, high: 390, step: 100))
        if case .open(let open) = rest {
            XCTAssertGreaterThan(open, 0)
        } else {
            XCTFail("Bei ca. 350 kcal ist das Tagesziel noch offen")
        }
        // Tagebuch-Fuß sagt dasselbe.
        let verdict = DayVerdict(meals: dayMeals, kcalTarget: targets.kcal)
        let missing: Double = max(ApproxDisplay.kcal(targets.kcal - 350), ApproxDisplay.kcalFineStep)
        XCTAssertEqual(verdict.text, T("one.diary.missing", missing.whole))

        // Woche: Balken von heute und Wochensumme gegessen; das Wochenbudget (Ziele) bleibt, der Rest folgt der Menge.
        let bars = WeekBars.make(meals: all, plan: p, selected: now, now: now)
        let todayBar = try XCTUnwrap(bars.days.first { cal.isDate($0.date, inSameDayAs: now) })
        XCTAssertEqual(todayBar.totals.kcal, 350, accuracy: 0.001)
        XCTAssertTrue(todayBar.hasEstimates)
        let weekEaten: Double = bars.days.reduce(0.0) { $0 + $1.totals.kcal }
        XCTAssertEqual(weekEaten, 350, accuracy: 0.001)
        let weekAfter = WeekBudget.week(of: now, plan: p)
        XCTAssertEqual(weekAfter.total, weekBefore.total, accuracy: 0.001, "Eine Mengenänderung verschiebt kein Wochenbudget")
        XCTAssertEqual(weekAfter.total - weekEaten, weekBefore.total - 350, accuracy: 0.001)

        // Plan: die Zeile bleibt erledigt (derselbe Eintrag), und das Einplanen rechnet mit der neuen Summe.
        let ids: Set<UUID> = Set(all.map(\.id))
        XCTAssertEqual(item.state(on: today, mealIDs: ids), .done)
        XCTAssertTrue(DiaryPlanning.occurrences(on: today, items: [item], mealIDs: ids).isEmpty)
        let preview = PlanPreview.text(hasValues: true, planned: (low: 400, high: 400), target: targets.kcal,
                                       counted: dayMeals.totals.kcal, otherPlanned: 0, showsNumbers: true)
        XCTAssertEqual(preview, T("book4.preview.restOne", (targets.kcal - 350 - 400).whole))

        // Zurück auf „Alles“: alles wieder wie vorher, die Planzeile bleibt erledigt.
        ServedShare.apply(1, to: entry)
        try ctx.save()
        let again = try ctx.fetch(FetchDescriptor<Meal>()).on(today)
        XCTAssertEqual(again.totals.kcal, 500, accuracy: 0.001)
        XCTAssertEqual(item.state(on: today, mealIDs: Set(again.map(\.id))), .done)
    }

    // MARK: 2a. Netz weg oder Zeitüberschreitung

    func testFailedEstimateThenRetryCountsOnceAndBooksOnce() throws {
        let suite = "RobustnessQuota"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        store.removePersistentDomain(forName: suite)
        defer { store.removePersistentDomain(forName: suite) }
        let quota = EstimateQuota(defaults: store)
        let start = Date(timeIntervalSince1970: 1_800_000_000)

        var draft = ScanDraft()
        // Erster Versuch: Zeitüberschreitung. Kein Ergebnis, nichts gezählt, nichts gebucht.
        draft.analysisStarted(at: start)
        XCTAssertEqual(quota.usedToday(now: start), 0)
        // „Erneut versuchen“ klappt: genau eine Zählung, derselbe Entwurf.
        let key = draft.bookingKey
        draft.analysisStarted(at: start.addingTimeInterval(20))
        XCTAssertEqual(draft.bookingKey, key, "Wiederholung bleibt derselbe Entwurf")
        quota.record(now: start.addingTimeInterval(21))
        draft.resultShown()
        XCTAssertEqual(quota.usedToday(now: start.addingTimeInterval(30)), 1)

        // Eintragen: Doppeltipp und zweites Eintragen desselben Ergebnisses buchen nichts.
        let ctx = try context()
        for _ in 0..<2 {
            if BookingGuard.shared.claimDraft(key) {
                Booking.commit([photoMeal(at: .now)], day: .now, slotID: "lunch", date: .now, context: ctx,
                               slots: slots, defaults: defaults, registerUndo: false)
            }
        }
        XCTAssertEqual(try ctx.fetchCount(FetchDescriptor<Meal>()), 1)
        draft.mealSaved()
        XCTAssertNil(draft.closedRescue(), "Nach dem Speichern kein Rettungsweg, also kein zweiter Eintrag")
    }

    func testManualAfterFailureBooksUnderTheSameDraftOnce() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        var draft = ScanDraft()
        draft.analysisStarted(at: start)
        let key = draft.bookingKey
        // „Von Hand eintragen“ auf dem Fehler-Bildschirm: Uhrzeit des Versuchs und derselbe Schlüssel.
        let rescue = draft.closedRescue()
        XCTAssertEqual(rescue?.date, start)
        XCTAssertEqual(rescue?.key, key)
        XCTAssertTrue(BookingGuard.shared.claimDraft(rescue?.key ?? ""))
        // Käme das Ergebnis doch noch, bucht es nicht ein zweites Mal.
        XCTAssertFalse(BookingGuard.shared.claimDraft(key))
        XCTAssertTrue(BookingGuard.shared.isBooked(key))
        // Der Entwurf ist danach leer; ein neuer Versuch ist ein neuer Entwurf.
        XCTAssertNil(draft.closedRescue())
        XCTAssertNotEqual(draft.bookingKey, key)
    }

    // MARK: 2b. Tagesgrenze und kein Zugang

    func testWaysWithoutAIOpenTheRightTab() {
        XCTAssertEqual(NoEstimateWay.allCases, [.manual, .barcode, .search])
        XCTAssertEqual(NoEstimateWay.manual.tab, .quick)
        XCTAssertEqual(NoEstimateWay.barcode.tab, .scan)
        XCTAssertEqual(NoEstimateWay.search.tab, .search)
        XCTAssertEqual(NoEstimateWay.manual.start, .manual)
        XCTAssertEqual(NoEstimateWay.barcode.start, .barcode)
        XCTAssertEqual(NoEstimateWay.search.start, .search)
        XCTAssertEqual(NoEstimateWay.manual.title, T("pay5.manual"))
        for way in NoEstimateWay.allCases {
            XCTAssertFalse(way.title.isEmpty)
            XCTAssertNotEqual(way.title, "rob.way.\(way.rawValue)", "Text fehlt")
        }
        // Beide Sperren führen zu denselben Wegen; Premium sperrt nie das Eintragen von Hand.
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: false, usedToday: 0), .premiumNeeded)
        XCTAssertEqual(PremiumGate.estimateStart(hasAccess: true, usedToday: PremiumGate.dailyCap), .dailyCapReached)
    }

    // MARK: 2c. Tagebuch übersteht ein App-Update

    func testDiaryStoreReopensWithEveryModelType() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("gainplate-store-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        folders.append(folder)
        let url = folder.appendingPathComponent("default.store")
        let schema = Schema(GainPlateStore.modelTypes)
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        var mealID = UUID()

        do {
            let first = try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, url: url)])
            let ctx = ModelContext(first)
            // Jede Art nur mit den nötigen Angaben: alle übrigen Felder brauchen Grundwerte.
            let meal = Meal(date: day, name: "Haferbrei", kcal: 420, protein: 18)
            mealID = meal.id
            ctx.insert(meal)
            ctx.insert(WeightEntry(date: day, kg: 68.5))
            ctx.insert(BodyMeasure(date: day))
            ctx.insert(ProgressPhoto(date: day, fileName: "a.jpg"))
            ctx.insert(OwnDish(name: "Bowl", portions: 2,
                               items: [MealItem(name: "Reis", grams: 100, kcal: 130, protein: 3, carbs: 28, fat: 0)]))
            ctx.insert(FavoriteMeal(from: meal))
            ctx.insert(BodyFatEntry(date: day, percent: 15))
            ctx.insert(CycleDay(day: day))
            ctx.insert(OwnFood(name: "Skyr", per100: Nutrients(kcal: 65, protein: 11, carbs: 4, fat: 0)))
            ctx.insert(PlannedMeal(values: MealValues(meal), date: day))
            ctx.insert(ReplacedMeal(meal: meal, summaryID: nil, at: day))
            ctx.insert(ProductCorrection(barcode: "4000000000000", per100: Nutrients(kcal: 100, protein: 5, carbs: 10, fat: 2)))
            ctx.insert(ExerciseEntry(date: day, kind: .walking, minutes: 30, intensity: .moderate, kcal: 120))
            try ctx.save()
        }

        // Neuer Start (wie nach einem Update): derselbe Speicher mit der Liste der App.
        let second = try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, url: url)])
        containers.append(second)
        let ctx = ModelContext(second)
        XCTAssertEqual(GainPlateStore.modelTypes.count, 13,
                       "Neue Art: hier einfügen und prüfen, dass alle Felder Grundwerte haben (sonst verliert ein Update Daten)")
        var stored = 0
        for type in GainPlateStore.modelTypes {
            stored += try count(type, in: ctx)
        }
        XCTAssertEqual(stored, GainPlateStore.modelTypes.count, "Jede Art ist nach dem Neustart wieder da")

        let meal = try XCTUnwrap(try ctx.fetch(FetchDescriptor<Meal>()).first)
        XCTAssertEqual(meal.id, mealID)
        XCTAssertEqual(meal.name, "Haferbrei")
        XCTAssertEqual(meal.kcal, 420, accuracy: 0.001)
        XCTAssertEqual(meal.date, day)
        // Spätere Felder mit Grundwert: so lesen sich ältere Einträge, und die App rechnet sie richtig.
        XCTAssertEqual(meal.servedShare, 0)
        XCTAssertEqual(ServedShare.nearest(meal.servedShare), 1, "unbekannter Anteil gilt als „Alles“")
        XCTAssertEqual(meal.slotID, "")
        XCTAssertFalse(MealSlots.resolvedID(slotID: meal.slotID, date: meal.date, in: slots).isEmpty)
        XCTAssertEqual(meal.amount, 0)
        XCTAssertEqual(meal.plateID, "")
        XCTAssertEqual(meal.proteinConfidence, "")
        XCTAssertNil(meal.microsData)
        let planned = try XCTUnwrap(try ctx.fetch(FetchDescriptor<PlannedMeal>()).first)
        XCTAssertNil(planned.occurrenceData)
        XCTAssertNil(planned.seriesEnd)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<WeightEntry>()).first?.kg ?? 0, 68.5, accuracy: 0.001)
    }

    private func count<M: PersistentModel>(_ type: M.Type, in context: ModelContext) throws -> Int {
        try context.fetchCount(FetchDescriptor<M>())
    }
}
