import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0090 (D260): Sammeltest Schutzfall in Stufe 2 über alle Seiten-Modelle: Heute, Wochenstreifen, Tempo, BMI, Ziele,
/// Fortschritt, Wasser. Im Schutzfall (Essstörung oder niedriger BMI, auch beides) gibt es keine Ziel-Ringe, keine
/// Prognose und keine Wertung. Stufe 2 wird nur über `SurfaceStyle.isStage2(defaults:)` abgefragt (D237); jeder Test
/// stellt zuerst fest, dass die Test-Einstellungen wirklich Stufe 2 ergeben. Stufe 1 bleibt unverändert.
final class Z2Gp0090ProtectionAllPagesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func stage2Defaults(argument: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0090-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        if argument { d.set("YES", forKey: Z2Pace.defaultsKey) }
        return d
    }

    private func stage1Defaults() -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0090-s1-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    /// Aufbau-Plan mit Zielgewicht, danach Schutz gesetzt (so kommt er auch aus dem Fragebogen).
    private func plan(ed: Bool = false, lowBMI: Bool = false) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        let input = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": String(year), "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "75"
        ])
        var p = P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: now), answers: input)
        p.edCaution = ed
        p.lowBMI = lowBMI
        return p
    }

    /// Alle Schutzfälle: Essstörung, niedriger BMI, beides; dazu der Zustand der Schutzprüfung (auch mit den anderen Wahlen).
    private var protectedPlans: [(name: String, plan: GainPlan)] {
        [("ed", plan(ed: true)), ("lowBMI", plan(lowBMI: true)), ("both", plan(ed: true, lowBMI: true))]
    }

    private var protectedGates: [GateState] { GateState.allCombinations.filter(\.protection) }

    private func meals() -> [Meal] {
        (0..<7).map { Meal(date: now.addingTimeInterval(-86_400 * Double($0)), name: "M", kcal: 2000, protein: 80, carbs: 250, fat: 70) }
    }

    private func weights() -> [WeightEntry] {
        [WeightEntry(date: now.addingTimeInterval(-86_400 * 20), kg: 52), WeightEntry(date: now.addingTimeInterval(-86_400 * 10), kg: 53),
         WeightEntry(date: now, kg: 54)]
    }

    // MARK: Ausgangslage

    func testSetupReallyIsStage2AndProtected() {
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: stage2Defaults()))
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: stage1Defaults()))
        for (name, p) in protectedPlans { XCTAssertTrue(Protection(plan: p).isActive, name) }
        XCTAssertFalse(protectedGates.isEmpty)
        XCTAssertTrue(protectedGates.allSatisfy(\.protection))
    }

    // MARK: Heute (Tageskarte, Ring, Teller, Nährwert-Ringe) und Wochenstreifen

    func testTodayShowsNoNumbersNoRingsNoPlate() {
        for state in protectedGates {
            XCTAssertFalse(ProtectionGate.display(.todayDayCard, state).showsNumbers, state.refreshKey)
            XCTAssertFalse(ProtectionGate.showsNumbers(.nutrients, state), state.refreshKey)
            XCTAssertFalse(EntryNumbers.inRows(state), state.refreshKey)
        }
    }

    func testMicroRingsHaveNoTargetsWithoutShowsTargets() {
        let meal = Meal(date: now, name: "M", kcal: 500, protein: 20, carbs: 50, fat: 10)
        meal.micros = ["fiber": 12, "sodium": 900, "sugars": 8]
        let micros = NewTodayMicros.make(meals: [meal])
        XCTAssertFalse(micros.values.compactMap(\.amount).isEmpty)
        for ring in Z2MicroRings.rings(from: micros, showsTargets: false) {
            XCTAssertNil(ring.fill, ring.key)
            XCTAssertNil(ring.reference, ring.key)
            XCTAssertNil(ring.percent, ring.key)
            XCTAssertEqual(ring.referenceText, "", ring.key)
        }
    }

    func testWeekStripHasNoRingInProtection() {
        let stage2 = SurfaceStyle.isStage2(defaults: stage2Defaults())
        for state in protectedGates {
            let shows = ProtectionGate.display(.todayDayCard, state).showsNumbers
            for has in [true, false] {
                for stage in [stage2, false] {
                    XCTAssertNil(Z2WeekRings.ring(stage2: stage, showsNumbers: shows, has: has, progress: 0.8), state.refreshKey)
                }
            }
        }
        // Ohne Schutz bleibt der Ring (Stufe 2: auch die Spur an leeren Tagen).
        XCTAssertNotNil(Z2WeekRings.ring(stage2: true, showsNumbers: true, has: false, progress: 0))
    }

    // MARK: Tempo

    func testPaceBoxAndEtaLineGoneInProtectionStage2() {
        let d = stage2Defaults()
        XCTAssertTrue(Z2Pace.isOn(defaults: d))
        for (name, p) in protectedPlans {
            for state in protectedGates {
                XCTAssertFalse(Z2Pace.shows(plan: p, state: state, on: true), "\(name) \(state.refreshKey)")
            }
            // Lücke aus D260: die Zeile „Erreicht in … Wochen“ im Ergebnis-Kasten stand im Schutzfall noch da.
            XCTAssertFalse(Z2Pace.showsEta(z2Pace: false, stage2: SurfaceStyle.isStage2(defaults: d), plan: p), name)
            XCTAssertFalse(Z2Pace.showsEta(z2Pace: true, stage2: true, plan: p), name)
        }
    }

    func testEtaLineUnchangedOutsideProtectionStage2AndInStage1() {
        let free = plan()
        XCTAssertTrue(Z2Pace.showsEta(z2Pace: false, stage2: true, plan: free))
        XCTAssertFalse(Z2Pace.showsEta(z2Pace: true, stage2: true, plan: free), "Tempo-Kasten ersetzt die Zeile")
        // Stufe 1 bleibt wie bisher, auch mit Schutz.
        XCTAssertFalse(SurfaceStyle.isStage2(defaults: stage1Defaults()))
        for (name, p) in protectedPlans { XCTAssertTrue(Z2Pace.showsEta(z2Pace: false, stage2: false, plan: p), name) }
        XCTAssertTrue(Z2Pace.showsEta(z2Pace: false, stage2: false, plan: nil))
    }

    // MARK: BMI und Fortschritt

    func testProgressHasNoForecastNoGoalProgressNoBmiNoRating() {
        let w = weights()
        let m = meals()
        for (name, p) in protectedPlans {
            for state in protectedGates {
                let s = NewProgressSummary.make(plan: p, weights: w, meals: m, gate: state, now: now)
                let tag = "\(name) \(state.refreshKey)"
                // Prognose
                XCTAssertNil(s.targetMonth, tag)
                XCTAssertNil(s.goalKg, tag)
                XCTAssertNil(s.currentKg, tag)
                // Ziel-Fortschritt, Wertung (BMI-Bereich), Kurve
                XCTAssertNil(s.goalProgress, tag)
                XCTAssertNil(s.bmi, tag)
                XCTAssertFalse(s.showsWeightNumbers, tag)
                XCTAssertTrue(s.weightPoints.isEmpty, tag)
                XCTAssertTrue(s.changes(now: now).isEmpty, tag)
                XCTAssertTrue(s.weekCurve(.all, now: now).isEmpty, tag)
                XCTAssertNil(s.weekDirection())
                // Woche: keine Karte, keine Ziel-Linie, keine Serie, keine Tage-Zähler, kein Vorschlag
                XCTAssertFalse(s.showsWeekCard, tag)
                XCTAssertFalse(s.showsWeekNumbers, tag)
                XCTAssertNil(s.streak, tag)
                XCTAssertNil(s.recentEntryDays, tag)
                XCTAssertFalse(s.hasSuggestion, tag)
                // BMI-Seite (Stufe 2) ist nicht erreichbar, auch nicht per Startargument.
                let d = stage2Defaults()
                d.set(true, forKey: Z2BmiExplain.screenshotKey)
                XCTAssertTrue(SurfaceStyle.isStage2(defaults: d))
                XCTAssertFalse(Z2BmiExplain.isAvailable(gate: state, defaults: d), tag)
                XCTAssertFalse(Z2BmiExplain.opensAtStart(gate: state, defaults: d), tag)
            }
        }
    }

    func testBmiPageAvailableOnlyInStage2WithoutProtection() {
        XCTAssertTrue(Z2BmiExplain.isAvailable(gate: .normal, defaults: stage2Defaults()))
        XCTAssertFalse(Z2BmiExplain.isAvailable(gate: .normal, defaults: stage1Defaults()))
    }

    func testWeekReviewHasNoNumbersInProtection() {
        for (name, p) in protectedPlans {
            for state in protectedGates {
                let c = WeekReview.content(meals: meals(), weights: weights().map { (date: $0.date, kg: $0.kg) },
                                           plan: p, state: state, now: now)
                XCTAssertFalse(c.showsNumbers, "\(name) \(state.refreshKey)")
                XCTAssertNil(c.weightChangeKg, "\(name) \(state.refreshKey)")
            }
        }
    }

    // MARK: Ziele

    func testGoalCardsHaveNoRingNoForecastNoRating() {
        XCTAssertTrue(Z2GoalCards.isOn(defaults: stage2Defaults()))
        XCTAssertFalse(Z2GoalCards.isOn(defaults: stage1Defaults()))
        // Vier Zahlenkarten, kein Gewicht, kein Datum; unter den Karten nur der „ca.“-Hinweis und die Rechnung.
        XCTAssertEqual(Z2GoalCards.fields.count, 4)
        XCTAssertEqual(Z2GoalCards.footerKeys, ["z2.goals.approx", "ns.goals.balance"])
        for (name, p) in protectedPlans {
            XCTAssertTrue(Protection.showsSafetyNote(plan: p), name)
            XCTAssertFalse(Protection.goalChangeAdjustsKcal(plan: p), name)
            XCTAssertFalse(ProtectionGate.mayTrigger(.acceptGoalSuggestion, GateState(protection: true)), name)
        }
    }

    // MARK: Wasser

    func testWaterCardAndGoalGoneInProtection() {
        XCTAssertTrue(Z2WaterSheet.isOn(defaults: stage2Defaults()))
        for state in protectedGates {
            XCTAssertFalse(ProtectionGate.shows(.waterSteps, state), state.refreshKey)
            XCTAssertFalse(NewWaterAmounts.showsCard(protectionShows: ProtectionGate.shows(.waterSteps, state), waterOn: true),
                           state.refreshKey)
            XCTAssertFalse(EverydayRules.showsWaterGoal(stored: true, state), state.refreshKey)
            XCTAssertFalse(ProtectionGate.allowsDrinkPrompts(state), state.refreshKey)
        }
        // Ohne Schutz erscheint die Karte weiter, wenn „Wasser erfassen“ an ist.
        XCTAssertTrue(NewWaterAmounts.showsCard(protectionShows: ProtectionGate.shows(.waterSteps, .normal), waterOn: true))
    }
}
