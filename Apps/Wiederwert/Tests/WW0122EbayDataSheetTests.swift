import XCTest
@testable import Wiederwert

/// WW-0122: Abfang für den eBay-Weg (WW-0100): Jedes Feld, das an eBay geht, steht im Datenblatt-Absatz „eBay-Verbindung“;
/// die Postleitzahl und alles andere Lokale gehen nie mit. Attrappen statt Netz; fester Zeitpunkt.
final class WW0122EbayDataSheetTests: XCTestCase {
    private final class RecordingLine: EbaySell.Line {
        var sent: [EbaySell.Request] = []
        private var answers: [(Int, String)] = [(204, ""), (201, #"{"offerId":"O-1"}"#), (200, #"{"listingId":"1"}"#)]
        func send(_ request: EbaySell.Request, token: String) async throws -> (status: Int, body: Data) {
            sent.append(request)
            let (status, body) = answers.isEmpty ? (500, "{}") : answers.removeFirst()
            return (status, Data(body.utf8))
        }
    }

    private final class RecordingUploader: EbayImageUploader {
        var images: [Data] = []
        func hostImage(_ jpeg: Data, token: String) async throws -> String {
            images.append(jpeg)
            return "https://i.ebayimg.example/\(images.count).jpg"
        }
    }

    private func keys(_ value: Any, into set: inout Set<String>) {
        if let dict = value as? [String: Any] {
            for (key, inner) in dict { set.insert(key); keys(inner, into: &set) }
        } else if let list = value as? [Any] {
            list.forEach { keys($0, into: &set) }
        }
    }

    func testNurFelderAusDemDatenblatt() async throws {
        let facts = BoerseItemFacts(title: "Aran-Pullover grün", description: "Klassischer Pullover.", conditionGrade: "very_good",
                                    conditionText: "Sehr gut", categoryPath: "Kleidung > Pullover", brand: "Aran", size: "M",
                                    price: 30, priceKind: .negotiable, ships: true, parcel: "Päckchen S", zip: "10115")
        let line = RecordingLine()
        let uploader = RecordingUploader()
        let outcome = await EbayPublisher.publish(facts: facts, itemID: UUID(), photos: [Data([1]), Data([2])], quantity: 1,
                                                  token: "T", uploader: uploader, line: line)
        guard case .published = outcome else { return XCTFail("\(outcome)") }
        XCTAssertEqual(uploader.images.count, 2, "Fotos des Teils (Media API)")

        var sentKeys: Set<String> = []
        var bodies = ""
        for request in line.sent {
            XCTAssertTrue(request.path.contains("inventory_item") || request.path.contains("offer"), request.path)
            guard let body = request.body else { continue }
            bodies += String(decoding: body, as: UTF8.self)
            keys(try JSONSerialization.jsonObject(with: body), into: &sentKeys)
        }
        // Datenblatt: „Titel, Text, Zustand, belegte Marke/Größe, Preis, Menge und die Fotos dieses Teils“ + Angebotsrahmen.
        let allowed: Set<String> = ["product", "title", "description", "aspects", "Marke", "Größe", "imageUrls", "condition",
                                    "conditionDescription", "availability", "shipToLocationAvailability", "quantity", "sku",
                                    "marketplaceId", "format", "availableQuantity", "categoryId", "listingDescription",
                                    "pricingSummary", "price", "value", "currency"]
        XCTAssertEqual(sentKeys.subtracting(allowed), [], "Feld geht an eBay, steht aber nicht im Datenblatt")
        XCTAssertFalse(bodies.contains("10115"), "keine Postleitzahl")
        XCTAssertFalse(bodies.contains("Päckchen"), "keine Versand-Angabe aus der Einrichtung")
        XCTAssertTrue(bodies.contains("Aran-Pullover"), "Titel geht mit")
    }

    func testDatenblattNenntDieFelder() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("APP.md")
        let app = try String(contentsOf: url, encoding: .utf8)
        let line = try XCTUnwrap(app.split(separator: "\n").first { $0.hasPrefix("eBay-Verbindung") })
        for word in ["Titel", "Text", "Zustand", "Marke", "Preis", "Menge", "Fotos", "keine Postleitzahl"] {
            XCTAssertTrue(line.contains(word), word)
        }
        XCTAssertTrue(app.contains("1 bis 4"), "Fotozeile nennt den Fotostapel")
    }
}
