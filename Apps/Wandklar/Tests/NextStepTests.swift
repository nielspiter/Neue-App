import SwiftData
import SwiftUI
import XCTest
import PhotoCore
@testable import Wandklar

/// Dringlichkeit, nächster Schritt, wichtigste Stelle, Kringel, Beispieldaten und Bezahlseite.
@MainActor
final class NextStepTests: XCTestCase {
    private func demo(_ change: (inout MoldAnalysis) -> Void = { _ in }) throws -> MoldAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoMold", withExtension: "json"))
        var analysis = try JSONDecoder().decode(MoldAnalysis.self, from: Data(contentsOf: url))
        change(&analysis)
        return analysis
    }

    private func crack(_ urgency: Urgency) throws -> MoldAnalysis {
        try demo {
            $0.finding.kind = FindingKind.crack.rawValue
            $0.moldLikely = false
            $0.urgency = urgency.rawValue
        }
    }

    private func memory() throws -> ModelContext {
        ModelContext(try ModelContainer(for: Spot.self, SpotCheck.self, ClimateReading.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true)))
    }

    // MARK: Zweiter Knopf im Befund

    /// Nie halb verdeckt: unsichtbar, bis er ganz über der festen Leiste steht; für VoiceOver bleibt er erreichbar.
    func testSecondButtonIsNeverHalfCovered() {
        XCTAssertEqual(WholeAbove.opacity(bottom: 700, limit: 710), 1)
        XCTAssertEqual(WholeAbove.opacity(bottom: 710, limit: 710), 1)
        XCTAssertLessThan(WholeAbove.opacity(bottom: 730, limit: 710), 0.02)
        XCTAssertGreaterThan(WholeAbove.opacity(bottom: 730, limit: 710), 0.01)
        XCTAssertEqual(WholeAbove.opacity(bottom: 730, limit: 0), 1, "noch nicht gemessen")
    }

    // MARK: Nächster Schritt

    func testMoldAlwaysEndsInAClearStep() throws {
        let analysis = try demo()
        XCTAssertEqual(Rules.nextStep(analysis, sensitive: true, householdKnown: true), .professional(sensitive: true))
        XCTAssertEqual(Rules.nextStep(analysis, sensitive: false, householdKnown: false), .askHousehold)
        XCTAssertEqual(Rules.nextStep(analysis, sensitive: false, householdKnown: true), .selfRemoval)
        let blurry = try demo { $0.confidence = "low" }
        XCTAssertEqual(Rules.nextStep(blurry, sensitive: false, householdKnown: true), .notSelf)
        let large = try demo { $0.areaCm2 = 6000 }
        XCTAssertEqual(Rules.nextStep(large, sensitive: false, householdKnown: true), .professional(sensitive: false))
        // Ein harmloseres neues Foto hebt den früheren Befund nicht auf.
        XCTAssertEqual(Rules.nextStep(analysis, sensitive: false, householdKnown: true, earlier: [large]), .professional(sensitive: false))
    }

    /// Ein Riss bekommt nie eine Entwarnung und immer den Satz, wann jemand vom Fach schauen muss.
    func testCrackIsNeverAnAllClear() throws {
        let quiet = try crack(.observe), urgent = try crack(.actSoon)
        XCTAssertEqual(Rules.nextStep(quiet, sensitive: false, householdKnown: true), .watchCrack)
        XCTAssertEqual(Rules.nextStep(urgent, sensitive: false, householdKnown: true), .professional(sensitive: false))
        for analysis in [quiet, urgent] {
            let step = Rules.nextStep(analysis, sensitive: false, householdKnown: true)
            XCTAssertTrue(Rules.nextStepText(analysis, step: step, sensitive: false).body.contains(T("result.next.crack")))
        }
        XCTAssertEqual(Rules.nextStepText(quiet, step: .watchCrack, sensitive: false).title, T("result.next.watch"))
    }

    func testOtherFindingsStayUnderWatch() throws {
        let paint = try demo { $0.finding.kind = FindingKind.paintDamage.rawValue; $0.moldLikely = false; $0.urgency = "observe" }
        let step = Rules.nextStep(paint, sensitive: true, householdKnown: true)
        XCTAssertEqual(step, .watch)
        XCTAssertFalse(step.isWarning)
        XCTAssertEqual(Rules.nextStepText(paint, step: step, sensitive: true).title, T("result.next.watch"))
    }

    /// Rät die KI von der Fachfirma ab, die App aber nicht, darf die Begründung der KI nicht danebenstehen.
    func testReasonNeverContradictsTheAdvice() throws {
        let analysis = try demo()
        XCTAssertFalse(analysis.professional.needed)
        XCTAssertNil(Rules.professionalReason(analysis, sensitive: true))
        let text = Rules.nextStepText(analysis, step: .professional(sensitive: true), sensitive: true)
        XCTAssertEqual(text.title, T("result.next.mold"))
        XCTAssertEqual(text.body, T("result.next.sensitive"))
        XCTAssertFalse(text.body.contains(analysis.professional.reason))
        let large = try demo { $0.areaCm2 = 6000 }
        XCTAssertTrue(Rules.nextStepText(large, step: .professional(sensitive: true), sensitive: true).body.contains(T("result.pro.area")))
    }

    func testTodayNamesTheWayToTheProfessionals() throws {
        let analysis = try demo()
        XCTAssertEqual(Rules.todaySteps(analysis, needsProfessional: false, isTenant: true), analysis.immediateSteps)
        let tenant = Rules.todaySteps(analysis, needsProfessional: true, isTenant: true)
        XCTAssertEqual(tenant.first, T("result.today.tenant"))
        XCTAssertEqual(Array(tenant.dropFirst()), analysis.immediateSteps)
        XCTAssertEqual(Rules.todaySteps(analysis, needsProfessional: true, isTenant: false).first, T("result.today.owner"))
        // Wasser zuerst abstellen, dann telefonieren.
        let water = try demo { $0.finding.kind = FindingKind.waterDamage.rawValue }
        XCTAssertEqual(Rules.todaySteps(water, needsProfessional: true, isTenant: false).firstIndex(of: T("result.today.owner")), 1)
        let empty = try demo { $0.immediateSteps = ["  "] }
        XCTAssertTrue(Rules.todaySteps(empty, needsProfessional: false, isTenant: false).isEmpty)
        XCTAssertEqual(Rules.todaySteps(empty, needsProfessional: true, isTenant: false).count, 1)
    }

    // MARK: Wichtigste Stelle

    func testMostUrgentSpotComesFirst() throws {
        let context = try memory()
        func spot(_ urgency: String, due: Bool) throws -> Spot {
            let spot = Spot(room: .bathroom, label: "", kind: .paintDamage)
            spot.nextCheckAt = Calendar.current.date(byAdding: .day, value: due ? 0 : 5, to: .now)
            context.insert(spot)
            let analysis = try demo { $0.finding.kind = FindingKind.paintDamage.rawValue; $0.moldLikely = false; $0.areaCm2 = 100; $0.urgency = urgency }
            let check = SpotCheck(analysis: analysis, photo: nil)
            context.insert(check)
            check.spot = spot
            return spot
        }
        let calm = try spot("observe", due: false), due = try spot("observe", due: true), now = try spot("act_now", due: false)
        try context.save()
        XCTAssertEqual(HomeHero.pick([calm, due, now], sensitive: false)?.id, now.id)
        XCTAssertEqual(HomeHero.pick([calm, due], sensitive: false)?.id, due.id)
        XCTAssertEqual(HomeHero.reason(now, sensitive: false), .now)
        XCTAssertEqual(HomeHero.reason(due, sensitive: false), .due)
        XCTAssertEqual(HomeHero.reason(calm, sensitive: false), .watching)
        for item in [calm, due, now] { item.resolvedAt = .now }
        XCTAssertNil(HomeHero.pick([calm, due, now], sensitive: false))
    }

    // MARK: Beispieldaten

    /// Die Bilderstraße startet mehrmals auf einer Installation: Jeder Start ersetzt die Beispieldaten.
    func testSampleDataReplacesItself() throws {
        let context = try memory()
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "tests.badges.seed")
        defer {
            badges.reset()
            for key in UserDefaults.standard.dictionaryRepresentation().keys where key.hasPrefix("wandklar.air.") {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        for today in [false, true, false] {
            ScreenshotSupport.seed(try demo(), today: today, context: context, badges: badges)
            let spots = try context.fetch(FetchDescriptor<Spot>())
            XCTAssertEqual(spots.count, 3)
            let corner = try XCTUnwrap(spots.first { $0.room == .living })
            XCTAssertEqual(corner.checks.count, today ? 3 : 2)
            XCTAssertEqual(corner.trend, .growing)
            XCTAssertEqual(corner.isCheckDue, !today)
            XCTAssertEqual(try XCTUnwrap(spots.first { $0.room == .bedroom }).trend, .stable)
            XCTAssertTrue(try XCTUnwrap(spots.first { $0.room == .bathroom }).isResolved)
            XCTAssertEqual(HomeHero.pick(spots, sensitive: true)?.id, corner.id)
            XCTAssertTrue(spots.flatMap(\.checks).allSatisfy { $0.photo != nil && $0.outline != nil })
        }
    }

    // MARK: Kringel

    func testWallPictureKeepsTheOutlineInView() {
        let frame = CGSize(width: 393, height: 250)
        let images = [CGSize(width: 1024, height: 1536), CGSize(width: 1024, height: 683), CGSize(width: 1000, height: 667), CGSize(width: 900, height: 1200)]
        for image in images {
            for outline in DemoOutline.corner + DemoOutline.wardrobe + [DemoOutline.scan, DemoOutline.joint] {
                let rect = PhotoFit.wall(image: image, frame: frame, focus: outline.bounds)
                let box = CGRect(x: rect.minX + outline.bounds.minX * rect.width, y: rect.minY + outline.bounds.minY * rect.height,
                                 width: outline.bounds.width * rect.width, height: outline.bounds.height * rect.height)
                XCTAssertTrue(CGRect(origin: .zero, size: frame).insetBy(dx: -0.5, dy: -0.5).contains(box), "\(image) \(box)")
            }
            let plain = PhotoFit.wall(image: image, frame: frame, focus: nil)
            XCTAssertTrue(plain.insetBy(dx: -0.5, dy: -0.5).contains(CGRect(origin: .zero, size: frame)))
        }
    }

    /// Dasselbe Foto erscheint auf Start (dort das neueste) und im Vergleich mit dem heutigen etwa gleich groß.
    func testSamePhotoLooksTheSameSizeOnStartAndInComparison() {
        let photo = CGSize(width: 1024, height: 1536)
        let first = DemoOutline.cornerFirst.bounds, second = DemoOutline.cornerSecond.bounds, today = DemoOutline.cornerToday.bounds
        let start = PhotoFit.wall(image: photo, frame: CGSize(width: 390, height: 250), focus: second.union(first), zoom: WallPicture.seriesZoom)
        let compared = PhotoFit.wall(image: photo, frame: CGSize(width: 390, height: 240), focus: today.union(second), zoom: WallPicture.seriesZoom)
        XCTAssertEqual(start.width / compared.width, 1, accuracy: 0.15)
        XCTAssertLessThan(second.width * start.width, today.width * compared.width * 0.65)
    }

    func testStrokeGrowsAndRunsPastItsStart() {
        let photo = CGRect(x: 0, y: 0, width: 300, height: 200)
        let line = DemoOutline.cornerToday.samples(in: photo)
        XCTAssertTrue(KringelInk.path(line, width: 3.4, part: 0).isEmpty)
        let half = KringelInk.path(line, width: 3.4, part: 0.4).boundingRect
        let full = KringelInk.path(line, width: 3.4).boundingRect
        XCTAssertLessThan(half.width, full.width)
        XCTAssertTrue(photo.insetBy(dx: -10, dy: -10).contains(full))
        XCTAssertLessThan(KringelInk.halfWidth(at: 1, width: 4), KringelInk.halfWidth(at: 0.5, width: 4))
        XCTAssertTrue(KringelInk.path([], width: 3).isEmpty)
    }

    /// Beim Überblenden liegt der größere Fleck nie sichtbar außerhalb des Kringels.
    func testLineSurroundsBothPhotosWhileBlending() {
        let growing = Outline.stage(0.5, growing: true)
        XCTAssertEqual(growing.line, 1)
        XCTAssertGreaterThan(growing.photo, 0.2)
        let shrinking = Outline.stage(0.5, growing: false)
        XCTAssertEqual(shrinking.line, 0)
        for grows in [true, false] {
            let start = Outline.stage(0, growing: grows), end = Outline.stage(1, growing: grows)
            XCTAssertEqual(start.line + start.photo, 0)
            XCTAssertEqual(end.line + end.photo, 2)
        }
    }

    func testCutoutsShareOneScale() {
        let scale = KringelCutout.scale(for: DemoOutline.corner, maxWidth: 176, maxHeight: 116)
        let sizes = DemoOutline.corner.map { KringelCutout.size($0, scale: scale) }
        XCTAssertTrue(sizes.allSatisfy { $0.width <= 176.5 && $0.height <= 116.5 })
        XCTAssertLessThan(sizes[0].width, sizes[1].width)
        XCTAssertLessThan(sizes[1].width, sizes[2].width)
    }

    /// Die Beispielreihe zeigt dieselbe Ecke: Jeder Kringel liegt ganz im nächsten, Flächen und Umrisse wachsen stetig.
    func testCornerSeriesGrowsInPlace() {
        let rings = DemoOutline.corner, areas = ScreenshotSupport.cornerAreas
        XCTAssertEqual(rings.count, areas.count)
        for (small, big) in zip(rings, rings.dropFirst()) {
            let shape = big.path(in: CGRect(x: 0, y: 0, width: 1, height: 1))
            XCTAssertTrue(small.points.allSatisfy { shape.contains($0) })
            // Der Fleck wächst aus der Raumecke: Linker und oberer Rand bleiben am Ort, nach rechts und unten wird er größer.
            XCTAssertEqual(small.bounds.minX, big.bounds.minX, accuracy: 0.02)
            XCTAssertEqual(small.bounds.minY, big.bounds.minY, accuracy: 0.02)
            XCTAssertLessThan(small.bounds.maxX, big.bounds.maxX)
            XCTAssertLessThan(small.bounds.maxY, big.bounds.maxY)
        }
        for (small, big) in zip(areas, areas.dropFirst()) { XCTAssertLessThan(small, big) }
        for index in rings.indices {
            // Umriss und Foto gehören zusammen, die Raumecke liegt in jedem Kringel.
            let size = DemoPhoto.image("murento-ecke-\(index + 1)")?.size ?? .zero
            XCTAssertEqual(size, CGSize(width: 1024, height: 1536))
            XCTAssertEqual(rings[index].aspect, 1024.0 / 1536, accuracy: 0.001)
            XCTAssertTrue(rings[index].path(in: CGRect(x: 0, y: 0, width: 1, height: 1)).contains(CGPoint(x: 0.283, y: 0.311)))
        }
    }

    /// Das hohe Beispielfoto reicht auf Startseite, Befund, Vergleich und Bezahlseite bis an beide Ränder.
    func testCornerPhotosFillTheWidth() {
        let photo = CGSize(width: 1024, height: 1536)
        let places: [(Outline, CGFloat, CGFloat)] = [
            (DemoOutline.cornerSecond, 250, 18), (DemoOutline.cornerSecond, 190, 18), (DemoOutline.cornerToday, 212, 18),
            (DemoOutline.cornerToday, 190, 8), (DemoOutline.cornerToday, 240, 18), (DemoOutline.cornerSecond, 124, 14)
        ]
        for width in [CGFloat(375), 393, 440] {
            for (outline, height, margin) in places {
                let frame = CGSize(width: width, height: height)
                let rect = PhotoFit.wall(image: photo, frame: frame, focus: outline.bounds, top: margin, bottom: margin)
                XCTAssertTrue(rect.insetBy(dx: -0.5, dy: -0.5).contains(CGRect(origin: .zero, size: frame)), "\(frame) \(rect)")
            }
        }
    }

    /// Befund und Dringlichkeit stehen in einer Aussage; die Beispielfotos rechnen mit der Uhrzeit aus der Statusleiste.
    func testStatementNamesFindingAndUrgency() {
        for level in [Urgency.observe, .actSoon, .actNow] {
            let text = level.statement(.mold)
            XCTAssertTrue(text.contains(FindingKind.mold.suspectedTitle), text)
            XCTAssertGreaterThan(text.count, FindingKind.mold.suspectedTitle.count + 3)
        }
        let now = Date(timeIntervalSince1970: 1_798_250_000)
        if !UserDefaults.standard.bool(forKey: "seedDemo") { XCTAssertEqual(ScreenshotSupport.clock(now), now) }
    }

    // MARK: Fragen am Anfang

    @MainActor
    func testNoneExcludesOtherHouseholdAnswers() {
        let kids = OnboardingOption("kids", title: ""), lungs = OnboardingOption("lungs", title: ""), none = OnboardingOption("none", title: "")
        let all = [kids, lungs, none]
        XCTAssertEqual(QuestionsPage.selection(["kids"], tapping: lungs, options: all), ["kids", "lungs"])
        XCTAssertEqual(QuestionsPage.selection(["kids", "lungs"], tapping: none, options: all), ["none"])
        XCTAssertEqual(QuestionsPage.selection(["none"], tapping: lungs, options: all), ["lungs"])
        XCTAssertEqual(QuestionsPage.selection(["lungs"], tapping: lungs, options: all), [])
        XCTAssertEqual(QuestionsPage.selection(["none"], tapping: none, options: all), [])
    }

    @MainActor
    func testOnlyChangedSpotsShowTheirPhotoRow() {
        XCTAssertTrue(SpotsView.showsChange(.growing))
        XCTAssertTrue(SpotsView.showsChange(.shrinking))
        XCTAssertFalse(SpotsView.showsChange(.stable))
        XCTAssertFalse(SpotsView.showsChange(.unclear))
    }

    // MARK: Bezahlseite

    func testTermsNameDateAndPrice() {
        let start = Date(timeIntervalSince1970: 1_798_000_000)
        let trial = PlanLine(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        let charge = Calendar.current.date(byAdding: .day, value: 7, to: start) ?? start
        XCTAssertTrue(trial.terms(now: start).contains(charge.longDay))
        XCTAssertTrue(trial.terms(now: start).contains(trial.priceText))
        let monthly = PlanLine(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(monthly.terms(now: start), T("paywall.terms.today", monthly.priceText))
        XCTAssertNil(PurchaseNotice.restored(.restored))
        XCTAssertNotNil(PurchaseNotice.restored(.notFound))
    }

    /// Jeder Raum hat eine Fassung für den Satzanfang.
    func testRoomsReadAsASentence() {
        for room in Room.allCases {
            XCTAssertFalse(room.inRoom.hasPrefix("room.in."))
            XCTAssertTrue(T("home.hero.growing", room.inRoom).contains(room.inRoom))
        }
    }
}
