import SwiftUI
import XCTest
@testable import GainPlate

/// Unterseiten als Schritte im Pfad: Mit `navigationDestination(isPresented:)` auf einer geöffneten Seite erzeugte SwiftUI
/// die Seite unter Last endlos neu („Rezept“ und „Was Premium enthält“ blieben weiß).
@MainActor
final class PageStepsTests: XCTestCase {
    private func recipe(_ index: Int) -> PageStep { .recipe(RecipeRoute(dish: PlanDish.all[index], factor: 1.5)) }

    /// Das Rezept liegt über dem Wochenplan und kommt bei einem Doppeltipp nur einmal.
    func testRecipeIsOneStepAboveItsPlan() {
        let steps = PageSteps()
        steps.open(.settings(SettingsRoute(page: .recipes)))
        steps.open(recipe(0))
        steps.open(recipe(0))
        XCTAssertEqual(steps.path.count, 2)
        steps.open(recipe(1))
        XCTAssertEqual(steps.path.count, 3, "ein anderes Rezept ist ein eigener Schritt")
    }

    /// Zurück führt zum Plan; dasselbe Rezept geht danach wieder auf.
    func testSameRecipeOpensAgainAfterGoingBack() {
        let steps = PageSteps()
        steps.open(.settings(SettingsRoute(page: .weekPlan)))
        steps.open(recipe(0))
        steps.path.removeLast()
        XCTAssertEqual(steps.path.count, 1)
        steps.open(recipe(0))
        XCTAssertEqual(steps.path.count, 2)
    }

    /// Kommt die Tiefe über eine Verknüpfung wieder zustande, sperrt der alte Schritt nicht.
    func testLinkInBetweenDoesNotBlockTheSameStep() {
        let steps = PageSteps()
        steps.open(.appData)
        steps.open(.premiumOverview)
        steps.path.removeLast()
        steps.path.append(PageStep.moreSettings)
        steps.open(.premiumOverview)
        XCTAssertEqual(steps.path.count, 3)
    }

    func testRootOnlyPagesShareThePath() {
        let steps = PageSteps()
        steps.push(NewProfileRows.Row.goals)
        steps.push(NewProfileRows.Row.goals)
        steps.open(.newFood(OwnFoodDraft(name: "Quark")))
        XCTAssertEqual(steps.path.count, 2)
    }

    /// Seiten, die selbst schon geöffnet sind, hängen keine Ziele mehr an einen Schalter; ihre Wurzeln kennen die Schritte.
    func testOpenedPagesUseThePath() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views")
        for name in ["WeekPlanView", "AppDataScreen", "OwnFoodsScreen", "NutrientViews", "QuickAddView"] {
            let text = try String(contentsOf: views.appendingPathComponent(name + ".swift"), encoding: .utf8)
            XCTAssertFalse(text.contains(".navigationDestination(isPresented:") || text.contains(".navigationDestination(item:"), name)
        }
        for name in ["NewProfileView", "PlanScreen", "Z2MealsTabView", "TodayView", "QuickAddView"] {
            let text = try String(contentsOf: views.appendingPathComponent(name + ".swift"), encoding: .utf8)
            XCTAssertTrue(text.contains("NavigationStack(path: $steps.path)"), name)
            XCTAssertTrue(text.contains(".pageSteps()"), name)
            XCTAssertTrue(text.contains(".environment(steps)"), name)
        }
    }
}
