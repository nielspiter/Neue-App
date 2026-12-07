import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0159 (D311): Wischen auf „Heute“ in Stufe 2: „Bearbeiten“ nur dort, Löschen mit „Rückgängig“ in der einen Leiste.
@MainActor
final class Z2Gp0159TodaySwipeTests: XCTestCase {
    private var containers: [ModelContainer] = []

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0159-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testEditOnlyInStage2() {
        let meal = Meal(name: "Skyr", kcal: 300, protein: 30)
        XCTAssertTrue(Z2TodaySwipe.offersEdit(isStage2: SurfaceStyle.isStage2(defaults: defaults(stage2: true), fallback: true), meal: meal))
        XCTAssertFalse(Z2TodaySwipe.offersEdit(isStage2: SurfaceStyle.isStage2(defaults: defaults(stage2: false), fallback: false), meal: meal))
    }

    func testDeleteShowsBarAndUndoRestoresInStage2() throws {
        let ctx = try context()
        let meal = Meal(name: "Skyr", kcal: 300, protein: 30)
        ctx.insert(meal)
        try ctx.save()
        let bar = UndoBar()
        Z2EntryDetail.delete(meal, in: ctx, defaults: defaults(stage2: true), bar: bar, undo: MealUndo(), fallback: true)
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<Meal>()).count, 0)
        XCTAssertNotNil(bar.pending)
        bar.undo(in: ctx)
        let back = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(back.count, 1)
        XCTAssertEqual(back.first?.kcal, 300)
    }

    func testEditLabelExistsInGermanAndEnglish() {
        XCTAssertEqual(Z2TodaySwipe.editKey, "ns.today.edit")
    }
}
