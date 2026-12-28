import XCTest
import PhotoCore
@testable import GainPlate

/// Entscheidung vom 28.12.2026: Eine später geänderte Gesundheits-Angabe führt zum selben Eiweißziel wie die direkte Angabe.
@MainActor
final class Nachpruefung28EiweissTests: XCTestCase {
    private let none = LoseHealthCheck.none
    private let applies = LoseHealthCheck.applies
    private let start = Date(timeIntervalSince1970: 1_790_000_000)
    private let languages: [String] = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private let keys: [String] = [LoseHealthCheck.storageKey, HealthProtein.pendingKey, "gain.plan", "core.onboarding.answers",
                                  GoalHistory.storageKey, SafetyNotice.storageKey]
    private var stored: [String: Any] = [:]

    override func setUp() async throws {
        for key in keys {
            stored[key] = UserDefaults.standard.object(forKey: key)
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    override func tearDown() async throws {
        for key in keys {
            if let value = stored[key] { UserDefaults.standard.set(value, forKey: key) } else { UserDefaults.standard.removeObject(forKey: key) }
        }
    }

    private func answers(_ health: String?, goal: String = RecompGoal.raw, experience: String? = nil,
                         preference: String? = nil) -> OnboardingAnswers {
        var values: [String: String] = ["goal": goal, "sex": "male", "birthYear": "1994", "height": "180", "weight": "80", "target": "80",
                                        "edHistory": "no", "activity": "medium", "trainingDays": "4"]
        values["loseHealth"] = health
        values["trainingExperience"] = experience
        values[P8Questionnaire.proteinPreferenceID] = preference
        return OnboardingAnswers(values: values)
    }

    /// Plan wie nach dem Fragebogen.
    private func direct(_ a: OnboardingAnswers) -> GainPlan {
        P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(a), now: start), answers: a)
    }

    private func assertSameTargets(_ plan: GainPlan?, _ expected: GainPlan, _ name: String, line: UInt = #line) {
        XCTAssertEqual(plan?.proteinTarget, expected.proteinTarget, name, line: line)
        XCTAssertEqual(plan?.carbsTarget, expected.carbsTarget, name, line: line)
        XCTAssertEqual(plan?.kcalTarget, expected.kcalTarget, name, line: line)
        XCTAssertEqual(plan?.fatTarget, expected.fatTarget, name, line: line)
    }

    /// Plan im Speicher mit den Angaben des Fragebogens.
    private func makeStore(_ a: OnboardingAnswers, plan: GainPlan? = nil) -> PlanStore {
        OnboardingStore.save(a)
        UserDefaults.standard.removeObject(forKey: LoseHealthCheck.storageKey)
        LoseHealthCheck.save(a["loseHealth"])
        let store = PlanStore()
        store.plan = plan ?? direct(a)
        return store
    }

    // MARK: Jede Reihenfolge

    func testEveryOrderOfAnswersLeadsToTheDirectTarget() {
        let orders: [[String]] = [[applies], [none], [none, applies], [applies, none], [none, applies, none], [applies, none, applies],
                                  [none, applies, none, applies]]
        for experience in [nil] + TrainingExperience.allCases.map({ Optional($0.rawValue) }) {
            for preference in [nil, "more", "less"] as [String?] {
                for first in [nil, none, applies] as [String?] {
                    for order in orders {
                        let name = "\(experience ?? "-") \(preference ?? "-") \(first ?? "nie") → \(order.joined(separator: " → "))"
                        let store = makeStore(answers(first, experience: experience, preference: preference))
                        for answer in order {
                            let before = store.plan?.proteinTarget ?? 0
                            HealthProtein.answer(answer, planStore: store)
                            XCTAssertLessThanOrEqual(store.plan?.proteinTarget ?? 0, before, "nie von selbst höher: \(name)")
                        }
                        let last = order[order.count - 1]
                        if last == none, let plan = store.plan { store.plan = HealthProtein.acceptingRaise(plan) }
                        assertSameTargets(store.plan, direct(answers(last, experience: experience, preference: preference)), name)
                        XCTAssertEqual(OnboardingStore.load()["loseHealth"], last, "Neu berechnen nutzt die neue Angabe: \(name)")
                    }
                }
            }
        }
        // Gegenprobe: Der Test prüft wirklich eine Erhöhung.
        XCTAssertGreaterThan(direct(answers(none)).proteinTarget, direct(answers(applies)).proteinTarget)
    }

    /// Körperumbau später begonnen (Karte „Ziel“), auch nach seinem Ende.
    func testRecompStartedLaterLeadsToTheDirectTarget() {
        for goal in ["maintain", "muscle"] {
            let base = direct(answers(nil, goal: goal))
            let expected = RecompGoal.start(base, maintenanceKcal: 2700, now: start, healthAnswer: applies)
            let raised = RecompGoal.start(base, maintenanceKcal: 2700, now: start, healthAnswer: none)
            XCTAssertGreaterThan(raised.proteinTarget, expected.proteinTarget, goal)
            for (name, plan) in [("läuft", raised), ("beendet", RecompGoal.end(raised))] {
                let store = makeStore(answers(none, goal: goal), plan: plan)
                HealthProtein.answer(applies, planStore: store)
                assertSameTargets(store.plan, expected, "\(goal) \(name)")
                XCTAssertEqual(UserDefaults.standard.string(forKey: HealthProtein.pendingKey), "lowered", "\(goal) \(name)")
            }
        }
    }

    /// Pläne aus früheren Fassungen kennen die Merker nicht.
    func testOlderPlanWithoutMarksIsLoweredToo() {
        for preference in [nil, "more"] as [String?] {
            var old = direct(answers(none, preference: preference))
            old.proteinFormula = nil
            old.proteinBeforeRaise = nil
            old.proteinRaised = nil
            old.ownTargets = nil
            // Wie in der App: Der Plan liegt mit seinen Antworten im Speicher.
            let store = makeStore(answers(none, preference: preference), plan: old)
            HealthProtein.answer(applies, planStore: store)
            assertSameTargets(store.plan, direct(answers(applies, preference: preference)), preference ?? "-")
            XCTAssertEqual(UserDefaults.standard.string(forKey: HealthProtein.pendingKey), "lowered")
        }
    }

    // MARK: N7: eine Angabe für alle Wege

    private func recalculated(_ plan: GainPlan) -> GainPlan? {
        let stored = HealthAnswer.answers()
        return Z2Recalculate.preview(Z2Recalculate.current(plan: plan, answers: stored, latestKg: nil), plan: plan, answers: stored,
                                     protection: false).plan
    }

    /// Legt eine Sicherung über den jetzigen Stand, wie `RestoreBackupView`.
    private func restore(_ data: Data, into store: PlanStore) {
        let before = HealthAnswer.current()
        BackupSettings.restore(data, into: .standard)
        store.reloadFromStorage(currentKg: 80)
        HealthAnswer.reconcile(planStore: store, earlier: before)
    }

    /// Jede Angabe × jeder Weg danach ergibt das Ziel der direkten Angabe.
    func testEveryAnswerSurvivesEveryWay() throws {
        let everything = BackupSettings.collect(.standard)
        defer { BackupSettings.restore(everything, into: .standard) }
        for first in [nil, none, applies] as [String?] {
            for answer in [none, applies] {
                let expected = direct(answers(answer))
                func changed() -> PlanStore {
                    let store = makeStore(answers(first))
                    HealthProtein.answer(answer, planStore: store)
                    if let plan = store.plan, answer == none { store.plan = HealthProtein.acceptingRaise(plan) }
                    return store
                }
                func check(_ plan: GainPlan?, _ way: String) {
                    let name = "\(first ?? "nie") → \(answer), \(way)"
                    assertSameTargets(plan, expected, name)
                    XCTAssertEqual(LoseHealthCheck.answer(), answer, name)
                    XCTAssertEqual(OnboardingStore.load()["loseHealth"], answer, name)
                }

                var store = changed()
                let input = PersonalDataUpdate.current(plan: try XCTUnwrap(store.plan), answers: HealthAnswer.answers())
                _ = PersonalDataUpdate.save(input, planStore: store, currentKg: 80)
                check(store.plan, "Angaben ändern")

                store = changed()
                check(recalculated(try XCTUnwrap(store.plan)), "Neu berechnen")

                // „Begrüßung noch einmal“: Der Kern zeigt die gespeicherten Antworten vorgewählt; weitertippen gibt sie so zurück.
                store = changed()
                check(direct(HealthAnswer.adopt(OnboardingStore.load())), "Begrüßung noch einmal")

                store = changed()
                restore(BackupSettings.collect(.standard), into: store)
                check(store.plan, "Sicherung")

                store = changed()
                let restarted = PlanStore()
                HealthAnswer.reconcile(planStore: restarted)
                check(restarted.plan, "Neustart")
            }
        }
    }

    /// Stände aus früheren Fassungen: Nur einer der beiden Orte wurde geändert. Es gilt die vorsichtigere Angabe.
    func testContradictingOldStatesBecomeCautious() {
        let pairs: [(key: String?, stored: String?)] = [(applies, none), (none, applies), (applies, nil), (nil, applies), (none, nil), (nil, none)]
        for pair in pairs {
            let name = "\(pair.key ?? "-") / \(pair.stored ?? "-")"
            let raised = direct(answers(none))
            let store = makeStore(answers(pair.stored), plan: raised)
            UserDefaults.standard.removeObject(forKey: LoseHealthCheck.storageKey)
            LoseHealthCheck.save(pair.key)
            let expected = [pair.key, pair.stored].contains(applies) ? applies : none
            HealthAnswer.reconcile(planStore: store)
            XCTAssertEqual(LoseHealthCheck.answer(), expected, name)
            XCTAssertEqual(OnboardingStore.load()["loseHealth"], expected, name)
            assertSameTargets(store.plan, direct(answers(expected)), name)
        }
    }

    /// Eine ältere Sicherung mit „Nichts davon“ nimmt „trifft zu“ nicht weg.
    func testOldBackupDoesNotRemoveApplies() {
        let everything = BackupSettings.collect(.standard)
        defer { BackupSettings.restore(everything, into: .standard) }
        let store = makeStore(answers(none))
        let backup = BackupSettings.collect(.standard)
        HealthProtein.answer(applies, planStore: store)
        restore(backup, into: store)
        XCTAssertEqual(HealthAnswer.current(), applies)
        XCTAssertEqual(LoseHealthCheck.answer(), applies)
        assertSameTargets(store.plan, direct(answers(applies)), "Sicherung mit alter Angabe")
    }

    /// Ohne neue Antwort bleibt die Angabe; eine ausdrückliche neue Antwort gilt. Ein Neustart fragt nicht noch einmal.
    func testQuestionnaireAndRestartKeepWhatWasSaid() {
        let store = makeStore(answers(applies))
        XCTAssertEqual(HealthAnswer.adopt(answers(nil))["loseHealth"], applies)
        XCTAssertEqual(LoseHealthCheck.answer(), applies)
        store.plan?.proteinTarget = 190
        UserDefaults.standard.set("", forKey: HealthProtein.pendingKey)
        HealthAnswer.reconcile(planStore: store)
        XCTAssertEqual(UserDefaults.standard.string(forKey: HealthProtein.pendingKey), "", "eigenes Ziel schon beantwortet")
        XCTAssertEqual(store.plan?.proteinTarget, 190)
        XCTAssertEqual(HealthAnswer.adopt(answers(none))["loseHealth"], none)
        XCTAssertEqual(LoseHealthCheck.answer(), none)
    }

    // MARK: Eigenes Ziel, Zurück auf „Nichts davon“

    func testOwnTargetIsAskedOnceAndNeverChangedSilently() throws {
        var own = direct(answers(none))
        own.proteinTarget = 190
        let store = makeStore(answers(none), plan: own)
        HealthProtein.answer(applies, planStore: store)
        XCTAssertEqual(store.plan, own, "nicht still ändern")
        XCTAssertEqual(UserDefaults.standard.string(forKey: HealthProtein.pendingKey), "ask")
        assertSameTargets(HealthProtein.acceptingCautious(own), {
            var expected = direct(answers(applies))
            expected.carbsTarget = GoalModes.carbs(kcal: own.kcalTarget, plan: expected)
            return expected
        }(), "übernommen")
        // Beantwortet: dieselbe Angabe noch einmal fragt nicht wieder.
        UserDefaults.standard.set("", forKey: HealthProtein.pendingKey)
        HealthProtein.answer(applies, planStore: store)
        XCTAssertEqual(UserDefaults.standard.string(forKey: HealthProtein.pendingKey), "")

        // Ein eigenes Ziel unter dem vorsichtigen Wert braucht keine Frage.
        var low = own
        low.proteinTarget = 90
        XCTAssertEqual(HealthProtein.change(low, to: applies), HealthProtein.Change(plan: low, pending: nil))
    }

    func testOwnDayTargetsAreAskedAndFollowTheAnswer() {
        for style in [ProgramStyle.cooperative, .manual] {
            var plan = direct(answers(applies))
            plan.style = style
            plan.dayTargets = (1...7).map { _ in DayTarget(kcal: plan.kcalTarget, proteinPerKg: 2.2, carbShare: 0.6) }
            let change = HealthProtein.change(plan, to: applies)
            XCTAssertEqual(change, HealthProtein.Change(plan: plan, pending: .ask), "\(style)")
            let next = HealthProtein.acceptingCautious(plan)
            XCTAssertFalse(HealthProtein.ownIsHigher(next), "\(style)")
            XCTAssertLessThan(next.proteinTarget(on: start), plan.proteinTarget(on: start), "\(style)")
        }
    }

    func testBackToNoneOffersInsteadOfRaising() {
        let store = makeStore(answers(applies))
        HealthProtein.answer(none, planStore: store)
        assertSameTargets(store.plan, direct(answers(applies)), "nicht von selbst erhöht")
        XCTAssertEqual(UserDefaults.standard.string(forKey: HealthProtein.pendingKey), "offer")
        // Ohne Körperumbau gibt es keine höhere Stufe und kein Angebot.
        XCTAssertNil(HealthProtein.change(direct(answers(applies, goal: "maintain")), to: none).pending)
    }

    func testOpenQuestionEndsWhenItNoLongerApplies() {
        let cautious = direct(answers(applies))
        XCTAssertEqual(HealthProtein.open("offer", plan: cautious, answer: none), .offer)
        XCTAssertNil(HealthProtein.open("offer", plan: cautious, answer: applies))
        XCTAssertNil(HealthProtein.open("ask", plan: cautious, answer: applies), "Ziel schon vorsichtig")
        XCTAssertNil(HealthProtein.open("", plan: cautious, answer: applies))
    }

    // MARK: N8: selbst gesetzte Ziele

    private func own(_ field: NutritionGoalField, _ value: Double, in plan: GainPlan) -> GainPlan {
        NutritionGoalEdit.apply(NutritionGoalEdit.applying(field, value, to: NutritionGoalEdit.values(plan)), to: plan,
                                carbsTyped: field == .carbs)
    }

    private func preview(_ store: PlanStore, kg: Double? = nil, activity: String? = nil, adopt: Set<NutritionGoalField> = []) throws
        -> Z2Recalculate.Preview {
        let plan = try XCTUnwrap(store.plan)
        let stored = HealthAnswer.answers()
        var input = Z2Recalculate.current(plan: plan, answers: stored, latestKg: kg)
        input.activity = activity ?? input.activity
        return Z2Recalculate.preview(input, plan: plan, answers: stored, protection: false, adopt: adopt)
    }

    /// Fund der Nachprüfung: 60 g wurden still 117 oder 130 g.
    func testOwnProteinStaysAndBothNumbersAreAsked() throws {
        for value in [60.0, 100, 160] {
            for health in [none, applies] {
                let store = makeStore(answers(health, goal: "maintain"))
                store.plan = own(.protein, value, in: try XCTUnwrap(store.plan))
                let before = try XCTUnwrap(store.plan)

                // Ohne geänderte Angaben: nichts Neues.
                var input = PersonalDataUpdate.current(plan: before, answers: HealthAnswer.answers())
                XCTAssertTrue(PersonalDataUpdate.save(input, planStore: store, currentKg: 90).unchanged)
                XCTAssertEqual(store.plan, before)
                let same = try preview(store)
                XCTAssertTrue(same.unchanged)
                assertSameTargets(same.plan, before, "Neu berechnen ohne Änderung")

                // Mit geänderter Größe: bleibt, und die Frage nennt beide Zahlen.
                input.heightCm = 186
                XCTAssertTrue(PersonalDataUpdate.save(input, planStore: store, currentKg: 90).isSaved)
                let changed = try XCTUnwrap(store.plan)
                XCTAssertEqual(changed.proteinTarget, value)
                let question = try XCTUnwrap(OwnTargets.questions(changed).first { $0.field == .protein })
                XCTAssertEqual(question.own, value)
                XCTAssertEqual(question.suggested, changed.proteinFormula)

                // Behalten gilt weiter, auch bei der nächsten Rechnung.
                store.plan = OwnTargets.keeping(.protein, in: changed)
                XCTAssertEqual(OwnTargets.questions(try XCTUnwrap(store.plan)), [])
                let next = try preview(store, kg: 92, activity: "high")
                XCTAssertEqual(next.plan?.proteinTarget, value)
                let suggested = try XCTUnwrap(next.questions.first { $0.field == .protein }?.suggested)
                // Übernehmen setzt genau die gezeigte Zahl; danach gehört der Wert wieder der Rechnung.
                let taken = try XCTUnwrap(try preview(store, kg: 92, activity: "high", adopt: [.protein]).plan)
                XCTAssertEqual(taken.proteinTarget, suggested)
                XCTAssertFalse(taken.own.contains(.protein))
            }
        }
    }

    func testAcceptingTakesExactlyTheSuggestionAndAddsUp() throws {
        for field in OwnTargets.asked {
            let base = direct(answers(none, goal: "maintain"))
            let store = makeStore(answers(none, goal: "maintain"), plan: own(field, NutritionGoalEdit.values(base).value(field) + 15, in: base))
            var input = PersonalDataUpdate.current(plan: base, answers: HealthAnswer.answers())
            input.heightCm = 170
            _ = PersonalDataUpdate.save(input, planStore: store, currentKg: 85)
            let plan = try XCTUnwrap(store.plan)
            let question = try XCTUnwrap(OwnTargets.questions(plan).first { $0.field == field }, "\(field)")
            let next = OwnTargets.accepting(field, in: plan)
            let values = NutritionGoalEdit.values(next)
            XCTAssertEqual(values.value(field), question.suggested, "\(field)")
            XCTAssertLessThanOrEqual(abs(values.protein * 4 + values.carbs * 4 + values.fat * 9 - values.kcal), 4, "\(field)")
            XCTAssertFalse(next.own.contains(field), "\(field)")
            XCTAssertNil(OwnTargets.questions(next).first { $0.field == field }, "\(field)")
        }
    }

    /// „Mein Ziel behalten“ und „Nein, so lassen“ gelten auch nach jeder späteren Rechnung.
    func testKeepingAnswersLast() throws {
        // „Nein, so lassen“ nach „Nichts davon“.
        var store = makeStore(answers(applies))
        HealthProtein.answer(none, planStore: store)
        let low = try XCTUnwrap(store.plan?.proteinTarget)
        store.plan = HealthProtein.keeping(try XCTUnwrap(store.plan))
        XCTAssertEqual(try preview(store, kg: 80, activity: "high").plan?.proteinTarget, low)
        // „Mein Ziel behalten“ nach „trifft zu“.
        store = makeStore(answers(none))
        store.plan = own(.protein, 190, in: try XCTUnwrap(store.plan))
        HealthProtein.answer(applies, planStore: store)
        store.plan = HealthProtein.keeping(try XCTUnwrap(store.plan))
        XCTAssertEqual(try preview(store, kg: 80, activity: "high").plan?.proteinTarget, 190)
    }

    /// Eigenes Eiweiß bleibt auch beim Beginn des Körperumbaus; die höhere Stufe wird angeboten.
    func testRecompStartOffersInsteadOfRaisingOwnProtein() throws {
        let store = makeStore(answers(none, goal: "maintain"))
        let plan = own(.protein, 60, in: try XCTUnwrap(store.plan))
        store.plan = RecompGoal.start(plan, maintenanceKcal: 2700, now: start, healthAnswer: none)
        HealthProtein.noteRecompStart(planStore: store)
        XCTAssertEqual(store.plan?.proteinTarget, 60)
        XCTAssertEqual(UserDefaults.standard.string(forKey: HealthProtein.pendingKey), "offer")
    }

    /// Ein eigenes Tempo ist keine Abweichung: Ohne geänderte Angaben fragt niemand.
    func testOwnPaceRaisesNoQuestion() throws {
        let store = makeStore(answers(none, goal: "muscle"))
        var plan = try XCTUnwrap(store.plan)
        let kcal = plan.kcalTarget
        plan.weeklyGainKg -= 0.1
        plan.kcalTarget += GoalChange.kcalDelta(fromPace: plan.weeklyGainKg + 0.1, toPace: plan.weeklyGainKg)
        plan.carbsTarget = GoalModes.carbs(kcal: plan.kcalTarget, plan: plan)
        store.plan = plan
        XCTAssertLessThan(plan.kcalTarget, kcal)
        XCTAssertNil(try preview(store).questions.first { $0.field != .kcal || abs($0.suggested - $0.own) > 10 })
    }

    /// N9: alter Plan mit Körperumbau, Vorliebe „eher mehr“, „trifft zu“: 156 g sind schon der vorsichtige Wert.
    func testOlderRecompPlanReadsTheProteinPreference() throws {
        for (health, lowered) in [(applies, false), (none, true)] {
            var a = answers(health, preference: "more")
            a["weight"] = "78"
            a["target"] = "78"
            let expected = direct({ var b = a; b["loseHealth"] = applies; return b }())
            XCTAssertEqual(expected.proteinTarget, 156)
            var old = direct(a)
            old.proteinFormula = nil
            old.proteinBeforeRaise = nil
            old.proteinRaised = nil
            old.ownTargets = nil
            let store = makeStore(a, plan: old)
            HealthAnswer.reconcile(planStore: store)
            XCTAssertEqual(store.plan?.proteinTarget, old.proteinTarget, "Start ändert nichts")
            XCTAssertEqual(store.plan?.ownTargets, [], "nichts davon ist selbst gesetzt")
            UserDefaults.standard.removeObject(forKey: LoseHealthCheck.storageKey)
            HealthProtein.answer(applies, planStore: store)
            XCTAssertEqual(store.plan?.proteinTarget, 156, "\(lowered)")
        }
    }

    /// Alte Pläne: Ein selbst gesetztes Ziel wird erkannt.
    func testOlderPlanKeepsOwnTargets() throws {
        for (field, value) in [(NutritionGoalField.protein, 60.0), (.fat, 95), (.kcal, 2700)] {
            var plan = own(field, value, in: direct(answers(none, goal: "maintain")))
            plan.ownTargets = nil
            let store = makeStore(answers(none, goal: "maintain"), plan: plan)
            HealthAnswer.reconcile(planStore: store)
            XCTAssertTrue(try XCTUnwrap(store.plan).own.contains(field), "\(field)")
            var input = PersonalDataUpdate.current(plan: plan, answers: HealthAnswer.answers())
            input.heightCm = 172
            _ = PersonalDataUpdate.save(input, planStore: store, currentKg: 84)
            XCTAssertEqual(NutritionGoalEdit.values(try XCTUnwrap(store.plan)).value(field), value, "\(field)")
        }
    }

    // MARK: N10: Schutz geht vor dem eigenen Ziel

    private func person(_ sex: String, _ kg: Double, _ cm: Int, goal: String = "maintain", ed: String = "no", health: String? = nil)
        -> OnboardingAnswers {
        var a = answers(health, goal: goal)
        a["sex"] = sex
        a["weight"] = String(kg)
        a["target"] = String(kg)
        a["height"] = String(cm)
        a["edHistory"] = ed
        return a
    }

    /// Was `P9SafetyAdjust` nach jeder Änderung am Plan tut (Teil für Kalorien und Eiweiß).
    private func applyProtection(_ store: PlanStore, kg: Double) {
        if LoseHealthCheck.answer() == applies, let plan = store.plan {
            let change = HealthProtein.change(plan, to: applies)
            if change.plan != plan { HealthProtein.apply(change, planStore: store) }
        }
        TargetPriority.protect(planStore: store, currentKg: kg)
    }

    /// Grenze ohne die Regel selbst gerechnet: Schutzfall und Untergewicht der Verbrauch, sonst höchstens 10 % darunter.
    private func leastKcal(_ plan: GainPlan, kg: Double) -> Double {
        let need = GoalModes.maintenanceKcal(plan: plan, currentKg: kg)
        let strict = plan.lowBMI || plan.edCaution || GainPlan.bmi(weight: kg, heightCm: plan.heightCm) < 18.5
        return min(max(strict ? need : need * 0.9, KcalFloor.kcal(plan: plan, currentKg: kg)), ProgramRules.kcalRange.upperBound)
    }

    func testOwnKcalBelowTheLimitAreRaisedWithNotice() throws {
        let people: [(String, OnboardingAnswers, Double)] = [
            ("Frau 65", person("female", 65, 168), 65), ("Mann 80", person("male", 80, 180), 80), ("Mann 95", person("male", 95, 185), 95),
            ("Untergewicht", person("female", 48, 170), 48), ("Essstörung", person("female", 65, 168, ed: "yes"), 65),
            ("Aufbau", person("male", 80, 180, goal: "muscle"), 80)]
        for (name, a, kg) in people {
            for value in [800.0, 1500] {
                let store = makeStore(a)
                var low = own(.kcal, value, in: try XCTUnwrap(store.plan))
                low.kcalTarget = value
                store.plan = low
                UserDefaults.standard.removeObject(forKey: SafetyNotice.storageKey)
                applyProtection(store, kg: kg)
                let plan = try XCTUnwrap(store.plan)
                XCTAssertGreaterThanOrEqual(plan.kcalTarget, leastKcal(plan, kg: kg) - 0.5, "\(name) \(value)")
                XCTAssertLessThan(plan.kcalTarget, leastKcal(plan, kg: kg) + 10, "nicht höher als nötig: \(name)")
                XCTAssertNotNil(SafetyNotice.current(), "nie still: \(name)")
                XCTAssertTrue(plan.own.contains(.kcal), name)
                // Knapp über der Grenze bleibt das eigene Ziel, ohne Meldung.
                store.plan = own(.kcal, plan.kcalTarget + 20, in: plan)
                UserDefaults.standard.removeObject(forKey: SafetyNotice.storageKey)
                applyProtection(store, kg: kg)
                XCTAssertEqual(store.plan?.kcalTarget, plan.kcalTarget + 20, name)
                XCTAssertNil(SafetyNotice.current(), name)
            }
        }
    }

    /// Kommt der Schutzfall erst durch neue Angaben dazu, gilt sofort der Verbrauch: mit Meldung, ohne neutrale Frage.
    func testProtectionThroughNewDetailsComesFirst() throws {
        // Fragebogen noch einmal, jetzt mit Essstörung.
        var store = makeStore(person("female", 65, 168))
        store.plan = own(.kcal, 1900, in: try XCTUnwrap(store.plan))
        let made = direct(person("female", 65, 168, ed: "yes"))
        store.plan = OwnTargets.afterQuestionnaire(made, old: store.plan)
        TargetPriority.protect(planStore: store, currentKg: made.startWeight)
        XCTAssertGreaterThanOrEqual(store.plan?.kcalTarget ?? 0, made.kcalTarget - 10)
        XCTAssertEqual(SafetyNotice.current(), .handProtected)
        XCTAssertNil(OwnTargets.questions(try XCTUnwrap(store.plan)).first { $0.field == .kcal })

        // Neue Größe führt ins Untergewicht: „Angaben ändern“ und „Neu berechnen“.
        store = makeStore(person("female", 50, 165))
        store.plan = own(.kcal, 1700, in: try XCTUnwrap(store.plan))
        var input = PersonalDataUpdate.current(plan: try XCTUnwrap(store.plan), answers: HealthAnswer.answers())
        input.heightCm = 175
        let result = PersonalDataUpdate.apply(input, plan: try XCTUnwrap(store.plan), answers: HealthAnswer.answers(), currentKg: 50)
        let plan = try XCTUnwrap(result.plan)
        XCTAssertGreaterThanOrEqual(plan.kcalTarget, leastKcal(plan, kg: 50) - 0.5)
        XCTAssertEqual(result.notice, .handProtected)
        let next = try preview(store, kg: 46)
        let recalculated = try XCTUnwrap(next.plan)
        XCTAssertGreaterThanOrEqual(recalculated.kcalTarget, leastKcal(recalculated, kg: 46) - 0.5)
        XCTAssertNotNil(next.notice)
    }

    // MARK: N11 und N13: Gesundheitsfrage auf jedem Weg, nur eine Frage

    func testHealthQuestionComesOnEveryWay() throws {
        // Eigenes Ziel, dann „trifft zu“ im Fragebogen.
        let a = person("female", 65, 168, health: none)
        let store = makeStore(a)
        store.plan = own(.protein, 160, in: try XCTUnwrap(store.plan))
        let result = HealthAnswer.adopt(person("female", 65, 168, health: applies))
        store.plan = OwnTargets.afterQuestionnaire(direct(result), old: store.plan)
        var plan = try XCTUnwrap(store.plan)
        XCTAssertEqual(plan.proteinTarget, 160)
        XCTAssertEqual(HealthProtein.open("", plan: plan, answer: LoseHealthCheck.answer()), .ask)
        XCTAssertNil(OwnTargets.questions(plan).first { $0.field == .protein }, "nur eine Frage zum Eiweiß")

        // Bewusst behalten gilt weiter, auch nach neuer Rechnung und Neustart; ein höheres Ziel fragt wieder.
        plan = HealthProtein.keeping(plan)
        store.plan = plan
        XCTAssertNil(HealthProtein.open("", plan: plan, answer: applies))
        let next = try preview(store, kg: 66, activity: "high")
        XCTAssertNil(HealthProtein.open("", plan: try XCTUnwrap(next.plan), answer: applies))
        XCTAssertNil(next.questions.first { $0.field == .protein })
        let restarted = PlanStore()
        HealthAnswer.reconcile(planStore: restarted)
        XCTAssertNil(HealthProtein.open("", plan: try XCTUnwrap(restarted.plan), answer: applies))
        XCTAssertEqual(HealthProtein.open("", plan: own(.protein, 200, in: plan), answer: applies), .ask)
        // Nach „Nichts davon“ und wieder „trifft zu“ ist es eine neue Antwort.
        HealthProtein.answer(none, planStore: store)
        HealthProtein.answer(applies, planStore: store)
        XCTAssertEqual(HealthProtein.open("", plan: try XCTUnwrap(store.plan), answer: applies), .ask)
    }

    /// Alter Plan: Körperumbau mit 65 kg begonnen, mit 75 kg neu gerechnet (150 g), „trifft zu“ schon früher angegeben.
    func testOlderPlanCalculatedWithAnotherWeight() throws {
        for knownWeight in [false, true] {
            for health in [none, applies] {
                let a = person("male", 65, 180, goal: RecompGoal.raw, health: health)
                var b = a
                b["loseHealth"] = none
                b["weight"] = "75"
                var old = direct(b)
                XCTAssertEqual(old.proteinTarget, 150)
                old.startWeight = 65
                old.proteinFormula = nil
                old.proteinBeforeRaise = nil
                old.proteinRaised = nil
                old.ownTargets = nil
                var stored = a
                if knownWeight { stored["weight"] = "75" }
                let store = makeStore(stored, plan: old)
                HealthAnswer.reconcile(planStore: store)
                let plan = try XCTUnwrap(store.plan)
                let raw = UserDefaults.standard.string(forKey: HealthProtein.pendingKey) ?? ""
                if knownWeight { XCTAssertEqual(plan.own, [], "nichts davon ist selbst gesetzt") }
                guard health == applies else {
                    XCTAssertEqual(plan.proteinTarget, 150)
                    continue
                }
                // Mit bekanntem Gewicht ist es die Stufe der App: vorsichtiger Wert mit Hinweis. Sonst die Gesundheitsfrage.
                XCTAssertEqual(HealthProtein.open(raw, plan: plan, answer: applies), knownWeight ? .lowered : .ask)
                if knownWeight { XCTAssertEqual(plan.proteinTarget, plan.proteinFormula) } else { XCTAssertEqual(plan.proteinTarget, 150) }
            }
        }
    }

    /// N9, Rest: Alte Pläne bekommen auf dem Weg zurück zu „Nichts davon“ genau die Stufe der direkten Angabe angeboten.
    func testOlderPlansOfferTheFullLevel() throws {
        for goal in [RecompGoal.raw] {
            for experience in [nil] + TrainingExperience.allCases.map({ Optional($0.rawValue) }) {
                for preference in [nil, "more", "less"] as [String?] {
                    for kg in stride(from: 50.0, through: 110, by: 1) {
                        var a = answers(applies, goal: goal, experience: experience, preference: preference)
                        a["weight"] = String(kg)
                        a["target"] = String(kg)
                        var b = a
                        b["loseHealth"] = none
                        let expected = direct(b).proteinTarget
                        var old = direct(a)
                        let before = old.proteinTarget
                        old.proteinFormula = nil
                        old.proteinBeforeRaise = nil
                        old.proteinRaised = nil
                        old.ownTargets = nil
                        let plan = OwnTargets.migrated(old, answers: a)
                        let name = "\(experience ?? "-") \(preference ?? "-") \(kg)"
                        XCTAssertEqual(HealthProtein.offeredRaise(plan) ?? before, expected, name)
                    }
                }
            }
        }
    }

    // MARK: N12: Kohlenhydrate

    func testOwnCarbsNeverMoveWithoutBothNumbers() throws {
        let store = makeStore(answers(none, goal: "maintain"))
        var plan = own(.carbs, 330, in: try XCTUnwrap(store.plan))
        plan = own(.protein, 60, in: plan)
        store.plan = plan
        var input = PersonalDataUpdate.current(plan: plan, answers: HealthAnswer.answers())
        input.heightCm = 184
        _ = PersonalDataUpdate.save(input, planStore: store, currentKg: 80)
        let current = try XCTUnwrap(store.plan)
        XCTAssertEqual(current.carbsTarget, plan.carbsTarget)
        let question = try XCTUnwrap(OwnTargets.questions(current).first { $0.field == .protein })
        let move = try XCTUnwrap(question.carbs)
        XCTAssertEqual(move.from, plan.carbsTarget)
        XCTAssertEqual(move.to, OwnTargets.accepting(.protein, in: current).carbsTarget, "genau die angesagte Zahl")
        XCTAssertNil(OwnTargets.accepting(.protein, in: current).movedCarbs, "schon vorher angesagt")

        // Der Schutz hebt an: Das Fett gleicht aus; ist auch das selbst gesetzt, sagt der Plan die Verschiebung an.
        var low = plan
        low.own = [.kcal, .carbs]
        low.kcalTarget = 1800
        let fat = try XCTUnwrap(TargetPriority.protected(low, currentKg: 80)).plan
        XCTAssertEqual(fat.carbsTarget, low.carbsTarget)
        low.own = [.kcal, .carbs, .fat]
        let moved = try XCTUnwrap(TargetPriority.protected(low, currentKg: 80)).plan
        XCTAssertEqual(moved.movedCarbs, TargetPriority.CarbsMove(from: low.carbsTarget, to: moved.carbsTarget))
    }

    /// Wer nur Kalorien, Eiweiß oder Fett ändert, hat die Kohlenhydrate nicht selbst gesetzt.
    func testCarbsCountAsOwnOnlyWhenTyped() {
        let plan = direct(answers(none, goal: "maintain"))
        let expected: [(NutritionGoalField, Double, Set<NutritionGoalField>)] = [
            (.kcal, 2600, [.kcal]), (.protein, 100, [.protein]), (.fat, 95, [.kcal, .fat]), (.carbs, 300, [.kcal, .carbs])]
        for (field, value, fields) in expected { XCTAssertEqual(own(field, value, in: plan).own, fields, "\(field)") }
    }

    // MARK: Zufallsabläufe

    /// Zwei feste Aussagen über alle Wege, mit eigenen Werten von 800 bis 6000 kcal und 20 bis 300 g Eiweiß:
    /// 1. Der Schutz geht nie verloren. 2. Ein eigenes Ziel ändert sich nie ohne Meldung oder Wahl.
    func testRandomWaysKeepProtectionAndOwnTargets() throws {
        let everything = BackupSettings.collect(.standard)
        defer { BackupSettings.restore(everything, into: .standard) }
        var seed: UInt64 = 20_261_228
        func roll(_ n: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(n))
        }
        var asked = 0, raisedCount = 0, healthAsked = 0, movedCount = 0
        for run in 0..<300 {
            let goal = [RecompGoal.raw, "maintain", "muscle"][roll(3)]
            var a = answers([nil, none, applies][roll(3)], goal: goal, preference: [nil, "more", "less"][roll(3)])
            var kg = 50 + Double(roll(50))
            a["sex"] = ["male", "female"][roll(2)]
            a["weight"] = String(kg)
            a["target"] = String(kg)
            a["edHistory"] = roll(8) == 0 ? "yes" : "no"
            let store = makeStore(a)
            var mine: [NutritionGoalField: Double] = [:]
            var log = "\(run) \(goal) \(kg)"
            for _ in 0..<14 {
                let plan = try XCTUnwrap(store.plan)
                var free: Set<NutritionGoalField> = []
                UserDefaults.standard.removeObject(forKey: SafetyNotice.storageKey)
                store.plan?.movedCarbs = nil
                switch roll(12) {
                case 0, 1:
                    let field = NutritionGoalField.allCases[roll(4)]
                    let value: Double = field == .protein ? 20 + Double(roll(29)) * 10 : (field == .kcal ? 800 + Double(roll(53)) * 100
                        : (field == .fat ? 40 + Double(roll(12)) * 10 : 100 + Double(roll(30)) * 20))
                    var next = own(field, value, in: plan)
                    // Ohne die Grenzen der Eingabe, wie aus einer Sicherung oder älteren Fassung.
                    if field == .kcal || field == .protein {
                        var v = NutritionGoalEdit.values(next)
                        if field == .kcal { v.kcal = value } else { v.protein = value }
                        v.carbs = max(((v.kcal - v.protein * 4 - v.fat * 9) / 4).rounded(), 0)
                        next = OwnTargets.marking([field], in: next)
                        next.set(v)
                    }
                    store.plan = next
                    mine = [:]
                    for f in next.own { mine[f] = NutritionGoalEdit.values(next).value(f) }
                    log += " | \(field)=\(value)"
                case 2:
                    HealthProtein.answer([none, applies][roll(2)], planStore: store)
                    log += " | Angabe"
                case 3:
                    if let pending = HealthProtein.open(UserDefaults.standard.string(forKey: HealthProtein.pendingKey) ?? "", plan: plan,
                                                        answer: LoseHealthCheck.answer()), pending != .lowered {
                        store.plan = HealthProtein.keeping(plan)
                        mine[.protein] = plan.proteinTarget
                    }
                    log += " | behalten"
                case 4:
                    let before = store.plan
                    _ = PersonalDataUpdate.save(PersonalDataUpdate.current(plan: plan, answers: HealthAnswer.answers()), planStore: store,
                                                currentKg: kg)
                    XCTAssertEqual(store.plan, before, "ohne geänderte Angaben: \(log)")
                    log += " | Angaben gleich"
                case 5:
                    var input = PersonalDataUpdate.current(plan: plan, answers: HealthAnswer.answers())
                    input.heightCm = 165 + Double(roll(25))
                    _ = PersonalDataUpdate.save(input, planStore: store, currentKg: kg)
                    log += " | Angaben"
                case 6:
                    kg += Double(roll(9)) - 4
                    let p = try preview(store, kg: kg, activity: ["low", "medium", "high"][roll(3)])
                    asked += p.questions.count
                    XCTAssertTrue(Z2Recalculate.save(p, planStore: store, oldRange: nil), log)
                    log += " | neu berechnet \(kg)"
                case 7:
                    restore(BackupSettings.collect(.standard), into: store)
                    log += " | Sicherung"
                case 8:
                    let restarted = PlanStore()
                    HealthAnswer.reconcile(planStore: restarted)
                    store.reloadFromStorage(currentKg: kg)
                    log += " | Neustart"
                case 9:
                    var result = OnboardingStore.load()
                    if roll(3) == 0 { result["loseHealth"] = [none, applies][roll(2)] }
                    if roll(6) == 0 { result["edHistory"] = "yes" }
                    result = HealthAnswer.adopt(result)
                    store.plan = OwnTargets.afterQuestionnaire(direct(result), old: plan)
                    log += " | Fragebogen"
                case 10:
                    // Ausdrücklich gewählte Phase (Vorschau mit beiden Kalorien).
                    free = [.kcal, .carbs]
                    let next: GainPlan
                    if RecompGoal.isActive(plan) { next = RecompGoal.end(plan) } else if plan.isMaintaining { next = GoalModes.resumeGaining(plan) } else {
                        let need = GoalModes.maintenanceKcal(plan: plan, currentKg: kg)
                        next = RecompGoal.start(plan, maintenanceKcal: need, now: start, healthAnswer: LoseHealthCheck.answer())
                    }
                    store.plan = next
                    HealthProtein.noteRecompStart(planStore: store)
                    log += " | Phase"
                default:
                    if let question = OwnTargets.questions(plan).first {
                        asked += 1
                        let takes = roll(2) == 0
                        store.plan = takes ? OwnTargets.accepting(question.field, in: plan) : OwnTargets.keeping(question.field, in: plan)
                        if takes {
                            if let move = question.carbs { XCTAssertEqual(store.plan?.carbsTarget, move.to, log) }
                            mine[question.field] = nil
                            mine[.carbs] = nil
                        } else { mine[question.field] = question.own }
                        log += " | \(question.field) \(takes ? "übernommen" : "behalten")"
                    }
                }
                applyProtection(store, kg: kg)
                let now = try XCTUnwrap(store.plan)
                let values = NutritionGoalEdit.values(now)

                // 1. Schutz.
                if now.own.contains(.kcal), now.currentPhase == .gain || now.currentPhase == .maintain {
                    XCTAssertGreaterThanOrEqual(now.kcalTarget, leastKcal(now, kg: kg) - 0.5, "Untergrenze: \(log)")
                }
                let answer = LoseHealthCheck.answer()
                if answer == applies, now.proteinTarget > HealthProtein.cautious(now) + 0.5 {
                    let asks = HealthProtein.open("", plan: now, answer: answer) == .ask
                    healthAsked += asks ? 1 : 0
                    XCTAssertTrue(asks || (now.proteinHealthKept ?? 0) >= now.proteinTarget, "Gesundheitsfrage: \(log)")
                    XCTAssertNil(OwnTargets.questions(now).first { $0.field == .protein }, "eine Frage: \(log)")
                }

                // 2. Eigene Ziele.
                for (field, value) in mine where !free.contains(field) && values.value(field) != value {
                    switch field {
                    case .kcal:
                        XCTAssertNotNil(SafetyNotice.current(), "ohne Meldung: \(log)")
                        XCTAssertGreaterThan(values.kcal, value, log)
                        raisedCount += 1
                    case .carbs:
                        XCTAssertEqual(now.movedCarbs?.to, values.carbs, "Kohlenhydrate ohne Ansage: \(log)")
                        movedCount += 1
                    case .protein, .fat:
                        XCTAssertEqual(values.value(field), value, "\(field): \(log)")
                    }
                }
                for field in mine.keys { mine[field] = values.value(field) }
            }
        }
        // Gegenprobe: Der Ablauf erreicht wirklich jede Regel.
        for (name, count) in [("Fragen", asked), ("Anhebung", raisedCount), ("Gesundheitsfrage", healthAsked), ("Kohlenhydrate", movedCount)] {
            XCTAssertGreaterThan(count, 20, name)
        }
    }

    // MARK: Überall derselbe Wert

    func testWidgetWatchAndRecalculationFollow() throws {
        let store = makeStore(answers(none))
        HealthProtein.answer(applies, planStore: store)
        let plan = try XCTUnwrap(store.plan)
        let expected = direct(answers(applies)).proteinTarget
        XCTAssertEqual(DayTargets.make(plan: plan, on: start).protein, expected, "Heute")
        let widget = try XCTUnwrap(GainWidgetPlan(meals: [], plan: plan, now: start))
        XCTAssertEqual(widget.today.proteinTarget, expected, "Widget")
        XCTAssertEqual(Set(widget.protein.values), [expected], "Widget, nächste Tage")
        XCTAssertEqual(widget.protein.count, 7)
        XCTAssertNil(GainWidgetPlan(meals: [], plan: nil))
        XCTAssertEqual(WatchDaySnapshot.make(todayMeals: [], favorites: [], weights: [], plan: plan).proteinTarget, expected, "Uhr")
        // „Angaben ändern“ mit denselben Angaben rechnet mit der neuen Antwort.
        let input = PersonalDataUpdate.current(plan: plan, answers: OnboardingStore.load())
        let result = PersonalDataUpdate.apply(input, plan: plan, answers: OnboardingStore.load(), currentKg: 80)
        XCTAssertEqual(result.plan?.proteinTarget, expected, "Angaben ändern")
    }

    func testEveryWriterUsesTheOneWayAndTheWidgetIsWrittenForTheNewStartPage() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func file(_ path: String) throws -> String { try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8) }
        for page in ["HealthNote", "GoalModeViews", "ProgramScreen"] {
            let source = try file("Sources/Views/\(page).swift")
            XCTAssertTrue(source.contains("HealthProtein.answer(LoseHealthCheck.applies, planStore: planStore)"), page)
            XCTAssertFalse(source.contains("= LoseHealthCheck.applies }"), page)
            XCTAssertFalse(source.contains("loseHealth = \"\""), "Angabe nie leeren: \(page)")
        }
        // Beide Orte: Fragebogen, Start, Sicherung und jede neue Rechnung.
        let app = try file("Sources/GainPlateApp.swift")
        XCTAssertTrue(app.contains("HealthAnswer.adopt(result)"))
        XCTAssertTrue(app.contains("HealthAnswer.reconcile(planStore: store)"))
        XCTAssertTrue(try file("Sources/Views/FirstStartViews.swift").contains("HealthAnswer.reconcile(planStore: planStore, earlier: healthBefore)"))
        for page in ["PersonalDataUpdate", "Views/Z2RecalculateView"] {
            XCTAssertFalse(try file("Sources/\(page).swift").contains("answers: OnboardingStore.load()"), page)
        }
        XCTAssertTrue(try file("Sources/Views/DeviceSync.swift").contains("GainWidgetPlan(meals: meals, plan: planStore.plan)"))
    }

    /// N8: Frage mit beiden Zahlen, Eiweiß im Ergebnis, und jede Seite nimmt denselben Weg.
    func testOwnTargetQuestionsAreShownInEveryLanguage() throws {
        for language in languages {
            let path = try XCTUnwrap(Bundle(for: PlanStore.self).path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            func text(_ key: String) -> String { bundle.localizedString(forKey: key, value: "", table: nil) }
            let question = String(format: text("gp412.own.question"), "A", "60 g", "117 g")
            for part in ["A", "60 g", "117 g"] { XCTAssertTrue(question.contains(part), "\(language) \(part)") }
            for key in ["gp412.own.calm", "gp412.own.keep", "gp412.own.take", "gp412.unchanged"] {
                XCTAssertFalse(text(key).isEmpty, "\(language) \(key)")
            }
            // Beide Sätze enden mit derselben Zusage.
            let promise = try XCTUnwrap(text("gp302.footer").components(separatedBy: ". ").last, language)
            XCTAssertTrue(text("pd1.reanswer.message").hasSuffix(promise), language)
        }
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func file(_ path: String) throws -> String { try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8) }
        for page in ["NewPersonalDataView", "Z2GoalRangeView", "GoalViews", "GoalFineTuneView", "PlanRevealView"] {
            XCTAssertTrue(try file("Sources/Views/\(page).swift").contains("OwnTargetQuestions("), page)
        }
        let result = try file("Sources/Views/Z2RecalculateView.swift")
        XCTAssertTrue(result.contains("resultLine(T(\"macro.protein\")"))
        XCTAssertTrue(result.contains("OwnTargetChoice(question: question"))
        XCTAssertTrue(try file("Sources/GainPlateApp.swift").contains("OwnTargets.afterQuestionnaire(made, old: planStore.plan)"))
        let answers = try file("Sources/Views/HealthProteinNotice.swift")
        for key in ["gp411.protein.ask.no", "gp411.protein.offer.no"] {
            XCTAssertTrue(answers.contains("button(\"\(key)\") { planStore.plan = HealthProtein.keeping(plan) }"), key)
        }
    }

    /// N10 bis N13: Jeder Weg nimmt die eine Rangfolge (`TargetPriority`), und die Ansage zu den Kohlenhydraten nennt beide Zahlen.
    func testEveryWayUsesTheOnePriority() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        func file(_ path: String) throws -> String { try String(contentsOf: root.appendingPathComponent("Sources/" + path), encoding: .utf8) }
        for page in ["Views/P9ProtectionViews", "PersonalDataUpdate", "Z2Recalculate"] {
            XCTAssertTrue(try file(page + ".swift").contains("TargetPriority.protected("), page)
        }
        XCTAssertTrue(try file("GainPlateApp.swift").contains("TargetPriority.protect(planStore: planStore"))
        for page in ["NewTodayView", "TodayView", "NewPersonalDataView", "Z2RecalculateView"] {
            XCTAssertTrue(try file("Views/\(page).swift").contains("TargetNoticeCard()"), page)
        }
        for page in ["GoalModeViews", "GoalViews", "ProgressAreas", "NewNutritionGoalsSection", "Z2GoalCardsSection", "HealthProteinNotice",
                     "OwnTargetQuestions", "Z2RecalculateView"] {
            XCTAssertTrue(try file("Views/\(page).swift").contains("OwnCarbsLine("), page)
        }
        for language in languages {
            let path = try XCTUnwrap(Bundle(for: PlanStore.self).path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for key in ["gp413.carbs.change", "gp413.carbs.moved"] {
                let text = String(format: bundle.localizedString(forKey: key, value: "", table: nil), "237 g", "180 g")
                XCTAssertTrue(text.contains("237 g") && text.contains("180 g"), "\(key) \(language)")
                XCTAssertFalse(bundle.localizedString(forKey: key + ".calm", value: "", table: nil).isEmpty, "\(key) \(language)")
            }
        }
    }

    func testTextsNameWhoToAskInEveryLanguage() throws {
        let practice: [String: [String]] = ["de": ["Arztpraxis", "Ernährungsberatung"], "en": ["doctor", "dietitian"],
                                            "fr": ["médecin", "diététicien"], "es": ["centro médico", "dietista"],
                                            "it": ["medico", "dietista"], "pt": ["médico", "nutricionista"],
                                            "nl": ["huisarts", "diëtist"], "pl": ["lekarzem", "dietetykiem"]]
        for language in languages {
            let path = try XCTUnwrap(Bundle(for: PlanStore.self).path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for key in ["gp411.protein.lowered", "gp411.protein.ask"] {
                let text = bundle.localizedString(forKey: key, value: "", table: nil)
                for word in practice[language] ?? ["fehlt"] { XCTAssertTrue(text.contains(word), "\(key) \(language) \(word)") }
            }
        }
    }
}
