import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// D199 (Stufe 2, D155 Nr. 1): eine Rückgängig-Leiste für Löschen und Ändern, 8 Sekunden, nur mit `surfaceStage2`.
@MainActor
final class Z2UndoBarTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(newSurface: Bool, stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2undo-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func count<T: PersistentModel>(_ type: T.Type, _ ctx: ModelContext) throws -> Int {
        try ctx.fetch(FetchDescriptor<T>()).count
    }

    // MARK: Schalter

    func testActiveOnlyWithNewSurfaceAndStage2() {
        XCTAssertTrue(UndoBar.isActive(defaults: defaults(newSurface: true, stage2: true)))
        XCTAssertFalse(UndoBar.isActive(defaults: defaults(newSurface: true, stage2: false)))
        XCTAssertFalse(UndoBar.isActive(defaults: defaults(newSurface: false, stage2: true)))
    }

    func testEightSeconds() {
        XCTAssertEqual(UndoBar.seconds, 8)
        XCTAssertEqual(UndoBar.seconds, MealUndo.seconds)
    }

    // MARK: Löschen

    func testDeleteHidesEntryAndUndoBringsItBack() throws {
        let ctx = try context()
        let entry = WeightEntry(date: t0, kg: 70)
        ctx.insert(entry)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([entry], text: "Wiegung gelöscht", in: ctx, bar: bar, now: t0)
        XCTAssertEqual(bar.pending?.kind, .deleted)
        XCTAssertEqual(bar.pending?.text, "Wiegung gelöscht")
        XCTAssertTrue(bar.hides(entry))
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1, "erst nach der Frist wirklich gelöscht")

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertFalse(bar.hides(entry))
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)
        // Nach Rückgängig löscht auch eine spätere Frist nichts mehr.
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)))
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)
    }

    func testDeleteIsCarriedOutAfterEightSeconds() throws {
        let ctx = try context()
        let entry = WeightEntry(date: t0, kg: 70)
        ctx.insert(entry)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([entry], text: "x", in: ctx, bar: bar, now: t0)
        XCTAssertEqual(bar.remaining(now: t0.addingTimeInterval(3)), 5, accuracy: 0.001)

        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(7.9)))
        XCTAssertNotNil(bar.pending)
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)

        XCTAssertTrue(bar.expire(now: t0.addingTimeInterval(8)))
        XCTAssertNil(bar.pending)
        XCTAssertEqual(bar.remaining(now: t0.addingTimeInterval(8)), 0)
        XCTAssertEqual(try count(WeightEntry.self, ctx), 0)
    }

    func testNextActionCarriesOutTheOpenDelete() throws {
        let ctx = try context()
        let first = WeightEntry(date: t0, kg: 70)
        let second = WeightEntry(date: t0.addingTimeInterval(86_400), kg: 71)
        ctx.insert(first)
        ctx.insert(second)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([first], text: "a", in: ctx, bar: bar, now: t0)
        UndoBar.deleteLater([second], text: "b", in: ctx, bar: bar, now: t0.addingTimeInterval(2))
        // Eine Leiste: die erste Löschung ist ausgeführt, nur die zweite ist noch zurückholbar.
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)
        XCTAssertFalse(bar.hides(first))
        XCTAssertTrue(bar.hides(second))
        XCTAssertEqual(bar.pending?.deadline, t0.addingTimeInterval(10))
        bar.undo(in: ctx)
        XCTAssertEqual(try count(WeightEntry.self, ctx), 1)
    }

    func testCloseCarriesOutDelete() throws {
        let ctx = try context()
        let entry = WeightEntry(date: t0, kg: 70)
        ctx.insert(entry)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([entry], text: "x", in: ctx, bar: bar, now: t0)
        bar.commitPending()
        XCTAssertNil(bar.pending)
        XCTAssertEqual(try count(WeightEntry.self, ctx), 0)
    }

    /// Löschen über `MealUndo` (Mahlzeit-Ansicht) erscheint bei Stufe 2 in derselben Leiste; Rückgängig legt den Eintrag
    /// wieder an.
    func testMealUndoDeleteUsesTheOneBarInStage2() throws {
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
        let ctx = try context()
        let meal = Meal(name: "Skyr", kcal: 200, protein: 20, carbs: 10, fat: 5)
        ctx.insert(meal)
        try ctx.save()
        let undo = MealUndo()
        undo.delete(meal, in: ctx)
        XCTAssertEqual(try count(Meal.self, ctx), 0)
        XCTAssertEqual(UndoBar.shared.pending?.kind, .deleted)
        XCTAssertEqual(UndoBar.shared.pending?.text, undo.pending?.text)

        UndoBar.shared.undo(in: ctx)
        XCTAssertNil(UndoBar.shared.pending)
        XCTAssertNil(undo.pending)
        let back: [Meal] = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(back.count, 1)
        XCTAssertEqual(back.first?.name, "Skyr")
        XCTAssertEqual(back.first?.kcal, 200)
    }

    func testMealUndoStage1KeepsOldBarOnly() throws {
        let standard = UserDefaults.standard
        let oldStage2: Any? = standard.object(forKey: SurfaceStyle.stage2DefaultsKey)
        standard.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        defer { standard.set(oldStage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        UndoBar.shared.commitPending()
        let ctx = try context()
        let meal = Meal(name: "Skyr", kcal: 200, protein: 20, carbs: 10, fat: 5)
        ctx.insert(meal)
        try ctx.save()
        let undo = MealUndo()
        undo.delete(meal, in: ctx)
        XCTAssertNotNil(undo.pending)
        XCTAssertNil(UndoBar.shared.pending)
    }

    // MARK: Ändern

    private func amountMeal(_ ctx: ModelContext) throws -> Meal {
        let meal = Meal(name: "Reis (100 g)", kcal: 130, protein: 3, carbs: 28, fat: 0.3)
        meal.amount = 100
        meal.unit = "g"
        meal.servedShare = 1
        ctx.insert(meal)
        try ctx.save()
        return meal
    }

    func testEditUndoRestoresPreviousValue() throws {
        let ctx = try context()
        let meal = try amountMeal(ctx)
        let bar = UndoBar()
        let before = MealSnapshot(meal)
        meal.scaleAmount(by: 2)
        UndoBar.mealAmountChanged(meal, before: before, defaults: defaults(newSurface: true, stage2: true), bar: bar, now: t0)
        XCTAssertEqual(meal.kcal, 260, accuracy: 0.001)
        XCTAssertEqual(bar.pending?.kind, .changed)
        XCTAssertEqual(bar.pending?.text, T("ns.undo.amountChanged"))

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(meal.kcal, 130, accuracy: 0.001)
        XCTAssertEqual(meal.protein, 3, accuracy: 0.001)
        XCTAssertEqual(meal.amount, 100, accuracy: 0.001)
        XCTAssertEqual(meal.name, "Reis (100 g)")
        XCTAssertEqual(try count(Meal.self, ctx), 1)
    }

    func testRepeatedEditsUndoToFirstValue() throws {
        let ctx = try context()
        let meal = try amountMeal(ctx)
        let bar = UndoBar()
        let on = defaults(newSurface: true, stage2: true)
        let first = MealSnapshot(meal)
        meal.scaleAmount(by: 2)
        UndoBar.mealAmountChanged(meal, before: first, defaults: on, bar: bar, now: t0)
        let second = MealSnapshot(meal)
        ServedShare.apply(0.75, to: meal)
        UndoBar.mealAmountChanged(meal, before: second, defaults: on, bar: bar, now: t0.addingTimeInterval(5))
        // Frist zählt ab der letzten Änderung.
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(9)))
        bar.undo(in: ctx)
        XCTAssertEqual(meal.kcal, 130, accuracy: 0.001)
        XCTAssertEqual(meal.amount, 100, accuracy: 0.001)
        XCTAssertEqual(meal.servedShare, 1, accuracy: 0.001)
    }

    func testEditExpiresAndKeepsNewValue() throws {
        let ctx = try context()
        let meal = try amountMeal(ctx)
        let bar = UndoBar()
        let before = MealSnapshot(meal)
        meal.scaleAmount(by: 0.5)
        UndoBar.mealAmountChanged(meal, before: before, defaults: defaults(newSurface: true, stage2: true), bar: bar, now: t0)
        XCTAssertTrue(bar.expire(now: t0.addingTimeInterval(8)))
        bar.undo(in: ctx)
        XCTAssertEqual(meal.kcal, 65, accuracy: 0.001)
    }

    func testEditOffersNothingInStage1() throws {
        let ctx = try context()
        let meal = try amountMeal(ctx)
        let bar = UndoBar()
        let before = MealSnapshot(meal)
        meal.scaleAmount(by: 2)
        UndoBar.mealAmountChanged(meal, before: before, defaults: defaults(newSurface: true, stage2: false), bar: bar, now: t0)
        XCTAssertNil(bar.pending)
    }

    // MARK: Orte und Hilfe

    func testShownOnlyAtTopHost() {
        let bar = UndoBar()
        let root = UUID()
        let sheet = UUID()
        bar.addHost(root)
        XCTAssertTrue(bar.isTopHost(root))
        bar.addHost(sheet)
        XCTAssertTrue(bar.isTopHost(sheet))
        XCTAssertFalse(bar.isTopHost(root))
        bar.removeHost(sheet)
        XCTAssertTrue(bar.isTopHost(root))
    }

    func testHelpTextNamesEightSecondsInStage2() {
        XCTAssertEqual(UndoBar.helpExtraKey(active: false), "ns.help.ownFoods.extra")
        XCTAssertEqual(UndoBar.helpExtraKey(active: true), "ns.help.undoBar.extra")
        let stage2: String = T(UndoBar.helpExtraKey(active: true))
        XCTAssertNotEqual(stage2, "ns.help.undoBar.extra")
        XCTAssertTrue(stage2.contains("8"))
        XCTAssertFalse(stage2.contains("5 "))
    }
}
