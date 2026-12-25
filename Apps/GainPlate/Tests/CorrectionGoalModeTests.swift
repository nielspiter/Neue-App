import XCTest
import PhotoCore
@testable import GainPlate

/// Pflichtpunkte G-24 bis G-30 dieser Welle: Strichcode zuerst bei eigenen Lebensmitteln, unbekannter Code, Menge
/// nachträglich ändern (alle Werte), Portion bestätigen, mehrere Einträge verschieben, Tag und Uhrzeit, Ziel sperren,
/// Halten, Zuschlag und Umverteilung nie zugleich, Nährwerte „nicht bekannt“, „0“ und „kein Richtwert“.
final class CorrectionGoalModeTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func at(_ day: Int, _ hour: Int, _ minute: Int = 0) throws -> Date {
        try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute)))
    }

    private func plan(ed: String = "no", weight: String = "66") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "182",
            "weight": weight, "target": "74", "edHistory": ed
        ]), now: Date(timeIntervalSince1970: 0))
    }

    private func packageMeal(grams: Double = 150, date: Date = .now) -> Meal {
        let item = MealItem(name: "Skyr", grams: grams, kcal: 99, protein: 16.5, carbs: 6, fat: 0.3,
                            micros: ["calcium": 225, "salt": 0])
        let meal = Meal(date: date, name: "Skyr (150 g)", kcal: 99, protein: 16.5, carbs: 6, fat: 0.3, confidence: "high",
                        items: [item], origin: .package)
        meal.micros = ["calcium": 225, "salt": 0]
        return meal
    }

    // MARK: G-25/G-26 Strichcode

    func testOwnBarcodeIsFoundFirstAndNormalized() {
        XCTAssertEqual(OwnFoodBarcode.normalized(" 4006-381 333931 "), "4006381333931")
        XCTAssertTrue(OwnFoodBarcode.same("012345678905", "0012345678905"), "UPC-A gleich EAN-13 mit 0 davor")
        XCTAssertFalse(OwnFoodBarcode.same("", ""))
        XCTAssertEqual(BarcodeOutcome.first(code: "4006381333931", ownBarcodes: ["", "4006381333931"]), .ownFood(index: 1))
        XCTAssertEqual(BarcodeOutcome.first(code: "4006381333931", ownBarcodes: [""]), .lookUp)
        XCTAssertEqual(BarcodeOutcome.first(code: "12", ownBarcodes: []), .invalid)
    }

    func testUnknownCodeBecomesDraftWithCodeAndLabelValues() {
        let plain = BarcodeOutcome.newFoodDraft(code: "4006 381333931")
        XCTAssertEqual(plain.barcode, "4006381333931")
        XCTAssertEqual(plain.per100, .zero)
        let label = NutritionLabel.Values(kcal: 410, protein: 30, carbs: 38, fat: 14)
        let read = BarcodeOutcome.newFoodDraft(code: "4006381333931", label: label)
        XCTAssertEqual(read.per100.kcal, 410)
        XCTAssertEqual(read.source, "label")
        XCTAssertEqual(read.barcode, "4006381333931")
    }

    func testOwnFoodKeepsBarcodeAndPortionName() {
        let food = OwnFood(name: "Riegel", per100: Nutrients(kcal: 400, protein: 30, carbs: 40, fat: 12),
                           servingGrams: 45, servingName: "1 Riegel", barcode: "40-06381333931")
        XCTAssertEqual(food.barcode, "4006381333931")
        XCTAssertEqual(food.draft.barcode, "4006381333931")
        XCTAssertEqual(food.defaultGrams, 45, "die gemerkte Portion ist der Vorschlag")
        XCTAssertEqual(food.servingName, "1 Riegel")
    }

    // MARK: G-26 Menge nachträglich

    func testChangingAmountRecomputesEverythingIncludingMicros() throws {
        let meal = packageMeal()
        XCTAssertEqual(meal.amountGrams, 150)
        meal.setAmount(grams: 300)
        XCTAssertEqual(meal.kcal, 198, accuracy: 0.01)
        XCTAssertEqual(meal.protein, 33, accuracy: 0.01)
        XCTAssertEqual(meal.carbs, 12, accuracy: 0.01)
        XCTAssertEqual(meal.micros["calcium"] ?? 0, 450, accuracy: 0.01)
        XCTAssertEqual(meal.micros["salt"], 0, "0 bleibt bekannt und 0")
        XCTAssertEqual(meal.items.first?.grams, 300)
        XCTAssertEqual(meal.items.first?.micros?["calcium"] ?? 0, 450, accuracy: 0.01)
        XCTAssertEqual(meal.name, "Skyr (300 g)")
    }

    func testScalingEstimateKeepsRangeAndUnknownMicros() {
        let meal = Meal(name: "Teller", kcal: 700, protein: 40, confidence: "medium",
                        items: [MealItem(name: "Reis", grams: 200, kcal: 700, protein: 40, carbs: 0, fat: 0)],
                        origin: .photo, kcalLow: 560, kcalHigh: 940, proteinLow: 30, proteinHigh: 50)
        meal.setAmount(grams: 100)
        XCTAssertEqual(meal.kcalLow, 280)
        XCTAssertEqual(meal.kcalHigh, 470)
        XCTAssertTrue(meal.isEstimate)
        XCTAssertNil(meal.microsData, "unbekannt bleibt unbekannt, nie 0")
    }

    func testAmountChangeRules() {
        XCTAssertNil(AmountChange.factor(from: 100, to: 100))
        XCTAssertNil(AmountChange.factor(from: 0, to: 100))
        XCTAssertEqual(AmountChange.factor(from: 100, to: 150), 1.5)
        XCTAssertEqual(AmountChange.renamed("Cola (330 ml)", amount: 500), "Cola (500 ml)")
        XCTAssertEqual(AmountChange.renamed("Nudeln mit Soße", amount: 200), "Nudeln mit Soße")
    }

    func testEntryForEarlierDiaryDay() throws {
        let now = try at(30, 14, 20)
        let earlier = try at(28, 0)
        let date = LogEntryDay.date(on: earlier, now: now, calendar: cal)
        XCTAssertTrue(cal.isDate(date, inSameDayAs: earlier))
        XCTAssertEqual(cal.component(.hour, from: date), 14)
        XCTAssertEqual(LogEntryDay.date(on: now, now: now, calendar: cal), now)
    }

    // MARK: Fassung 2 G-24 Portion bestätigen

    func testPortionConfirmScalesAllValues() {
        let values = MealValues(packageMeal())
        let full = PortionConfirm.meal(values, factor: 1, at: .now)
        XCTAssertEqual(full.kcal, 99)
        let half = PortionConfirm.meal(values, factor: 0.5, at: .now)
        XCTAssertEqual(half.kcal, 49.5, accuracy: 0.01)
        XCTAssertEqual(half.micros["calcium"] ?? 0, 112.5, accuracy: 0.01)
        XCTAssertEqual(half.name, "Skyr (75 g)")
        XCTAssertEqual(half.origin, .package)
    }

    // MARK: G-27 Verschieben, Tag und Uhrzeit

    func testMoveManyKeepsTimesAndNeverLandsInFuture() throws {
        let a = Meal(date: try at(29, 8), name: "Brot", kcal: 300, protein: 10)
        let b = Meal(date: try at(29, 13), name: "Nudeln", kcal: 700, protein: 25)
        let summary = Meal(date: try at(29, 20), name: "Summe", kcal: 2000, protein: 80)
        summary.isDaySummary = true
        let now = try at(30, 10)
        let moved = DiaryMoveMany.move([b, a, summary], onto: try at(27, 0), mode: .keep, start: now, now: now, calendar: cal)
        XCTAssertEqual(moved, 2)
        XCTAssertEqual(a.date, try at(27, 8))
        XCTAssertEqual(b.date, try at(27, 13))
        XCTAssertEqual(summary.date, try at(29, 20), "Tagessummen bleiben an ihrem Tag")
        // Auf heute: was nach jetzt läge, kommt auf jetzt.
        DiaryMoveMany.move([a, b], onto: now, mode: .keep, start: now, now: now, calendar: cal)
        XCTAssertEqual(a.date, try at(30, 8))
        XCTAssertEqual(b.date, now)
        // Ab einer Uhrzeit mit gleichen Abständen.
        let targets = DiaryMoveMany.targets(for: [try at(29, 8), try at(29, 13)], onto: try at(26, 0), mode: .start,
                                            start: try at(1, 9), now: now, calendar: cal)
        XCTAssertEqual(targets, [try at(26, 9), try at(26, 14)])
    }

    func testDayAndTimeEditSeparately() throws {
        let now = try at(30, 10)
        let date = try at(29, 19, 30)
        XCTAssertEqual(MealTimeEdit.setting(day: try at(25, 0), keepingTimeOf: date, now: now, calendar: cal), try at(25, 19, 30))
        XCTAssertEqual(MealTimeEdit.setting(time: try at(1, 8, 15), keepingDayOf: date, now: now, calendar: cal), try at(29, 8, 15))
        XCTAssertEqual(MealTimeEdit.setting(day: now, keepingTimeOf: date, now: now, calendar: cal), now, "nie in die Zukunft")
    }

    // MARK: G-29 Sperre, Halten, Zuschlag

    private func check(_ plan: GainPlan, kg: (Int) -> Double = { _ in 66 }) -> WeeklyCheck? {
        let now = Date()
        let entries = stride(from: 21, through: 0, by: -7).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: kg(d))
        }
        let mealDates = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, now: now)
    }

    func testLockedGoalNeverChangesByCheck() throws {
        let p = plan()
        XCTAssertEqual(check(p)?.kind, .raise)
        let locked = GoalModes.setLocked(true, p)
        XCTAssertTrue(locked.isGoalLocked)
        let c = try XCTUnwrap(check(locked))
        XCTAssertEqual(c.kind, .locked)
        XCTAssertEqual(c.deltaKcal, 0)
        XCTAssertEqual(c.applied(to: locked), locked)
        // Auch ein alter Vorschlag ändert ein gesperrtes Ziel nicht.
        let suggestion = try XCTUnwrap(check(p))
        XCTAssertEqual(suggestion.applied(to: locked), locked)
        XCTAssertFalse(GoalModes.setLocked(false, locked).isGoalLocked)
        XCTAssertEqual(GoalHistory.kind(old: p, new: locked), .lock)
        // Schutz geht vor.
        XCTAssertEqual(check(GoalModes.setLocked(true, plan(ed: "yes")))?.kind, .protected)
    }

    func testMaintainSetsExpenditureAndCheckAimsAtStableWeight() throws {
        let p = plan()
        let maintenance = GoalModes.maintenanceKcal(plan: p, currentKg: 66, expenditureMid: 2700)
        XCTAssertEqual(maintenance, 2700)
        let held = GoalModes.startMaintaining(p, maintenanceKcal: maintenance)
        XCTAssertTrue(held.isMaintaining)
        XCTAssertEqual(held.kcalTarget, 2700)
        XCTAssertEqual(held.proteinTarget, p.proteinTarget)
        XCTAssertEqual(held.checkedPacePerWeek, 0)
        XCTAssertEqual(GoalHistory.kind(old: p, new: held), .phase)
        // Gewicht stabil: beim Halten passt es, kein Vorschlag mehr nach oben.
        XCTAssertEqual(check(held)?.kind, .keep)
        // Gewicht steigt beim Halten: Vorschlag nach unten (stabil halten).
        let rising = try XCTUnwrap(check(held) { d in 66 + Double(21 - d) / 7 * 0.4 })
        XCTAssertEqual(rising.kind, .lower)
        XCTAssertEqual(rising.plannedPerWeek, 0)
        // Zurück: das alte Grundziel.
        let back = GoalModes.resumeGaining(held)
        XCTAssertFalse(back.isMaintaining)
        XCTAssertEqual(back.kcalTarget, p.kcalTarget)
        XCTAssertEqual(back.carbsTarget, p.carbsTarget)
        // Hat sich der Erhalt verschoben, bleibt der Überschuss gleich.
        var drifted = held
        drifted.kcalTarget = 2800
        let back2 = GoalModes.resumeGaining(drifted)
        XCTAssertEqual(back2.kcalTarget, 2800 + (p.kcalTarget - 2700))
        // Formel ohne Verbrauch, auf 10 gerundet.
        XCTAssertEqual(GoalModes.maintenanceKcal(plan: p, currentKg: 66).truncatingRemainder(dividingBy: 10), 0)
    }

    func testMaintainNotOfferedInProtectionCase() {
        let p = plan(ed: "yes")
        XCTAssertFalse(Protection.allowsMaintainPhase(plan: p))
        XCTAssertEqual(GoalModes.startMaintaining(p, maintenanceKcal: 2000), p)
    }

    func testGoalChangeWhileMaintainingKeepsKcal() {
        let held = GoalModes.startMaintaining(plan(), maintenanceKcal: 2700)
        let preview = GoalChange.preview(plan: held, targetWeight: held.targetWeight, pace: 0.5, currentKg: 66)
        XCTAssertEqual(preview.deltaKcal, 0)
    }

    /// Entscheidung 30.11.2026 (4): Der Trainingstag ist nur ein Zuschlag oben drauf. Eine selbst gewählte
    /// Wochenverteilung bleibt daneben bestehen; keins schaltet das andere aus.
    func testTrainingExtraIsOnTopAndIndependentOfWeekShift() throws {
        var p = plan()
        p.trainingWeekdays = [2, 4]
        p.trainingExtraKcal = 250
        XCTAssertTrue(TrainingBudget.extraActive(p))
        // Wochenverteilung an: Zuschlag bleibt.
        let shifted: GainPlan = TrainingBudget.settingShift(WeekBudget.zero(), on: p)
        XCTAssertTrue(TrainingBudget.extraActive(shifted))
        XCTAssertTrue(TrainingBudget.shiftActive(shifted))
        // Zuschlag ändern: Wochenverteilung bleibt.
        let extra: GainPlan = TrainingBudget.settingExtra(200, on: shifted)
        XCTAssertNotNil(extra.weekShift)
        XCTAssertEqual(extra.trainingExtraKcal, 200)
        // Trainingstage ändern: Wochenverteilung bleibt.
        let days: GainPlan = TrainingBudget.settingWeekdays([6, 2], on: extra)
        XCTAssertEqual(days.trainingWeekdays, [2, 6])
        XCTAssertNotNil(days.weekShift)
        // Keine Vorlage „Training“ mehr: Vorlagen sind nur Wochenende und gleichmäßig.
        XCTAssertEqual(Set(WeekBudget.presets), [.weekend, .even])
    }

    func testTrainingDayNeverReducesOtherDaysWhenGaining() throws {
        var p = plan()
        p.trainingWeekdays = [2, 4, 6]
        p.trainingExtraKcal = 300
        for offset in 0..<7 {
            let date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: offset, to: .now))
            XCTAssertGreaterThanOrEqual(p.kcalTarget(on: date), p.kcalTarget)
        }
        // Training verteilt die Woche nie um: ohne eigene Wochenverteilung keine Verschiebung.
        XCTAssertNil(p.weekShift)
        let held = GoalModes.startMaintaining(p, maintenanceKcal: 2700)
        XCTAssertNil(held.weekShift)
    }

    // MARK: G-30 Nährwerte sichern und summieren

    func testUndoAndPlateKeepMicros() {
        let meal = packageMeal()
        XCTAssertEqual(MealSnapshot(meal).makeMeal().micros, meal.micros, "Rückgängig bringt weitere Nährwerte zurück")
        var item = PlateItem(meal: meal)
        item.factor = 2
        XCTAssertEqual(item.meal(date: .now).micros["calcium"] ?? 0, 450, accuracy: 0.01)
        let photo = PlateItem(meal: Meal(name: "Foto", kcal: 500, protein: 20, origin: .photo))
        XCTAssertTrue(Plate.combined([item, photo], name: "Teller", date: .now).micros.isEmpty,
                      "ein Teil ohne Angabe macht die Summe unbekannt")
        XCTAssertEqual(Plate.combined([item], name: "Teller", date: .now).micros["calcium"] ?? 0, 450, accuracy: 0.01)
        XCTAssertEqual(MealItem(name: "x", grams: 100, kcal: 1, protein: 1, carbs: 1, fat: 1, micros: ["iron": 2])
                        .scaled(by: 0.5).micros?["iron"], 1)
    }

    func testUnknownZeroAndNoTargetAreDistinct() {
        let entries = [NutrientEntry(date: .now, name: "Skyr", kcal: 99, micros: ["salt": 0, "calcium": 225]),
                       NutrientEntry(date: .now, name: "Foto", kcal: 600)]
        XCTAssertEqual(NutrientValueState.make(NutrientMath.total("salt", entries: entries)), .zero)
        XCTAssertEqual(NutrientValueState.make(NutrientMath.total("iron", entries: entries)), .unknown)
        XCTAssertEqual(NutrientValueState.make(NutrientMath.total("calcium", entries: entries)), .value(225))
        XCTAssertEqual(NutrientDisplay.valueText(NutrientMath.total("iron", entries: entries), unit: .mg), T("g30.unknown"))
        XCTAssertNotEqual(NutrientDisplay.valueText(NutrientMath.total("salt", entries: entries), unit: .g), T("g30.unknown"))
        XCTAssertEqual(NutrientDisplay.targetText(nil, unit: .g, showsTargets: true), T("nutrx.target.none"))
        XCTAssertNil(NutrientDisplay.targetText(nil, unit: .g, showsTargets: false), "Schutzfall: keine Richtwert-Zeile")
        XCTAssertNotNil(NutrientDisplay.targetText(NutrientTarget(low: 30, high: nil), unit: .g, showsTargets: true))
        XCTAssertTrue(NutrientDisplay.unlistedKeys(entries).isEmpty, "jeder gespeicherte Wert wird irgendwo summiert")
        let allKeys = Dictionary(uniqueKeysWithValues: OpenFoodFacts.nutrientSpecs.map { ($0.key, 1.0) })
        XCTAssertTrue(NutrientDisplay.unlistedKeys([NutrientEntry(date: .now, name: "x", kcal: 1, micros: allKeys)]).isEmpty)
    }
}
