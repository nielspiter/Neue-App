import XCTest
@testable import Wiederwert

/// WW-0116: Kategorie je Börse. Eigener Pfad zuerst; sonst Vorschlag der KI, gekennzeichnet, nie still übernommen.
final class WW0116CategorySuggestionTests: XCTestCase {
    override func setUp() {
        super.setUp()
        PlatformCategory.checkedForTests = true  // WW-0273: Pfad-Regeln wie nach der Prüfung
    }

    override func tearDown() {
        PlatformCategory.checkedForTests = false
        super.tearDown()
    }

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testEbayBekommtDenVorschlagDerKI() throws {
        var analysis = try demo()
        analysis.listingVariants = ["ebay": ListingVariant(title: "", description: "", category: " Kleidung > Damen > Jacken ")]
        let result = try XCTUnwrap(BoerseCategory.path(analysis, confirmed: [], platform: .ebay, surfaceOn: true))
        XCTAssertEqual(result.path, "Kleidung > Damen > Jacken")
        XCTAssertTrue(result.fromAI)
        XCTAssertNil(BoerseCategory.path(analysis, confirmed: [], platform: .ebay, surfaceOn: false), "alte Oberfläche wie bisher")
        XCTAssertNil(BoerseCategory.path(analysis, confirmed: [], platform: nil, surfaceOn: true), "Börse ohne Plattform")
    }

    func testEigenerPfadGehtVorUndKeinRatenBeiKleinanzeigen() throws {
        var analysis = try demo()
        analysis.listingVariants = ["kleinanzeigen": ListingVariant(title: "", description: "", category: "KI > Pfad"),
                                    "vinted": ListingVariant(title: "", description: "", category: "KI > Pfad")]
        for platform in [ListingPlatform.kleinanzeigen, .vinted] {
            let own = PlatformCategory.path(analysis, confirmed: [], platform: platform)
            let result = BoerseCategory.path(analysis, confirmed: [], platform: platform, surfaceOn: true)
            XCTAssertEqual(result?.path, own, "\(platform): nur der eigene Pfad oder „bitte wählen“")
            XCTAssertFalse(result?.fromAI ?? false)
        }
    }

    func testOhneVorschlagSelbstWaehlen() throws {
        var analysis = try demo()
        analysis.listingVariants = ["ebay": ListingVariant(title: "T", description: "D", category: "  ")]
        XCTAssertNil(BoerseCategory.path(analysis, confirmed: [], platform: .ebay, surfaceOn: true))
        analysis.listingVariants = nil
        XCTAssertNil(BoerseCategory.path(analysis, confirmed: [], platform: .ebay, surfaceOn: true))
    }

    func testAeltereAntwortOhneKategorieLesbar() throws {
        let json = Data(#"{"title":"Jacke","description":"Warm."}"#.utf8)
        let variant = try JSONDecoder().decode(ListingVariant.self, from: json)
        XCTAssertNil(variant.category)
    }

    func testGekennzeichnetImAssistenten() {
        let facts = BoerseItemFacts(title: "Jacke", description: "Warm.", conditionGrade: "good", conditionText: "Gut",
                                    categoryPath: "Kleidung > Jacken", price: nil, priceKind: nil, ships: nil, parcel: nil,
                                    categoryFromAI: true)
        let step = BoerseAssistant.steps(for: Boerse.find(.ebay), facts: facts).first { $0.field == .category }
        XCTAssertEqual(step?.source, .aiSuggestion)
        XCTAssertEqual(step?.copies, false, "Kategorie wählt der Verkäufer bei der Börse selbst")
        for lang in ["de", "en"] {
            let path = Bundle.main.path(forResource: lang, ofType: "lproj")!
            XCTAssertNotEqual(Bundle(path: path)!.localizedString(forKey: "boerse.assist.aiCategory", value: "__fehlt__", table: nil),
                              "__fehlt__", lang)
        }
    }
}
