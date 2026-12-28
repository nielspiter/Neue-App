import XCTest
import SwiftData
import PhotoCore
import PhotoCoreShared
@testable import GainPlate

final class GainPlanTests: XCTestCase {
    private func answers(_ values: [String: String]) -> OnboardingAnswers {
        OnboardingAnswers(values: values)
    }

    func testTypicalMalePlan() {
        let year = Calendar.current.component(.year, from: .now) - 25
        let plan = GainPlan.make(from: answers([
            "goal": "muscle", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "65", "target": "72", "activity": "medium", "trainingDays": "4"
        ]))
        // Grundumsatz 10*65 + 6.25*180 - 5*25 + 5 = 1655; * 1.55 = 2565; + 300 = ~2870
        XCTAssertEqual(plan.kcalTarget, 2870, accuracy: 20)
        XCTAssertEqual(plan.proteinTarget, 117)
        XCTAssertEqual(plan.weeklyGainKg, 0.25)
        XCTAssertEqual(plan.weeksToGoal, 28)
        XCTAssertFalse(plan.lowBMI)
        XCTAssertFalse(plan.edCaution)
    }

    func testTargetBelowCurrentIsRaised() {
        let plan = GainPlan.make(from: answers(["weight": "70", "target": "60", "height": "175"]))
        XCTAssertEqual(plan.targetWeight, 73)
    }

    func testTargetCappedAtHealthyBMI() {
        let plan = GainPlan.make(from: answers(["weight": "60", "target": "120", "height": "170"]))
        XCTAssertLessThanOrEqual(GainPlan.bmi(weight: plan.targetWeight, heightCm: 170), 27.01)
    }

    func testLowBMIAndEDFlags() {
        let plan = GainPlan.make(from: answers(["weight": "45", "height": "175", "edHistory": "skip"]))
        XCTAssertTrue(plan.lowBMI)
        XCTAssertTrue(plan.edCaution)
    }

    func testMacrosAddUp() {
        let plan = GainPlan.make(from: answers(["weight": "70", "height": "178", "sex": "female"]))
        let protein: Double = plan.proteinTarget
        let carbs: Double = plan.carbsTarget
        let fat: Double = plan.fatTarget
        let kcalFromMacros = protein * 4 + carbs * 4 + fat * 9
        XCTAssertEqual(kcalFromMacros, plan.kcalTarget, accuracy: 15)
    }

    func testMealAnalysisDecodesProxyFormat() throws {
        let url = Bundle(for: Self.self).url(forResource: "DemoMeal", withExtension: "json")
            ?? Bundle.main.url(forResource: "DemoMeal", withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url))
        let analysis = try JSONDecoder().decode(MealAnalysis.self, from: data)
        XCTAssertTrue(analysis.isFood)
        XCTAssertEqual(analysis.items.count, 8)
        XCTAssertEqual(analysis.total.kcal, analysis.items.reduce(0) { $0 + $1.kcal }, accuracy: 1)
    }

    func testOlderAnswerWithoutNewFieldsStillDecodes() throws {
        let json = #"{"is_food":true,"meal_name":"Toast","items":[],"total":{"kcal":200,"protein_g":5,"carbs_g":30,"fat_g":5},"confidence":"high","gain_tip":"","note":""}"#
        let analysis = try JSONDecoder().decode(MealAnalysis.self, from: Data(json.utf8))
        XCTAssertFalse(analysis.mixedDish)
        XCTAssertEqual(analysis.hiddenFat, "possible")
    }

    func testRangeIsWiderWhenUnsureOrMixed() {
        let sure = MealEstimate.range(kcal: 700, confidence: .high, mixedDish: false)
        let unsure = MealEstimate.range(kcal: 700, confidence: .low, mixedDish: false)
        let mixed = MealEstimate.range(kcal: 700, confidence: .high, mixedDish: true)
        XCTAssertLessThan(sure.low, 700)
        XCTAssertGreaterThan(sure.high, 700)
        XCTAssertGreaterThan(unsure.high - unsure.low, sure.high - sure.low)
        XCTAssertGreaterThan(mixed.high - mixed.low, sure.high - sure.low)
        // Gemischt ist nie „hoch“: Spanne und Anzeige wie „mittel“.
        XCTAssertEqual(MealEstimate.shown(.high, mixedDish: true), .medium)
        XCTAssertEqual(MealEstimate.shown(.medium, mixedDish: true), .medium)
        XCTAssertEqual(MealEstimate.shown(.high, mixedDish: false), .high)
        // Abgestimmt am Teller-Satz: „mittel“ ×0,77 bis ×1,23, 750 kcal ergeben 580–920.
        let medium = MealEstimate.range(kcal: 750, confidence: .medium, mixedDish: false)
        XCTAssertEqual(medium.low, 580)
        XCTAssertEqual(medium.high, 920)
        // Freigaberegel G-15: „hoch“ und „mittel“ höchstens 1,6-fach, auch nach dem Runden und bei kleinen Portionen.
        for kcal in stride(from: 60.0, through: 1500, by: 37) {
            for c in [Confidence.high, .medium] {
                let r = MealEstimate.range(kcal: kcal, confidence: c, mixedDish: false)
                XCTAssertLessThanOrEqual(r.high / r.low, 1.6, "\(kcal) kcal \(c)")
                XCTAssertLessThanOrEqual(r.low, kcal); XCTAssertGreaterThanOrEqual(r.high, kcal * 0.99)
            }
        }
        for protein in stride(from: 4.0, through: 120, by: 3) {
            let r = MealEstimate.proteinRange(protein: protein, confidence: .medium, mixedDish: true)
            XCTAssertLessThanOrEqual(r.high / max(r.low, 1), 1.8, "\(protein) g")
        }
        // Auf 10 kcal gerundet: keine Scheingenauigkeit.
        XCTAssertEqual(sure.low.truncatingRemainder(dividingBy: 10), 0)
        XCTAssertEqual(sure.high.truncatingRemainder(dividingBy: 10), 0)
    }

    func testHiddenFatAddsOilCalories() {
        XCTAssertEqual(HiddenFat.none.extraKcal, 0)
        XCTAssertEqual(HiddenFat.little.extraKcal, 45)
        XCTAssertEqual(HiddenFat.lot.extraFat, 10)
    }

    func testFillUpSuggestionsFitTheGap() {
        let ideas = FillUpFood.suggestions(remainingKcal: 500, remainingProtein: 10, appetite: nil)
        XCTAssertFalse(ideas.isEmpty)
        XCTAssertLessThanOrEqual(ideas.count, 3)
        XCTAssertTrue(ideas.allSatisfy { $0.kcal <= 650 })
        XCTAssertTrue(FillUpFood.suggestions(remainingKcal: 40, remainingProtein: 0, appetite: nil).isEmpty)
        // Gleiche Lücke, gleiche Vorschläge.
        XCTAssertEqual(ideas, FillUpFood.suggestions(remainingKcal: 500, remainingProtein: 10, appetite: nil))
    }

    func testSmallAppetitePrefersEasyFoods() {
        let ideas = FillUpFood.suggestions(remainingKcal: 900, remainingProtein: 40, appetite: "hard")
        XCTAssertTrue(ideas.allSatisfy(\.easy))
    }

    func testPlanKeepsAppetiteAnswer() {
        let plan = GainPlan.make(from: answers(["weight": "60", "height": "175", "appetite": "hard"]))
        XCTAssertEqual(plan.appetite, "hard")
    }

    // MARK: Wochen-Abgleich

    /// `loggedDays`: so viele der letzten Tage (heute mitgezählt) stehen im Tagebuch; `nil` = jeder Tag.
    private func weekly(_ perWeek: Double, days: Int = 21, ed: Bool = false, lowBMI: Bool = false,
                        loggedDays: Int? = nil) -> (GainPlan, WeeklyCheck?) {
        let year = Calendar.current.component(.year, from: .now) - 25
        var values = ["goal": "gain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75"]
        if ed { values["edHistory"] = "yes" }
        if lowBMI { values["weight"] = "50"; values["target"] = "56" }
        let plan = GainPlan.make(from: answers(values))
        let now = Date()
        let entries = stride(from: days, through: 0, by: -7).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: 65 + perWeek * Double(days - d) / 7)
        }
        let mealDates = (0..<(loggedDays ?? days + 1)).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return (plan, WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, now: now))
    }

    func testWeeklyCheckNeedsTwoEntriesTenDaysApart() {
        XCTAssertNil(weekly(0.4, days: 7).1)
        XCTAssertNotNil(weekly(0.4, days: 14).1)
    }

    func testWeeklyCheckKeepsWhenOnPlan() {
        let (plan, check) = weekly(0.4)
        XCTAssertEqual(check?.kind, .keep)
        XCTAssertEqual(check?.newTarget, plan.kcalTarget)
    }

    func testWeeklyCheckRaisesWhenNotGaining() {
        let (plan, check) = weekly(0.0)
        XCTAssertEqual(check?.kind, .raise)
        // 0,4 kg zu wenig pro Woche wären 440 kcal am Tag, gedeckelt auf 250.
        XCTAssertEqual(check?.deltaKcal, 250)
        XCTAssertEqual(check?.newTarget, plan.kcalTarget + 250)
        let applied = check!.applied(to: plan)
        XCTAssertEqual(applied.kcalTarget, plan.kcalTarget + 250)
        XCTAssertEqual(applied.proteinTarget, plan.proteinTarget)
    }

    func testWeeklyCheckLowersButNeverWithEatingDisorderHistory() {
        XCTAssertEqual(weekly(1.0).1?.kind, .lower)
        // Essstörung ist ein Schutzfall: gar kein Vorschlag mehr, auch kein „weniger“ (G-14).
        XCTAssertEqual(weekly(1.0, ed: true).1?.kind, .protected)
    }

    func testWeeklyCheckNamesPeriodWeighInsAndLoggedDays() {
        let (plan, check) = weekly(0.0)
        XCTAssertEqual(check?.oldTarget, plan.kcalTarget)
        XCTAssertEqual(check?.weighIns, 4)
        // 21 Tage zurück bis heute, beide Enden mitgezählt (um eine Zeitumstellung herum ein Tag mehr).
        XCTAssertTrue((22...23).contains(check?.periodDays ?? 0))
        XCTAssertGreaterThanOrEqual(check?.loggedDays ?? 0, 22)
        XCTAssertEqual(check?.neededLoggedDays, WeeklyCheck.neededLoggedDays(periodDays: check?.periodDays ?? 0))
        XCTAssertEqual(WeeklyCheck.neededLoggedDays(periodDays: 22), 11)
        XCTAssertEqual(check?.suggestsChange, true)
    }

    func testWeeklyCheckMakesNoSuggestionWithDiaryGaps() {
        // 4 von 22 Tagen eingetragen: keine Annahme, das bisherige Ziel sei gegessen worden.
        let (plan, gaps) = weekly(0.0, loggedDays: 4)
        XCTAssertEqual(gaps?.kind, .tooFewLoggedDays)
        XCTAssertEqual(gaps?.deltaKcal, 0)
        XCTAssertEqual(gaps?.newTarget, plan.kcalTarget)
        XCTAssertEqual(gaps?.suggestsChange, false)
        XCTAssertEqual(gaps.map { $0.applied(to: plan) }, plan)
        // Ganz ohne Tagebuch-Einträge ebenfalls nicht.
        XCTAssertEqual(weekly(0.0, loggedDays: 0).1?.kind, .tooFewLoggedDays)
        // Gut jeder zweite Tag reicht.
        XCTAssertEqual(weekly(0.0, loggedDays: 12).1?.kind, .raise)
        // Kurzer Zeitraum: mindestens 5 Tage.
        XCTAssertEqual(WeeklyCheck.neededLoggedDays(periodDays: 8), 5)
    }

    // MARK: Zähler bis zum ersten Wochen-Abgleich

    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private var noon: Date {
        utc.date(from: DateComponents(year: 2026, month: 3, day: 15, hour: 12)) ?? Date(timeIntervalSince1970: 0)
    }

    private func daysAgo(_ d: Int) -> Date { noon.addingTimeInterval(Double(-d) * 86_400) }

    func testWeeklyProgressWithoutWeighInStartsAtZero() {
        let p = WeeklyCheckProgress.make(weights: [], mealDates: [], now: noon, calendar: utc)
        XCTAssertEqual(p.day, 0)
        XCTAssertEqual(p.totalDays, 11)
        XCTAssertEqual(p.daysLeft, 10)
        XCTAssertEqual(p.weighIns, 0)
        XCTAssertEqual(p.neededWeighIns, 2)
        XCTAssertFalse(p.hasWeighIn)
        // Am frühesten Abgleich-Tag (11 Tage) braucht es 6 Tage mit Einträgen.
        XCTAssertEqual(p.neededLoggedDays, 6)
        XCTAssertEqual(p.fraction, 0)
    }

    func testWeeklyProgressCountsFromFirstWeighInInWindow() {
        let weights: [(date: Date, kg: Double)] = [(daysAgo(40), 64), (daysAgo(4), 66), (daysAgo(1), 66.3)]
        let meals = [daysAgo(3), daysAgo(3).addingTimeInterval(3600), daysAgo(1), noon, daysAgo(6)]
        let p = WeeklyCheckProgress.make(weights: weights, mealDates: meals, now: noon, calendar: utc)
        // Die Wiegung vor 40 Tagen liegt außerhalb der 4 Wochen und zählt nicht.
        XCTAssertEqual(p.weighIns, 2)
        XCTAssertEqual(p.day, 5)
        XCTAssertEqual(p.daysLeft, 6)
        // Einträge vor der ersten Wiegung zählen nicht, zwei am selben Tag zählen einmal.
        XCTAssertEqual(p.loggedDays, 3)
        XCTAssertEqual(p.neededLoggedDays, 6)
        XCTAssertEqual(p.fraction, 5.0 / 11.0, accuracy: 0.0001)
        // Zwei Wiegungen, aber nur 3 Tage auseinander: noch kein Haken.
        XCTAssertFalse(p.weighInsMet)
        let spaced: [(date: Date, kg: Double)] = [(daysAgo(10), 65), (noon, 65.4)]
        XCTAssertTrue(WeeklyCheckProgress.make(weights: spaced, mealDates: [], now: noon, calendar: utc).weighInsMet)
    }

    func testWeeklyProgressMatchesWeeklyCheckRules() {
        let plan = GainPlan.make(from: answers(["weight": "65", "height": "180", "target": "72"]))
        // Tag 10 von 11: noch ein Tag, der Abgleich gibt noch nichts.
        let early: [(date: Date, kg: Double)] = [(daysAgo(9), 65), (noon, 65.4)]
        let p1 = WeeklyCheckProgress.make(weights: early, mealDates: [], now: noon, calendar: utc)
        XCTAssertEqual(p1.day, 10)
        XCTAssertEqual(p1.daysLeft, 1)
        XCTAssertNil(WeeklyCheck.evaluate(plan: plan, weights: early, mealDates: [], now: noon, calendar: utc))
        // Tag 11: Zähler bei null, und mit der Wiegung von heute gibt es einen Abgleich.
        let ready: [(date: Date, kg: Double)] = [(daysAgo(10), 65), (noon, 65.4)]
        let p2 = WeeklyCheckProgress.make(weights: ready, mealDates: [], now: noon, calendar: utc)
        XCTAssertEqual(p2.day, 11)
        XCTAssertEqual(p2.daysLeft, 0)
        XCTAssertNotNil(WeeklyCheck.evaluate(plan: plan, weights: ready, mealDates: [], now: noon, calendar: utc))
        // Später bleibt der Balken voll; die nötigen Tage mit Einträgen wachsen mit dem Zeitraum wie im Abgleich.
        let late = WeeklyCheckProgress.make(weights: [(daysAgo(21), 65)], mealDates: [], now: noon, calendar: utc)
        XCTAssertEqual(late.day, 11)
        XCTAssertEqual(late.daysLeft, 0)
        XCTAssertEqual(late.neededLoggedDays, WeeklyCheck.neededLoggedDays(periodDays: 22))
    }

    func testPortionScaleShowsPortionsAndSnapsToDetents() {
        XCTAssertEqual(PortionScale.label(1), "1 ×")
        XCTAssertEqual(PortionScale.label(1.5), "1½ ×")
        XCTAssertEqual(PortionScale.label(0.5), "½ ×")
        XCTAssertEqual(PortionScale.label(0.75), "¾ ×")
        XCTAssertEqual(PortionScale.label(2.25), "2¼ ×")
        XCTAssertEqual(PortionScale.snapped(1.45), 1.5)
        XCTAssertEqual(PortionScale.snapped(0.75), 0.75)
        XCTAssertEqual(PortionScale.snapped(3), 2.5)
    }

    func testVeryUnsureWhenMixedOrDoubleRange() {
        XCTAssertTrue(MealEstimate.isVeryUnsure(low: 500, high: 600, mixedDish: true))
        XCTAssertTrue(MealEstimate.isVeryUnsure(low: 400, high: 800, mixedDish: false))
        XCTAssertFalse(MealEstimate.isVeryUnsure(low: 560, high: 940, mixedDish: false))
        XCTAssertFalse(MealEstimate.isVeryUnsure(low: 0, high: 0, mixedDish: false))
    }

    func testWeightTrendIsCalmerThanSingleWeighIns() {
        let now = Date()
        let entries: [(date: Date, kg: Double)] = [
            (now.addingTimeInterval(-3 * 86_400), 70.0),
            (now.addingTimeInterval(-2 * 86_400), 70.0),
            (now.addingTimeInterval(-1 * 86_400), 71.2), // Ausreißer
        ]
        let trend = WeightTrend.smooth(entries)
        XCTAssertEqual(trend.count, 3)
        XCTAssertLessThan(trend.last!.kg, 70.6)
        XCTAssertGreaterThan(trend.last!.kg, 70.0)
        XCTAssertTrue(WeightTrend.smooth([]).isEmpty)
    }

    func testMealSlotFromTime() {
        let cal = Calendar.current
        func at(_ h: Int) -> Date { cal.date(bySettingHour: h, minute: 0, second: 0, of: .now)! }
        XCTAssertEqual(MealSlot(date: at(7)), .breakfast)
        XCTAssertEqual(MealSlot(date: at(12)), .lunch)
        XCTAssertEqual(MealSlot(date: at(16)), .afternoon)
        XCTAssertEqual(MealSlot(date: at(19)), .dinner)
        XCTAssertEqual(MealSlot(date: at(23)), .late)
    }

    func testFrequentMealsNeedTwoEntriesInThirtyDays() {
        let now = Date()
        let d = { (days: Double) in now.addingTimeInterval(-days * 86_400) }
        let names = ["Haferbrei", "haferbrei ", "Pasta", "Pasta", "Pasta", "Toast", "Shake", "Shake"]
        let dates = [d(1), d(3), d(2), d(5), d(9), d(1), d(40), d(45)]
        let picked = FrequentMeals.pick(names: names, dates: dates, now: now)
        // Pasta (3x) vor Haferbrei (2x), Toast nur 1x, Shake zu alt.
        XCTAssertEqual(picked, [2, 0])
        XCTAssertTrue(FrequentMeals.pick(names: [], dates: [], now: now).isEmpty)
    }

    func testWeekPlanFitsTargetAndAddsUpShopping() {
        let cal = Calendar(identifier: .iso8601)
        let start = cal.date(from: DateComponents(year: 2026, month: 12, day: 2))!
        let plan = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start, calendar: cal)
        XCTAssertEqual(plan.days.count, 7)
        XCTAssertEqual(cal.component(.weekday, from: plan.weekStart), 2) // Montag
        for day in plan.days {
            XCTAssertEqual(day.dishes.count, 4)
            XCTAssertEqual(day.kcal, 3000, accuracy: 200)
            XCTAssertTrue((0.75...1.5).contains(day.factor))
        }
        // Einkauf = Summe aller Zutaten, auf 50 g aufgerundet.
        let oatsNeeded = plan.days.reduce(0.0) { sum, day in
            sum + day.dishes.flatMap(\.ingredients).filter { $0.id == "oats" }.reduce(0) { $0 + $1.grams } * day.factor
        }
        let oats = plan.shopping.first { $0.id == "oats" }!.grams
        XCTAssertGreaterThanOrEqual(oats, oatsNeeded)
        XCTAssertLessThan(oats - oatsNeeded, 50)
        XCTAssertEqual(WeekPlan.factor(target: 5000, base: 2000), 2.0)
        XCTAssertEqual(WeekPlan.factor(target: 1000, base: 2000), 0.5) // Nachprüfung 28.12. (N3): trifft das Ziel statt bei 0,75 zu enden
        XCTAssertEqual(WeekPlan.factor(target: 2960, base: 3350), 0.9)
    }

    func testDishTagsAndShoppingAreas() {
        let bolognese = PlanDish.all.first { $0.id == "bolognese" }!
        XCTAssertEqual(bolognese.tags, [.lactose, .gluten], "Fleisch: nicht vegetarisch")
        let lentils = PlanDish.all.first { $0.id == "lentilstew" }!
        XCTAssertEqual(lentils.tags.first, .vegetarian)
        XCTAssertTrue(PlanDish.all.allSatisfy { PlanDish.minutesByID[$0.id] != nil }, "jedes Gericht hat eine Dauer")
        let plan = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: Date(timeIntervalSince1970: 1_800_000_000))
        let grouped = plan.shoppingByArea
        XCTAssertEqual(grouped.flatMap(\.items).count, plan.shopping.count, "nichts geht beim Gruppieren verloren")
        XCTAssertEqual(grouped.map(\.area.rawValue), grouped.map(\.area.rawValue).sorted(), "Reihenfolge wie im Laden")
    }

    func testWeekPlanPrefersEasyDishesForSmallAppetite() {
        let plan = WeekPlan.make(kcalTarget: 2800, appetite: "hard", start: Date(timeIntervalSince1970: 1_800_000_000))
        let easyShare = Double(plan.days.flatMap(\.dishes).filter(\.easy).count) / 28
        XCTAssertGreaterThan(easyShare, 0.5)
    }

    func testMeasureChangeRoundsAndSkipsMissing() {
        XCTAssertEqual(MeasureChange.diff(first: 31.5, last: 33.2), 1.5)
        XCTAssertEqual(MeasureChange.diff(first: 80, last: 79.1), -1)
        XCTAssertNil(MeasureChange.diff(first: 0, last: 33))
        XCTAssertNil(MeasureChange.diff(first: 31, last: 0))
    }

    // MARK: Strichcode und Suche (Open Food Facts)

    func testBarcodeCheckDigit() {
        XCTAssertTrue(OpenFoodFacts.isValidBarcode("3017624010701"))
        XCTAssertTrue(OpenFoodFacts.isValidBarcode("96385074"))
        XCTAssertFalse(OpenFoodFacts.isValidBarcode("3017624010702"))
        XCTAssertFalse(OpenFoodFacts.isValidBarcode("12345"))
        XCTAssertFalse(OpenFoodFacts.isValidBarcode("30176240107a1"))
    }

    func testServingGramsFromLabelText() {
        XCTAssertEqual(OpenFoodFacts.servingGrams("30 g"), 30)
        XCTAssertEqual(OpenFoodFacts.servingGrams("1 Riegel (45 g)"), 45)
        XCTAssertEqual(OpenFoodFacts.servingGrams("250ml"), 250)
        XCTAssertEqual(OpenFoodFacts.servingGrams("1,5 g"), 1.5)
        XCTAssertNil(OpenFoodFacts.servingGrams("1 Stück"))
        XCTAssertEqual(OpenFoodFacts.servingGrams("bad", quantity: 40), 40)
    }

    func testProductResponseParsesAndScales() throws {
        let json = #"{"code":"4000000000000","status":1,"product":{"product_name":"Skyr","product_name_de":"Skyr Natur","brands":"Milbona, Lidl","serving_size":"150 g","nutriments":{"energy-kcal_100g":63,"proteins_100g":11,"carbohydrates_100g":4,"fat_100g":0.2}}}"#
        let p = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(json.utf8), language: "de"))
        XCTAssertEqual(p.name, "Skyr Natur")
        XCTAssertEqual(p.brand, "Milbona")
        XCTAssertEqual(p.servingGrams, 150)
        let a = p.amount(grams: 150)
        XCTAssertEqual(a.kcal, 95)      // 94,5 → auf 5 gerundet
        XCTAssertEqual(a.protein, 17)   // 16,5 → 17
        XCTAssertEqual(p.amount(grams: 0).kcal, 0)
    }

    func testProductWithoutKcalUsesKilojouleOrIsDropped() {
        let kj = #"{"status":1,"code":"1","product":{"product_name":"Brot","nutriments":{"energy_100g":1046,"proteins_100g":8}}}"#
        XCTAssertEqual(OpenFoodFacts.parseProductResponse(Data(kj.utf8))?.kcal100, 250)
        let none = #"{"status":1,"code":"1","product":{"product_name":"Wasser","nutriments":{}}}"#
        XCTAssertNil(OpenFoodFacts.parseProductResponse(Data(none.utf8)))
        let missing = #"{"status":0,"code":"1","status_verbose":"product not found"}"#
        XCTAssertNil(OpenFoodFacts.parseProductResponse(Data(missing.utf8)))
    }

    func testSearchDropsDuplicatesAndNamelessProducts() {
        let json = #"{"products":[{"code":"1","product_name":"Haferflocken","nutriments":{"energy-kcal_100g":372}},{"code":"1","product_name":"Haferflocken","nutriments":{"energy-kcal_100g":372}},{"code":"2","product_name":"","nutriments":{"energy-kcal_100g":100}},{"code":"3","product_name":"Hafer zart","nutriments":{"energy-kcal_100g":"370"}}]}"#
        let list = OpenFoodFacts.parseSearchResponse(Data(json.utf8))
        XCTAssertEqual(list.map(\.id), ["1", "3"])
        XCTAssertEqual(list.last?.kcal100, 370)
    }

    func testSearchUsesOwnCountryAndRanksNameMatchesFirst() {
        XCTAssertEqual(OpenFoodFacts.countryTag(region: "DE"), "en:germany")
        XCTAssertNil(OpenFoodFacts.countryTag(region: "ZZ"))
        XCTAssertTrue(OpenFoodFacts.searchURL(query: "skyr", region: "AT")?.absoluteString.contains("tag_0=en:austria") ?? false)
        XCTAssertFalse(OpenFoodFacts.searchURL(query: "skyr", region: nil)?.absoluteString.contains("tag_0") ?? true)
        XCTAssertNil(OpenFoodFacts.searchURL(query: " a "))
        let a = FoodProduct(id: "1", name: "Fromage blanc", brand: "X", kcal100: 80, protein100: 7, carbs100: 4, fat100: 3, servingGrams: nil)
        let b = FoodProduct(id: "2", name: "Skyr Natur", brand: "Y", kcal100: 63, protein100: 11, carbs100: 4, fat100: 0, servingGrams: nil)
        XCTAssertEqual(OpenFoodFacts.rank([a, b], query: "skyr").map(\.id), ["2", "1"])
    }

    func testWideRangeGetsAHint() {
        let mixedLow = MealEstimate.range(kcal: 690, confidence: .low, mixedDish: true)
        XCTAssertTrue(MealEstimate.isWide(low: mixedLow.low, high: mixedLow.high))
        let medium = MealEstimate.range(kcal: 750, confidence: .medium, mixedDish: false)
        XCTAssertFalse(MealEstimate.isWide(low: medium.low, high: medium.high))
    }

    // MARK: Ein unsicherer Wert bleibt überall unsicher (Lehre 1 und 2 der Prüfungen)

    /// Behalten, solange der Test läuft: ohne Behälter verlieren eingefügte Einträge ihre Daten.
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    @MainActor
    func testPhotoEstimateKeepsItsRangeAndOrigin() throws {
        let ctx = try context()
        let meal = Meal(name: "Hähnchen", kcal: 750, protein: 72, confidence: "medium", origin: .photo, kcalLow: 560, kcalHigh: 940)
        ctx.insert(meal)
        XCTAssertTrue(meal.isEstimate)
        XCTAssertEqual(meal.kcalSpan.low, 560)
        XCTAssertEqual(meal.kcalSpan.high, 940)
        // Eine Zahl mit „ca.“ statt einer Spanne (Entscheidung Niels 2.12.2026); die Spanne bleibt gespeichert.
        XCTAssertEqual(meal.kcalText, T("one.kcal", 750.0.whole))
        XCTAssertFalse(meal.kcalText.contains("560"))
        XCTAssertTrue([meal].hasEstimates)
        // Eigene Zahl = bestätigt: keine Spanne mehr, nirgends.
        meal.confirmed = true
        XCTAssertFalse(meal.isEstimate)
        XCTAssertEqual(meal.kcalSpan.low, 750)
        XCTAssertFalse([meal].hasEstimates)
    }

    @MainActor
    func testFixedNumbersHaveNoRange() throws {
        let ctx = try context()
        let package = Meal(name: "Skyr", kcal: 260, protein: 24, confidence: "high", origin: .package)
        let list = Meal(name: "Shake", kcal: 600, protein: 35)
        ctx.insert(package); ctx.insert(list)
        XCTAssertFalse(package.isEstimate)
        XCTAssertEqual(list.origin, .list)
        XCTAssertEqual([package, list].kcalSpan.low, 860)
        XCTAssertEqual([package, list].kcalSpan.high, 860)
    }

    @MainActor
    func testOlderEntriesWithoutOriginStillCountAsEstimates() throws {
        let ctx = try context()
        let text = Meal(name: "Brot", kcal: 400, protein: 12, confidence: "low")
        ctx.insert(text)
        XCTAssertEqual(text.origin, .text)
        XCTAssertTrue(text.isEstimate)
        let r = MealEstimate.range(kcal: 400, confidence: .low, mixedDish: false)
        XCTAssertEqual(text.kcalSpan.low, r.low)
        XCTAssertEqual(text.kcalSpan.high, r.high)
    }

    @MainActor
    func testDayIsOnlyReachedWhenTheLowEndReaches() throws {
        let ctx = try context()
        let sure = Meal(name: "Liste", kcal: 2000, protein: 80, origin: .list)
        let guess = Meal(name: "Foto", kcal: 800, protein: 40, confidence: "medium", origin: .photo, kcalLow: 600, kcalHigh: 1000)
        ctx.insert(sure); ctx.insert(guess)
        XCTAssertFalse(DayVerdict(meals: [sure, guess], kcalTarget: 2700).reached, "Mitte drüber, unteres Ende nicht: nur „wahrscheinlich“")
        XCTAssertEqual(DayVerdict(meals: [sure, guess], kcalTarget: 2700).symbol, "checkmark.seal")
        XCTAssertTrue(DayVerdict(meals: [sure, guess], kcalTarget: 2500).reached)
        XCTAssertEqual(DayVerdict(meals: [sure], kcalTarget: 2500).symbol, "circle.dashed")
    }

    @MainActor
    func testExportCarriesRangeAndOrigin() throws {
        let ctx = try context()
        let guess = Meal(name: "Foto", kcal: 750, protein: 72, confidence: "medium", origin: .photo, kcalLow: 560, kcalHigh: 940)
        ctx.insert(guess)
        let csv = DiaryExport.make(meals: [guess], weights: []).csv
        let row = csv.split(separator: "\n")[1].split(separator: ";", omittingEmptySubsequences: false).map(String.init)
        XCTAssertEqual(Array(row[3...5]), [T("one.ca", "750"), "560", "940"], "Schätzwert mit „ca.“, von/bis als Daten")
        XCTAssertEqual(row.count, csv.split(separator: "\n")[0].split(separator: ";").count)
    }

    func testTextEstimateUsesSameRuleAsPhoto() {
        let a = MealAnalysis(isFood: true, mealName: "Eintopf", items: [], total: Nutrients(kcal: 600, protein: 30, carbs: 50, fat: 20),
                             confidence: "high", gainTip: "", note: "", mixedDish: true)
        let span = MealEstimate.span(for: a)
        let r = MealEstimate.range(kcal: 600, confidence: .high, mixedDish: true)
        XCTAssertEqual(span.low, r.low)
        XCTAssertEqual(span.high, r.high)
        XCTAssertEqual(span.shown, .medium)
    }

    func testBrokenSearchAnswerIsOfflineNotEmpty() {
        XCTAssertFalse(OpenFoodFacts.isSearchResponse(Data("<html>503</html>".utf8)))
        XCTAssertTrue(OpenFoodFacts.isSearchResponse(Data(#"{"count":0,"products":[]}"#.utf8)))
    }

    func testBrokenProductAnswerIsOfflineNotNotFound() {
        XCTAssertFalse(OpenFoodFacts.isDatabaseAnswer(Data("<html>502 Bad Gateway</html>".utf8)))
        let missing = Data(#"{"status":0,"status_verbose":"product not found"}"#.utf8)
        XCTAssertTrue(OpenFoodFacts.isDatabaseAnswer(missing))
        XCTAssertNil(OpenFoodFacts.parseProductResponse(missing))
    }

    /// Fester Testfall Messlatte Nr. 37: dieselbe Schätzung, einmal nach oben, einmal nach unten bestätigt, einmal unklar.
    @MainActor
    func testFixedCaseConfirmedBothWaysAndUnclear() throws {
        let ctx = try context()
        let base = Meal(name: "Liste", kcal: 2000, protein: 80, origin: .list)
        let photo = Meal(name: "Foto", kcal: 800, protein: 40, confidence: "medium", origin: .photo, kcalLow: 600, kcalHigh: 1000)
        ctx.insert(base); ctx.insert(photo)
        let target = 2700.0
        XCTAssertEqual(DayVerdict(meals: [base, photo], kcalTarget: target).symbol, "checkmark.seal", "offen: nur wahrscheinlich")

        // Nach oben bestätigt: Ziel erreicht, überall ohne Spanne.
        photo.kcal = 900; photo.confirmed = true
        XCTAssertTrue(DayVerdict(meals: [base, photo], kcalTarget: target).reached)
        XCTAssertFalse([base, photo].hasEstimates)
        XCTAssertEqual([base, photo].kcalSpan.low, 2900)

        // Nach unten bestätigt: nicht erreicht, Fehlbetrag aus der bestätigten Zahl.
        photo.kcal = 500
        let low = DayVerdict(meals: [base, photo], kcalTarget: target)
        XCTAssertFalse(low.reached)
        XCTAssertEqual(low.symbol, "circle.dashed")
        XCTAssertEqual([base, photo].kcalSpan.high, 2500)

        // Unklar (unbekannte Stufe): gilt als unsicher, breiteste Spanne, nie „erreicht“.
        let unclear = Meal(name: "Unklar", kcal: 800, protein: 30, confidence: "unbekannt", origin: .photo)
        ctx.insert(unclear)
        let wide = MealEstimate.range(kcal: 800, confidence: .low, mixedDish: false)
        XCTAssertTrue(unclear.isEstimate)
        XCTAssertEqual(unclear.kcalSpan.low, wide.low)
        XCTAssertEqual(unclear.kcalSpan.high, wide.high)
        XCTAssertFalse(DayVerdict(meals: [base, unclear], kcalTarget: target).reached)
    }

    func testSwapReplacesOneDishAndKeepsTheRest() {
        let start = Date(timeIntervalSince1970: 1_796_000_000)
        let plan = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start)
        let lunch = plan.days[2].dishes.first { $0.slot == .lunch }!
        let next = WeekPlan.alternative(to: lunch.id, slot: .lunch, appetite: nil)!
        XCTAssertNotEqual(next.id, lunch.id)
        let swapped = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start,
                                    swaps: [WeekPlan.swapKey(day: 2, slot: .lunch): next.id])
        XCTAssertEqual(swapped.days[2].dishes.first { $0.slot == .lunch }?.id, next.id)
        XCTAssertEqual(swapped.days[1].dishes.map(\.id), plan.days[1].dishes.map(\.id))
        // Faktor rechnet mit dem neuen Gericht.
        let base = swapped.days[2].dishes.reduce(0) { $0 + $1.kcal }
        XCTAssertEqual(swapped.days[2].factor, WeekPlan.factor(target: 3000, base: base))
    }

    /// Eiweiß wie Kalorien: zwei Foto-Schätzungen und ein Packungswert ergeben die richtige Tages-Spanne,
    /// der Packungswert bleibt fest (Messlatte Nr. 37).
    @MainActor
    func testProteinRangeSumsLikeCaloriesAndPackageStaysExact() throws {
        let ctx = try context()
        let photo = Meal(name: "Hähnchen", kcal: 720, protein: 52, confidence: "medium", origin: .photo,
                         kcalLow: 540, kcalHigh: 900, proteinLow: 39, proteinHigh: 65)
        // Älterer Eintrag ohne gespeicherte Eiweiß-Spanne: aus der Stufe berechnet, wie bei den kcal.
        let older = Meal(name: "Haferflocken", kcal: 640, protein: 40, confidence: "medium", origin: .photo, kcalLow: 480, kcalHigh: 800)
        let package = Meal(name: "Skyr", kcal: 260, protein: 24, confidence: "high", origin: .package)
        ctx.insert(photo); ctx.insert(older); ctx.insert(package)

        XCTAssertTrue(photo.proteinIsEstimate)
        XCTAssertEqual(photo.proteinSpan.low, 39)
        XCTAssertEqual(photo.proteinSpan.high, 65)
        XCTAssertEqual(photo.proteinText, T("one.g", 50.0.whole), "52 g auf 5 g gerundet, mit „ca.“")
        let fallback = MealEstimate.proteinRange(protein: 40, confidence: .medium, mixedDish: false)
        XCTAssertEqual(older.proteinSpan.low, fallback.low)
        XCTAssertEqual(older.proteinSpan.high, fallback.high)

        XCTAssertFalse(package.isEstimate)
        XCTAssertFalse(package.proteinIsEstimate)
        XCTAssertEqual(package.proteinSpan.low, 24)
        XCTAssertEqual(package.proteinSpan.high, 24)
        XCTAssertFalse([package].hasProteinEstimates)

        let day = [photo, older, package]
        XCTAssertTrue(day.hasProteinEstimates)
        XCTAssertEqual(day.totals.protein, 116)
        XCTAssertEqual(day.proteinSpan.low, 39 + fallback.low + 24)
        XCTAssertEqual(day.proteinSpan.high, 65 + fallback.high + 24)

        // Widget: gleiche Spanne, „geschafft“ erst, wenn auch das untere Ende reicht.
        let values = GainWidgetValues(todayMeals: day, kcalTarget: 3000, proteinTarget: 120)
        XCTAssertTrue(values.proteinEstimated)
        XCTAssertEqual(values.proteinLow, day.proteinSpan.low)
        XCTAssertEqual(values.proteinHigh, day.proteinSpan.high)
        XCTAssertFalse(values.proteinReached)

        // Tabelle: Eiweiß von/bis neben dem gezählten Wert.
        let csv = DiaryExport.make(meals: [photo], weights: []).csv
        let row = csv.split(separator: "\n")[1].split(separator: ";", omittingEmptySubsequences: false).map(String.init)
        XCTAssertEqual(Array(row[7...9]), [T("one.ca", "50"), "39", "65"], "Eiweiß gerundet wie in der App (52 → ca. 50)")

        // Eigene Eiweißzahl gilt ohne Spanne; bestätigte Kalorien machen die ganze Mahlzeit fest.
        photo.protein = 60; photo.proteinLow = 60; photo.proteinHigh = 60
        XCTAssertFalse(photo.proteinIsEstimate)
        XCTAssertEqual(photo.proteinSpan.low, 60)
        older.confirmed = true
        XCTAssertFalse(older.proteinIsEstimate)
        XCTAssertFalse(day.hasProteinEstimates)
    }

    func testProteinRangeHasItsOwnWidth() {
        // „mittel“ ×0,68 bis ×1,22, höchstens 1,8-fach (Freigaberegel G-15 für Eiweiß).
        let r = MealEstimate.proteinRange(protein: 40, confidence: .medium, mixedDish: false)
        XCTAssertEqual(r.low, 27)
        XCTAssertEqual(r.high, 48)
        let mixed = MealEstimate.proteinRange(protein: 40, confidence: .high, mixedDish: true)
        XCTAssertEqual(mixed.low, r.low, "gemischt zählt wie „mittel“")
    }

    @MainActor
    func testWidgetUsesSameRuleAsDiaryAndStartsFreshNextDay() throws {
        let ctx = try context()
        let sure = Meal(name: "Liste", kcal: 2000, protein: 80, origin: .list)
        let guess = Meal(name: "Foto", kcal: 800, protein: 40, confidence: "medium", origin: .photo, kcalLow: 600, kcalHigh: 1000)
        ctx.insert(sure); ctx.insert(guess)
        let values = GainWidgetValues(todayMeals: [sure, guess], kcalTarget: 2700, proteinTarget: 150)
        XCTAssertEqual(values.remaining, 0)
        XCTAssertFalse(values.reached, "gleich wie im Tagebuch: unteres Ende 2600 erreicht 2700 nicht")
        XCTAssertEqual(values.reached, DayVerdict(meals: [sure, guess], kcalTarget: 2700).reached)
        XCTAssertEqual(values.remainingSpan.low, 0)
        XCTAssertEqual(values.remainingSpan.high, 100)
        XCTAssertEqual(values.proteinRemaining, 30)
        let fresh = values.startingNewDay()
        XCTAssertEqual(fresh.target, 2700)
        XCTAssertEqual(fresh.remaining, 2700)
        XCTAssertFalse(fresh.hasEstimates)
    }

    func testWidgetReadsNothingBeforeSetupAndResetsOldValues() {
        let group = "test.gainplate.widget.\(UUID().uuidString)"
        let store = SharedSnapshot(appGroup: group)
        XCTAssertNil(GainWidgetValues.read(from: store))
        let values = GainWidgetValues(target: 3000, eaten: 1200, low: 1000, high: 1400, hasEstimates: true, protein: 60, proteinTarget: 150)
        values.write(to: store)
        XCTAssertEqual(GainWidgetValues.read(from: store), values)
        let tomorrow = Date().addingTimeInterval(36 * 3600)
        XCTAssertEqual(GainWidgetValues.read(from: store, now: tomorrow)?.eaten, 0)
        // Nach Mitternacht gilt das Ziel des neuen Wochentags (Trainingstag oder Ruhetag).
        let weekday = Calendar.current.component(.weekday, from: tomorrow)
        GainWidget.writeWeekdayTargets([weekday: 3250], to: store)
        XCTAssertEqual(GainWidgetValues.read(from: store, now: tomorrow)?.target, 3250)
        UserDefaults().removePersistentDomain(forName: group)
    }

    func testProgressPhotosStayInTheAppFolderAndCanBeRemoved() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent("pp-\(UUID().uuidString)")
        let files = ProgressPhotoFiles(folder: folder)
        let name = try XCTUnwrap(files.save(Data([1, 2, 3])))
        XCTAssertEqual(files.load(name), Data([1, 2, 3]))
        files.remove(name)
        XCTAssertNil(files.load(name))
        _ = files.save(Data([4]))
        files.removeAll()
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path))
    }

    func testProgressPhotoCompareUsesNearbyWeightOnly() {
        let start = Date(timeIntervalSince1970: 1_796_000_000)
        let later = start.addingTimeInterval(29 * 86_400)
        XCTAssertEqual(ProgressPhotoCompare.weeks(from: start, to: later), 4)
        XCTAssertEqual(ProgressPhotoCompare.weeks(from: start, to: start.addingTimeInterval(27 * 86_400)), 4, "27 Tage sind etwa 4 Wochen")
        XCTAssertEqual(ProgressPhotoCompare.weeks(from: start, to: start.addingTimeInterval(2 * 86_400)), 0)
        let weights = [(date: start.addingTimeInterval(-2 * 86_400), kg: 70.0),
                       (date: start.addingTimeInterval(14 * 86_400), kg: 71.0),
                       (date: later.addingTimeInterval(86_400), kg: 72.4)]
        XCTAssertEqual(ProgressPhotoCompare.weight(near: start, in: weights), 70.0)
        XCTAssertEqual(ProgressPhotoCompare.weight(near: later, in: weights), 72.4)
        XCTAssertNil(ProgressPhotoCompare.weight(near: start.addingTimeInterval(60 * 86_400), in: weights))
    }

    func testDeletingAllDataClearsTheWidget() {
        let store = SharedSnapshot(appGroup: "test.gainplate.clear.\(UUID().uuidString)")
        GainWidgetValues(target: 3000, eaten: 100, low: 100, high: 100, hasEstimates: false, protein: 10, proteinTarget: 150).write(to: store)
        XCTAssertNotNil(GainWidgetValues.read(from: store))
        GainWidgetValues.clear(store)
        XCTAssertNil(GainWidgetValues.read(from: store))
    }

    func testTrainingDaysRaiseTheGoalAndRestDaysNeverDrop() throws {
        var plan = GainPlan.make(from: answers(["weight": "66", "height": "182"]))
        let base = plan.kcalTarget
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let monday = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 12)))
        let tuesday = try XCTUnwrap(cal.date(byAdding: .day, value: 1, to: monday))
        XCTAssertEqual(plan.kcalTarget(on: monday, calendar: cal), base, "ohne Trainingstage gilt überall das Grundziel")
        plan.trainingWeekdays = [2]
        plan.trainingExtraKcal = 250
        XCTAssertTrue(plan.isTrainingDay(monday, calendar: cal))
        XCTAssertEqual(plan.kcalTarget(on: monday, calendar: cal), base + 250)
        XCTAssertEqual(plan.kcalTarget(on: tuesday, calendar: cal), base, "Ruhetag nie unter dem Grundziel")
        // Erst ab dem Einschalten: der Montag davor bleibt beim Grundziel.
        plan.trainingSince = tuesday
        XCTAssertEqual(plan.kcalTarget(on: monday, calendar: cal), base, "Verlauf wird nicht rückwirkend umgeschrieben")
        XCTAssertEqual(plan.kcalTarget(on: cal.date(byAdding: .day, value: 7, to: monday)!, calendar: cal), base + 250)
        plan.trainingSince = nil
        plan.trainingExtraKcal = 0
        XCTAssertFalse(plan.isTrainingDay(monday, calendar: cal))
        // Alte gespeicherte Pläne ohne die neuen Felder lassen sich weiter lesen.
        var old = try JSONSerialization.jsonObject(with: JSONEncoder().encode(GainPlan.make(from: answers([:])))) as! [String: Any]
        old.removeValue(forKey: "trainingWeekdays"); old.removeValue(forKey: "trainingExtraKcal")
        XCTAssertNoThrow(try JSONDecoder().decode(GainPlan.self, from: JSONSerialization.data(withJSONObject: old)))
    }

    func testWeekPlanFollowsTheTrainingDayGoal() {
        let start = Date(timeIntervalSince1970: 1_796_000_000)
        let plan = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start,
                                 targetOn: { Calendar(identifier: .iso8601).component(.weekday, from: $0) == 2 ? 3300 : 3000 })
        XCTAssertEqual(plan.days[0].target, 3300, "Montag ist Trainingstag")
        XCTAssertEqual(plan.days[1].target, 3000)
    }

    @MainActor
    func testPeriodSummaryCountsOnlyLoggedDaysAndUsesTheLowEnd() throws {
        let ctx = try context()
        var plan = GainPlan.make(from: answers(["weight": "66", "height": "182"]))
        plan.kcalTarget = 2500
        let cal = Calendar.current
        let now = cal.date(bySettingHour: 20, minute: 0, second: 0, of: Date(timeIntervalSince1970: 1_796_000_000))!
        func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: -offset, to: now)! }
        var meals: [Meal] = []
        // Gestern sicher erreicht (feste Zahlen), vorgestern nur wahrscheinlich (Spanne), vor drei Tagen darunter.
        meals.append(Meal(date: day(1), name: "Liste", kcal: 2600, protein: 120, origin: .list))
        meals.append(Meal(date: day(2), name: "Foto", kcal: 2600, protein: 100, confidence: "medium", origin: .photo, kcalLow: 2000, kcalHigh: 3200))
        meals.append(Meal(date: day(3), name: "Liste", kcal: 1800, protein: 80, origin: .list))
        // Heute noch unter Ziel: zählt nicht mit.
        meals.append(Meal(date: day(0), name: "Liste", kcal: 500, protein: 20, origin: .list))
        // Vor 20 Tagen: nur im Monat.
        meals.append(Meal(date: day(20), name: "Liste", kcal: 3000, protein: 150, origin: .list))
        meals.forEach { ctx.insert($0) }
        let week = PeriodSummary.make(meals: meals, plan: plan, days: 7, now: now)
        XCTAssertEqual(week.loggedDays, 3)
        XCTAssertEqual(week.reachedDays, 1)
        XCTAssertEqual(week.likelyDays, 1)
        XCTAssertEqual(week.avgKcal, (2600 + 2600 + 1800) / 3, accuracy: 0.01)
        XCTAssertTrue(week.hasEstimates)
        // Gezeigt wird der Schnitt auf 50 kcal gerundet (2.333 → ≈2.350), und mit 3 von 7 Tagen kein Vergleich mit dem Ziel.
        XCTAssertEqual(week.roundedAvgKcal, 2350)
        XCTAssertFalse(week.comparesWithTarget, "weniger als die Hälfte der Tage eingetragen")
        let month = PeriodSummary.make(meals: meals, plan: plan, days: 30, now: now)
        XCTAssertEqual(month.loggedDays, 4)
        XCTAssertEqual(month.reachedDays, 2)
        XCTAssertFalse(month.comparesWithTarget)
    }

    /// Ab der Hälfte der Tage mit Einträgen steht der Vergleich mit dem Ziel wieder da (Prüfung 30.11.).
    @MainActor
    func testPeriodSummaryComparesWithTargetFromHalfTheDays() throws {
        let ctx = try context()
        var plan = GainPlan.make(from: answers(["weight": "66", "height": "182"]))
        plan.kcalTarget = 2500
        let cal = Calendar.current
        let now = cal.date(bySettingHour: 20, minute: 0, second: 0, of: Date(timeIntervalSince1970: 1_796_000_000))!
        let meals = (1...4).map { offset in
            Meal(date: cal.date(byAdding: .day, value: -offset, to: now)!, name: "Liste", kcal: 2410, protein: 100, origin: .list)
        }
        meals.forEach { ctx.insert($0) }
        let week = PeriodSummary.make(meals: meals, plan: plan, days: 7, now: now)
        XCTAssertEqual(week.loggedDays, 4)
        XCTAssertTrue(week.comparesWithTarget, "4 von 7 Tagen")
        XCTAssertEqual(week.roundedAvgKcal, 2400)
        let three = PeriodSummary.make(meals: Array(meals.prefix(3)), plan: plan, days: 7, now: now)
        XCTAssertFalse(three.comparesWithTarget, "3 von 7 Tagen")
    }

    @MainActor
    func testOwnDishSplitsIntoPortionsWithoutAI() throws {
        let made = try ModelContainer(for: OwnDish.self, Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let ctx = made.mainContext
        let rice = OwnDishMath.item(name: "Reis", grams: 300, kcal100: 350, protein100: 7)
        let mince = MealItem(name: "Hackfleisch", grams: 500, kcal: 1250, protein: 100, carbs: 0, fat: 95)
        let dish = OwnDish(name: "Chili", portions: 4, items: [rice, mince])
        ctx.insert(dish)
        XCTAssertEqual(dish.items.count, 2, "Zutaten bleiben gespeichert")
        XCTAssertEqual(dish.total.kcal, 1050 + 1250, accuracy: 0.01)
        XCTAssertEqual(dish.perPortion.kcal, 575, accuracy: 0.01)
        let meal = dish.portionMeal()
        XCTAssertEqual(meal.kcal, 575)
        XCTAssertEqual(meal.protein, 30)
        XCTAssertEqual(meal.origin, .recipe)
        XCTAssertFalse(meal.isEstimate, "aus Zutaten gerechnet, keine KI-Schätzung")
        XCTAssertEqual(meal.items.first?.grams, 75)
        XCTAssertEqual(OwnDish(name: "x", portions: 0, items: []).portions, 1)
    }

    func testNutritionLabelGermanTableSkipsSubRows() {
        let lines = ["Nährwerte", "pro 100 g", "Brennwert 1554 kJ / 368 kcal", "Fett 6,1 g",
                     "davon gesättigte Fettsäuren 1,2 g", "Kohlenhydrate 60 g", "davon Zucker 1,1 g",
                     "Ballaststoffe 9 g", "Eiweiß 13,5 g", "Salz 0,02 g"]
        let v = NutritionLabel.parse(lines)
        XCTAssertEqual(v?.kcal, 368)
        XCTAssertEqual(v?.fat, 6.1)
        XCTAssertEqual(v?.carbs, 60)
        XCTAssertEqual(v?.protein, 13.5)
    }

    func testNutritionLabelEnglishWithValuesOnNextLine() {
        let lines = ["Energy", "1680kJ/402kcal", "Fat", "21g", "of which saturates", "9.5g",
                     "Carbohydrate", "38 g", "of which sugars", "30 g", "Protein", "14 g"]
        let v = NutritionLabel.parse(lines)
        XCTAssertEqual(v?.kcal, 402)
        XCTAssertEqual(v?.fat, 21)
        XCTAssertEqual(v?.carbs, 38)
        XCTAssertEqual(v?.protein, 14)
    }

    func testNutritionLabelOtherLayoutsAndMisreads() {
        // kJ/kcal in der Kopfzeile, Werbetext darüber, „ß“ als „B“ gelesen.
        let v = NutritionLabel.parse(["Jetzt nur 99 kcal pro Riegel!", "Brennwert kJ/kcal 1554/368", "Fett 6,1 g", "Eiweib 12 g"])
        XCTAssertEqual(v?.kcal, 368)
        XCTAssertEqual(v?.protein, 12)
        XCTAssertEqual(NutritionLabel.parse(["Energie (kcal) 250", "Eiweiß 3 g"])?.kcal, 250)
        XCTAssertEqual(NutritionLabel.parse(["Brennwert", "4 kJ / 0 kcal", "Eiweiß 0 g"])?.kcal, 0, "Tee, Light-Getränke")
    }

    func testNutritionLabelWithoutCaloriesGivesNothing() {
        XCTAssertNil(NutritionLabel.parse(["Zutaten: Haferflocken, Salz", "Eiweiß 13 g"]))
        XCTAssertNil(NutritionLabel.parse(["Brennwert 5000 kcal"]), "unplausibel je 100 g")
    }

    func testPlateBoostFitsTheDishAndIgnoresHiddenWords() {
        XCTAssertEqual(PlateBoost.suggestions(for: ["Spaghetti Bolognese"]).map(\.id), ["oil", "parmesan"])
        XCTAssertEqual(PlateBoost.suggestions(for: ["Haferflocken mit Banane"]).map(\.id), ["pb", "milk"])
        // „Reis“ und „Eiweißshake“ enthalten „ei“, sind aber kein Ei-Gericht.
        XCTAssertEqual(PlateBoost.suggestions(for: ["Hähnchen mit Reis"]).map(\.id), ["oil", "egg"])
        XCTAssertEqual(PlateBoost.suggestions(for: ["Eiweißshake"]).map(\.id), ["milk", "nuts"])
        XCTAssertEqual(PlateBoost.suggestions(for: ["2 Ei", "Toast"]).map(\.id), ["butter", "cheese"], "erste passende Regel: Brot")
        XCTAssertEqual(PlateBoost.suggestions(for: ["Unbekannt"]).count, 2)
        XCTAssertEqual(PlateBoost.suggestions(for: ["Goat cheese salad"]).map(\.id), ["avocado", "nuts"], "goat ist kein oat")
        XCTAssertEqual(PlateBoost.suggestions(for: ["Grilled eggplant"]).map(\.id), ["milk", "nuts"])
        XCTAssertEqual(PlateBoost.suggestions(for: ["Vollkornbrot"]).map(\.id), ["butter", "cheese"])
    }

    // MARK: Heute-Karte und Favoriten (30.11.)

    func testSmallAppetiteSuggestsSomethingToDrinkFirst() {
        for remaining in [150.0, 400, 900, 1600] {
            let ideas = FillUpFood.ranked(remainingKcal: remaining, remainingProtein: 30, appetite: "hard")
            XCTAssertEqual(ideas.first?.drinkable, true, "Lücke \(remaining)")
            // Erst alles zum Trinken, dann der Rest.
            let firstSolid = ideas.firstIndex { !$0.drinkable } ?? ideas.count
            XCTAssertTrue(ideas[firstSolid...].allSatisfy { !$0.drinkable })
            XCTAssertEqual(FillUpFood.suggestions(remainingKcal: remaining, remainingProtein: 30, appetite: "hard").first?.drinkable, true)
        }
        XCTAssertTrue(FillUpFood.all.filter(\.drinkable).allSatisfy(\.easy))
        XCTAssertTrue(FillUpFood.ranked(remainingKcal: 50, remainingProtein: 0, appetite: "hard").isEmpty)
    }

    func testOtherIdeaCyclesWithoutGaps() {
        let ideas = FillUpFood.ranked(remainingKcal: 800, remainingProtein: 20, appetite: nil)
        XCTAssertGreaterThan(ideas.count, 1)
        XCTAssertEqual(NextStepState.idea(ideas, index: 0), ideas[0])
        XCTAssertEqual(NextStepState.idea(ideas, index: 1), ideas[1])
        XCTAssertEqual(NextStepState.idea(ideas, index: ideas.count), ideas[0], "am Ende wieder vorn")
        XCTAssertNil(NextStepState.idea([], index: 3))
    }

    func testNextStepCardStopsPushingFoodWhenReached() {
        // Unteres Ende der Spanne reicht: erreicht.
        XCTAssertEqual(NextStepState.make(total: 2900, low: 2800, high: 3100, target: 2800), .reached)
        // Nur die Mitte reicht: wahrscheinlich erreicht.
        XCTAssertEqual(NextStepState.make(total: 2850, low: 2500, high: 3200, target: 2800), .likely)
        // Offen: Rest aus der Mitte, auf 10 kcal gerundet.
        XCTAssertEqual(NextStepState.make(total: 1214, low: 1000, high: 1500, target: 2800), .open(remaining: 1590))
        XCTAssertEqual(NextStepState.make(total: 0, low: 0, high: 0, target: 2500), .open(remaining: 2500))
        // Ziel liegt in der Spanne, auch wenn die Mitte noch darunter liegt: keine Aufforderung mehr.
        XCTAssertEqual(NextStepState.make(total: 2600, low: 2200, high: 3000, target: 2800), .likely)
    }

    /// Eine Zeile oben auf der Karte (Prüfung 30.11.): mit Schätzungen die Spanne auf 100 kcal gerundet,
    /// sonst eine Zahl auf 50 kcal gerundet; nie „etwa 0“, solange noch etwas offen ist.
    func testNextStepCardShowsOneRoundedLine() {
        // Fehlen 1.320 bis 1.860 kcal → „Noch etwa 1.300 bis 1.900 kcal“.
        XCTAssertEqual(NextStepState.remaining(target: 2800, total: 1210, low: 940, high: 1480, hasEstimates: true),
                       .range(low: 1300, high: 1900))
        // Ohne Schätzungen: eine Zahl, auf 50 gerundet (1.590 → 1.600).
        XCTAssertEqual(NextStepState.remaining(target: 2500, total: 910, low: 910, high: 910, hasEstimates: false), .about(1600))
        // Spanne fällt beim Runden zusammen: eine Zahl.
        XCTAssertEqual(NextStepState.remaining(target: 2500, total: 1500, low: 1480, high: 1520, hasEstimates: true), .about(1000))
        // Kleiner Rest: auf 10 gerundet statt auf 0.
        XCTAssertEqual(NextStepState.remaining(target: 2500, total: 2476, low: 2476, high: 2476, hasEstimates: false), .about(20))
        XCTAssertEqual(NextStepState.roundedRemaining(3, step: 100), 10)
        XCTAssertEqual(NextStepState.roundedRemaining(0, step: 100), 0)
    }

    @MainActor
    func testFavoriteBooksTheSavedPortionAndKeepsTheRange() throws {
        let made = try ModelContainer(for: Meal.self, FavoriteMeal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        let ctx = made.mainContext
        let original = Meal(name: "Hähnchen mit Reis ", kcal: 750, protein: 52, carbs: 80, fat: 20, confidence: "medium",
                            items: [MealItem(name: "Reis", grams: 200, kcal: 260, protein: 5, carbs: 56, fat: 1)],
                            origin: .photo, kcalLow: 560, kcalHigh: 940)
        ctx.insert(original)
        Favorites.toggle(original, favorites: [], in: ctx)
        let favorites = try ctx.fetch(FetchDescriptor<FavoriteMeal>())
        XCTAssertEqual(favorites.count, 1)
        XCTAssertTrue(Favorites.isFavorite(original, in: favorites))
        XCTAssertEqual(favorites[0].key, "hähnchen mit reis")
        XCTAssertEqual(favorites[0].kcalText, T("one.kcal", 750.0.whole))

        let later = Date(timeIntervalSinceNow: 3600)
        let copy = favorites[0].booking(date: later)
        ctx.insert(copy)
        XCTAssertEqual(copy.name, original.name)
        XCTAssertEqual(copy.date, later)
        XCTAssertEqual(copy.kcal, 750)
        XCTAssertEqual(copy.protein, 52)
        XCTAssertEqual(copy.carbs, 80)
        XCTAssertEqual(copy.fat, 20)
        XCTAssertEqual(copy.items, original.items)
        XCTAssertEqual(copy.origin, .photo)
        XCTAssertTrue(copy.isEstimate, "eine gemerkte Schätzung bleibt eine Schätzung")
        XCTAssertEqual(copy.kcalSpan.low, 560)
        XCTAssertEqual(copy.kcalSpan.high, 940)
        XCTAssertNotEqual(copy.id, original.id)

        // Rückgängig löscht nur den neuen Eintrag.
        try ctx.save()
        BookedEntry(copy).undo(in: ctx)
        let left = try ctx.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(left.map(\.id), [original.id])

        // Zweites Tippen auf den Stern nimmt den Favoriten heraus.
        Favorites.toggle(original, favorites: favorites, in: ctx)
        XCTAssertTrue(try ctx.fetch(FetchDescriptor<FavoriteMeal>()).isEmpty)
    }

    /// Phasen-Pille auf „Heute“: Starttag = Woche 1, nach 14 Tagen Woche 3, vor dem Start keine Woche.
    func testPlanWeekCountsFromStartDay() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let start = cal.date(from: DateComponents(year: 2026, month: 3, day: 2, hour: 18)) ?? .now
        func day(_ offset: Int, hour: Int = 9) -> Date {
            let d = cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: start)) ?? start
            return cal.date(bySettingHour: hour, minute: 0, second: 0, of: d) ?? d
        }
        XCTAssertEqual(GainPlan.week(of: day(0, hour: 7), since: start, calendar: cal), 1)  // früher am Starttag als der Start
        XCTAssertEqual(GainPlan.week(of: day(6, hour: 23), since: start, calendar: cal), 1)
        XCTAssertEqual(GainPlan.week(of: day(7), since: start, calendar: cal), 2)
        XCTAssertEqual(GainPlan.week(of: day(14), since: start, calendar: cal), 3)
        XCTAssertEqual(GainPlan.week(of: day(20), since: start, calendar: cal), 3)
        XCTAssertEqual(GainPlan.week(of: day(21), since: start, calendar: cal), 4)
        XCTAssertNil(GainPlan.week(of: day(-1), since: start, calendar: cal))
        // Über die Zeitumstellung (29. März) hinweg zählt der Kalendertag, nicht 24-Stunden-Blöcke.
        XCTAssertEqual(GainPlan.week(of: day(28, hour: 0), since: start, calendar: cal), 5)

        var plan = GainPlan.make(from: answers(["goal": "both", "weight": "65", "height": "180"]), now: start)
        XCTAssertEqual(plan.week(on: day(14), calendar: cal), 3)
        plan.startDate = day(10)
        XCTAssertEqual(plan.week(on: day(14), calendar: cal), 1)
    }

    // MARK: Ernährung: Rezepte, Makros je Gericht, Plan anpassen

    func testEveryDishHasConsistentMacrosAndRecipeData() {
        XCTAssertGreaterThanOrEqual(PlanDish.all.count, 48)
        XCTAssertEqual(Set(PlanDish.all.map(\.id)).count, PlanDish.all.count, "Kennungen eindeutig")
        for slot in PlanDish.Slot.allCases {
            XCTAssertGreaterThanOrEqual(PlanDish.all.filter { $0.slot == slot }.count, 12, "12 je Mahlzeit")
        }
        for dish in PlanDish.all {
            // 4 kcal je g Eiweiß und Kohlenhydrate, 9 kcal je g Fett: höchstens 10 % neben den kcal. Die kcal kommen aus
            // USDA (`Ingredients.json`), und USDA rechnet mit eigenen Faktoren je Lebensmittel. Bekannte Ausnahme:
            // Kakaopulver (Zutat „cocoa“, 37 g Ballaststoff je 100 g: 228 kcal, Atwater 433, `tools/usda-report.md`).
            // Gerichte mit Kakao sind deshalb hier ausgenommen; ihre Werte prüft
            // `LeanWeekPlanTests.testEveryDishRecomputesFromTheUSDAIngredientFile` gegen die Zutaten.
            let atwater = 4 * dish.protein + 4 * dish.carbs + 9 * dish.fat
            if !dish.ingredients.contains(where: { $0.id == "cocoa" }) {
                XCTAssertEqual(atwater, dish.kcal, accuracy: dish.kcal * 0.1, dish.id)
            }
            XCTAssertGreaterThan(dish.carbs, 0, dish.id)
            XCTAssertGreaterThan(dish.fat, 0, dish.id)
            XCTAssertNotNil(PlanDish.minutesByID[dish.id], dish.id)
            XCTAssertTrue((3...6).contains(dish.stepKeys.count), dish.id)
            XCTAssertFalse(dish.ingredients.isEmpty, dish.id)
        }
        XCTAssertTrue(PlanDish.cheapIDs.isSubset(of: Set(PlanDish.all.map(\.id))), "nur bekannte Gerichte günstig")
        XCTAssertEqual(Set(PlanDish.stepCounts.keys), Set(PlanDish.all.map(\.id)))
        // Neue Zutaten mit richtigen Hinweisen: Schinken ist Fleisch, Pesto hat Käse und Nüsse.
        let hamroll = PlanDish.all.first { $0.id == "hamroll" }!
        XCTAssertFalse(hamroll.tags.contains(.vegetarian))
        XCTAssertTrue(hamroll.isExcluded(by: [.meat]))
        let pesto = PlanDish.all.first { $0.id == "pestochicken" }!
        XCTAssertTrue(pesto.isExcluded(by: [.nuts]))
        XCTAssertTrue(pesto.isExcluded(by: [.dairy]))
        // Gnocchi haben keinen USDA-Eintrag; das Gericht nimmt jetzt Kartoffeln (Bratkartoffeln) und ist ohne Gluten.
        XCTAssertFalse(PlanDish.all.first { $0.id == "gnocchitomato" }!.tags.contains(.gluten))
        XCTAssertFalse(PlanDish.all.contains { $0.ingredients.contains { ["gnocchi", "soyyoghurt"].contains($0.id) } },
                       "nur Zutaten mit USDA-Werten")
    }

    func testStepsAndNamesExistInGermanAndEnglish() throws {
        let bundle = Bundle(for: PlanStore.self)
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
            let table = try XCTUnwrap(Bundle(path: path), lang)
            func has(_ key: String) -> Bool {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                return value != "__fehlt__" && !value.isEmpty
            }
            for dish in PlanDish.all {
                XCTAssertTrue(has("dish.\(dish.id)"), "\(lang): dish.\(dish.id)")
                for key in dish.stepKeys { XCTAssertTrue(has(key), "\(lang): \(key)") }
                XCTAssertFalse(has("step.\(dish.id).\(dish.stepKeys.count + 1)"), "\(lang): zu viele Schritte bei \(dish.id)")
                for ing in dish.ingredients { XCTAssertTrue(has("ing.\(ing.id)"), "\(lang): ing.\(ing.id)") }
            }
        }
    }

    func testDayTotalsAddUpAllFourMacros() {
        let plan = WeekPlan.make(kcalTarget: 3000, appetite: nil, start: Date(timeIntervalSince1970: 1_800_000_000), excluding: [])
        for day in plan.days {
            XCTAssertEqual(day.carbs, day.dishes.reduce(0) { $0 + $1.carbs } * day.factor, accuracy: 0.001)
            XCTAssertEqual(day.fat, day.dishes.reduce(0) { $0 + $1.fat } * day.factor, accuracy: 0.001)
            XCTAssertEqual(day.protein, day.dishes.reduce(0) { $0 + $1.protein } * day.factor, accuracy: 0.001)
            let atwater = 4 * day.protein + 4 * day.carbs + 9 * day.fat
            XCTAssertEqual(atwater, day.kcal, accuracy: day.kcal * 0.1)
        }
        XCTAssertEqual(plan.dayIndex(of: plan.days[3].date), 3)
        XCTAssertNil(plan.dayIndex(of: plan.days[0].date.addingTimeInterval(-86_400 * 3)))
    }

    func testRecipeFilters() {
        XCTAssertEqual(RecipeFilter().apply().count, PlanDish.all.count, "ohne Filter alles")
        XCTAssertFalse(RecipeFilter().isActive)
        var f = RecipeFilter()
        f.slot = .breakfast
        XCTAssertTrue(f.apply().allSatisfy { $0.slot == .breakfast })
        XCTAssertTrue(f.isActive)
        f = RecipeFilter(easyOnly: true)
        XCTAssertTrue(f.apply().allSatisfy(\.easy))
        f = RecipeFilter(vegetarianOnly: true)
        XCTAssertFalse(f.apply().isEmpty)
        XCTAssertTrue(f.apply().allSatisfy { Set($0.ingredients.map(\.id)).isDisjoint(with: DishTag.meatAndFish) })
        f = RecipeFilter(maxMinutes: 15)
        XCTAssertTrue(f.apply().allSatisfy { $0.minutes <= 15 })
        XCTAssertFalse(f.apply().contains { $0.id == "lentilstew" }, "30 Minuten fallen bei „bis 15“ weg")
        f = RecipeFilter(excluded: [.lactose, .gluten])
        XCTAssertTrue(f.apply().allSatisfy { !$0.tags.contains(.lactose) && !$0.tags.contains(.gluten) })
        f = RecipeFilter(cheapOnly: true)
        XCTAssertTrue(f.apply().allSatisfy(\.cheap))
        XCTAssertFalse(f.apply().contains { $0.id == "salmonpotato" })
        // Kombination und Reihenfolge: Frühstück vor Mittag vor Abend vor Zwischendurch.
        f = RecipeFilter(easyOnly: true, vegetarianOnly: true, maxMinutes: 30)
        let list = f.apply()
        XCTAssertEqual(list.map(\.slot.rawValue), list.map(\.slot.rawValue).sorted())
        XCTAssertTrue(list.allSatisfy { $0.easy && $0.tags.contains(.vegetarian) && $0.minutes <= 30 })
        // „Das esse ich nicht“ aus dem Profil gilt auch in der Liste.
        XCTAssertTrue(RecipeFilter().apply(excluding: [.meat]).allSatisfy { !$0.isExcluded(by: [.meat]) })
        // „Passt zu mir“ filtert nicht, rechnet nur die Portion um.
        XCTAssertEqual(RecipeFilter(fitsMe: true).apply().count, PlanDish.all.count)
        let chicken = PlanDish.all.first { $0.id == "chickenrice" }!  // 765 kcal (USDA), Mittag 30 %
        XCTAssertEqual(RecipeFilter.goalFactor(for: chicken, kcalTarget: 2450), 1.0)
        XCTAssertEqual(RecipeFilter.goalFactor(for: chicken, kcalTarget: 5000), 2.0)
        XCTAssertEqual(RecipeFilter.goalFactor(for: chicken, kcalTarget: 1000), 0.39)
    }

    func testPlanSetupShapesTheWeekButNeverEmptiesIt() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        func week(_ setup: PlanSetup, excluding: Set<FoodExclusion> = []) -> WeekPlan {
            WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start, setup: setup, excluding: excluding)
        }
        let plain = week(PlanSetup())
        XCTAssertEqual(plain.days.map { $0.dishes.map(\.id) }, WeekPlan.make(kcalTarget: 3000, appetite: nil, start: start, excluding: []).days.map { $0.dishes.map(\.id) },
                       "ohne Einstellungen wie bisher")
        // Vorkochen: jeden Tag dieselben Gerichte.
        let same = week(PlanSetup(sameEveryDay: true))
        XCTAssertTrue(same.days.allSatisfy { $0.dishes.map(\.id) == same.days[0].dishes.map(\.id) })
        XCTAssertNotEqual(Set(plain.days.map { $0.dishes.map(\.id) }).count, 1)
        // Wenig Kochaufwand und günstig.
        XCTAssertTrue(week(PlanSetup(maxMinutes: 15)).days.flatMap(\.dishes).allSatisfy { $0.minutes <= 15 })
        XCTAssertTrue(week(PlanSetup(cheapOnly: true)).days.flatMap(\.dishes).allSatisfy(\.cheap))
        // Unerfüllbar (1 Minute): nie leer, dann eben das nächstbeste Gericht.
        XCTAssertTrue(week(PlanSetup(maxMinutes: 1)).days.allSatisfy { $0.dishes.count == 4 })
        // „Anderer Plan“: neue Reihenfolge, Einstellungen bleiben.
        let other = week(PlanSetup(cheapOnly: true, seed: 1))
        XCTAssertNotEqual(other.days.map { $0.dishes.map(\.id) }, week(PlanSetup(cheapOnly: true)).days.map { $0.dishes.map(\.id) })
        XCTAssertTrue(other.days.flatMap(\.dishes).allSatisfy(\.cheap))
        // Ausschlüsse gehen immer vor.
        let noMeat = week(PlanSetup(maxMinutes: 15, cheapOnly: true, seed: 3), excluding: [.meat, .fish])
        XCTAssertTrue(noMeat.days.flatMap(\.dishes).allSatisfy { !$0.isExcluded(by: [.meat, .fish]) })
        XCTAssertEqual(PlanSetup(effort: 0, cheapOnly: false, sameEveryDay: false, seed: 0).maxMinutes, nil)
        XCTAssertEqual(PlanSetup(effort: 15, cheapOnly: false, sameEveryDay: false, seed: 0).maxMinutes, 15)
    }

    // MARK: G-15-Hebel 1: die eine Rückfrage je Teller

    private func plate(_ confidence: String, uncertainty: String?, hiddenFat: String = "possible", mixed: Bool = false,
                       kcal: Double = 700, protein: Double = 40) -> MealAnalysis {
        MealAnalysis(isFood: true, mealName: "Teller",
                     items: [MealItem(name: "Reis", grams: 180, kcal: kcal, protein: protein, carbs: 0, fat: 0,
                                      household: "ca. 1 Tasse gekocht")],
                     total: Nutrients(kcal: kcal, protein: protein, carbs: 0, fat: 0), confidence: confidence,
                     gainTip: "", note: "", mixedDish: mixed, hiddenFat: hiddenFat, mainUncertainty: uncertainty)
    }

    func testNewAnswerFieldsDecode() throws {
        let json = #"{"is_food":true,"meal_name":"Reis","items":[{"name":"Reis","grams":180,"household_measure":"ca. 1 Tasse gekocht","kcal":230,"protein_g":4,"carbs_g":50,"fat_g":0}],"total":{"kcal":230,"protein_g":4,"carbs_g":50,"fat_g":0},"confidence":"medium","gain_tip":"","note":"","main_uncertainty":"portion"}"#
        let a = try JSONDecoder().decode(MealAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(a.mainUncertainty, "portion")
        XCTAssertEqual(a.items.first?.household, "ca. 1 Tasse gekocht")
        // Ältere Antworten und gespeicherte Posten ohne die Felder bleiben lesbar.
        let old = #"[{"name":"Brot","grams":40,"kcal":100,"protein_g":3,"carbs_g":20,"fat_g":1}]"#
        let items = try JSONDecoder().decode([MealItem].self, from: Data(old.utf8))
        XCTAssertNil(items.first?.household)
    }

    func testOnlyOneQuestionPerPlate() {
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: "portion")), .portion)
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: "fat")), .fat)
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: "none")), .none)
        // „hoch“ fragt nie, „niedrig“ fragt immer (sonst nach der Portion).
        XCTAssertEqual(PlateQuestion.pick(for: plate("high", uncertainty: "portion")), .none)
        XCTAssertEqual(PlateQuestion.pick(for: plate("low", uncertainty: "none")), .portion)
        XCTAssertEqual(PlateQuestion.pick(for: plate("low", uncertainty: "fat")), .fat)
        // Ältere Antwort ohne Feld: Fett-Frage wie bisher, außer Fett ist unwahrscheinlich.
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: nil, hiddenFat: "likely")), .fat)
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: nil, hiddenFat: "unlikely")), .none)
        var notFood = plate("medium", uncertainty: "portion")
        notFood.isFood = false
        XCTAssertEqual(PlateQuestion.pick(for: notFood), .none)
    }

    func testMediumOnlyAfterAnswer() {
        let open = MealEstimate.plateSpan(kcal: 700, protein: 40, confidence: .medium, mixedDish: false,
                                          question: .portion, state: .open)
        let skipped = MealEstimate.plateSpan(kcal: 700, protein: 40, confidence: .medium, mixedDish: false,
                                             question: .portion, state: .skipped)
        let answered = MealEstimate.plateSpan(kcal: 700, protein: 40, confidence: .medium, mixedDish: false,
                                              question: .portion, state: .answered)
        let noQuestion = MealEstimate.plateSpan(kcal: 700, protein: 40, confidence: .medium, mixedDish: false)
        XCTAssertEqual(open.shown, .low)
        XCTAssertEqual(skipped, open)
        XCTAssertEqual(answered.shown, .medium)
        XCTAssertEqual(noQuestion.shown, .medium)
        // Ohne Antwort gilt die Spanne „niedrig“ (Formel unverändert), mit Antwort „mittel“.
        let low = MealEstimate.range(kcal: 700, confidence: .low, mixedDish: false)
        let medium = MealEstimate.range(kcal: 700, confidence: .medium, mixedDish: false)
        XCTAssertEqual(skipped.low, low.low); XCTAssertEqual(skipped.high, low.high)
        XCTAssertEqual(answered.low, medium.low); XCTAssertEqual(answered.high, medium.high)
        // „niedrig“ der KI bleibt „niedrig“, auch nach der Antwort; Breite höchstens 2,2-fach.
        let lowAnswered = MealEstimate.plateSpan(kcal: 700, protein: 40, confidence: .low, mixedDish: false,
                                                 question: .portion, state: .answered)
        XCTAssertEqual(lowAnswered.shown, .low)
        XCTAssertLessThanOrEqual(skipped.high / skipped.low, 2.2)
        // Gemischtes „hoch“ wird „mittel“ und braucht dann ebenso die Antwort.
        let mixed = MealEstimate.plateSpan(kcal: 700, protein: 40, confidence: .high, mixedDish: true,
                                           question: .fat, state: .open)
        XCTAssertEqual(mixed.shown, .low)
    }

    func testPortionAnswerSetsTheScale() {
        XCTAssertEqual(PortionAnswer.small.scale, 0.75)
        XCTAssertEqual(PortionAnswer.medium.scale, 1)
        XCTAssertEqual(PortionAnswer.large.scale, 1.25)
        // Die Werte liegen auf dem Viertel-Raster des Reglers und rasten nicht auf ½ oder 1½ um.
        for answer in PortionAnswer.allCases {
            XCTAssertEqual(PortionScale.snapped(answer.scale), answer.scale)
            XCTAssertFalse(answer.title.isEmpty)
        }
        XCTAssertEqual(PortionScale.label(1.25), "1¼ ×")
    }

    // MARK: G-15-Hebel 2: Größenbezug

    func testSizeAnchorDecodesAndCaptureHintNamesIt() throws {
        let json = #"{"is_food":true,"meal_name":"Nudeln","items":[],"total":{"kcal":600,"protein_g":20,"carbs_g":90,"fat_g":15},"confidence":"medium","gain_tip":"","note":"","size_anchor":"Gabel neben dem Teller"}"#
        let a = try JSONDecoder().decode(MealAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(a.sizeAnchor, "Gabel neben dem Teller")
        let old = #"{"is_food":true,"meal_name":"Toast","items":[],"total":{"kcal":200,"protein_g":5,"carbs_g":30,"fat_g":5},"confidence":"high","gain_tip":"","note":""}"#
        XCTAssertNil(try JSONDecoder().decode(MealAnalysis.self, from: Data(old.utf8)).sizeAnchor)
        let tips = Recipe.scanConfig(remainingKcal: 800, remainingProtein: 40).tips
        XCTAssertEqual(tips, [T("gp376.scan.tip")])
        XCTAssertNotEqual(T("gp376.scan.tip"), "gp376.scan.tip")
    }

    // MARK: G-15-Hebel 3: Mindestbreite für kleine Portionen

    func testSmallPortionsKeepAbsoluteMinimumWidth() {
        // Große Teller: unverändert die Faktor-Spanne.
        let big = MealEstimate.plateSpan(kcal: 700, protein: 40, confidence: .medium, mixedDish: false)
        let factor = MealEstimate.range(kcal: 700, confidence: .medium, mixedDish: false)
        XCTAssertEqual(big.low, factor.low); XCTAssertEqual(big.high, factor.high)
        XCTAssertEqual(big.shown, .medium)
        // 300 kcal „mittel“: mindestens ±60 kcal und weiter höchstens 1,6-fach.
        let mid = MealEstimate.plateSpan(kcal: 300, protein: 12, confidence: .medium, mixedDish: false)
        XCTAssertEqual(mid.shown, .medium)
        XCTAssertEqual(mid.low, 230); XCTAssertEqual(mid.high, 360)
        // 200 kcal: ±60 passt nicht in 1,6-fach, also „niedrig“ statt einer zu engen Spanne.
        let small = MealEstimate.plateSpan(kcal: 200, protein: 6, confidence: .medium, mixedDish: false)
        XCTAssertEqual(small.shown, .low)
        XCTAssertEqual(small.low, 130); XCTAssertEqual(small.high, 280)
        // Auch „hoch“ wird bei sehr kleinen Mengen „niedrig“, und die Antwort auf die Frage ändert daran nichts.
        let snack = MealEstimate.plateSpan(kcal: 120, protein: 3, confidence: .high, mixedDish: false)
        XCTAssertEqual(snack.shown, .low)
        let answered = MealEstimate.plateSpan(kcal: 150, protein: 3, confidence: .medium, mixedDish: false,
                                              question: .portion, state: .answered)
        XCTAssertEqual(answered.shown, .low)
        // Eiweiß: mindestens ±5 g, wo die Höchstbreite es zulässt.
        let protein = MealEstimate.plateSpan(kcal: 700, protein: 15, confidence: .low, mixedDish: false)
        XCTAssertLessThanOrEqual(protein.proteinLow, 10); XCTAssertGreaterThanOrEqual(protein.proteinHigh, 20)
        // Freigaberegel G-15 für jede Größe: „hoch/mittel“ ≤ 1,6-fach und ±60 kcal, „niedrig“ ≤ 2,2-fach,
        // Schätzwert immer in der Spanne, Eiweiß in seiner Höchstbreite.
        for kcal in stride(from: 15.0, through: 1600, by: 13) {
            for c in [Confidence.high, .medium, .low] {
                for state in [QuestionState.open, .answered] {
                    let s = MealEstimate.plateSpan(kcal: kcal, protein: kcal / 20, confidence: c, mixedDish: false,
                                                   question: c == .high ? .none : .portion, state: state)
                    XCTAssertGreaterThan(s.low, 0, "\(kcal)")
                    XCTAssertLessThanOrEqual(s.low, kcal); XCTAssertGreaterThanOrEqual(s.high, kcal * 0.99)
                    if s.shown == .low {
                        XCTAssertLessThanOrEqual(s.high / s.low, 2.2, "\(kcal) kcal \(c)")
                    } else {
                        XCTAssertLessThanOrEqual(s.high / s.low, 1.6, "\(kcal) kcal \(c)")
                        XCTAssertGreaterThanOrEqual(kcal - s.low, 60 - 1e-9, "\(kcal)")
                        XCTAssertGreaterThanOrEqual(s.high - kcal, 60 - 1e-9, "\(kcal)")
                    }
                    let pCap = MealEstimate.maxRatio(confidence: s.shown, protein: true)
                    if s.proteinLow > 0 { XCTAssertLessThanOrEqual(s.proteinHigh, s.proteinLow * pCap + 1e-9) }
                }
            }
        }
        // Text-Einträge folgen derselben Regel.
        let text = MealAnalysis(isFood: true, mealName: "Apfel", items: [], total: Nutrients(kcal: 90, protein: 0, carbs: 22, fat: 0),
                                confidence: "medium", gainTip: "", note: "")
        XCTAssertEqual(MealEstimate.span(for: text).shown, .low)
    }

    // MARK: G-15-Hebel 4: Bei „niedrig“ steht immer die Frage

    func testLowAlwaysShowsTheQuestion() {
        // Kleiner Teller, den die KI „mittel“ ohne Frage einstuft: Die Mindestbreite macht ihn „niedrig“, also Portionsfrage.
        let snack = plate("medium", uncertainty: "none", kcal: 180, protein: 5)
        XCTAssertEqual(PlateQuestion.pick(for: snack), .none)
        XCTAssertEqual(PlateQuestion.pick(for: snack, includingSmallPortions: true), .portion)
        // Auch bei „hoch“ und sehr kleiner Menge.
        XCTAssertEqual(PlateQuestion.pick(for: plate("high", uncertainty: "none", kcal: 100, protein: 1),
                                          includingSmallPortions: true), .portion)
        // Normaler klarer Teller: weiter keine Frage (höchstens 4 von 10 Tellern mit Frage).
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: "none", kcal: 700), includingSmallPortions: true), .none)
        XCTAssertEqual(PlateQuestion.pick(for: plate("high", uncertainty: "none", kcal: 700), includingSmallPortions: true), .none)
        // Eine Frage der KI bleibt, wie sie ist.
        XCTAssertEqual(PlateQuestion.pick(for: plate("medium", uncertainty: "fat", kcal: 150), includingSmallPortions: true), .fat)
        XCTAssertEqual(PlateQuestion.pick(for: plate("low", uncertainty: "none", kcal: 700), includingSmallPortions: true), .portion)
        // Jede „niedrig“-Stufe im Foto-Ergebnis hat damit eine Frage.
        for kcal in stride(from: 40.0, through: 1200, by: 40) {
            for (c, u) in [("high", "none"), ("medium", "none"), ("medium", "portion"), ("low", "none")] {
                let a = plate(c, uncertainty: u, kcal: kcal, protein: kcal / 25)
                let q = PlateQuestion.pick(for: a, includingSmallPortions: true)
                let s = MealEstimate.plateSpan(kcal: kcal, protein: kcal / 25, confidence: Confidence(c), mixedDish: false,
                                               question: q, state: .open)
                if s.shown == .low { XCTAssertNotEqual(q, .none, "\(kcal) \(c)") }
            }
        }
    }
}
