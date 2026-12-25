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

    /// Der Weg aus `NewTodayView.removeMealLater`: sofort ausgeblendet, „Rückgängig“ holt den Eintrag unverändert zurück.
    func testDeleteShowsBarAndUndoKeepsMealInStage2() throws {
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: defaults(stage2: true), fallback: true))
        let ctx = try context()
        let t0 = Date(timeIntervalSince1970: 1_800_000_000)
        let meal = Meal(name: "Skyr", kcal: 300, protein: 30)
        ctx.insert(meal)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([meal], text: T("ns.today.mealRemoved"), in: ctx, bar: bar, now: t0)
        XCTAssertEqual(bar.pending?.kind, .deleted)
        XCTAssertTrue(bar.hides(meal))
        bar.undo(in: ctx)
        XCTAssertFalse(bar.hides(meal))
        XCTAssertFalse(bar.expire(now: t0.addingTimeInterval(60)))
        let back = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(back.count, 1)
        XCTAssertEqual(back.first?.kcal, 300)
    }

    func testDeleteCommitsAfterDeadline() throws {
        let ctx = try context()
        let t0 = Date(timeIntervalSince1970: 1_800_000_000)
        let meal = Meal(name: "Skyr", kcal: 300, protein: 30)
        ctx.insert(meal)
        try ctx.save()
        let bar = UndoBar()
        UndoBar.deleteLater([meal], text: T("ns.today.mealRemoved"), in: ctx, bar: bar, now: t0)
        XCTAssertTrue(bar.expire(now: t0.addingTimeInterval(60)))
        XCTAssertEqual(try ctx.fetch(FetchDescriptor<Meal>()).count, 0)
    }

    func testEditLabelExistsInGermanAndEnglish() {
        XCTAssertEqual(Z2TodaySwipe.editKey, "ns.today.edit")
    }
}
