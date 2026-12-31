import XCTest
import PhotoCore
@testable import JagdKarte

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Lage der Geländestücke auf der Bezahlseite.
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(Wipe.settingKeys.contains(LookVariant.storageKey))
    }

    /// Bei jeder Stufe der Bezahlseite ist das Gelände ganz zu sehen und nie unter dem Schließen-Knopf.
    func testLandStaysOnScreenAndClearOfClose() {
        for width in [320, 375, 393, 440] as [CGFloat] {
            for height in [150, 180, 206, 246, 300, 340] as [CGFloat] {
                let size = CGSize(width: width, height: height), land = BoldTerrain.land
                let low = BoldTerrain.place(CGPoint(x: land.minX, y: land.minY), in: size)
                let high = BoldTerrain.place(CGPoint(x: land.maxX, y: land.maxY), in: size)
                XCTAssertGreaterThanOrEqual(low.x, -0.01, "\(width) x \(height)")
                XCTAssertLessThanOrEqual(high.x, width + 0.01, "\(width) x \(height)")
                XCTAssertGreaterThanOrEqual(low.y, -0.01, "\(width) x \(height)")
                XCTAssertLessThanOrEqual(high.y, height + 0.01, "\(width) x \(height)")
                XCTAssertTrue(low.y >= 43.9 || high.x <= width - 71.9, "Schließen-Knopf, \(width) x \(height)")
            }
        }
    }

    /// Links ist der ganze Schatten zu sehen, rechts bleibt genauso viel Luft neben dem zweiten Revier.
    func testShadowEndsInsideTheScreen() {
        for width in [320, 375, 393, 420, 440] as [CGFloat] {
            let size = CGSize(width: width, height: 340)
            XCTAssertGreaterThanOrEqual(BoldTerrain.place(CGPoint(x: 13, y: 500), in: size).x, -0.01, "\(width)")
            XCTAssertLessThanOrEqual(BoldTerrain.place(CGPoint(x: BoldTerrain.land.maxX, y: 300), in: size).x, width - 16, "\(width)")
        }
        XCTAssertGreaterThan(BoldTerrain.above, 68, "höchste Statusleiste")
    }

    /// Name und Urteil weichen einer Fahne aus, die nach oben zieht.
    func testNameKeepsClearOfTheFlag() {
        XCTAssertEqual(BoldTerrain.nameSide(nil), .left)
        XCTAssertEqual(BoldTerrain.nameSide(.sw), .left)
        XCTAssertEqual(BoldTerrain.nameSide(.s), .farLeft)
        XCTAssertEqual(BoldTerrain.nameSide(.se), .right)
        XCTAssertEqual(BoldTerrain.nameSide(.n), .left)
    }

    /// Die Fahne beginnt am Sitz und zieht dorthin, wohin der Wind den Geruch trägt.
    func testStreakFollowsTheWind() {
        let east = BoldTerrain.streak(side: 0, phase: 0, bearing: 90), south = BoldTerrain.streak(side: 0, phase: 0, bearing: 180)
        XCTAssertEqual(east.first?.x ?? 1, 0, accuracy: 0.001)
        XCTAssertEqual(east.last?.x ?? 0, 1, accuracy: 0.05)
        XCTAssertGreaterThan(south.last?.y ?? 0, 0.5)
    }

    func testPicturesAreBundled() {
        XCTAssertNotNil(BoldTerrain.image(isDark: false))
        XCTAssertNotNil(BoldTerrain.image(isDark: true))
    }
}
