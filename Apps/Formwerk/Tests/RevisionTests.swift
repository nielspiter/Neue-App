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
        try XCTUnwrap(BodyOutline.trace(ExampleBody.mask(variation: variation, scale: scale)))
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

    func testPaywallNamesNoPastDate() throws {
        let p = plan()
        XCTAssertEqual(AppRecipe.paywall(plan: p, now: try day(100)).headline, T("paywall.headline"))
        XCTAssertNotEqual(AppRecipe.paywall(plan: p, now: try day(10)).headline, T("paywall.headline"))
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
        let last = try outline()
        XCTAssertTrue(ShotCheck(outline: try outline(), last: nil).isGood)
        XCTAssertFalse(ShotCheck(outline: try outline(), last: nil).hasReference)
        let match = ShotCheck(outline: try outline(.init(waist: 0.003)), last: last)
        XCTAssertTrue(match.isGood)
        XCTAssertTrue(match.hasReference)
        XCTAssertEqual(ShotCheck(outline: nil, last: last).hints, [T("check.missing")])
        XCTAssertTrue(ShotCheck(outline: try outline(scale: 1.1), last: last).issues.contains(.cutOff))
        XCTAssertTrue(ShotCheck(outline: try outline(scale: 0.6), last: last).issues.contains(.distance))
        // Ein unbrauchbares altes Foto wird nicht dem neuen angelastet.
        XCTAssertTrue(ShotCheck(outline: try outline(), last: try outline(scale: 1.1)).isGood)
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
