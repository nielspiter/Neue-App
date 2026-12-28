import XCTest
@testable import PhotoCore

/// Hilfe-Nummern gelten nur im eigenen Land. Früher sahen Österreich und die Schweiz deutsche, alle übrigen US-Nummern.
final class HelpResourcesTests: XCTestCase {
    private func phones(_ region: String?) -> [String] { HelpResources.eatingDisorder(regionCode: region).compactMap(\.phone) }

    func testEachCountryGetsItsOwnNumbers() {
        XCTAssertEqual(phones("DE"), ["0221 892031", "0800 1110111"])
        XCTAssertEqual(phones("AT"), ["0800 201120", "142"])
        XCTAssertEqual(phones("CH"), ["143"])
        XCTAssertEqual(phones("FR"), ["09 69 325 900"])
        XCTAssertEqual(phones("IT"), ["800 180 969"])
        XCTAssertEqual(phones("BE"), ["106", "107"])
        XCTAssertEqual(phones("PL"), ["116 123"])
        XCTAssertEqual(phones("PT"), ["808 24 24 24"])
        XCTAssertEqual(phones("IE"), ["01 210 7906"])
        XCTAssertEqual(phones("GB"), ["0808 801 0677"])
        XCTAssertEqual(phones("US"), ["+1 888 375 7767", "988"])
    }

    func testCountriesWithoutADocumentedNumberOnlyGetTheDirectory() {
        for region in ["ES", "NL", "CA", "AU", "BR", nil] {
            let list = HelpResources.eatingDisorder(regionCode: region)
            XCTAssertEqual(list.map(\.id), ["directory"], region ?? "ohne Land")
            XCTAssertTrue(list.allSatisfy { $0.phone == nil && $0.url != nil })
        }
    }

    func testNoNumberAppearsInTwoCountriesAndEveryEntryHasAWay() {
        var seen: [String: String] = [:]
        for region in ["DE", "AT", "CH", "FR", "IT", "BE", "PL", "PT", "GB", "IE", "US"] {
            for entry in HelpResources.eatingDisorder(regionCode: region) {
                XCTAssertTrue(entry.phone != nil || entry.url != nil, entry.name)
                XCTAssertFalse(entry.detail.isEmpty || entry.detail.hasPrefix("help."), entry.detail)
                if let phone = entry.phone { XCTAssertNil(seen.updateValue(region, forKey: phone), "\(phone) steht in zwei Ländern") }
            }
        }
    }
}
