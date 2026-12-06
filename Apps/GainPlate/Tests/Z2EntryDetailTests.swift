import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0046 (D216): Eintrag-Detail in Stufe 2. Ändern und Löschen nutzen die EINE Rückgängig-Leiste (`UndoBar`).
@MainActor
final class Z2EntryDetailTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(newSurface: Bool, stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2detail-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func makeMeal(_ ctx: ModelContext) throws -> Meal {
        let meal = Meal(date: t0, name: "Hähnchen mit Reis", kcal: 600, protein: 40, carbs: 70, fat: 15)
        ctx.insert(meal)
        try ctx.save()
        return meal
    }

    private func meals(_ ctx: ModelContext) throws -> [Meal] {
        try ctx.fetch(FetchDescriptor<Meal>())
    }

    func testOnlyWithNewSurfaceAndStage2() {
        XCTAssertTrue(Z2EntryDetail.isOn(defaults: defaults(newSurface: true, stage2: true)))
        XCTAssertFalse(Z2EntryDetail.isOn(defaults: defaults(newSurface: true, stage2: false)))
        XCTAssertFalse(Z2EntryDetail.isOn(defaults: defaults(newSurface: false, stage2: true)))
    }

    // MARK: Ändern

    func testChangeShowsBarAndUndoRestoresValues() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaults(newSurface: true, stage2: true)
        let bar = UndoBar()
        let before = MealSnapshot(meal)
        meal.kcal = 900
        meal.protein = 55
        meal.confirmed = true
        Z2EntryDetail.valuesChanged(meal, before: before, defaults: d, bar: bar, now: t0)
        XCTAssertEqual(bar.pending?.kind, .changed)
        XCTAssertEqual(bar.pending?.text, T("ns.undo.valuesChanged"))

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(meal.kcal, 600)
        XCTAssertEqual(meal.protein, 40)
        XCTAssertFalse(meal.confirmed)
        XCTAssertEqual(meal.name, "Hähnchen mit Reis")
    }

    func testSeveralChangesUndoToStateBeforeFirst() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaults(newSurface: true, stage2: true)
        let bar = UndoBar()
        let first = MealSnapshot(meal)
        meal.kcal = 700
        Z2EntryDetail.valuesChanged(meal, before: first, defaults: d, bar: bar, now: t0)
        let second = MealSnapshot(meal)
        meal.carbs = 10
        Z2EntryDetail.valuesChanged(meal, before: second, defaults: d, bar: bar, now: t0.addingTimeInterval(2))
        bar.undo(in: ctx)
        XCTAssertEqual(meal.kcal, 600)
        XCTAssertEqual(meal.carbs, 70)
    }

    func testNoBarInStage1OrOldSurface() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        for d in [defaults(newSurface: true, stage2: false), defaults(newSurface: false, stage2: true)] {
            let bar = UndoBar()
            Z2EntryDetail.valuesChanged(meal, before: MealSnapshot(meal), defaults: d, bar: bar, now: t0)
            XCTAssertNil(bar.pending)
        }
    }

    // MARK: Löschen

    func testDeleteShowsSameBarAndUndoBringsEntryBack() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaults(newSurface: true, stage2: true)
        let bar = UndoBar()
        let undo = MealUndo()
        Z2EntryDetail.delete(meal, in: ctx, defaults: d, bar: bar, undo: undo)
        XCTAssertEqual(try meals(ctx).count, 0)
        XCTAssertEqual(bar.pending?.kind, .deleted)
        XCTAssertEqual(bar.pending?.text, T("undo.deleted", "Hähnchen mit Reis"))

        bar.undo(in: ctx)
        let back = try meals(ctx)
        XCTAssertEqual(back.count, 1)
        XCTAssertEqual(back.first?.name, "Hähnchen mit Reis")
        XCTAssertEqual(back.first?.kcal, 600)
        XCTAssertNil(bar.pending)
        XCTAssertNil(undo.pending)
    }

    func testDeleteStaysAfterBarExpires() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let bar = UndoBar()
        let undo = MealUndo()
        Z2EntryDetail.delete(meal, in: ctx, defaults: defaults(newSurface: true, stage2: true), bar: bar, undo: undo)
        let deadline = bar.pending?.deadline ?? t0
        XCTAssertTrue(bar.expire(now: deadline))
        XCTAssertEqual(try meals(ctx).count, 0)
        XCTAssertNil(undo.pending)
    }

    func testDeleteInStage1UsesOldBarOnly() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let bar = UndoBar()
        let undo = MealUndo()
        Z2EntryDetail.delete(meal, in: ctx, defaults: defaults(newSurface: true, stage2: false), bar: bar, undo: undo)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(undo.pending?.kind, .deleted)
    }
}
