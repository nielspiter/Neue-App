import XCTest
@testable import PhotoCore

/// Hilfe-Adressen: Jedes Land bekommt eigene Stellen, nie die Nummer eines fremden Landes.
final class HelpResourcesTests: XCTestCase {
    func testEveryLanguageRegionHasLocalHelp() {
        let regions = ["DE", "AT", "CH", "FR", "ES", "IT", "PT", "NL", "PL", "GB", "US"]
        for region in regions {
            let list = HelpResources.eatingDisorder(regionCode: region)
            XCTAssertFalse(list.isEmpty, region)
            XCTAssertEqual(Set(list.map(\.id)).count, list.count, region)
            for entry in list {
                XCTAssertNotNil(entry.url, entry.id)
                XCTAssertFalse(entry.detail.hasPrefix("help."), entry.id)
            }
            if region != "US" { XCTAssertFalse(list.contains { $0.phone == "988" }, region) }
            if region != "DE" { XCTAssertFalse(list.contains { $0.phone == "0800 1110111" }, region) }
        }
    }

    func testUnknownRegionGetsADirectoryWithoutForeignNumber() {
        for region in ["SE", nil] {
            let list = HelpResources.eatingDisorder(regionCode: region)
            XCTAssertEqual(list.map(\.id), ["findahelpline"])
            XCTAssertNil(list.first?.phone)
        }
    }
}
