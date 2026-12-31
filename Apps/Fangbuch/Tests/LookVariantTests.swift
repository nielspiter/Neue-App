import XCTest
import CoreGraphics
import PhotoCore
@testable import Fangbuch

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Rechnung hinter Wasserlinie und Foto.
@MainActor
final class LookVariantTests: XCTestCase {
    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: nil, debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(LocalData.keys.contains(LookVariant.storageKey))
    }

    // MARK: Heute

    private let trout = BoldTodayMath.Entry(cm: 52, end: 52, ratio: 0.3592)
    private let perch = BoldTodayMath.Entry(cm: 34, end: 34, ratio: 0.4683)

    func testRecordLeadsThenLength() {
        XCTAssertEqual(BoldTodayMath.leads([34, 52], records: [true, true]), [1, 0])
        XCTAssertEqual(BoldTodayMath.leads([34, 74, 52], records: [true, false, false]), [0, 1])
        XCTAssertEqual(BoldTodayMath.leads([40, 40, 40], records: [false, false, false]), [0, 1], "Gleiche behalten ihre Reihenfolge")
        XCTAssertEqual(BoldTodayMath.leads([], records: []), [])
    }

    func testLongestFishFillsTheWidthAndSmallOnesStaySmall() {
        let plan = BoldTodayMath.plan(width: 393, room: 580, fish: [trout, perch])
        XCTAssertEqual(plan.scale * 52, 349, accuracy: 0.5)
        XCTAssertTrue(plan.isBeside)
        XCTAssertGreaterThanOrEqual(plan.sky, BoldTodayMath.leastSky)
        XCTAssertLessThanOrEqual(plan.sky, BoldTodayMath.mostSky)
        let tiny = BoldTodayMath.plan(width: 393, room: 580, fish: [BoldTodayMath.Entry(cm: 8, end: 8, ratio: 0.4)])
        XCTAssertEqual(tiny.scale, 349.0 / 20, accuracy: 0.01)
    }

    /// Auf dem kleinsten iPhone steht alles über dem Knopf.
    func testFitsTheSmallestPhone() {
        let plan = BoldTodayMath.plan(width: 375, room: 467, fish: [trout, perch])
        let need = BoldTodayMath.need(scale: plan.scale, width: 375, number: plan.numberSize, fish: [trout, perch])
        XCTAssertLessThanOrEqual(plan.sky + need, 468)
        XCTAssertLessThan(plan.sky, BoldTodayMath.openSky, "Gewässer steht dort auf hellem Grund")
    }

    /// Zwei fast gleich lange Fische: Die Worte des zweiten stehen darunter statt daneben.
    func testWordsMoveBelowWhenTheSecondFishIsLong() {
        let pike = BoldTodayMath.Entry(cm: 50, end: 50, ratio: 0.2875)
        XCTAssertFalse(BoldTodayMath.plan(width: 393, room: 580, fish: [trout, pike]).isBeside)
    }

    func testRulerNumbersNeverTouch() {
        for longest in stride(from: 20.0, through: 250, by: 1) {
            let scale = CGFloat(349 / longest)
            XCTAssertGreaterThanOrEqual(CGFloat(BoldTodayMath.step(scale: scale)) * scale, 44, "\(longest)")
            XCTAssertGreaterThanOrEqual(CGFloat(BoldTodayMath.minor(scale: scale)) * scale, 5, "\(longest)")
        }
        XCTAssertEqual(BoldTodayMath.step(scale: 349.0 / 52), 10)
        XCTAssertEqual(BoldTodayMath.minor(scale: 349.0 / 52), 1)
    }

    // MARK: Ergebnis

    private let landscape = CGSize(width: 1536, height: 1024)
    private var ends: FishEnds { DemoPhoto.ends["demo-forelle"]! }

    func testLyingFishStandsUpOnTallPhonesMouthFirst() {
        let screen = CGSize(width: 393, height: 852)
        XCTAssertEqual(BoldPhotoMath.turn(image: landscape, ends: ends, screen: screen), .clockwise)
        let new = BoldPhotoMath.turned(ends, .clockwise)
        XCTAssertEqual(new.mouthY, ends.mouthX, accuracy: 0.0001)
        XCTAssertLessThan(new.mouthY, new.tailY)
        let mirrored = FishEnds(mouthX: 0.9, mouthY: 0.5, tailX: 0.1, tailY: 0.5)
        XCTAssertEqual(BoldPhotoMath.turn(image: landscape, ends: mirrored, screen: screen), .counterclockwise)
        let back = BoldPhotoMath.turned(mirrored, .counterclockwise)
        XCTAssertEqual(back.mouthY, 0.1, accuracy: 0.0001)
        XCTAssertLessThan(back.mouthY, back.tailY)
    }

    func testNoTurnOnTheSmallPhoneOrForPortraitPhotos() {
        XCTAssertNil(BoldPhotoMath.turn(image: landscape, ends: ends, screen: FangScreen.small))
        XCTAssertNil(BoldPhotoMath.turn(image: CGSize(width: 1024, height: 1536), ends: ends, screen: CGSize(width: 393, height: 852)))
        XCTAssertTrue(BoldPhotoMath.fits(image: landscape, ends: ends, reach: 0...1, screen: FangScreen.small))
        let usual = BoldPhotoMath.usual(image: landscape, ends: ends, reach: 0...1, screen: FangScreen.small)
        XCTAssertLessThanOrEqual(usual, FangScreen.small.height * 0.42 + 0.5)
        XCTAssertGreaterThanOrEqual(usual, BoldPhotoMath.leastLying)
    }

    private let turnedSize = CGSize(width: 1024, height: 1536)

    /// Maul, Schwanzende und die letzte Linie bleiben bei jeder Höhe im Bild, und das Foto füllt seine Fläche.
    func testWholeFishStaysVisible() {
        for (name, value) in DemoPhoto.ends {
            let new = BoldPhotoMath.turned(value, .clockwise)
            for screen in [CGSize(width: 375, height: 812), CGSize(width: 393, height: 852), CGSize(width: 440, height: 956)] {
                XCTAssertTrue(BoldPhotoMath.fits(image: turnedSize, ends: new, reach: 0...1, screen: screen), name)
                let most = BoldPhotoMath.usual(image: turnedSize, ends: new, reach: 0...1, screen: screen)
                for height in stride(from: BoldPhotoMath.leastStanding, through: most, by: 20) {
                    check(turnedSize, new, 0...1, height, screen, name)
                }
            }
            let most = BoldPhotoMath.usual(image: landscape, ends: value, reach: 0...1, screen: FangScreen.small)
            for height in stride(from: BoldPhotoMath.leastLying, through: most, by: 10) {
                check(landscape, value, 0...1, height, FangScreen.small, name)
            }
        }
    }

    private func check(_ image: CGSize, _ ends: FishEnds, _ reach: ClosedRange<CGFloat>, _ height: CGFloat, _ screen: CGSize, _ name: String) {
        let box = BoldPhotoMath.box(image: image, ends: ends, reach: reach, height: height, screen: screen)
        let frame = BoldPhotoMath.frame(image: image, ends: ends, reach: reach, box: box)
        let area = CGRect(origin: .zero, size: box)
        XCTAssertTrue(frame.insetBy(dx: -0.5, dy: -0.5).contains(area), "\(name) \(height)")
        for share in [0, 1, reach.upperBound] {
            XCTAssertTrue(area.contains(BoldPhotoMath.point(ends, share, in: frame)), "\(name) \(height) \(share)")
        }
    }

    /// Ein Fisch, der höher ist als der Platz, gehört nicht angeschnitten: Dann gilt die bisherige Karte.
    func testTooTallFishKeepsTheOldCard() {
        let long = FishEnds(mouthX: 0.5, mouthY: 0.01, tailX: 0.5, tailY: 0.99)
        XCTAssertFalse(BoldPhotoMath.fits(image: CGSize(width: 900, height: 1600), ends: long, reach: 0...1, screen: CGSize(width: 393, height: 852)))
    }

    /// Untermaßig: Die Linie des Schonmaßes liegt hinter dem Schwanz und muss trotzdem im Foto stehen, stehend wie liegend.
    func testMinimumLineBehindTheTailIsInThePicture() {
        guard let small = DemoPhoto.ends["demo-forelle-klein"], let minimum = PhotoMinimum(info: .measured(23), minSize: 26) else {
            return XCTFail("kein Beispiel")
        }
        let screen = CGSize(width: 393, height: 852)
        let new = BoldPhotoMath.turned(small, .clockwise)
        let reach = BoldPhotoMath.reach(new, minimum: minimum.share, span: nil)
        XCTAssertEqual(reach.upperBound, minimum.share, accuracy: 0.0001)
        XCTAssertTrue(BoldPhotoMath.fits(image: turnedSize, ends: new, reach: reach, screen: screen))
        check(turnedSize, new, reach, 400, screen, "stehend")
        let lying = BoldPhotoMath.reach(small, minimum: minimum.share, span: nil)
        XCTAssertTrue(BoldPhotoMath.fits(image: landscape, ends: small, reach: lying, screen: FangScreen.small))
        check(landscape, small, lying, 200, FangScreen.small, "liegend")
    }

    /// Liegt das Schonmaß neben dem Foto, zählt nur der Fisch.
    func testMinimumOutsideThePhotoIsLeftOut() {
        let new = BoldPhotoMath.turned(ends, .clockwise)
        XCTAssertEqual(BoldPhotoMath.reach(new, minimum: 60.0 / 23, span: nil), 0...1)
        XCTAssertEqual(BoldPhotoMath.reach(new, minimum: 0.5, span: nil), 0...1)
    }
}
