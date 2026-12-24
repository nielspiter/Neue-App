import XCTest
@testable import PhotoCore

/// Apps mit eigener Sprachwahl: Kern-Texte folgen der Wahl, ohne Wahl bleibt alles wie bisher.
final class LanguageChoiceTests: XCTestCase {
    override func tearDown() {
        CoreText.apply(language: nil, overrides: [:])
        super.tearDown()
    }

    func testCoreTextsFollowTheChosenLanguage() {
        CoreText.apply(language: "fr", overrides: [:])
        XCTAssertEqual(L("period.year"), "an")
        XCTAssertEqual(AppLanguage.current, "fr", "Auch die Auswertung antwortet in der gewählten Sprache")
        XCTAssertTrue(CoreText.longDate(Date(timeIntervalSince1970: 1_798_632_000)).contains("décembre"))
        XCTAssertEqual(AppLanguage.current, "fr", "Auch die Auswertung antwortet in der gewählten Sprache")
        CoreText.apply(language: "de")
        XCTAssertEqual(L("period.year"), "Jahr")
        XCTAssertEqual(L("trial.start.title", 7), "Tag 7")
        CoreText.apply(language: nil)
        XCTAssertNil(CoreText.language)
    }

    func testAIRowsStayByDefault() {
        let legal = LegalLinks(privacy: LegalLinks.appleStandardTerms, terms: LegalLinks.appleStandardTerms)
        let standard = AppConfig(id: "x", displayName: "X", theme: .default, subscriptions: SubscriptionConfig(yearlyID: "y"), legal: legal)
        XCTAssertTrue(standard.usesAI)
        let without = AppConfig(id: "x", displayName: "X", theme: .default, subscriptions: SubscriptionConfig(yearlyID: "y"), legal: legal, usesAI: false)
        XCTAssertFalse(without.usesAI)
        XCTAssertTrue(PaywallContent(headline: "H", benefits: []).bars.isEmpty)
    }
}
