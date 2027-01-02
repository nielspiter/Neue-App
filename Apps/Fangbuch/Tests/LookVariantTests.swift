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
                let loose = FangPlan.dayText(plan.chargeDay(today: today)), day = loose.glued
                XCTAssertFalse(day.contains(" "), "das Datum bricht nicht um")
                XCTAssertTrue(plan.condition(hasAmount: false, keepsDate: false, today: today).contains(T("pay.charge.first", loose)), language)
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

    /// Zu jeder Verteilung, auf jedem iPhone: Kein Punkt überdeckt einen anderen, alle liegen in ihrer Zeile und rechts der Spalte mit den
    /// Namen, kein Fang geht verloren.
    func testBiteDotsNeverOverlapAndStayRightOfTheNames() {
        var days: [[Double]] = [[5.55, 19.25, 20.87], [5.35, 5.67], [6.08, 9.2], [0, 0.1, 23.9, 23.98], [5, 5, 5, 5], [5, 5, 5, 5, 5, 5.5, 6.2]]
        days.append(Array(stride(from: 0.0, to: 24.0, by: 0.31)))
        days.append(Array(stride(from: 0.0, to: 24.0, by: 0.12)))
        let names: CGFloat = FangStyle.gutter + BoldBiteMath.column
        for width in [375, 393, 420, 440] as [CGFloat] {
            let plan = BoldBiteMath.plan(lanes: days, width: width, now: 9.683)
            XCTAssertGreaterThan(plan.axis.lowerBound, names)
            XCTAssertEqual(plan.axis.upperBound, width - FangStyle.gutter)
            XCTAssertEqual(plan.lanes.count, days.count)
            for (hours, lane) in zip(days, plan.lanes) {
                XCTAssertEqual(lane.marks.map(\.count).reduce(0, +), hours.count)
                XCTAssertGreaterThanOrEqual(lane.height, BoldBiteMath.row)
                for (index, one) in lane.marks.enumerated() {
                    let y: CGFloat = lane.y(one)
                    let edge: CGFloat = one.radius + BoldBiteMath.rim
                    XCTAssertGreaterThan(one.x - edge, names)
                    XCTAssertGreaterThanOrEqual(y - edge, lane.top)
                    XCTAssertLessThanOrEqual(y + edge, lane.bottom)
                    for other in lane.marks.dropFirst(index + 1) {
                        let away: CGFloat = hypot(one.x - other.x, y - lane.y(other))
                        XCTAssertGreaterThanOrEqual(away, one.radius + other.radius, "\(hours.count) Fänge, Breite \(width)")
                    }
                }
            }
        }
    }

    /// Ein einzelner Fang liegt auf der Höhe von Bild und Name, gleichzeitige stapeln sich zählbar darum, ab fünf in einer Stunde steht ein
    /// Kreis mit Zahl da.
    func testBiteStackedAndCrowded() throws {
        let axis: ClosedRange<CGFloat> = 126...355
        let single = BoldBiteMath.lane(BoldBiteMath.marks([23.5], axis: axis), top: 90)
        XCTAssertEqual(single.y(try XCTUnwrap(single.marks.first)), 90 + BoldBiteMath.row / 2)
        let four = BoldBiteMath.marks([5, 5, 5, 5], axis: axis)
        XCTAssertEqual(four.map(\.level), [0, 1, 2, 3])
        XCTAssertEqual(four.map(\.step), [0, 1, -1, 2])
        XCTAssertTrue(four.allSatisfy { $0.count == 1 && $0.x == four[0].x })
        let five = BoldBiteMath.marks([5, 5.1, 5.2, 5.3, 5.4], axis: axis)
        XCTAssertEqual(five.map(\.count), [5])
        XCTAssertEqual(BoldBiteMath.groups([5, 5.1, 5.2, 5.3, 6.1]).map(\.count), [1, 1, 1, 1, 1], "nicht innerhalb einer Stunde")
    }

    /// „Jetzt“ lässt Punkte frei und beginnt erst unter dem Lineal; die Sonnen enden, wo die Wellen sie noch decken.
    func testBiteNowLineLeavesDotsFree() throws {
        let now = 9.683
        let clear = BoldBiteMath.plan(lanes: [[14]], width: 375, now: now)
        XCTAssertEqual(clear.nowLine, [clear.first...clear.bottom])
        let hit = BoldBiteMath.plan(lanes: [[now]], width: 375, now: now)
        let place = try XCTUnwrap(hit.lanes.first), mark = try XCTUnwrap(place.marks.first)
        XCTAssertEqual(hit.nowLine.count, 2)
        XCTAssertFalse(hit.nowLine.contains { $0.contains(place.y(mark)) })
        XCTAssertLessThan(BoldBiteMath.sunEnd, BoldBiteMath.sky + 10)
        XCTAssertEqual(BoldBiteMath.pieces(from: 0, to: 100, without: [40...60, 10...20, 98...120]), [0...10, 20...40, 60...98])
        XCTAssertEqual(BoldBiteMath.pieces(from: 0, to: 100, without: [0...100]), [])
    }

    /// Ein Zeitraum bricht weder am Leerzeichen noch am Strich um.
    func testBiteSpanStaysInOneLine() {
        let span = BoldBiteMath.unbroken("18–21 Uhr".glued)
        XCTAssertEqual(span, "18\u{2060}–\u{2060}21\u{00A0}Uhr")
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

    private func top(_ screen: CGSize) -> CGFloat { screen.height < 700 ? 20 : 59 }

    /// Maul und Schwanzende bleiben bei jeder Höhe im Bild, auch gespiegelt, und das Foto füllt seine Fläche.
    func testWholeFishStaysVisible() {
        for (name, value) in DemoPhoto.ends {
            let mirrored = FishEnds(mouthX: 1 - value.mouthX, mouthY: value.mouthY, tailX: 1 - value.tailX, tailY: value.tailY)
            for fish in [value, mirrored] {
                for screen in phones {
                    XCTAssertTrue(BoldPhotoMath.fits(image: landscape, ends: fish, screen: screen, top: top(screen)), name)
                    let most = BoldPhotoMath.usual(image: landscape, ends: fish, screen: screen)
                    for height in stride(from: BoldPhotoMath.lowest(screen), through: most, by: 10) { check(fish, height, screen, name) }
                }
            }
        }
    }

    private func check(_ ends: FishEnds, _ height: CGFloat, _ screen: CGSize, _ name: String) {
        let area = CGRect(x: 0, y: 0, width: screen.width, height: height)
        let frame = BoldPhotoMath.frame(image: landscape, ends: ends, box: area.size, top: top(screen))
        XCTAssertTrue(frame.insetBy(dx: -0.5, dy: -0.5).contains(area), "\(name) \(height)")
        // Auch die Mitte des Fischs liegt unter der Statusleiste.
        for point in BoldPhotoMath.points(ends, in: frame) {
            XCTAssertTrue(area.contains(point), "\(name) \(height)")
            XCTAssertGreaterThan(point.y, top(screen) + 40, "\(name) \(height)")
        }
    }

    /// Höhe wie im Entwurf: rund 306 auf dem üblichen iPhone, auf dem kleinsten bleibt Platz für Worte und Knöpfe.
    func testPhotoHeights() {
        let usual = BoldPhotoMath.usual(image: landscape, ends: ends, screen: CGSize(width: 393, height: 852))
        XCTAssertEqual(usual, 306, accuracy: 6)
        for screen in phones {
            let height = BoldPhotoMath.usual(image: landscape, ends: ends, screen: screen)
            XCTAssertLessThanOrEqual(height, screen.height * BoldPhotoMath.share)
            XCTAssertGreaterThanOrEqual(height, BoldPhotoMath.lowest(screen))
            let plain = BoldPhotoMath.usual(image: landscape, ends: nil, screen: screen)
            XCTAssertLessThanOrEqual(plain, screen.height * BoldPhotoMath.share)
        }
        XCTAssertEqual(BoldPhotoMath.usual(image: .zero, ends: nil, screen: phones[0]), BoldPhotoMath.leastSmall, "ohne Bild keine Division durch 0")
    }

    /// Die Linie zwischen den Strichen liegt auf jedem Beispielfoto unter der tiefsten Flosse und vor den Ziffern des Maßbands, auch beim
    /// niedrigsten Foto ganz im Bild.
    func testJoiningLineRunsBelowTheFish() throws {
        // Am Bild gemessen (1536 × 1024): tiefste Flosse und Oberkante der Ziffern.
        let photos: [(name: String, species: FishSpecies, fin: CGFloat, digits: CGFloat)] = [
            ("demo-forelle", .brown_trout, 639, 738), ("demo-forelle-klein", .brown_trout, 560, 690), ("demo-barsch", .perch, 729, 797),
            ("demo-hecht", .pike, 692, 718), ("demo-zander", .zander, 701, 742)
        ]
        let size = CGSize(width: 1536, height: 1024)
        for photo in photos {
            let fish = try XCTUnwrap(DemoPhoto.ends[photo.name])
            let share = PhotoFrame.joinShare(photo.species)
            let bracket = try XCTUnwrap(PhotoFrame.bracket(fish, share: share, in: CGRect(origin: .zero, size: size), box: size))
            XCTAssertGreaterThan(bracket.line.from.y, photo.fin, photo.name)
            XCTAssertLessThan(bracket.line.from.y, photo.digits, photo.name)
            for screen in phones {
                let box = CGSize(width: screen.width, height: BoldPhotoMath.lowest(screen))
                let frame = BoldPhotoMath.frame(image: size, ends: fish, box: box)
                XCTAssertNotNil(PhotoFrame.bracket(fish, share: share, in: frame, box: box), photo.name)
            }
        }
        let low = FishEnds(mouthX: 0.1, mouthY: 0.95, tailX: 0.9, tailY: 0.95)
        XCTAssertNil(PhotoFrame.bracket(low, share: 0.135, in: CGRect(origin: .zero, size: size), box: size), "außerhalb des Bilds keine Linie")
    }

    /// Ein stehender Fisch passt nicht in die Breite: Dann ist das ganze Foto zu sehen.
    func testStandingFishShowsTheWholePhoto() {
        let long = FishEnds(mouthX: 0.5, mouthY: 0.01, tailX: 0.5, tailY: 0.99)
        XCTAssertFalse(BoldPhotoMath.fits(image: CGSize(width: 900, height: 1600), ends: long, screen: CGSize(width: 393, height: 852)))
    }
}
