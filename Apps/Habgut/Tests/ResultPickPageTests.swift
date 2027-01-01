import CoreGraphics
import SwiftUI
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
        XCTAssertEqual(ResultGrid.nameLines(["Sofa", "Bücherregal"], points: 15, width: 375), 1)
        XCTAssertEqual(ResultGrid.nameLines(["Sofa", "2\u{00A0}× Bücherregal"], points: 15, width: 375), 1, "mit Anzahl auch auf dem SE eine Zeile")
        XCTAssertEqual(ResultGrid.nameLines(["Sofa", "Sessel mit hoher Lehne"], points: 15, width: 375), 2)
        XCTAssertNil(ResultGrid.nameLines(["Sofa", "Geschirrspülmaschinenbesteckkorb"], points: 15, width: 420))
    }

    /// Sieben Sachen passen auf dem Air, sechs auf dem SE unter das Foto (gemessene Höhe zwischen Kopf und Fußhinweis).
    func testFirstScreenShowsTheItems() throws {
        let spots: [CGPoint] = try demo().items.compactMap { entry in
            guard let x = entry.spotX, let y = entry.spotY else { return nil }
            return CGPoint(x: CGFloat(x) / 1000, y: CGFloat(y) / 1000)
        }
        let shape = ResultFold.Shape(image: CGSize(width: 1_600, height: 1_280), spots: spots)
        for (width, room, count) in [(420, 550, 4), (375, 368, 3)] as [(CGFloat, CGFloat, Int)] {
            let plan = ResultGrid.Plan(columns: 2, nameLines: 1, hasLine: true, width: width, typeSize: .large)
            XCTAssertGreaterThanOrEqual(plan.height, 66, "44 Punkt für die Rückfrage, darüber der Name")
            XCTAssertGreaterThanOrEqual(plan.capsule, 22)
            let rows: [CGFloat] = (0..<4).map { plan.height + ($0 == 0 ? 6 : 4) }
            let least: CGFloat = ResultFold.least([shape], width: width)
            let photo: CGFloat = ResultFold.height(room: room, rows: rows, least: least, most: ResultFold.most(width: width))
            XCTAssertGreaterThanOrEqual(photo, least)
            XCTAssertLessThanOrEqual(photo + rows.prefix(count).reduce(0, +), room + 0.5)
        }
    }

    func testQuestionNamesTheSizeItAsksAbout() throws {
        let items: [DetectedItem] = try demo().items
        XCTAssertEqual(items[3].concreteQuestion(countConfirmed: false), T("ask.count"), "die Zahl steht vor dem Namen")
        // Im Beispiel steht vor „cm“ ein geschütztes Leerzeichen, damit Zahl und Einheit zusammenbleiben. Es bleibt auch in der Frage.
        let size: String = try XCTUnwrap(items[6].sizeInName)
        XCTAssertEqual(size.replacingOccurrences(of: "\u{00A0}", with: " "), "160 × 230 cm")
        XCTAssertEqual(items[6].concreteQuestion(countConfirmed: false), T("ask.size.n", size))
        XCTAssertNil(items[0].concreteQuestion(countConfirmed: false))
        XCTAssertNil(items[1].sizeInName, "Zoll ist keine Kantenlänge")
        var odd: DetectedItem = items[6]
        odd.name = "2 x Kissen"
        XCTAssertNil(odd.sizeInName)
        XCTAssertEqual(odd.concreteQuestion(countConfirmed: false), T("ask.size"), "ohne Maß die einfache Frage")
    }

    /// Rückfrage und Haken-Kreis haben je 44 Punkt und überschneiden sich nicht.
    func testAskZoneLeavesRoomForTheCheck() {
        let zone: Path = ResultAskZone(cut: 22).path(in: CGRect(x: 0, y: 0, width: 130, height: 44))
        XCTAssertTrue(zone.contains(CGPoint(x: 10, y: 5)))
        XCTAssertTrue(zone.contains(CGPoint(x: 120, y: 30)))
        XCTAssertFalse(zone.contains(CGPoint(x: 120, y: 10)))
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
