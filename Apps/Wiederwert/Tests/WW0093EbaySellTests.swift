import XCTest
@testable import Wiederwert

/// WW-0093: eBay-Bausteine (Vorarbeit zu WW-0081). Attrappe statt Leitung, nichts geht ins Netz. Fester Inhalt, keine Uhr.
final class WW0093EbaySellTests: XCTestCase {
    private final class FakeLine: EbaySell.Line {
        var sent: [EbaySell.Request] = []
        var answers: [(Int, String)]
        init(_ answers: [(Int, String)]) { self.answers = answers }
        func send(_ request: EbaySell.Request, token: String) async throws -> (status: Int, body: Data) {
            sent.append(request)
            let (status, body) = answers.isEmpty ? (500, "{}") : answers.removeFirst()
            return (status, Data(body.utf8))
        }
    }

    private let itemID = UUID(uuidString: "12345678-ABCD-4EF0-8123-456789ABCDEF")!

    private func facts(price: Double? = 30, brand: String = "Lindholm Strick", size: String = "M") -> BoerseItemFacts {
        BoerseItemFacts(title: "Aran-Pullover grün mit Zopfmuster", description: "Klassischer Aran-Pullover.\nZustand: Sehr gut",
                        conditionGrade: "very_good", conditionText: "Sehr gut", categoryPath: nil, brand: brand, size: size,
                        price: price, priceKind: .negotiable, ships: true, parcel: "Päckchen S", zip: "10115")
    }

    func testSkuFestJeTeil() {
        let sku = EbaySell.sku(for: itemID)
        XCTAssertEqual(sku, "WW12345678ABCD4EF08123456789ABCDEF")
        XCTAssertLessThanOrEqual(sku.count, 50)
        XCTAssertEqual(EbaySell.sku(for: itemID), sku, "gleiches Teil, gleiche Nummer: kein zweites Angebot")
    }

    func testZustandsTabelleUnbelegtMarkiert() {
        XCTAssertEqual(EbaySell.condition(grade: "new_with_tags"), "NEW")
        XCTAssertEqual(EbaySell.condition(grade: "good"), "USED_EXCELLENT")
        XCTAssertNil(EbaySell.condition(grade: "poor"), "keine sichere Entsprechung: Nutzer wählt")
        XCTAssertTrue(EbaySell.unverified.contains("conditionValues"))
    }

    func testInhaltNurBelegteMerkmale() throws {
        let item = EbaySell.inventoryItem(facts: facts(brand: "", size: "M"), quantity: 0, imageURLs: [])
        XCTAssertEqual(item.product.aspects, ["Größe": ["M"]], "leere Marke geht nicht mit")
        XCTAssertEqual(item.availability.shipToLocationAvailability.quantity, 1, "mindestens 1")
        XCTAssertEqual(item.condition, "PRE_OWNED_EXCELLENT")
        let long = BoerseItemFacts(title: String(repeating: "A", count: 100), description: "", conditionGrade: "good",
                                   conditionText: "Gut", categoryPath: nil)
        XCTAssertEqual(EbaySell.inventoryItem(facts: long, quantity: 1, imageURLs: []).product.title.count, 80)
    }

    func testAngebotNurMitPreis() throws {
        XCTAssertNil(EbaySell.offer(sku: "X", facts: facts(price: nil), quantity: 1, categoryID: nil))
        let offer = try XCTUnwrap(EbaySell.offer(sku: "X", facts: facts(price: 12.5), quantity: 2, categoryID: "11484"))
        XCTAssertEqual(offer.pricingSummary.price, EbaySell.Price(value: "12.50", currency: "EUR"))
        XCTAssertEqual(offer.marketplaceId, "EBAY_DE")
        XCTAssertEqual(offer.format, "FIXED_PRICE")
        XCTAssertEqual(offer.availableQuantity, 2)
    }

    func testOhneVerbindungEhrlichNichtVerfuegbar() async {
        let line = FakeLine([])
        let noToken = await EbaySell.publish(facts: facts(), itemID: itemID, token: nil, line: line)
        XCTAssertEqual(noToken, .notAvailable)
        let noLine = await EbaySell.publish(facts: facts(), itemID: itemID, token: "abc", line: nil)
        XCTAssertEqual(noLine, .notAvailable)
        XCTAssertTrue(line.sent.isEmpty, "nichts gesendet")
        let noPrice = await EbaySell.publish(facts: facts(price: nil), itemID: itemID, token: "abc", line: line)
        XCTAssertEqual(noPrice, .needsPrice)
        XCTAssertTrue(line.sent.isEmpty)
    }

    func testAblaufAnlegenAngebotVeroeffentlichen() async throws {
        let line = FakeLine([(204, ""), (201, #"{"offerId":"O-1"}"#), (200, #"{"listingId":"L-9"}"#)])
        let outcome = await EbaySell.publish(facts: facts(), itemID: itemID, token: "abc", line: line)
        XCTAssertEqual(outcome, .published(offerID: "O-1", listingID: "L-9"))
        XCTAssertEqual(line.sent.map(\.method), ["PUT", "POST", "POST"])
        XCTAssertEqual(line.sent[0].path, "/sell/inventory/v1/inventory_item/" + EbaySell.sku(for: itemID))
        XCTAssertEqual(line.sent[2].path, "/sell/inventory/v1/offer/O-1/publish")
        XCTAssertEqual(line.sent[0].headers["Content-Language"], "de-DE")
        let body = try XCTUnwrap(line.sent[1].body.flatMap { String(data: $0, encoding: .utf8) })
        XCTAssertTrue(body.contains(#""value":"30.00""#))
        XCTAssertFalse(body.contains("10115"), "keine Postleitzahl im Angebot")
    }

    func testFehlerNenntDenSchritt() async {
        let failedOffer = FakeLine([(204, ""), (400, #"{"errors":[]}"#)])
        let first = await EbaySell.publish(facts: facts(), itemID: itemID, token: "abc", line: failedOffer)
        XCTAssertEqual(first, .failed(.offer, status: 400))
        let failedPut = FakeLine([(403, "")])
        let second = await EbaySell.publish(facts: facts(), itemID: itemID, token: "abc", line: failedPut)
        XCTAssertEqual(second, .failed(.inventoryItem, status: 403))
        XCTAssertEqual(failedPut.sent.count, 1, "nach dem Fehler nichts mehr gesendet")
    }
}
