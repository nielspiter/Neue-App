import XCTest
@testable import Handfest

/// Aufmaß und Maßband: Menge aus Länge × Höhe mit Abzügen, Rechenweg für den Kunden, lesbare Zahlen auf dem Band.
@MainActor
final class AufmassTests: XCTestCase {
    private typealias Part = SiteMeasurement.Part

    func testWallGivesSquareMetres() {
        var wall = SiteMeasurement()
        XCTAssertNil(wall.quantityMilli, "ohne Maße keine Menge")
        wall.parts = [Part(length: "4,80", height: "2,50")]
        XCTAssertEqual(wall.quantityMilli, 12_000)
        XCTAssertEqual(wall.text.unbrokenRemoved, "4,80 × 2,50 m")
        XCTAssertEqual(wall.mode.unit, .squareMetre)
    }

    func testDeductionsAreSubtracted() {
        var wall = SiteMeasurement()
        wall.parts = [Part(length: "4,80", height: "2,50"), Part(length: "0,90", height: "2,10", isDeduction: true)]
        XCTAssertEqual(wall.quantityMilli, 10_110)
        XCTAssertEqual(wall.text.unbrokenRemoved, "4,80 × 2,50 m − 0,90 × 2,10 m")
        wall.parts[1] = Part(length: "9", height: "9", isDeduction: true)
        XCTAssertNil(wall.quantityMilli, "mehr Abzug als Wand ist ein Tippfehler")
    }

    func testHalfEnteredPartGivesNoQuantity() {
        var wall = SiteMeasurement()
        wall.parts = [Part(length: "4,80", height: "2,50"), Part(length: "3")]
        XCTAssertNil(wall.quantityMilli, "eine halbe Eingabe wird nicht still weggelassen")
        wall.parts[1] = Part()
        XCTAssertEqual(wall.quantityMilli, 12_000, "eine leere Zeile stört nicht")
    }

    func testLengthsAreAddedUp() {
        var strip = SiteMeasurement()
        strip.mode = .length
        strip.parts = [Part(length: "4,80"), Part(length: "2,5"), Part(length: "0,90", isDeduction: true)]
        XCTAssertEqual(strip.quantityMilli, 6_400)
        XCTAssertEqual(strip.mode.unit, .metre)
        XCTAssertEqual(strip.text.unbrokenRemoved, "4,80 m + 2,50 m − 0,90 m")
    }

    func testTapeNumbersHaveRoom() {
        for total in [1_250, 38_650, 247_310, 1_996_425, 912_345_678] {
            let step = TapeScale.step(total: total, width: 360, minGap: 60)
            XCTAssertGreaterThanOrEqual(360 * CGFloat(step) / CGFloat(total), 59.9, "\(total)")
        }
        XCTAssertEqual(TapeScale.step(total: 0, width: 360, minGap: 60), 100)
        XCTAssertTrue(TapeScale.hasRoom(at: 100, textWidth: 30, edges: [0, 160]))
        XCTAssertFalse(TapeScale.hasRoom(at: 150, textWidth: 30, edges: [0, 160]), "keine Zahl quer über zwei Farben")
    }

    func testCountTapeChangesColourAfterLastFreeDocument() {
        let boundary = CountTape.boundary(free: NewDocument.freeDocuments)
        XCTAssertGreaterThan(boundary, CountTape.start + 3 * CountTape.unit)
        XCTAssertLessThan(boundary, CountTape.start + 4 * CountTape.unit)
    }

    func testOffersAreGroupedByWhoseTurnItIs() {
        XCTAssertEqual(OfferListView.group(status: .accepted, isBilled: false), .accepted)
        XCTAssertEqual(OfferListView.group(status: .accepted, isBilled: true), .done)
        XCTAssertEqual(OfferListView.group(status: .sent, isBilled: false), .waiting)
        XCTAssertEqual(OfferListView.group(status: .draft, isBilled: false), .drafts)
        XCTAssertEqual(OfferListView.group(status: .declined, isBilled: false), .done)
    }

    func testCustomerSumsCountOnlyInvoices() throws {
        let store = BillingStore(fileURL: nil)
        store.replaceAll(with: SampleData.make())
        let all = CustomerSums(store.data.documents, store: store)
        let summary = store.openSummary()
        XCTAssertEqual(all.open, summary.open)
        XCTAssertEqual(all.overdue, summary.overdue)
        XCTAssertGreaterThan(all.overdue, 0)
    }

    func testSampleOfferShowsItsMeasurement() throws {
        XCTAssertEqual(SampleData.wall.quantityMilli, 12_000)
        let tiles = try XCTUnwrap(SampleData.make().documents.flatMap(\.items).first { $0.unit == .squareMetre })
        XCTAssertEqual(tiles.detail, T("measure.detail", SampleData.wall.text))
    }
}

private extension String {
    var unbrokenRemoved: String { replacingOccurrences(of: "\u{00A0}", with: " ") }
}
