import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0046: Der feste Knopf „Inserat ohne Preis teilen“ führt (neue Oberfläche) erst zum Preis-Schritt, wenn der noch nicht gesehen wurde.
final class WW0046PriceSeenTests: XCTestCase {
    private func leads(on: Bool = true, show: Bool = true, decision: PriceDecision? = nil, price: Double? = nil, seen: Bool = false) -> Bool {
        PriceStep.leadsToPriceFirst(surfaceOn: on, showPrice: show, decision: decision, listingPrice: price, seen: seen)
    }

    func testNotSeenLeadsToPriceFirst() {
        XCTAssertTrue(leads())
    }

    func testSeenSharesAndWayWithoutPriceStaysOpen() {
        XCTAssertFalse(leads(seen: true))
    }

    func testOldSurfaceNeverLeads() {
        XCTAssertFalse(leads(on: false))
    }

    func testNoPriceStepNoDetour() {
        XCTAssertFalse(leads(show: false))
    }

    func testChosenPriceShares() {
        let decision = PriceStep.ownPrice("30")
        XCTAssertFalse(leads(decision: decision, price: PriceStep.listingPrice(decision)))
    }

    func testDeliberateNoPriceAndGiveawayShare() {
        XCTAssertFalse(leads(decision: PriceStep.withoutPrice()))
        XCTAssertFalse(leads(decision: PriceDecision(askingPrice: 0, origin: .own, kind: .giveaway)))
    }

    func testOrientationOnlyStillLeads() {
        XCTAssertTrue(leads(decision: PriceDecision(askingPrice: 25, origin: .orientation)))
    }

    func testNewTextsExist() {
        XCTAssertNotEqual(T("result.cta.noPrice.hint"), "result.cta.noPrice.hint")
    }
}
