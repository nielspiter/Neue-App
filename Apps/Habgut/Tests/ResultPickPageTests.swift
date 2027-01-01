import CoreGraphics
import XCTest
import PhotoCore
@testable import Habgut

/// Ergebnis nach dem Foto in der neuen Gestaltung: Summe, Raster und Platz für das Foto.
@MainActor
final class ResultPickPageTests: XCTestCase {
    private func demo() throws -> InventoryAnalysis { try XCTUnwrap(DemoInventory.analysis()) }

    // MARK: Summe

    func testSumAddsOnlyWhatIsSelected() throws {
        let items: [DetectedItem] = try demo().items
        let some = ResultSum(items, selected: [0, 2])
        XCTAssertEqual(some.range, ValueRange(low: 1_060, high: 1_680))
        XCTAssertEqual(some.number, ValueRange(low: 1_060, high: 1_680).headline(approximate: false))
        XCTAssertEqual(ResultSum(items, selected: Set(items.indices)).range, ValueRange(low: 2_540, high: 4_360))
    }

    func testNothingSelectedNeverShowsZero() throws {
        var items: [DetectedItem] = try demo().items
        XCTAssertNil(ResultSum(items, selected: []).number)
        items[0].newValueLow = 0
        items[0].newValueHigh = 0
        let worthless = ResultSum(items, selected: [0])
        XCTAssertNil(worthless.number, "ohne Wert keine erfundene Zahl")
        XCTAssertEqual(worthless.withoutValue, 1)
        XCTAssertEqual(ResultSum(items, selected: [0, 1]).withoutValue, 1)
    }

    func testCountIsCalledAboutUntilConfirmed() throws {
        let books: DetectedItem = try demo().items[3]
        XCTAssertEqual(books.fullTitle(isCountConfirmed: false), T("qty.about", "60", books.name))
        XCTAssertEqual(books.fullTitle(isCountConfirmed: true), "60 × \(books.name)")
        XCTAssertNotNil(books.checkQuestion(countConfirmed: false))
    }

    // MARK: Raster

    func testEveryItemHasExactlyOneCell() {
        for count in [1, 2, 7, 25] {
            for columns in [1, 2] {
                let rows: [[Int]] = ResultGrid.rows(Array(0..<count), columns: columns)
                XCTAssertEqual(rows.flatMap { $0 }, Array(0..<count))
                XCTAssertTrue(rows.allSatisfy { $0.count <= columns })
            }
        }
        XCTAssertEqual(ResultGrid.rows([], columns: 2), [])
    }

    func testLongWordsGetAWholeRow() {
        XCTAssertTrue(ResultGrid.fitsTwo(["Sofa", "2 × Bücherregal"], points: 15, width: 375))
        XCTAssertFalse(ResultGrid.fitsTwo(["Sofa", "Geschirrspülmaschinenbesteckkorb"], points: 15, width: 420))
    }

    // MARK: Foto

    func testPhotoLeavesRoomForWholeRows() {
        let rows: [CGFloat] = [64, 102, 58, 58]
        XCTAssertEqual(ResultFold.height(room: 520, rows: rows, least: 180, most: 320), 238, accuracy: 0.01, "alle Zeilen passen")
        XCTAssertEqual(ResultFold.height(room: 380, rows: rows, least: 172, most: 300), 214, accuracy: 0.01, "zwei ganze Zeilen")
        XCTAssertEqual(ResultFold.height(room: 900, rows: rows, least: 180, most: 320), 320, accuracy: 0.01)
        XCTAssertEqual(ResultFold.height(room: 100, rows: rows, least: 180, most: 320), 180, accuracy: 0.01)
    }

    /// Der Ausschnitt füllt die Fläche immer ganz, und auf dem Beispielfoto bleibt auch ganz flach jede Nummer im Bild.
    func testNoNumberIsCutOff() throws {
        let items: [DetectedItem] = try demo().items
        let spots: [CGPoint] = items.compactMap { entry in
            guard let x = entry.spotX, let y = entry.spotY else { return nil }
            return CGPoint(x: CGFloat(x) / 1000, y: CGFloat(y) / 1000)
        }
        XCTAssertEqual(spots.count, items.count)
        for image in [CGSize(width: 1_600, height: 1_280), CGSize(width: 1_200, height: 1_600)] {
            let shape = ResultFold.Shape(image: image, spots: spots)
            for width in [375, 393, 440] as [CGFloat] {
                let least: CGFloat = ResultFold.least([shape], width: width)
                for height in [least, width * 0.82] {
                    let area = CGSize(width: width, height: height)
                    let drawn: CGRect = ResultFold.drawn(shape, in: area)
                    XCTAssertTrue(drawn.insetBy(dx: -0.5, dy: -0.5).contains(CGRect(origin: .zero, size: area)))
                    // Hohe Fotos zeigen in der flachsten Fassung nur die Mitte; im Raster stehen immer alle Sachen.
                    guard image.width > image.height else { continue }
                    for spot in spots {
                        let y: CGFloat = drawn.minY + spot.y * drawn.height
                        XCTAssertGreaterThanOrEqual(y, 0)
                        XCTAssertLessThanOrEqual(y, height)
                    }
                }
            }
        }
        XCTAssertEqual(ResultFold.drawn(ResultFold.Shape(image: .zero, spots: []), in: CGSize(width: 10, height: 10)), .zero)
    }

    // MARK: Beispiele für die Bildschirmfotos

    func testShotVariants() throws {
        let found: InventoryAnalysis = try demo()
        XCTAssertEqual(ResultPick(found.items).selected, [0, 2])
        XCTAssertTrue(ResultPick(ScreenshotSupport.varied(found, as: "open").items).selected.isEmpty)
        XCTAssertEqual(ScreenshotSupport.varied(found, as: "one").items.count, 1)
        XCTAssertEqual(ScreenshotSupport.varied(found, as: "many").items.count, 25)
        let photos: [DetectedItem] = ScreenshotSupport.varied(found, as: "photos").items
        XCTAssertEqual(ResultPick.findTwins(photos, listed: [], photos: 2)[7], .suggested(0))
        XCTAssertEqual(ScreenshotSupport.varied(found, as: "sonst"), found)
    }
}
