import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0076 (D246, Inventar Nr. 74): Die eine Rückgängig-Leiste (D199/D216) erscheint in Stufe 2 ab Werk,
/// auch beim Löschen. Geprüft mit `fallback: true`: der Stufe-2-Schalter ist NICHT gesetzt, der Ab-Werk-Wert gilt.
@MainActor
final class Z2Gp0076UndoBarDefaultTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    /// Neue Oberfläche an, Stufe-2-Schalter nicht gesetzt (Ab-Werk-Fall).
    private func defaultsWithoutStage2Choice() -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0076-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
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

    // MARK: Schalter mit Ab-Werk-Wert

    func testFallbackTrueMakesStage2OnWithoutStoredChoice() {
        let d = defaultsWithoutStage2Choice()
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: d, fallback: true))
        XCTAssertTrue(UndoBar.isActive(defaults: d, fallback: true))
        XCTAssertTrue(Z2EntryDetail.isOn(defaults: d, fallback: true))
    }

    func testFallbackFalseKeepsStage2OffWithoutStoredChoice() {
        let d = defaultsWithoutStage2Choice()
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: d, fallback: false))
        XCTAssertFalse(UndoBar.isActive(defaults: d, fallback: false))
        XCTAssertFalse(Z2EntryDetail.isOn(defaults: d, fallback: false))
    }

    func testStoredChoiceWinsOverFallback() {
        let d = defaultsWithoutStage2Choice()
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(UndoBar.isActive(defaults: d, fallback: true))
    }

    // MARK: Ändern ab Werk

    func testChangeShowsOneBarWithoutStoredChoice() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaultsWithoutStage2Choice()
        let bar = UndoBar()
        let before = MealSnapshot(meal)
        meal.kcal = 900
        Z2EntryDetail.valuesChanged(meal, before: before, defaults: d, bar: bar, now: t0, fallback: true)
        XCTAssertEqual(bar.pending?.kind, .changed)
        XCTAssertEqual(bar.pending?.text, T("ns.undo.valuesChanged"))

        bar.undo(in: ctx)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(meal.kcal, 600)
    }

    // MARK: Löschen ab Werk

    func testDeleteShowsOneBarWithoutStoredChoice() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaultsWithoutStage2Choice()
        let bar = UndoBar()
        let undo = MealUndo()
        Z2EntryDetail.delete(meal, in: ctx, defaults: d, bar: bar, undo: undo, fallback: true)
        XCTAssertEqual(try meals(ctx).count, 0)
        XCTAssertEqual(bar.pending?.kind, .deleted)
        XCTAssertEqual(bar.pending?.text, T("undo.deleted", "Hähnchen mit Reis"))

        bar.undo(in: ctx)
        let back = try meals(ctx)
        XCTAssertEqual(back.count, 1)
        XCTAssertEqual(back.first?.name, "Hähnchen mit Reis")
        XCTAssertNil(bar.pending)
        XCTAssertNil(undo.pending, "Stufe 2: nach Rückgängig ist auch die Altleiste zu")
    }

    func testDeleteWithFallbackFalseUsesOldBarOnly() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaultsWithoutStage2Choice()
        let bar = UndoBar()
        let undo = MealUndo()
        Z2EntryDetail.delete(meal, in: ctx, defaults: d, bar: bar, undo: undo, fallback: false)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(undo.pending?.kind, .deleted)
    }
}
