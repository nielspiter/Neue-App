import XCTest
import PhotoCore
@testable import BibelGlaube

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Rechnung hinter dem großen Buch.
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Auf jedem Bildschirm und bei jeder Kapitelzahl bleiben die Blattspitzen unter dem Vers und der Falz über dem Plan.
    func testBigBookStaysBetweenVerseAndPlan() {
        for width in [320, 375, 393, 440] as [CGFloat] {
            for height in [190, 260, 350, 480] as [CGFloat] {
                let frame = BoldBook.frame(room: CGSize(width: width, height: height))
                XCTAssertEqual(frame.width / frame.height, BookTips.size.width / BookTips.size.height, accuracy: 0.001)
                XCTAssertLessThanOrEqual(frame.minY + frame.height * BoldBook.fold, height + 0.01)
                for tip in BookTips.all.flatMap({ $0 }) {
                    let y = frame.minY + min(tip.front.y, tip.back.y) / BookTips.size.height * frame.height
                    XCTAssertGreaterThanOrEqual(y, 0, "\(width) x \(height)")
                }
            }
        }
    }

    func testLongVersesAreSmaller() {
        XCTAssertGreaterThan(BoldBook.verse(count: 60, isLow: false), BoldBook.verse(count: 150, isLow: false))
        XCTAssertGreaterThan(BoldBook.verse(count: 150, isLow: false), BoldBook.verse(count: 250, isLow: false))
        XCTAssertLessThan(BoldBook.verse(count: 60, isLow: true), BoldBook.verse(count: 60, isLow: false))
    }

    /// Die Zeitleiste verspricht die Erinnerung nur, wenn sie kommen kann, und rechnet mit der Probezeit des Produkts.
    func testTrialTimeline() {
        let now = Date(timeIntervalSince1970: 1_798_372_800) // 27. Dezember 2026
        XCTAssertEqual(PlusText.steps(trialDays: 7, reminds: true, now: now).count, 3)
        XCTAssertEqual(PlusText.steps(trialDays: 7, reminds: false, now: now).count, 2)
        XCTAssertEqual(PlusText.steps(trialDays: 2, reminds: true, now: now).count, 2)
        XCTAssertTrue(PlusText.steps(trialDays: 0, reminds: true, now: now).isEmpty)
        let last = PlusText.steps(trialDays: 7, reminds: true, now: now).last?.spoken ?? ""
        XCTAssertTrue(last.contains(PlusText.day(PlusText.chargeDay(trialDays: 7, now: now))))
    }

    func testDaysToCome() {
        XCTAssertEqual(PlanStand.toCome(length: 30, done: 4), 25)
        XCTAssertEqual(PlanStand.toCome(length: 30, done: 29), 0)
        XCTAssertEqual(PlanStand.toCome(length: 0, done: 0), 0)
    }
}
