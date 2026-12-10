import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0267 (Soll-Video A3): Übersicht mit Zahlen und Werten im neuen Ablauf, Werte nur aus eigenen Angaben.
final class WW0267OverviewValuesTests: XCTestCase {
    func testWerteImNeuenAblauf() {
        XCTAssertTrue(StartNumbers.valuesOn(showPrice: false, newFlow: true))
        XCTAssertTrue(StartNumbers.valuesOn(showPrice: true, newFlow: false))
        XCTAssertFalse(StartNumbers.valuesOn(showPrice: false, newFlow: false), "ab Werk unverändert")
    }

    /// Ein Teil nur mit Orientierung (kein bestätigter Preis) bringt keinen Wert in die Kachel.
    func testNurEigenePreise() {
        let overview = StandOverview.make([
            StandOverview.Entry(best: .none, isSold: false, ownValue: nil, soldPrice: 0),
            StandOverview.Entry(best: .none, isSold: false, ownValue: 30, soldPrice: 0),
        ])
        let tiles = StartNumbers.tiles(overview, currency: "EUR", showValues: true)
        let prepared = tiles.first { $0.id == "prepared" }
        XCTAssertEqual(prepared?.count, "2")
        XCTAssertNotNil(prepared?.value)
        XCTAssertNil(tiles.first { $0.id == "online" }?.value, "leere Kachel ohne Wert")
    }

    private func item(price: Double, origin: PriceOrigin) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: Data([1]), strategy: .fair)
        item.askingPrice = price
        item.priceOrigin = origin.rawValue
        item.stage = .priced
        return item
    }

    /// Echte Teile: ein nur aus der Orientierung übernommener Preis zählt nicht, ein eigener mit seinem Betrag.
    func testEchteTeileNurEigenerPreis() throws {
        let overview = StandOverview.make([try item(price: 25, origin: .orientation), try item(price: 30, origin: .own)],
                                          newSurface: false)
        XCTAssertEqual(overview.prepared.count, 2)
        XCTAssertEqual(overview.prepared.value, 30, accuracy: 0.001)
    }

    /// Zeile im neuen Ablauf ohne Preis-Orientierung: eigener Preis ja, Orientierung nein; ab Werk wie bisher nichts.
    func testZeileWieUebersicht() throws {
        let own = try item(price: 30, origin: .own)
        let guessed = try item(price: 25, origin: .orientation)
        XCTAssertEqual(StackRowContent.priceText(of: own, showPrice: false, currency: "EUR", ownAlways: true).text,
                       Money.format(30, currency: "EUR"))
        XCTAssertNil(StackRowContent.priceText(of: guessed, showPrice: false, currency: "EUR", ownAlways: true).text)
        XCTAssertNil(StackRowContent.priceText(of: own, showPrice: false, currency: "EUR", ownAlways: false).text)
    }

    func testQuelltext() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let stack = try String(contentsOf: app.appendingPathComponent("Sources/Views/StackView.swift"), encoding: .utf8)
        XCTAssertTrue(stack.contains("showValues: StartNumbers.valuesOn(showPrice: showPrice),"))
    }
}
