import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0065 (D235, Inventar Nr. 16): Tempo als Zahl mit Schieber und Kasten „etwa am …“ auf „Ziel und Tempo“.
/// Datumsrechnung (Grenzen, Tempo 0, Ziel erreicht), Schalter (Stufe 1/2, alte Oberfläche, Startargument),
/// Schutzfall aus, kein Abnehmen, Texte DE+EN ohne „ca.“.
final class Z2Gp0065PaceTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func answers(_ goal: String, ed: String = "no") -> OnboardingAnswers {
        let year = Calendar.current.component(.year, from: .now) - 30
        let values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": ed, "target": "75"
        ]
        return OnboardingAnswers(values: values)
    }

    private func plan(_ goal: String = NewQuestionnaire.buildRaw) -> GainPlan {
        let input = answers(goal)
        let normalized: OnboardingAnswers = NewQuestionnaire.planAnswers(input)
        return P8Questionnaire.adjust(GainPlan.make(from: normalized, now: now), answers: input)
    }

    private func defaults(newSurface: Bool?, stage2: Bool?, argument: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2pace-" + UUID().uuidString)!
        if let newSurface { d.set(newSurface, forKey: NewSurface.defaultsKey) }
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        // Startargument kommt als Text „YES“.
        if let argument { d.set(argument ? "YES" : "NO", forKey: Z2Pace.defaultsKey) }
        return d
    }

    private func weeksLater(_ weeks: Int) -> Date {
        calendar.date(byAdding: .weekOfYear, value: weeks, to: now)!
    }

    // MARK: Datumsrechnung

    func testDateIsWholeWeeksRoundedUp() {
        XCTAssertEqual(Z2Pace.reach(currentKg: 70, targetKg: 76, paceKgPerWeek: 0.4, now: now, calendar: calendar),
                       .date(weeksLater(15), weeks: 15), "6 / 0,4 = 15 Wochen, nicht 16")
        XCTAssertEqual(Z2Pace.reach(currentKg: 70, targetKg: 71, paceKgPerWeek: 0.3, now: now, calendar: calendar),
                       .date(weeksLater(4), weeks: 4), "1 / 0,3 = 3,33 → 4 Wochen")
    }

    func testSliderBoundsOfThePlan() {
        let range = GoalLimits.paceRange
        XCTAssertEqual(Z2Pace.reach(currentKg: 70, targetKg: 71, paceKgPerWeek: range.lowerBound, now: now, calendar: calendar),
                       .date(weeksLater(10), weeks: 10), "langsamste Stufe 0,1 kg")
        XCTAssertEqual(Z2Pace.reach(currentKg: 70, targetKg: 71, paceKgPerWeek: range.upperBound, now: now, calendar: calendar),
                       .date(weeksLater(2), weeks: 2), "schnellste Stufe 0,6 kg")
    }

    func testSameWeeksAsGoalChangePreview() {
        let p = plan()
        let preview = GoalChange.preview(plan: p, targetWeight: p.targetWeight, pace: 0.25, currentKg: p.startWeight,
                                         now: now, calendar: calendar)
        let reach = Z2Pace.reach(currentKg: p.startWeight, targetKg: preview.targetWeight, paceKgPerWeek: preview.pace,
                                 now: now, calendar: calendar)
        XCTAssertEqual(reach, .date(preview.goalDate, weeks: preview.weeks))
    }

    func testZeroPaceGivesNoDate() {
        XCTAssertEqual(Z2Pace.reach(currentKg: 70, targetKg: 75, paceKgPerWeek: 0, now: now, calendar: calendar), .none)
        XCTAssertEqual(Z2Pace.reach(currentKg: 70, targetKg: 75, paceKgPerWeek: -0.3, now: now, calendar: calendar), .none)
        XCTAssertEqual(Z2Pace.reach(currentKg: .nan, targetKg: 75, paceKgPerWeek: 0.3, now: now, calendar: calendar), .none)
        XCTAssertEqual(Z2Pace.reach(currentKg: 70, targetKg: .infinity, paceKgPerWeek: 0.3, now: now, calendar: calendar), .none)
        XCTAssertEqual(Z2Pace.reach(currentKg: 0, targetKg: 75, paceKgPerWeek: 0.3, now: now, calendar: calendar), .none)
    }

    func testGoalReachedAndNeverLosing() {
        XCTAssertEqual(Z2Pace.reach(currentKg: 75, targetKg: 75, paceKgPerWeek: 0.3, now: now, calendar: calendar), .reached)
        XCTAssertEqual(Z2Pace.reach(currentKg: 76, targetKg: 75, paceKgPerWeek: 0.3, now: now, calendar: calendar), .reached,
                       "Ziel unter dem Gewicht: kein Abnehm-Datum")
        XCTAssertEqual(Z2Pace.reach(currentKg: 76, targetKg: 75, paceKgPerWeek: 0, now: now, calendar: calendar), .reached)
    }

    func testDateTextHasDayMonthYear() {
        let text = Z2Pace.dateText(weeksLater(15), locale: Locale(identifier: "de_DE"))
        XCTAssertTrue(text.contains("2027"), text)
        XCTAssertFalse(text.isEmpty)
    }

    // MARK: Schalter

    func testOffByDefault() {
        XCTAssertFalse(Z2Pace.isOn(defaults: defaults(newSurface: nil, stage2: nil, argument: nil),
                                   newSurfaceFallback: false, stage2Fallback: false))
        XCTAssertFalse(Z2Pace.isOn(defaults: defaults(newSurface: nil, stage2: nil, argument: nil),
                                   newSurfaceFallback: true, stage2Fallback: true), "auch mit Stufe 2 ab Werk (TestFlight): aus")
        XCTAssertFalse(Z2Pace.isOn(defaults: defaults(newSurface: true, stage2: true, argument: nil),
                                   newSurfaceFallback: false, stage2Fallback: false), "Stufe 2 ohne Argument: aus")
    }

    func testNeedsNewSurfaceStage2AndArgument() {
        XCTAssertTrue(Z2Pace.isOn(defaults: defaults(newSurface: true, stage2: true, argument: true),
                                  newSurfaceFallback: false, stage2Fallback: false), "neue Oberfläche + Stufe 2 + Argument")
        XCTAssertFalse(Z2Pace.isOn(defaults: defaults(newSurface: true, stage2: false, argument: true),
                                   newSurfaceFallback: false, stage2Fallback: true), "Stufe 1: aus")
        XCTAssertFalse(Z2Pace.isOn(defaults: defaults(newSurface: false, stage2: true, argument: true),
                                   newSurfaceFallback: true, stage2Fallback: true), "alte Oberfläche: aus")
        XCTAssertFalse(Z2Pace.isOn(defaults: defaults(newSurface: true, stage2: true, argument: false),
                                   newSurfaceFallback: false, stage2Fallback: false), "Argument NO: aus")
    }

    func testStage2DefaultIsRespected() {
        // Stufe 2 ab Werk (ohne gespeicherte Wahl) zählt wie eingeschaltet, nur das Argument fehlt dann noch.
        XCTAssertTrue(Z2Pace.isOn(defaults: defaults(newSurface: true, stage2: nil, argument: true),
                                  newSurfaceFallback: false, stage2Fallback: true))
    }

    // MARK: Plan und Schutz

    func testShownForBuildPlanInNormalState() {
        XCTAssertTrue(Z2Pace.shows(plan: plan(), state: .normal, on: true))
        XCTAssertTrue(Z2Pace.shows(plan: plan(), state: .littleAppetiteOnly, on: true))
        XCTAssertFalse(Z2Pace.shows(plan: plan(), state: .normal, on: false), "ohne Schalter nie")
        XCTAssertFalse(Z2Pace.shows(plan: nil, state: .normal, on: true))
    }

    func testProtectionTurnsElementOff() {
        var ed = plan()
        ed.edCaution = true
        XCTAssertFalse(Z2Pace.shows(plan: ed, state: .normal, on: true), "Essstörungs-Schutz am Plan")
        var low = plan()
        low.lowBMI = true
        XCTAssertFalse(Z2Pace.shows(plan: low, state: .normal, on: true), "niedriger BMI")
        XCTAssertFalse(Z2Pace.shows(plan: plan(), state: .protectionCase, on: true), "Schutzfall im Zustand")
        XCTAssertFalse(Z2Pace.shows(plan: plan(), state: .fewNumbersOnly, on: true), "zahlenarm: keine Zahlen")
        XCTAssertFalse(Z2Pace.shows(plan: ed, state: GateState.current(plan: ed), on: true))
    }

    func testNoLosingNoMaintaining() {
        var lose = plan()
        lose.currentPhase = .lose
        XCTAssertFalse(Z2Pace.shows(plan: lose, state: .normal, on: true), "Abnehmen bleibt aus")
        var hold = plan()
        hold.currentPhase = .maintain
        XCTAssertFalse(Z2Pace.shows(plan: hold, state: .normal, on: true), "Halten: kein Tempo")
        XCTAssertFalse(Z2Pace.shows(plan: plan("maintain"), state: .normal, on: true))
    }

    // MARK: Texte

    func testTextsExistInBothLanguagesWithoutApprox() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in ["s2.pace.reach", "s2.pace.reach.note", "s2.pace.reached", "gx.goal.pace.a11y", "gx.goal.pace.unit"] {
                let text = try XCTUnwrap(table[key], "\(language): \(key)")
                XCTAssertFalse(text.isEmpty, "\(language): \(key)")
                XCTAssertEqual(NewSurfaceWording.approxCount(text), 0, "\(language): \(key) ohne „ca.“")
            }
            let reach = table["s2.pace.reach"] ?? ""
            XCTAssertTrue(reach.contains(language == "de" ? "etwa" : "around"), "ausdrücklich ungefähr: \(language)")
            XCTAssertTrue(reach.contains("%@"), "Zielgewicht als Platzhalter")
            let a11y = table["gx.goal.pace.a11y"] ?? ""
            XCTAssertTrue(a11y.contains(language == "de" ? "Kilogramm" : "kilograms"), "Schieber liest die Einheit vor")
        }
    }
}
