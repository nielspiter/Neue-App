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
        let small = BoldPhotoMath.place(image: landscape, ends: ends, screen: FangScreen.small)
        XCTAssertEqual(small?.height ?? 0, 250, accuracy: 0.5)
        XCTAssertEqual(small?.shift, 0)
    }

    /// Maul und Schwanzende bleiben auf allen großen iPhones im Bild, und unten bleibt Platz für die Worte.
    func testWholeFishStaysVisible() {
        let turned = CGSize(width: 1024, height: 1536)
        let new = BoldPhotoMath.turned(ends, .clockwise)
        for screen in [CGSize(width: 390, height: 844), CGSize(width: 393, height: 852), CGSize(width: 402, height: 874),
                       CGSize(width: 420, height: 912), CGSize(width: 440, height: 956)] {
            guard let place = BoldPhotoMath.place(image: turned, ends: new, screen: screen) else {
                XCTFail("\(screen)")
                continue
            }
            XCTAssertGreaterThanOrEqual(CGFloat(new.mouthY) * place.full + place.shift, 40, "\(screen)")
            XCTAssertLessThanOrEqual(CGFloat(new.tailY) * place.full + place.shift, place.height - 16, "\(screen)")
            XCTAssertLessThanOrEqual(place.height, screen.height - 306, "\(screen)")
        }
    }

    /// Ein Fisch, der höher ist als der Platz, gehört nicht angeschnitten: Dann gilt die bisherige Karte.
    func testTooTallFishKeepsTheOldCard() {
        let long = FishEnds(mouthX: 0.5, mouthY: 0.01, tailX: 0.5, tailY: 0.99)
        XCTAssertNil(BoldPhotoMath.place(image: CGSize(width: 900, height: 1600), ends: long, screen: CGSize(width: 393, height: 852)))
    }

    func testMinimumLineOnlyCountsWhenItIsInThePicture() {
        let screen = CGSize(width: 393, height: 852)
        let new = BoldPhotoMath.turned(ends, .clockwise)
        guard let place = BoldPhotoMath.place(image: CGSize(width: 1024, height: 1536), ends: new, screen: screen),
              let inside = PhotoMinimum(info: .estimated(low: 49, mid: 52, high: 55), minSize: 26),
              let outside = PhotoMinimum(info: .measured(23), minSize: 60) else { return XCTFail("kein Platz") }
        XCTAssertTrue(BoldPhotoMath.showsMinimum(inside, ends: new, place: place, width: 393))
        XCTAssertFalse(BoldPhotoMath.showsMinimum(outside, ends: new, place: place, width: 393))
    }
}
