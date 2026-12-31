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
            for height in [150, 180, 206, 246, 310, 340] as [CGFloat] {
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

    /// Das Gelände hat links und rechts gleich viel Rand, der Schatten endet im Bild.
    func testShadowEndsInsideTheScreen() {
        for width in [320, 375, 393, 420, 440] as [CGFloat] {
            let size = CGSize(width: width, height: 310)
            XCTAssertGreaterThanOrEqual(BoldTerrain.place(CGPoint(x: 13, y: 500), in: size).x, -0.01, "\(width)")
            XCTAssertGreaterThanOrEqual(BoldTerrain.place(CGPoint(x: BoldTerrain.land.minX, y: 500), in: size).x, 23.9, "\(width)")
            XCTAssertLessThanOrEqual(BoldTerrain.place(CGPoint(x: BoldTerrain.land.maxX, y: 300), in: size).x, width - 23.9, "\(width)")
        }
        XCTAssertGreaterThan(BoldTerrain.above, 68, "höchste Statusleiste")
    }

    /// „2 Sitze passen“ heißt: zwei Kanzeln stehen da. Eine ist schon im Bild.
    func testAsManySeatsAsTheTextSays() {
        for count in 1...6 { XCTAssertEqual(1 + BoldTerrain.extras(count, isOther: false).count, count) }
        for count in 1...2 { XCTAssertEqual(1 + BoldTerrain.extras(count, isOther: true).count, count) }
        XCTAssertTrue(BoldTerrain.extras(0, isOther: false).isEmpty)
        XCTAssertEqual(BoldTerrain.extras(40, isOther: false).count, 5)
        XCTAssertFalse(BoldTerrain.extras(40, isOther: false).contains(BoldTerrain.feet.count - 1), "gehört zum zweiten Revier")
        XCTAssertEqual(BoldTerrain.seats(isDark: false).count, BoldTerrain.feet.count)
        XCTAssertEqual(BoldTerrain.seats(isDark: true).count, BoldTerrain.feet.count)
    }

    /// Der Name steht immer am Seitenrand, im Bild, links vom Schließen-Knopf und nie auf der Kanzel.
    func testNameStandsBesideTheLand() {
        for width in [375, 393, 440] as [CGFloat] {
            for height in [150, 180, 206, 246, 310, 340] as [CGFloat] {
                let size = CGSize(width: width, height: height)
                let roof = BoldTerrain.place(BoldTerrain.roof, in: size)
                for wind in WindDir.allCases {
                    let label = BoldTerrain.ownLabel(in: size, wind: wind, length: 300, lines: 3, line: 21)
                    XCTAssertEqual(label.frame.minX, 20)
                    XCTAssertGreaterThanOrEqual(label.frame.minY, -0.01)
                    XCTAssertLessThanOrEqual(label.frame.maxX, width - 72)
                    XCTAssertTrue(label.frame.maxY <= roof.y || label.frame.maxX < roof.x, "\(width) x \(height), \(wind)")
                }
            }
        }
    }

    /// „Erlengrund“ und „2 Sitze passen“ berühren keines der Geländestücke.
    func testOtherNameKeepsClearOfTheLand() {
        for (width, height) in [(CGFloat(393), CGFloat(310)), (420, 310), (440, 310)] {
            let size = CGSize(width: width, height: height)
            let name = BoldTerrain.place(BoldTerrain.corner, in: size), land = BoldTerrain.place(BoldTerrain.besideCorner, in: size)
            XCTAssertGreaterThanOrEqual(name.x - land.x, 10, "\(width)")
            XCTAssertGreaterThanOrEqual(name.y - land.y, 10, "\(width)")
        }
    }

    /// „Erinnerung auf Wunsch“ und der Preis stehen auseinander, wenn der Platz reicht, und nie enger als das Mindestmaß.
    func testTrialLabelsKeepTheirDistance() {
        XCTAssertEqual(TrialLabels.gap([84, 135, 46], in: 353), 20, accuracy: 0.01)
        XCTAssertEqual(TrialLabels.gap([84, 165, 60], in: 335), 13, accuracy: 0.01)
        XCTAssertEqual(TrialLabels.gap([84, 200, 60], in: 335), TrialLabels.least, accuracy: 0.01)
    }

    /// Die Fahne beginnt am Sitz und zieht dorthin, wohin der Wind den Geruch trägt.
    func testStreakFollowsTheWind() {
        let east = BoldTerrain.streak(side: 0, phase: 0, bearing: 90), south = BoldTerrain.streak(side: 0, phase: 0, bearing: 180)
        XCTAssertEqual(east.first?.x ?? 1, 0, accuracy: 0.001)
        XCTAssertEqual(east.last?.x ?? 0, 1, accuracy: 0.05)
        XCTAssertGreaterThan(south.last?.y ?? 0, 0.5)
    }

    // MARK: Sitzmodell auf „Ich“

    /// Die App rechnet mit derselben Kamera wie das gerenderte Bild: Punkte aus dem Bildprogramm.
    func testSeatModelMatchesThePicture() {
        let known: [(Double, CGPoint)] = [(0, CGPoint(x: 210, y: 127.5)), (90, CGPoint(x: 293.5, y: 184.6)), (225, CGPoint(x: 147.5, y: 230.5))]
        for (bearing, point) in known {
            let own = SeatModel.ground(bearing, 5)
            XCTAssertEqual(own.x, point.x, accuracy: 0.2, "\(bearing)")
            XCTAssertEqual(own.y, point.y, accuracy: 0.2, "\(bearing)")
        }
        XCTAssertNotNil(SeatModel.image(isDark: false))
        XCTAssertNotNil(SeatModel.image(isDark: true))
        XCTAssertNotNil(SeatModel.seat(isDark: false))
        XCTAssertNotNil(SeatModel.seat(isDark: true))
    }

    /// „W 2 Tage“ verdeckt in keiner Richtung den Bogen, bleibt im Bild und berührt keine andere Zahl, auch auf dem kleinen iPhone.
    func testDaysNeverCoverTheRing() {
        for size in [CGSize(width: 70, height: 26), CGSize(width: 84, height: 27), CGSize(width: 96, height: 28)] {
            var boxes: [CGRect] = []
            for wind in WindDir.allCases {
                let middle = SeatModel.badge(wind, size: size)
                let box = CGRect(x: middle.x - size.width / 2, y: middle.y - size.height / 2, width: size.width, height: size.height)
                XCTAssertFalse(SeatModel.edge.contains { box.contains($0) }, "\(wind) \(size)")
                XCTAssertGreaterThanOrEqual(box.minX, SeatModel.sides.lowerBound - 0.01, "\(wind)")
                XCTAssertLessThanOrEqual(box.maxX, SeatModel.sides.upperBound + 0.01, "\(wind)")
                XCTAssertGreaterThan(box.minY, SeatModel.land.minY, "\(wind)")
                XCTAssertLessThan(box.maxY, SeatModel.land.maxY, "\(wind)")
                for other in boxes { XCTAssertFalse(other.intersects(box), "\(wind) \(size)") }
                boxes.append(box)
            }
        }
    }

    /// Alle acht Himmelsrichtungen stehen getrennt voneinander, außerhalb des Kranzes und in der richtigen Lage.
    func testAllEightDirectionsAreReadable() {
        let spots = WindDir.allCases.map { SeatModel.letter($0) }
        for (index, spot) in spots.enumerated() {
            for other in spots.dropFirst(index + 1) { XCTAssertGreaterThan(hypot(spot.x - other.x, spot.y - other.y), 34) }
        }
        XCTAssertLessThan(SeatModel.letter(.n).y, SeatModel.letter(.s).y)
        XCTAssertLessThan(SeatModel.letter(.w).x, SeatModel.letter(.e).x)
    }

    /// Der Wind aus Westen kommt von links und weht zum Sitz.
    func testWindFlowsToTheSeat() {
        let seat = SeatModel.project(0, 0), west = SeatModel.stream(270, side: 0)
        XCTAssertLessThan(west.last?.x ?? 999, west.first?.x ?? 0)
        XCTAssertLessThan(west.first?.x ?? 999, seat.x)
        let arrow = SeatModel.arrow(270)
        XCTAssertGreaterThan(arrow[1].x, arrow[0].x, "Die Spitze zeigt zum Sitz")
    }

    /// Der Sitz steht mit in der Überschrift; ohne jeden Erfolg nur sein Name.
    func testHeadingNamesTheSeat() {
        let west = [WindWin(wind: .w, days: 2), WindWin(wind: .s, days: 1)]
        let text = SeatWins.heading("Eichenkanzel", west, hasAny: true)
        XCTAssertTrue(text.hasPrefix("Eichenkanzel"))
        XCTAssertTrue(text.hasSuffix(SeatWins.sentence(west)))
        XCTAssertEqual(SeatWins.heading("Eichenkanzel", [], hasAny: false), "Eichenkanzel")
        XCTAssertEqual(SeatModelView.days(1), T("me.wins.day.one"))
        XCTAssertEqual(SeatModelView.days(2), T("me.wins.day.other", 2))
    }

    func testPicturesAreBundled() {
        XCTAssertNotNil(BoldTerrain.image(isDark: false))
        XCTAssertNotNil(BoldTerrain.image(isDark: true))
    }
}
