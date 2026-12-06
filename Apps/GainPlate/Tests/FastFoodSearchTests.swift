import XCTest
@testable import GainPlate

/// Neue Open-Food-Facts-Suche (search.openfoodfacts.org): Adresse und Auslesen der Treffer, ohne Netz.
final class FastFoodSearchTests: XCTestCase {
    func testURLHasCountryFilterAndLanguages() throws {
        let url = try XCTUnwrap(OpenFoodFacts.fastSearchURL(query: " skyr ", region: "DE", language: "de"))
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        XCTAssertEqual(url.host, "search.openfoodfacts.org")
        XCTAssertEqual(items.first { $0.name == "q" }?.value, "skyr countries_tags:\"en:germany\"")
        XCTAssertEqual(items.first { $0.name == "langs" }?.value, "de,en")
        XCTAssertNil(OpenFoodFacts.fastSearchURL(query: "a"))
        let world = try XCTUnwrap(OpenFoodFacts.fastSearchURL(query: "skyr", region: nil))
        XCTAssertEqual(URLComponents(url: world, resolvingAgainstBaseURL: false)?.queryItems?.first { $0.name == "q" }?.value, "skyr")
    }

    func testReadsPlainAndLanguageFields() throws {
        let json = """
        {"hits": [
          {"code": "4000000000001", "product_name": "Skyr Natur", "brands": ["Milsani", "Aldi"],
           "nutriments": {"energy-kcal_100g": 63, "proteins_100g": 11, "carbohydrates_100g": 4, "fat_100g": 0.2},
           "serving_size": "150 g"},
          {"code": "4000000000002", "product_name": {"main": "Haferdrink", "de": "Haferdrink Barista", "en": "Oat drink"},
           "brands": "Oatly", "nutriments": {"energy-kcal_100g": 59, "proteins_100g": 1, "carbohydrates_100g": 6.6, "fat_100g": 3},
           "quantity": "1 l"},
          {"code": "4000000000003", "product_name": "Ohne Kalorien", "nutriments": {}},
          {"code": "4000000000001", "product_name": "Doppelt", "nutriments": {"energy-kcal_100g": 10}}
        ], "count": 4}
        """
        let list = try XCTUnwrap(OpenFoodFacts.parseFastSearchResponse(Data(json.utf8), language: "de"))
        XCTAssertEqual(list.map(\.id), ["4000000000001", "4000000000002"])
        XCTAssertEqual(list[0].brand, "Milsani")
        XCTAssertEqual(list[0].servingGrams, 150)
        XCTAssertEqual(list[1].name, "Haferdrink Barista")
        XCTAssertEqual(list[1].unit, .milliliters)
    }

    func testOtherAnswerIsNotATreffer() {
        XCTAssertNil(OpenFoodFacts.parseFastSearchResponse(Data("{\"error\": \"x\"}".utf8)))
        XCTAssertEqual(OpenFoodFacts.parseFastSearchResponse(Data("{\"hits\": []}".utf8))?.count, 0)
    }

    /// D46: Kennzeichen werden gelesen; vegan Gekennzeichnetes zuerst, ohne Kennzeichen bleibt alles da.
    func testDietOrderUsesLabels() throws {
        let json = """
        {"hits": [
          {"code": "1", "product_name": "Joghurt", "nutriments": {"energy-kcal_100g": 60}},
          {"code": "2", "product_name": "Sojajoghurt", "labels_tags": ["en:vegan", "en:organic"],
           "nutriments": {"energy-kcal_100g": 50}}
        ]}
        """
        let list = try XCTUnwrap(OpenFoodFacts.parseFastSearchResponse(Data(json.utf8), language: "de"))
        XCTAssertEqual(list[1].labels, ["en:vegan", "en:organic"])
        XCTAssertEqual(OpenFoodFacts.dietOrdered(list, diet: "vegan").map(\.id), ["2", "1"])
        XCTAssertEqual(OpenFoodFacts.dietOrdered(list, diet: "vegetarian").map(\.id), ["2", "1"])
        XCTAssertEqual(OpenFoodFacts.dietOrdered(list, diet: nil).map(\.id), ["1", "2"])
        XCTAssertEqual(OpenFoodFacts.dietOrdered(list, diet: "classic").count, 2)
    }
}
