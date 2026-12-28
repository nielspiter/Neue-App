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
                                  GoalHistory.storageKey]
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
            let change = HealthProtein.change(old, to: applies)
            assertSameTargets(change.plan, direct(answers(applies, preference: preference)), preference ?? "-")
            XCTAssertEqual(change.pending, .lowered)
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
