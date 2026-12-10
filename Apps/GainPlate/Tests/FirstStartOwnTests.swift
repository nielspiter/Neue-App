import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Navigationskarte Fassung 4.1, Teil F Schritt 8 (Plan-Zuständigkeiten, eigene Speisen) und Schritt 9
/// (Erster Start, Sicherung einlesen): Regeln ohne Ansicht.
final class FirstStartOwnTests: XCTestCase {
    private func plan(ed: Bool = false, appetite: String = "easy") -> GainPlan {
        GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "both", "sex": "male", "birthYear": "1995", "height": "182", "weight": "66", "target": "74",
            "activity": "medium", "trainingDays": "4", "appetite": appetite, "edHistory": ed ? "yes" : "no"
        ]))
    }

    private func settings(with plan: GainPlan) throws -> Data {
        let planData: Data = try JSONEncoder().encode(plan)
        let values: [String: Any] = ["gain.plan": planData]
        return try PropertyListSerialization.data(fromPropertyList: values, format: .binary, options: 0)
    }

    // MARK: F9 Erster Start

    func testWelcomeOnlyBeforeAnythingWasStarted() {
        XCTAssertTrue(FirstStart.showsWelcome(stage: 0, chosen: false, onboardingIndex: 0))
        XCTAssertFalse(FirstStart.showsWelcome(stage: 0, chosen: true, onboardingIndex: 0), "Wahl getroffen")
        XCTAssertFalse(FirstStart.showsWelcome(stage: 0, chosen: false, onboardingIndex: 2), "Fragebogen begonnen")
        XCTAssertFalse(FirstStart.showsWelcome(stage: 1, chosen: false, onboardingIndex: 0))
        XCTAssertFalse(FirstStart.showsWelcome(stage: FirstStart.coreStageDone, chosen: false, onboardingIndex: 0))
        XCTAssertTrue(FirstStart.showsWelcome(stage: 0, chosen: true, onboardingIndex: 3, forced: true))
        XCTAssertFalse(FirstStart.showsWelcome(stage: 2, chosen: false, onboardingIndex: 0, forced: true))
        XCTAssertFalse(FirstStart.showsWelcome(stage: 0, chosen: false, onboardingIndex: 0, screenshotRun: true),
                       "Bild 1-fragebogen zeigt weiter den Fragebogen")
    }

    // MARK: F9 Vorschau vor dem Einlesen

    func testPreviewCountsAndReadsPlanWithoutChangingAnything() throws {
        let calendar = Calendar(identifier: .gregorian)
        let start = Date(timeIntervalSince1970: 1_780_000_000)
        var payload = BackupPayload()
        for offset in 0..<3 {
            for _ in 0..<2 {
                var meal = MealRecord()
                meal.date = start.addingTimeInterval(Double(offset) * 86_400)
                payload.meals.append(meal)
            }
        }
        var weight = WeightRecord()
        weight.date = start
        weight.kg = 66
        payload.weights = [weight, weight]
        payload.ownDishes = [OwnDishRecord()]
        payload.ownFoods = [OwnFoodRecord(), OwnFoodRecord()]
        payload.settings = try settings(with: plan())

        XCTAssertNotNil(BackupPreview.plan(in: payload.settings))
        XCTAssertNil(BackupPreview.plan(in: Data()))

        let preview = BackupPreview.make(payload, current: .normal, calendar: calendar)
        XCTAssertEqual(preview.entries, 6)
        XCTAssertEqual(preview.days, 3)
        XCTAssertEqual(preview.weighIns, 2)
        XCTAssertEqual(preview.ownItems, 3)
        XCTAssertTrue(preview.hasGoal)
        XCTAssertNotNil(preview.goalKg)
        XCTAssertFalse(preview.protection)
        XCTAssertNotNil(preview.firstDay)
        XCTAssertEqual(preview.lines.count, 5)
        for line in preview.lines { XCTAssertFalse(line.title.hasPrefix("own4."), line.title) }
    }

    func testPreviewAppliesProtectionBeforeFirstDisplay() throws {
        var payload = BackupPayload()
        var weight = WeightRecord()
        weight.kg = 44
        payload.weights = [weight]
        // Schutzfall steckt in der Sicherung: keine Wiegungen, kein Zielgewicht als Zahl.
        payload.settings = try settings(with: plan(ed: true))
        let fromBackup = BackupPreview.make(payload, current: .normal)
        XCTAssertTrue(fromBackup.protection)
        XCTAssertNil(fromBackup.weighIns)
        XCTAssertNil(fromBackup.goalKg)
        XCTAssertTrue(fromBackup.hasGoal)
        // Schutzfall schon jetzt aktiv: gilt auch für eine Sicherung ohne Schutz.
        payload.settings = try settings(with: plan())
        let fromNow = BackupPreview.make(payload, current: .protectionCase)
        XCTAssertTrue(fromNow.protection)
        XCTAssertNil(fromNow.weighIns)
        // Zahlenarm: Wiegungen als Menge ja, Zielgewicht nicht als Zahl.
        let calm = BackupPreview.make(payload, current: GateState(fewNumbersChosen: true))
        XCTAssertEqual(calm.weighIns, 1)
        XCTAssertNil(calm.goalKg)
        // Wenig Appetit aus der Sicherung wird übernommen.
        let merged = BackupPreview.gate(current: .normal, restoredPlan: plan(appetite: "hard"))
        XCTAssertTrue(merged.littleAppetite)
        XCTAssertFalse(merged.protection)
    }

    func testRestoreNoticeText() {
        XCTAssertNil(RestoreNotice.text(done: false, lastDay: 1_780_000_000))
        XCTAssertEqual(RestoreNotice.text(done: true, lastDay: 0), T("own4.restore.notice.empty"))
        let text = RestoreNotice.text(done: true, lastDay: 1_780_000_000)
        XCTAssertNotNil(text)
        XCTAssertFalse(text?.hasPrefix("own4.") ?? true)
        let suite = "FirstStartOwnTests.notice"
        let defaults = UserDefaults(suiteName: suite)!
        RestoreNotice.save(lastDay: nil, defaults: defaults)
        XCTAssertTrue(defaults.bool(forKey: RestoreNotice.doneKey))
        RestoreNotice.clear(defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: RestoreNotice.doneKey))
        defaults.removePersistentDomain(forName: suite)
        // Die Meldung kommt nicht in die Sicherung (nicht unter „gain.“).
        XCTAssertFalse(RestoreNotice.storageKey.hasPrefix("gain."))
    }

    // MARK: F9 Suche und „Alle Daten löschen“

    func testSearchProbesForFirstStartAndPlanning() {
        let normal = SettingsAudience()
        let protected = SettingsAudience(protection: true)
        // GP-0247 (E10, X8): Suchwort ohne „Fastentag“; der Eintrag heißt „nichts gegessen“.
        let nothingEaten: Bool = SettingsIndex.search("nichts gegessen", for: normal).contains { $0.key == "nothingEaten" }
            || SettingsIndex.search("ate nothing", for: normal).contains { $0.key == "nothingEaten" }
        XCTAssertTrue(nothingEaten)
        XCTAssertFalse(SettingsIndex.search("nichts gegessen", for: protected).contains { $0.key == "nothingEaten" })
        XCTAssertFalse(SettingsIndex.search("ate nothing", for: protected).contains { $0.key == "nothingEaten" })
        let restaurant = SettingsIndex.search("Restaurant", for: normal)
        XCTAssertTrue(restaurant.contains { $0.key == "planAhead" && $0.editor == .planMeal })
        let moving: Bool = SettingsIndex.search("umziehen", for: normal).contains { $0.key == "restore" }
            || SettingsIndex.search("move", for: normal).contains { $0.key == "restore" }
        XCTAssertTrue(moving)
        // Nur gebaute Bedienelemente: jeder Treffer öffnet eine Seite, die es gibt.
        for route in SettingsIndex.search("Datei", for: normal) + SettingsIndex.search("file", for: normal) {
            XCTAssertTrue(SettingsPage.allCases.contains(route.editor), route.key)
        }
    }

    func testDeleteAllCoversEveryStoredKind() {
        let names: [String] = GainPlateStore.modelTypes.map { String(describing: $0) }
        XCTAssertTrue(names.contains("ReplacedMeal"))
        XCTAssertTrue(names.contains("PlannedMeal"))
        XCTAssertTrue(names.contains("OwnFood"))
    }

    // MARK: F8 Zielverlauf mit Filter

    func testGoalTimelineFilters() {
        let p = plan()
        let t0 = Date(timeIntervalSince1970: 1_780_000_000)
        let kcal = GoalRecord(date: t0, kind: .kcal, plan: p, before: p)
        let goal = GoalRecord(date: t0.addingTimeInterval(100), kind: .goal, plan: p, before: p)
        let fibre = NutrientTargetChange(key: "fiber", date: t0.addingTimeInterval(50), low: 30, high: nil)
        let iron = NutrientTargetChange(key: "iron", date: t0.addingTimeInterval(200), low: 10, high: nil)

        let all = GoalTimeline.items(records: [kcal, goal], nutrientChanges: [fibre, iron], filter: .all, state: .normal)
        XCTAssertEqual(all.count, 4)
        XCTAssertEqual(all.first?.date, iron.date, "neueste zuerst")

        let daily = GoalTimeline.items(records: [kcal, goal], nutrientChanges: [fibre, iron], filter: .dailyTargets,
                                       state: .normal)
        XCTAssertEqual(daily.map(\.id), ["goal:" + kcal.id.uuidString])

        let onlyFibre = GoalTimeline.items(records: [kcal], nutrientChanges: [fibre, iron], filter: .nutrients,
                                           nutrientKey: "fiber", state: .normal)
        XCTAssertEqual(onlyFibre.count, 1)
        XCTAssertEqual(onlyFibre.first?.kind, .nutrient(fibre))

        // Schutzfall: keine Nährstoffe, auch kein Filter dafür.
        let protected = GoalTimeline.items(records: [kcal], nutrientChanges: [fibre], filter: .all,
                                           state: .protectionCase)
        XCTAssertEqual(protected.count, 1)
        XCTAssertFalse(GoalTimeline.filters(.protectionCase).contains(.nutrients))
        XCTAssertEqual(GoalTimeline.filters(.normal), GoalTimeline.Filter.allCases)
        XCTAssertEqual(GoalTimeline.Filter.from(anchor: "nutrients"), .nutrients)
        XCTAssertEqual(GoalTimeline.Filter.from(anchor: nil), .all)
        XCTAssertFalse(GoalTimeline.showsValues(.protectionCase))
        XCTAssertFalse(ValidFrom.today().hasPrefix("own4."))
    }

    // MARK: F8 Eigene Speisen

    func testTolerableFoodsComeFirstOnlyWithLittleAppetite() {
        let a = TodayIdeas.Own(id: "food:A", name: "A", kcal: 100, protein: 5)
        let b = TodayIdeas.Own(id: "dish:B", name: "B", kcal: 200, protein: 10)
        let c = TodayIdeas.Own(id: "food:C", name: "C", kcal: 300, protein: 15)
        let tolerable: Set<String> = ["food:C"]
        XCTAssertEqual(OwnLibrary.ordered([a, b, c], tolerable: tolerable, tolerableFirst: true).map(\.id),
                       ["food:C", "food:A", "dish:B"])
        XCTAssertEqual(OwnLibrary.ordered([a, b, c], tolerable: tolerable, tolerableFirst: false).map(\.id),
                       ["food:A", "dish:B", "food:C"])
        XCTAssertTrue(ProtectionGate.tolerableFirst(GateState(littleAppetite: true)))
        XCTAssertFalse(ProtectionGate.tolerableFirst(GateState(protection: true, littleAppetite: true)))
        XCTAssertEqual(OwnLibrary.Filter.from(anchor: "dishes"), .dishes)
        XCTAssertEqual(OwnLibrary.Filter.from(anchor: "unknown"), .foods)
    }

    @MainActor
    func testShareFileHoldsValuesOnlyWhenIncluded() throws {
        let made = try ModelContainer(for: OwnDish.self, OwnFood.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let food = OwnFood(name: "Skyr", brand: "Hof", per100: Nutrients(kcal: 63, protein: 11, carbs: 4, fat: 0.2),
                           servingGrams: 150)
        made.mainContext.insert(food)
        let plain = OwnShareFile.food(food, includeValues: false)
        XCTAssertNil(plain.kcal100)
        XCTAssertFalse(plain.includesValues)
        XCTAssertEqual(plain.servingGrams, 150)
        let full = OwnShareFile.food(food, includeValues: true)
        XCTAssertEqual(full.kcal100, 63)
        XCTAssertGreaterThan(full.previewLines.count, plain.previewLines.count)

        let item = MealItem(name: "Hafer", grams: 80, kcal: 300, protein: 10, carbs: 50, fat: 5)
        let dish = OwnDish(name: "Brei", portions: 2, items: [item])
        made.mainContext.insert(dish)
        let dishPlain = OwnShareFile.dish(dish, includeValues: false)
        XCTAssertNil(dishPlain.ingredients?.first?.kcal)
        XCTAssertEqual(dishPlain.ingredients?.first?.grams, 80)
        let decoded = try JSONDecoder().decode(OwnShareFile.self, from: dishPlain.encoded())
        XCTAssertEqual(decoded, dishPlain)
        for line in dishPlain.previewLines { XCTAssertFalse(line.hasPrefix("own4."), line) }

        XCTAssertEqual(OwnShareFile.fileName("Brei/Hafer"), "Brei-Hafer.gainplate.json")
        XCTAssertEqual(OwnShareFile.fileName("  "), "Kalorama.gainplate.json", "GP-0355 (A1): Anzeigename „Kalorama“")
        XCTAssertTrue(OwnShareFile.includesValuesByDefault(.normal))
        XCTAssertFalse(OwnShareFile.includesValuesByDefault(.protectionCase))
        withExtendedLifetime(made) {}
    }
}
