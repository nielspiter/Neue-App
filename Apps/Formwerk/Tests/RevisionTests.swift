import XCTest
import PhotoCore
@testable import Formwerk

/// Plan über 12 Wochen hinaus, Schutzregeln, Prüfung nach der Aufnahme, Zeitleiste, Zahleneingabe, Sprache.
@MainActor
final class RevisionTests: XCTestCase {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func plan(_ values: [String: String] = [:], now: Date? = nil) -> BodyPlan {
        BodyPlan.make(from: OnboardingAnswers(values: values), now: now ?? start)
    }

    private func day(_ count: Int) throws -> Date {
        try XCTUnwrap(Calendar.current.date(byAdding: .day, value: count, to: start))
    }

    private func outline(_ variation: ExampleBody.Variation = .init(), scale: Double = 0.86) throws -> BodyOutline {
        var line = try XCTUnwrap(BodyOutline.trace(ExampleBody.mask(variation: variation, scale: scale)))
        line.capture = CaptureInfo(pitch: 0, outfit: "a")
        return line
    }

    // MARK: Plan

    func testPlanEndsAndStartsAgain() throws {
        let p = plan()
        XCTAssertFalse(p.isOver(now: try day(83)))
        XCTAssertTrue(p.isOver(now: try day(84)))
        XCTAssertEqual(p.share(now: try day(42)), 0.5, accuracy: 0.001)
        XCTAssertEqual(p.share(now: try day(400)), 1)
        let next = p.nextBlock(now: try day(90))
        XCTAssertFalse(next.isOver(now: try day(90)))
        XCTAssertEqual(next.week(now: try day(90)), 1)
        XCTAssertEqual(next.weightKg, p.weightKg)
    }

    // MARK: Bezahlseite

    func testTermsNameDayAndPrice() throws {
        let yearly = PlanLine(id: "y", isYearly: true, price: "39,99 €", perMonth: "3,33 €", trialDays: 7)
        XCTAssertTrue(yearly.terms(now: start).contains(try day(7).fullDay))
        XCTAssertTrue(yearly.terms(now: start).contains(T("pay.perYear", "39,99 €")))
        // Ohne Gratis-Tage wird heute abgebucht, ein späterer Tag darf nicht dastehen.
        let monthly = PlanLine(id: "m", isYearly: false, price: "9,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(monthly.terms(now: start), T("pay.terms.today", T("pay.perMonth", "9,99 €")))
    }

    func testDrawnExampleClaimsNoChange() {
        let example = PaywallExample.make(checkIns: [], hidesNumbers: false)
        XCTAssertEqual(example.title, T("pay.drawn"))
        XCTAssertEqual(example.labels.map(\.region), ["shoulders", "core", "legs"])
        XCTAssertTrue(example.labels.allSatisfy { $0.change == nil })
    }

    func testExampleLabelsNeverOverlap() {
        XCTAssertEqual(PaywallExample.rows([60, 140, 244], gap: 72, bottom: 244), [60, 140, 244])
        XCTAssertEqual(PaywallExample.rows([60, 84, 100], gap: 72, bottom: 244), [60, 132, 204])
        XCTAssertEqual(PaywallExample.rows([140, 244, 244], gap: 72, bottom: 244), [100, 172, 244])
        XCTAssertEqual(PaywallExample.rows([], gap: 72, bottom: 244), [])
    }

    // MARK: Verlauf und Woche

    func testHistoryShowsMissedAndPlannedDates() throws {
        let p = plan(["rhythm": "2"])
        let dates = [start, try day(14), try day(42)]
        let axis = HistoryAxis(entries: dates, checkIns: dates, plan: p, now: try day(44))
        XCTAssertEqual(axis.stops.map(\.kind), [.entry(0), .entry(1), .missed, .entry(2), .planned])
        XCTAssertTrue(axis.stops.allSatisfy(\.isLabelled))
        // Gleiche Abstände in Tagen sind gleiche Abstände auf dem Bildschirm.
        XCTAssertEqual(axis.stops[2].x - axis.stops[1].x, axis.stops[4].x - axis.stops[3].x, accuracy: 0.01)
        XCTAssertEqual(axis.width, 393, accuracy: 1)
        // Liegt der nächste Termin schon zurück, steht kein geplanter da.
        XCTAssertFalse(HistoryAxis(entries: dates, checkIns: dates, plan: p, now: try day(70)).stops.contains { $0.kind == .planned })
        XCTAssertTrue(HistoryAxis(entries: []).stops.isEmpty)
    }

    func testCrowdedHistoryKeepsTheNewestDate() throws {
        let dates = try (0..<6).map { try day($0 * 7) }
        let axis = HistoryAxis(entries: dates)
        XCTAssertEqual(axis.stops.count, 6)
        XCTAssertEqual(axis.stops.last?.isLabelled, true)
        let labelled = axis.stops.filter(\.isLabelled).map(\.x)
        for (a, b) in zip(labelled, labelled.dropFirst()) { XCTAssertGreaterThanOrEqual(b - a, HistoryAxis.labelGap) }
        // Zehn Jahre alte Fotos machen die Achse nicht endlos.
        XCTAssertLessThan(HistoryAxis(entries: [start, try day(3650)]).width, 3200)
    }

    func testTrainingRings() {
        XCTAssertEqual(TrainingRings.count(done: 2, goal: 4), 4)
        XCTAssertEqual(TrainingRings.count(done: 5, goal: 4), 5)
        XCTAssertEqual(TrainingRings.count(done: 7, goal: 4), 0)
    }

    func testAgeGrowsWithTheYears() throws {
        let year = Calendar.current.component(.year, from: start)
        let later = try XCTUnwrap(Calendar.current.date(byAdding: .year, value: 2, to: start))
        var p = plan(["birthYear": String(year - 30)])
        XCTAssertEqual(p.currentAge(now: start), 30)
        XCTAssertEqual(p.currentAge(now: later), 32)
        XCTAssertEqual(AppRecipe.analysisContext(plan: p, previous: nil, now: later)["age"], "32")
        // Pläne aus früheren Fassungen kennen kein Geburtsjahr.
        p.birthYear = nil
        XCTAssertEqual(p.currentAge(now: later), 32)
        XCTAssertEqual(p.nextBlock(now: later).currentAge(now: later), 32)
    }

    func testOldPlansStillOpen() throws {
        var fields = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(plan())) as? [String: Any])
        fields["birthYear"] = nil
        let data = try JSONSerialization.data(withJSONObject: fields)
        XCTAssertNil(try JSONDecoder().decode(BodyPlan.self, from: data).birthYear)
    }

    func testNoFatLossGoalForPeopleAtRisk() {
        XCTAssertEqual(plan(["goal": "defined", "sex": "female", "height": "175", "weight": "52"]).effectiveGoal, .health)
        XCTAssertEqual(plan(["goal": "recomp", "bodyFeel": "struggle"]).effectiveGoal, .health)
        XCTAssertEqual(plan(["goal": "muscle", "bodyFeel": "struggle"]).effectiveGoal, .muscle)
        XCTAssertEqual(plan(["goal": "recomp"]).effectiveGoal, .recomp)
        let context = AppRecipe.analysisContext(plan: plan(["goal": "defined", "height": "175", "weight": "52"]), previous: nil)
        XCTAssertEqual(context["goal"], BodyPlan.Goal.health.promptText)
    }

    func testTrainingRemindersFollowThePlan() {
        for count in 1...7 {
            let days = TrainingReminder.weekdays(for: count)
            XCTAssertEqual(days.count, count)
            XCTAssertEqual(Set(days).count, count)
            XCTAssertTrue(days.allSatisfy { (1...7).contains($0) })
            for day in days { XCTAssertTrue(TrainingReminder.allIDs.contains("\(TrainingReminder.id).\(day)")) }
        }
        XCTAssertTrue(TrainingReminder.allIDs.contains(TrainingReminder.id), "Die alte tägliche Erinnerung muss verschwinden")
        XCTAssertEqual(TrainingReminder.dayNames(for: 3, locale: Locale(identifier: "en")), "Mon, Wed, Fri")
    }

    // MARK: Fotos vergleichen

    func testShotCheck() throws {
        let now = try day(14)
        func check(_ line: BodyOutline?, _ earlier: BodyOutline?...) -> ShotCheck {
            ShotCheck(outline: line, date: now, earlier: earlier.map { BodyPhoto(date: start, outline: $0) })
        }
        let last = try outline()
        XCTAssertTrue(check(try outline()).isGood)
        XCTAssertFalse(check(try outline()).hasReference)
        let match = check(try outline(.init(waist: 0.003)), last)
        XCTAssertTrue(match.isGood)
        XCTAssertEqual(match.reference, start)
        XCTAssertEqual(check(nil, last).hints, [T("check.missing")])
        XCTAssertTrue(check(try outline(scale: 1.1), last).issues.contains(.cutOff))
        XCTAssertTrue(check(try outline(scale: 0.6), last).issues.contains(.distance))
        // Ein unbrauchbares altes Foto wird nicht dem neuen angelastet: Das neue wird das Startbild.
        let fresh = check(try outline(), try outline(scale: 1.1))
        XCTAssertTrue(fresh.isGood)
        XCTAssertTrue(fresh.becomesStart)
        XCTAssertFalse(fresh.hasReference)
    }

    func testNoTrendFromUnequalPhotos() throws {
        XCTAssertTrue(CheckInMath.areComparable(try outline(), try outline(.init(waist: 0.003))))
        XCTAssertFalse(CheckInMath.areComparable(try outline(), try outline(scale: 0.6)))
        XCTAssertFalse(CheckInMath.areComparable(nil, try outline()))
    }

    func testLineMovesBetweenPhotos() throws {
        let old = try outline(.init(waist: 0.0055)), new = try outline()
        let first = LineMorph.points(from: old, to: new, part: 0), last = LineMorph.points(from: old, to: new, part: 1)
        XCTAssertEqual(first.count, BodyOutline.pointCount)
        XCTAssertEqual(first, old.points.map { old.inBody($0) })
        let goal = new.points.map { new.inBody($0) }
        for (a, b) in zip(last, goal) {
            XCTAssertEqual(a.x, b.x, accuracy: 0.0001)
            XCTAssertEqual(a.y, b.y, accuracy: 0.0001)
        }
    }

    func testTimelineStops() throws {
        let stops = LineMorph.stops([start, try day(10), try day(40)])
        XCTAssertEqual(stops[0], 0)
        XCTAssertEqual(stops[1], 0.25, accuracy: 0.01)
        XCTAssertEqual(stops[2], 1)
        XCTAssertEqual(LineMorph.stops([start, start]), [0, 1])
        XCTAssertEqual(LineMorph.segment(at: 0, stops: [0, 0.25, 1]).index, 0)
        XCTAssertEqual(LineMorph.segment(at: 0, stops: [0, 0.25, 1]).part, 0)
        XCTAssertEqual(LineMorph.segment(at: 1, stops: [0, 0.25, 1]).index, 1)
        XCTAssertEqual(LineMorph.segment(at: 1, stops: [0, 0.25, 1]).part, 1)
        XCTAssertEqual(LineMorph.segment(at: 0.625, stops: [0, 0.25, 1]).part, 0.5, accuracy: 0.001)
        XCTAssertEqual(LineMorph.nearest(to: 0.2, stops: [0, 0.25, 1]), 1)
    }

    // MARK: Eingabe, Tabelle, Sprache

    func testNumbersAcceptCommaAndPoint() {
        XCTAssertEqual(NumberInput.value("81,4", in: NumberInput.weight), 81.4)
        XCTAssertEqual(NumberInput.value(" 81.44 ", in: NumberInput.weight), 81.4)
        for wrong in ["", "abc", "8", "999", "8,1,4", "nan"] {
            XCTAssertNil(NumberInput.value(wrong, in: NumberInput.weight), wrong)
        }
    }

    func testTableOpensWithUmlauts() {
        XCTAssertTrue(CheckInExport.make(checkIns: []).csv.hasPrefix("\u{FEFF}"))
    }

    func testCoreFollowsTheChosenLanguage() {
        let before = UserDefaults.standard.string(forKey: FormLanguage.key)
        defer {
            UserDefaults.standard.set(before, forKey: FormLanguage.key)
            FormLanguage.applyToCore()
        }
        for (code, word) in [("fr", "Fermer"), ("de", "Schließen")] {
            UserDefaults.standard.set(code, forKey: FormLanguage.key)
            FormLanguage.applyToCore()
            XCTAssertEqual(CoreText.current("common.close"), word)
            XCTAssertEqual(CoreText.current("consent.title"), T("kern.consent.title"))
            XCTAssertTrue(CoreText.current("consent.details.text").contains(T("kern.consent.device")))
        }
    }
}
