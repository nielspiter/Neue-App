import XCTest
@testable import Wiederwert

/// WW-0179: „Inserat weitergeben“ öffnet die Einstell-Hilfe direkt, wenn klar ist, welche Börse gemeint ist.
final class WW0179BoerseDirectTests: XCTestCase {
    func testRegel() {
        XCTAssertEqual(BoerseDirect.target(chosen: [.vinted], last: nil, surfaceOn: true), .vinted, "genau eine gewählt")
        XCTAssertEqual(BoerseDirect.target(chosen: [.vinted], last: .ebay, surfaceOn: true), .vinted, "eine gewählt geht vor")
        XCTAssertEqual(BoerseDirect.target(chosen: [.kleinanzeigen, .vinted, .ebay], last: .ebay, surfaceOn: true), .ebay,
                       "zuletzt benutzt und noch gewählt")
        XCTAssertNil(BoerseDirect.target(chosen: [.kleinanzeigen, .vinted], last: .ebay, surfaceOn: true),
                     "zuletzt benutzte nicht mehr gewählt: Karte wie bisher")
        XCTAssertNil(BoerseDirect.target(chosen: [.kleinanzeigen, .vinted], last: nil, surfaceOn: true), "unbekannt: Karte")
        XCTAssertNil(BoerseDirect.target(chosen: [.vinted], last: .vinted, surfaceOn: false), "alte Oberfläche unverändert")
    }

    func testMerkenUndLoeschen() throws {
        let name = "WW0179BoerseDirectTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        XCTAssertNil(BoerseDirect.last(defaults: defaults))
        BoerseDirect.remember(.kleinanzeigen, defaults: defaults)
        XCTAssertEqual(BoerseDirect.last(defaults: defaults), .kleinanzeigen)
        BoerseSetup.reset(defaults: defaults)
        XCTAssertNil(BoerseDirect.last(defaults: defaults), "„Alle Daten löschen“ vergisst die Börse")
        defaults.removePersistentDomain(forName: name)
    }

    func testAnsageNenntBoerse() {
        XCTAssertTrue(BoerseDirect.announcement("Vinted").contains("Vinted"))
        XCTAssertNotEqual(T("boerse.assist.other"), "boerse.assist.other")
    }
}
