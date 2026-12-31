import XCTest
import PhotoCore
@testable import Ketoblick

/// Neue Gestaltung: Etikett nicht lesbar und erster Tag.
final class WeakStatesTests: XCTestCase {
    private func plan(_ extra: [String: String] = [:]) -> KetoPlan {
        let base = ["goal": "lose", "style": "strict", "sex": "female", "birthYear": "1985", "height": "168", "weight": "80",
                    "activity": "medium", "sglt2": "no", "insulin": "no", "pressure": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"]
        return KetoPlan.make(from: OnboardingAnswers(values: base.merging(extra) { $1 }))
    }

    /// Ein unlesbarer Plan wird beim Öffnen nicht gelöscht.
    @MainActor
    func testUnreadablePlanIsNotErased() {
        let defaults = UserDefaults.standard, before = defaults.data(forKey: "keto.plan")
        defer { defaults.set(before, forKey: "keto.plan") }
        let broken = Data("kaputt".utf8)
        defaults.set(broken, forKey: "keto.plan")
        XCTAssertNil(PlanStore().plan)
        XCTAssertEqual(defaults.data(forKey: "keto.plan"), broken)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false))
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Umrandet ist genau, was die Rechnung vom Etikett braucht: Ballaststoffe nur, wo sie abgezogen werden.
    func testMarkedLinesFollowTheRegion() {
        XCTAssertEqual(LabelGuide.needed(LabelCarbs.Kind.usual(region: "DE")), [.carbs, .polyols])
        XCTAssertEqual(LabelGuide.needed(LabelCarbs.Kind.usual(region: "US")), [.carbs, .fiber, .polyols])
        XCTAssertEqual(LabelGuide.Row.allCases.filter(LabelGuide.isOptional), [.polyols])
    }

    func testFirstDayOnlyBeforeTheFirstMeal() {
        XCTAssertTrue(FirstDay.shows(.bold, hasMeals: false, plan: plan()))
        XCTAssertFalse(FirstDay.shows(.bold, hasMeals: true, plan: plan()))
        XCTAssertFalse(FirstDay.shows(.classic, hasMeals: false, plan: plan()))
        XCTAssertFalse(FirstDay.shows(.bold, hasMeals: false, plan: nil))
    }

    /// Mit einem Schutz-Hinweis bleibt „Heute“ samt Hinweis, wie es ist.
    func testFirstDayNeverReplacesACaution() {
        for key in ["sglt2", "insulin", "pressure", "kidney", "pregnant", "edHistory"] {
            let careful: KetoPlan = plan([key: "yes"])
            guard careful.hasCaution else { XCTFail(key); continue }
            XCTAssertFalse(FirstDay.shows(.bold, hasMeals: false, plan: careful), key)
        }
    }

    func testExamplesAreCounted() {
        XCTAssertEqual(TryFood.halloumi.rest(of: 30), 19)
        XCTAssertEqual(TryFood.eggs.rest(of: 20), 17)
        XCTAssertEqual(TryFood.pasta.rest(of: 30), -16)
        for food in TryFood.all {
            let line: String = food.sentence(limit: 30)
            XCTAssertTrue(line.contains(food.name), line)
            XCTAssertTrue(line.contains(abs(food.rest(of: 30)).whole), line)
            XCTAssertFalse(line.contains("%"), line)
            XCTAssertNotNil(MealPhotos.sample(food.photo), food.photo)
        }
    }
}
