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

    /// Heißt das Urteil „gleich groß“, liegt nur der neueste Kringel auf dem Foto; zwei verschobene Linien sähen nach einem Unterschied aus.
    func testSameSizeShowsOneRing() throws {
        let corner = DemoOutline.corner
        let same = spot([moved(corner[1], x: 0.012, y: 0.012), corner[1]], try demo(), try memory())
        XCTAssertEqual(same.trend, .stable)
        let one = RingPick.rings(same.timeline, base: same.strictest?.base, isSame: same.trend == .stable)
        XCTAssertEqual(one.map(\.isNewest), [true])
        XCTAssertEqual(try XCTUnwrap(one.first).day, ComparePhoto.day(try XCTUnwrap(same.latest)))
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

    private func plan(_ outlines: [Outline], image: CGSize = CGSize(width: 1024, height: 1536), frame: CGSize, top: CGFloat) -> RingPlan {
        let rings = outlines.enumerated().map { DatedRing(outline: $0.element, day: "", isNewest: $0.offset == outlines.count - 1) }
        return RingPlan(image: image, frame: frame, top: top, rings: rings)
    }

    /// Jeder Kringel ist ganz zu sehen, auch am Rand, sehr klein oder auf niedrigen Fotos.
    func testRingsNeverLeaveThePhoto() {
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
            for (number, outlines) in sets.enumerated() {
                let plan = self.plan(outlines, frame: frame, top: top)
                let field = CGRect(origin: .zero, size: frame).insetBy(dx: -0.5, dy: -0.5)
                for outline in outlines {
                    let box = Outline(points: outline.samples(in: plan.photo), aspect: 1).bounds
                    XCTAssertTrue(field.contains(box), "\(frame) \(number): Kringel \(box)")
                }
            }
        }
    }

    /// Der Fleck führt das Bild: Er steht in der Mitte, und das Foto füllt die Fläche.
    func testTheSpotStandsInTheMiddle() {
        for (frame, top) in [(CGSize(width: 420, height: 468), CGFloat(62)), (CGSize(width: 375, height: 245), 20)] {
            let plan = self.plan([DemoOutline.corner[1], DemoOutline.corner[2]], frame: frame, top: top)
            XCTAssertTrue(PhotoFit.covers(plan.photo, frame), "\(frame)")
            let focus: CGRect = DemoOutline.corner[1].bounds.union(DemoOutline.corner[2].bounds)
            let middle: CGFloat = plan.photo.minX + focus.midX * plan.photo.width
            // Liegt der Fleck am Rand des Fotos, endet die Verschiebung an dessen Kante.
            let atEdge: Bool = plan.photo.minX > -0.5 || plan.photo.maxX < frame.width + 0.5
            XCTAssertTrue(atEdge || abs(middle - frame.width / 2) < 1, "\(frame): \(middle)")
        }
    }

    /// Vergleich: Jeder Kringel hat ein Schild, ganz im Bild, neben allen Linien; kein Strich läuft quer über den Fleck.
    func testEachComparedRingHasItsDayBesideTheSpot() throws {
        let corner = DemoOutline.corner
        func size(_ ring: DatedRing, _ font: CGFloat) -> CGSize { CGSize(width: CGFloat(ring.day.count) * font * 0.5 + 18, height: font * 1.2 + 8) }
        let phones: [(CGSize, CGFloat)] = [(CGSize(width: 420, height: 450), 68), (CGSize(width: 393, height: 380), 59),
                                           (CGSize(width: 375, height: 248), 20), (CGSize(width: 375, height: 200), 20),
                                           (CGSize(width: 375, height: 220), 0)]
        for (frame, top) in phones {
            for (old, new) in [(corner[1], corner[2]), (corner[2], corner[1])] {
                let rings = [DatedRing(outline: old, day: "25. Dez.", isNewest: false), DatedRing(outline: new, day: "Heute", isNewest: true)]
                let plan = RingPlan(image: CGSize(width: 1024, height: 1536), frame: frame, top: top, rings: rings, fonts: [17, 15, 13], measure: size)
                let curves: [[CGPoint]] = rings.map { $0.outline.samples(in: plan.photo, steps: 4) }
                XCTAssertEqual(plan.signs.count, 2)
                var rects: [CGRect] = []
                for (index, found) in plan.signs.enumerated() {
                    let sign = try XCTUnwrap(found, "\(frame) \(index)")
                    let lead = try XCTUnwrap(sign.lead, "\(frame) \(index)")
                    XCTAssertTrue(CGRect(x: 0, y: top, width: frame.width, height: frame.height - top).contains(sign.rect), "\(frame): \(sign.rect)")
                    XCTAssertFalse(curves.joined().contains { sign.rect.contains($0) }, "verdeckt keine Linie")
                    XCTAssertTrue(curves[index].contains(lead.to), "zeigt auf den eigenen Kringel")
                    let crossed: CGFloat = RingPlan.lengthInside(from: lead.to, to: lead.from, own: curves[index], curves: curves)
                    XCTAssertLessThanOrEqual(crossed, RingPlan.rim, "\(frame)")
                    rects.append(sign.rect)
                }
                XCTAssertFalse(rects[0].intersects(rects[1]))
            }
        }
        let one = [DatedRing(outline: corner[1], day: "25. Dez.", isNewest: true)]
        let single = RingPlan(image: CGSize(width: 1024, height: 1536), frame: phones[0].0, top: 68, rings: one, fonts: [17], measure: size)
        XCTAssertTrue(single.signs.isEmpty, "ein Foto braucht kein Schild")
    }

    /// Liegt der alte Kringel rundum tief im neuen, sitzt sein Schild auf der eigenen Linie, ohne Strich über den Fleck.
    func testDeepInnerRingCarriesItsSign() throws {
        func circle(_ radius: CGFloat) -> Outline {
            Outline(points: (0..<40).map { step in
                let angle: CGFloat = CGFloat(step) / 40 * 2 * .pi
                return CGPoint(x: 0.5 + cos(angle) * radius, y: 0.5 + sin(angle) * radius)
            }, aspect: 1)
        }
        let rings = [DatedRing(outline: circle(0.08), day: "25. Dez.", isNewest: false), DatedRing(outline: circle(0.3), day: "Heute", isNewest: true)]
        let plan = RingPlan(image: CGSize(width: 1000, height: 1000), frame: CGSize(width: 420, height: 450), top: 68, rings: rings,
                            fonts: [17, 13], measure: { _, font in CGSize(width: font * 4.5, height: font * 1.2 + 8) })
        let inner = try XCTUnwrap(plan.signs.first ?? nil)
        XCTAssertNil(inner.lead)
        XCTAssertNotNil(plan.signs.last ?? nil)
    }

    /// Ein kleiner Fleck wird herangeholt, bleibt aber mit Luft unter der Uhr.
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
        let plan = RingPlan(image: CGSize(width: 1024, height: 683), frame: CGSize(width: 402, height: 400), top: 54, rings: [])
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

    /// Oben steht immer das Urteil, auch bei einem Foto oder gleicher Größe; der Vergleich steht in der Zeile darunter.
    func testHeadlineIsTheVerdict() throws {
        let context = try memory(), corner = DemoOutline.corner, room = Room.living.inRoom
        func text(_ outlines: [Outline?], _ level: Urgency?, serious: Bool = false) throws -> String {
            WandStartText.headline(spot(outlines, try demo(), context), level: level, serious: serious)
        }
        XCTAssertEqual(try text([corner[1], corner[2]], .actSoon), T("home.verdict.soon", room))
        XCTAssertEqual(try text([corner[1], corner[2]], .actSoon, serious: true), T("home.verdict.days", room), "mit Frist")
        XCTAssertEqual(try text([corner[1], corner[2]], .actNow, serious: true), T("home.verdict.now", room))
        XCTAssertEqual(try text([corner[1], corner[1]], .actSoon), T("home.verdict.soon", room), "gleich groß ist keine Entwarnung")
        XCTAssertEqual(try text([corner[0]], .actSoon), T("home.verdict.soon", room))
        XCTAssertEqual(try text([corner[0]], .observe), T("home.verdict.observe", room))
        XCTAssertEqual(try text([corner[1], corner[2]], .observe), T("home.hero.growing", room), "Wachstum geht vor „beobachten“")
        XCTAssertEqual(try text([corner[0]], nil), T("home.hero.single", room), "noch nicht ausgewertet")
        XCTAssertEqual(try text([corner[2], corner[1]], nil), T("home.hero.smaller", room))
    }

    /// Was die Fotos zeigen, mit Tag und Vorbehalt; eigene Messungen ohne.
    func testEvidenceNamesDayAndDoubt() throws {
        let context = try memory(), corner = DemoOutline.corner
        func made(_ outlines: [Outline?]) throws -> Spot { spot(outlines, try demo(), context) }
        func day(_ spot: Spot) throws -> String { try XCTUnwrap(spot.strictest).base.date.shortDay }

        let grown = try made([corner[1], corner[2]])
        let grownText: WandStartText.Evidence = try XCTUnwrap(WandStartText.evidence(grown, level: .actSoon))
        XCTAssertEqual(grownText, WandStartText.Evidence(text: T("spots.trend.growing", try day(grown)), doubt: T("home.notMeasured")))

        let same = try made([corner[1], corner[1]])
        let sameText: WandStartText.Evidence = try XCTUnwrap(WandStartText.evidence(same, level: .actSoon))
        XCTAssertTrue(sameText.text.contains(try day(same)))
        XCTAssertEqual(sameText.doubt, T("home.notMeasured"))
        for check in same.checks { check.setMeasured(widthCm: 10, heightCm: 12) }
        XCTAssertEqual(same.trend, .stable)
        XCTAssertNil(try XCTUnwrap(WandStartText.evidence(same, level: .actSoon)).doubt)

        let single = try made([corner[0]])
        XCTAssertEqual(WandStartText.evidence(single, level: .actSoon)?.text, T("home.single.next"), "sagt, was das nächste Foto bringt")
        XCTAssertNil(WandStartText.evidence(single, level: nil), "steht schon in der Überschrift")

        let mixed = try made([DemoOutline.wardrobe[0], corner[1]])
        try XCTUnwrap(mixed.first).setMeasured(widthCm: 10, heightCm: 12)
        XCTAssertEqual(mixed.trend, .notComparable)
        XCTAssertEqual(WandStartText.evidence(mixed, level: .actSoon)?.text, T("spots.trend.none"))
    }

    /// Was der Knopf schon sagt („Vermietung anschreiben“), steht nicht noch einmal im Kasten; im Eigentum steht dort zuerst die Fachfirma. Die Warnung selbst verliert nichts.
    func testStepsStandInOrderAndMatchTheButton() throws {
        let context = try memory()
        let grown = spot(DemoOutline.corner.map { $0 }, try demo(), context)
        let people: RemovalDecision = try XCTUnwrap(grown.decision(sensitive: true))
        let room: String = T("result.next.sensitive")
        XCTAssertTrue(WandStartText.steps(people, isTenant: true, letter: true).isEmpty, "nur der Hinweis, der Schritt ist der Knopf")
        XCTAssertTrue(people.text.body.contains(room), "der Satz zum Raum steht dann in der Begründung")
        XCTAssertFalse(people.text.body.contains(T("home.letter.button")))
        let owner: [String] = WandStartText.steps(people, isTenant: false, letter: false)
        XCTAssertEqual(owner, [T("result.today.owner"), room])
        XCTAssertTrue(WandStartText.steps(people, isTenant: true, letter: false).isEmpty, "schon gemeldet: der Kasten wie bisher")
        let reason: String = WandStartText.reason(people, steps: owner)
        XCTAssertFalse(reason.contains(room), "nicht doppelt")
        XCTAssertEqual([room, reason].filter { !$0.isEmpty }.joined(separator: " "), people.text.body, "kein Satz fehlt")
        XCTAssertEqual(WandStartText.reason(people, steps: []), people.text.body)

        let calm: RemovalDecision = try XCTUnwrap(grown.decision(sensitive: false))
        XCTAssertFalse(calm.awaitsProfessional)
        XCTAssertTrue(WandStartText.steps(calm, isTenant: true, letter: true).isEmpty)

        let water = spot([DemoOutline.corner[0]], try demo { $0.finding.kind = "water_damage" }, context)
        let wet: RemovalDecision = try XCTUnwrap(water.decision(sensitive: false))
        XCTAssertTrue(wet.hasOpenWaterDamage)
        XCTAssertEqual(WandStartText.steps(wet, isTenant: true, letter: true).first, T("result.today.water.tenant"), "erst anrufen, dann schreiben")
        let wetPeople: RemovalDecision = try XCTUnwrap(water.decision(sensitive: true))
        let wetSteps: [String] = WandStartText.steps(wetPeople, isTenant: true, letter: true)
        XCTAssertTrue(wetSteps.contains(room) || wetPeople.text.body.contains(room), "der Satz zu empfindlichen Menschen bleibt")
    }

    /// Bei einem Foto steht kein Schild darauf: Dann nennt die Zeile darunter den Tag des gezeigten Fotos.
    func testPhotoLineNamesTheShownDay() throws {
        let spot = self.spot([DemoOutline.corner[0]], try demo(), try memory())
        let day: String = ComparePhoto.day(try XCTUnwrap(spot.latest))
        spot.nextCheckAt = .now.addingTimeInterval(-60)
        XCTAssertEqual(WandStartText.photos(spot, named: false), T("home.photo.due", day))
        XCTAssertTrue(spot.isCheckDue)
        let next = Date.now.addingTimeInterval(5 * 86_400)
        spot.nextCheckAt = next
        XCTAssertEqual(WandStartText.photos(spot, named: false), T("home.photo.next", day, next.shortDay))
        XCTAssertTrue(WandStartText.photos(spot, named: true).hasPrefix(spot.name), "zwei Stellen im selben Raum")
    }

    /// iPhone SE: Warnung und darunter das fällige Kontrollfoto sind ohne Rollen zu sehen, auch bei drei Zeilen Warnung.
    func testWarningAndDuePhotoStayAboveTheFold() {
        let heights: [CGFloat] = [104, 148, 48]
        let plan = WandStartColumn.plan(heights: heights, roles: [.core, .warning, .warning], page: 537, most: 560)
        XCTAssertGreaterThanOrEqual(plan.photo, 220)
        XCTAssertLessThanOrEqual((plan.tops.last ?? 0) + 48, 537 - WandStartColumn.edge)
    }

    /// Auf einem niedrigen Foto sind die Tagesschilder klein, bei sehr großer Schrift nicht.
    func testDayLabelsAreSmallOnALowPhoto() {
        XCTAssertEqual(RingPicture.fonts(height: 220, isLarge: false), [13])
        XCTAssertGreaterThanOrEqual(RingPicture.fonts(height: 220, isLarge: true).first ?? 0, 15)
        XCTAssertGreaterThanOrEqual(RingPicture.fonts(height: 430, isLarge: false).first ?? 0, 15)
        let ring = DatedRing(outline: DemoOutline.corner[0], day: "26. Dez.", isNewest: true)
        XCTAssertLessThan(RingPicture.measure(ring, size: 13).width, 75)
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
