import XCTest
import PhotoCore
@testable import GainPlate

/// Entscheidungen des Inhabers vom 30.11.2026: Definieren (9), Untergrenze, Trainingserfahrung (7), Schritte (121),
/// vorausdenken (122), Profilname (34), weitere Foto-Arten (48, 49), Gericht aus Foto oder Text (80), Vorher-Nachher (164).
@MainActor
final class OwnerDecisionTests: XCTestCase {
    private func plan(goal: String = "gain", ed: String = "no", weight: String = "66",
                      experience: String? = nil) -> GainPlan {
        let year: Int = Calendar.current.component(.year, from: .now) - 25
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "182",
            "weight": weight, "target": "74", "edHistory": ed
        ]
        if let experience { values["trainingExperience"] = experience }
        return GainPlan.make(from: OnboardingAnswers(values: values), now: Date(timeIntervalSince1970: 0))
    }

    private func check(_ plan: GainPlan, anticipates: Bool = false, now: Date = Date(),
                       kg: (Int) -> Double = { _ in 66 }) -> WeeklyCheck? {
        let entries: [(date: Date, kg: Double)] = stride(from: 21, through: 0, by: -7).map { d in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: kg(d))
        }
        let mealDates: [Date] = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, anticipates: anticipates, now: now)
    }

    // MARK: 9 Definieren

    func testDefineRulesAreModerateAndLimited() {
        XCTAssertEqual(DefineRules.deficit(800), DefineRules.maxDeficit)
        XCTAssertEqual(DefineRules.deficit(10), DefineRules.minDeficit)
        XCTAssertEqual(DefineRules.weeks(12), DefineRules.maxWeeks)
        XCTAssertLessThanOrEqual(DefineRules.weekChoices.max() ?? 0, DefineRules.maxWeeks)
        XCTAssertLessThan(DefineRules.pace(deficit: 250), 0)
        XCTAssertGreaterThan(DefineRules.pace(deficit: 250), -0.3)
    }

    func testStartAndEndDefiningReturnsToBuilding() throws {
        let p = plan()
        let now = Date()
        let defining: GainPlan = GoalModes.startDefining(p, maintenanceKcal: 2600, weeks: 4, deficit: 250,
                                                         currentKg: 66, now: now, released: true)
        XCTAssertTrue(defining.isDefining)
        XCTAssertEqual(defining.kcalTarget, 2350)
        XCTAssertLessThan(defining.kcalTarget, 2600, "unter dem Erhalt")
        XCTAssertGreaterThanOrEqual(defining.kcalTarget, KcalFloor.kcal(plan: p, currentKg: 66))
        let until = try XCTUnwrap(defining.defineUntil)
        XCTAssertEqual(DefineRules.daysLeft(defining, now: now), 28)
        XCTAssertFalse(DefineRules.isOver(defining, now: now))
        XCTAssertTrue(DefineRules.isOver(defining, now: until))
        XCTAssertLessThan(defining.checkedPacePerWeek, 0)
        // Halten geht beim Definieren nicht direkt (erst zurück zum Aufbau).
        XCTAssertEqual(GoalModes.startMaintaining(defining, maintenanceKcal: 2600), defining)
        let back: GainPlan = GoalModes.endDefining(defining)
        XCTAssertEqual(back.currentPhase, .gain)
        XCTAssertEqual(back.kcalTarget, p.kcalTarget)
        XCTAssertEqual(back.carbsTarget, p.carbsTarget)
        XCTAssertNil(back.defineUntil)
        XCTAssertNil(back.defineDeficit)
    }

    func testDefiningNeverInProtection() {
        let protected = plan(ed: "yes")
        XCTAssertFalse(Protection.allowsDefinePhase(plan: protected, released: true))
        XCTAssertEqual(GoalModes.startDefining(protected, maintenanceKcal: 2600, released: true), protected)
        // Früher begonnen, jetzt Schutzfall: endet beim Laden.
        var old = GoalModes.startDefining(plan(), maintenanceKcal: 2600, released: true)
        old.edCaution = true
        let loaded = GoalModes.leavingDefineIfProtected(old, released: true)
        XCTAssertEqual(loaded?.currentPhase, .gain)
        // Ohne Schutz bleibt es.
        let normal = GoalModes.startDefining(plan(), maintenanceKcal: 2600, released: true)
        XCTAssertEqual(GoalModes.leavingDefineIfProtected(normal, released: true), normal)
        let gateNormal = GateState(status: CareStatus.current(plan: plan()), fewNumbersChosen: false)
        XCTAssertTrue(ProtectionGate.mayTrigger(.startDefine, gateNormal))
        XCTAssertTrue(ProtectionGate.shows(.defineMode, gateNormal))
        let gateProtected = GateState(status: CareStatus.current(plan: protected), fewNumbersChosen: false)
        XCTAssertFalse(ProtectionGate.mayTrigger(.startDefine, gateProtected))
        XCTAssertFalse(ProtectionGate.shows(.defineMode, gateProtected))
    }

    func testWeeklyCheckWhileDefiningNeverLowersAndEnds() throws {
        let now = Date()
        let defining = GoalModes.startDefining(plan(), maintenanceKcal: 2600, now: now, released: true)
        // Gewicht bleibt gleich statt leicht zu sinken: trotzdem kein „weniger“ (der Abstand ist fest gedeckelt).
        let stable = try XCTUnwrap(check(defining, now: now))
        XCTAssertLessThan(stable.plannedPerWeek, 0)
        XCTAssertEqual(stable.deltaKcal, 0)
        XCTAssertNotEqual(stable.kind, .lower)
        // Zeit um: kein neues Ziel, nur zurück zum Aufbau.
        let later = try XCTUnwrap(defining.defineUntil).addingTimeInterval(3_600)
        let ended = try XCTUnwrap(check(defining, now: later))
        XCTAssertEqual(ended.kind, .defineEnded)
        XCTAssertEqual(ended.deltaKcal, 0)
    }

    // MARK: Untergrenze

    func testFloorLevelsRiseAndDefaultToStandard() {
        var p = plan()
        XCTAssertEqual(KcalFloor.level(p), .standard)
        let standard = KcalFloor.kcal(plan: p, currentKg: 66)
        p.kcalFloorLevel = KcalFloor.highest.rawValue
        let highest = KcalFloor.kcal(plan: p, currentKg: 66)
        XCTAssertGreaterThan(highest, standard)
        p.kcalFloorLevel = "unbekannt"
        XCTAssertEqual(KcalFloor.level(p), .standard, "nie „keine“ Untergrenze")
    }

    // MARK: 7 Trainingserfahrung

    func testTrainingExperienceVisiblyChangesThePlan() {
        let base = plan(goal: "muscle")
        let none = plan(goal: "muscle", experience: "none")
        let beginner = plan(goal: "muscle", experience: "new")
        let experienced = plan(goal: "muscle", experience: "experienced")
        let standard = plan(goal: "muscle", experience: "some")
        XCTAssertEqual(standard.kcalTarget, base.kcalTarget)
        XCTAssertEqual(standard.proteinTarget, base.proteinTarget)
        XCTAssertLessThan(none.proteinTarget, base.proteinTarget)
        XCTAssertGreaterThan(beginner.weeklyGainKg, base.weeklyGainKg)
        XCTAssertGreaterThan(beginner.kcalTarget, base.kcalTarget)
        XCTAssertGreaterThan(experienced.proteinTarget, base.proteinTarget)
        XCTAssertLessThan(experienced.weeklyGainKg, base.weeklyGainKg)
        XCTAssertNil(TrainingExperience.planNoteKey("some", goal: .muscle))
        XCTAssertNil(TrainingExperience.planNoteKey(nil, goal: .muscle))
        XCTAssertEqual(TrainingExperience.planNoteKey("experienced", goal: .muscle), "dec5.exp.note.experienced")
        XCTAssertEqual(TrainingExperience.planNoteKey("experienced", goal: .gain), "dec5.exp.note.experienced.gain")
        XCTAssertEqual(experienced.trainingExperience, "experienced")
    }

    // MARK: 121 Schritte, 122 vorausdenken

    func testStepsOnlyWhenSwitchedOnAndNotProtected() {
        let on = ExpenditureSettings(usesSteps: true)
        let off = ExpenditureSettings()
        XCTAssertNil(StepsActivity.factor(settings: off, plan: plan(), averageSteps: 11_000))
        XCTAssertNil(StepsActivity.factor(settings: on, plan: plan(ed: "yes"), averageSteps: 11_000))
        XCTAssertNil(StepsActivity.factor(settings: on, plan: plan(), averageSteps: nil))
        XCTAssertEqual(StepsActivity.factor(settings: on, plan: plan(), averageSteps: 11_000), 1.75)
        XCTAssertLessThan(StepsActivity.factor(averageSteps: 3_000), StepsActivity.factor(averageSteps: 14_000))
    }

    func testStoredStepsExpire() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "OwnerDecisionTests.steps"))
        defer { defaults.removePersistentDomain(forName: "OwnerDecisionTests.steps") }
        let now = Date()
        StepsActivity.store(8_000, defaults: defaults, now: now)
        XCTAssertEqual(StepsActivity.stored(defaults: defaults, now: now), 8_000)
        XCTAssertNil(StepsActivity.stored(defaults: defaults, now: now.addingTimeInterval(5 * 86_400)))
        StepsActivity.store(nil, defaults: defaults, now: now)
        XCTAssertNil(StepsActivity.stored(defaults: defaults, now: now))
    }

    func testAnticipationOnlyWhenGainingAndRaising() throws {
        let p = plan()
        XCTAssertGreaterThan(GoalAnticipation.kcal(plan: p), 0)
        XCTAssertEqual(GoalAnticipation.kcal(plan: GoalModes.startMaintaining(p, maintenanceKcal: 2600)), 0)
        XCTAssertEqual(GoalAnticipation.kcal(plan: GoalModes.startDefining(p, maintenanceKcal: 2600, released: true)), 0)
        // Gewicht steht still: Vorschlag „mehr“; mit Schalter etwas mehr, sichtbar ausgewiesen.
        let plain = try XCTUnwrap(check(p, anticipates: false))
        let ahead = try XCTUnwrap(check(p, anticipates: true))
        XCTAssertEqual(plain.kind, .raise)
        XCTAssertEqual(plain.anticipatedKcal, 0)
        XCTAssertGreaterThanOrEqual(ahead.deltaKcal, plain.deltaKcal)
        XCTAssertEqual(ahead.deltaKcal - plain.deltaKcal, ahead.anticipatedKcal, accuracy: 0.5)
    }

    // MARK: 34 Profilname

    func testProfileNameIsCleanedAndShort() {
        XCTAssertEqual(ProfileName.clean("  Niels \n"), "Niels")
        XCTAssertEqual(ProfileName.clean(String(repeating: "a", count: 50)).count, ProfileName.maxLength)
        XCTAssertEqual(ProfileName.clean("   "), "")
        XCTAssertTrue(ProfileName.storageKey.hasPrefix("gain."), "geht mit der eigenen Sicherung mit")
    }

    // MARK: 48/49 Speisekarte und Packungen, 80 Gericht aus Foto oder Text

    private func analysis(servings: Double? = nil) -> MealAnalysis {
        let items: [MealItem] = [
            MealItem(name: "Pasta", grams: 300, kcal: 480, protein: 16, carbs: 90, fat: 5),
            MealItem(name: "Skyr", grams: 150, kcal: 99, protein: 16.5, carbs: 6, fat: 0.3)
        ]
        let total = Nutrients(kcal: 579, protein: 32.5, carbs: 96, fat: 5.3)
        return MealAnalysis(isFood: true, mealName: " Chili ", items: items, total: total, confidence: "medium",
                            gainTip: "", note: "", servings: servings)
    }

    func testPhotoPicksBookOnlyWhatIsConfirmed() {
        var picks: [PhotoPick] = PhotoPicks.make(from: analysis())
        XCTAssertEqual(picks.count, 2)
        XCTAssertTrue(picks.allSatisfy { !$0.confirmed }, "ab Werk nichts gewählt")
        XCTAssertTrue(PhotoPicks.meals(picks, from: analysis(), date: .now).isEmpty)
        picks[1].confirmed = true
        let meals: [Meal] = PhotoPicks.meals(picks, from: analysis(), date: .now)
        XCTAssertEqual(meals.map(\.name), ["Skyr"])
        XCTAssertEqual(meals.first?.origin, .photo)
        XCTAssertLessThan(meals.first?.kcalLow ?? 0, meals.first?.kcalHigh ?? 0, "ehrliche Spanne")
        let notFood = MealAnalysis(isFood: false, mealName: "", items: [], total: Nutrients(kcal: 0, protein: 0, carbs: 0, fat: 0),
                                   confidence: "low", gainTip: "", note: "")
        XCTAssertTrue(PhotoPicks.make(from: notFood).isEmpty)
    }

    func testRecipeImportIsCheckedBeforeSaving() throws {
        var draft = try XCTUnwrap(RecipeImport.draft(from: analysis(servings: 4.4)))
        XCTAssertEqual(draft.portions, 4)
        XCTAssertEqual(draft.name, "Chili")
        XCTAssertEqual(RecipeImport.draft(from: analysis(servings: 90))?.portions, RecipeImport.maxPortions)
        XCTAssertEqual(RecipeImport.draft(from: analysis())?.portions, 1)
        draft = RecipeImport.setting(grams: 150, of: 0, in: draft)
        XCTAssertEqual(draft.items[0].kcal, 240, accuracy: 0.01, "Nährwerte anteilig")
        XCTAssertTrue(RecipeImport.canSave(draft))
        draft.name = "  "
        XCTAssertFalse(RecipeImport.canSave(draft))
        draft.name = "Chili"
        draft = RecipeImport.setting(grams: 0, of: 1, in: draft)
        let dish = RecipeImport.dish(from: draft)
        XCTAssertEqual(dish.items.count, 1, "0 g fällt weg")
        XCTAssertEqual(dish.portions, 4)
        XCTAssertEqual(Recipe.analysisContext(mode: .recipe), ["scan_kind": "recipe"])
    }

    // MARK: 164 Vorher-Nachher

    func testBeforeAfterNeedsTwoDaysAndNoProtection() {
        let cal = Calendar.current
        let day1 = Date(timeIntervalSince1970: 1_000_000)
        let day1Later = day1.addingTimeInterval(3_600)
        let day20 = day1.addingTimeInterval(20 * 86_400)
        XCTAssertNil(BeforeAfter.pair([day1, day1Later], date: { $0 }, calendar: cal))
        let pair = BeforeAfter.pair([day20, day1, day1Later], date: { $0 }, calendar: cal)
        XCTAssertEqual(pair?.before, day1)
        XCTAssertEqual(pair?.after, day20)
        XCTAssertTrue(BeforeAfter.allowed(GateState(status: CareStatus.current(plan: plan()), fewNumbersChosen: false)))
        XCTAssertFalse(BeforeAfter.allowed(GateState(status: CareStatus.current(plan: plan(ed: "yes")), fewNumbersChosen: false)))
    }
}
