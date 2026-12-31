import CoreGraphics
import XCTest
import PhotoCore
@testable import Habgut

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Maße des Hauses.
@MainActor
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(DataWipe.keys.contains(LookVariant.storageKey))
    }

    /// Von einem Raum bis zu allen: Jeder Raum liegt im Haus, bleibt antippbar und überdeckt keinen anderen.
    func testHouseHoldsAnyNumberOfRooms() {
        let all = RoomKind.allCases
        for width in [375, 393, 420, 440] as [CGFloat] {
            let inner: CGFloat = width - 2 * (HouseMath.side + HouseMath.wall)
            for count in 1...all.count {
                let kinds = Array(all.prefix(count))
                let plan = PlanLayout.drawing(kinds, width: inner, picture: HouseMath.picture)
                XCTAssertEqual(HouseMath.height(kinds, width: width), plan.height + HouseMath.roof + HouseMath.foot + HouseMath.base + HouseMath.ground,
                               accuracy: 0.01)
                for (index, cell) in plan.cells.enumerated() {
                    XCTAssertGreaterThanOrEqual(cell.width, 44)
                    XCTAssertGreaterThanOrEqual(cell.height, 88)
                    XCTAssertLessThanOrEqual(cell.maxX, inner + 0.5)
                    XCTAssertLessThanOrEqual(cell.maxY, plan.height + 0.5)
                    for other in plan.cells.dropFirst(index + 1) {
                        XCTAssertFalse(cell.insetBy(dx: 0.5, dy: 0.5).intersects(other.insetBy(dx: 0.5, dy: 0.5)))
                    }
                }
            }
        }
    }

    /// Das Haus ist flacher als der bisherige Grundriss, und der bleibt, wie er war.
    func testHouseIsLowerThanThePlan() {
        let kinds: [RoomKind] = [.living, .kitchen, .bedroom, .office]
        let plan = PlanLayout.drawing(kinds, width: 380)
        XCTAssertEqual(plan, PlanLayout.drawing(kinds, width: 380, picture: Projection.pictureHeight()))
        XCTAssertLessThan(PlanLayout.drawing(kinds, width: 380, picture: HouseMath.picture).height, plan.height)
        XCTAssertLessThan(HouseMath.overhang, HouseMath.side, "das Dach bleibt im Bild")
    }

    /// Das Haus wird nur so viel flacher, dass die Zeilen darunter ins erste Bild passen, und nie zu flach.
    func testHouseMakesRoomForTheRowsBelow() {
        let kinds: [RoomKind] = [.living, .kitchen, .bedroom, .office]
        let width: CGFloat = 420
        let full: CGFloat = HouseMath.height(kinds, width: width)
        XCTAssertEqual(HouseMath.fitted(kinds, width: width, room: full + 120, rows: 114), HouseMath.picture, accuracy: 0.001)
        let fitted: CGFloat = HouseMath.fitted(kinds, width: width, room: full + 80, rows: 114)
        XCTAssertLessThan(fitted, HouseMath.picture)
        XCTAssertEqual(HouseMath.height(kinds, width: width, picture: fitted), full - 34, accuracy: 0.5)
        // Kein Platz für die Zeilen: Dann passt wenigstens das Haus.
        let alone: CGFloat = HouseMath.fitted(kinds, width: width, room: full - 20, rows: 114)
        XCTAssertEqual(HouseMath.height(kinds, width: width, picture: alone), full - 20, accuracy: 0.5)
    }

    /// Kleines iPhone: Alle vier Räume stehen mit ihren Preisen über dem Knopf, auch mit hoher Kopfzeile und Leiste.
    func testSmallPhoneShowsAllPrices() {
        let kinds: [RoomKind] = [.living, .kitchen, .bedroom, .office]
        for room in [310, 330, 355] as [CGFloat] {
            let picture: CGFloat = HouseMath.fitted(kinds, width: 375, room: room, rows: 114)
            XCTAssertLessThanOrEqual(HouseMath.height(kinds, width: 375, picture: picture), room + 0.5, "\(room)")
            XCTAssertFalse(HouseMath.cutsLabels(kinds, width: 375, picture: picture, room: room))
        }
    }

    /// Passen nicht alle Stockwerke ins erste Bild, schneidet der Knopf durch einen Raum und nicht durch Namen und Preise.
    func testMoreFloorsNeverCutAPrice() {
        let all = RoomKind.allCases
        for width in [375, 420] as [CGFloat] {
            for count in 5...all.count {
                for room in [330, 355, 500] as [CGFloat] {
                    let kinds = Array(all.prefix(count))
                    let picture: CGFloat = HouseMath.fitted(kinds, width: width, room: room, rows: 114)
                    XCTAssertFalse(HouseMath.cutsLabels(kinds, width: width, picture: picture, room: room), "\(width) \(count) \(room)")
                    XCTAssertGreaterThanOrEqual(picture, HouseMath.picture * HouseMath.lowestAlone - 0.001)
                }
            }
        }
    }

    /// Wenige Sachen stehen größer da, aber immer ganz im Raum und ohne dass eine wegfällt.
    func testFewThingsStandLarger() {
        let office = PlanRoom(kind: .office, pieces: [.laptop, .desk]).pieces
        XCTAssertGreaterThan(HouseMath.furnished(office, metres: 4).zoom, 1.3)
        for kind in Furniture.allCases {
            for metres in [2.8, 4, 5.2] as [CGFloat] {
                let pieces = PlanRoom(kind: .office, pieces: [kind, .shelf, .lamp]).pieces
                let shown = HouseMath.furnished(pieces, metres: metres)
                XCTAssertEqual(shown.placed.count, RoomPlacement.place(pieces, width: metres).count, kind.rawValue)
                XCTAssertGreaterThanOrEqual(shown.zoom, 1)
                XCTAssertLessThanOrEqual(shown.zoom, HouseMath.mostZoom)
            }
        }
    }

    /// Bei nur einem Raum heißt es nicht „1 von 1 Räumen“.
    func testOneRoomIsNamedInTheSingular() {
        let single: String = HomeView.things(5, filled: 1, rooms: 1)
        XCTAssertEqual(single, T("home.things.single", T("n.things", 5)))
        XCTAssertNotEqual(single, HomeView.things(5, filled: 1, rooms: 2))
        for code in AppLang.codes {
            let text: String = AppLang.bundle(for: code).localizedString(forKey: "home.things.single", value: nil, table: nil)
            XCTAssertTrue(text.contains("%@"), code)
            XCTAssertNotEqual(text, "home.things.single", code)
        }
    }

    // MARK: Anfang der Schadensakte

    /// Dringendes kommt der Reihe nach; Fotos, Aufheben und Abgeben gehören nicht dazu.
    func testUrgentStepsComeFirst() {
        var draft = ClaimDraft()
        XCTAssertNil(draft.urgentStep, "ohne Ursache")
        draft.setCause(.burglary)
        XCTAssertEqual(draft.urgentStep?.step, .police)
        XCTAssertEqual(draft.urgentStep?.number, 1)
        draft.done = [.police]
        XCTAssertEqual(draft.urgentStep?.step, .cards)
        draft.done = [.police, .cards, .insurer]
        XCTAssertNil(draft.urgentStep)
        for cause in [ClaimDraft.Cause.water, .fire, .storm] {
            var other = ClaimDraft()
            other.setCause(cause)
            XCTAssertEqual(other.urgentStep?.step, .limit, "Schutz vor Gefahr zuerst")
        }
        var rest = ClaimDraft()
        rest.setCause(.other)
        XCTAssertEqual(rest.urgentStep?.step, .insurer)
    }

    func testEveryCauseHasASymbol() {
        for cause in ClaimDraft.Cause.allCases { XCTAssertNotNil(UIImage(systemName: cause.symbol), cause.rawValue) }
    }
}
