import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0055 (D225): leere Zustände in Stufe 2 (erster Start ohne Einträge). Logik-Ebene: kein Absturz, keine Division
/// durch null, freundliche Sätze ohne Zahl, ohne „ca.“ und ohne Druck.
final class Z2Gp0055EmptyStatesTests: XCTestCase {
    private var calendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "UTC") ?? .current
        return c
    }()

    private var monday: Date { calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 8)) ?? .now }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    private var plan: GainPlan {
        let year = calendar.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"
        ]))
    }

    private let gates: [GateState] = [.normal, GateState(protection: true), GateState(fewNumbersChosen: true),
                                      GateState(paused: true)]

    // MARK: Schlüssel

    func testKeysStage1UnchangedStage2Friendly() {
        XCTAssertEqual(Z2EmptyStates.todayKey(stage2: false), "nt3.empty")
        XCTAssertEqual(Z2EmptyStates.todayKey(stage2: true), "s2.nt3.empty")
        XCTAssertTrue(Z2EmptyStates.showsDaysEmptyHint(days: 0))
        XCTAssertFalse(Z2EmptyStates.showsDaysEmptyHint(days: 1))
        XCTAssertEqual(WeekReview.sentence(loggedDays: 0), T("s2.weekReview.empty"))
        XCTAssertEqual(WeekReview.sentence(loggedDays: 3), T("s2.weekReview.few"))
    }

    func testEmptyTextsAreCalmWithoutNumbersApproxOrPressure() throws {
        let pressure: [String] = ["muss", "musst", "sollst", "unbedingt", "must", "should", "have to", "guarantee",
                                  "garantiert", "versprochen", "schaffst", "ca.", "approx."]
        for language in ["de", "en"] {
            let t = try table(language)
            for key in Z2EmptyStates.keys {
                let text: String = try XCTUnwrap(t[key], "\(language): \(key) fehlt")
                XCTAssertFalse(text.isEmpty, "\(language): \(key)")
                XCTAssertNil(text.rangeOfCharacter(from: .decimalDigits), "\(language): \(key) nennt eine Zahl")
                XCTAssertFalse(text.contains("%"), "\(language): \(key) hat einen Platzhalter")
                let lower = text.lowercased()
                for word in pressure { XCTAssertFalse(lower.contains(word), "\(language): \(key) enthält \(word)") }
                XCTAssertEqual(NewSurfaceWording.approxCount(text), 0, "\(language): \(key)")
            }
            XCTAssertNotNil(t["s2.days.empty"]); XCTAssertNotNil(t["s2.nt3.empty"])
        }
    }

    // MARK: Keine Einträge: kein Absturz, keine Division durch null

    func testProgressSummaryWithoutEntries() {
        for gate in gates {
            for p in [nil, plan] as [GainPlan?] {
                for back in 0...3 {
                    let s = NewProgressSummary.make(plan: p, weights: [], meals: [], gate: gate, weeksBack: back,
                                                    now: monday, calendar: calendar)
                    XCTAssertEqual(s.week.count, 7)
                    XCTAssertFalse(s.week.contains { $0.hasEntries })
                    XCTAssertNil(s.currentKg)
                    XCTAssertNil(s.bmi)
                    if let days = s.recentEntryDays {
                        XCTAssertEqual(days, 0)
                        XCTAssertTrue(Z2EmptyStates.showsDaysEmptyHint(days: days))
                    }
                    if let progress = s.goalProgress { XCTAssertTrue(progress.isFinite) }
                    for point in s.rangePoints(.all) { XCTAssertTrue(point.kg.isFinite) }
                }
            }
        }
    }

    func testTodaySummaryWithoutEntries() {
        for p in [nil, plan] as [GainPlan?] {
            let s = NewTodaySummary.make(plan: p, meals: [], day: monday, calendar: calendar)
            XCTAssertEqual(s.mealCount, 0)
            XCTAssertTrue(s.kcalProgress.isFinite)
            XCTAssertEqual(s.kcalProgress, 0, accuracy: 0.0001)
            XCTAssertEqual(NewTodayWeek.progress(monday, plan: p, meals: [], calendar: calendar), 0)
            XCTAssertFalse(NewTodayWeek.hasEntries(monday, meals: [], calendar: calendar))
            XCTAssertEqual(NewTodayWeek.entryDots(for: NewTodayWeek.days(containing: monday, calendar: calendar),
                                                  meals: [], calendar: calendar), Array(repeating: false, count: 7))
        }
    }

    func testDaysWithEntriesWithoutEntries() {
        XCTAssertEqual(DaysWithEntries.count(dates: [], now: monday, calendar: calendar), 0)
        for gate in gates {
            let shown = DaysWithEntries.shown(dates: [], plan: plan, gate: gate, now: monday, calendar: calendar)
            if let shown { XCTAssertEqual(shown, 0) }
        }
    }

    func testWeekReviewWithoutEntries() {
        for gate in gates {
            for p in [nil, plan] as [GainPlan?] {
                let c = WeekReview.content(meals: [], weights: [], plan: p, state: gate, now: monday, calendar: calendar)
                XCTAssertFalse(c.showsNumbers)
                XCTAssertEqual(c.loggedDays, 0)
                XCTAssertTrue(c.averageKcal.isFinite)
                XCTAssertNil(c.weightChangeKg)
                XCTAssertFalse(c.sentence.isEmpty)
                // Schutzfall und zahlenarm: der ruhige Satz ohne Zahl.
                if gate.numberFree { XCTAssertEqual(c.sentence, T("p5.report.neutral")) }
                else { XCTAssertEqual(c.sentence, T("s2.weekReview.empty")) }
            }
        }
    }

    func testScreenshotArgumentIsInertByDefault() {
        // Ab Werk (ohne -shotStage / -shotWeekReview) ohne Wirkung.
        XCTAssertFalse(ScreenshotSupport.showsWeekReviewAnyDay)
    }
}
