import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0147 (D300): Erweiterung des Schutzfall-Sammeltests D260 (`Z2Gp0090ProtectionAllPagesTests`) um die neuen Stufe-2-Seiten
/// aus GP-0107, 0114, 0116 bis 0120, 0123, 0133 (Einstieg-Extras, Kalender, Gewichtsverlauf, Essensvorschläge, Serie,
/// Tageswertung, Aktivität, Plan-Angaben, Profil-Kopf, Erinnerungen). Im Schutzfall (Essstörung, niedriger BMI, auch beides)
/// gibt es dort keine Zielwerte, keine Prognose, keine Wertung, keine Serie und keine Vorschläge. Stufe 2 wird nur über
/// `SurfaceStyle.isStage2(defaults:)` abgefragt (D237), jeder Test stellt zuerst fest, dass die Einstellungen Stufe 2 ergeben.
///
/// Training „beschreiben“ gibt es in GainPlate nicht (nur „Zeit“ und „eigene kcal“, GP-0131); darum kein Test dafür. Seiten aus
/// noch offenen PRs sind nicht enthalten.
final class Z2Gp0147ProtectionNewPagesTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func stage2Defaults() -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0147-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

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

    private var protectedPlans: [(name: String, plan: GainPlan)] {
        [("ed", plan(ed: true)), ("lowBMI", plan(lowBMI: true)), ("both", plan(ed: true, lowBMI: true))]
    }

    private var protectedGates: [GateState] { GateState.allCombinations.filter(\.protection) }

    private func day(_ offset: Int) -> Date { now.addingTimeInterval(-86_400 * Double(offset)) }

    func testSetupReallyIsStage2AndProtected() {
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: stage2Defaults()))
        for (name, p) in protectedPlans { XCTAssertTrue(Protection(plan: p).isActive, name) }
        XCTAssertFalse(protectedGates.isEmpty)
    }

    // MARK: Einstieg-Extras (GP-0114, 0120, 0133)

    func testStartPaceAndPlanFactsHaveNoTargetsInProtection() {
        let d = stage2Defaults()
        XCTAssertTrue(Z2Start.isOn(defaults: d))
        XCTAssertTrue(Z2PlanFacts.isShown(defaults: d))
        for (name, p) in protectedPlans {
            for state in protectedGates {
                XCTAssertFalse(Z2StartPace.shows(plan: p, state: state, on: true, doneMark: 0), "\(name) \(state.refreshKey)")
            }
            XCTAssertTrue(Z2PlanFacts.rows(plan: p).isEmpty, name)
        }
        // Ohne Schutz bleiben die Angaben (Gegenprobe, damit der Test nicht leer bestanden wird).
        XCTAssertFalse(Z2PlanFacts.rows(plan: plan()).isEmpty)
    }

    func testStartExtraPagesAskNothingAboutNumbers() {
        // Sprache und „Woher kennst du uns?“ sind keine Ziel-Seiten: nur diese zwei, ohne Zahl, ohne Wertung.
        XCTAssertEqual(Z2StartExtras.answerIDs, [Z2StartExtras.languageID, Z2StartExtras.sourceID])
    }

    func testProfileHeaderHasNoGoalNoSummaryInProtection() {
        XCTAssertTrue(Z2ProfileHeader.isOn(defaults: stage2Defaults()))
        for (name, p) in protectedPlans {
            for state in protectedGates {
                let m = Z2ProfileHeader.model(plan: p, gate: state)
                XCTAssertNotNil(m, "\(name) \(state.refreshKey)")
                XCTAssertNil(m?.goalKey, "\(name) \(state.refreshKey)")
                XCTAssertNil(m?.summary, "\(name) \(state.refreshKey)")
                XCTAssertEqual(m?.labelKey, Z2ProfileHeader.protectedLabelKey, "\(name) \(state.refreshKey)")
            }
        }
    }

    // MARK: Kalender (GP-0107)

    func testMonthDotsAreOneCalmColourWithoutGoalOrRating() {
        XCTAssertTrue(Z2MonthDots.isStage2(defaults: stage2Defaults()))
        // Nur zwei Zustände je Tag in Stufe 2: Punkt oder leer. Keine dritte Stufe, keine Ziel-Bezug: gleiche Ansicht im Schutzfall.
        XCTAssertEqual(Z2MonthDots.mark(stage2: true, hasEntry: true), .dot)
        XCTAssertEqual(Z2MonthDots.mark(stage2: true, hasEntry: false), .empty)
        // Das Wiege-Zeichen im Kalender (Stufe 1) ist im Schutzfall ohnehin aus.
        for state in protectedGates { XCTAssertFalse(ProtectionGate.shows(.calendarWeighDot, state), state.refreshKey) }
    }

    // MARK: Gewichtsverlauf (GP-0123)

    func testWeightHistoryHasNoGoalLineNoPointsInProtection() {
        XCTAssertTrue(Z2WeightHistory.isOn(defaults: stage2Defaults()))
        let weights: [(date: Date, kg: Double)] = [(day(20), 52), (day(10), 53), (day(0), 54)]
        for state in protectedGates {
            // Wie die Ansicht: Wiegungen sind im Schutzfall leer, die Ziel-Linie hängt an der Prognose-Erlaubnis.
            let shows = ProtectionGate.showsNumbers(.forecast, state)
            XCTAssertFalse(shows, state.refreshKey)
            for range in Z2WeightHistory.Range.allCases {
                let empty = Z2WeightHistory.make(weights: [], range: range, goalKg: 60, showsGoal: shows, now: now)
                XCTAssertNil(empty.goalKg, state.refreshKey)
                XCTAssertFalse(empty.hasChart, state.refreshKey)
                XCTAssertNil(empty.changeKg, state.refreshKey)
                XCTAssertNil(empty.yDomain(), state.refreshKey)
                // Selbst mit Wiegungen gibt die Rechnung ohne Prognose-Erlaubnis keine Ziel-Linie aus.
                let withData = Z2WeightHistory.make(weights: weights, range: range, goalKg: 60, showsGoal: shows, now: now)
                XCTAssertNil(withData.goalKg, state.refreshKey)
            }
        }
        // Gegenprobe ohne Schutz: Ziel-Linie ist möglich.
        XCTAssertNotNil(Z2WeightHistory.make(weights: weights, range: .all, goalKg: 60, showsGoal: true, now: now).goalKg)
    }

    func testProgressFeedsWeightHistoryNothingInProtection() {
        let weights: [WeightEntry] = [WeightEntry(date: day(20), kg: 52), WeightEntry(date: day(10), kg: 53), WeightEntry(date: day(0), kg: 54)]
        for (name, p) in protectedPlans {
            for state in protectedGates {
                let s = NewProgressSummary.make(plan: p, weights: weights, meals: [], gate: state, now: now)
                XCTAssertTrue(s.weightPoints.isEmpty, "\(name) \(state.refreshKey)")
                XCTAssertNil(s.goalKg, "\(name) \(state.refreshKey)")
            }
        }
    }

    // MARK: Essensvorschläge (GP-0119)

    func testFoodSuggestionsNeverShownInProtection() {
        XCTAssertTrue(NewSurface.isOn(defaults: stage2Defaults()))
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: stage2Defaults()))
        let own = [TodayIdeas.Own(id: "o1", name: "Eigene", kcal: 300, protein: 10)]
        let list = FillUpFood.all
        for (name, p) in protectedPlans {
            let prot = Protection(plan: p)
            for paused in [false, true] {
                for skipped in ["", TodayIdeas.dayKey(now)] {
                    for budget in [false, true] {
                        let state = NewTodayIdeas.state(stage2: true, isToday: true, own: own, list: list, remainingKcal: 900,
                                                     withinBudget: budget, paused: paused, skippedDay: skipped, now: now, protection: prot)
                        XCTAssertEqual(state, .hidden, "\(name) paused=\(paused) skipped=\(skipped) budget=\(budget)")
                    }
                }
            }
            XCTAssertFalse(TodayIdeas.shows(paused: false, skippedDay: "", now: now, protection: prot), name)
            XCTAssertFalse(Protection.allowsFoodSuggestions(plan: p), name)
        }
        for state in protectedGates { XCTAssertFalse(ProtectionGate.shows(.ideas, state), state.refreshKey) }
        // Gegenprobe: ohne Schutz kommen Ideen.
        let free = NewTodayIdeas.state(stage2: true, isToday: true, own: own, list: list, remainingKcal: 900, withinBudget: false,
                                    paused: false, skippedDay: "", now: now, protection: Protection(plan: plan()))
        if case .ideas = free {} else { XCTFail("Ohne Schutz sollen Ideen erscheinen") }
    }

    // MARK: Serie (GP-0117)

    func testStreakCounterAndBadgeHiddenInProtection() {
        XCTAssertTrue(Z2Streak.isStage2(defaults: stage2Defaults()))
        for (name, p) in protectedPlans {
            for state in protectedGates {
                XCTAssertFalse(Z2Streak.shows(stage2: true, plan: p, gate: state), "\(name) \(state.refreshKey)")
                XCTAssertFalse(ProtectionGate.shows(.badges, state), state.refreshKey)
            }
        }
        // „Serien“ gibt es in keinem Zustand als Druckmittel (A 3).
        for state in GateState.allCombinations { XCTAssertFalse(ProtectionGate.shows(.streaks, state), state.refreshKey) }
    }

    // MARK: Tageswertung (GP-0118)

    func testDayScoreNeverShownInProtection() {
        XCTAssertTrue(NewDayScore.isStage2(defaults: stage2Defaults()))
        for state in protectedGates {
            XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: state), state.refreshKey)
        }
        // GP-0177: ab Werk aus (Masterplan Nr. 1, E10). Gegenprobe der Regel mit `enabled: true`.
        XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: .normal))
        XCTAssertTrue(NewDayScore.isShown(stage2: true, gate: .normal, enabled: true))
        XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: .fewNumbersOnly))
        XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: .littleAppetiteOnly))
        XCTAssertFalse(NewDayScore.isShown(stage2: false, gate: .normal))
    }

    // MARK: Aktivität (GP-0116)

    func testActivityHasNoCardsNoBonusNoQuestionInProtection() {
        XCTAssertTrue(Z2Activity.isActive(defaults: stage2Defaults()))
        for state in protectedGates {
            XCTAssertFalse(Z2Activity.showsCards(active: true, healthAvailable: true, gate: state), state.refreshKey)
            XCTAssertFalse(Z2Activity.showsBurned(state), state.refreshKey)
            XCTAssertEqual(Z2Activity.goalBonus(burnedKcal: 600, optedIn: true, protection: state.protection, active: true), 0,
                           state.refreshKey)
        }
        // Frage „Verbrannte kcal zum Ziel?“ nicht im Schutzfall (niedriger BMI aus den Antworten).
        let low = OnboardingAnswers(values: [
            "goal": NewQuestionnaire.buildRaw, "sex": "male", "birthYear": String(Calendar.current.component(.year, from: .now) - 30),
            "height": "180", "weight": "45", "activity": "medium", "trainingDays": "4", "edHistory": "no", "target": "55"
        ])
        XCTAssertFalse(Z2Activity.showsQuestion(low, active: true, healthAvailable: true))
        // Training: eigene kcal-Zahl nur ohne Schutz. „Beschreiben“ gibt es nicht.
        for state in protectedGates {
            XCTAssertEqual(Z2TrainingModes.modes(showsKcal: ExerciseRules.showsKcal(state)), [.timed], state.refreshKey)
        }
    }

    // MARK: Einstellungen (GP-0132 und Erinnerungen)

    func testRemindersAndSettingsHaveNoWeighNudgeInProtection() {
        XCTAssertTrue(Z2ReminderCards.isOn(defaults: stage2Defaults()))
        XCTAssertTrue(Z2ExportCard.isOn(defaults: stage2Defaults()))
        for state in protectedGates {
            XCTAssertEqual(Z2ReminderCards.kinds(gate: state), [.meals], state.refreshKey)
            XCTAssertFalse(ProtectionGate.shows(.notifyBadges, state), state.refreshKey)
            XCTAssertFalse(ProtectionGate.shows(.notifyCheck, state), state.refreshKey)
        }
        XCTAssertEqual(Z2ReminderCards.kinds(gate: .normal), [.meals, .weigh])
    }
}
