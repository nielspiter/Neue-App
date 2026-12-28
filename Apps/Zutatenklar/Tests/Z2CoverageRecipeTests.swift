import XCTest
import PhotoCore
@testable import Zutatenklar

/// DA-0012: Recipe.swift (Rezept der App) und L10n.swift (Übersetzungs-Hilfen).
/// ZutatenklarApp.swift enthält nur Aufbau der Oberfläche (@main, Szene) und keine eigene Logik; sie ist hier nicht geprüft.
final class Z2CoverageRecipeTests: XCTestCase {
    // MARK: Rezept

    func testRecipeIdentityAndFreeScans() {
        XCTAssertEqual(AppRecipe.appID, "halal", "muss zum Rezept im Proxy passen")
        XCTAssertEqual(AppRecipe.config.id, AppRecipe.appID)
        XCTAssertEqual(AppRecipe.config.displayName, "Listinta")
        XCTAssertEqual(AppRecipe.config.freeScans, AppRecipe.freeScans)
        XCTAssertGreaterThanOrEqual(AppRecipe.freeScans, 3)
    }

    func testSubscriptionHasNoWeeklyOfferAndSensibleIDs() {
        let subscriptions = AppRecipe.config.subscriptions
        XCTAssertNil(subscriptions.weeklyID, "bewusst kein Wochenabo")
        XCTAssertTrue(subscriptions.yearlyID.hasSuffix("yearly"))
        XCTAssertEqual(subscriptions.monthlyID?.hasSuffix("monthly"), true)
        XCTAssertNotEqual(subscriptions.yearlyID, subscriptions.monthlyID)
        XCTAssertGreaterThan(subscriptions.trialDays, 0)
    }

    func testNoAgeLimitAndNoHealthNotices() {
        XCTAssertNil(AppRecipe.config.minimumAge)
        XCTAssertFalse(AppRecipe.config.showsEatingDisorderHelp)
        XCTAssertFalse(AppRecipe.config.showsMedicalDisclaimer)
    }

    func testPaywallIsHonestAboutFreeParts() {
        let paywall = AppRecipe.paywall
        XCTAssertFalse(paywall.headline.isEmpty)
        XCTAssertEqual(paywall.benefits.count, 2)
        XCTAssertFalse(paywall.symbol.isEmpty)
        for b in paywall.benefits { XCTAssertFalse(b.text.isEmpty) }
    }

    func testScanConfigSendsNoProfileAndHasTipsAndSteps() {
        let scan = AppRecipe.scanConfig()
        XCTAssertEqual(scan.title, T("scan.title"))
        XCTAssertEqual(scan.tips.count, 3)
        XCTAssertEqual(scan.analyzingSteps.count, 4)
        XCTAssertEqual(scan.extraShots.count, 2)
        XCTAssertNil(scan.descriptionPrompt)
        XCTAssertTrue(scan.context().isEmpty, "Profil (Ernährungsweise) bleibt auf dem Gerät")
        for text in scan.tips + scan.analyzingSteps { XCTAssertFalse(text.isEmpty) }
    }

    func testBadgesAreUniqueAndComplete() {
        let badges = AppRecipe.badges
        XCTAssertEqual(badges.count, 6)
        XCTAssertEqual(Set(badges.map(\.id)).count, badges.count)
        XCTAssertEqual(Set(badges.map(\.id)), ["first_check", "checks_10", "asked", "answered", "shelf_5", "abroad"])
        for b in badges {
            XCTAssertFalse(b.title.isEmpty)
            XCTAssertFalse(b.detail.isEmpty)
            XCTAssertNotEqual(b.title, "badge.\(b.id)", "Übersetzung fehlt")
            XCTAssertNotEqual(b.detail, "badge.\(b.id).d", "Übersetzung fehlt")
        }
    }

    func testQuestionnaireIsTheProfile() {
        let questions = AppRecipe.questions
        XCTAssertEqual(questions.map(\.id), ["diets", "strictness"])
        guard case .multiChoice(let diets) = questions[0].kind else { return XCTFail("diets ist Mehrfachauswahl") }
        XCTAssertEqual(diets.map(\.id), Diet.allCases.map(\.rawValue))
        guard case .choice(let strict) = questions[1].kind else { return XCTFail("strictness ist Einzelauswahl") }
        XCTAssertEqual(strict.map(\.id), Strictness.allCases.map(\.rawValue))
    }

    func testQuestionnaireAnswersBecomeAProfile() {
        let answers = OnboardingAnswers(values: ["diets": "halal,vegan", "strictness": "strict"])
        let profile = DietProfile(answers: answers)
        XCTAssertEqual(profile.diets, [.halal, .vegan])
        XCTAssertEqual(profile.strictness, .strict)
    }

    // MARK: L10n

    func testTranslationFallsBackToKeyWhenMissing() {
        XCTAssertEqual(T("z2.does.not.exist"), "z2.does.not.exist")
    }

    func testTranslationWithArguments() {
        XCTAssertEqual(T("z2.missing.%@", "x"), "z2.missing.x")
        XCTAssertEqual(T("ask.intro", "Keks"), T("ask.intro").replacingOccurrences(of: "%@", with: "Keks"))
        XCTAssertTrue(T("product.unclear.n", 3).contains("3"))
    }

    /// Kern-Paket 2: Antworten zu Religion, Ernährung und Allergenen werden nie wiederverwendet.
    func testAnswersAreNeverReused() {
        XCTAssertFalse(AppRecipe.config.reusesAnswers)
    }

    /// Trennzeichen hängen von der Sprache des Geräts ab; geprüft werden nur die Ziffern.
    func testNumberFormatting() {
        XCTAssertEqual((2450.0).whole.filter(\.isNumber), "2450")
        XCTAssertEqual((0.4).whole, "0")
        XCTAssertEqual((72.54).oneDecimal.filter(\.isNumber), "725")
        XCTAssertEqual((3.0).oneDecimal.filter(\.isNumber), "30")
        XCTAssertEqual((3.0).oneDecimal.count, 3, "eine Ziffer, Trennzeichen, eine Nachkommastelle")
    }
}
