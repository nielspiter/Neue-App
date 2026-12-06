import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Wiederwert

/// DA-0011: Tests für `Recipe.swift`, `TaskScreenshots.swift`, `Design/SurfaceStyle.swift` und `ListingHandover`.
@MainActor
final class Z2CoverageRecipeTests: XCTestCase {
    private let badgeKey = "z2.coverage.badges"
    private let defaults = UserDefaults.standard

    override func tearDown() {
        defaults.removeObject(forKey: badgeKey)
        defaults.removeObject(forKey: Achievements.goalKey)
        defaults.removeObject(forKey: "seedDemo")
        defaults.removeObject(forKey: "taskShot")
        super.tearDown()
    }

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func soldItem(price: Double) throws -> ClosetItem {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        item.stage = .sold
        item.soldPrice = price
        return item
    }

    // MARK: AppRecipe

    func testRecipeIdentity() {
        XCTAssertEqual(AppRecipe.appID, "resale")
        XCTAssertEqual(AppRecipe.config.id, AppRecipe.appID)
        XCTAssertEqual(AppRecipe.config.displayName, "Wiederwert")
        XCTAssertEqual(AppRecipe.config.freeScans, 3)
        XCTAssertNil(AppRecipe.config.minimumAge)
        XCTAssertFalse(AppRecipe.config.showsEatingDisorderHelp)
        XCTAssertFalse(AppRecipe.config.showsMedicalDisclaimer)
    }

    func testBadgesAreUniqueAndTranslated() {
        let ids = AppRecipe.badges.map(\.id)
        XCTAssertEqual(ids.count, 8)
        XCTAssertEqual(Set(ids).count, ids.count)
        for badge in AppRecipe.badges {
            XCTAssertNotEqual(badge.title, "badge.\(badge.id)", "Titel fehlt in den Übersetzungen: \(badge.id)")
            XCTAssertNotEqual(badge.detail, "badge.\(badge.id).d", "Text fehlt in den Übersetzungen: \(badge.id)")
            XCTAssertFalse(badge.systemImage.isEmpty)
        }
    }

    func testQuestionsAreShortAndEndWithGoal() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["welcome", "markets", "goal"])
    }

    func testDefaultStrategyFollowsGoalAnswer() {
        XCTAssertEqual(AppRecipe.defaultStrategy(answers: OnboardingAnswers(values: ["goal": "quick"])), .quick)
        XCTAssertEqual(AppRecipe.defaultStrategy(answers: OnboardingAnswers(values: ["goal": "patient"])), .patient)
        XCTAssertEqual(AppRecipe.defaultStrategy(answers: OnboardingAnswers(values: ["goal": "fair"])), .fair)
        XCTAssertEqual(AppRecipe.defaultStrategy(answers: OnboardingAnswers()), .fair)
        XCTAssertEqual(AppRecipe.defaultStrategy(answers: OnboardingAnswers(values: ["goal": "quatsch"])), .fair)
    }

    func testScanConfigContextFromAnswers() {
        let answers = OnboardingAnswers(values: ["goal": "quick", "markets": "vinted,ebay"])
        let config = AppRecipe.scanConfig(answers: answers)
        let context = config.context()
        XCTAssertEqual(context["goal"], "sell quickly")
        XCTAssertEqual(context["preferred_markets"], "vinted, ebay")
        XCTAssertNil(context["mode"])
        XCTAssertTrue(config.autoAnalyzeAfterFirstShot)
        XCTAssertEqual(config.title, T("scan.title"))
        XCTAssertEqual(config.tips.count, 3)
        XCTAssertEqual(config.analyzingSteps.count, 4)
        XCTAssertEqual(config.extraShots.count, 2)
    }

    func testScanConfigGoalMappingAndNoMarkets() {
        XCTAssertEqual(AppRecipe.scanConfig(answers: OnboardingAnswers(values: ["goal": "patient"])).context()["goal"], "get the highest price")
        XCTAssertEqual(AppRecipe.scanConfig(answers: OnboardingAnswers()).context()["goal"], "a fair price")
        let none = AppRecipe.scanConfig(answers: OnboardingAnswers(values: ["markets": "none"])).context()
        XCTAssertNil(none["preferred_markets"], "„keine“ ist kein Markt")
    }

    func testScanConfigForCheckingOffer() {
        let config = AppRecipe.scanConfig(answers: OnboardingAnswers(), checkingOffer: true)
        XCTAssertEqual(config.context()["mode"], "check_offer")
        XCTAssertEqual(config.title, T("bargain.scan.title"))
    }

    // MARK: Achievements

    func testGoalDefaultsTo100AndReadsStoredValue() {
        defaults.removeObject(forKey: Achievements.goalKey)
        XCTAssertEqual(Achievements.goal, 100)
        defaults.set(250.0, forKey: Achievements.goalKey)
        XCTAssertEqual(Achievements.goal, 250)
        defaults.set(-3.0, forKey: Achievements.goalKey)
        XCTAssertEqual(Achievements.goal, 100, "ungültiges Ziel fällt auf 100 zurück")
    }

    func testEvaluateWithoutItemsUnlocksNothing() {
        defaults.removeObject(forKey: badgeKey)
        let store = BadgeStore(badges: AppRecipe.badges, storageKey: badgeKey)
        Achievements.evaluate(items: [], badges: store)
        XCTAssertTrue(store.unlocked.isEmpty)
    }

    func testEvaluateUnlocksFirstSaleAndEarnedBadges() throws {
        defaults.removeObject(forKey: badgeKey)
        defaults.removeObject(forKey: Achievements.goalKey)
        let store = BadgeStore(badges: AppRecipe.badges, storageKey: badgeKey)
        Achievements.evaluate(items: [try soldItem(price: 60)], badges: store)
        XCTAssertTrue(store.isUnlocked("first_scan"))
        XCTAssertTrue(store.isUnlocked("first_sale"))
        XCTAssertTrue(store.isUnlocked("earned_50"))
        XCTAssertFalse(store.isUnlocked("sales_5"))
        XCTAssertFalse(store.isUnlocked("earned_250"))
        XCTAssertFalse(store.isUnlocked("goal"), "Ziel 100 € nicht erreicht")
        XCTAssertFalse(store.isUnlocked("closet_10"))
        XCTAssertFalse(store.isUnlocked("first_listed"))
    }

    func testEvaluateListedAndGoalAndClosetBadges() throws {
        defaults.removeObject(forKey: badgeKey)
        defaults.set(50.0, forKey: Achievements.goalKey)
        let store = BadgeStore(badges: AppRecipe.badges, storageKey: badgeKey)
        var items = [try soldItem(price: 50)]
        let listed = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        listed.stage = .listed
        items.append(listed)
        for _ in 0..<8 { items.append(ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)) }
        Achievements.evaluate(items: items, badges: store)
        XCTAssertTrue(store.isUnlocked("first_listed"))
        XCTAssertTrue(store.isUnlocked("closet_10"))
        XCTAssertTrue(store.isUnlocked("goal"))
    }

    // MARK: TaskScene und TaskShots

    func testAllSceneNamesResolve() {
        XCTAssertEqual(TaskScene.names.count, 15)
        XCTAssertEqual(Set(TaskScene.names).count, TaskScene.names.count)
        for name in TaskScene.names { XCTAssertNotNil(TaskScene.named(name), name) }
    }

    func testUnknownSceneIsNil() {
        XCTAssertNil(TaskScene.named(nil))
        XCTAssertNil(TaskScene.named("gibt-es-nicht"))
        XCTAssertNil(TaskScene.named(""))
    }

    func testSceneContents() throws {
        XCTAssertEqual(TaskScene.named("start"), TaskScene())
        let shared = try XCTUnwrap(TaskScene.named("a-stack"))
        XCTAssertTrue(shared.addsSharedItem)
        XCTAssertEqual(shared.sharedPrice, TaskScene.ownPrice)
        let noPrice = try XCTUnwrap(TaskScene.named("b-stack"))
        XCTAssertTrue(noPrice.addsSharedItem)
        XCTAssertNil(noPrice.sharedPrice, "Aufgabe b teilt ohne Preis")
        XCTAssertTrue(try XCTUnwrap(TaskScene.named("b-online")).sharedOnline)
        XCTAssertEqual(try XCTUnwrap(TaskScene.named("c-plan")).opens, .plan)
        XCTAssertTrue(try XCTUnwrap(TaskScene.named("c-sheet")).showsSoldSheet)
        XCTAssertTrue(try XCTUnwrap(TaskScene.named("c-sold")).sellsListed)
        XCTAssertTrue(try XCTUnwrap(TaskScene.named("d-saved")).savesBargain)
        XCTAssertTrue(try XCTUnwrap(TaskScene.named("a-shared")).showsShared)
        XCTAssertEqual(try XCTUnwrap(TaskScene.named("a-item")).opens, .item)
    }

    func testSceneConstants() {
        XCTAssertEqual(TaskScene.ownPrice, 30)
        XCTAssertEqual(TaskScene.soldPrice, 26)
        XCTAssertEqual(TaskScene.typedSize, "M")
        XCTAssertGreaterThan(TaskScene.bargainAsking, TaskScene.bargainComparison)
    }

    func testTaskShotsIgnoreSceneWithoutSeedDemo() {
        defaults.removeObject(forKey: "seedDemo")
        defaults.set("c-plan", forKey: "taskShot")
        XCTAssertNil(TaskShots.scene)
        XCTAssertFalse(TaskShots.opensPlan)
        XCTAssertFalse(TaskShots.showsShared)
        XCTAssertFalse(TaskShots.showsSoldSheet)
        XCTAssertNil(TaskShots.itemScroll)
        XCTAssertNil(TaskShots.target(in: []))
    }

    func testTaskShotsReadSceneWithSeedDemo() {
        defaults.set(true, forKey: "seedDemo")
        defaults.set("c-sheet", forKey: "taskShot")
        XCTAssertEqual(TaskShots.scene, TaskScene.named("c-sheet"))
        XCTAssertTrue(TaskShots.opensPlan)
        XCTAssertTrue(TaskShots.showsSoldSheet)
        XCTAssertEqual(TaskShots.soldPriceText, "26")
        XCTAssertNil(TaskShots.itemScroll, "nur Szenen, die das Teil öffnen, scrollen zur Übergabe")

        defaults.set("b-item", forKey: "taskShot")
        XCTAssertEqual(TaskShots.itemScroll, "handover")
        XCTAssertFalse(TaskShots.opensPlan)

        defaults.set("a-shared", forKey: "taskShot")
        XCTAssertTrue(TaskShots.showsShared)
    }

    // MARK: SurfaceStyle

    func testSurfaceSpacingScaleAscendingAndStagesEqual() {
        let scale = SurfaceStyle.stage1.spacing.scale
        XCTAssertEqual(scale.count, 5)
        XCTAssertEqual(scale, scale.sorted())
        XCTAssertEqual(SurfaceStyle.stage2, SurfaceStyle.stage1)
        XCTAssertEqual(SurfaceStyle.current, SurfaceStyle.stage1)
    }

    func testSurfaceColorEqualityAndButtonShapes() {
        XCTAssertEqual(SurfaceColor(light: 1, dark: 2), SurfaceColor(light: 1, dark: 2))
        XCTAssertNotEqual(SurfaceColor(light: 1, dark: 2), SurfaceColor(light: 2, dark: 1))
        XCTAssertEqual(SurfaceButtonShape.allCases.map(\.rawValue), ["capsule", "rounded", "square"])
        XCTAssertEqual(SurfaceCardStyle(shadow: true, border: false), SurfaceCardStyle(shadow: true, border: false))
    }

    // MARK: ListingHandover

    func testHandoverItemsPutPhotoFirstAndTextAfter() {
        let withPhoto = ListingHandover.items(title: "Jacke", text: "Beschreibung", photo: UIImage(), owner: "z2-test")
        XCTAssertEqual(withPhoto.count, 2)
        XCTAssertTrue(withPhoto.first is UIImage)
        XCTAssertEqual(withPhoto.last as? String, "Jacke\n\nBeschreibung")
        let withoutPhoto = ListingHandover.items(title: "Jacke", text: "Beschreibung", photo: nil, owner: "z2-test")
        XCTAssertEqual(withoutPhoto.count, 1)
        XCTAssertEqual(withoutPhoto.first as? String, "Jacke\n\nBeschreibung")
    }
}
