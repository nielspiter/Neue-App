import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0075 (D245, D55): Mahlzeit-Detail, „Auf Ursprungswerte zurücksetzen“ (nur Stufe 2).
@MainActor
final class Z2Gp0075ResetOriginTests: XCTestCase {
    private var containers: [ModelContainer] = []
    private let t0 = Date(timeIntervalSince1970: 1_800_000_000)

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(newSurface: Bool = true, stage2: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "gp0075-" + UUID().uuidString)!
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

    /// Ändert wie das Detail: Stand davor, ändern, melden.
    private func change(_ meal: Meal, kcal: Double, d: UserDefaults, bar: UndoBar, at: Date) {
        let before = MealSnapshot(meal)
        meal.kcal = kcal
        meal.confirmed = true
        Z2EntryDetail.valuesChanged(meal, before: before, defaults: d, bar: bar, now: at, fallback: true)
    }

    func testUnchangedEntryShowsNoReset() throws {
        let meal = try makeMeal(try context())
        XCTAssertNil(meal.originValuesData)
        XCTAssertFalse(Z2EntryDetail.canReset(meal))
    }

    func testChangeThenResetRestoresValues() throws {
        let meal = try makeMeal(try context())
        let d = defaults()
        let bar = UndoBar()
        change(meal, kcal: 900, d: d, bar: bar, at: t0)
        XCTAssertTrue(Z2EntryDetail.canReset(meal))
        Z2EntryDetail.resetToOrigin(meal, defaults: d, bar: bar, now: t0.addingTimeInterval(20), fallback: true)
        XCTAssertEqual(meal.kcal, 600)
        XCTAssertEqual(meal.protein, 40)
        XCTAssertFalse(meal.confirmed)
        XCTAssertFalse(Z2EntryDetail.canReset(meal))
        XCTAssertEqual(bar.pending?.text, T("ns.undo.valuesReset"))
    }

    func testChangingTwiceResetsToFirstState() throws {
        let meal = try makeMeal(try context())
        let d = defaults()
        let bar = UndoBar()
        change(meal, kcal: 700, d: d, bar: bar, at: t0)
        change(meal, kcal: 800, d: d, bar: bar, at: t0.addingTimeInterval(20))
        Z2EntryDetail.resetToOrigin(meal, defaults: d, bar: bar, now: t0.addingTimeInterval(40), fallback: true)
        XCTAssertEqual(meal.kcal, 600)
    }

    func testUndoOfResetBringsChangedValuesBack() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaults()
        let bar = UndoBar()
        change(meal, kcal: 900, d: d, bar: bar, at: t0)
        // Die Leiste der Änderung ist längst zu: das Zurücksetzen bekommt seine eigene.
        let resetBar = UndoBar()
        Z2EntryDetail.resetToOrigin(meal, defaults: d, bar: resetBar, now: t0.addingTimeInterval(20), fallback: true)
        XCTAssertEqual(meal.kcal, 600)
        resetBar.undo(in: ctx)
        XCTAssertEqual(meal.kcal, 900)
        XCTAssertTrue(meal.confirmed)
        XCTAssertTrue(Z2EntryDetail.canReset(meal))
    }

    func testResetRightAfterChangeUndoesBothToStateBeforeChange() throws {
        let ctx = try context()
        let meal = try makeMeal(ctx)
        let d = defaults()
        let bar = UndoBar()
        change(meal, kcal: 900, d: d, bar: bar, at: t0)
        Z2EntryDetail.resetToOrigin(meal, defaults: d, bar: bar, now: t0.addingTimeInterval(2), fallback: true)
        bar.undo(in: ctx)
        XCTAssertEqual(meal.kcal, 600)
        XCTAssertFalse(meal.confirmed)
    }

    func testStage1RemembersNothingAndDoesNotReset() throws {
        let meal = try makeMeal(try context())
        let d = defaults(stage2: false)
        let bar = UndoBar()
        change(meal, kcal: 900, d: d, bar: bar, at: t0)
        XCTAssertNil(meal.originValuesData)
        XCTAssertNil(bar.pending)
        XCTAssertEqual(meal.kcal, 900)
    }
}
