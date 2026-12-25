import XCTest
@testable import PhotoCore

/// Kurzfassung der ruhigen Bezahlseite: die Bedingungen des Abos stehen immer vor dem Kaufknopf und direkt nach den Preisen.
final class PaywallBriefTests: XCTestCase {
    @MainActor func testTermsFollowThePlans() throws {
        for largeType in [false, true] {
            let parts = PaywallView.briefParts(largeType: largeType)
            let plans = try XCTUnwrap(parts.firstIndex(of: .plans))
            XCTAssertEqual(parts.firstIndex(of: .terms), plans + 1)
            XCTAssertEqual(Set(parts).count, 4, "nichts fällt weg")
        }
    }

    @MainActor func testLargeTypeShowsThePriceFirst() {
        XCTAssertEqual(PaywallView.briefParts(largeType: true).first, .plans)
        XCTAssertEqual(PaywallView.briefParts(largeType: false).first, .benefits)
    }

    func testBriefIsOffByDefault() {
        XCTAssertFalse(PaywallContent(headline: "x", benefits: []).calmBrief)
    }
}
