import XCTest
@testable import Wiederwert

/// WW-0090: eigene Text-Fassung je Marktplatz aus der Auswertung (`listing_variants`). Nur neue Oberfläche; ältere
/// Antworten ohne Fassungen bleiben gleich; die Belegregel wirkt weiter. Reine Rechnung, keine Uhr beteiligt.
final class WW0090ListingVariantsTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testAeltereAntwortOhneFassungen() throws {
        let analysis = try demo()
        XCTAssertNil(analysis.listingVariants)
        XCTAssertEqual(ListingVariants.applied(analysis, for: .kleinanzeigen), analysis)
        let old = Selling.listing(analysis, for: .kleinanzeigen, price: nil, useVariant: false)
        let new = Selling.listing(analysis, for: .kleinanzeigen, price: nil, useVariant: true)
        XCTAssertEqual(old.title, new.title)
        XCTAssertEqual(old.text, new.text)
    }

    func testFassungWirdGelesenUndEingesetzt() throws {
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(try demo())) as! [String: Any]
        json["listing_variants"] = [
            "kleinanzeigen": ["title": "Pullover grün, gemütlich", "description": "Gemütlicher Pullover, abholbereit. Privatverkauf."],
            "vinted": ["title": "", "description": "Lässig geschnitten."],
            "ebay": ["title": "", "description": ""],
        ]
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertEqual(analysis.listingVariants?.count, 3)
        let ka = ListingVariants.applied(analysis, for: .kleinanzeigen)
        XCTAssertEqual(ka.listing.title, "Pullover grün, gemütlich")
        XCTAssertTrue(ka.listing.description.hasPrefix("Gemütlicher Pullover"))
        let vinted = ListingVariants.applied(analysis, for: .vinted)
        XCTAssertEqual(vinted.listing.title, analysis.listing.title, "leerer Titel: wie bisher")
        XCTAssertEqual(vinted.listing.description, "Lässig geschnitten.")
        XCTAssertEqual(ListingVariants.applied(analysis, for: .ebay), analysis, "leere Fassung: unverändert")
        // Im Inserat der neuen Oberfläche steht die Fassung, in der alten nicht.
        let newText = Selling.listing(analysis, for: .kleinanzeigen, price: nil, useVariant: true).text
        let oldText = Selling.listing(analysis, for: .kleinanzeigen, price: nil, useVariant: false).text
        XCTAssertTrue(newText.contains("Gemütlicher Pullover"))
        XCTAssertFalse(oldText.contains("Gemütlicher Pullover"))
    }

    func testBelegregelGiltAuchFuerFassungen() throws {
        var analysis = try demo()
        analysis.item.brand = "Gucci"
        analysis.evidence = FactEvidence(kind: "Form", brand: "", size: "", material: "", model: "")
        analysis.listingVariants = ["ebay": ListingVariant(title: "Gucci Pullover", description: "Original Gucci Pullover. Warm.")]
        let draft = Selling.listing(analysis, for: .ebay, price: nil, useVariant: true)
        XCTAssertFalse(draft.title.localizedCaseInsensitiveContains("gucci"), "unbelegte Marke nie im Titel")
        XCTAssertFalse(draft.text.localizedCaseInsensitiveContains("original gucci"), "unbelegte Marke nie im Text")
    }
}
