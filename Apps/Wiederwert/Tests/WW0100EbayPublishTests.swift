import XCTest
@testable import Wiederwert

/// WW-0100: Bei eBay veröffentlichen – Ablauf gegen Attrappen (ungeprüft bis Sandbox). Fester Zeitpunkt, kein Netz.
final class WW0100EbayPublishTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_796_644_800)
    private let itemID = UUID(uuidString: "12345678-ABCD-4EF0-8123-456789ABCDEF")!

    private final class FakeLine: EbaySell.Line {
        var answers: [(Int, String)]
        var sent: [EbaySell.Request] = []
        init(_ answers: [(Int, String)]) { self.answers = answers }
        func send(_ request: EbaySell.Request, token: String) async throws -> (status: Int, body: Data) {
            sent.append(request)
            let (status, body) = answers.isEmpty ? (500, "{}") : answers.removeFirst()
            return (status, Data(body.utf8))
        }
    }

    private final class FakeUploader: EbayImageUploader {
        var fails = false
        var count = 0
        func hostImage(_ jpeg: Data, token: String) async throws -> String {
            if fails { throw URLError(.badServerResponse) }
            count += 1
            return "https://i.ebayimg.example/\(count).jpg"
        }
    }

    private struct FakeExchange: EbayConnect.Exchange {
        var isAvailable: Bool { true }
        func token(for code: String, now: Date) async throws -> EbayConnect.Token { throw EbayConnect.NoExchange.Unavailable() }
        func refreshed(_ token: EbayConnect.Token, now: Date) async throws -> EbayConnect.Token {
            var copy = token
            copy.accessToken = "neu"
            copy.accessExpires = now.addingTimeInterval(7200)
            return copy
        }
    }

    private func facts(price: Double? = 30) -> BoerseItemFacts {
        BoerseItemFacts(title: "Aran-Pullover grün", description: "Klassischer Pullover.", conditionGrade: "very_good",
                        conditionText: "Sehr gut", categoryPath: nil, price: price)
    }

    func testVeroeffentlichenMitFotos() async throws {
        let uploader = FakeUploader()
        let line = FakeLine([(204, ""), (201, #"{"offerId":"O-1"}"#), (200, #"{"listingId":"110022"}"#)])
        let outcome = await EbayPublisher.publish(facts: facts(), itemID: itemID, photos: [Data([1]), Data([2])], quantity: 1,
                                                  token: "T", uploader: uploader, line: line)
        XCTAssertEqual(outcome, .published(listingID: "110022", url: try XCTUnwrap(URL(string: "https://www.ebay.de/itm/110022"))))
        XCTAssertEqual(uploader.count, 2)
        let body = try XCTUnwrap(line.sent.first?.body.flatMap { String(data: $0, encoding: .utf8) })
        XCTAssertTrue(body.contains("i.ebayimg.example"), "Bild-Adressen im Inventory Item")
    }

    func testOhneZeichenPreisOderFotoNichts() async {
        let line = FakeLine([])
        let uploader = FakeUploader()
        let a = await EbayPublisher.publish(facts: facts(), itemID: itemID, photos: [], quantity: 1, token: nil, uploader: uploader, line: line)
        XCTAssertEqual(a, .notConnected)
        let b = await EbayPublisher.publish(facts: facts(price: nil), itemID: itemID, photos: [], quantity: 1, token: "T", uploader: uploader, line: line)
        XCTAssertEqual(b, .needsPrice)
        uploader.fails = true
        let c = await EbayPublisher.publish(facts: facts(), itemID: itemID, photos: [Data([1])], quantity: 1, token: "T", uploader: uploader, line: line)
        XCTAssertEqual(c, .photoFailed)
        XCTAssertTrue(line.sent.isEmpty, "ohne Zeichen, Preis oder Fotos wird nichts angelegt")
    }

    func testZeichenErneuernUndAbgelaufen() async {
        let expiredAccess = EbayConnect.Token(accessToken: "alt", accessExpires: now.addingTimeInterval(-10),
                                              refreshToken: "R", refreshExpires: now.addingTimeInterval(86_400))
        var saved: EbayConnect.Token?
        let fresh = await EbayPublisher.accessToken(expiredAccess, now: now, exchange: FakeExchange()) { saved = $0 }
        XCTAssertEqual(fresh, "neu")
        XCTAssertEqual(saved?.refreshToken, "R", "Erneuerungs-Zeichen bleibt")
        let gone = EbayConnect.Token(accessToken: "x", accessExpires: now, refreshToken: "R", refreshExpires: now.addingTimeInterval(-1))
        let none = await EbayPublisher.accessToken(gone, now: now, exchange: FakeExchange()) { _ in }
        XCTAssertNil(none, "Verbindung abgelaufen: neu verbinden")
    }

    func testErgebnisAmTeil() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        EbayPublisher.record(.published(listingID: "110022", url: try XCTUnwrap(URL(string: "https://www.ebay.de/itm/110022"))),
                             on: item, now: now)
        XCTAssertTrue(item.isListed(on: .ebay))
        XCTAssertEqual(item.listing(on: .ebay)?.externalID, "110022")
        XCTAssertEqual(item.listing(on: .ebay)?.updatedAt, now)
        let other = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        EbayPublisher.record(.photoFailed, on: other, now: now)
        XCTAssertFalse(other.isListed(on: .ebay))
    }

    func testMehrteiligesFotoOhneNutzerDateiname() {
        let body = String(decoding: EbayHTTPLine.multipart(Data([0xFF, 0xD8]), boundary: "B"), as: UTF8.self)
        XCTAssertTrue(body.contains("name=\"image\"; filename=\"foto.jpg\""))
        XCTAssertEqual(EbayHTTPLine.imageURL(from: Data(#"{"imageUrl":"https://i.ebayimg.example/1.jpg"}"#.utf8)),
                       "https://i.ebayimg.example/1.jpg")
        XCTAssertNil(EbayHTTPLine.imageURL(from: Data("{}".utf8)))
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["ebay.publish.button", "ebay.publish.done", "ebay.publish.failed", "ebay.publish.photoFailed"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
