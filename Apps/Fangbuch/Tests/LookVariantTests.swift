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
        XCTAssertFalse(plan.isTight)
        XCTAssertGreaterThanOrEqual(plan.sky, BoldTodayMath.leastSky)
        XCTAssertLessThanOrEqual(plan.sky, BoldTodayMath.mostSky)
        let tiny = BoldTodayMath.plan(width: 393, room: 580, fish: [BoldTodayMath.Entry(cm: 8, end: 8, ratio: 0.4)])
        XCTAssertEqual(tiny.scale, 349.0 / 20, accuracy: 0.01)
    }

    /// Auf dem kleinsten iPhone steht alles über dem Knopf.
    func testFitsTheSmallestPhone() {
        let plan = BoldTodayMath.plan(width: 375, room: 467, fish: [trout, perch])
        let need = BoldTodayMath.need(scale: plan.scale, number: plan.numberSize, isTight: plan.isTight, fish: [trout, perch])
        XCTAssertLessThanOrEqual(plan.sky + need, 468)
        XCTAssertTrue(plan.isTight)
        XCTAssertGreaterThan(plan.scale * 52, 331 * 0.7, "der Fisch bleibt groß")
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

    // MARK: Bezahlseite

    /// Der Fisch liegt samt Band vor dem Ende des Maßbands, und daneben haben die Worte Platz, auf jedem iPhone und bei jeder Art.
    func testPaywallSceneFitsTheWidth() {
        for width in [375, 393, 420, 440] as [CGFloat] {
            for info in [ExampleCatch.info, LengthInfo.estimated(low: 8, mid: 9, high: 10), LengthInfo.estimated(low: 95, mid: 100, high: 105)] {
                for size in BoldPaySize.all {
                    let layout = BoldPayLayout(width: width, info: info, size: size)
                    let free = width - BoldTodayMath.left * 2
                    XCTAssertGreaterThan(layout.fish, 0)
                    XCTAssertLessThanOrEqual(layout.band?.upperBound ?? 0, free * size.share + 0.01)
                    XCTAssertGreaterThanOrEqual(CGFloat(BoldTodayMath.step(scale: layout.scale)) * layout.scale, 44)
                    if size.isBeside { XCTAssertGreaterThan(layout.besideRoom, 110) }
                }
            }
        }
        let example = BoldPayLayout(width: 420, info: ExampleCatch.info, size: .full)
        XCTAssertEqual(example.scale * 40, 376, accuracy: 0.01, "Das Maßband reicht bis 40, das Band endet bei 38")
    }

    /// Eine Bedingung mit allem; stehen Betrag und Verlängerung fest am Knopf, stehen sie im Text darüber nicht noch einmal.
    func testPaywallConditionIsCompleteAndSaidOnce() throws {
        let defaults = UserDefaults.standard, before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        let today = try XCTUnwrap(FangClock.day("2026-06-13"))
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            defaults.set(language, forKey: FangLanguage.key)
            XCTAssertNotEqual(T("pay.cancelAnytime"), "pay.cancelAnytime", language)
            for plan in FangPlan.samples(AppRecipe.config.subscriptions) {
                let whole = plan.condition(hasAmount: true, today: today), rest = plan.condition(hasAmount: false, today: today)
                let day = FangPlan.dayText(plan.chargeDay(today: today))
                XCTAssertTrue(whole.contains(plan.renewalLine), whole)
                XCTAssertFalse(rest.contains(plan.price.glued), rest)
                for text in [whole, rest] {
                    XCTAssertTrue(text.contains(T("pay.cancelAnytime")), text)
                    XCTAssertTrue(text.contains(T("pay.charge.first", day)), text)
                    XCTAssertEqual(text.contains(T("pay.trial.short", 7)), plan.trialDays > 0, text)
                }
            }
        }
    }

    // MARK: Ergebnis

    private let landscape = CGSize(width: 1536, height: 1024)
    private var ends: FishEnds { DemoPhoto.ends["demo-forelle"]! }

    private let phones = [CGSize(width: 375, height: 667), CGSize(width: 375, height: 812), CGSize(width: 393, height: 852), CGSize(width: 440, height: 956)]

    /// Maul, Schwanzende und die letzte Linie bleiben bei jeder Höhe im Bild, und das Foto füllt seine Fläche.
    func testWholeFishStaysVisible() {
        for (name, value) in DemoPhoto.ends {
            for screen in phones {
                XCTAssertTrue(BoldPhotoMath.fits(image: landscape, ends: value, reach: BoldPhotoMath.Reach(), screen: screen), name)
                let most = BoldPhotoMath.usual(image: landscape, ends: value, reach: BoldPhotoMath.Reach(), screen: screen)
                for height in stride(from: BoldPhotoMath.lowest(screen), through: most, by: 10) {
                    check(value, BoldPhotoMath.Reach(), height, screen, name)
                }
            }
        }
    }

    private func check(_ ends: FishEnds, _ reach: BoldPhotoMath.Reach, _ height: CGFloat, _ screen: CGSize, _ name: String) {
        let area = CGRect(x: 0, y: 0, width: screen.width, height: height)
        let frame = BoldPhotoMath.frame(image: landscape, ends: ends, reach: reach, box: area.size)
        XCTAssertTrue(frame.insetBy(dx: -0.5, dy: -0.5).contains(area), "\(name) \(height)")
        for share in [0, 1, reach.last] {
            XCTAssertTrue(area.contains(BoldPhotoMath.point(ends, share, in: frame)), "\(name) \(height) \(share)")
        }
    }

    /// Das Foto ist höher und der Fisch größer als auf der bisherigen Karte (244 Punkte hoch, Bild so breit wie das iPhone).
    func testPhotoAndFishAreLargerThanBefore() {
        let screen = CGSize(width: 393, height: 852)
        let reach = BoldPhotoMath.reach(ends, minimum: 0.5, span: 0.94...1.06)
        XCTAssertEqual(reach.trail, BoldPhotoMath.trail)
        let height = BoldPhotoMath.usual(image: landscape, ends: ends, reach: reach, screen: screen)
        XCTAssertGreaterThan(height, 270)
        let box = CGSize(width: screen.width, height: height)
        XCTAssertGreaterThan(BoldPhotoMath.frame(image: landscape, ends: ends, reach: reach, box: box).width, 393 * 1.08)
    }

    /// Eine Schätzung zeigt das Foto höchstens 298 hoch, der Fisch bleibt ganz im Bild.
    func testGuessKeepsThePhotoLow() {
        for screen in phones {
            let reach = BoldPhotoMath.reach(ends, minimum: 0.5, span: 0.94...1.06)
            let height = BoldPhotoMath.usual(image: landscape, ends: ends, reach: reach, screen: screen, isGuess: true)
            XCTAssertLessThanOrEqual(height, 298)
            XCTAssertGreaterThanOrEqual(height, 200)
            check(ends, reach, height, screen, "geschätzt")
            check(ends, reach, BoldPhotoMath.lowest(screen), screen, "geschätzt, niedrig")
        }
        let screen = CGSize(width: 393, height: 852)
        let measured = BoldPhotoMath.usual(image: landscape, ends: ends, reach: BoldPhotoMath.Reach(), screen: screen)
        let guessed = BoldPhotoMath.usual(image: landscape, ends: ends, reach: BoldPhotoMath.Reach(), screen: screen, isGuess: true)
        XCTAssertEqual(guessed, min(measured, 298))
    }

    /// Ein stehender Fisch passt nicht in die Breite: Dann gilt die bisherige Karte.
    func testStandingFishKeepsTheOldCard() {
        let long = FishEnds(mouthX: 0.5, mouthY: 0.01, tailX: 0.5, tailY: 0.99)
        XCTAssertNil(BoldPhotoMath.shown(image: CGSize(width: 900, height: 1600), ends: long, info: .measured(50), minSize: 26,
                                         screen: CGSize(width: 393, height: 852)))
    }

    /// Untermaßig: Die Linie des Schonmaßes liegt hinter dem Schwanz und steht mit deutlichem Abstand zum Rand im Foto, auch gespiegelt.
    func testMinimumLineBehindTheTailKeepsItsDistance() throws {
        let small = try XCTUnwrap(DemoPhoto.ends["demo-forelle-klein"])
        let mirrored = FishEnds(mouthX: 1 - small.mouthX, mouthY: small.mouthY, tailX: 1 - small.tailX, tailY: small.tailY)
        for screen in phones {
            for value in [small, mirrored] {
                let reach = try XCTUnwrap(BoldPhotoMath.shown(image: landscape, ends: value, info: .measured(23), minSize: 26, screen: screen))
                XCTAssertEqual(reach.last, 26.0 / 23, accuracy: 0.0001)
                let height = BoldPhotoMath.usual(image: landscape, ends: value, reach: reach, screen: screen)
                check(value, reach, height, screen, "klein")
                let box = CGSize(width: screen.width, height: height)
                let line = BoldPhotoMath.point(value, reach.last, in: BoldPhotoMath.frame(image: landscape, ends: value, reach: reach, box: box))
                XCTAssertGreaterThan(min(line.x, screen.width - line.x), 44)
            }
        }
    }

    /// Das Schild steht unter dem Maßband, die Hand bleibt frei.
    func testMinimumLabelSitsBelowTheTape() throws {
        for screen in phones {
            let reach = BoldPhotoMath.reach(ends, minimum: 0.5, span: nil)
            let box = CGSize(width: screen.width, height: BoldPhotoMath.usual(image: landscape, ends: ends, reach: reach, screen: screen))
            let frame = BoldPhotoMath.frame(image: landscape, ends: ends, reach: reach, box: box)
            let label = try XCTUnwrap(PhotoFrame.lowLabel(ends, share: 0.5, in: frame, box: box, scale: 1))
            XCTAssertGreaterThan(label.y - 14, frame.minY + frame.height * 771 / 1024 - 1, "\(screen.width)")
        }
    }

    /// Liegt das Schonmaß neben dem Foto, zählt nur der Fisch.
    func testMinimumOutsideThePhotoIsLeftOut() {
        XCTAssertEqual(BoldPhotoMath.reach(ends, minimum: 60.0 / 23, span: nil), BoldPhotoMath.Reach())
        XCTAssertEqual(BoldPhotoMath.reach(ends, minimum: 0.5, span: nil), BoldPhotoMath.Reach())
    }
}
