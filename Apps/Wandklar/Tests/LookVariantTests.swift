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

    /// Höchstens zwei Kringel: heute und der, auf dem das Urteil beruht.
    func testTodayAndTheComparedRing() throws {
        let context = try memory(), corner = DemoOutline.corner, other = DemoOutline.wardrobe[0]
        func rings(_ outlines: [Outline?]) throws -> [DatedRing] {
            let spot = self.spot(outlines, try demo(), context)
            return RingPick.rings(spot.timeline, base: spot.strictest?.base)
        }
        XCTAssertEqual(try rings([corner[0]]).map(\.outline.share), [corner[0].share], "ein Foto, ein Kringel")
        let three = try rings([corner[0], corner[1], corner[2]])
        XCTAssertEqual(three.map(\.outline.share), [corner[1].share, corner[2].share], "voriger und neuester")
        XCTAssertEqual(three.map(\.isNewest), [false, true])
        XCTAssertEqual(try rings([other, corner[1]]).count, 1, "anderer Ausschnitt gehört nicht dazu")
        XCTAssertTrue(try rings([corner[0], nil]).isEmpty, "neuestes Foto ohne Kringel")
        XCTAssertTrue(RingPick.rings([], base: nil).isEmpty)
    }

    /// Langsames Wachstum: Satz und gestrichelter Kringel meinen dasselbe Foto, hier das erste.
    func testSlowGrowthShowsTheFirstRing() throws {
        let start = DemoOutline.cornerSecond
        func scaled(_ factor: CGFloat) -> Outline {
            Outline(points: start.points.map { CGPoint(x: $0.x * factor, y: $0.y * factor) }, aspect: start.aspect)
        }
        let slow = spot([start, scaled(1.12), scaled(1.25)], try demo(), try memory())
        XCTAssertEqual(slow.trend, .growing)
        let rings = RingPick.rings(slow.timeline, base: slow.strictest?.base)
        XCTAssertEqual(try XCTUnwrap(rings.first).outline.share, start.share, accuracy: 0.0005)
    }

    /// Zwei deckungsgleiche Linien kann niemand unterscheiden: ein Kringel mit beiden Tagen, aber nur, wenn auch das Urteil „gleich groß“ heißt.
    func testSameRingsBecomeOneWithBothDays() throws {
        let context = try memory(), corner = DemoOutline.corner
        let near = spot([moved(corner[1], x: 0.001, y: 0.001), corner[1]], try demo(), context)
        let one = RingPick.rings(near.timeline, base: near.strictest?.base, isSame: near.trend == .stable)
        XCTAssertEqual(one.count, 1)
        XCTAssertEqual(try XCTUnwrap(one.first).days, near.timeline.map { ComparePhoto.day($0) })
        XCTAssertEqual(RingPick.rings(near.timeline, base: near.strictest?.base).count, 2)
        XCTAssertFalse(RingPick.covers(moved(corner[1], x: 0.012, y: 0.012), corner[1]), "zwei sichtbare Linien bleiben zwei")
        XCTAssertFalse(RingPick.covers(corner[1], corner[2]))
    }

    /// Jedes Schild hängt an seinem eigenen Kringel: Der Strich endet auf dessen Linie und läuft über kein anderes Schild.
    func testEverySignIsTiedToItsOwnRing() throws {
        let outlines = [DemoOutline.corner[1], DemoOutline.corner[2]]
        for (frame, top) in [(CGSize(width: 420, height: 468), CGFloat(62)), (CGSize(width: 375, height: 223), 20)] {
            let plan = self.plan(outlines, frame: frame, top: top)
            XCTAssertEqual(plan.leads.count, 2)
            for (index, outline) in outlines.enumerated() {
                let line: [CGPoint] = outline.samples(in: plan.photo)
                guard let lead = plan.leads[index] else {
                    XCTAssertTrue(line.contains { plan.labels[index].contains($0) }, "sonst sitzt das Schild auf der Linie")
                    continue
                }
                XCTAssertTrue(line.contains(lead.to), "\(frame) \(index)")
                let middle = CGPoint(x: (lead.from.x + lead.to.x) / 2, y: (lead.from.y + lead.to.y) / 2)
                XCTAssertFalse(plan.labels[1 - index].contains(middle), "\(frame) \(index)")
            }
        }
    }

    /// iPhone SE: klarer Abstand zwischen Statusleiste (20 Punkt) und Kringel.
    func testRingKeepsClearOfTheStatusBar() {
        for height in [CGFloat(215), 223, 245] {
            let plan = self.plan([DemoOutline.corner[1], DemoOutline.corner[2]], frame: CGSize(width: 375, height: height), top: 20)
            let box = Outline(points: DemoOutline.corner[2].samples(in: plan.photo), aspect: 1).bounds
            XCTAssertGreaterThanOrEqual(box.minY, 45, "\(height)")
            XCTAssertLessThanOrEqual(box.maxY, height - 7.5, "\(height)")
        }
    }

    private func plan(_ outlines: [Outline], image: CGSize = CGSize(width: 1024, height: 1536), frame: CGSize, top: CGFloat,
                      text: CGSize = CGSize(width: 60, height: 21)) -> RingPlan {
        let rings = outlines.enumerated().map { DatedRing(outline: $0.element, day: "", isNewest: $0.offset == outlines.count - 1) }
        return RingPlan(image: image, frame: frame, top: top, rings: rings) { _ in text }
    }

    /// Jeder Kringel ganz zu sehen, jedes Schild im Bild und nicht unter der Uhr, nie zwei übereinander, auch bei gleichen Kringeln.
    func testSignsNeverOverlapOrLeaveThePhoto() {
        let corner = DemoOutline.corner, wall = DemoOutline.wardrobe
        let edge = moved(corner[2], x: 0.42, y: 0), high = moved(corner[2], x: 0, y: -0.24)
        let tiny = Outline(points: corner[0].points.map { CGPoint(x: 0.9 + $0.x * 0.25, y: 0.9 + $0.y * 0.2) }, aspect: corner[0].aspect)
        let sets: [[Outline]] = [[corner[0]], [corner[2]], [corner[1], corner[2]], [corner[2], corner[1]], [corner[2], corner[2]],
                                 [corner[2], moved(corner[2], x: 0.002, y: 0.001)], [edge], [corner[1], edge], [edge, edge], [high, high],
                                 [tiny, tiny], [corner[0], corner[0]], wall]
        let phones: [(CGSize, CGFloat)] = [(CGSize(width: 420, height: 520), 62), (CGSize(width: 402, height: 307), 54),
                                           (CGSize(width: 375, height: 245), 20), (CGSize(width: 375, height: 150), 20),
                                           (CGSize(width: 375, height: 220), 0)]
        for (frame, top) in phones {
            for text in [CGSize(width: 60, height: 21), CGSize(width: 117, height: 28)] {
                for (number, outlines) in sets.enumerated() {
                    let plan = self.plan(outlines, frame: frame, top: top, text: text)
                    let field = CGRect(origin: .zero, size: frame)
                    let name = "\(frame) \(text) \(number)"
                    XCTAssertEqual(plan.labels.count, outlines.count, name)
                    for outline in outlines {
                        let box = Outline(points: outline.samples(in: plan.photo), aspect: 1).bounds
                        XCTAssertTrue(field.insetBy(dx: -0.5, dy: -0.5).contains(box), "\(name): Kringel \(box)")
                    }
                    for label in plan.labels {
                        XCTAssertTrue(field.contains(label), "\(name): Schild \(label)")
                        XCTAssertGreaterThanOrEqual(label.minY, top, name)
                    }
                    if plan.labels.count == 2 { XCTAssertFalse(plan.labels[0].intersects(plan.labels[1]), name) }
                }
            }
        }
    }

    /// Die Schilder verdecken weder Fleck noch Linie; das neueste steht unten.
    func testSampleSignsStandBesideTheSpot() {
        for (frame, top) in [(CGSize(width: 420, height: 468), CGFloat(62)), (CGSize(width: 375, height: 245), 20)] {
            let outlines = [DemoOutline.corner[1], DemoOutline.corner[2]]
            let plan = self.plan(outlines, frame: frame, top: top)
            XCTAssertTrue(PhotoFit.covers(plan.photo, frame), "Foto füllt die Fläche")
            for outline in outlines {
                let path = outline.path(in: plan.photo)
                for label in plan.labels {
                    XCTAssertFalse(outline.samples(in: plan.photo).contains { label.contains($0) }, "\(frame): \(label)")
                    XCTAssertFalse(path.contains(CGPoint(x: label.midX, y: label.midY)), "\(frame): \(label)")
                }
            }
            XCTAssertGreaterThan(plan.labels[1].minY, plan.labels[0].maxY)
        }
    }

    /// Ein kleiner Fleck wird herangeholt, bleibt aber mit Luft unter der Uhr, und die Schilder stehen frei daneben.
    func testASmallSpotIsShownCloser() {
        let small = DemoOutline.corner[1]
        for (frame, top, least) in [(CGSize(width: 420, height: 460), CGFloat(62), CGFloat(220)), (CGSize(width: 375, height: 245), 20, 125)] {
            for outlines in [[small], [small, moved(small, x: 0.001, y: 0.001)]] {
                let plan = self.plan(outlines, frame: frame, top: top)
                let line: [CGPoint] = small.samples(in: plan.photo)
                let box = Outline(points: line, aspect: 1).bounds
                XCTAssertGreaterThan(box.height, least, "\(frame)")
                XCTAssertGreaterThan(box.minY, top + 20, "\(frame)")
                XCTAssertTrue(PhotoFit.covers(plan.photo, frame))
                for label in plan.labels { XCTAssertFalse(line.contains { label.contains($0) }, "\(frame): \(label)") }
            }
        }
    }

    /// Ernstfall auf dem iPhone SE mit langem Text (Polnisch): Das niedrige Foto füllt trotzdem die Breite, solange der Kringel ganz passt.
    func testLowPhotoStillFillsTheWidth() {
        for height in [CGFloat(188), 193, 200, 210] {
            let frame = CGSize(width: 375, height: height)
            let plan = self.plan([DemoOutline.corner[1], DemoOutline.corner[2]], frame: frame, top: 20)
            XCTAssertTrue(PhotoFit.covers(plan.photo, frame), "\(height): \(plan.photo)")
            let box = Outline(points: DemoOutline.corner[2].samples(in: plan.photo), aspect: 1).bounds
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
        XCTAssertTrue(plan.labels.isEmpty)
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

    // MARK: Sätze

    func testHeadlineSaysWhatThePhotosShow() throws {
        let context = try memory(), corner = DemoOutline.corner
        func text(_ outlines: [Outline?], _ level: Urgency? = .actSoon, crack: Bool = false) throws -> String {
            let spot = self.spot(outlines, try demo(), context)
            if crack { spot.kindRaw = FindingKind.crack.rawValue }
            return WandStartText.headline(spot, level: level)
        }
        let room = Room.living.inRoom
        XCTAssertEqual(try text([corner[1], corner[2]]), T("home.hero.growing", room))
        XCTAssertEqual(try text([corner[1], corner[2]], .actNow), T("home.hero.now", room), "Eile geht vor")
        XCTAssertEqual(try text([corner[1], corner[1]]), T("home.hero.same", room))
        XCTAssertEqual(try text([corner[1], corner[1]], crack: true), T("home.hero.same.crack", room))
        XCTAssertEqual(try text([corner[2], corner[1]]), T("home.hero.smaller", room))
        XCTAssertEqual(try text([corner[0]]), T("home.hero.single", room))

        let mixed = spot([DemoOutline.wardrobe[0], corner[1]], try demo(), context)
        try XCTUnwrap(mixed.first).setMeasured(widthCm: 10, heightCm: 12)
        XCTAssertEqual(mixed.trend, .notComparable)
        XCTAssertEqual(WandStartText.headline(mixed, level: .actSoon), T("home.hero.nocompare", room))
    }

    /// „aus Fotos, nicht gemessen“ steht bei jedem Vergleich aus Fotos, aber nicht bei eigenen Messungen.
    func testSourceIsNamedUnlessMeasured() {
        XCTAssertEqual(WandStartText.source(Growth.Comparison(trend: .growing, basis: .outlines)), T("home.fromPhotos"))
        XCTAssertEqual(WandStartText.source(Growth.Comparison(trend: .stable, basis: .estimate)), T("home.fromPhotos"))
        XCTAssertNil(WandStartText.source(Growth.Comparison(trend: .growing, basis: .measured)))
        XCTAssertNil(WandStartText.source(Growth.Comparison(trend: .notComparable, basis: .none)))
        XCTAssertNil(WandStartText.source(nil))
    }

    /// Zustände für die Bildschirmfotos.
    func testShapedSamples() throws {
        let context = try memory(), corner = DemoOutline.corner
        func shaped(_ name: String) throws -> Spot {
            let spot = self.spot([corner[0], corner[1]], try demo(), context)
            ScreenshotSupport.shape(spot, as: name, demo: try demo(), context: context)
            return spot
        }
        XCTAssertEqual(try shaped("gleich").trend, .stable)
        XCTAssertEqual(try shaped("fastgleich").trend, .stable)
        XCTAssertEqual(try shaped("kleiner").trend, .shrinking)
        XCTAssertEqual(try shaped("eins").checks.count, 1)
        XCTAssertEqual(try shaped("unvergleichbar").trend, .notComparable)
        XCTAssertEqual(try shaped("harmlos").decision(sensitive: false)?.step, .watch)
        XCTAssertEqual(try shaped("jetzt").decision(sensitive: false)?.urgency, .actNow)
    }

    // MARK: Unterer Rand

    /// Kein Block steht halb über den Knöpfen, und das Foto bleibt in seinen Grenzen.
    func testBlocksAreWholeOrBelowTheFold() {
        typealias Column = WandStartColumn
        let warned: [Column.Role] = [.core, .core, .warning, .core, .rest, .rest, .rest]
        let calm: [Column.Role] = [.core, .core, .core, .rest, .rest, .rest]
        let texts: [([CGFloat], [Column.Role])] = [([98, 54, 126, 60, 101, 54, 80], warned), ([78, 54, 144, 60, 101, 54, 80], warned),
                                                   ([98, 44, 60, 101, 54, 80], calm), ([78, 44, 54, 101, 54, 80], calm)]
        for page in [CGFloat(537), 657, 719, 760, 800] {
            for (heights, roles) in texts {
                let plan = Column.plan(heights: heights, roles: roles, page: page, most: 560)
                let name = "\(page) \(heights)"
                XCTAssertGreaterThanOrEqual(plan.photo, Column.least, name)
                XCTAssertLessThanOrEqual(plan.photo, 560, name)
                var end: CGFloat = plan.photo
                for (top, height) in zip(plan.tops, heights) {
                    XCTAssertTrue(top + height <= page - Column.edge + 0.6 || top >= page, "\(name): \(top)")
                    XCTAssertGreaterThanOrEqual(top, end - 0.01, name)
                    end = top + height
                }
                XCTAssertEqual(plan.total, end, accuracy: 0.01, name)
            }
        }
    }

    func testPhotoTakesTheRoomTheTextLeaves() {
        let roles: [WandStartColumn.Role] = [.core, .core, .rest]
        let plan = WandStartColumn.plan(heights: [100, 60, 100], roles: roles, page: 700, most: 560, bottom: 24)
        XCTAssertEqual(plan, WandStartColumn.Plan(photo: 524, tops: [524, 624, 700], total: 824))
        let low = WandStartColumn.plan(heights: [100, 60, 100], roles: roles, page: 700, most: 400)
        XCTAssertEqual(low.photo, 400, "queres Foto")
        XCTAssertEqual(low.tops, [400, 500, 560], "die nächste Stelle passt noch")
        XCTAssertTrue(WandStartColumn.plan(heights: [], roles: [], page: 500, most: 560).tops.isEmpty)
    }

    /// iPhone SE: Der Schutzhinweis steht ganz da, die Zeile zum Kontrollfoto beginnt darunter. Er wird nie unter die Kante geschoben.
    func testWarningIsNeverPushedAway() {
        let roles: [WandStartColumn.Role] = [.core, .core, .warning, .core]
        let plan = WandStartColumn.plan(heights: [78, 54, 144, 60], roles: roles, page: 537, most: 560)
        XCTAssertEqual(plan.photo, 245)
        XCTAssertLessThanOrEqual(plan.tops[2] + 144, 537 - WandStartColumn.edge)
        XCTAssertEqual(plan.tops[3], 537)
        let long = WandStartColumn.plan(heights: [78, 54, 220, 60], roles: roles, page: 537, most: 560)
        XCTAssertEqual(long.photo, 169, "das Foto macht Platz")
        let huge = WandStartColumn.plan(heights: [120, 80, 300, 60], roles: roles, page: 537, most: 560)
        XCTAssertEqual(huge.photo, WandStartColumn.leastForWarning)
        XCTAssertEqual(huge.tops[2], 350, "bleibt oben zu sehen")
    }
}
