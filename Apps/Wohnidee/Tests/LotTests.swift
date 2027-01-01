import CoreGraphics
import PhotoCore
import XCTest
@testable import Wohnidee

/// Neue Gestaltung von „Start“: eine Stelle im Foto, davon getrennt die Schrittleiste und der Stand in Worten.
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

    /// Die Marke sitzt genau auf ihrer Stelle und ist auch am Rand des Fotos ganz zu sehen.
    func testMarkSitsOnItsSpot() throws {
        let list = try changes()
        let edge = [PhotoSpot(x: 97, y: 60), PhotoSpot(x: 100, y: 100), PhotoSpot(x: 0, y: 0)]
        for frame in [air, small] {
            for spot in try (2..<5).map({ try XCTUnwrap(list[$0].spot) }) + edge {
                let anchor = SpotMap.anchor(showing: spot, image: photo, frame: frame, inset: 44)
                let exact = SpotMap.position(spot, image: photo, frame: frame, anchor: anchor)
                let point = LotRechnung.point(spot, image: photo, frame: frame, anchor: anchor)
                XCTAssertLessThanOrEqual(abs(point.x - exact.x), LotRechnung.inset + 0.001)
                XCTAssertLessThanOrEqual(abs(point.y - exact.y), LotRechnung.inset + 0.001)
                let half: CGFloat = LotMarke.size / 2
                XCTAssertTrue(CGRect(origin: .zero, size: frame).insetBy(dx: half, dy: half).contains(point), "ganz im Foto")
            }
        }
    }

    /// Ein Schritt mit zwei Anschaffungen: die erste als Titel, die zweite darunter.
    func testOnlyTheFirstPurchaseIsTheTitle() {
        let two = LotRechnung.parts("Flacher Couchtisch aus heller Eiche, Große Papierleuchte statt der kleinen Lampe")
        XCTAssertEqual(two.first, "Flacher Couchtisch aus heller Eiche")
        XCTAssertEqual(two.rest, "Große Papierleuchte statt der kleinen Lampe")
        XCTAssertNil(LotRechnung.parts("Couchtisch aus Eiche, rund").rest, "kurz genug")
        let detail = "Flacher Couchtisch aus heller Eiche, rund und mit niedriger Ablage"
        XCTAssertEqual(LotRechnung.parts(detail).first, detail, "nähere Angabe, kein zweites Ding")
        let adjective = "Große, helle Papierleuchte statt der kleinen Lampe an der Decke"
        XCTAssertEqual(LotRechnung.parts(adjective).first, adjective)
        XCTAssertNil(LotRechnung.parts(adjective).rest)
        XCTAssertTrue(LotRechnung.fields(0, total: 300).isEmpty)
    }

    /// Ohne Aussparung steht der Name des Raums weiter unter der Uhrzeile.
    func testRoomNameKeepsClearOfTheClock() {
        XCTAssertEqual(UnterUhr.roomy(20), 10)
        XCTAssertEqual(UnterUhr.roomy(59), 3)
        XCTAssertEqual(UnterUhr.roomy(0), 3)
    }

    /// Alle Felder gleich breit, gleich was die Schritte kosten; zusammen genau so breit wie das Foto.
    func testStepsAreEquallyWide() {
        for count in [1, 5, 10] {
            let fields = LotRechnung.fields(count, total: 375)
            XCTAssertEqual(fields.count, count)
            let widths = fields.map { $0.upperBound - $0.lowerBound }
            for width in widths { XCTAssertEqual(width, widths[0], accuracy: 0.01) }
            XCTAssertEqual(fields[count - 1].upperBound, 375, accuracy: 0.01)
        }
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
