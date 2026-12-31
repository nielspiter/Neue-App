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
                XCTAssertEqual(HouseMath.height(kinds, width: width), plan.height + HouseMath.roof + HouseMath.foot, accuracy: 0.01)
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
        let many: CGFloat = HouseMath.fitted(RoomKind.allCases, width: width, room: 300, rows: 114)
        XCTAssertEqual(many, HouseMath.picture * HouseMath.usual, accuracy: 0.001)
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
}
