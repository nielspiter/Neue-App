import CoreGraphics
import SwiftUI
import XCTest
import PhotoCore
@testable import Habgut

/// Ergebnis nach dem Foto in der neuen Gestaltung: Summe, Liste und Platz für das Foto.
@MainActor
final class ResultPickPageTests: XCTestCase {
    private func demo() throws -> InventoryAnalysis { try XCTUnwrap(DemoInventory.analysis()) }

    // MARK: Summe

    func testSumAddsOnlyWhatIsSelected() throws {
        let items: [DetectedItem] = try demo().items
        let some = ResultSum(items, selected: [0, 2])
        XCTAssertEqual(some.range, ValueRange(low: 1_060, high: 1_680))
        XCTAssertEqual(some.number, ValueRange(low: 1_060, high: 1_680).compact(approximate: false))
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

    // MARK: Liste

    /// „Anzahl stimmt?“ steht hinter dem Preis; wo beides zu lang ist, darunter statt in winziger Schrift.
    func testQuestionStandsBehindThePrice() {
        let large = ResultRow(width: 420, typeSize: .large)
        XCTAssertNotNil(large.scale(price: "160–280 € zusammen", ask: "Anzahl stimmt?"))
        for width in [375, 420] as [CGFloat] {
            let row = ResultRow(width: width, typeSize: .large)
            XCTAssertGreaterThanOrEqual(row.height, 44)
            XCTAssertGreaterThanOrEqual(row.textWidth, 220, "\(width)")
            XCTAssertEqual(row.scale(price: "20 €", ask: "Wert stimmt?"), 1, "\(width)")
            XCTAssertNotNil(row.scale(price: "120–260 €", ask: "Größe stimmt?"), "\(width)")
            XCTAssertNil(row.scale(price: "12.000–18.000 € zusammen", ask: "Größe 160 × 230 × 75 cm?"), "\(width)")
        }
    }

    /// Alle sieben Sachen passen auf dem Air unter das Foto, auf dem SE fünf und die Zeile „Noch 2 Sachen“.
    func testFirstScreenShowsTheItems() throws {
        let spots: [CGPoint] = try demo().items.compactMap { entry in
            guard let x = entry.spotX, let y = entry.spotY else { return nil }
            return CGPoint(x: CGFloat(x) / 1000, y: CGFloat(y) / 1000)
        }
        let shape = ResultFold.Shape(image: CGSize(width: 1_600, height: 1_280), spots: spots)
        for (width, room, count) in [(420, 636, 7), (375, 476, 5)] as [(CGFloat, CGFloat, Int)] {
            let one: CGFloat = ResultRow(width: width, typeSize: .large).height
            let rows: [CGFloat] = Array(repeating: one, count: 7)
            let least: CGFloat = ResultFold.least([shape], width: width)
            let first = ResultFold.first(room: room, rows: rows, least: least, most: ResultFold.most(width: width))
            XCTAssertEqual(first.isCut, count < 7)
            XCTAssertGreaterThanOrEqual(first.photo, least)
            let free: CGFloat = room - first.photo - (first.isCut ? ResultFold.hint : 0)
            XCTAssertGreaterThanOrEqual(free + 0.5, one * CGFloat(count))
        }
    }

    /// Große iPhones bekommen höhere Zeilen; das Bild passt immer ganz hinein.
    func testRowsGetMoreAirWhereThereIsRoom() {
        let small = ResultRow(width: 375, typeSize: .large)
        let large = ResultRow(width: 420, typeSize: .large)
        XCTAssertGreaterThan(large.air, small.air)
        for row in [small, large] { XCTAssertGreaterThanOrEqual(row.height, max(ResultRow.picture.height, row.textLines) + 2 * row.air) }
    }

    /// Das kleine Bild zeigt jede Sache des Beispiels ganz (Kanten im Foto von Hand gemessen), ist 4 zu 3 und ragt nie aus dem Foto.
    func testRowPictureShowsTheWholeThing() throws {
        let items: [DetectedItem] = try demo().items
        let size = CGSize(width: 1_600, height: 1_280)
        let things: [Int: CGRect] = [0: CGRect(x: 548, y: 590, width: 550, height: 245), 1: CGRect(x: 1_122, y: 385, width: 300, height: 170),
                                     2: CGRect(x: 180, y: 340, width: 390, height: 460), 4: CGRect(x: 622, y: 790, width: 436, height: 225)]
        for (index, entry) in items.enumerated() {
            let x: Int = try XCTUnwrap(entry.spotX), y: Int = try XCTUnwrap(entry.spotY)
            let rect: CGRect = Photo.rowRect(size: size, spotX: x, spotY: y, share: entry.rowShare)
            XCTAssertEqual(rect.width / rect.height, 4 / 3, accuracy: 0.001)
            XCTAssertTrue(CGRect(origin: .zero, size: size).insetBy(dx: -0.01, dy: -0.01).contains(rect), entry.name)
            XCTAssertGreaterThanOrEqual(entry.rowShare, entry.photoShare, entry.name)
            if let thing = things[index] { XCTAssertTrue(rect.contains(thing), "\(entry.name): \(rect)") }
        }
        // Auch ein Hochfoto und eine Sache ganz am Rand.
        let tall = CGSize(width: 1_200, height: 1_600)
        let edge: CGRect = Photo.rowRect(size: tall, spotX: 1_000, spotY: 0, share: 2)
        XCTAssertTrue(CGRect(origin: .zero, size: tall).insetBy(dx: -0.01, dy: -0.01).contains(edge))
    }

    /// Der Hinweis wird nur so weit enger gesetzt, wie es für zwei Zeilen nötig ist; sonst bleibt er in voller Größe.
    func testHintStaysReadable() {
        let german = "Die Werte sind aus dem Foto geschätzt und kein Nachweis. Was in Schränken liegt, trägst du von Hand nach."
        XCTAssertEqual(ResultHint.fitting(german, size: 14, width: 380), .normal)
        let small: ResultHint = ResultHint.fitting(german, size: 14, width: 335)
        XCTAssertLessThanOrEqual(small.lines(german, size: 14, width: 335), 2)
        XCTAssertGreaterThanOrEqual(small.factor * 14, 12.5 - 0.01)
        XCTAssertEqual(ResultHint.fitting(german, size: 14, width: 200), .normal, "passt nie in zwei Zeilen: volle Größe")
        XCTAssertEqual(ResultHint.fitting(german, size: 14, width: 0), .normal)
    }

    // MARK: Frage

    /// Die zwei Aufnahmen teilen sich, was Frage und Name übrig lassen: auf Air und SE ist alles im ersten Bild, ohne zu rollen.
    func testComparisonFitsTheFirstScreen() {
        // Höhe zwischen Kopf und Antworten; Überschrift in zwei Zeilen, Name und Wert mit Abständen.
        for (width, room) in [(420, 640), (375, 497)] as [(CGFloat, CGFloat)] {
            let fixed: CGFloat = 92 + 64
            let photo: CGFloat = TwinFold.photo(room: room, fixed: fixed, count: 2, width: width)
            XCTAssertGreaterThanOrEqual(photo, 160, "\(width)")
            XCTAssertLessThanOrEqual(2 * photo + TwinFold.gap + fixed, room + 0.01, "\(width)")
        }
        // Ist zu wenig Platz, rollt die Seite, statt die Aufnahmen zu Streifen zu machen; ist viel da, werden sie nicht höher als nötig.
        XCTAssertEqual(TwinFold.photo(room: 200, fixed: 180, count: 2, width: 375), 375 * 0.36, accuracy: 0.01)
        XCTAssertEqual(TwinFold.photo(room: 2_000, fixed: 180, count: 2, width: 400), 256, accuracy: 0.01)
        XCTAssertEqual(TwinFold.photo(room: 2_000, fixed: 180, count: 1, width: 400), 320, accuracy: 0.01)
        XCTAssertEqual(TwinFold.photo(room: 500, fixed: 180, count: 0, width: 400), 0)
    }

    /// Unter den Antworten steht, was danach kommt: die nächste Frage oder die Liste.
    func testQuestionSaysWhatComesNext() {
        XCTAssertEqual(TwinCase.next(open: 1, items: 7), T("twin.then", 7))
        XCTAssertEqual(TwinCase.next(open: 2, items: 7), T("twin.then.ask", 1))
        XCTAssertEqual(TwinCase.next(open: 3, items: 7), T("twin.then.ask", 2))
        XCTAssertTrue(TwinCase.next(open: 3, items: 7).contains("2"))
    }

    /// Zum Vergleichen wird eine breite, niedrige Sache auf einem Querfoto enger ausgeschnitten; Hohes bleibt ganz.
    func testComparisonCutsCloserOnWidePhotos() throws {
        let wide = CGSize(width: 1_600, height: 1_280), tall = CGSize(width: 1_280, height: 1_600)
        XCTAssertLessThan(Furniture.sofa.twinShare(photo: wide), Furniture.sofa.photoShare)
        XCTAssertEqual(Furniture.sofa.twinShare(photo: tall), Furniture.sofa.photoShare)
        for piece in [Furniture.shelf, .wardrobe, .lamp, .rug, .bed] {
            XCTAssertEqual(piece.twinShare(photo: wide), piece.photoShare, piece.rawValue)
        }
        let sofa: DetectedItem = try demo().items[0]
        XCTAssertLessThan(sofa.twinShare(photo: wide), sofa.photoShare)
    }

    func testHiddenItemsAreCounted() {
        let bottoms: [Int: CGFloat] = [0: 200, 1: 246, 2: 292, 3: 338, 4: 384]
        XCTAssertEqual(ResultFold.below(bottoms, height: 290), [2, 3, 4])
        XCTAssertEqual(ResultFold.below(bottoms, height: 384), [], "die letzte ist ganz zu sehen")
        XCTAssertEqual(ResultFold.below([:], height: 384), [])
    }

    func testAmountSaysThatItIsForAll() throws {
        let items: [DetectedItem] = try demo().items
        XCTAssertEqual(items[2].forAll("160 €"), T("value.together", "160 €"))
        XCTAssertEqual(items[0].forAll("900 €"), "900 €")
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

    // MARK: Foto

    func testPhotoLeavesRoomForWholeRows() {
        let rows: [CGFloat] = [64, 102, 58, 58]
        XCTAssertEqual(ResultFold.height(room: 520, rows: rows, least: 180, most: 320), 238, accuracy: 0.01, "alle Zeilen passen")
        XCTAssertEqual(ResultFold.height(room: 380, rows: rows, least: 172, most: 300), 214, accuracy: 0.01, "zwei ganze Zeilen")
        XCTAssertEqual(ResultFold.height(room: 900, rows: rows, least: 180, most: 320), 320, accuracy: 0.01)
        XCTAssertEqual(ResultFold.height(room: 100, rows: rows, least: 180, most: 320), 180, accuracy: 0.01)
    }

    /// Der Ausschnitt füllt die Fläche immer ganz, und auf dem Beispielfoto bleibt auch ganz flach jede Marke im Bild.
    func testNoMarkIsCutOff() throws {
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
                    // Hohe Fotos zeigen in der flachsten Fassung nur die Mitte; in der Liste stehen immer alle Sachen.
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
        XCTAssertTrue(PhotoFiling.isAlone(photos[7], in: photos, photos: 2), "das zweite Foto zeigt nur das Sofa")
        XCTAssertFalse(PhotoFiling.isAlone(photos[0], in: photos, photos: 2))
        XCTAssertEqual(ScreenshotSupport.varied(found, as: "sonst"), found)
    }

    /// Das Schild „Beispiel, nicht aus deinem Foto“ nimmt die erste Ecke ohne Marke: oben rechts, unten rechts, unten links, oben links.
    func testExampleTagNeverCoversAMark() {
        let area = CGSize(width: 393, height: 178), size = CGSize(width: 215, height: 20)
        func mark(_ x: CGFloat, _ y: CGFloat) -> CGRect { CGRect(x: x - 14, y: y - 14, width: 28, height: 28) }
        let topRight = mark(312, 20), bottomRight = mark(300, 158), bottomLeft = mark(90, 158), topLeft = mark(40, 20)
        func corner(_ marks: [CGRect], dots: Bool = false) -> CGRect {
            let found: CGRect = ResultFold.tag(size, marks: marks, dots: dots, in: area)
            XCTAssertFalse(marks.contains { $0.intersects(found) })
            XCTAssertTrue(CGRect(origin: .zero, size: area).contains(found))
            XCTAssertEqual(found.size, size, "immer der ganze Satz")
            return found
        }
        let right: CGFloat = 393 - 12 - 215
        XCTAssertEqual(corner([]).origin, CGPoint(x: right, y: 4))
        XCTAssertEqual(corner([topRight]).origin, CGPoint(x: right, y: 154), "der Fernseher bleibt frei")
        XCTAssertEqual(corner([topRight, bottomRight]).origin, CGPoint(x: 12, y: 154))
        XCTAssertEqual(corner([topRight, bottomRight, bottomLeft]).origin, CGPoint(x: 12, y: 4))
        XCTAssertEqual(corner([topRight], dots: true).origin, CGPoint(x: 12, y: 4), "nicht auf den Seitenpunkten")
        // Alle Ecken belegt: der freie Streifen dazwischen.
        let between: CGRect = corner([topRight, bottomRight, bottomLeft, topLeft])
        XCTAssertGreaterThan(between.minY, 34)
        XCTAssertLessThan(between.maxY, 144)
    }

    /// Auf dem Beispielfoto hat der ganze Satz auf jedem iPhone einen Platz, an dem er keine Marke berührt, auch mit 25 Sachen.
    func testExampleTagFitsTheExamplePhoto() throws {
        let found: InventoryAnalysis = try demo()
        for kind in ["", "many"] {
            let items: [DetectedItem] = ScreenshotSupport.varied(found, as: kind).items
            let spots: [CGPoint] = items.map { CGPoint(x: CGFloat($0.spotX ?? 0) / 1000, y: CGFloat($0.spotY ?? 0) / 1000) }
            let shape = ResultFold.Shape(image: CGSize(width: 1_600, height: 1_280), spots: spots)
            for width in [375, 393, 420, 440] as [CGFloat] {
                let least: CGFloat = ResultFold.least([shape], width: width)
                let half: CGFloat = width < 390 ? 12 : 13.5
                for height in [least, least + 25, least + 70] {
                    let area = CGSize(width: width, height: height)
                    let drawn: CGRect = ResultFold.drawn(shape, in: area)
                    var marks: [CGRect] = []
                    for spot in spots {
                        let x: CGFloat = min(max(drawn.minX + spot.x * drawn.width, 20), width - 20)
                        let y: CGFloat = drawn.minY + spot.y * drawn.height
                        guard y >= 0, y <= height else { continue }
                        let middle: CGFloat = min(max(y, 20), height - 20)
                        marks.append(CGRect(x: x - half, y: middle - half, width: 2 * half, height: 2 * half))
                    }
                    let tag: CGRect = ResultFold.tag(CGSize(width: 225, height: 20), marks: marks, dots: false, in: area)
                    XCTAssertFalse(marks.contains { $0.intersects(tag) }, "\(kind) \(width) \(height)")
                }
            }
        }
    }
}
