import XCTest
@testable import Wiederwert

/// WW-0182: Lücken der Bewertung 06:21 als Verhalten.
final class WW0182LueckenTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.stage = .priced
        return item
    }

    /// Nr. 1: Der eine Tipp öffnet keine Börse, bei der das Teil schon eingestellt ist.
    func testDirektNieZuSchonEingestellt() {
        let chosen: [Boerse.ID] = [.kleinanzeigen, .vinted]
        // WW-0185: Bei Vinted schon da, nur Kleinanzeigen offen: die eine offene Börse ist die klare Wahl.
        XCTAssertEqual(BoerseDirect.target(chosen: chosen, last: .vinted, alreadyOn: { $0 == .vinted }, surfaceOn: true),
                       .kleinanzeigen, "zuletzt benutzt, aber dort schon da: nie dorthin")
        XCTAssertNil(BoerseDirect.target(chosen: chosen + [.ebay], last: .vinted, alreadyOn: { $0 == .vinted }, surfaceOn: true),
                     "zuletzt benutzt schon da, zwei andere offen: Karte")
        XCTAssertEqual(BoerseDirect.target(chosen: chosen, last: .vinted, alreadyOn: { $0 == .kleinanzeigen }, surfaceOn: true),
                       .vinted)
        XCTAssertNil(BoerseDirect.target(chosen: [.vinted], last: nil, alreadyOn: { _ in true }, surfaceOn: true),
                     "einzige Börse, dort schon da: Karte")
    }

    /// Nr. 2: „Ist online? Ja“ setzt Häkchen und Anzeige bei derselben Börse; Tafel, Karte und Hilfe sagen dasselbe.
    func testOnlineJaSetztHaekchenUndAnzeige() throws {
        let teil = try item()
        BoerseOnline.mark(teil, on: .kleinanzeigen, now: Date(timeIntervalSince1970: 3_000))
        XCTAssertEqual(teil.marketplace, "kleinanzeigen")
        XCTAssertTrue(teil.isListed(on: .kleinanzeigen), "Häkchen (Karte und Einstell-Hilfe)")
        XCTAssertEqual(teil.listing(on: .kleinanzeigen)?.status, .listed, "Anzeige")
        XCTAssertTrue(teil.isAlreadyOn(.kleinanzeigen), "Tafel")
        XCTAssertFalse(teil.isListed(on: .vinted))
    }

    /// Nr. 6: Ansage nennt die Börse und den Rückweg; der Rückweg hat eine eigene Ansage.
    func testAnsagen() {
        XCTAssertTrue(BoerseDirect.announcement("Vinted").contains("Vinted"))
        XCTAssertNotEqual(BoerseDirect.announcement("Vinted"), T("boerse.assist.title", "Vinted"), "nicht nur der Titel")
        XCTAssertNotEqual(T("boerse.assist.otherSaid"), "boerse.assist.otherSaid")
    }
}

/// WW-0185 (Bewertung 09:18 Nr. 2): Ist nur noch eine gewählte Börse offen, öffnet der eine Tipp sie direkt.
final class WW0185DirectTests: XCTestCase {
    func testEineOffeneBoerseIstKlar() {
        XCTAssertEqual(BoerseDirect.target(chosen: [.kleinanzeigen, .vinted, .ebay], last: nil,
                                           alreadyOn: { $0 != .ebay }, surfaceOn: true), .ebay)
        XCTAssertNil(BoerseDirect.target(chosen: [.kleinanzeigen, .vinted], last: nil, alreadyOn: { _ in false }, surfaceOn: true),
                     "zwei offen, keine zuletzt benutzt: Karte")
    }
}
