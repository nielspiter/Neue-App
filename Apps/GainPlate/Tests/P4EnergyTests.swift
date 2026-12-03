import XCTest
import HealthKit
import PhotoCore
@testable import GainPlate

/// Paket P4 (Restliste Nr. 19, 20, 22, 24): Bewegung mit MET-Schätzung, Trainings und Ernährung aus Apple Health
/// ohne doppelt zu zählen, Übertrag nicht gegessener kcal mit Deckel und Schutzregeln.
final class P4EnergyTests: XCTestCase {
    private var suites: [String] = []
    private var standardKeysTouched = false

    override func tearDown() {
        suites.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        if standardKeysTouched { RolloverSettings.allKeys.forEach { UserDefaults.standard.removeObject(forKey: $0) } }
        super.tearDown()
    }

    private func defaults() -> UserDefaults {
        let suite = "p4-test-\(UUID().uuidString)"
        suites.append(suite)
        return UserDefaults(suiteName: suite)!
    }

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func plan(goal: String = "gain", ed: String = "no") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        let answers = OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": "70",
            "target": goal == "lose" ? "65" : "76", "edHistory": ed
        ])
        var p = GainPlan.make(from: answers)
        p.startDate = Date(timeIntervalSince1970: 1_700_000_000)
        return p
    }

    // MARK: Nr. 19 Bewegung: MET-Rechnung

    func testMetKcalUsesMetTimesWeightTimesHours() {
        // 3,5 MET × 70 kg × 1 h = 245 kcal.
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 60, weightKg: 70), 245)
        // 9,8 MET × 70 kg × 0,5 h = 343 → auf 5 gerundet 345.
        XCTAssertEqual(ExerciseMET.kcal(kind: .running, intensity: .moderate, minutes: 30, weightKg: 70), 345)
        // Schwerer Körper, mehr Verbrauch; stärkere Stufe, mehr Verbrauch.
        XCTAssertGreaterThan(ExerciseMET.kcal(kind: .cycling, intensity: .moderate, minutes: 45, weightKg: 90),
                             ExerciseMET.kcal(kind: .cycling, intensity: .moderate, minutes: 45, weightKg: 60))
        for kind in ExerciseKind.allCases {
            XCTAssertLessThan(ExerciseMET.value(kind, .light), ExerciseMET.value(kind, .moderate), kind.rawValue)
            XCTAssertLessThan(ExerciseMET.value(kind, .moderate), ExerciseMET.value(kind, .vigorous), kind.rawValue)
            XCTAssertGreaterThan(ExerciseMET.value(kind, .light), 1, "Jede Bewegung liegt über Ruhe (1 MET)")
        }
        XCTAssertTrue(ExerciseMET.sourceName.contains("Compendium"))
    }

    func testMetKcalGuardsAgainstTyposAndMissingWeight() {
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 0, weightKg: 70), 0)
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: -10, weightKg: 70), 0)
        // 600 statt 60 Minuten: höchstens 4 Stunden gerechnet.
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 600, weightKg: 70),
                       ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: ExerciseMET.maxMinutes, weightKg: 70))
        // Ohne Gewicht: Ersatzwert 70 kg.
        XCTAssertEqual(ExerciseMET.kcal(kind: .walking, intensity: .moderate, minutes: 60, weightKg: 0), 245)
    }

    func testExerciseNeverChangesTheTargetAndIsCalmInProtection() {
        XCTAssertFalse(ExerciseRules.changesDailyTarget)
        let p = plan()
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let before = p.kcalTarget(on: day)
        _ = ExerciseEntry(date: day, kind: .running, minutes: 60, intensity: .vigorous, kcal: 800)
        XCTAssertEqual(p.kcalTarget(on: day), before, "Eingetragene Bewegung ändert das Tagesziel nicht")

        XCTAssertTrue(ExerciseRules.showsSection(.normal))
        XCTAssertTrue(ExerciseRules.showsKcal(.normal))
        XCTAssertFalse(ExerciseRules.showsSection(.protectionCase), "Kein Bereich Bewegung im Schutzfall")
        XCTAssertFalse(ExerciseRules.showsKcal(.protectionCase))
        XCTAssertTrue(ExerciseRules.showsSection(.fewNumbersOnly))
        XCTAssertFalse(ExerciseRules.showsKcal(.fewNumbersOnly), "Zahlenarm: keine kcal")
        XCTAssertFalse(ExerciseRules.importsWorkouts(stored: true, protection: true))
        XCTAssertTrue(ExerciseRules.importsWorkouts(stored: true, protection: false))
        XCTAssertFalse(ExerciseRules.importsWorkouts(stored: false, protection: false))
    }

    func testExerciseTextsNeverTalkAboutEarnedFood() {
        for key in ["p4.ex.footer", "p4.ex.footer.noNumbers", "p4.ex.estimate.note", "p4.health.readWorkouts.d"] {
            let text = T(key).lowercased()
            XCTAssertFalse(text.hasPrefix("p4."), "Text fehlt: \(key)")
            for word in ["verdient", "earned", "darfst mehr", "eat more", "iss mehr", "zusätzlich essen"] {
                XCTAssertFalse(text.contains(word), "\(key) enthält „\(word)“")
            }
        }
    }

    func testDayTotalsOfExercise() {
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let entries = [
            ExerciseEntry(date: day, kind: .walking, minutes: 30, intensity: .moderate, kcal: 120),
            ExerciseEntry(date: day.addingTimeInterval(3_600), kind: .strength, minutes: 45, intensity: .vigorous, kcal: 300),
            ExerciseEntry(date: day.addingTimeInterval(3 * 86_400), kind: .yoga, minutes: 20, intensity: .light, kcal: 50)
        ]
        let today = ExerciseRules.entries(entries, on: day)
        XCTAssertEqual(today.count, 2)
        XCTAssertEqual(ExerciseRules.totals(today).minutes, 75)
        XCTAssertEqual(ExerciseRules.totals(today).kcal, 420)
    }

    // MARK: Nr. 22 Übertrag

    private func previous(eaten: Double, target: Double = 2_500, entries: Int = 4, mark: Bool? = nil,
                          fasting: Bool = false) -> Rollover.PreviousDay {
        Rollover.PreviousDay(eaten: eaten, entries: entries, baseTarget: target, completeMark: mark, fastingOrNothing: fasting)
    }

    func testRolloverIsCappedAndOnlyAddsWhatWasNotEaten() {
        let p = plan()
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_400), plan: p, enabled: true), 100)
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_345), plan: p, enabled: true), 150, "Auf 10 abgerundet")
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 1_800), plan: p, enabled: true), Rollover.cap)
        XCTAssertEqual(Rollover.cap, 200)
        // Über dem Ziel: nichts, und nie ein Abzug.
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 3_200), plan: p, enabled: true), 0)
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_500), plan: p, enabled: true), 0)
        // Ab Werk aus.
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_000), plan: p, enabled: false), 0)
        XCTAssertFalse(defaults().bool(forKey: RolloverSettings.enabledKey))
    }

    func testRolloverNeedsAUsableDay() {
        let p = plan()
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 0, entries: 0), plan: p, enabled: true), 0, "Ohne Einträge unbekannt")
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_000, mark: false), plan: p, enabled: true), 0, "Unvollständig")
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_400, fasting: true), plan: p, enabled: true), 0, "Fastentag")
        // Unter der Hälfte nur, wenn als vollständig bestätigt.
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 1_000), plan: p, enabled: true), 0)
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 1_000, mark: true), plan: p, enabled: true), Rollover.cap)
    }

    func testRolloverNeverInProtectionOrWhileLosing() {
        var protected = plan()
        protected.edCaution = true
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_000), plan: protected, enabled: true), 0)
        var lowBMI = plan()
        lowBMI.lowBMI = true
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_000), plan: lowBMI, enabled: true), 0)
        var losing = plan()
        losing.currentPhase = .lose
        XCTAssertTrue(losing.isLosing)
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_000), plan: losing, enabled: true), 0)
        XCTAssertEqual(Rollover.amount(previous: previous(eaten: 2_000), plan: nil, enabled: true), 0)

        // Auch ein schon gespeicherter Übertrag wirkt dann nicht.
        let d = defaults()
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        d.set([DayCompleteness.dayKey(day): 150.0], forKey: RolloverSettings.amountsKey)
        XCTAssertEqual(Rollover.extra(on: day, plan: plan(), defaults: d), 150)
        XCTAssertEqual(Rollover.extra(on: day, plan: protected, defaults: d), 0)
        XCTAssertEqual(Rollover.extra(on: day, plan: losing, defaults: d), 0)
    }

    func testRolloverNeverLowersTheTargetOrGoesBelowTheFloor() {
        let p = plan()
        let floor = KcalFloor.kcal(plan: p, currentKg: 70)
        for extra in [-500.0, -1, 0, 50, 200, 900, .nan, .infinity] {
            let applied = Rollover.applied(base: p.kcalTarget, extra: extra)
            XCTAssertGreaterThanOrEqual(applied, p.kcalTarget, "Nie unter dem Grundziel (\(extra))")
            XCTAssertLessThanOrEqual(applied, p.kcalTarget + Rollover.cap)
            XCTAssertGreaterThanOrEqual(applied, min(p.kcalTarget, floor))
        }
    }

    func testRolloverReachesTheDailyTargetButDoesNotChain() {
        standardKeysTouched = true
        var p = plan()
        let day = Date(timeIntervalSince1970: 1_900_000_000)
        let base = p.baseTargets(on: day).kcal
        XCTAssertEqual(p.kcalTarget(on: day), base, "Ohne gespeicherten Übertrag wie bisher")
        UserDefaults.standard.set([DayCompleteness.dayKey(day): 150.0], forKey: RolloverSettings.amountsKey)
        XCTAssertEqual(p.kcalTarget(on: day), base + 150)
        XCTAssertEqual(p.targets(on: day).carbs, p.baseTargets(on: day).carbs + 38, accuracy: 1)
        XCTAssertEqual(p.baseTargets(on: day).kcal, base, "Grundziel bleibt ohne Übertrag (kein Übertrag vom Übertrag)")
        p.currentPhase = .lose
        XCTAssertEqual(p.kcalTarget(on: day), p.baseTargets(on: day).kcal, "Beim Abnehmen kein Übertrag")
    }

    func testRolloverRefreshStoresTodayFromYesterday() {
        let d = defaults()
        let cal = calendar
        let p = plan()
        let now = cal.date(from: DateComponents(year: 2027, month: 3, day: 10, hour: 9))!
        let yesterdayNoon = cal.date(from: DateComponents(year: 2027, month: 3, day: 9, hour: 12))!
        let base = p.baseTargets(on: yesterdayNoon, calendar: cal).kcal
        let meals = [
            Meal(date: yesterdayNoon, name: "A", kcal: base - 400 - 80, protein: 50),
            Meal(date: yesterdayNoon.addingTimeInterval(3_600), name: "B", kcal: 400, protein: 20)
        ]
        // Aus: nichts gespeichert.
        Rollover.refresh(meals: meals, plan: p, defaults: d, now: now, calendar: cal)
        XCTAssertEqual(Rollover.extra(on: now, plan: p, defaults: d, calendar: cal), 0)
        // An: 80 kcal übrig → 80.
        d.set(true, forKey: RolloverSettings.enabledKey)
        Rollover.refresh(meals: meals, plan: p, defaults: d, now: now, calendar: cal)
        XCTAssertEqual(Rollover.extra(on: now, plan: p, defaults: d, calendar: cal), 80)
        // Wieder aus: der heutige Übertrag fällt weg.
        d.set(false, forKey: RolloverSettings.enabledKey)
        Rollover.refresh(meals: meals, plan: p, defaults: d, now: now, calendar: cal)
        XCTAssertEqual(Rollover.extra(on: now, plan: p, defaults: d, calendar: cal), 0)
        XCTAssertTrue(RolloverSettings.allKeys.allSatisfy { $0.hasPrefix(BackupSettings.prefix) }, "Kommt mit der Sicherung")
    }

    // MARK: Nr. 24 Ernährung aus Health, ohne doppelt zu zählen

    func testNutritionTotalsSkipOwnWritesAndOwnSyncIDs() {
        let cal = calendar
        let day = cal.date(from: DateComponents(year: 2027, month: 3, day: 9, hour: 8))!
        let samples: [HealthImport.NutritionSample] = [
            .init(date: day, index: 0, value: 600, syncID: nil, fromThisApp: false),
            .init(date: day.addingTimeInterval(3_600 * 4), index: 0, value: 900, syncID: "other.app.1", fromThisApp: false),
            .init(date: day, index: 1, value: 40, syncID: nil, fromThisApp: false),
            // Von GainPlate selbst geschrieben: nie zurücklesen.
            .init(date: day, index: 0, value: 2_100, syncID: "gainplate.day.2027-03-09.HKQuantityTypeIdentifierDietaryEnergyConsumed", fromThisApp: false),
            .init(date: day, index: 0, value: 2_100, syncID: nil, fromThisApp: true),
            // Unsinn
            .init(date: day, index: 7, value: 100, syncID: nil, fromThisApp: false),
            .init(date: day, index: 2, value: -5, syncID: nil, fromThisApp: false)
        ]
        let totals = HealthImport.dayTotals(samples, calendar: cal)
        XCTAssertEqual(totals.count, 1)
        XCTAssertEqual(totals["2027-03-09"], [1_500, 40, 0, 0])
        // Ein Tag nur mit Eiweiß und ohne kcal wird nicht übernommen.
        let onlyProtein = HealthImport.dayTotals([.init(date: day, index: 1, value: 30, syncID: nil, fromThisApp: false)], calendar: cal)
        XCTAssertTrue(onlyProtein.isEmpty)
    }

    func testNutritionPlanRespectsOwnEntriesDeletionsAndEdits() {
        let health: [String: [Double]] = [
            "2027-03-07": [1_800, 90, 200, 60],
            "2027-03-08": [2_000, 100, 220, 70],
            "2027-03-09": [2_200, 110, 240, 80],
            "2027-03-10": [900, 40, 100, 30],
            "2027-03-11": [1_200, 60, 120, 40]
        ]
        let p = HealthImport.plan(
            health: health,
            ownDays: ["2027-03-07"],                                  // eigene Einträge gehen vor
            imported: ["2027-03-09": "2100|110|240|80",               // steht da, vom Nutzer angepasst
                       "2027-03-10": "800|35|90|25"],                 // steht da, unverändert seit der Übernahme
            last: ["2027-03-08": "2000|100|220|70",                   // vom Nutzer gelöscht, Health gleich
                   "2027-03-09": "2200|110|240|80",
                   "2027-03-10": "800|35|90|25"])
        XCTAssertNil(p.create["2027-03-07"], "Tag mit eigenen Einträgen: nichts übernehmen")
        XCTAssertNil(p.create["2027-03-08"], "Gelöschter Tag kommt nicht wieder")
        XCTAssertNil(p.update["2027-03-09"], "Vom Nutzer geänderte Summe wird nicht überschrieben")
        XCTAssertEqual(p.update["2027-03-10"], [900, 40, 100, 30], "Unveränderte Summe folgt Health")
        XCTAssertEqual(p.create["2027-03-11"], [1_200, 60, 120, 40], "Neuer Tag")
        XCTAssertEqual(p.create.count + p.update.count, 2)
    }

    @MainActor
    func testImportedSummaryIsMarkedAndNeverWrittenBack() {
        let cal = calendar
        let day = cal.date(from: DateComponents(year: 2027, month: 3, day: 9))!
        let meal = HealthImportSync.makeSummary(day: day, key: "2027-03-09", values: [1_500, 80, 150, 50], calendar: cal)
        XCTAssertTrue(meal.isDaySummary, "Steht als Tag als Summe: weitere Einträge addieren sich nie dazu")
        XCTAssertTrue(HealthImport.isImportedNutrition(meal))
        XCTAssertEqual(meal.kcal, 1_500)
        XCTAssertEqual(DayConflict.check(dayMeals: [meal]), .daySummary)
        let own = Meal(date: day, name: "Eigen", kcal: 500, protein: 20)
        XCTAssertFalse(HealthImport.isImportedNutrition(own))
        // Rückschreiben nach Health nimmt nur eigene Einträge (gleicher Filter wie in `HealthSync.run`).
        let rows = [meal, own].filter { !HealthImport.isImportedNutrition($0) }
            .map { (date: $0.date, kcal: $0.kcal, protein: $0.protein, carbs: $0.carbs, fat: $0.fat) }
        let written = HealthMerge.dayTotals(meals: rows, since: day.addingTimeInterval(-86_400), calendar: cal)
        XCTAssertEqual(written["2027-03-09"]?.first, 500)
        XCTAssertTrue(HealthImportSettings.allKeys.allSatisfy { HealthSettings.allKeys.contains($0) }, "Alle Daten löschen nimmt sie mit")
    }

    // MARK: Nr. 20 Trainings aus Health

    func testWorkoutsAreImportedOnceAndNeverFromThisApp() {
        let t = Date(timeIntervalSince1970: 1_800_000_000)
        let workouts: [HealthImport.Workout] = [
            .init(id: "A", start: t, minutes: 30, kind: .running, kcal: 310, fromThisApp: false),
            .init(id: "A", start: t, minutes: 30, kind: .running, kcal: 310, fromThisApp: false),
            .init(id: "B", start: t.addingTimeInterval(60), minutes: 45, kind: .strength, kcal: nil, fromThisApp: false),
            .init(id: "C", start: t, minutes: 20, kind: .walking, kcal: 80, fromThisApp: true),
            .init(id: "D", start: t, minutes: 0, kind: .yoga, kcal: nil, fromThisApp: false),
            .init(id: "E", start: t, minutes: 25, kind: .cycling, kcal: 200, fromThisApp: false)
        ]
        let picked = HealthImport.workoutsToImport(workouts, known: ["E"])
        XCTAssertEqual(picked.map(\.id), ["A", "B"])
        XCTAssertEqual(HealthImport.workoutKcal(picked[0], weightKg: 70), 310)
        XCTAssertEqual(HealthImport.workoutKcal(picked[1], weightKg: 70),
                       ExerciseMET.kcal(kind: .strength, intensity: .moderate, minutes: 45, weightKg: 70))
        XCTAssertEqual(HealthImport.kind(.running), .running)
        XCTAssertEqual(HealthImport.kind(.traditionalStrengthTraining), .strength)
        XCTAssertEqual(HealthImport.kind(.highIntensityIntervalTraining), .workout)
        XCTAssertEqual(HealthImport.kind(.archery), .other)
    }
}
