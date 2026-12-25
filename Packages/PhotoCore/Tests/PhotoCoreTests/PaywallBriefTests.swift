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

    /// Preise und Bedingungen stehen in jeder Aufteilung ganz über der Kaufleiste; das Bild gibt nach.
    @MainActor func testOfferAlwaysFitsWithoutScrolling() {
        let gap = PaywallView.briefGap
        for room in stride(from: CGFloat(420), through: 760, by: 10) {
            for benefits in [CGFloat(70), 130] {
                for offer in [CGFloat(200), 270] {
                    let head: CGFloat = 70
                    let fit = PaywallView.briefFit(room: room, head: head, benefits: benefits, offer: offer, notes: 60)
                    var used: CGFloat = fit.top + head + gap + offer
                    if fit.hero > 0 { used += fit.hero + gap }
                    if !fit.priceFirst { used += benefits + gap }
                    XCTAssertLessThanOrEqual(used, room, "\(room) \(benefits) \(offer)")
                    if fit.showsAll { XCTAssertLessThanOrEqual(used + gap + 60, room) }
                    if fit.hero > 0 { XCTAssertTrue(PaywallView.briefHeroRange.contains(fit.hero)) }
                }
            }
        }
    }

    @MainActor func testBriefFitUsesTheRoom() {
        let tall = PaywallView.briefFit(room: 760, head: 70, benefits: 80, offer: 220, notes: 60)
        XCTAssertEqual(tall.hero, 171)
        XCTAssertTrue(tall.showsAll)
        let small = PaywallView.briefFit(room: 430, head: 70, benefits: 130, offer: 270, notes: 60)
        XCTAssertTrue(small.priceFirst)
        XCTAssertFalse(small.showsAll)
    }

    func testBriefIsOffByDefault() {
        XCTAssertFalse(PaywallContent(headline: "x", benefits: []).calmBrief)
    }
}
