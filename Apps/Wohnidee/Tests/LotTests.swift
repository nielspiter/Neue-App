import CoreGraphics
import PhotoCore
import XCTest
@testable import Wohnidee

/// Neue Gestaltung von „Start“: eine Stelle im Foto, die Linie zu ihrem Feld, der Preis im Feld oder unter dem Namen.
@MainActor
final class LotTests: XCTestCase {
    private let photo = CGSize(width: 1536, height: 1152)
    private let air = CGSize(width: 420, height: 540)
    private let small = CGSize(width: 375, height: 356)

    /// Beispielzimmer, Wand und Vorhänge bezahlt.
    private func changes() throws -> [InteriorProposal.Change] {
        var list = try XCTUnwrap(DemoProposal.proposal).changes
        list[0].paid = 85
        list[1].paid = 75
        return list
    }

    private func fields(_ changes: [InteriorProposal.Change], budget: Int, width: CGFloat) -> [ClosedRange<CGFloat>] {
        LotRechnung.fields(Budgetstrecke.layout(changes, budget: budget, total: width, isLarge: false))
    }

    private func weg(_ spot: PhotoSpot, _ field: ClosedRange<CGFloat>, _ frame: CGSize) -> LotRechnung.Weg {
        let anchor = LotRechnung.anchor(spot, field: field, image: photo, frame: frame)
        return LotRechnung.weg(SpotMap.position(spot, image: photo, frame: frame, anchor: anchor), field: field, frame: frame)
    }

    /// Vorhang, Tisch, Leuchte und Pflanze stehen gerade über ihrem Feld, auch auf dem kleinsten iPhone.
    func testLineIsStraightInTheExampleRoom() throws {
        let list = try changes()
        for frame in [air, small] {
            let fields = self.fields(list, budget: 800, width: frame.width)
            for index in 1..<5 {
                let way = weg(try XCTUnwrap(list[index].spot), fields[index], frame)
                XCTAssertFalse(way.isBent, "Schritt \(index + 1), \(frame)")
                XCTAssertTrue(fields[index].contains(way.end))
            }
        }
    }

    /// Reicht das Foto nicht weit genug, knickt die Linie und kommt trotzdem im richtigen Feld an.
    func testLineBendsToAFieldFurtherAway() throws {
        let list = try changes()
        for frame in [air, small] {
            let fields = self.fields(list, budget: 800, width: frame.width)
            for spot in [PhotoSpot(x: 97, y: 60), PhotoSpot(x: 100, y: 100), PhotoSpot(x: 100, y: 0)] {
                let way = weg(spot, fields[2], frame)
                XCTAssertTrue(way.isBent)
                XCTAssertTrue(fields[2].contains(way.end))
                XCTAssertTrue(CGRect(origin: .zero, size: frame).contains(way.point), "Stelle ganz im Foto")
                XCTAssertLessThanOrEqual(way.point.y, frame.height - LotRechnung.bend)
            }
        }
    }

    func testVeryNarrowFieldsStillGetALine() {
        let field: ClosedRange<CGFloat> = 100...104
        XCTAssertEqual(LotRechnung.nearest(300, in: field), 102)
        XCTAssertEqual(LotRechnung.nearest(0, in: field), 102)
        XCTAssertTrue(LotRechnung.fields(BandLayout([], budget: 0, total: 300)).isEmpty)
    }

    func testPriceStandsInTheFieldOnlyWhereItFits() throws {
        var list = try changes()
        func size(_ index: Int?, budget: Int = 800, done: Set<Int> = [0, 1], isLarge: Bool = false) -> CGFloat? {
            LotRechnung.priceSize(changes: list, budget: budget, done: done, selected: index, total: 420, isLarge: isLarge, isTight: false)
        }
        XCTAssertEqual(size(2), 21)
        XCTAssertNil(size(2, budget: 5000), "schmales Feld")
        XCTAssertNil(size(2, isLarge: true), "größte Schrift: unter dem Namen")
        XCTAssertNil(size(0), "erledigt")
        XCTAssertNil(size(nil))
        XCTAssertNil(size(9))
        list[2].paid = 280
        XCTAssertNil(size(2), "„bezahlt“ steht mit Wort unter dem Namen")
    }

    /// Die rote Grenze des Budgets läuft nicht durch den Preis.
    func testPriceKeepsClearOfTheBudgetMark() {
        XCTAssertEqual(LotRechnung.textArea(100...200, mark: 180), 100...178)
        XCTAssertEqual(LotRechnung.textArea(100...200, mark: 120), 122...200)
        XCTAssertEqual(LotRechnung.textArea(100...200, mark: 300), 100...200)
        XCTAssertEqual(LotRechnung.textArea(100...200, mark: nil), 100...200)
    }

    func testNoWordBreaksInsideAWord() {
        XCTAssertEqual(LotRechnung.wordSafe("Flacher Couchtisch aus heller Eiche", wanted: 32, width: 352), 32)
        let long = "Arbeitsplattenunterbeleuchtung"
        let size = LotRechnung.wordSafe(long, wanted: 32, width: 307)
        XCTAssertLessThan(size, 32)
        XCTAssertLessThanOrEqual(LotRechnung.width(long, size: size), 307)
    }

    func testClosingLineSaysWhatIsLeft() throws {
        let list = try changes()
        let normal = EndeZeile(BudgetStand(changes: list, done: [0, 1], budget: 800))
        XCTAssertEqual(normal.quiet, T("start.left"))
        XCTAssertEqual(normal.strong, T("start.left.of", T("money.atLeast", 100.euro), 800.euro))
        XCTAssertFalse(normal.isOver)
        let stand = BudgetStand(changes: list, done: [0, 1], budget: 400)
        let over = EndeZeile(stand)
        XCTAssertTrue(over.isOver)
        XCTAssertEqual(over.strong, stand.restLine)
        XCTAssertTrue(over.strong.contains(T("money.over")))
        let exact = EndeZeile(BudgetStand(changes: list, done: [0, 1], budget: 700))
        XCTAssertEqual(exact.strong, T("money.paid.of", 160.euro, 700.euro))
        let free = EndeZeile(BudgetStand(changes: list, done: [0, 1], budget: 0))
        XCTAssertFalse(free.isEmpty)
        XCTAssertTrue(free.strong.contains(T("money.planned")))
        XCTAssertTrue(EndeZeile(BudgetStand(changes: [], done: [], budget: 0)).isEmpty)
    }

    #if DEBUG
    /// Die Sonderfälle für die Bildschirmfotos zeigen wirklich, was ihr Name sagt.
    func testSpecialCasesForScreenshots() throws {
        XCTAssertEqual(try XCTUnwrap(Seed.start("wenig").first).stepCount, 0)
        XCTAssertEqual(try XCTUnwrap(Seed.start("voll").first).stepCount, 10)
        XCTAssertNil(try XCTUnwrap(Seed.start("ohnestelle").first).proposal?.changes[2].spot)
        XCTAssertNil(try XCTUnwrap(Seed.start("ohnefoto").first).stageImage)
        XCTAssertTrue(try XCTUnwrap(Seed.start("ueber").first).budgetStand.isOver)
        let ready = try XCTUnwrap(Seed.start("erledigt").first)
        XCTAssertNil(ready.nextIndex)
        XCTAssertFalse(ready.isFinished)
    }
    #endif
}
