import XCTest
import PhotoCore
@testable import Wiederwert

/// Soll 3: Beim Warten baut sich das Inserat sichtbar auf. Nur Felder, die der Vermittler fertig gemeldet hat.
final class WWSoll3BuildUpTests: XCTestCase {
    private func json(_ text: String) -> Data { Data(text.utf8) }

    func testNothingShownBeforeTheFirstPart() {
        XCTAssertEqual(ListingBuildUpModel(PartialAnalysis()), ListingBuildUpModel(PartialAnalysis()))
        let empty = ListingBuildUpModel(PartialAnalysis())
        XCTAssertNil(empty.kindLine)
        XCTAssertNil(empty.title)
        XCTAssertNil(empty.description)
        XCTAssertNil(empty.condition)
        XCTAssertNil(empty.price)
    }

    func testFieldsAppearAsTheyArrive() {
        var partial = PartialAnalysis()
        partial.set("item.category", json: json(#""Jeans""#))
        var model = ListingBuildUpModel(partial)
        XCTAssertEqual(model.kindLine, "Jeans")
        XCTAssertNil(model.title)

        partial.set("item.brand", json: json(#""Levi's""#))
        partial.set("listing.title", json: json(#""Levi's 501 Jeans W32""#))
        partial.set("listing.description", json: json(#""Gut erhaltene Jeans. Privatverkauf.""#))
        partial.set("condition", json: json(#"{"grade":"good","flaws":[],"summary":"Getragen."}"#))
        partial.set("price", json: json(#"{"low":20,"typical":29,"high":38,"currency":"EUR"}"#))
        model = ListingBuildUpModel(partial, locale: Locale(identifier: "de_DE"))
        XCTAssertEqual(model.kindLine, "Levi's · Jeans")
        XCTAssertEqual(model.title, "Levi's 501 Jeans W32")
        XCTAssertEqual(model.description, "Gut erhaltene Jeans. Privatverkauf.")
        XCTAssertEqual(model.condition, T("buildup.condition", Condition(grade: "good", flaws: [], summary: "").title))
        XCTAssertEqual(model.price, T("buildup.price", Money.range(PriceEstimate(low: 20, typical: 29, high: 38), locale: Locale(identifier: "de_DE"))))
    }

    func testZeroPriceIsNotShown() {
        var partial = PartialAnalysis()
        partial.set("price", json: json(#"{"low":0,"typical":0,"high":0,"currency":"EUR"}"#))
        XCTAssertNil(ListingBuildUpModel(partial).price)
    }

    func testOnlyOnNewSurfaceAndNeverWhenCheckingAnOffer() {
        XCTAssertNil(AppRecipe.scanConfig(answers: OnboardingAnswers(), checkingOffer: true).analyzingContent)
        XCTAssertEqual(AppRecipe.scanConfig(answers: OnboardingAnswers()).analyzingContent != nil, NewSurface.isOn)
    }

    func testTextsMakeNoReadyPromise() {
        for key in ["buildup.heading", "buildup.condition", "buildup.price"] {
            let text = T(key).lowercased()
            XCTAssertFalse(text.contains("fertig"), key)
            XCTAssertFalse(text.contains("ready"), key)
            XCTAssertFalse(text.contains("wiederverkauf"), key)
        }
    }
}
