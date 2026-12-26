import XCTest
@testable import Handfest

/// Aufmaß: Menge aus Länge × Höhe mit Abzügen, Rechenweg für den Kunden, zählbare Striche an der Skizze.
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

    func testFloorCountsLikeAWall() {
        var floor = SiteMeasurement.example
        floor.mode = .floor
        XCTAssertEqual(floor.quantityMilli, 10_110)
        XCTAssertEqual(floor.mode.unit, .squareMetre)
        XCTAssertEqual(floor.sizes(floor.deductions).count, 1)
    }

    func testSketchTicksStayCountable() {
        XCTAssertEqual(WallSketch.tickStep(6), 1, "ein Strich je 10 cm")
        for tenth in [0.05, 0.2, 0.5, 1, 2, 3.4, 8] as [CGFloat] {
            XCTAssertGreaterThanOrEqual(tenth * CGFloat(WallSketch.tickStep(tenth)), 3.5, "\(tenth)")
        }
    }

    /// Ältere Dateien kennen kein Aufmaß an der Position; mit Aufmaß kommt es unverändert zurück.
    func testLineItemKeepsItsMeasurementAndReadsOldData() throws {
        var item = LineItem(title: "Fliesen", quantityMilli: 10_110, unit: .squareMetre, unitPriceCents: 7_800, measurement: .example)
        let data = try JSONEncoder().encode(item)
        XCTAssertEqual(try JSONDecoder().decode(LineItem.self, from: data), item)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "measurement")
        let old = try JSONDecoder().decode(LineItem.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertNil(old.measurement)
        XCTAssertEqual(old.netCents, item.netCents, "das Aufmaß ändert keinen Betrag")
        XCTAssertNotNil(item.sketch)
        item.quantityMilli = 5_000
        XCTAssertNil(item.sketch, "von Hand geänderte Menge: keine Skizze, die nicht mehr stimmt")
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

    /// Beim Schreiben steht das Aufmaß nur einmal da: in der Zeichnung. Selbst Geschriebenes bleibt.
    func testMeasurementIsNotWrittenTwice() {
        let sketch = SiteMeasurement.example
        XCTAssertTrue(WallPlan.tellsAll(sketch), "Länge, Höhe und beide Maße der Tür stehen in der Zeichnung")
        var item = LineItem(title: "", detail: T("measure.detail", sketch.text), unitPriceCents: 0)
        XCTAssertEqual(item.detailText(without: sketch), "")
        item.detail = "Flur links\n" + T("measure.detail", sketch.text)
        XCTAssertEqual(item.detailText(without: sketch), "Flur links")
        let small = SiteMeasurement(parts: [.init(length: "4,80", height: "2,50"), .init(length: "0,20", height: "0,20", isDeduction: true)])
        XCTAssertFalse(WallPlan.tellsAll(small), "in den kleinen Abzug passt kein Maß: die Zeile bleibt")
    }

    /// Die Zeichnung nutzt die ganze Breite; nur sehr hohe Wände stoßen vorher oben an.
    func testWallPlanFillsTheWidth() throws {
        let plan = WallPlan.Plan(.example, width: 320)
        XCTAssertEqual(try XCTUnwrap(plan.walls.last).maxX, 320, accuracy: 0.01)
        XCTAssertEqual(plan.floor, 320 / 4.8 * 2.5, accuracy: 0.01)
        XCTAssertEqual(plan.heightSpot(0, labelSize: 14), .inside)
        let narrow = SiteMeasurement(parts: [.init(length: "0,50", height: "2,50")])
        XCTAssertEqual(WallPlan.Plan(narrow, width: 320).heightSpot(0, labelSize: 14), .beside)
        XCTAssertEqual(WallPlan.Plan(narrow, width: 320).floor, 170, accuracy: 0.01)
    }

    func testSampleOfferShowsItsMeasurement() throws {
        let items = SampleData.make().documents.filter { $0.kind != .partialInvoice }.flatMap(\.items).filter { $0.unit == .squareMetre }
        XCTAssertFalse(items.isEmpty)
        for item in items {
            let sketch = try XCTUnwrap(item.sketch)
            XCTAssertEqual(item.detail, T("measure.detail", sketch.text))
        }
    }
}

private extension String {
    var unbrokenRemoved: String { replacingOccurrences(of: "\u{00A0}", with: " ") }
}
