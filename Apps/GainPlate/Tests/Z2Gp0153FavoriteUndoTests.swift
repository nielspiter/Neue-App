import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0153: Gemerktes entfernen zeigt in Stufe 2 „Rückgängig“ (alle Aufrufwege laufen über `Favorites.toggle`).
@MainActor
final class Z2Gp0153FavoriteUndoTests: XCTestCase {
    private var containers: [ModelContainer] = []

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(stage2: Bool) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0153-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    /// Aufrufwege aus dem Paket: jeder ruft `Favorites.toggle` mit seinen Favoriten und dem Kontext auf.
    private let paths = ["NewSearchSheet.522", "NewSearchSheet.645", "NewSearchSheet.659", "NewTodayView.692", "NewTodayView.718",
                         "DiaryView.1152", "MealResultView.289", "QuickAddView.1544", "FrequentMealsRow.133"]

    private func favorites(_ ctx: ModelContext) throws -> [FavoriteMeal] { try ctx.fetch(FetchDescriptor<FavoriteMeal>()) }

    func testRemoveShowsBarAndUndoRestoresOnEveryPathInStage2() throws {
        for path in paths {
            let ctx = try context()
            let d = defaults(stage2: true)
            let meal = Meal(name: "Skyr " + path, kcal: 300, protein: 30)
            Favorites.toggle(meal, favorites: try favorites(ctx), in: ctx, defaults: d, fallback: true, bar: UndoBar())
            XCTAssertEqual(try favorites(ctx).count, 1, path)
            let bar = UndoBar()
            Favorites.toggle(meal, favorites: try favorites(ctx), in: ctx, defaults: d, fallback: true, bar: bar)
            XCTAssertEqual(try favorites(ctx).count, 0, path)
            XCTAssertNotNil(bar.pending, path)
            bar.undo(in: ctx)
            let back = try favorites(ctx)
            XCTAssertEqual(back.count, 1, path)
            XCTAssertEqual(back.first?.kcal, 300, path)
            XCTAssertEqual(back.first?.protein, 30, path)
        }
    }

    func testStage1RemovesWithoutBar() throws {
        let ctx = try context()
        let d = defaults(stage2: false)
        let meal = Meal(name: "Skyr", kcal: 300, protein: 30)
        Favorites.toggle(meal, favorites: [], in: ctx, defaults: d, fallback: false, bar: UndoBar())
        let bar = UndoBar()
        Favorites.toggle(meal, favorites: try favorites(ctx), in: ctx, defaults: d, fallback: false, bar: bar)
        XCTAssertEqual(try favorites(ctx).count, 0)
        XCTAssertNil(bar.pending)
    }
}
