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

    /// In jeder Reihe beginnen alle Texte auf einer Höhe, jeder mit demselben Einzug, und die oberen Stücke haben Abstand.
    func testCaptionsShareLinesAndIndent() {
        for width: CGFloat in [375, 402, 440] {
            for kinds in examples where kinds.count > 1 {
                let spots = CardTable.plan(kinds, width: width, wanted: 232, caption: 40).spots
                XCTAssertEqual(spots[0].caption.minY, spots[1].caption.minY, accuracy: 0.01)
                XCTAssertGreaterThanOrEqual(spots[1].box.minX - spots[0].box.maxX, CardTable.topGap - 0.01)
                XCTAssertEqual(spots[0].caption.minX, KWStyle.side, accuracy: 0.01, "Linie der Summe")
                for spot in spots { XCTAssertEqual(spot.caption.minX - spot.box.minX, CardTable.indent, accuracy: 0.01) }
                for spot in spots.dropFirst(2) { XCTAssertEqual(spot.caption.minY, spots[2].caption.minY, accuracy: 0.01) }
            }
        }
    }

    /// Untere Reihe nach Wert: 42, 27, 6 von links nach rechts.
    func testLowerRowIsSortedByValue() {
        for width: CGFloat in [375, 402, 440] {
            let left = CardTable.plan(examples[4], width: width, wanted: 200, caption: 40).spots.dropFirst(2).map(\.box.minX)
            XCTAssertEqual(left, left.sorted())
        }
    }

    func testAllNamesShareOneSize() {
        XCTAssertEqual(CardTable.titleScale([], size: 13), 1)
        XCTAssertEqual(CardTable.titleScale([(text: "Ada", width: 200)], size: 13), 1)
        XCTAssertEqual(CardTable.titleScale([(text: "Ada", width: 200), (text: "Ein sehr langer Name einer Karte", width: 40)], size: 13), 0.85)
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

    /// Nebentext auf dem hellsten möglichen Grund (graue Karte) hat mindestens 4,5:1.
    func testQuietTextIsReadableOnTheRoom() {
        func light(_ value: Double) -> Double { value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
        let hex = KWStyle.muteOnColorHex
        let red = light(Double((hex >> 16) & 0xFF) / 255), green = light(Double((hex >> 8) & 0xFF) / 255), blue = light(Double(hex & 0xFF) / 255)
        let text = 0.2126 * red + 0.7152 * green + 0.0722 * blue
        XCTAssertGreaterThan((text + 0.05) / (light(CardRoom.floorBrightness) + 0.05), 7)
    }

    func testFadeHasNoEdge() {
        XCTAssertEqual(CardRoom.eased(0), 0)
        XCTAssertEqual(CardRoom.eased(1), 1)
        XCTAssertLessThan(CardRoom.eased(0.1), 0.03)
        XCTAssertGreaterThan(CardRoom.eased(0.9), 0.97)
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

    /// Kleines iPhone: Die offenen Karten passen zwischen Uhr und Übergang und liegen rechts vom Kreuz, ohne Schleier.
    func testFlatFieldShowsWholeCards() {
        XCTAssertFalse(CardField.isFlat(inset: 106, height: 400))
        for height: CGFloat in [124, 144, 164] {
            XCTAssertTrue(CardField.isFlat(inset: 64, height: height))
            let scale = CardField.flatScale(inset: 64, height: height), top = CardField.flatTop(inset: 64)
            XCTAssertLessThanOrEqual(top + 156 * scale, height * 0.9 + 0.01)
            XCTAssertLessThan(height * 0.9, height * CardField.flatFade + 5)
            // Alle drei sind bei Maßstab 1 höchstens 340 breit.
            XCTAssertGreaterThan(187.5 + 18 - 170 * scale, 64, "Kreuz frei")
            XCTAssertLessThan(187.5 + 18 + 170 * scale, 375)
        }
        XCTAssertEqual(CardField.shade(inset: 64, height: 144).last?.location ?? 0, 42 / 144, accuracy: 0.01)
        XCTAssertFalse(CardField.flatPlaces.contains { CardField.fades(column: $0.column, row: $0.row) })
    }

    /// Wo das Feld in den hellen Grund übergeht, zeigen die Rückseiten keinen hellen Kreis; die offenen Karten liegen davor.
    func testFadingCardsHaveNoLightCircle() {
        XCTAssertTrue(CardField.fades(column: 2, row: 4))
        XCTAssertTrue((0..<CardField.columns).allSatisfy { CardField.fades(column: $0, row: 5) })
        XCTAssertFalse(CardField.places.contains { CardField.fades(column: $0.column, row: $0.row) })
        XCTAssertNotNil(CardTile.quietBack)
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
        // Die Glocke liegt fünf Tage nach heute, zwei Tage vor der Abbuchung.
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: now, to: offer.reminder(now: now)).day, 5)
        let first = PayDays.center(day: 1, count: 8, available: 335) - PayDays.center(day: 0, count: 8, available: 335)
        let next = PayDays.center(day: 2, count: 8, available: 335) - PayDays.center(day: 1, count: 8, available: 335)
        XCTAssertEqual(first, next, accuracy: 0.01, "Alle Karten haben denselben Abstand")
        XCTAssertFalse(PayDays.isShown(trialDays: 30))
        XCTAssertEqual(PayDays.sign("29,99\u{00A0}€"), "€")
        XCTAssertEqual(PayDays.sign("US$29.99"), "US$")
        XCTAssertEqual(PayDays.sign("129,99 zł"), "zł")
    }
}
