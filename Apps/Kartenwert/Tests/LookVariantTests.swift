import XCTest
import SwiftUI
import PhotoCore
@testable import Kartenwert

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Rechnung hinter Tisch, Farbraum, Kartenfeld und Tagesleiste.
@MainActor
final class LookVariantTests: XCTestCase {
    func testOnlyTestBuildsShowTheNewLook() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: nil, debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(AppData.settingKeys.contains(LookVariant.storageKey))
    }

    // MARK: Tisch

    private typealias Kind = CardTable.Kind

    private var examples: [[Kind]] {
        let sample: [Kind] = [Kind(value: 96), Kind(value: 58), Kind(value: 42, count: 2), Kind(value: 27, count: 3), Kind(value: 6, isCoin: true)]
        var all: [[Kind]] = (1...5).map { Array(sample.prefix($0)) }
        all.append([Kind](repeating: Kind(value: 50), count: 5))
        all.append([Kind](repeating: Kind(value: 50, isCoin: true), count: 5))
        all.append([Kind(value: 9_000), Kind(value: 1), Kind(value: 0.5), Kind(value: 0.2, isCoin: true), Kind(value: 0.1)])
        all.append(Array(sample.prefix(4)) + [Kind(isRest: true)])
        return all
    }

    /// Auf keinem iPhone berührt ein Stück den Rand, und keine Beschriftung liegt unter einem anderen Stück.
    func testNothingTouchesTheEdgeOrCoversACaption() {
        for width: CGFloat in [375, 393, 402, 440] {
            for (number, kinds) in examples.enumerated() {
                for wanted: CGFloat in [232, 180, 112] {
                    let plan = CardTable.plan(kinds, width: width, wanted: wanted, caption: 40)
                    XCTAssertEqual(plan.spots.count, kinds.count)
                    for (index, spot) in plan.spots.enumerated() {
                        XCTAssertGreaterThanOrEqual(spot.box.minX, CardTable.margin - 0.5, "\(number)/\(index) bei \(width)")
                        XCTAssertLessThanOrEqual(spot.box.maxX, width - CardTable.margin + 0.5, "\(number)/\(index) bei \(width)")
                        XCTAssertGreaterThanOrEqual(spot.caption.width, 60, "\(number)/\(index) bei \(width)")
                        XCTAssertLessThanOrEqual(spot.caption.maxY, plan.height + 0.01)
                        for (other, place) in plan.spots.enumerated() where other != index {
                            XCTAssertFalse(place.caption.intersects(spot.caption), "\(number): Texte \(other) und \(index) bei \(width)")
                            XCTAssertFalse(place.box.intersects(spot.caption), "\(number): \(other) verdeckt den Text von \(index) bei \(width)")
                        }
                    }
                }
            }
        }
    }

    func testPictureSizeStillFollowsTheAmount() {
        let plan = CardTable.plan(examples[4], width: 402, wanted: 232, caption: 40)
        let widths = plan.spots.prefix(4).map(\.width)
        XCTAssertEqual(widths, widths.sorted(by: >))
        XCTAssertEqual(Double(widths[1] / widths[0]), (58.0 / 96).squareRoot(), accuracy: 0.01)
        XCTAssertGreaterThan(plan.largest, 170, "Größer als auf der bisherigen Seite mit dem nächsten Schritt")
        XCTAssertTrue(CardTable.plan([], width: 402, wanted: 200, caption: 40).spots.isEmpty)
    }

    /// Der dritte und vierte Name („Lepus Magus“) liegt nie unter einer anderen Karte.
    func testLowerRowIsFree() {
        let plan = CardTable.plan(examples[4], width: 375, wanted: 160, caption: 40)
        for lower in plan.spots.dropFirst(2) {
            for upper in plan.spots.prefix(2) { XCTAssertFalse(lower.box.intersects(upper.box)) }
        }
    }

    func testStartLayoutCanLeaveTheStepBelow() {
        XCTAssertTrue(StartLayout(height: 700).keepsStep, "Bisherige Seite unverändert")
    }

    // MARK: Farbraum

    func testRoomStaysDarkEnoughForWhiteText() {
        let white = CardRoom.of(red: 1, green: 1, blue: 1), red = CardRoom.of(red: 0.66, green: 0.31, blue: 0.36)
        XCTAssertLessThan(white.dim, 0.5, "Eine weiße Karte wird abgedunkelt")
        XCTAssertEqual(white.saturation, 0, accuracy: 0.01, "Grau bleibt grau")
        XCTAssertGreaterThan(red.dim, 0.9)
        XCTAssertGreaterThan(red.saturation, 0.6)
        XCTAssertLessThan(CardRoom.floorBrightness, 0.3)
    }

    func testVividColorsLeadTheRoom() {
        // Drei graue Punkte und ein roter: Der Ton ist rot.
        let mean = CardRoom.mean([128, 128, 128, 255, 128, 128, 128, 255, 128, 128, 128, 255, 220, 20, 20, 255])
        XCTAssertGreaterThan(mean.red, mean.green + 0.2)
        XCTAssertEqual(CardRoom.mean([]).red, 0)
    }

    func testRoomFromPicture() throws {
        let photo = try XCTUnwrap(ScreenshotSupport.photo("sample-7").flatMap { UIImage(data: $0) })
        let room = try XCTUnwrap(CardRoom.of(photo))
        XCTAssertNotNil(room.picture)
        XCTAssertTrue(room.hue > 0.88 || room.hue < 0.08, "Vulcanus ist rot, nicht \(room.hue)")
    }

    func testTurningCardNeverJumps() {
        XCTAssertEqual(TiltedCard.tilt(0), -TiltedCard.turn, accuracy: 0.001)
        XCTAssertEqual(TiltedCard.tilt(90), 90, accuracy: 0.001)
        XCTAssertEqual(TiltedCard.tilt(-90), -90, accuracy: 0.001)
        XCTAssertEqual(TiltedCard.width(260, page: 375), 225, "Der Stift verdeckt keine Ecke")
        XCTAssertEqual(TiltedCard.width(200, page: 402), 200)
    }

    // MARK: Bezahlseite

    func testOpenCardsLieOnDifferentPlacesInsideTheField() {
        let rects = CardField.places.map { CardField.rect(column: $0.column, row: $0.row) }
        for (index, rect) in rects.enumerated() {
            XCTAssertTrue(CGRect(origin: .zero, size: CardField.plane).contains(rect))
            for other in rects.dropFirst(index + 1) { XCTAssertFalse(rect.intersects(other)) }
        }
    }

    func testPayDaysMatchTheCharge() throws {
        let offer = CardPaywall.Offer(id: "y", isYearly: true, price: "29,99 €", perMonth: nil, trialDays: 7)
        let now = Date(timeIntervalSince1970: 1_798_632_000)
        let charge = offer.charge(now: now)
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: now, to: charge).day, 7)
        XCTAssertTrue(offer.terms(now: now).contains(longDateText(charge)), "Leiste und Satz nennen denselben Tag")
        let direct = CardPaywall.Offer(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(direct.charge(now: now), now)

        XCTAssertEqual(PayDays.center(day: 0, count: 8, available: 335), 13)
        XCTAssertEqual(PayDays.center(day: 7, count: 8, available: 335), 322)
        for count in 2...(PayDays.most + 1) {
            let width = PayDays.tileWidth(count: count, available: 335)
            let step = PayDays.center(day: 1, count: count, available: 335) - PayDays.center(day: 0, count: count, available: 335)
            XCTAssertGreaterThanOrEqual(step + 0.01, width, "\(count) Karten überlappen")
        }
        XCTAssertFalse(PayDays.isShown(trialDays: 30))
        XCTAssertEqual(PayDays.sign("29,99\u{00A0}€"), "€")
        XCTAssertEqual(PayDays.sign("US$29.99"), "US$")
        XCTAssertEqual(PayDays.sign("129,99 zł"), "zł")
    }
}
