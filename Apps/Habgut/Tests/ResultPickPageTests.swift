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

    // MARK: Liste

    /// Neben dem Namen bleibt auch auf dem SE Platz für die Rückfrage; ein sehr langer Name schickt sie unter den Preis.
    func testQuestionFitsBesideTheName() {
        for width in [375, 420] as [CGFloat] {
            let row = ResultRow(width: width, typeSize: .large)
            XCTAssertGreaterThanOrEqual(row.height, 44)
            XCTAssertNotNil(row.scale(name: "etwa 2 × Bücherregal", price: "160–280 € zusammen", ask: "Anzahl stimmt?"), "\(width)")
            XCTAssertNotNil(row.scale(name: "Teppich", price: "120–260 €", ask: "Größe 160 × 230 cm?"), "\(width)")
            XCTAssertNil(row.scale(name: "Geschirrspülmaschinenbesteckkorb", price: "20–40 €", ask: "Anzahl stimmt?"), "\(width)")
        }
    }

    /// Alle sieben Sachen passen auf dem Air unter das Foto, auf dem SE vier und die Zeile „Noch 3 Sachen“.
    func testFirstScreenShowsTheItems() throws {
        let spots: [CGPoint] = try demo().items.compactMap { entry in
            guard let x = entry.spotX, let y = entry.spotY else { return nil }
            return CGPoint(x: CGFloat(x) / 1000, y: CGFloat(y) / 1000)
        }
        let shape = ResultFold.Shape(image: CGSize(width: 1_600, height: 1_280), spots: spots)
        for (width, room, count) in [(420, 600, 7), (375, 424, 4)] as [(CGFloat, CGFloat, Int)] {
            let one: CGFloat = ResultRow(width: width, typeSize: .large).height
            // Zuerst die Zeile mit der Auswahl und „Alle auswählen“.
            let choice: CGFloat = 44
            let rows: [CGFloat] = [choice] + Array(repeating: one, count: 7)
            let least: CGFloat = ResultFold.least([shape], width: width)
            let first = ResultFold.first(room: room, question: nil, rows: rows, least: least, most: ResultFold.most(width: width))
            XCTAssertEqual(first.isCut, count < 7)
            XCTAssertGreaterThanOrEqual(first.photo, least)
            let free: CGFloat = room - first.photo - (first.isCut ? ResultFold.hint : 0)
            XCTAssertGreaterThanOrEqual(free + 0.5, choice + one * CGFloat(count))
        }
    }

    /// Zwischen Nummer und Haken bleibt Platz für Name, Rückfrage und die Luft daneben; große iPhones bekommen höhere Zeilen.
    func testRowsGetMoreAirWhereThereIsRoom() {
        let small = ResultRow(width: 375, typeSize: .large)
        let large = ResultRow(width: 420, typeSize: .large)
        XCTAssertGreaterThan(large.air, small.air)
        XCTAssertGreaterThan(large.askGap, small.askGap)
        XCTAssertEqual(small.taken("Anzahl stimmt?"), small.askWidth("Anzahl stimmt?") + ResultRow.gap, accuracy: 0.01)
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

    /// Eine offene Frage steht allein unter dem Foto; die Liste ist darunter angekündigt.
    func testOpenQuestionComesFirst() {
        let rows: [CGFloat] = Array(repeating: 46, count: 7)
        let first = ResultFold.first(room: 560, question: 180, rows: rows, least: 155, most: 344)
        XCTAssertTrue(first.isCut)
        XCTAssertEqual(first.photo, 560 - ResultFold.hint - 180, accuracy: 0.01)
        XCTAssertFalse(ResultFold.first(room: 560, question: 180, rows: [46], least: 155, most: 344).isCut, "wenig Sachen passen mit darunter")
    }

    /// Unter den Antworten steht keine einzelne Zeile verloren: Die Liste beginnt dort mit einer ganzen Sache oder erst unter dem Bild.
    func testListNeverStartsHalfUnderTheQuestion() throws {
        let rows: [CGFloat] = [44, 46, 46]
        XCTAssertEqual(try XCTUnwrap(ResultFold.photoAsking(196, gap: 30, rows: rows, width: 393)), 226, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(ResultFold.photoAsking(196, gap: 80, rows: rows, width: 393)), 196 + 393 * 0.12, accuracy: 0.01)
        XCTAssertNil(ResultFold.photoAsking(196, gap: 92, rows: rows, width: 393), "eine ganze Sache passt mit ins Bild")
        XCTAssertEqual(ResultFold.photoAsking(110, gap: 0, rows: rows, width: 375), 110)
        XCTAssertNil(ResultFold.photoAsking(110, gap: -4, rows: rows, width: 375))
    }

    /// Die zwei Bilder zum Vergleichen sind groß, und Frage samt Antworten passt auch auf dem SE ganz unter das Foto.
    func testComparisonFitsTheFirstScreen() {
        for (page, above) in [(CGSize(width: 420, height: 646), 42), (CGSize(width: 375, height: 486), 42)] as [(CGSize, CGFloat)] {
            let picture: CGFloat = ResultFold.twinPicture(page: page)
            XCTAssertGreaterThanOrEqual(picture, 90)
            // Überschrift, Beschriftung, Name, Preis, Antworten und Abstände.
            let question: CGFloat = picture + 186
            let least: CGFloat = ResultFold.leastAsking(width: page.width)
            let most: CGFloat = ResultFold.mostAsking(width: page.width)
            let first = ResultFold.first(room: page.height - above, question: question, rows: Array(repeating: 46, count: 7), least: least, most: most)
            XCTAssertTrue(first.isCut)
            XCTAssertGreaterThanOrEqual(first.photo, least)
            XCTAssertLessThanOrEqual(first.photo + question, page.height - above - ResultFold.hint + 0.01, "nichts von der Frage ist verdeckt")
            XCTAssertLessThanOrEqual(first.photo, page.width * 0.5)
            XCTAssertEqual(ResultFold.isShortTag(first.photo), page.width == 375, "auf dem SE verdeckt das Schild nicht das Foto")
        }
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

    /// Bei der Frage steht die Nummer halb auf der Lehne: Sie berührt das Sofa, verdeckt seine Mitte nicht und bleibt im Bild.
    func testNumberStandsOnTheSofa() throws {
        let sofa: DetectedItem = try demo().items[0]
        let image = CGSize(width: 1_600, height: 1_280)
        let at = CGPoint(x: CGFloat(try XCTUnwrap(sofa.spotX)) / 1000, y: CGFloat(try XCTUnwrap(sofa.spotY)) / 1000)
        let drawn: CGRect = ResultFold.drawn(ResultFold.Shape(image: image, spots: [at]), in: CGSize(width: 420, height: 210))
        let lift: CGFloat = ResultFold.lift(share: sofa.twinShare(photo: image), drawn: drawn.size)
        let y: CGFloat = drawn.minY + at.y * drawn.height - lift
        let half: CGFloat = ResultFold.askedMark / 2
        // Oberkante der Lehne im Beispielfoto: 46 % der Bildhöhe.
        let back: CGFloat = drawn.minY + 0.462 * drawn.height
        XCTAssertLessThan(y - half, back, "ragt über die Kante")
        XCTAssertGreaterThan(y + half, back + half * 0.75, "liegt auf dem Sofa, schwebt nicht an der Wand")
        XCTAssertGreaterThan(lift, half, "die Mitte bleibt frei")
        XCTAssertGreaterThanOrEqual(y, 20)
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

    /// Das Schild „Beispiel“ nimmt die erste Ecke ohne Nummer: oben rechts, unten rechts, unten links, oben links.
    func testExampleTagNeverCoversANumber() {
        let area = CGSize(width: 393, height: 178), long = CGSize(width: 205, height: 20), short = CGSize(width: 70, height: 20)
        func mark(_ x: CGFloat, _ y: CGFloat) -> CGRect { CGRect(x: x - 14, y: y - 14, width: 28, height: 28) }
        let topRight = mark(312, 20), bottomRight = mark(300, 158), bottomLeft = mark(90, 158)
        func corner(_ marks: [CGRect], dots: Bool = false) -> (text: Int, right: Bool, top: Bool) {
            let found = ResultFold.tag([long, short], marks: marks, dots: dots, in: area)
            XCTAssertFalse(marks.contains { $0.intersects(found.frame) })
            XCTAssertTrue(CGRect(origin: .zero, size: area).contains(found.frame))
            return (found.text, found.frame.maxX > area.width - 13, found.frame.minY < 5)
        }
        XCTAssertTrue(corner([]) == (0, true, true))
        XCTAssertTrue(corner([topRight]) == (0, true, false), "der Fernseher bleibt frei")
        XCTAssertTrue(corner([topRight, bottomRight]) == (0, false, false))
        XCTAssertTrue(corner([topRight, bottomRight, bottomLeft]) == (0, false, true))
        XCTAssertEqual(corner([topRight, mark(250, 158), bottomLeft, mark(30, 20)]).text, 1, "dann der kurze Text")
        XCTAssertTrue(corner([topRight], dots: true) == (0, false, true), "nicht auf den Seitenpunkten")
        // Nirgends frei: Das Schild fehlt trotzdem nicht; es liegt unter den Nummern.
        let full = ResultFold.tag([long, short], marks: [mark(340, 20), mark(340, 158), mark(40, 158), mark(40, 20)], dots: false, in: area)
        XCTAssertEqual(full.text, 1)
        XCTAssertFalse(full.frame.isEmpty)
    }
}
