import XCTest
import PhotoCore
@testable import Wiederwert

/// DA-Z2-0012: Menge je Teil (Stapel-Summe, Verkauf je Stück) und Maße im Inserat (nur vom Verkäufer eingetragen).
final class QuantityMeasureTests: XCTestCase {
    private func item(price: Double = 20, stage: SaleStage = .listed) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        item.askingPrice = price
        item.priceOrigin = PriceOrigin.own.rawValue
        item.stage = stage
        return item
    }

    // MARK: Menge

    func testNewAndOlderItemsHaveQuantityOneAndNoDimensions() throws {
        let item = try item()
        XCTAssertEqual(item.quantity, 1)
        XCTAssertEqual(item.lengthCm, 0)
        XCTAssertEqual(item.widthCm, 0)
        XCTAssertEqual(item.heightCm, 0)
        XCTAssertNil(ItemDimensions.line(of: item))
        XCTAssertEqual(ItemQuantity.units(of: item, newSurface: true), 1)
    }

    func testQuantityIsClamped() throws {
        let item = try item()
        ItemQuantity.setQuantity(0, on: item); XCTAssertEqual(item.quantity, 1)
        ItemQuantity.setQuantity(500, on: item); XCTAssertEqual(item.quantity, ItemQuantity.maxQuantity)
        item.quantity = -4
        XCTAssertEqual(ItemQuantity.units(of: item, newSurface: true), 1)
    }

    func testSumCountsQuantityOnlyWithNewSurface() throws {
        let three = try item(price: 20)
        three.quantity = 3
        let one = try item(price: 10)
        let sold = try item(price: 99, stage: .sold)
        sold.quantity = 5
        XCTAssertEqual(Selling.confirmedListingSum([three, one, sold], newSurface: true), 70, accuracy: 0.001)
        XCTAssertEqual(Selling.confirmedListingSum([three, one, sold], newSurface: false), 30, accuracy: 0.001, "alte Oberfläche unverändert")
        XCTAssertEqual(Selling.summary(of: [three, one, sold], newSurface: true).openValue, 70, accuracy: 0.001)
        XCTAssertEqual(Selling.summary(of: [three, one, sold], newSurface: false).openValue, 30, accuracy: 0.001)
    }

    func testSellingOneOfThreeKeepsTheRestOnline() throws {
        let item = try item(price: 20)
        item.quantity = 3
        item.lengthCm = 60
        let sold = try XCTUnwrap(ItemQuantity.splitSold(from: item, price: 18, newSurface: true))
        XCTAssertEqual(item.quantity, 2)
        XCTAssertEqual(item.stage, .listed, "Rest bleibt online")
        XCTAssertEqual(item.soldPrice, 0)
        XCTAssertEqual(sold.quantity, 1)
        XCTAssertEqual(sold.stage, .sold)
        XCTAssertEqual(sold.soldPrice, 18)
        XCTAssertNotNil(sold.soldAt)
        XCTAssertNotEqual(sold.id, item.id)
        XCTAssertEqual(sold.lengthCm, 60)
        XCTAssertEqual(sold.analysisData, item.analysisData)
        XCTAssertEqual(Selling.summary(of: [item, sold], newSurface: true).earned, 18, accuracy: 0.001)
        XCTAssertEqual(Selling.summary(of: [item, sold], newSurface: true).soldCount, 1)
        // Zweites und drittes Stück: zuletzt wird das ganze Teil wie bisher verkauft.
        XCTAssertNotNil(ItemQuantity.splitSold(from: item, price: 17, newSurface: true))
        XCTAssertEqual(item.quantity, 1)
        XCTAssertNil(ItemQuantity.splitSold(from: item, price: 17, newSurface: true))
    }

    func testNoSplitWithOldSurfaceOrSingleOrSoldItem() throws {
        let many = try item()
        many.quantity = 3
        XCTAssertNil(ItemQuantity.splitSold(from: many, price: 5, newSurface: false))
        XCTAssertEqual(many.quantity, 3)
        XCTAssertNil(ItemQuantity.splitSold(from: try item(), price: 5, newSurface: true))
        let done = try item(stage: .sold)
        done.quantity = 3
        XCTAssertNil(ItemQuantity.splitSold(from: done, price: 5, newSurface: true))
    }

    // MARK: Maße

    func testParseAcceptsCommaAndRejectsNonsense() {
        XCTAssertEqual(ItemDimensions.parse("60"), 60)
        XCTAssertEqual(ItemDimensions.parse(" 12,5 "), 12.5)
        XCTAssertEqual(ItemDimensions.parse("12.54"), 12.5)
        XCTAssertEqual(ItemDimensions.parse(""), 0)
        XCTAssertEqual(ItemDimensions.parse("abc"), 0)
        XCTAssertEqual(ItemDimensions.parse("-3"), 0)
        XCTAssertEqual(ItemDimensions.parse("0"), 0)
        XCTAssertEqual(ItemDimensions.parse("99999"), 0)
    }

    func testDimensionsAppearInListingOnlyWhenEnteredAndNewSurface() throws {
        let item = try item()
        let plain = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: true))
        XCTAssertFalse(plain.text.contains(T("listing.f.dims", "")), "ohne Eingabe keine Maße, nichts geschätzt")
        ItemDimensions.apply(length: "60", width: "40", height: "", to: item)
        XCTAssertEqual(item.heightCm, 0)
        let line = try XCTUnwrap(ItemDimensions.line(of: item))
        XCTAssertTrue(line.contains("60") && line.contains("40"))
        let on = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: true))
        XCTAssertTrue(on.text.contains(line))
        let off = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: false))
        XCTAssertFalse(off.text.contains(line), "alte Oberfläche: Übergabe unverändert")
        let untouched = try XCTUnwrap(Selling.handoverPayload(for: try self.item(), platform: .kleinanzeigen, newSurface: false))
        XCTAssertEqual(off.text, untouched.text)
    }

    func testClearingAFieldRemovesTheDimension() throws {
        let item = try item()
        ItemDimensions.apply(length: "60", width: "40", height: "10", to: item)
        ItemDimensions.apply(length: "60", width: "", height: "", to: item)
        XCTAssertEqual(item.widthCm, 0)
        XCTAssertEqual(item.heightCm, 0)
        XCTAssertEqual(ItemDimensions.fieldText(item.widthCm), "")
        XCTAssertFalse(try XCTUnwrap(ItemDimensions.line(of: item)).contains(T("dims.width", "40")))
    }
}
