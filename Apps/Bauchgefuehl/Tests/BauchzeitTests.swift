import SwiftData
import SwiftUI
import XCTest
import PhotoCore
@testable import Bauchgefuehl

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): Schalter, Auswahl der Woche, Zeitfenster, Anordnung und frühe Wehen.
@MainActor
final class BauchzeitTests: XCTestCase {
    private var savedLanguage: String?

    override func setUp() async throws { savedLanguage = UserDefaults.standard.string(forKey: AppLanguage.storageKey) }

    override func tearDown() async throws {
        if let savedLanguage {
            UserDefaults.standard.set(savedLanguage, forKey: AppLanguage.storageKey)
        } else {
            UserDefaults.standard.removeObject(forKey: AppLanguage.storageKey)
        }
    }

    private func inEveryLanguage(_ check: (String) -> Void) {
        for code in AppLanguage.supported {
            UserDefaults.standard.set(code, forKey: AppLanguage.storageKey)
            check(code)
        }
    }

    /// iPhone Air und iPhone SE.
    private struct Phone {
        let width: CGFloat
        let height: CGFloat
        let dateBottom: CGFloat
    }
    private let phones: [Phone] = [Phone(width: 420, height: 642, dateBottom: 206), Phone(width: 375, height: 429, dateBottom: 144)]

    private func plan(_ phone: Phone, legend: CGSize = CGSize(width: 212, height: 76), label: CGFloat = 86) -> BauchzeitPlan {
        BauchzeitPlan(width: phone.width, height: phone.height, columnX: phone.width * 200 / 393, dateBottom: phone.dateBottom,
                      legend: legend, week40: CGSize(width: label, height: 17))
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
        let suite = "look-test"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let container = try ModelContainer(for: Schema(Storage.models), configurations: [ModelConfiguration(isStoredInMemoryOnly: true)])
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: suite + ".badges")
        defaults.set("bold", forKey: LookVariant.storageKey)
        defaults.set(true, forKey: BauchzeitBild.knowsGripKey)
        DataEraser.eraseAll(context: container.mainContext, badges: badges, defaults: defaults)
        XCTAssertNil(defaults.object(forKey: LookVariant.storageKey))
        XCTAssertNil(defaults.object(forKey: BauchzeitBild.knowsGripKey))
    }

    // MARK: Woche wählen

    func testDraggingChoosesAWeekAndStaysThere() {
        var choice = WochenWahl(todayWeek: 23, todayDay: 4)
        XCTAssertTrue(choice.isToday)
        choice.drag(by: 0.1)
        XCTAssertEqual(choice.shown, 23, "beim Anfassen springt nichts")
        choice.drag(by: 6.5)
        XCTAssertEqual(choice.shown, 30)
        XCTAssertFalse(choice.isToday)
        choice.release()
        XCTAssertNil(choice.dragged)
        XCTAssertEqual(choice.picked, 30)
        XCTAssertEqual(choice.girth, Growing.share(week: 30))
        choice.drag(by: 99)
        XCTAssertEqual(choice.shown, 40)
        choice.drag(by: -99)
        XCTAssertEqual(choice.shown, 4)
        choice.release()
        choice.backToToday()
        XCTAssertTrue(choice.isToday)
        XCTAssertEqual(choice.girth, Growing.share(week: 23, day: 4))
    }

    func testDraggingBackToThisWeekMeansToday() {
        var choice = WochenWahl(todayWeek: 23, todayDay: 4, picked: 30)
        choice.drag(by: -7)
        XCTAssertEqual(choice.shown, 23)
        choice.release()
        XCTAssertNil(choice.picked)
        choice.step(1)
        XCTAssertEqual(choice.shown, 24)
        choice.step(-1)
        XCTAssertNil(choice.picked)
        choice.release()
        XCTAssertNil(choice.picked, "ohne Zug ändert Loslassen nichts")
    }

    func testEarlyAndLateWeeks() {
        let first = WochenWahl(todayWeek: 2, todayDay: 3)
        XCTAssertEqual(first.shown, 2)
        XCTAssertEqual(first.girth, 0)
        XCTAssertFalse(first.canStep(-1))
        var late = WochenWahl(todayWeek: 41, todayDay: 2)
        XCTAssertEqual(late.shown, 41)
        XCTAssertEqual(late.girth, 1)
        XCTAssertFalse(late.canStep(1))
        XCTAssertTrue(late.canStep(-1))
        late.step(-1)
        XCTAssertEqual(late.shown, 40)
        late.drag(by: -5)
        XCTAssertEqual(late.shown, 35)
    }

    func testVerticalMovesScroll() {
        XCTAssertFalse(WochenWahl.isSideways(CGSize(width: 9, height: -14)))
        XCTAssertFalse(WochenWahl.isSideways(CGSize(width: 10, height: 10)))
        XCTAssertTrue(WochenWahl.isSideways(CGSize(width: -14, height: 9)))
    }

    // MARK: Zeitfenster

    func testNextTwoOpenVisits() {
        XCTAssertEqual(Zeitfenster.next(from: 23, doneRaw: "us1,us2").map(\.id), ["glucose", "us3"])
        XCTAssertEqual(Zeitfenster.next(from: 8, doneRaw: "").map(\.id), ["us1", "us2"])
        XCTAssertEqual(Zeitfenster.next(from: 12, doneRaw: "").map(\.id), ["us2", "glucose"])
        XCTAssertEqual(Zeitfenster.next(from: 27, doneRaw: "").map(\.id), ["glucose", "us3"], "der Zeitraum läuft noch")
        XCTAssertEqual(Zeitfenster.next(from: 23, doneRaw: "glucose").map(\.id), ["us3"])
        XCTAssertTrue(Zeitfenster.next(from: 32, doneRaw: "").isEmpty)
    }

    func testBandCoversWholeWeeks() throws {
        let glucose = try XCTUnwrap(CareStep.all.first { $0.id == "glucose" })
        let edges = Zeitfenster.girths(glucose)
        XCTAssertEqual(edges.from, Growing.share(week: 24, day: 0))
        XCTAssertEqual(edges.to, Growing.share(week: 28), "27+6 gehört noch dazu")
    }

    // MARK: Anordnung

    func testNothingTouchesTheOuterLine() {
        for phone in phones {
            for label in [CGFloat(60), 86] {
                let plan = self.plan(phone, label: label)
                let outer = plan.line(1)
                let name = "\(phone.width), \(label)"
                for y in stride(from: plan.legend.minY - 8, through: plan.legend.maxY, by: 2) {
                    XCTAssertLessThan(outer.x(atY: y), plan.legend.minX - 8, "Erklärung an der Kurve, \(name)")
                }
                for y in stride(from: plan.week40.minY, through: plan.week40.maxY, by: 2) {
                    XCTAssertLessThan(outer.x(atY: y), plan.week40.minX - 4, "Woche 40 auf der Linie, \(name)")
                }
                XCTAssertGreaterThan(outer.x(atY: plan.week40.minY), plan.week40.minX - 24, "Woche 40 gehört zur Linie, \(name)")
                XCTAssertFalse(plan.week40.intersects(plan.legend), name)
                XCTAssertLessThanOrEqual(plan.legend.maxY, plan.height - 13, "Abstand zur Trennlinie, \(name)")
                for y in stride(from: phone.dateBottom - 140, through: phone.dateBottom, by: 2) {
                    XCTAssertLessThan(outer.x(atY: y), phone.width * 200 / 393, "Kurve im Termin, \(name)")
                }
                XCTAssertLessThan(plan.height, phone.height + 24, "Knopf bleibt sichtbar, \(name)")
            }
        }
    }

    func testFruitAndGripStayInPlaceInEveryWeek() {
        for phone in phones {
            for legend in [CGSize(width: 212, height: 76), .zero] {
                let plan = self.plan(phone, legend: legend)
                for week in WochenWahl.weeks {
                    let girth: CGFloat = Growing.share(week: Double(week))
                    let at: CGPoint = plan.handle(girth)
                    XCTAssertLessThan(at.x + BauchzeitPlan.grip, phone.width, "Woche \(week)")
                    let fruit: CGRect = plan.fruit(girth)
                    XCTAssertGreaterThan(fruit.minX, 0, "Woche \(week)")
                    XCTAssertLessThanOrEqual(fruit.maxX, at.x - BauchzeitPlan.grip, "Woche \(week)")
                    XCTAssertLessThan(fruit.midX, plan.line(girth).x(atY: fruit.minY), "Woche \(week)")
                    XCTAssertLessThan(plan.textTop(girth), plan.endTop - 40, "Woche \(week)")
                }
            }
        }
    }

    /// Der Vergleich passt in jeder Woche und Sprache in den Bauch, kein Wort bricht mitten im Wort um.
    func testComparisonFitsInEveryLanguage() {
        inEveryLanguage { code in
            for phone in phones {
                let plan = self.plan(phone)
                for week in WochenWahl.weeks {
                    let girth: CGFloat = Growing.share(week: Double(week))
                    let info = WeekInfo.info(for: week)
                    let start: CGFloat = plan.textTop(girth)
                    let bottom: CGFloat = plan.endTop - 34
                    let set = BauchzeitBild.fit(info.headline, measure: BauchzeitBild.measure(info), plan: plan, girth: girth, start: start, bottom: bottom,
                                                large: 17, small: 13)
                    let words: [String] = info.headline.split(separator: " ").map(String.init)
                    let longest: CGFloat = words.map { TextMass.width($0, set.size) }.max() ?? 0
                    XCTAssertLessThanOrEqual(longest, set.width, "\(code), Woche \(week), \(phone.width)")
                    XCTAssertGreaterThanOrEqual(set.size, 11)
                }
            }
        }
    }

    /// Die Uhr steht ganz auf der Seite; auf dem kleinen iPhone ist sie in der Mitte und braucht keinen Platz.
    func testClockStaysOffTheBelly() {
        XCTAssertEqual(BauchzeitBild.clockBottom(20), 0)
        let clock: CGFloat = BauchzeitBild.clockBottom(68)
        XCTAssertEqual(clock, 56)
        let plan = BauchzeitPlan(width: 420, height: 642, columnX: 214, dateBottom: 206, legend: CGSize(width: 184, height: 44),
                                 week40: CGSize(width: 62, height: 17), clock: clock)
        let early = FruehPlan(width: 420, height: 428, girth: Growing.share(week: 33), columnX: 192, titleBottom: 180,
                              table: CGSize(width: 225, height: 106), clock: clock)
        for y in stride(from: CGFloat(0), through: clock, by: 2) {
            XCTAssertLessThan(plan.line(0.5).x(atY: y), 50, "Höhe \(y)")
            XCTAssertLessThan(early.line.x(atY: y), 50, "frühe Wehen, Höhe \(y)")
        }
    }

    /// Band und Linie laufen an beiden Enden auf null zusammen, das Band berührt die gefüllte Fläche nie.
    func testBandAndOutlineTaper() throws {
        let glucose = try XCTUnwrap(CareStep.all.first { $0.id == "glucose" })
        let edges = Zeitfenster.girths(glucose)
        for phone in phones {
            let plan = self.plan(phone, legend: CGSize(width: 184, height: 44))
            let rect = CGRect(x: 0, y: 0, width: phone.width, height: plan.height)
            for week in [23.6, 25, 27] {
                let girth: CGFloat = Growing.share(week: week)
                let band: Path = BauchBand(plan: plan, from: edges.from, to: edges.to, girth: girth).path(in: rect)
                XCTAssertFalse(band.isEmpty, "Woche \(week)")
                let apex: CGPoint = plan.handle(girth)
                XCTAssertFalse(band.contains(CGPoint(x: apex.x + 1, y: apex.y)), "helle Fuge, Woche \(week)")
                XCTAssertLessThanOrEqual(band.boundingRect.maxX, plan.handle(edges.to).x + 2)
            }
            XCTAssertTrue(BauchBogen(plan: plan, girth: 1).path(in: rect).isEmpty, "am Termin gibt es keine zweite Linie")
            XCTAssertFalse(BauchBogen(plan: plan, girth: Growing.share(week: 38)).path(in: rect).isEmpty)
        }
        XCTAssertEqual(BauchRand.ease(-1), 0)
        XCTAssertEqual(BauchRand.ease(0.5), 0.5)
        XCTAssertEqual(BauchRand.ease(2), 1)
    }

    /// Der Strich beginnt auf dem Farbband und endet am Namen der Untersuchung.
    func testLabelIsTiedToItsBand() {
        for phone in phones {
            let plan = self.plan(phone, legend: CGSize(width: 184, height: 44))
            for step in CareStep.all where step.isVisit {
                let edges = Zeitfenster.girths(step)
                for week in 4...step.weeks.upperBound {
                    let girth: CGFloat = Growing.share(week: week, day: 3)
                    guard let anchor = plan.anchor(from: edges.from, to: edges.to, girth: girth) else {
                        XCTFail("\(step.id), Woche \(week)")
                        continue
                    }
                    XCTAssertGreaterThanOrEqual(anchor.x, plan.line(girth).x(atY: anchor.y))
                    XCTAssertLessThanOrEqual(anchor.x, plan.line(edges.to).x(atY: anchor.y))
                    XCTAssertGreaterThan(anchor.y, plan.handle(girth).y + BauchzeitPlan.grip)
                    XCTAssertLessThan(anchor.y, plan.legend.minY)
                }
            }
        }
    }

    /// Der Satz zum Griff steht in jeder Woche und Sprache frei: nicht über „Woche 40“ und nicht über der Untersuchung.
    func testGripHintStaysFree() {
        inEveryLanguage { code in
            let size = CGSize(width: TextMass.width(T("home.drag"), 12) + 22, height: 27)
            for phone in phones {
                for legend in [CGSize(width: 184, height: 44), CGSize(width: 212, height: 76)] {
                    let plan = self.plan(phone, legend: legend)
                    for week in WochenWahl.weeks {
                        let place: CGRect = plan.hint(Growing.share(week: Double(week)), size: size)
                        let name = "\(code), Woche \(week), \(phone.width)"
                        XCTAssertGreaterThanOrEqual(place.minX, 12, name)
                        XCTAssertLessThanOrEqual(place.maxX, phone.width - 12, name)
                        XCTAssertFalse(place.intersects(plan.week40), name)
                        XCTAssertFalse(place.intersects(plan.legend), name)
                        XCTAssertGreaterThan(place.minX - 8 - Pass.side, 44, "Platz für den Vergleich, " + name)
                    }
                }
            }
        }
    }

    /// Die Kontur ist überall glatt: Zwischen benachbarten Punkten ändert sich die Richtung nie sprunghaft.
    func testCurveHasNoWaves() {
        for girth in [0, 0.54, 1.0] {
            var turns = 0
            var before: Double = 0
            for index in 0..<560 {
                let q: Double = Double(index) * 0.25 - 20
                let bend: Double = BellyLine.reach(q + 0.5, girth: girth) - 2 * BellyLine.reach(q, girth: girth) + BellyLine.reach(q - 0.5, girth: girth)
                if abs(bend) > 0.004 {
                    if bend * before < 0 { turns += 1 }
                    before = bend
                }
            }
            XCTAssertLessThanOrEqual(turns, 8, "Rundung \(girth)")
        }
    }

    func testTapsReachGripWeekAndPage() {
        for phone in phones {
            let plan = self.plan(phone)
            let girth: CGFloat = Growing.share(week: 23, day: 4)
            let at: CGPoint = plan.handle(girth)
            XCTAssertEqual(plan.tap(CGPoint(x: at.x + 12, y: at.y), girth: girth), .step(1))
            XCTAssertEqual(plan.tap(CGPoint(x: at.x - 12, y: at.y), girth: girth), .step(-1))
            XCTAssertEqual(plan.tap(CGPoint(x: 40, y: at.y), girth: girth), .belly)
            let line = plan.line(Growing.share(week: 34))
            XCTAssertEqual(plan.tap(CGPoint(x: line.x(atY: at.y) - 1, y: at.y), girth: girth), .week(34))
            XCTAssertEqual(plan.tap(CGPoint(x: phone.width - 2, y: at.y), girth: girth), .none)
        }
    }

    func testLargerTextMakesThePictureTallerInsteadOfTight() {
        let small = BauchzeitPlan(width: 375, height: 429, columnX: 190, dateBottom: 210, legend: CGSize(width: 230, height: 110), week40: CGSize(width: 90, height: 22))
        XCTAssertGreaterThan(small.height, 429)
        XCTAssertGreaterThanOrEqual(small.unit, 2.49)
        XCTAssertLessThan(small.legend.maxY, small.height)
    }

    // MARK: Frühe Wehen

    private func contractions(_ minutes: [Double], now: Date) -> [Contraction] {
        minutes.map { ago in
            let start = now.addingTimeInterval(-ago * 60)
            return Contraction(start: start, end: start.addingTimeInterval(50))
        }
    }

    func testEarlyPageFollowsTheTimerRule() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let four = contractions([29, 22, 15, 8], now: now)
        XCTAssertTrue(FruehHinweis.applies(four, week: 33, now: now))
        XCTAssertTrue(FruehHinweis.applies(four, week: 36, now: now))
        XCTAssertFalse(FruehHinweis.applies(four, week: 37, now: now))
        XCTAssertFalse(FruehHinweis.applies(four, week: nil, now: now))
        XCTAssertFalse(FruehHinweis.applies(contractions([22, 15, 8], now: now), week: 33, now: now))
        XCTAssertFalse(FruehHinweis.applies(four, week: 33, now: now.addingTimeInterval(3600)), "nach einer Stunde vorbei")
    }

    /// Der Schutztext wird nur geteilt, nie gekürzt.
    func testEarlyTextKeepsEveryWord() {
        inEveryLanguage { code in
            let whole: String = T("ctr.early")
            let parts = FruehHinweis.split(whole)
            XCTAssertFalse(parts.reason.isEmpty, code)
            XCTAssertTrue(parts.reason.contains("37+0"), code)
            func letters(_ text: String) -> String { text.lowercased().filter { $0.isLetter || $0.isNumber } }
            XCTAssertEqual(letters(parts.reason + parts.action), letters(whole), code)
            XCTAssertTrue(T("home.early.count", 4).contains("4"), code)
        }
        XCTAssertEqual(FruehHinweis.split("Ruf an.").action, "Ruf an.")
    }

    /// Runder Bogen statt senkrechter Kante: Auf halber Höhe unter dem weitesten Punkt ist die Fläche schon deutlich schmaler.
    func testEarlyShapeIsRound() {
        for (width, wanted, top) in [(CGFloat(420), CGFloat(428), CGFloat(180)), (375, 237, 107)] {
            let plan = FruehPlan(width: width, height: wanted, girth: Growing.share(week: 33), columnX: width * 180 / 393, titleBottom: top,
                                 table: CGSize(width: 225, height: 106))
            let shape = BauchTropfen(line: plan.line, bottom: plan.height, roundness: plan.roundness)
            let apex: CGPoint = plan.line.apex
            XCTAssertEqual(plan.roundness, BauchTropfen.soft)
            XCTAssertLessThan(shape.edge(atY: apex.y + (plan.height - apex.y) * 0.5), apex.x * 0.95)
            XCTAssertLessThanOrEqual(plan.height, wanted + 60)
        }
    }

    func testTimedContractionsLieInsideTheBelly() {
        let table = CGSize(width: 225, height: 106)
        for (width, wanted, top) in [(CGFloat(420), CGFloat(428), CGFloat(180)), (375, 237, 107)] {
            for week in [20, 28, 33, 36] {
                let plan = FruehPlan(width: width, height: wanted, girth: Growing.share(week: Double(week)), columnX: width * 180 / 393, titleBottom: top, table: table)
                let shape = BauchTropfen(line: plan.line, bottom: plan.height)
                for y in [plan.tableTop, plan.tableTop + table.height] {
                    XCTAssertGreaterThanOrEqual(shape.edge(atY: y), Pass.side + table.width, "Woche \(week), \(width)")
                }
                XCTAssertGreaterThan(plan.tableTop, top, "Woche \(week)")
            }
        }
    }
}
