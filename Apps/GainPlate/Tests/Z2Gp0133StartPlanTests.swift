import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0133: Einstieg und fertiger Plan wie beim Branchenführer (Inventar Nr. 1, 3, 16, 25, 30), nur Stufe 2.
final class Z2Gp0133StartPlanTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func suite(newSurface: Bool = true, stage2: Bool = true) throws -> UserDefaults {
        let d = try XCTUnwrap(UserDefaults(suiteName: "test.gp133.\(UUID().uuidString)"))
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func plan(goal: String = NewQuestionnaire.buildRaw, weight: String = "70", height: String = "180",
                      ed: String = "no", target: String = "76") -> GainPlan {
        let year = Calendar.current.component(.year, from: now) - 30
        let answers = OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": height, "weight": weight,
            "activity": "medium", "trainingDays": "4", "edHistory": ed, "target": target
        ])
        return P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(answers), now: now), answers: answers)
    }

    private var sourcesURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
    }

    // MARK: Schalter

    func testOnlyNewSurfaceAndStage2() throws {
        XCTAssertTrue(Z2Start.isOn(defaults: try suite()))
        XCTAssertFalse(Z2Start.isOn(defaults: try suite(stage2: false)), "Stufe 1 bleibt unverändert")
        XCTAssertFalse(Z2Start.isOn(defaults: try suite(newSurface: false)), "alte Oberfläche bleibt unverändert")
        XCTAssertFalse(Z2StartPace.replacesQuestion(defaults: try suite(stage2: false)))
        XCTAssertTrue(Z2StartPace.replacesQuestion(defaults: try suite()))
    }

    // MARK: Nr. 3 Vorname

    func testNamePageOnlyRightAfterNewStart() {
        XCTAssertTrue(Z2StartName.shows(on: true, stage: 0, chosen: true, asked: false, onboardingIndex: 0))
        XCTAssertFalse(Z2StartName.shows(on: false, stage: 0, chosen: true, asked: false, onboardingIndex: 0))
        XCTAssertFalse(Z2StartName.shows(on: true, stage: 0, chosen: false, asked: false, onboardingIndex: 0), "erst Willkommen")
        XCTAssertFalse(Z2StartName.shows(on: true, stage: 0, chosen: true, asked: true, onboardingIndex: 0), "nur einmal")
        XCTAssertFalse(Z2StartName.shows(on: true, stage: 0, chosen: true, asked: false, onboardingIndex: 3), "Fragebogen begonnen")
        XCTAssertFalse(Z2StartName.shows(on: true, stage: 2, chosen: true, asked: false, onboardingIndex: 0), "schon fertig")
        XCTAssertFalse(Z2StartName.shows(on: true, stage: 0, chosen: true, asked: false, onboardingIndex: 0,
                                         screenshotRun: true))
    }

    func testNameIsStoredOnlyLocallyCleanedAndOptional() throws {
        let d = try suite()
        Z2StartName.finish(name: "  Anna  ", defaults: d)
        XCTAssertEqual(d.string(forKey: ProfileName.storageKey), "Anna")
        XCTAssertTrue(d.bool(forKey: Z2StartName.askedKey))
        let long = String(repeating: "x", count: 50)
        Z2StartName.finish(name: long, defaults: d)
        XCTAssertEqual(d.string(forKey: ProfileName.storageKey)?.count, ProfileName.maxLength)

        let e = try suite()
        Z2StartName.skip(defaults: e)
        XCTAssertNil(e.string(forKey: ProfileName.storageKey), "Überspringen speichert keinen Namen")
        XCTAssertTrue(e.bool(forKey: Z2StartName.askedKey))
        Z2StartName.finish(name: "   ", defaults: e)
        XCTAssertNil(e.string(forKey: ProfileName.storageKey))
    }

    func testNameIsNotPartOfQuestionnaireAnswers() throws {
        let d = try suite()
        Z2StartName.finish(name: "Anna", defaults: d)
        XCTAssertFalse(NewQuestionnaire.questions.contains { $0.id == ProfileName.storageKey })
        XCTAssertFalse(ProfileName.storageKey.hasPrefix("core."), "nicht in der Ablage des Kerns")
    }

    /// Kein Weg zum Vermittler liest den Namen. (1) Nur diese Dateien lesen oder schreiben ihn: Ablage, Eingabe, Anzeige,
    /// Löschen. Eine neue Stelle muss hier begründet eingetragen werden. (2) Keine Datei, die den Kontext einer
    /// Auswertung baut (`Recipe.analysisContext`, Fotoarten, Reste, Text-Eintrag), nennt ihn.
    func testNameIsNeverSentForAnalysis() throws {
        let allowed: Set<String> = [
            "PlanOptions.swift",        // Ablage `ProfileName`
            "DecisionViews.swift",      // Profil › Dein Name (Textfeld); die Auswertung dort sendet nur den Rezepttext
            "NewPersonalDataView.swift", // zeigt die Seite „Dein Name“
            "AppDataScreen.swift",      // „Alles löschen“
            "AppDataWipe.swift",        // „Alles löschen“: Schlüsselliste (GP-0344)
            "TodayView.swift",          // Anrede auf „Heute“ (alte Oberfläche)
            "PlanRevealView.swift",     // Titel des fertigen Plans
            "Z2StartFlow.swift",        // Seite „Vorname“ (Regeln)
            "Z2StartViews.swift"        // Seite „Vorname“ (Ansicht)
        ]
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: sourcesURL, includingPropertiesForKeys: nil))
        var readers: Set<String> = []
        var builders = 0
        for case let url as URL in walker where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            let name: String = url.lastPathComponent
            let mentions: Bool = text.contains("ProfileName") || text.contains("gain.profile.name")
            if mentions { readers.insert(name) }
            let buildsContext: Bool = ["Recipe.swift", "PhotoModes.swift", "LeftoverPhoto.swift", "TextEntrySection.swift",
                                       "DepthTestLog.swift"].contains(name)
            if buildsContext {
                builders += 1
                XCTAssertFalse(mentions, "\(name) baut einen Auswertungs-Kontext und darf den Vornamen nicht lesen")
            }
        }
        XCTAssertEqual(builders, 5, "Dateien mit Auswertungs-Kontext nicht gefunden")
        XCTAssertEqual(readers.subtracting(allowed), [], "Neue Stelle liest den Vornamen")
        // Die Auswertung in DecisionViews sendet den Rezepttext mit dem Kontext aus `Recipe.analysisContext`.
        let decision = try String(contentsOf: sourcesURL.appendingPathComponent("Views/DecisionViews.swift"), encoding: .utf8)
        XCTAssertTrue(decision.contains("context: Recipe.analysisContext("))
    }

    func testPlanTitleWithName() {
        XCTAssertEqual(Z2StartName.planTitle(name: "", on: true), T("plan.title"))
        XCTAssertEqual(Z2StartName.planTitle(name: "Anna", on: false), T("plan.title"), "Stufe 1 unverändert")
        XCTAssertTrue(Z2StartName.planTitle(name: " Anna ", on: true).contains("Anna"))
    }

    // MARK: Nr. 16 Tempo

    func testPaceQuestionReplacedOnlyInStage2() {
        let pace = NewQuestionnaire.questions.first { $0.id == NewQuestionnaire.paceID }
        let build = OnboardingAnswers(values: ["goal": NewQuestionnaire.buildRaw])
        let standard = UserDefaults.standard
        let oldSurface = standard.object(forKey: NewSurface.defaultsKey)
        let oldStage2 = standard.object(forKey: SurfaceStyle.stage2DefaultsKey)
        defer {
            standard.set(oldSurface, forKey: NewSurface.defaultsKey)
            standard.set(oldStage2, forKey: SurfaceStyle.stage2DefaultsKey)
        }
        standard.set(true, forKey: NewSurface.defaultsKey)
        standard.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(pace?.isVisible(build), true, "Stufe 1: drei Stufen wie bisher")
        standard.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(pace?.isVisible(build), false, "Stufe 2: Schieber-Seite statt der Frage")
    }

    func testPacePageShowsForBuildOnlyAndOncePerPlan() throws {
        let d = try suite()
        let p = plan()
        let state = GateState.current(plan: p, defaults: d, now: now)
        XCTAssertTrue(Z2StartPace.shows(plan: p, state: state, on: true, doneMark: 0))
        XCTAssertFalse(Z2StartPace.shows(plan: p, state: state, on: false, doneMark: 0))
        XCTAssertFalse(Z2StartPace.shows(plan: p, state: state, on: true, doneMark: Z2StartPace.planMark(p)), "schon bestätigt")
        XCTAssertFalse(Z2StartPace.shows(plan: nil, state: state, on: true, doneMark: 0))
        let hold = plan(goal: "maintain")
        XCTAssertFalse(Z2StartPace.shows(plan: hold, state: GateState.current(plan: hold, defaults: d, now: now),
                                         on: true, doneMark: 0), "Halten hat kein Tempo")
    }

    func testPacePageNeverInProtection() throws {
        let d = try suite()
        let protected = plan(ed: "yes")
        XCTAssertTrue(Protection(plan: protected).isActive)
        let state = GateState.current(plan: protected, defaults: d, now: now)
        XCTAssertFalse(Z2StartPace.shows(plan: protected, state: state, on: true, doneMark: 0),
                       "Schutzfall: keine Seite, keine Zahl, kein Datum")
        XCTAssertLessThanOrEqual(Z2StartPace.range(plan: protected).upperBound, GoalLimits.calmMaxPace, "gedeckelt")
        XCTAssertLessThanOrEqual(protected.weeklyGainKg, GoalLimits.calmMaxPace)
    }

    func testPaceUsesExistingPlanMath() {
        let p = plan()
        XCTAssertEqual(Z2StartPace.range(plan: p), GoalLimits.paceRange(plan: p))
        XCTAssertEqual(Z2StartPace.initialPace(plan: p), p.weeklyGainKg, accuracy: 0.001)
        let slow = Z2StartPace.preview(plan: p, pace: 0.15, now: now)
        let fast = Z2StartPace.preview(plan: p, pace: 0.5, now: now)
        XCTAssertEqual(slow, GoalChange.preview(plan: p, targetWeight: p.targetWeight, pace: 0.15, currentKg: p.startWeight, now: now))
        XCTAssertGreaterThan(slow.weeks, fast.weeks, "langsamer dauert länger")
        XCTAssertLessThan(slow.kcalTarget, fast.kcalTarget)
        XCTAssertNotNil(Z2StartPace.weeksText(fast))
        let applied = Z2StartPace.apply(plan: p, pace: 0.15, now: now)
        XCTAssertEqual(applied.weeklyGainKg, 0.15, accuracy: 0.001)
        XCTAssertEqual(applied.kcalTarget, slow.kcalTarget, accuracy: 0.5)
        XCTAssertEqual(applied.startDate, p.startDate, "kein Neustart")
        XCTAssertEqual(applied.targetWeight, p.targetWeight, accuracy: 0.01)
        // Außerhalb des Bereichs wird geklemmt, nie darüber hinaus.
        let tooFast = Z2StartPace.apply(plan: p, pace: 5, now: now)
        XCTAssertLessThanOrEqual(tooFast.weeklyGainKg, GoalLimits.paceRange(plan: p).upperBound + 0.0001)
    }

    func testLosingKeepsGA3Limit() {
        // BMI 20,9: unter 22 höchstens 0,25 kg je Woche (Messlatte Nr. 42, G-A3).
        var p = plan(goal: "lose", weight: "64", height: "175", target: "60")
        if !p.isLosing { p.currentPhase = .lose }
        XCTAssertLessThan(GainPlan.bmi(weight: p.startWeight, heightCm: p.heightCm), LoseRules.slowBelowBMI)
        XCTAssertEqual(Z2StartPace.range(plan: p).upperBound, LoseRules.slowMaxPace, accuracy: 0.001)
        let applied = Z2StartPace.apply(plan: p, pace: 0.5, now: now)
        XCTAssertLessThanOrEqual(applied.weeklyGainKg, LoseRules.slowMaxPace + 0.0001)
    }

    func testWeeksText() {
        var preview = Z2StartPace.preview(plan: plan(), pace: 0.3, now: now)
        preview.weeks = 1
        XCTAssertEqual(Z2StartPace.weeksText(preview), T("z2s.pace.week1"))
        preview.weeks = 0
        XCTAssertNil(Z2StartPace.weeksText(preview))
    }

    // MARK: Nr. 25 Mitteilungs-Vorschau

    func testReminderPageOnlyOnceAndNotInProtection() {
        XCTAssertTrue(Z2StartReminders.shows(on: true, asked: false, plan: plan()))
        XCTAssertFalse(Z2StartReminders.shows(on: true, asked: true, plan: plan()), "nie zweimal fragen")
        XCTAssertFalse(Z2StartReminders.shows(on: false, asked: false, plan: plan()))
        XCTAssertFalse(Z2StartReminders.shows(on: true, asked: false, plan: plan(ed: "yes")), "Schutzfall (G-A18)")
        XCTAssertFalse(Z2StartReminders.shows(on: true, asked: false, plan: nil))
        XCTAssertEqual(Z2StartReminders.askedKey, "gain.reminders.asked", "dieselbe Ablage wie nach dem ersten Foto")
    }

    /// Die Seite fragt das iPhone nur im Knopf „Erinnern“: Die einzige Erlaubnis-Abfrage steckt in `MealReminders.set`,
    /// und die Seite ruft sie nur an dieser einen Stelle auf.
    func testReminderPageAsksPermissionOnlyOnTap() throws {
        let url = sourcesURL.appendingPathComponent("Views/Z2StartViews.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertFalse(text.contains("requestAuthorization"))
        XCTAssertEqual(text.components(separatedBy: "MealReminders.set(").count - 1, 1)
        let button = try XCTUnwrap(text.range(of: "Button(T(\"z2s.rem.yes\"))"))
        let call = try XCTUnwrap(text.range(of: "MealReminders.set("))
        XCTAssertLessThan(button.lowerBound, call.lowerBound)
        XCTAssertLessThan(text.distance(from: button.lowerBound, to: call.lowerBound), 200, "Aufruf steht im Knopf")
    }

    // MARK: Nr. 30 Plan

    func testPlanValuesEditableOnlyOutsideProtection() {
        XCTAssertTrue(Z2PlanEdit.isEditable(plan: plan(), on: true))
        XCTAssertFalse(Z2PlanEdit.isEditable(plan: plan(), on: false), "Stufe 1 unverändert")
        XCTAssertFalse(Z2PlanEdit.isEditable(plan: plan(ed: "yes"), on: true), "Schutzfall: Ziele gesperrt")
        var locked = plan()
        locked.goalLocked = true
        XCTAssertFalse(Z2PlanEdit.isEditable(plan: locked, on: true))
    }

    func testEditingUsesGoalPageMathAndLimits() {
        let p = plan()
        let edited = Z2PlanEdit.applying(.kcal, p.kcalTarget + 200, to: p)
        XCTAssertEqual(edited.kcalTarget, p.kcalTarget + 200, accuracy: 0.5)
        XCTAssertEqual(edited.proteinTarget, p.proteinTarget, accuracy: 0.5)
        XCTAssertEqual(edited.proteinTarget * 4 + edited.carbsTarget * 4 + edited.fatTarget * 9, edited.kcalTarget, accuracy: 4)
        let tooLow = Z2PlanEdit.applying(.kcal, 100, to: p)
        XCTAssertEqual(tooLow.kcalTarget, NutritionGoalField.kcal.range.lowerBound, "Untergrenze bleibt")
        let protein = Z2PlanEdit.applying(.protein, 5, to: p)
        XCTAssertEqual(protein.proteinTarget, NutritionGoalField.protein.range.lowerBound)
    }

    func testMicrosUseExistingTargetsAndHideInProtection() throws {
        let d = try suite()
        let p = plan()
        let rows = Z2PlanMicros.rows(plan: p, overridesRaw: "")
        XCTAssertEqual(rows.map(\.key), Z2PlanMicros.keys)
        let fiber = try XCTUnwrap(rows.first { $0.key == "fiber" })
        XCTAssertEqual(fiber.value, NutrientTargets.text(NutrientTarget(low: 30, high: nil), unit: .g))
        // Eigene Änderung geht vor, abgeschaltet fällt weg.
        let own = NutrientTargets.encode(["fiber": NutrientTarget(low: 35, high: nil), "salt": NutrientTarget()])
        let changed = Z2PlanMicros.rows(plan: p, overridesRaw: own)
        XCTAssertFalse(changed.contains { $0.key == "salt" })
        XCTAssertEqual(changed.first { $0.key == "fiber" }?.value, NutrientTargets.text(NutrientTarget(low: 35, high: nil), unit: .g))
        XCTAssertTrue(Z2PlanMicros.shows(plan: p, on: true, defaults: d, enabled: true))
        XCTAssertFalse(Z2PlanMicros.shows(plan: p, on: false, defaults: d))
        XCTAssertFalse(Z2PlanMicros.shows(plan: plan(ed: "yes"), on: true, defaults: d, enabled: true), "Schutzfall ohne Zahlen")
    }

    // MARK: Nr. 1 Willkommen

    func testWelcomeDemoStaysShortAndUsesZ2Motion() throws {
        XCTAssertLessThan(WelcomeDemo.delays(reduceMotion: false).reduce(0) { $0 + $1.after }, 3.0)
        XCTAssertTrue(WelcomeDemo.delays(reduceMotion: true).isEmpty, "Bewegung reduzieren: gleich das fertige Bild")
        let text = try String(contentsOf: sourcesURL.appendingPathComponent("WelcomeDemo.swift"), encoding: .utf8)
        let code: String = text.components(separatedBy: "\n").map { $0.components(separatedBy: "//").first ?? $0 }
            .joined(separator: "\n")
        XCTAssertFalse(code.contains("withAnimation"), "Bewegung nur über Z2Motion")
        XCTAssertTrue(code.contains("Z2Motion.change"))
    }

    // MARK: Texte

    func testTextsExistInGermanAndEnglish() throws {
        let keys = ["z2s.name.title", "z2s.name.privacy", "z2s.pace.title", "z2s.pace.reach", "z2s.pace.weeks",
                    "z2s.rem.title", "z2s.rem.note", "z2s.plan.tapToEdit", "z2s.plan.micros.show", "z2s.demo.analyzing"]
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in keys {
                let value = try XCTUnwrap(table[key], "\(language): \(key)")
                XCTAssertFalse(value.contains("ca."), "\(language): \(key) ohne „ca.“")
            }
        }
    }
}
