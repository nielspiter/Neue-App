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
                XCTAssertEqual(HouseMath.height(kinds, width: width), plan.height + HouseMath.roof, accuracy: 0.01)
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
}
