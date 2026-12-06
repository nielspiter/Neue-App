import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0148 (D301): Rückgängig-Sammeltest der Stufe 2. Jeder Lösch- und Änderungsweg der neuen Seiten zeigt seine Aktion in
/// der einen Leiste (`UndoBar`) und stellt mit „Rückgängig“ den alten Stand vollständig her. Ein Test je Weg.
/// Stufe 2 nur über `SurfaceStyle.isStage2` (Schalter in eigenen Vorgaben, nie der rohe Schlüssel gelesen).
/// Nicht aufgenommen (offene PRs, noch nicht im Stand): GP-0125 Mahlzeiten auf Heute (PR 241), GP-0128 Speichern schlägt
/// fehl (PR 234), GP-0115 Ziel „Abnehmen“ (PR 222), GP-0132a Profil/Einstellungen (PR 229).
@MainActor
final class Z2Gp0148UndoCollectionTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func on() -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0148-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func count<T: PersistentModel>(_ type: T.Type, _ ctx: ModelContext) throws -> Int {
        try ctx.fetch(FetchDescriptor<T>()).count
    }

    private func richMeal(_ ctx: ModelContext, name: String = "Reis mit Hähnchen") throws -> Meal {
        let items = [MealItem(name: "Reis", grams: 150, kcal: 200, protein: 4, carbs: 44, fat: 1),
                     MealItem(name: "Hähnchen", grams: 100, kcal: 165, protein: 31, carbs: 0, fat: 4)]
        let meal = Meal(date: t0, name: name, kcal: 365, protein: 35, carbs: 44, fat: 5, confidence: "medium", items: items,
                        origin: .photo, kcalLow: 300, kcalHigh: 430, proteinLow: 30, proteinHigh: 40)
        meal.amount = 250
        meal.unit = "g"
        meal.servedShare = 1
        meal.microsData = Data([1, 2, 3])
        meal.proteinConfidence = "high"
        ctx.insert(meal)
        try ctx.save()
        return meal
    }

    /// Alle Werte, die ein Rückgängig wiederherstellen muss.
    private func assertSame(_ a: Meal, _ b: MealSnapshot, file: StaticString = #filePath, line: UInt = #line) {
        let s = MealSnapshot(a)
        XCTAssertEqual(s, b, file: file, line: line)
    }

    // MARK: Kopieren auf andere Tage (GP-0096)

    func testCopyOntoOtherDaysUndoRemovesAllCopiesAndKeepsOriginal() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let before = MealSnapshot(meal)
        let bar = UndoBar()
        let day = 86_400.0
        let outcome = Z2EntryCopy.copy(meal, onto: [t0.addingTimeInterval(-3 * day), t0.addingTimeInterval(3 * day)], in: ctx,
                                       defaults: on(), fallback: false, bar: bar, now: t0)
        XCTAssertEqual(outcome.logged, 1)
        XCTAssertEqual(outcome.planned, 1)
        XCTAssertEqual(try count(Meal.self, ctx), 2)
        XCTAssertEqual(try count(PlannedMeal.self, ctx), 1)
        XCTAssertEqual(bar.pending?.kind, .added)

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(try count(Meal.self, ctx), 1, "echte Kopie weg")
        XCTAssertEqual(try count(PlannedMeal.self, ctx), 0, "vorgeplante Kopie weg")
        assertSame(meal, before)
    }

    // MARK: Merken (GP-0105)

    func testSaveMealUndoRemovesFavorite() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let bar = UndoBar()
        let saved = Z2EntrySave.toggle(meal, favorites: [], in: ctx, defaults: on(), fallback: false, bar: bar, now: t0)
        XCTAssertTrue(saved)
        XCTAssertEqual(try count(FavoriteMeal.self, ctx), 1)
        XCTAssertEqual(bar.pending?.kind, .added)
        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(try count(FavoriteMeal.self, ctx), 0)
    }

    func testUnsaveMealUndoRestoresFavoriteWithAllValues() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let fav = FavoriteMeal(from: meal, created: t0)
        fav.sortOrder = 3
        fav.tolerable = true
        fav.photo = Data([9, 9])
        ctx.insert(fav)
        try ctx.save()
        let bar = UndoBar()
        let saved = Z2EntrySave.toggle(meal, favorites: [fav], in: ctx, defaults: on(), fallback: false, bar: bar, now: t0)
        XCTAssertFalse(saved)
        XCTAssertEqual(try count(FavoriteMeal.self, ctx), 0)
        XCTAssertEqual(bar.pending?.kind, .changed)

        bar.undo(in: ctx)
        let back = try ctx.fetch(FetchDescriptor<FavoriteMeal>())
        XCTAssertEqual(back.count, 1)
        let f = try XCTUnwrap(back.first)
        XCTAssertEqual(f.key, fav.key)
        XCTAssertEqual(f.name, "Reis mit Hähnchen")
        XCTAssertEqual(f.created, t0)
        XCTAssertEqual([f.kcal, f.protein, f.carbs, f.fat], [365, 35, 44, 5])
        XCTAssertEqual([f.kcalLow, f.kcalHigh, f.proteinLow, f.proteinHigh], [300, 430, 30, 40])
        XCTAssertEqual(f.confidence, "medium")
        XCTAssertEqual(f.source, Meal.Origin.photo.rawValue)
        XCTAssertEqual(f.confirmed, fav.confirmed)
        XCTAssertEqual(f.photo, Data([9, 9]))
        XCTAssertEqual(f.itemsData, meal.itemsData)
        XCTAssertEqual(f.microsData, Data([1, 2, 3]))
        XCTAssertEqual(f.sortOrder, 3)
        XCTAssertTrue(f.tolerable)
        XCTAssertEqual(f.proteinConfidence, "high")
    }

    // MARK: Gemerkt-Karten löschen (GP-0108)

    func testDeleteSavedMealCardUndoKeepsIt() throws {
        let ctx = try context()
        let fav = FavoriteMeal(from: try richMeal(ctx), created: t0)
        ctx.insert(fav)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([fav], text: T(Z2SavedCards.Kind.meal.removedKey), in: ctx, bar: bar, now: t0)
        XCTAssertEqual(bar.pending?.kind, .deleted)
        XCTAssertTrue(bar.hides(fav), "Karte verschwindet sofort")
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(fav))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)), "nach Rückgängig läuft nichts mehr ab")
        XCTAssertEqual(try count(FavoriteMeal.self, ctx), 1)
        XCTAssertEqual(fav.name, "Reis mit Hähnchen")
        XCTAssertEqual(fav.kcal, 365)
    }

    func testDeleteSavedFoodCardUndoKeepsIt() throws {
        let ctx = try context()
        let food = OwnFood(name: "Haferflocken", per100: Nutrients(kcal: 370, protein: 13, carbs: 59, fat: 7))
        ctx.insert(food)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([food], text: T(Z2SavedCards.Kind.food.removedKey), in: ctx, bar: bar, now: t0)
        XCTAssertTrue(bar.hides(food))
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(food))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)))
        XCTAssertEqual(try count(OwnFood.self, ctx), 1)
        XCTAssertEqual(food.kcal100, 370)
    }

    func testDeleteOwnDishUndoKeepsIt() throws {
        let ctx = try context()
        let items = [MealItem(name: "Nudeln", grams: 200, kcal: 300, protein: 10, carbs: 60, fat: 2)]
        let dish = OwnDish(name: "Nudelpfanne", portions: 2, items: items, created: t0)
        ctx.insert(dish)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([dish], text: T("ns.own.dishRemoved"), in: ctx, bar: bar, now: t0)
        XCTAssertTrue(bar.hides(dish))
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(dish))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)))
        XCTAssertEqual(try count(OwnDish.self, ctx), 1)
        XCTAssertEqual(dish.items, items)
        XCTAssertEqual(dish.portions, 2)
    }

    // MARK: Plus-Treffer buchen (GP-0124)

    func testPlusHitBookingUndoRemovesTheMeal() throws {
        let standard = UserDefaults.standard
        let oldSurface: Any? = standard.object(forKey: NewSurface.defaultsKey)
        let oldStage2: Any? = standard.object(forKey: SurfaceStyle.stage2DefaultsKey)
        standard.set(true, forKey: NewSurface.defaultsKey)
        standard.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        defer {
            UndoBar.shared.commitPending()
            standard.set(oldSurface, forKey: NewSurface.defaultsKey)
            standard.set(oldStage2, forKey: SurfaceStyle.stage2DefaultsKey)
        }
        UndoBar.shared.commitPending()
        let ctx = try context()
        let product = FoodProduct(id: "4006381333931", name: "Müsli", brand: "Hof", kcal100: 400, protein100: 9, carbs100: 60,
                                  fat100: 7, servingGrams: 50)
        let meal = Z2SearchHit.quickMeal(product, date: t0)
        let draft = BookingDraft()
        let booked = Booking.commit([meal], day: draft.day, slotID: draft.slotID, date: draft.date, context: ctx,
                                    defaults: on())
        XCTAssertEqual(booked.count, 1)
        XCTAssertEqual(try count(Meal.self, ctx), 1)
        XCTAssertEqual(UndoBar.shared.pending?.kind, .added, "die eine Leiste zeigt die Buchung")

        UndoBar.shared.undo(in: ctx)
        XCTAssertNil(UndoBar.shared.pending)
        XCTAssertNil(MealUndo.shared.pending)
        XCTAssertEqual(try count(Meal.self, ctx), 0)
    }

    // MARK: Menge ändern (GP-0131c)

    func testAmountChangeUndoRestoresEverythingAndMergesRepeatedChanges() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let first = MealSnapshot(meal)
        let bar = UndoBar()
        let d = on()
        let before1 = MealSnapshot(meal)
        meal.setAmount(grams: 400)
        UndoBar.mealAmountChanged(meal, before: before1, defaults: d, bar: bar, now: t0)
        let before2 = MealSnapshot(meal)
        meal.scaleAmount(by: 1.5)
        UndoBar.mealAmountChanged(meal, before: before2, defaults: d, bar: bar, now: t0.addingTimeInterval(2))
        XCTAssertNotEqual(meal.kcal, first.kcal)
        XCTAssertEqual(bar.pending?.kind, .changed)

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        assertSame(meal, first)
        XCTAssertEqual(try count(Meal.self, ctx), 1)
    }

    // MARK: Werte ändern im Detail

    func testValuesChangeUndoRestoresValuesAndStages() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let first = MealSnapshot(meal)
        let bar = UndoBar()
        let before = MealSnapshot(meal)
        meal.kcal = 900
        meal.protein = 60
        meal.confirmed = true
        meal.confidence = "high"
        meal.proteinConfidence = "low"
        Z2EntryDetail.valuesChanged(meal, before: before, defaults: on(), bar: bar, now: t0, fallback: false)
        XCTAssertEqual(bar.pending?.kind, .changed)
        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        assertSame(meal, first)
    }

    // MARK: Ursprungswert (D245)

    func testResetToOriginUndoBringsBackValuesAndOrigin() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let d = on()
        let before = MealSnapshot(meal)
        meal.kcal = 900
        meal.confirmed = true
        // Erste Änderung merkt den Ursprung; eigene Leiste, damit der zweite Weg nicht mit ihr zusammengelegt wird.
        Z2EntryDetail.valuesChanged(meal, before: before, defaults: d, bar: UndoBar(), now: t0, fallback: false)
        let afterChange = MealSnapshot(meal)
        let remembered = meal.originValuesData
        XCTAssertNotNil(remembered)
        XCTAssertTrue(Z2EntryDetail.canReset(meal))

        let bar = UndoBar()
        Z2EntryDetail.resetToOrigin(meal, defaults: d, bar: bar, now: t0.addingTimeInterval(30), fallback: false)
        XCTAssertEqual(meal.kcal, 365)
        XCTAssertNil(meal.originValuesData)
        XCTAssertEqual(bar.pending?.kind, .changed)

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        assertSame(meal, afterChange)
        XCTAssertEqual(meal.originValuesData, remembered, "Ursprungswerte bleiben gemerkt")
        XCTAssertTrue(Z2EntryDetail.canReset(meal))
    }

    // MARK: Eintrag im Detail löschen

    func testDetailDeleteUndoRestoresTheEntryCompletely() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let before = MealSnapshot(meal)
        let bar = UndoBar()
        let undo = MealUndo()
        Z2EntryDetail.delete(meal, in: ctx, defaults: on(), bar: bar, undo: undo, fallback: false)
        XCTAssertEqual(try count(Meal.self, ctx), 0)
        XCTAssertEqual(bar.pending?.kind, .deleted)

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertNil(undo.pending)
        let back = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(back.count, 1)
        assertSame(try XCTUnwrap(back.first), before)
    }

    // MARK: Gewicht (GP-0083 und Gewichtsverlauf)

    func testWeightNewUndoRemovesIt() throws {
        let ctx = try context()
        let bar = UndoBar()
        Z2WeightEntry.saveNew(date: t0, kg: 72.5, in: ctx, defaults: on(), fallback: false, bar: bar, now: t0)
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)
        XCTAssertEqual(bar.pending?.kind, .added)
        bar.undo(in: ctx)
        XCTAssertEqual(try count(WeightEntry.self, ctx), 0)
    }

    func testWeightChangeUndoRestoresValueAndDate() throws {
        let ctx = try context()
        let entry = WeightEntry(date: t0, kg: 72.5)
        ctx.insert(entry)
        try ctx.save()
        let bar = UndoBar()
        Z2WeightEntry.saveChange(entry, date: t0.addingTimeInterval(86_400), kg: 74.0, in: ctx, defaults: on(),
                                 fallback: false, bar: bar, now: t0)
        XCTAssertEqual(entry.kg, 74.0, accuracy: 0.0001)
        XCTAssertEqual(bar.pending?.kind, .changed)
        bar.undo(in: ctx)
        XCTAssertEqual(entry.kg, 72.5, accuracy: 0.0001)
        XCTAssertEqual(entry.date, t0)
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)
    }

    func testWeightDeleteUndoKeepsIt() throws {
        let ctx = try context()
        let entry = WeightEntry(date: t0, kg: 72.5)
        ctx.insert(entry)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([entry], text: T("ns.weight.removed"), in: ctx, bar: bar, now: t0)
        XCTAssertTrue(bar.hides(entry))
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(entry))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)))
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)
        XCTAssertEqual(entry.kg, 72.5, accuracy: 0.0001)
    }

    // MARK: Ziele speichern (GP-0088)

    func testGoalSaveUndoRestoresAllGoalNumbers() throws {
        let ctx = try context()
        let year = Calendar.current.component(.year, from: .now) - 25
        let old = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
        var stored: GainPlan = old
        let bar = UndoBar()
        var draft = NutritionGoalEdit.values(old)
        draft = Z2GoalCards.edit(.kcal, old.kcalTarget + 200, in: draft)
        draft = Z2GoalCards.edit(.protein, NutritionGoalEdit.values(old).protein + 20, in: draft)
        Z2GoalCards.save(draft, old: old, apply: { stored = $0 }, defaults: on(), bar: bar, now: t0, fallback: false)
        XCTAssertNotEqual(NutritionGoalEdit.values(stored), NutritionGoalEdit.values(old))
        XCTAssertEqual(bar.pending?.kind, .changed)
        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(NutritionGoalEdit.values(stored), NutritionGoalEdit.values(old))
        XCTAssertEqual(stored.kcalTarget, old.kcalTarget)
    }

    // MARK: Heute: Mahlzeit und Bewegung löschen

    func testTodayMealDeleteUndoKeepsIt() throws {
        let ctx = try context()
        let meal = try richMeal(ctx)
        let before = MealSnapshot(meal)
        let bar = UndoBar()
        UndoBar.deleteLater([meal], text: T("ns.today.mealRemoved"), in: ctx, bar: bar, now: t0)
        XCTAssertTrue(bar.hides(meal))
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(meal))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)))
        XCTAssertEqual(try count(Meal.self, ctx), 1)
        assertSame(meal, before)
    }

    func testTodayExerciseDeleteUndoKeepsIt() throws {
        let ctx = try context()
        let entry = ExerciseEntry(date: t0, kind: .other, minutes: 45, intensity: .moderate, kcal: 300)
        ctx.insert(entry)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([entry], text: T("ns.today.exerciseRemoved"), in: ctx, bar: bar, now: t0)
        XCTAssertTrue(bar.hides(entry))
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(entry))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)))
        XCTAssertEqual(try count(ExerciseEntry.self, ctx), 1)
        XCTAssertEqual(entry.minutes, 45)
        XCTAssertEqual(entry.kcal, 300)
    }
}
