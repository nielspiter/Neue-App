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

    // MARK: Beißzeit

    private let axes: [ClosedRange<CGFloat>] = [20...355, 20...373, 20...400, 20...420]

    private func ranges(_ marks: [BoldBiteMath.Mark], fish: CGFloat) -> [(level: Int, range: ClosedRange<CGFloat>)] {
        marks.map { mark in
            let left: CGFloat = mark.side == .left ? BoldBiteMath.dot + fish : mark.radius
            let right: CGFloat = mark.side == .right ? BoldBiteMath.dot + fish : mark.radius
            return (mark.level, (mark.x - left)...(mark.x + right))
        }
    }

    /// Zu jeder Stunde, auf jedem iPhone: Kein Zeichen überdeckt ein anderes, kein Fisch liegt auf „Jetzt“ oder ragt über den Tag hinaus,
    /// kein Fang geht verloren.
    func testBiteFishNeverOverlap() {
        var days: [[Double]] = [[5.55, 19.25, 20.87], [5.35, 5.67], [6.08, 9.2], [0, 0.1, 23.9, 23.98], [5, 5, 5, 5], [5, 5, 5, 5, 5, 5.5, 6.2]]
        days.append(Array(stride(from: 0.0, to: 24.0, by: 0.31)))
        days.append(Array(stride(from: 0.0, to: 24.0, by: 0.12)))
        for axis in axes {
            let hour: CGFloat = (axis.upperBound - axis.lowerBound) / 24
            let fish: CGFloat = hour * 0.75
            for now in stride(from: 0.0, through: 24, by: 0.7) {
                let nowX: CGFloat = axis.lowerBound + CGFloat(now) * hour
                for hours in days {
                    let marks = BoldBiteMath.marks(hours, axis: axis, nowX: nowX)
                    XCTAssertEqual(marks.map(\.count).reduce(0, +), hours.count)
                    let places = ranges(marks, fish: fish)
                    for (index, one) in places.enumerated() {
                        for other in places.dropFirst(index + 1) where other.level == one.level {
                            XCTAssertFalse(one.range.overlaps(other.range), "\(hours.count) Fänge, jetzt \(now)")
                        }
                    }
                    for mark in marks where mark.side != .none {
                        let start: CGFloat = mark.side == .right ? mark.x + BoldBiteMath.dot : mark.x - BoldBiteMath.dot - fish
                        XCTAssertGreaterThanOrEqual(start, axis.lowerBound)
                        XCTAssertLessThanOrEqual(start + fish, axis.upperBound)
                        XCTAssertFalse(start < nowX && nowX < start + fish)
                    }
                }
            }
        }
    }

    /// Späte Fänge zeigen nach links, gleichzeitige stehen untereinander, ab fünf in einer Stunde steht ein Kreis mit Zahl da.
    func testBiteLateStackedAndCrowded() {
        let axis: ClosedRange<CGFloat> = 20...355
        XCTAssertEqual(BoldBiteMath.marks([23.5], axis: axis, nowX: 155).map(\.side), [.left])
        XCTAssertEqual(BoldBiteMath.marks([14], axis: axis, nowX: 155).map(\.side), [.right])
        XCTAssertEqual(BoldBiteMath.marks([9.2], axis: axis, nowX: 20 + 9.683 * 335 / 24).map(\.side), [.left], "gleich vor „Jetzt“")
        let four = BoldBiteMath.marks([5, 5, 5, 5], axis: axis, nowX: 155)
        XCTAssertEqual(four.map(\.level), [0, 1, 2, 3])
        XCTAssertTrue(four.allSatisfy { $0.count == 1 && $0.x == four[0].x })
        let five = BoldBiteMath.marks([5, 5.1, 5.2, 5.3, 5.4], axis: axis, nowX: 155)
        XCTAssertEqual(five.map(\.count), [5])
        XCTAssertEqual(five.first?.side, BoldBiteMath.Side.none)
        XCTAssertEqual(BoldBiteMath.groups([5, 5.1, 5.2, 5.3, 6.1]).map(\.count), [1, 1, 1, 1, 1], "nicht innerhalb einer Stunde")
    }

    /// „Jetzt“ lässt Namen und Punkte frei; ein kurzer Name braucht keine Lücke.
    func testBiteNowLineLeavesNamesFree() throws {
        let now = 9.683
        let short = BoldBiteMath.plan(lanes: [[14]], names: [110], width: 375, now: now)
        XCTAssertEqual(short.nowLine.count, 1)
        let long = BoldBiteMath.plan(lanes: [[14]], names: [180], width: 375, now: now)
        let lane = try XCTUnwrap(long.lanes.first)
        XCTAssertFalse(long.nowLine.contains { $0.contains(lane.top + BoldBiteMath.label / 2) })
        let hit = BoldBiteMath.plan(lanes: [[now]], names: [110], width: 375, now: now)
        let place = try XCTUnwrap(hit.lanes.first), mark = try XCTUnwrap(place.marks.first)
        XCTAssertFalse(hit.nowLine.contains { $0.contains(place.y(mark)) })
        XCTAssertLessThan(place.y(mark) + mark.radius, hit.bottom)
        XCTAssertEqual(BoldBiteMath.pieces(from: 0, to: 100, without: [40...60, 10...20, 98...120]), [0...10, 20...40, 60...98])
        XCTAssertEqual(BoldBiteMath.pieces(from: 0, to: 100, without: [0...100]), [])
    }

    /// Nur Arten mit eigenem Bild bekommen es; Vorlesen und Liste nennen jede Uhrzeit, bei vielen Fängen die Zeitfenster.
    func testBiteNeutralFishAndSpokenTimes() {
        XCTAssertTrue(BoldBiteMath.hasOwnPicture(.perch))
        XCTAssertFalse(BoldBiteMath.hasOwnPicture(.other))
        XCTAssertFalse(BoldBiteMath.hasOwnPicture(.rainbow_trout))
        let label: (Double) -> String = { String(Int($0)) }
        XCTAssertEqual(BoldBiteMath.times([5, 9, 14], label: label), "5, 9, 14")
        let many = BoldBiteMath.times([5, 5, 6, 6, 7, 18, 19], label: label)
        XCTAssertTrue(many.contains(T("records.bait.count", 7)), many)
        XCTAssertTrue(many.contains(": 5"), many)
        XCTAssertTrue(many.contains(": 2"), many)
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
