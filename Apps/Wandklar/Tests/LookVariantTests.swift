import CoreGraphics
import PhotoCore
import SwiftData
import XCTest
@testable import Wandklar

/// Neue Gestaltung von „Prüfen“ (`LookVariant.bold`): der Schalter, die Auswahl und Lage der Kringel und der Ernstfall.
@MainActor
final class LookVariantTests: XCTestCase {
    private func demo(_ change: (inout MoldAnalysis) -> Void = { _ in }) throws -> MoldAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMold", withExtension: "json"))
        var analysis = try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: url))
        analysis.areaCm2 = 400
        change(&analysis)
        return analysis
    }

    private func memory() throws -> ModelContext {
        ModelContext(try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    private func spot(_ outlines: [Outline?], _ analysis: MoldAnalysis, _ context: ModelContext) -> Spot {
        let spot = Spot(room: .living, label: "", kind: .mold)
        context.insert(spot)
        for (index, outline) in outlines.enumerated() {
            let date = Date.now.addingTimeInterval(Double(index - outlines.count) * 7 * 86_400)
            let check = SpotCheck(analysis: analysis, photo: nil, date: date, outline: outline, dateSource: .camera)
            context.insert(check)
            check.spot = spot
        }
        return spot
    }

    private func moved(_ outline: Outline, x: CGFloat, y: CGFloat) -> Outline {
        Outline(points: outline.points.map { CGPoint(x: $0.x + x, y: $0.y + y) }, aspect: outline.aspect)
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let suite = "wandklar.tests.look"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        let context = try memory()
        LocalData.deleteAll(context: context, badges: BadgeStore(badges: AppRecipe.badges, storageKey: "tests.look.badges"),
                            reminders: ReminderCenter(system: FakeReminders(.sure)), defaults: defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
    }

    // MARK: Kringel

    func testOnlyComparableRingsAndAtMostThree() {
        let corner = DemoOutline.corner, other = DemoOutline.wardrobe[0]
        XCTAssertEqual(RingPick.positions([corner[0]]), [0], "ein Foto, ein Kringel")
        XCTAssertEqual(RingPick.positions([corner[0], corner[1]]), [0, 1])
        XCTAssertEqual(RingPick.positions([corner[0], corner[1], corner[2]]), [0, 1, 2])
        XCTAssertEqual(RingPick.positions([corner[0], corner[0], corner[1], corner[1], corner[2]]), [0, 3, 4], "erster, voriger, neuester")
        XCTAssertEqual(RingPick.positions([other, nil, corner[1]]), [2], "anderer Ausschnitt gehört nicht dazu")
        XCTAssertTrue(RingPick.positions([corner[0], nil]).isEmpty, "neuestes Foto ohne Kringel")
        XCTAssertTrue(RingPick.positions([]).isEmpty)
    }

    /// Jeder Kringel ganz zu sehen und nicht unter der Uhr, jedes Datum im Bild, keine zwei Daten übereinander.
    func testRingsAndDatesFitEveryPhone() {
        let corner = DemoOutline.corner
        let edge = moved(corner[2], x: 0.42, y: 0), high = moved(corner[2], x: 0, y: -0.24)
        let sets: [[Outline]] = [[corner[0]], [corner[0], corner[1]], corner, corner.reversed(), [edge], [corner[1], edge], [high]]
        let phones: [(CGSize, CGFloat)] = [(CGSize(width: 420, height: 430), 59), (CGSize(width: 402, height: 307), 54),
                                           (CGSize(width: 375, height: 235), 20), (CGSize(width: 375, height: 260), 50)]
        for (frame, top) in phones {
            for text in [CGSize(width: 66, height: 21), CGSize(width: 104, height: 26)] {
                for outlines in sets {
                    let rings = outlines.enumerated().map { index, outline in
                        DatedRing(outline: outline, day: "\(index)", isNewest: index == outlines.count - 1)
                    }
                    let plan = RingPlan(image: CGSize(width: 1024, height: 1536), frame: frame, top: top, rings: rings) { _ in text }
                    let field = CGRect(origin: .zero, size: frame).insetBy(dx: -0.5, dy: -0.5)
                    let name = "\(frame) \(text) \(outlines.count)"
                    XCTAssertEqual(plan.marks.count, outlines.count, name)
                    for (index, mark) in plan.marks.enumerated() {
                        let box = Outline(points: mark.ring.outline.samples(in: plan.photo), aspect: 1).bounds
                        XCTAssertTrue(field.contains(box), "\(name): Kringel \(box)")
                        XCTAssertTrue(field.contains(mark.label), "\(name): Datum \(mark.label)")
                        XCTAssertGreaterThanOrEqual(mark.label.minY, top, name)
                        XCTAssertTrue(box.insetBy(dx: -1, dy: -1).contains(mark.anchor), "\(name): Anfang des Strichs")
                        for other in plan.marks.dropFirst(index + 1) { XCTAssertFalse(mark.label.intersects(other.label), name) }
                    }
                }
            }
        }
    }

    /// Die Beispielbilder: Die Daten liegen frei neben den Kringeln und haben einen Strich.
    func testSampleDatesStandBesideTheRings() {
        for (frame, top) in [(CGSize(width: 402, height: 401), CGFloat(54)), (CGSize(width: 402, height: 329), 54), (CGSize(width: 375, height: 235), 20)] {
            for count in [2, 3] {
                let rings = DemoOutline.corner.prefix(count).enumerated().map { index, outline in
                    DatedRing(outline: outline, day: "", isNewest: index == count - 1)
                }
                let plan = RingPlan(image: CGSize(width: 1024, height: 1536), frame: frame, top: top, rings: rings) { _ in CGSize(width: 66, height: 21) }
                XCTAssertTrue(plan.marks.allSatisfy(\.hasLine), "\(frame), \(count)")
                XCTAssertTrue(plan.photo.insetBy(dx: -0.5, dy: -0.5).contains(CGRect(origin: .zero, size: frame)), "Foto füllt die Fläche")
            }
        }
    }

    /// Ernstfall auf dem iPhone SE mit langem Text (Polnisch): Das niedrige Foto füllt trotzdem die Breite, solange der Kringel ganz passt.
    func testLowPhotoStillFillsTheWidth() {
        let rings = DemoOutline.corner.enumerated().map { DatedRing(outline: $0.element, day: "", isNewest: $0.offset == 2) }
        for height in [CGFloat(188), 193, 200, 210] {
            let frame = CGSize(width: 375, height: height)
            let plan = RingPlan(image: CGSize(width: 1024, height: 1536), frame: frame, top: 20, rings: rings) { _ in CGSize(width: 66, height: 21) }
            XCTAssertTrue(PhotoFit.covers(plan.photo, frame), "\(height): \(plan.photo)")
            let box = Outline(points: rings[2].outline.samples(in: plan.photo), aspect: 1).bounds
            XCTAssertGreaterThanOrEqual(box.minY, 20, "nicht unter der Uhr")
            XCTAssertLessThanOrEqual(box.maxY, height)
        }
    }

    /// Größte Schrift, iPhone Air: neben dem 190 Punkt hohen Foto blieb ein heller Streifen.
    func testWallPhotoFillsTheWidthOfEveryPhone() {
        let corner = DemoOutline.corner
        for width in [CGFloat(375), 393, 402, 420, 440] {
            let frame = CGSize(width: width, height: 190)
            let focus = corner[2].bounds.union(corner[0].bounds)
            let rect = PhotoFit.wall(image: CGSize(width: 1024, height: 1536), frame: frame, focus: focus, zoom: WallPicture.seriesZoom)
            XCTAssertTrue(PhotoFit.covers(rect, frame), "\(width): \(rect)")
            XCTAssertGreaterThanOrEqual(rect.minY + focus.minY * rect.height, 0)
            XCTAssertLessThanOrEqual(rect.minY + focus.maxY * rect.height, 190)
        }
        XCTAssertFalse(PhotoFit.covers(CGRect(x: 20, y: 0, width: 380, height: 300), CGSize(width: 420, height: 190)))
    }

    func testPhotoWithoutRingFillsTheArea() {
        let plan = RingPlan(image: CGSize(width: 1024, height: 683), frame: CGSize(width: 402, height: 400), top: 54, rings: []) { _ in .zero }
        XCTAssertTrue(plan.marks.isEmpty)
        XCTAssertTrue(plan.photo.insetBy(dx: -0.5, dy: -0.5).contains(CGRect(x: 0, y: 0, width: 402, height: 400)))
    }

    // MARK: Ernstfall

    func testMarkedGrowthNeedsTwoSmallerPhotosOrFourTimesTheArea() {
        func sample(_ index: Int) -> Growth.Sample { Growth.Sample(areaCm2: 0, outline: DemoOutline.corner[index], rated: false) }
        XCTAssertFalse(Growth.isMarked([]))
        XCTAssertFalse(Growth.isMarked([sample(0)]))
        XCTAssertFalse(Growth.isMarked([sample(0), sample(1)]), "etwa dreimal so groß")
        XCTAssertTrue(Growth.isMarked([sample(1), sample(2)]), "mehr als viermal so groß")
        XCTAssertTrue(Growth.isMarked([sample(0), sample(1), sample(2)]))
        XCTAssertFalse(Growth.isMarked([sample(2), sample(1), sample(0)]), "kleiner geworden")
        let measured: [Growth.Sample] = [100, 130, 170].map { Growth.Sample(areaCm2: $0, measured: true) }
        XCTAssertTrue(Growth.isMarked(measured), "zweimal größer gemessen")
    }

    func testSeriousOnlyWhileProfessionalsAreAwaited() throws {
        let context = try memory(), corner = DemoOutline.corner
        let grown = spot(corner.map { $0 }, try demo(), context)
        XCTAssertTrue(grown.isSerious(grown.decision(sensitive: true)))
        XCTAssertFalse(grown.isSerious(grown.decision(sensitive: false)), "keine Fachleute nötig")
        XCTAssertFalse(grown.isSerious(nil))
        grown.markProfessionalVisit(sensitive: true)
        XCTAssertFalse(grown.isSerious(grown.decision(sensitive: true)), "Fachleute waren da")

        let first = spot([corner[0], corner[1]], try demo(), context)
        XCTAssertFalse(first.isSerious(first.decision(sensitive: true)))

        let urgent = spot([corner[0]], try demo { $0.urgency = "act_now" }, context)
        XCTAssertTrue(urgent.isSerious(urgent.decision(sensitive: false)))
        urgent.resolvedAt = .now
        XCTAssertFalse(urgent.isSerious(urgent.decision(sensitive: false)))
    }

    /// Mängelanzeige nur nach der vorhandenen Regel: zur Miete, Fachleute nötig, noch nicht gemeldet.
    func testLetterFollowsTheExistingRule() throws {
        let context = try memory()
        let grown = spot(DemoOutline.corner.map { $0 }, try demo(), context)
        func next(tenant: Bool, sensitive: Bool = true) -> Bool {
            grown.facts(isTenant: tenant, sensitive: sensitive, airingActive: false).letterIsNext
        }
        XCTAssertTrue(next(tenant: true))
        XCTAssertFalse(next(tenant: false))
        XCTAssertFalse(next(tenant: true, sensitive: false))
        grown.landlordNotifiedAt = .now
        XCTAssertFalse(next(tenant: true))
    }

    // MARK: Unterer Rand

    /// Kein Block steht halb über den Knöpfen, und das Foto bleibt in seinen Grenzen.
    func testBlocksAreWholeOrBelowTheFold() {
        let texts: [[CGFloat]] = [[98, 44, 58, 101, 54, 80], [98, 52, 28, 105, 58, 101, 54, 80], [78, 44, 54, 101, 54, 80],
                                  [78, 52, 28, 127, 54, 101, 54, 80], [120, 60, 90, 130, 70, 110], [98, 58, 54, 80]]
        for page in [CGFloat(537), 657, 700, 719, 760, 800] {
            for heights in texts {
                let wished = WandStartLayout.photoHeight(page: page, serious: heights.count > 6)
                let plan = WandStartColumn.plan(photo: wished, heights: heights, essential: heights.map { _ in false }, page: page)
                let name = "\(page) \(heights)"
                XCTAssertGreaterThanOrEqual(plan.photo, WandStartColumn.least, name)
                XCTAssertLessThanOrEqual(plan.photo, WandStartColumn.most, name)
                XCTAssertLessThanOrEqual(abs(plan.photo - wished), 2 * WandStartColumn.give, name)
                var end: CGFloat = plan.photo
                for (top, height) in zip(plan.tops, heights) {
                    XCTAssertTrue(top + height <= page - WandStartColumn.edge + 0.6 || top >= page, "\(name): \(top)")
                    XCTAssertGreaterThanOrEqual(top, end - 0.01, name)
                    end = top + height
                }
                XCTAssertEqual(plan.total, end, accuracy: 0.01, name)
            }
        }
    }

    func testPhotoGivesALittleToShowTheNextBlock() {
        let none = [false, false, false]
        let shrunk = WandStartColumn.plan(photo: 300, heights: [100, 60, 50], essential: none, page: 500)
        XCTAssertEqual(shrunk.photo, 274, "26 fehlen")
        XCTAssertEqual(shrunk.tops, [274, 374, 434])
        let grown = WandStartColumn.plan(photo: 300, heights: [100, 60, 100], essential: none, page: 500)
        XCTAssertEqual(grown.photo, 324, "der freie Platz geht ans Foto")
        XCTAssertEqual(grown.tops, [324, 424, 500])
        let fits = WandStartColumn.plan(photo: 300, heights: [100, 20], essential: [false, false], page: 500, bottom: 24)
        XCTAssertEqual(fits, WandStartColumn.Plan(photo: 300, tops: [300, 400], total: 444))
        XCTAssertTrue(WandStartColumn.plan(photo: 300, heights: [], essential: [], page: 500).tops.isEmpty)
    }

    /// Der Schutzhinweis steht ganz da, solange das Foto dafür Platz machen kann, und wird nie unter die Kante geschoben.
    func testWarningIsNeverPushedAway() {
        let heights: [CGFloat] = [78, 52, 28, 170, 54], warning = [false, false, false, true, false]
        let plan = WandStartColumn.plan(photo: 235, heights: heights, essential: warning, page: 537)
        XCTAssertEqual(plan.photo, 193)
        XCTAssertLessThanOrEqual(plan.tops[3] + 170, 537 - WandStartColumn.edge)
        XCTAssertEqual(plan.tops[4], 537)
        let huge = WandStartColumn.plan(photo: 235, heights: [120, 80, 40, 260, 54], essential: warning, page: 537)
        XCTAssertEqual(huge.photo, WandStartColumn.leastForWarning)
        XCTAssertEqual(huge.tops[3], 390, "bleibt oben zu sehen")
    }

    func testPhotoHeightFollowsTheDraft() {
        XCTAssertEqual(WandStartLayout.photoHeight(page: 719, serious: false), 401)
        XCTAssertEqual(WandStartLayout.photoHeight(page: 719, serious: true), 329)
        XCTAssertEqual(WandStartLayout.photoHeight(page: 537, serious: false), 235)
        XCTAssertEqual(WandStartLayout.photoHeight(page: 537, serious: true), 235)
        XCTAssertEqual(WandStartLayout.photoHeight(page: 400, serious: true), 210)
        XCTAssertTrue(WandStartLayout.isSmall(page: 537))
        XCTAssertFalse(WandStartLayout.isSmall(page: 657))
    }
}
