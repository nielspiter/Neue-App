import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0008 (Bauplan WW-7): Inhalt der Stapel-Zeile der nahen Fassung, ohne Oberfläche geprüft.
/// Foto, Titel, Preis oder „Preis offen“, Stand, nächste Aufgabe; „Als verkauft“ nur für Teile, die online sind.
final class StackRowContentTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func item(price: Double = 0, origin: PriceOrigin, stage: SaleStage = .valued, ready: Bool = false) throws -> ClosetItem {
        let item = ClosetItem(analysis: try demo(), photo: Data([1, 2, 3]), strategy: .fair)
        item.askingPrice = price
        item.priceOrigin = origin.rawValue
        item.stage = stage
        if ready { item.listingReadyAt = .now }
        return item
    }

    private func currency(_ item: ClosetItem) -> String { item.analysis?.price.normalized.currency ?? "EUR" }

    /// Eigener Preis: Zahl steht da; Foto, Titel, Stand und Aufgabe kommen aus denselben Regeln wie die alte Zeile.
    func testOwnPriceShowsAmountAndSameRulesAsList() throws {
        let priced = try item(price: 30, origin: .own, stage: .priced, ready: true)
        let row = StackRowContent(item: priced, showPrice: true)
        XCTAssertEqual(row.id, priced.id)
        XCTAssertEqual(row.photo, Data([1, 2, 3]))
        XCTAssertEqual(row.title, Selling.safeTitle(of: priced))
        XCTAssertEqual(row.price, Money.format(30, currency: currency(priced)))
        XCTAssertFalse(row.priceOpen)
        XCTAssertEqual(row.status, Selling.stackTitle(of: priced, showPrice: true))
        XCTAssertEqual(row.nextTask, Selling.taskTitle(of: priced, showPrice: true))
        XCTAssertNotNil(row.nextTask, "nicht abgeschlossen: genau eine nächste Aufgabe")
        XCTAssertEqual(row.isOpen, Selling.isOpenInStack(priced, showPrice: true))
        XCTAssertFalse(row.canMarkSold, "noch nicht online: kein „Als verkauft“")
    }

    /// Nr. 38: Eine nur geschätzte Zahl steht nie in der Zeile, sondern „Preis offen“; ohne Preis ebenso.
    func testOrientationOrMissingPriceIsOpen() throws {
        let orientation = try item(price: 25, origin: .orientation, stage: .priced)
        let row = StackRowContent(item: orientation, showPrice: true)
        XCTAssertEqual(row.price, T("stack.row.priceOpen"))
        XCTAssertTrue(row.priceOpen)
        XCTAssertFalse(row.price?.contains("25") ?? false)

        let fresh = try item(origin: .own)
        XCTAssertEqual(StackRowContent(item: fresh, showPrice: true).price, T("stack.row.priceOpen"))
        XCTAssertTrue(StackRowContent(item: fresh, showPrice: true).priceOpen)
    }

    /// „Bewusst ohne Preis“ ist nicht offen.
    func testDeliberatelyWithoutPriceIsNotOpen() throws {
        let row = StackRowContent(item: try item(origin: .none, stage: .priced, ready: true), showPrice: true)
        XCTAssertEqual(row.price, T("stack.row.noPrice"))
        XCTAssertFalse(row.priceOpen)
    }

    /// Preisanzeige aus: nirgends ein Preis, auch kein „Preis offen“.
    func testPriceHiddenWhenDisplayOff() throws {
        let row = StackRowContent(item: try item(price: 30, origin: .own, stage: .priced, ready: true), showPrice: false)
        XCTAssertNil(row.price)
        XCTAssertFalse(row.priceOpen)
    }

    /// Online: „Als verkauft eintragen“ ist im Menü; verkauft: Erlös statt Inseratspreis und kein zweites „Als verkauft“.
    func testOnlineCanBeMarkedSoldAndSoldShowsProceeds() throws {
        let online = try item(price: 30, origin: .own, stage: .listed, ready: true)
        let onlineRow = StackRowContent(item: online, showPrice: true)
        XCTAssertTrue(onlineRow.canMarkSold)
        XCTAssertEqual(onlineRow.status, StackStatus.online.title)

        let sold = try item(price: 30, origin: .own, stage: .sold, ready: true)
        sold.soldPrice = 24
        let soldRow = StackRowContent(item: sold, showPrice: true)
        XCTAssertFalse(soldRow.canMarkSold)
        XCTAssertEqual(soldRow.price, Money.format(24, currency: currency(sold)))
        XCTAssertEqual(soldRow.status, StackStatus.sold.title)

        let done = try item(price: 30, origin: .own, stage: .done, ready: true)
        done.soldPrice = 24
        XCTAssertNil(StackRowContent(item: done, showPrice: true).nextTask, "abgeschlossen: keine Aufgabe mehr")
    }

    /// WW-0273 (Stufe A): Der Schalter ist freigegeben, der Stapel zeigt ab Werk die neuen Zeilen (Rückweg: `released = false`).
    func testSwitchOnByDefaultAfterRelease() {
        XCTAssertTrue(NewSurface.released)
    }
}
