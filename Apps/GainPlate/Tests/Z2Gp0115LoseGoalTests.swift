import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0115: Ziel „Abnehmen“ im Fragebogen der neuen Oberfläche (nur mit Stufe 2). Rechnung und Grenzen sind die
/// vorhandenen (`GainPlan.make`, `LoseRules`, `KcalFloor`); hier wird nur geprüft, dass sie über den neuen Fragebogen
/// greifen und dass alte Oberfläche, Stufe 1 und Definieren unverändert bleiben.
final class Z2Gp0115LoseGoalTests: XCTestCase {
    private let start: Date = Date(timeIntervalSince1970: 1_800_000_000)

    private func defaults(newSurface: Bool?, stage2: Bool?) throws -> UserDefaults {
        let suite: String = "gp0115.\(UUID().uuidString)"
        let store: UserDefaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        store.removePersistentDomain(forName: suite)
        if let newSurface { store.set(newSurface, forKey: NewSurface.defaultsKey) }
        if let stage2 { store.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return store
    }

    private func options(_ question: OnboardingQuestion?) -> [OnboardingOption] {
        guard let question else { return [] }
        if case .choice(let list) = question.kind { return list }
        return []
    }

    private func question(_ id: String, lose: Bool = true) -> OnboardingQuestion? {
        NewQuestionnaire.questions(lose: lose).first { $0.id == id }
    }

    private func answers(weight: Double = 90, height: Double = 180, birthYear: Int = 1990, ed: String = "no",
                         health: String = LoseHealthCheck.none, target: Double? = 80) -> OnboardingAnswers {
        var values: [String: String] = [
            "goal": NewQuestionnaire.loseRaw, "sex": "male", "birthYear": String(birthYear), "height": String(height),
            "weight": String(weight), "activity": "medium", "trainingDays": "4", "edHistory": ed, "loseHealth": health
        ]
        if let target { values["target"] = String(target) }
        return OnboardingAnswers(values: values)
    }

    private func plan(_ input: OnboardingAnswers) -> GainPlan {
        P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: start), answers: input)
    }

    // MARK: Sichtbarkeit

    func testLoseIsOfferedOnlyOnNewSurfaceWithStage2() throws {
        XCTAssertTrue(NewQuestionnaire.offersLose(defaults: try defaults(newSurface: true, stage2: true)))
        XCTAssertFalse(NewQuestionnaire.offersLose(defaults: try defaults(newSurface: true, stage2: false)))
        XCTAssertFalse(NewQuestionnaire.offersLose(defaults: try defaults(newSurface: false, stage2: true)))
        XCTAssertFalse(NewQuestionnaire.offersLose(defaults: try defaults(newSurface: false, stage2: false)))
        // Entwicklungs- und Testläufe ohne gespeicherte Wahl: beides ab Werk aus, also kein Abnehmen.
        XCTAssertFalse(NewQuestionnaire.offersLose(defaults: try defaults(newSurface: nil, stage2: nil)))
    }

    func testLoseIsTheFourthGoalAndOnlyThere() {
        let on: [String] = options(question("goal", lose: true)).map(\.id)
        XCTAssertEqual(on, [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw, NewQuestionnaire.loseRaw])
        let off: [String] = options(question("goal", lose: false)).map(\.id)
        XCTAssertEqual(off, [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw])
        // Definieren gibt es nirgends als Ziel.
        XCTAssertFalse(on.contains("define"))
    }

    func testOldSurfaceStage1AndDefineStayOff() {
        // Der eine Schalter für alte Oberfläche, Definieren und Ziel von Hand bleibt aus.
        XCTAssertFalse(LoseRules.released)
        XCTAssertFalse(LoseRules.offered)
        XCTAssertFalse(Recipe.goalOptions.map(\.id).contains("lose"))
        XCTAssertFalse(Recipe.questions.flatMap { options($0) }.map(\.id).contains(NewQuestionnaire.loseRaw))
        let built: GainPlan = plan(answers())
        XCTAssertFalse(Protection.allowsDefinePhase(plan: built, released: LoseRules.released))
        XCTAssertFalse(EffectProtection.handLossReleased)
    }

    func testTargetAndHealthPagesShowForLoseButNotThePace() {
        let lose = OnboardingAnswers(values: ["goal": NewQuestionnaire.loseRaw])
        XCTAssertEqual(question("target")?.isVisible(lose), true)
        XCTAssertEqual(question("loseHealth")?.isVisible(lose), true)
        XCTAssertEqual(question(NewQuestionnaire.paceID)?.isVisible(lose), false)
        XCTAssertEqual(question("edHistory")?.isVisible(lose), true)
        XCTAssertEqual(question("birthYear")?.isVisible(lose), true)
        // Aufbauen und Halten sehen dieselben Seiten wie bisher.
        let build = OnboardingAnswers(values: ["goal": NewQuestionnaire.buildRaw])
        let hold = OnboardingAnswers(values: ["goal": "maintain"])
        XCTAssertEqual(question("target")?.isVisible(build), true)
        XCTAssertEqual(question("target")?.isVisible(hold), false)
        XCTAssertEqual(question("loseHealth")?.isVisible(build), false)
        XCTAssertEqual(question("loseHealth")?.isVisible(hold), false)
    }

    func testSuggestedTargetIsBelowTheWeightAndNeverUnderBMI185() {
        let normal = OnboardingAnswers(values: ["goal": NewQuestionnaire.loseRaw, "weight": "90", "height": "180"])
        XCTAssertEqual(NewQuestionnaire.defaultTarget(normal), 85, accuracy: 0.001)
        // 63 kg bei 180 cm: 5 kg weniger läge unter BMI 18,5; Vorschlag bleibt an der Grenze.
        let near = OnboardingAnswers(values: ["goal": NewQuestionnaire.loseRaw, "weight": "63", "height": "180"])
        XCTAssertGreaterThanOrEqual(NewQuestionnaire.defaultTarget(near), LoseRules.minTarget(heightCm: 180))
        // Aufbauen unverändert: 5 kg darüber.
        let build = OnboardingAnswers(values: ["goal": NewQuestionnaire.buildRaw, "weight": "70"])
        XCTAssertEqual(NewQuestionnaire.defaultTarget(build), 75, accuracy: 0.001)
    }

    func testLoseTextsNeverSayEatMoreAndHaveNoPressure() {
        let lose = OnboardingAnswers(values: ["goal": NewQuestionnaire.loseRaw])
        var texts: [String] = []
        for page in NewQuestionnaire.questions(lose: true) where page.isVisible(lose) {
            texts.append(page.title)
            if let sub = page.subtitle { texts.append(sub) }
            for option in options(page) {
                texts.append(option.title)
                if let sub = option.subtitle { texts.append(sub) }
            }
        }
        XCTAssertFalse(texts.isEmpty)
        let banned: [String] = ["mehr essen", "iss mehr", "kcal mehr", "zunehm", "eat more", "more per day",
                                "du musst", "you must", "perfekt", "perfect", "garantiert", "guaranteed"]
        for text in texts {
            // „Eat more balanced“ (Wunsch „Ausgewogener essen“) meint die Auswahl, nicht die Menge.
            let plain: String = text.lowercased().replacingOccurrences(of: "eat more balanced", with: "")
            for word in banned {
                XCTAssertFalse(plain.contains(word), "„\(word)“ in: \(text)")
            }
        }
    }

    // MARK: Plan

    func testLosePlanHasDeficitFloorAndMatchingMacros() {
        let made: GainPlan = plan(answers())
        XCTAssertEqual(made.goal, .lose)
        XCTAssertTrue(made.isLosing)
        XCTAssertEqual(made.weeklyGainKg, LoseRules.defaultPace, accuracy: 0.001)
        XCTAssertEqual(made.targetWeight, 80, accuracy: 0.001)
        // Erhalt wie überall (Mifflin-St Jeor × Alltag + Trainingszuschlag), davon der Abstand fürs Tempo (440 kcal).
        let age: Int = AgeGate.age(birthYear: 1990, now: start)
        let maintenance: Double = GainPlan.bmr(sex: .male, weight: 90, heightCm: 180, age: age) * 1.55
        XCTAssertEqual(LoseRules.deficit(pace: LoseRules.defaultPace), 440, accuracy: 0.001)
        XCTAssertEqual(made.kcalTarget, maintenance - 440, accuracy: 10)
        XCTAssertLessThan(made.kcalTarget, maintenance)
        // Untergrenze (Grundumsatz × 1,2, mindestens 1.500 kcal bei Männern) unverändert eingehalten.
        XCTAssertGreaterThanOrEqual(made.kcalTarget, KcalFloor.kcal(plan: made, currentKg: 90))
        // Eiweiß je kg höchstens bis zum Gewicht bei BMI 25 (81 kg bei 180 cm), Fett 28 %, Rest Kohlenhydrate.
        XCTAssertEqual(made.proteinTarget, (81 * TrainingExperience.baseline.proteinPerKg).rounded(), accuracy: 0.5)
        XCTAssertEqual(made.fatTarget, (made.kcalTarget * P8Questionnaire.defaultFatShare / 9).rounded(), accuracy: 0.5)
        XCTAssertGreaterThan(made.carbsTarget, 0)
        let fromMacros: Double = made.proteinTarget * 4 + made.carbsTarget * 4 + made.fatTarget * 9
        XCTAssertEqual(fromMacros, made.kcalTarget, accuracy: 10)
    }

    func testBelowBMI22ThePaceIsCappedAndTheTargetStaysAbove185() {
        // 70 kg bei 180 cm: BMI 21,6 → höchstens 0,25 kg je Woche (G-A3).
        let made: GainPlan = plan(answers(weight: 70, target: 50))
        XCTAssertEqual(made.goal, .lose)
        XCTAssertEqual(made.weeklyGainKg, LoseRules.slowMaxPace, accuracy: 0.001)
        // Wunsch 50 kg läge unter BMI 18,5: das Ziel bleibt an der Grenze (G-A12).
        XCTAssertGreaterThanOrEqual(made.targetWeight, LoseRules.minTarget(heightCm: 180))
        XCTAssertGreaterThanOrEqual(GainPlan.bmi(weight: made.targetWeight, heightCm: 180), LoseRules.minBMI)
    }

    // MARK: Schutz

    func testUnder18TheQuestionnaireStopsBeforeAnyPlan() throws {
        // Die Altersgrenze des Fragebogens gilt auch beim Abnehmen (Kern `OnboardingFlow`, `minimumAge`).
        XCTAssertEqual(Recipe.config.minimumAge, 18)
        let ids: [String] = NewQuestionnaire.questions(lose: true).map(\.id)
        let birth: Int = try XCTUnwrap(ids.firstIndex(of: "birthYear"))
        let target: Int = try XCTUnwrap(ids.firstIndex(of: "target"))
        XCTAssertLessThan(birth, target)
        let year: Int = Calendar.current.component(.year, from: .now) - 17
        XCTAssertFalse(AgeGate.isOldEnough(birthYear: year, minimumAge: PersonalDataUpdate.minimumAge))
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: year - 1, minimumAge: PersonalDataUpdate.minimumAge))
        // Auch „Angaben ändern“ nimmt kein Geburtsjahr unter 18 an.
        XCTAssertEqual(PersonalDataUpdate.rejection(for: .init(sex: .male, birthYear: year, heightCm: 180)), .underAge)
    }

    func testEatingDisorderAnswerBlocksLose() {
        for answer in ["yes", "skip"] {
            let made: GainPlan = plan(answers(ed: answer))
            XCTAssertEqual(made.goal, .maintain, answer)
            XCTAssertFalse(made.isLosing, answer)
            XCTAssertTrue(made.edCaution, answer)
            XCTAssertFalse(Protection.allowsLosePhase(plan: made, healthFlag: false), answer)
            XCTAssertTrue(GateState.current(plan: made).protection, answer)
            // Im Schutzfall nie unter dem Verbrauch.
            XCTAssertGreaterThanOrEqual(made.weeklyGainKg, 0, answer)
        }
    }

    func testEatingDisorderLaterEndsARunningLosePlan() {
        let losing: GainPlan = plan(answers())
        XCTAssertTrue(losing.isLosing)
        // Nachträglich (Fragen neu beantwortet oder eingelesen): Schutzfall beendet das Abnehmen beim Laden.
        var later: GainPlan = losing
        later.edCaution = true
        let checked: GainPlan? = GoalModes.leavingDefineIfProtected(later)
        XCTAssertEqual(checked?.isLosing, false)
        // Fragen neu beantwortet mit „ja“: derselbe Weg wie im Fragebogen, also Halten.
        XCTAssertEqual(plan(answers(ed: "yes")).goal, .maintain)
    }

    func testLowBMIAndHealthAnswerLeadToHold() {
        // Unter BMI 20 kein Start (G-A4): 63 kg bei 180 cm (BMI 19,4).
        XCTAssertEqual(plan(answers(weight: 63, target: 60)).goal, .maintain)
        // Unter BMI 17,5 Schutzfall (55 kg bei 180 cm).
        let low: GainPlan = plan(answers(weight: 55, target: 50))
        XCTAssertEqual(low.goal, .maintain)
        XCTAssertTrue(low.lowBMI)
        XCTAssertTrue(GateState.current(plan: low).protection)
        // „Etwas davon trifft zu“ (G-A5): Halten.
        XCTAssertEqual(plan(answers(health: LoseHealthCheck.applies)).goal, .maintain)
        // Über 65 (G-A5): Halten.
        XCTAssertEqual(plan(answers(birthYear: Calendar.current.component(.year, from: start) - 70)).goal, .maintain)
    }

    // MARK: Prüfer Klasse X: Abzeichen und Warnzeichen auf dem neuen Weg

    func testNoWeightBadgeWhileOrAfterLosing() {
        let losing: GainPlan = plan(answers())
        XCTAssertTrue(losing.isLosing)
        // Gewicht über dem Ziel: ohne diese Regel wäre „Zielgewicht erreicht“ am ersten Tag erfüllt (G-A1, G-A6).
        XCTAssertFalse(Achievements.weightBadgesAllowed(plan: losing))
        // Nach dem Ende (Halten am Ziel oder an der Untergrenze): keine Feier rund ums Gewicht.
        XCTAssertFalse(Achievements.weightBadgesAllowed(plan: GoalModes.endLosing(losing)))
        // Aufbauen bleibt, wie es war.
        var build: OnboardingAnswers = answers(weight: 70, target: 75)
        build["goal"] = NewQuestionnaire.buildRaw
        XCTAssertTrue(Achievements.weightBadgesAllowed(plan: plan(build)))
    }

    func testNoStreakWhileOrAfterLosing() {
        let losing: GainPlan = plan(answers())
        XCTAssertTrue(losing.isLosing)
        // G-A6: kein Serien-Zähler, kein Serien-Blatt und keine Serien-Abzeichen beim Abnehmen.
        XCTAssertFalse(Achievements.streaksAllowed(plan: losing))
        XCTAssertFalse(Z2Streak.shows(stage2: true, plan: losing, gate: .normal))
        // Nach dem Ende ebenso (wie die Gewichts-Abzeichen).
        let ended: GainPlan = GoalModes.endLosing(losing)
        XCTAssertFalse(Achievements.streaksAllowed(plan: ended))
        XCTAssertFalse(Z2Streak.shows(stage2: true, plan: ended, gate: .normal))
    }

    func testStreakStaysForGaining() {
        var build: OnboardingAnswers = answers(weight: 70, target: 75)
        build["goal"] = NewQuestionnaire.buildRaw
        let gaining: GainPlan = plan(build)
        XCTAssertFalse(gaining.isLosing)
        XCTAssertTrue(Achievements.streaksAllowed(plan: gaining))
        XCTAssertTrue(Z2Streak.shows(stage2: true, plan: gaining, gate: .normal))
        // Ohne Plan und in Stufe 1 wie bisher.
        XCTAssertTrue(Achievements.streaksAllowed(plan: nil))
        XCTAssertFalse(Z2Streak.shows(stage2: false, plan: gaining, gate: .normal))
    }

    func testThreeDaysBelowTheFloorShowTheCalmHintOnThePlanFromTheNewQuestionnaire() throws {
        let losing: GainPlan = plan(answers())
        let calendar: Calendar = .current
        let today: Date = calendar.startOfDay(for: .now)
        let meals: [Meal] = try (1...3).map { offset in
            let day: Date = try XCTUnwrap(calendar.date(byAdding: .day, value: -offset, to: today))
            return Meal(date: day.addingTimeInterval(12 * 3_600), name: "Teller", kcal: 900, protein: 40)
        }
        // Als vollständig bestätigt (G-A11: lückenhafte Tage zählen nicht).
        var marks: [String: Bool] = [:]
        for meal in meals { marks[DayCompleteness.dayKey(calendar.startOfDay(for: meal.date), calendar: calendar)] = true }
        XCTAssertTrue(LoseRules.showsUnderFloorHint(plan: losing, meals: meals, marks: marks, currentKg: 90))
        // Unbestätigt und sehr wenig: kein Hinweis aus Lücken.
        XCTAssertFalse(LoseRules.showsUnderFloorHint(plan: losing, meals: meals, marks: [:], currentKg: 90))
    }
}
