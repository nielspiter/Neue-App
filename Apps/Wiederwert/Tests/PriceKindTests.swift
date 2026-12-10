import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0005 (Bauplan WW-4): Preisart Festpreis / VB / zu verschenken. Text je Plattform, Schalter, Speichern.
final class PriceKindTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func amount(_ price: Double, _ analysis: ResaleAnalysis) -> String {
        Money.format(price, currency: analysis.price.normalized.currency)
    }

    // MARK: Text je Plattform

    /// Ohne Preisart ist der Text auf jeder Plattform genau wie bisher (Standard = bisheriges Verhalten).
    func testWithoutKindTextIsUnchangedOnEveryPlatform() throws {
        let analysis = try demo()
        for platform in ListingPlatform.allCases {
            for price in [nil, 30.0] as [Double?] {
                let before = Selling.listing(analysis, for: platform, price: price, shipping: .ship)
                let after = Selling.listing(analysis, for: platform, price: price, shipping: .ship, priceKind: nil)
                XCTAssertEqual(before.title, after.title, platform.name)
                XCTAssertEqual(before.text, after.text, platform.name)
            }
            let line = PriceKind.listingLine(price: 30, kind: nil, platform: platform, currency: "EUR")
            XCTAssertEqual(line, T("listing.f.price", Money.format(30, currency: "EUR")))
        }
    }

    /// Kleinanzeigen: „Preis: 30 € Festpreis“, „Preis: 30 € VB“, „Zu verschenken“ ohne Betrag.
    func testKleinanzeigenShowsTheKind() throws {
        let analysis = try demo()
        let price = amount(30, analysis)
        let fixed = Selling.listing(analysis, for: .kleinanzeigen, price: 30, priceKind: .fixed).text
        XCTAssertTrue(fixed.contains(T("listing.f.price.fixed", price)), fixed)
        XCTAssertFalse(fixed.contains(T("listing.f.price.negotiable", price)), fixed)

        let negotiable = Selling.listing(analysis, for: .kleinanzeigen, price: 30, priceKind: .negotiable).text
        XCTAssertTrue(negotiable.contains(T("listing.f.price.negotiable", price)), negotiable)
        XCTAssertFalse(negotiable.contains(T("listing.f.price.fixed", price)), negotiable)

        let giveaway = Selling.listing(analysis, for: .kleinanzeigen, price: nil, priceKind: .giveaway).text
        XCTAssertTrue(giveaway.contains(T("listing.f.giveaway")), giveaway)
        XCTAssertFalse(giveaway.contains(T("listing.f.price", "")), "verschenkt: keine Preiszeile")
        // Auch wenn noch ein Betrag mitkäme: verschenkt heißt ohne Betrag.
        let giveawayWithPrice = Selling.listing(analysis, for: .kleinanzeigen, price: 30, priceKind: .giveaway).text
        XCTAssertFalse(giveawayWithPrice.contains(price), giveawayWithPrice)
        XCTAssertTrue(giveawayWithPrice.contains(T("listing.f.giveaway")), giveawayWithPrice)
    }

    /// Vinted und eBay: Eine Entsprechung zu „VB“ ist nicht belegt (Bauplan, Offene Punkte Nr. 3). Der Text bleibt wie bisher;
    /// „zu verschenken“ setzt dort keinen Text und keinen Preis.
    func testVintedAndEbayKeepTheirText() throws {
        let analysis = try demo()
        for platform in [ListingPlatform.vinted, .ebay] {
            let plain = Selling.listing(analysis, for: platform, price: 30).text
            for kind in PriceKind.withAmount {
                XCTAssertEqual(Selling.listing(analysis, for: platform, price: 30, priceKind: kind).text, plain, "\(platform.name) \(kind)")
            }
            let none = Selling.listing(analysis, for: platform, price: nil).text
            let giveaway = Selling.listing(analysis, for: platform, price: nil, priceKind: .giveaway).text
            XCTAssertEqual(giveaway, none, platform.name)
            XCTAssertFalse(giveaway.contains(T("listing.f.giveaway")), platform.name)
            XCTAssertFalse(PriceKind.coversPrice(.giveaway, on: platform), "der Preis fehlt dort weiter")
        }
        XCTAssertTrue(PriceKind.coversPrice(.giveaway, on: .kleinanzeigen))
        XCTAssertFalse(PriceKind.coversPrice(.fixed, on: .kleinanzeigen))
        XCTAssertFalse(PriceKind.coversPrice(nil, on: .kleinanzeigen))
    }

    // MARK: Wahl und Schalter

    /// Kein KI-Preis: Die Preisart setzt nie einen Betrag, und ohne eigenen Preis gibt es kein Festpreis oder VB.
    func testKindNeverSetsAPrice() throws {
        let none = PriceStep.withoutPrice()
        XCTAssertEqual(PriceStep.withKind(none, .negotiable), none)
        let giveaway = PriceStep.giveaway()
        XCTAssertEqual(giveaway.askingPrice, 0)
        XCTAssertFalse(giveaway.hasPrice)
        XCTAssertFalse(PriceStep.isOpen(giveaway), "verschenken ist eine bewusste Wahl")
        XCTAssertNil(PriceStep.listingPrice(giveaway))

        let own = try XCTUnwrap(PriceStep.ownPrice("30"))
        XCTAssertNil(own.kind, "Standard: keine Preisart")
        let vb = PriceStep.withKind(own, .negotiable)
        XCTAssertEqual(vb.askingPrice, 30)
        XCTAssertEqual(vb.origin, .own)
        XCTAssertEqual(vb.kind, .negotiable)
        XCTAssertNil(PriceStep.withKind(vb, nil).kind)
        XCTAssertEqual(PriceStep.withKind(own, .giveaway), own, "verschenken nur über die eigene Wahl, nie mit Betrag")
    }

    /// Ohne Schalter (ab Werk) gibt es keine Preisart im Inserat, auch wenn eine gespeichert ist.
    func testSwitchOffMeansNoKind() throws {
        let vb = PriceStep.withKind(try XCTUnwrap(PriceStep.ownPrice("30")), .negotiable)
        XCTAssertNil(PriceStep.listingKind(vb, enabled: false))
        XCTAssertNil(PriceStep.listingKind(PriceStep.giveaway(), enabled: false))
        XCTAssertEqual(PriceStep.listingKind(vb, enabled: true), .negotiable)
        XCTAssertNil(PriceStep.listingKind(vb, showPrice: false, enabled: true), "Preisanzeige aus: Text ohne Preis wie bisher")
        XCTAssertEqual(PriceStep.listingKind(PriceStep.giveaway(), enabled: true), .giveaway)
        XCTAssertNil(PriceStep.listingKind(nil, enabled: true))
        // Altes „verschenken“, später doch ein Preis: der Preis gilt, nicht das Verschenken.
        let stale = PriceDecision(askingPrice: 25, origin: .own, kind: .giveaway)
        XCTAssertNil(PriceStep.listingKind(stale, enabled: true))
        XCTAssertTrue(NewSurface.released, "WW-0273: ab Werk an")
    }

    /// Übergabe ohne Preis: wird zu „ohne Preis“, außer es ist „zu verschenken“.
    func testHandoverKeepsGiveaway() throws {
        XCTAssertEqual(PriceStep.handoverDecision(nil, listingPrice: nil), PriceStep.withoutPrice())
        XCTAssertEqual(PriceStep.handoverDecision(PriceStep.giveaway(), listingPrice: nil), PriceStep.giveaway())
        let own = try XCTUnwrap(PriceStep.ownPrice("30"))
        XCTAssertEqual(PriceStep.handoverDecision(own, listingPrice: 30), own)
    }

    // MARK: Speichern und Übergabe

    /// Neues Feld mit Standardwert: Ein Teil ohne Preisart (wie alle älteren) hat keine; die Wahl wird gespeichert.
    func testKindIsStoredWithDefault() throws {
        let item = ClosetItem(analysis: try demo(), photo: nil, strategy: .fair)
        XCTAssertEqual(item.priceKindRaw, "")
        XCTAssertNil(item.priceKind)
        PriceStep.apply(PriceStep.withKind(try XCTUnwrap(PriceStep.ownPrice("30")), .fixed), to: item)
        XCTAssertEqual(item.priceKindRaw, "fixed")
        XCTAssertEqual(item.priceKind, .fixed)
        PriceStep.apply(PriceStep.giveaway(), to: item)
        XCTAssertEqual(item.priceKind, .giveaway)
        XCTAssertEqual(item.askingPrice, 0)
        XCTAssertEqual(item.origin, PriceOrigin.none)
        PriceStep.apply(PriceStep.withoutPrice(), to: item)
        XCTAssertNil(item.priceKind)
        item.priceKindRaw = "unbekannt"
        XCTAssertNil(item.priceKind, "unbekannter Wert zählt als keine Preisart")
    }

    /// Übergabe-Text aus dem gespeicherten Teil: mit Schalter die Preisart bei Kleinanzeigen, ohne Schalter wie bisher.
    func testHandoverPayloadPerPlatform() throws {
        let analysis = try demo()
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        PriceStep.apply(PriceStep.withKind(try XCTUnwrap(PriceStep.ownPrice("30")), .negotiable), to: item)
        let price = amount(30, analysis)
        for platform in ListingPlatform.allCases {
            let off = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, shipping: .unset, newSurface: false))
            let plain = Selling.listing(analysis, for: platform, price: 30, shipping: .unset, confirmed: item.confirmedFacts,
                                        parcelLine: Selling.parcelListingLine(Selling.shippingPlan(item.shippingSelection, platform: platform), choice: .unset))
            XCTAssertEqual(off.text, Selling.applying([:], to: plain, platform: platform).text, "ohne Schalter wie bisher: \(platform.name)")
            let on = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, shipping: .unset, newSurface: true))
            if platform == .kleinanzeigen {
                XCTAssertTrue(on.text.contains(T("listing.f.price.negotiable", price)), on.text)
            } else {
                XCTAssertEqual(on.text, off.text, platform.name)
            }
            XCTAssertFalse(on.gaps.contains(.price))
        }
        // Zu verschenken: Kleinanzeigen ohne Preislücke, Vinted und eBay nennen den fehlenden Preis weiter.
        PriceStep.apply(PriceStep.giveaway(), to: item)
        let free = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, shipping: .unset, newSurface: true))
        XCTAssertTrue(free.text.contains(T("listing.f.giveaway")), free.text)
        XCTAssertFalse(free.gaps.contains(.price))
        let freeOff = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, shipping: .unset, newSurface: false))
        XCTAssertFalse(freeOff.text.contains(T("listing.f.giveaway")), "ohne Schalter wie bisher")
        XCTAssertTrue(freeOff.gaps.contains(.price))
        for platform in [ListingPlatform.vinted, .ebay] {
            let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, shipping: .unset, newSurface: true))
            XCTAssertFalse(payload.text.contains(T("listing.f.giveaway")), platform.name)
            XCTAssertTrue(payload.gaps.contains(.price), platform.name)
        }
        XCTAssertEqual(Selling.inseratPriceKind(of: item, showPrice: true, newSurface: true), .giveaway)
        XCTAssertNil(Selling.inseratPriceKind(of: item, showPrice: true, newSurface: false))
    }
}
