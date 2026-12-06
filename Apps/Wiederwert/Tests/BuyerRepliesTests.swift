import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0012: Antwort-Bausteine für Käufer. Füllung mit dem gewählten Preis, Preisarten, Versand und Abholung.
final class BuyerRepliesTests: XCTestCase {
    private let de = Locale(identifier: "de_DE")

    private func templates(price: Double? = 30, kind: PriceKind? = nil, size: ParcelSize = .unset, included: Bool = false,
                           platform: ListingPlatform = .kleinanzeigen) -> [ReplyTemplate] {
        BuyerReplies.templates(price: price, kind: kind, shipping: ShippingSelection(size: size, included: included),
                               platform: platform, currency: "EUR", locale: de)
    }

    private func text(_ list: [ReplyTemplate], _ reply: BuyerReply) -> String? {
        list.first(where: { $0.reply == reply })?.text
    }

    private var amount: String { Money.format(30, currency: "EUR", locale: de) }

    func testOpenShippingGivesFourTemplatesInFixedOrder() {
        let list = templates()
        XCTAssertEqual(list.map(\.reply), [.available, .price, .shipping, .pickup])
        XCTAssertEqual(Set(list.map(\.id)).count, 4)
        for template in list { XCTAssertFalse(template.text.isEmpty); XCTAssertFalse(template.title.isEmpty) }
    }

    func testPriceIsFilledFromTheChosenPriceOnly() {
        let plain = text(templates(kind: nil), .price)
        XCTAssertEqual(plain, T("reply.price.plain", amount))
        XCTAssertTrue(plain?.contains(amount) ?? false)
        // Ein anderer gewählter Preis erscheint, kein Rest des alten.
        let other = text(templates(price: 45, kind: nil), .price) ?? ""
        XCTAssertTrue(other.contains(Money.format(45, currency: "EUR", locale: de)), other)
        XCTAssertFalse(other.contains(amount), other)
    }

    func testPriceKinds() {
        XCTAssertEqual(text(templates(kind: .fixed), .price), T("reply.price.fixed", amount))
        XCTAssertEqual(text(templates(kind: .negotiable), .price), T("reply.price.negotiable", amount))
    }

    func testWithoutPriceNoNumberIsInvented() {
        for price in [nil, 0.0] as [Double?] {
            let list = templates(price: price, kind: nil)
            XCTAssertEqual(text(list, .price), T("reply.price.none"))
            for template in list { XCTAssertFalse(template.text.contains("€"), template.text) }
        }
    }

    func testGiveawayHasNoAmountAndOwnTexts() {
        // Auch wenn noch ein alter Betrag am Teil hängt: bei „verschenken“ steht keine Zahl im Text.
        let list = templates(price: 30, kind: .giveaway)
        XCTAssertEqual(text(list, .price), T("reply.price.giveaway"))
        XCTAssertEqual(text(list, .available), T("reply.available.giveaway"))
        XCTAssertEqual(list.first(where: { $0.reply == .price })?.title, T("reply.price.title.giveaway"))
        for template in list { XCTAssertFalse(template.text.contains("€"), template.text) }
        XCTAssertNotEqual(text(list, .available), text(templates(kind: nil), .available))
    }

    func testShippingChosenOffersShippingButNoPickup() {
        for size in [ParcelSize.small, .medium, .parcel] {
            let list = templates(size: size)
            XCTAssertEqual(list.map(\.reply), [.available, .price, .shipping], size.rawValue)
            XCTAssertEqual(text(list, .shipping), T("reply.shipping.extra"))
        }
    }

    func testShippingIncludedOnlyWhereThePlatformAllowsIt() {
        XCTAssertEqual(text(templates(size: .small, included: true, platform: .kleinanzeigen), .shipping), T("reply.shipping.included"))
        XCTAssertEqual(text(templates(size: .small, included: true, platform: .ebay), .shipping), T("reply.shipping.included"))
        XCTAssertEqual(text(templates(size: .small, included: true, platform: .vinted), .shipping), T("reply.shipping.extra"),
                       "auf Vinted gibt es kein „Versand inklusive“")
    }

    func testPickupOnlyHasNoShippingTemplate() {
        let list = templates(size: .pickup)
        XCTAssertEqual(list.map(\.reply), [.available, .price, .pickup])
        XCTAssertEqual(text(list, .pickup), T("reply.pickup.only"))
        XCTAssertNil(text(list, .shipping), "kein Versand versprechen, wenn nur Abholung gilt")
    }

    func testShippingNotYetChosenStaysOpen() {
        XCTAssertEqual(BuyerReplies.shippingText(ShippingSelection(), platform: .vinted), T("reply.shipping.open"))
        XCTAssertEqual(BuyerReplies.pickupText(ShippingSelection()), T("reply.pickup.text"))
    }

    func testEveryKeyIsTranslated() {
        let keys = ["reply.card.title", "reply.card.hint", "reply.available.title", "reply.available.text", "reply.available.giveaway",
                    "reply.price.title", "reply.price.title.giveaway", "reply.price.none", "reply.price.giveaway",
                    "reply.shipping.title", "reply.shipping.extra", "reply.shipping.included", "reply.shipping.open",
                    "reply.shipping.none", "reply.pickup.title", "reply.pickup.text", "reply.pickup.only"]
        for key in keys { XCTAssertNotEqual(T(key), key, key) }
        for key in ["reply.price.fixed", "reply.price.negotiable", "reply.price.plain"] {
            XCTAssertNotEqual(T(key, "30 €"), key, key)
        }
    }

    func testAllReplyKindsAreOffered() {
        XCTAssertEqual(BuyerReply.allCases.count, 4)
    }
}
