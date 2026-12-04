import XCTest
import PhotoCore
@testable import Wiederwert

/// Versandkosten nach Paketgröße: Vorschlag, Porto-Tabelle, Rechnung je Plattform.
final class ShippingTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func day(_ text: String) throws -> Date {
        try XCTUnwrap(Postage.date(text))
    }

    func testSuggestionFollowsItemGroup() {
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "tshirt_top", category: ""), .small)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "knitwear", category: ""), .medium)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "sneakers_shoes", category: ""), .medium)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "jacket_coat", category: ""), .parcel)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "boots", category: ""), .parcel)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "other", category: "Jacke"), .unset, "Möbel und Co.: kein Vorschlag")
    }

    func testSuggestionFallsBackToTheName() throws {
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: nil, category: "T-Shirt"), .small)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: nil, category: "Sweatshirt"), .medium, "kein Shirt")
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: nil, category: "Winterjacke"), .parcel)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: nil, category: "Stiefel"), .parcel)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: nil, category: "", title: "Schwarze Sneaker"), .medium)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: nil, category: "Kommode"), .unset)
        XCTAssertEqual(Selling.suggestedParcel(for: try demo()), .medium, "Strickpullover")
    }

    func testProfilePickupSuggestsPickup() {
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "tshirt_top", category: "", profile: .pickup), .pickup)
        XCTAssertEqual(Selling.suggestedParcel(itemGroup: "tshirt_top", category: "", profile: .both), .small)
    }

    func testItemGroupIsDecodedAndOptional() throws {
        let old = try demo()
        XCTAssertNil(old.itemGroup)
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(old)) as? [String: Any])
        json["item_group"] = "boots"
        let new = try JSONDecoder().decode(ResaleAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(Selling.suggestedParcel(for: new), .parcel)
    }

    /// Nr. 38: Porto ist nachgeschlagen. Jede Zeile hat einen Preis, die Tabelle nennt Quelle und Stand.
    func testPostageTableHasSourceAndDate() {
        XCTAssertFalse(Postage.asOf.isEmpty)
        XCTAssertFalse(Postage.source.isEmpty)
        XCTAssertTrue(Postage.table.allSatisfy { $0.price > 0 && !$0.product.isEmpty })
        XCTAssertEqual(Postage.rate(for: .small)?.price ?? 0, 4.19, accuracy: 0.001)
        XCTAssertEqual(Postage.rate(for: .medium)?.price ?? 0, 5.19, accuracy: 0.001)
        XCTAssertEqual(Postage.rate(for: .parcel)?.price ?? 0, 7.69, accuracy: 0.001)
        XCTAssertNil(Postage.rate(for: .pickup))
        XCTAssertNil(Postage.rate(for: .unset))
    }

    func testAnnouncedPriceAppliesFromItsDay() throws {
        let rate = Postage.dhlSmall
        XCTAssertEqual(rate.price(on: try day("2026-12-31")), 4.19, accuracy: 0.001)
        XCTAssertEqual(rate.price(on: try day("2027-01-01")), 4.49, accuracy: 0.001)
        XCTAssertNotNil(rate.upcoming(on: try day("2026-12-01")))
        XCTAssertNil(rate.upcoming(on: try day("2027-01-02")))
        XCTAssertNil(Postage.dhlMedium.upcoming(on: try day("2026-12-01")))
    }

    func testVintedProceedsNeverChange() throws {
        let date = try day("2026-12-01")
        for selection in [ShippingSelection(), ShippingSelection(size: .medium), ShippingSelection(size: .medium, included: true),
                          ShippingSelection(size: .pickup)] {
            let plan = Selling.shippingPlan(selection, platform: .vinted, on: date)
            XCTAssertNil(plan.sellerPays)
            XCTAssertNil(plan.buyerPays, "Vinted rechnet den Versand selbst ab")
            XCTAssertTrue(plan.platformHandles)
            XCTAssertEqual(Selling.proceeds(price: 30, platform: .vinted, selection: selection, on: date).net, 30, accuracy: 0.001)
        }
        let line = Selling.parcelListingLine(Selling.shippingPlan(ShippingSelection(size: .small), platform: .vinted, on: date))
        XCTAssertEqual(line, T("listing.f.parcel.platform", ParcelSize.small.title))
    }

    func testBuyerPaysOnTopUnlessIncluded() throws {
        let date = try day("2026-12-01")
        for platform in [ListingPlatform.kleinanzeigen, .ebay] {
            let onTop = ShippingSelection(size: .medium)
            let plan = Selling.shippingPlan(onTop, platform: platform, on: date)
            XCTAssertEqual(plan.buyerPays ?? 0, 5.19, accuracy: 0.001)
            XCTAssertNil(plan.sellerPays)
            XCTAssertEqual(Selling.proceeds(price: 30, platform: platform, selection: onTop, on: date).net, 30, accuracy: 0.001)

            let included = ShippingSelection(size: .medium, included: true)
            let own = Selling.shippingPlan(included, platform: platform, on: date)
            XCTAssertNil(own.buyerPays)
            XCTAssertEqual(own.sellerPays ?? 0, 5.19, accuracy: 0.001)
            let proceeds = Selling.proceeds(price: 30, platform: platform, selection: included, on: date)
            XCTAssertEqual(proceeds.net, 24.81, accuracy: 0.001)
            // Nachrechenbar: Preis, Porto und Rest stehen mit Cent in der Rechnung.
            let calc = Selling.proceedsCalculation(proceeds, platform: platform.name)
            XCTAssertTrue(calc.contains(Money.format(5.19, currency: "EUR", cents: true)))
            XCTAssertTrue(calc.contains(Money.format(24.81, currency: "EUR", cents: true)))
            XCTAssertTrue(Selling.proceedsText(proceeds).contains(Money.format(24.81, currency: "EUR", cents: true)))
        }
    }

    func testPickupAndOpenSizeCostNothing() throws {
        let date = try day("2026-12-01")
        let pickup = Selling.shippingPlan(ShippingSelection(size: .pickup, included: true), platform: .ebay, on: date)
        XCTAssertNil(pickup.postage)
        XCTAssertNil(pickup.sellerPays)
        XCTAssertEqual(Selling.parcelListingLine(pickup), T("listing.f.shipping.pickup"))
        XCTAssertEqual(Selling.shippingNote(pickup, platform: .ebay), T("ship.note.pickup"))
        // Ohne gewählte Größe: kein Porto in der Rechnung, keine Zeile im Inserat, kein Hinweis.
        let open = Selling.shippingPlan(ShippingSelection(size: .unset, included: true), platform: .ebay, on: date)
        XCTAssertNil(open.sellerPays)
        XCTAssertNil(Selling.parcelListingLine(open))
        XCTAssertNil(Selling.shippingNote(open, platform: .ebay))
    }

    func testNoteNamesSourceDateAndUpcomingChange() throws {
        let plan = Selling.shippingPlan(ShippingSelection(size: .small), platform: .kleinanzeigen, on: try day("2026-12-01"))
        let note = try XCTUnwrap(Selling.shippingNote(plan, platform: .kleinanzeigen))
        XCTAssertTrue(note.contains(Postage.source))
        XCTAssertTrue(note.contains(Postage.asOf))
        XCTAssertTrue(note.contains("DHL Päckchen S"))
        XCTAssertTrue(note.contains(Money.format(4.19, currency: "EUR", cents: true)))
        XCTAssertTrue(note.contains(Money.format(4.49, currency: "EUR", cents: true)), "angekündigte Änderung steht dabei")
        XCTAssertNotNil(Selling.hermesNote(for: .small))
        XCTAssertNil(Selling.hermesNote(for: .parcel))
    }

    func testParcelLineReplacesProfileLineInListing() throws {
        let analysis = try demo()
        let date = try day("2026-12-01")
        let plan = Selling.shippingPlan(ShippingSelection(size: .medium), platform: .kleinanzeigen, on: date)
        let line = try XCTUnwrap(Selling.parcelListingLine(plan, choice: .both))
        XCTAssertTrue(line.contains(Money.format(5.19, currency: "EUR", cents: true)))
        XCTAssertTrue(line.hasSuffix(T("listing.f.parcel.pickupToo")))
        let text = Selling.listing(analysis, for: .kleinanzeigen, price: 30, shipping: .both, parcelLine: line).text
        XCTAssertTrue(text.contains(line))
        XCTAssertFalse(text.contains(ShippingChoice.both.listingLine))
        // Ohne gewählte Größe bleibt die Versandart aus dem Profil.
        let plain = Selling.listing(analysis, for: .kleinanzeigen, price: 30, shipping: .both, parcelLine: nil).text
        XCTAssertTrue(plain.contains(ShippingChoice.both.listingLine))
        let included = Selling.shippingPlan(ShippingSelection(size: .medium, included: true), platform: .ebay, on: date)
        XCTAssertEqual(Selling.parcelListingLine(included), T("listing.f.parcel.included", "DHL Päckchen M"))
    }

    func testSelectionIsStoredOnTheItem() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        XCTAssertEqual(item.shippingSelection, ShippingSelection(), "Standard: nichts gewählt")
        item.shippingSelection = ShippingSelection(size: .parcel, included: true)
        XCTAssertEqual(item.parcelSize, "parcel")
        XCTAssertTrue(item.shippingIncluded)
        XCTAssertEqual(item.shippingSelection.size, .parcel)
    }
}
