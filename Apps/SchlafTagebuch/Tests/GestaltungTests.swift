import SwiftUI
import XCTest
@testable import SchlafTagebuch

/// Neue Gestaltung zum Vergleichen: Schalter nur in Testversionen, Maße der drei Bilder.
@MainActor
final class GestaltungTests: XCTestCase {
    /// Fläche ohne Statusleiste und Menü: iPhone SE, 16, Air, Pro Max.
    private let screens = [CGSize(width: 375, height: 597), CGSize(width: 393, height: 708), CGSize(width: 420, height: 760),
                           CGSize(width: 440, height: 810)]

    func testTheSwitchNeverShowsInTheStore() {
        XCTAssertFalse(LookVariant.isSwitchable(receipt: "receipt", isDebug: false, isOffered: true), "App Store")
        XCTAssertFalse(LookVariant.isSwitchable(receipt: nil, isDebug: false, isOffered: true))
        XCTAssertTrue(LookVariant.isSwitchable(receipt: "sandboxReceipt", isDebug: false, isOffered: true), "TestFlight")
        XCTAssertFalse(LookVariant.isSwitchable(receipt: "sandboxReceipt", isDebug: true, isOffered: false), "Vor dem Einreichen abgeschaltet")
        XCTAssertEqual(LookVariant.make("bold", isSwitchable: true), .bold)
        XCTAssertEqual(LookVariant.make("bold", isSwitchable: false), .classic, "Auch ein gespeicherter Wert gilt im Store nicht")
        XCTAssertEqual(LookVariant.make("", isSwitchable: true), .classic, "Bisher ist Standard")
        XCTAssertEqual(LookVariant.make("anders", isSwitchable: true), .classic)
    }

    func testThePhotoCoversTheSky() {
        for size in screens {
            for horizon in [240, size.height * 0.69, size.height + 60] {
                let height = DawnPicture<EmptyView>.photoHeight(width: size.width, horizon: horizon)
                XCTAssertGreaterThanOrEqual(height * Valley.horizon / Valley.photo.height, horizon, "Himmel bis oben")
                XCTAssertGreaterThanOrEqual(height * Valley.photo.width / Valley.photo.height, size.width - 0.01, "Bis zu beiden Rändern")
            }
        }
    }

    func testTheSunIsALargeButtonBelowTheText() {
        for size in screens {
            for text in [CGFloat(190), 235, 330] {
                let plan = DawnNight.make(size: size, text: text, isSet: false, isBig: false)
                let top = plan.horizon - plan.lift - plan.radius
                XCTAssertGreaterThanOrEqual(top, text + 55, "Die Sonne berührt die Schrift nicht")
                XCTAssertGreaterThanOrEqual(plan.radius, 83.9, "Immer eine große Tippfläche")
                XCTAssertLessThan(plan.radius * 2, size.width)
            }
        }
        let air = DawnNight.make(size: screens[2], text: 234, isSet: false, isBig: false)
        XCTAssertEqual(air.radius, 150, accuracy: 1, "Wie in der Vorlage")
        XCTAssertEqual(air.horizon, 524, accuracy: 2)
        XCTAssertEqual(Double(air.lift + air.radius), 2 * Double(air.radius) * DawnNight.visible, accuracy: 0.01, "Tippfläche = sichtbare Sonne")
    }

    func testTheSetSunSinksAndLeavesRoomForTheSteps() {
        for size in screens {
            let plan = DawnNight.make(size: size, text: 310, isSet: true, isBig: false)
            XCTAssertLessThan(plan.lift, 0, "Hinter dem Kamm")
            XCTAssertGreaterThan(plan.lift + plan.radius, 0, "Ein Rand bleibt zu sehen")
            XCTAssertGreaterThanOrEqual(plan.below, DawnNight.setContent, "Knopf, Satz und Nebenwege passen")
            XCTAssertEqual(plan.horizon + plan.below, size.height, accuracy: 0.5, "Alles im ersten Bild")
        }
    }

    func testTheLargestTypePushesTheHorizonDown() {
        let plan = DawnNight.make(size: screens[0], text: 700, isSet: false, isBig: true)
        XCTAssertGreaterThan(plan.horizon - plan.lift - plan.radius, 700)
        XCTAssertGreaterThanOrEqual(plan.radius, 109.9)
    }

    func testTheWeekStaysInsideTheMargins() {
        for size in screens {
            for count in [1, 2, 7, 9] {
                let plan = DawnWeek.make(width: size.width, height: size.height - 58, text: 110, count: count)
                XCTAssertGreaterThanOrEqual(plan.x(0) - plan.radius, Metrics.side - 0.01)
                XCTAssertLessThanOrEqual(plan.x(count - 1) + plan.radius, size.width - Metrics.side + 0.01)
                XCTAssertGreaterThan(plan.step, 2 * plan.radius, "Luft zwischen den Sonnen")
                XCTAssertGreaterThan(plan.horizon - plan.lift(5) - plan.radius, 110, "Unter dem Satz")
                let lifts = (1...5).map { plan.lift($0) }
                XCTAssertEqual(lifts, lifts.sorted(), "Je besser, desto höher")
                XCTAssertGreaterThan(plan.lift(1) + plan.radius, 0, "Auch „Schlecht“ ist zu sehen")
            }
        }
    }

    func testNightsStandInOrderOfTheirBedtime() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna") ?? .current
        // Tag, Stunde, Gefühl
        let samples = [(3, 0, 2), (3, 23, 4), (5, 1, 3), (5, 22, 5)]
        let facts = try samples.map { day, hour, feeling -> NightFacts in
            let bed = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour)))
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: feeling, bedZone: calendar.timeZone)
        }
        let nights = DawnWeek.order(facts, calendar: calendar)
        XCTAssertEqual(nights.map(\.feeling), [5, 4, 2, 3], "22, 23, 0, 1 Uhr")
        XCTAssertEqual(nights.map(\.isEarly), [true, true, false, false])
        let plan = DawnWeek.make(width: 420, height: 702, text: 110, count: 4)
        XCTAssertEqual(try XCTUnwrap(plan.middle(nights)), 210, accuracy: 0.01)
        XCTAssertNil(plan.middle(Array(nights.prefix(2))), "Nur eine Art: keine Trennlinie")
        XCTAssertTrue(DawnWeek.order([], calendar: calendar).isEmpty)
    }

    func testWordsInThePictureNeverCoverASun() {
        let plan = DawnWeek.make(width: 420, height: 702, text: 110, count: 7)
        let example = [4, 4, 5, 3, 4, 2, 2], reverse = [2, 2, 4, 3, 5, 4, 4], full = [5, 5, 5, 5, 5, 5, 5]
        XCTAssertTrue(plan.isFree(3, trailing: true, feelings: example, width: 420))
        XCTAssertFalse(plan.isFree(3, trailing: true, feelings: reverse, width: 420))
        XCTAssertTrue(plan.isFree(3, trailing: false, feelings: reverse, width: 420))
        XCTAssertFalse(plan.isFree(5, trailing: true, feelings: full, width: 420))
        XCTAssertFalse(plan.isFree(5, trailing: false, feelings: full, width: 420), "Dann entfällt das Wort")
    }

    func testPlusSunsKeepTheirDistance() {
        for width in [CGFloat(375), 393, 420, 440] {
            for plan in [DawnPlus.large, .medium, .small, .compact, .tiny] {
                let gap = (DawnPlus.centers[1] - DawnPlus.centers[0]) * width - 2 * plan.fitting(width: width)
                XCTAssertGreaterThanOrEqual(gap, 11.9)
            }
        }
        let lifts = stride(from: 1.0, through: 5.0, by: 0.5).map { DawnPlus.lift($0) }
        XCTAssertEqual(lifts, lifts.sorted(), "Je besser, desto höher")
        XCTAssertEqual(DawnPlus.lift(4), 0.8, accuracy: 0.001)
        for lift in lifts { XCTAssertGreaterThan(DawnPlus.wordLift(lift), 0, "Das Wort steht über dem Kamm") }
    }
}
