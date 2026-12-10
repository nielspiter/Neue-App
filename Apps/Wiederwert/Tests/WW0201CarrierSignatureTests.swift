import XCTest
@testable import Wiederwert

/// WW-0201: Versanddienst und fester Satz je Börse fließen in die Übergabe-Texte (hinter den festen Angaben aus WW-0195).
final class WW0201CarrierSignatureTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        item.askingPrice = 30
        item.priceOrigin = PriceOrigin.own.rawValue
        item.stage = .priced
        return item
    }

    func testVersanddienstNurBeiVersand() {
        XCTAssertEqual(CarrierLine.text(carrier: " DHL ", shipping: .ship), T("listing.f.carrier", "DHL"))
        XCTAssertEqual(CarrierLine.text(carrier: "DHL", shipping: .both), T("listing.f.carrier", "DHL"))
        XCTAssertNil(CarrierLine.text(carrier: "DHL", shipping: .pickup), "nur Abholung: kein Versanddienst")
        XCTAssertNil(CarrierLine.text(carrier: "DHL", shipping: .unset))
        XCTAssertNil(CarrierLine.text(carrier: "  ", shipping: .ship))
    }

    func testFesteAngabenJeBoerseImText() throws {
        let item = try item()
        let setup = BoerseSetup(chosen: [.vinted, .willhaben], zip: "", ships: true, negotiable: nil)
        let own = BoerseDefaults(shippingRaw: ShippingChoice.ship.rawValue, carrier: "DHL", zip: "", negotiable: nil,
                                 signature: "Tierfreier Haushalt.")
        let plain = BoerseDefaults(shippingRaw: ShippingChoice.ship.rawValue, carrier: "", zip: "", negotiable: nil, signature: "")
        for boerse in [Boerse.vinted, Boerse.willhaben] {
            let steps = BoerseDrafts.proposal(for: item, boerse: boerse, setup: setup, preferences: own, showPrice: true,
                                              confirmed: item.confirmedFacts, newSurface: true)
            let text = try XCTUnwrap(steps.first { $0.field == .description }?.value, boerse.name)
            XCTAssertTrue(text.contains(T("listing.f.carrier", "DHL")), "\(boerse.name): Versanddienst im Text")
            XCTAssertTrue(text.contains("Tierfreier Haushalt."), "\(boerse.name): fester Satz dieser Börse im Text")
            let other = BoerseDrafts.proposal(for: item, boerse: boerse, setup: setup, preferences: plain, showPrice: true,
                                               confirmed: item.confirmedFacts, newSurface: true)
            let otherText = try XCTUnwrap(other.first { $0.field == .description }?.value)
            XCTAssertFalse(otherText.contains("DHL"))
            XCTAssertFalse(otherText.contains("Tierfreier Haushalt."), "leerer Satz je Börse = keiner")
        }
    }

    func testAlteOberflaecheUnveraendert() throws {
        let item = try item()
        let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, shipping: .ship, newSurface: false,
                                                            carrier: "DHL"))
        XCTAssertFalse(payload.text.contains("DHL"))
    }
}
