import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Gegenlesen Wiederwert 1: G-12 (Waage und Essen getrennt), G-13 (Strichcode mit Menge), G-14 (Schutzfälle).
final class ProtectionTests: XCTestCase {
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    private func plan(weight: String, ed: String) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "180",
            "weight": weight, "target": "75", "edHistory": ed
        ]))
    }

    /// Kein Zuwachs über 3 Wochen, jeden Tag oder an `loggedDays` Tagen etwas eingetragen.
    private func check(_ plan: GainPlan, perWeek: Double, loggedDays: Int = 22) -> WeeklyCheck? {
        let now = Date()
        let start = plan.startWeight
        let entries = stride(from: 21, through: 0, by: -7).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: start + perWeek * Double(21 - d) / 7)
        }
        let mealDates = (0..<loggedDays).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, now: now)
    }

    // MARK: G-14 Schutzfälle

    /// Die vier Fälle und was wo erscheinen darf (Tabelle in SOLL.md, „Schutzfälle (G-14)“).
    func testProtectionCasesAndWhatMayAppear() {
        let none = plan(weight: "65", ed: "no")
        let low = plan(weight: "50", ed: "no")
        let ed = plan(weight: "65", ed: "yes")
        let both = plan(weight: "50", ed: "skip")
        XCTAssertEqual(Protection(plan: none), .none)
        XCTAssertEqual(Protection(plan: low), .lowBMI)
        XCTAssertEqual(Protection(plan: ed), .edCaution)
        XCTAssertEqual(Protection(plan: both), .both)
        XCTAssertEqual(Protection(plan: nil), .none)

        // Ohne Schutzfall: alles wie gehabt, kein Hinweis.
        XCTAssertTrue(Protection.allowsFoodSuggestions(plan: none))
        XCTAssertTrue(Protection.allowsGoalSuggestion(plan: none))
        XCTAssertTrue(Protection.allowsEatMoreNudges(plan: none))
        XCTAssertTrue(Protection.allowsGoalCelebration(plan: none))
        XCTAssertFalse(Protection.showsSafetyNote(plan: none))
        XCTAssertTrue(Protection.none.safetyTexts.isEmpty)

        for p in [low, ed, both] {
            // Erster Start, Profil und „Heute“: Hinweis. „Heute“: keine Idee, kein „Als gegessen eintragen“, keine Rest-kcal.
            XCTAssertTrue(Protection.showsSafetyNote(plan: p))
            XCTAssertFalse(Protection.allowsFoodSuggestions(plan: p))
            // Wochen-Abgleich: nie ein neues Ziel.
            XCTAssertFalse(Protection.allowsGoalSuggestion(plan: p))
        }
        // „Teller aufwerten“, Zunehm-Tipp und Feier: nur bei Essstörung nicht.
        XCTAssertTrue(Protection.allowsEatMoreNudges(plan: low))
        XCTAssertFalse(Protection.allowsEatMoreNudges(plan: ed))
        XCTAssertFalse(Protection.allowsEatMoreNudges(plan: both))
        XCTAssertTrue(Protection.allowsGoalCelebration(plan: low))
        XCTAssertFalse(Protection.allowsGoalCelebration(plan: ed))
        XCTAssertFalse(Protection.allowsGoalCelebration(plan: both))
        // Hinweis-Text: bei beiden Fällen beide Sätze.
        XCTAssertEqual(Protection.lowBMI.safetyTexts, [T("safety.lowBMI")])
        XCTAssertEqual(Protection.edCaution.safetyTexts, [T("safety.ed")])
        XCTAssertEqual(Protection.both.safetyTexts, [T("safety.lowBMI"), T("safety.ed")])
    }

    func testProtectionStaysAfterGoalChangeAndFollowsANewQuestionnaire() {
        // Spätere Zieländerung im Profil (Kalorien, Eiweiß, Trainingstage): der Schutz bleibt.
        var changed = plan(weight: "65", ed: "yes")
        changed.kcalTarget += 300
        changed.proteinTarget += 20
        changed.trainingWeekdays = [2, 4]
        changed.trainingExtraKcal = 200
        XCTAssertEqual(Protection(plan: changed), .edCaution)
        XCTAssertFalse(Protection.allowsFoodSuggestions(plan: changed))
        XCTAssertFalse(Protection.allowsGoalSuggestion(plan: changed))
        // „Plan neu erstellen“: der neue Fragebogen entscheidet neu.
        XCTAssertEqual(Protection(plan: plan(weight: "65", ed: "no")), .none)
        XCTAssertEqual(Protection(plan: plan(weight: "50", ed: "no")), .lowBMI)
    }

    func testWeeklyCheckNeverSuggestsAGoalInProtectionCases() {
        for p in [plan(weight: "50", ed: "no"), plan(weight: "65", ed: "yes"), plan(weight: "50", ed: "skip")] {
            // Kein Zuwachs würde sonst „mehr essen“ vorschlagen, starker Zuwachs „weniger“.
            for perWeek in [0.0, 1.0] {
                let c = check(p, perWeek: perWeek)
                XCTAssertEqual(c?.kind, .protected, "\(Protection(plan: p)), \(perWeek)")
                XCTAssertEqual(c?.deltaKcal, 0)
                XCTAssertEqual(c?.newTarget, p.kcalTarget)
                XCTAssertEqual(c?.suggestsChange, false)
                XCTAssertEqual(c.map { $0.applied(to: p) }, p)
            }
            // Schutz geht auch vor der Lücken-Regel.
            XCTAssertEqual(check(p, perWeek: 0, loggedDays: 2)?.kind, .protected)
        }
        // Gegenprobe ohne Schutzfall: derselbe Verlauf ergibt einen Vorschlag.
        XCTAssertEqual(check(plan(weight: "65", ed: "no"), perWeek: 0)?.kind, .raise)
    }

    // MARK: G-12 Waage und Essen getrennt

    func testWeeklyFactsShowScaleAndOnlyWhatIsLogged() throws {
        let cal = Calendar.current
        let now = Date()
        func ago(_ d: Int) -> Date { cal.date(byAdding: .day, value: -d, to: now) ?? now }
        // 6 Wiegungen über 3 Wochen, +0,4 kg.
        let weights: [(date: Date, kg: Double)] = [(ago(21), 65.0), (ago(17), 65.1), (ago(13), 65.0), (ago(9), 65.2),
                                                   (ago(4), 65.3), (ago(0), 65.4)]
        // An 4 Tagen etwas eingetragen, an einem davon dreimal: zählt als ein Tag, und nur als „erfasst“.
        let meals = [ago(0), ago(0), ago(0), ago(3), ago(8), ago(15)]
        let facts = try XCTUnwrap(WeeklyFacts.make(weights: weights, mealDates: meals, now: now))
        XCTAssertEqual(facts.weighIns, 6)
        XCTAssertEqual(facts.changeKg, 0.4)
        XCTAssertEqual(facts.spanDays, 21)
        XCTAssertEqual(facts.periodDays, 22)
        XCTAssertEqual(facts.loggedDays, 4)
        XCTAssertEqual(facts.unknownDays, 18)

        // Auch ohne Vorschlag (zu kurzer Zeitraum) gibt es die Angabe zur Waage.
        let short: [(date: Date, kg: Double)] = [(ago(5), 65.0), (ago(0), 65.3)]
        XCTAssertNil(WeeklyCheck.evaluate(plan: plan(weight: "65", ed: "no"), weights: short, mealDates: [], now: now))
        let shortFacts = try XCTUnwrap(WeeklyFacts.make(weights: short, mealDates: [], now: now))
        XCTAssertEqual(shortFacts.changeKg, 0.3)
        XCTAssertEqual(shortFacts.loggedDays, 0)
        // Eine Wiegung: nur der Wert, kein Verlauf. Keine Wiegung: keine Angabe.
        let single = WeeklyFacts.make(weights: [(date: ago(1), kg: 65.0)], mealDates: [], now: now)
        XCTAssertNotNil(single)
        XCTAssertNil(single?.changeKg)
        XCTAssertEqual(single?.lastKg, 65.0)
        XCTAssertNil(WeeklyFacts.make(weights: [], mealDates: meals, now: now))
    }

    func testWeeklyCheckNeverConcludesTheGoalWasEatenFromTheDayCount() {
        let p = plan(weight: "65", ed: "no")
        // Mehr eingetragene Tage ändern den Vorschlag nicht: er kommt allein von der Waage.
        let half = check(p, perWeek: 0, loggedDays: 12)
        let all = check(p, perWeek: 0)
        XCTAssertEqual(half?.kind, .raise)
        XCTAssertEqual(all?.kind, .raise)
        XCTAssertEqual(half?.deltaKcal, all?.deltaKcal)
        // Kein Text schließt aus der Zahl der Tage auf „Ziel gegessen“.
        for key in ["weekly.basis", "weekly.gaps", "weekly.gaps.d", "weekly.food", "weekly.food.all", "weekly.keep"] {
            let text = T(key).lowercased()
            XCTAssertFalse(text.contains("ob du dein bisheriges ziel gegessen"), key)
            XCTAssertFalse(text.contains("whether you ate your current goal"), key)
        }
    }

    // MARK: G-13 Strichcode mit Menge

    @MainActor
    func testBarcodeBooksTheEatenAmountNotThe100GramValue() throws {
        let ctx = try context()
        let oats = FoodProduct(id: "4000000000001", name: "Haferflocken", brand: "X", kcal100: 368, protein100: 12.5,
                               carbs100: 58.7, fat100: 7, servingGrams: 45)
        let meal = oats.diaryMeal(amount: 250)
        ctx.insert(meal)
        XCTAssertEqual(meal.kcal, 920)          // 2,5 × 368
        XCTAssertEqual(meal.protein, 31)        // 2,5 × 12,5 = 31,25 → 31
        XCTAssertEqual(meal.carbs, 147)         // 146,75 → 147
        XCTAssertEqual(meal.fat, 18)            // 17,5 → 18
        XCTAssertTrue(meal.name.contains("250 g"), meal.name)
        XCTAssertEqual(meal.items.first?.grams, 250)
        XCTAssertEqual(meal.items.first?.kcal, 920)
        XCTAssertEqual(meal.origin, .package)
        XCTAssertFalse(meal.isEstimate)
        XCTAssertNotEqual(meal.kcal, oats.kcal100, "nicht der 100-g-Wert")

        // Portions-Knopf: nimmt die Portion laut Packung, gebucht wird genau diese Menge.
        XCTAssertEqual(oats.presetAmounts, [45, 90, 100])
        XCTAssertEqual(oats.defaultGrams, 45)
        let serving = oats.diaryMeal(amount: oats.presetAmounts[0])
        ctx.insert(serving)
        XCTAssertEqual(serving.kcal, 165)       // 165,6 → auf 5 gerundet
        XCTAssertTrue(serving.name.contains("45 g"), serving.name)
        // Ohne Portion auf der Packung nur 100.
        let plain = FoodProduct(id: "1", name: "Reis", brand: "", kcal100: 350, protein100: 7, carbs100: 77, fat100: 1,
                                servingGrams: nil)
        XCTAssertEqual(plain.presetAmounts, [100])
        // Eigenes Gericht: dieselbe Rechnung für die Zutat.
        XCTAssertEqual(oats.item(amount: 250).kcal, 920)
        XCTAssertEqual(oats.item(amount: 250).grams, 250)
    }

    @MainActor
    func testDrinksShowMillilitres() throws {
        XCTAssertEqual(OpenFoodFacts.unit(servingSize: "250 ml", quantity: nil), .milliliters)
        XCTAssertEqual(OpenFoodFacts.unit(servingSize: nil, quantity: "1 l"), .milliliters)
        XCTAssertEqual(OpenFoodFacts.unit(servingSize: nil, quantity: "33 cl"), .milliliters)
        XCTAssertEqual(OpenFoodFacts.unit(servingSize: "30 g", quantity: "1 l"), .grams, "Portion zuerst")
        XCTAssertEqual(OpenFoodFacts.unit(servingSize: "1 Stück", quantity: "500 g"), .grams)
        XCTAssertEqual(OpenFoodFacts.unit(servingSize: nil, quantity: nil), .grams)

        let json = #"{"code":"4000000000002","status":1,"product":{"product_name":"Vollmilch","serving_size":"250 ml","quantity":"1 l","nutriments":{"energy-kcal_100g":64,"proteins_100g":3.3}}}"#
        let milk = try XCTUnwrap(OpenFoodFacts.parseProductResponse(Data(json.utf8)))
        XCTAssertEqual(milk.unit, .milliliters)
        XCTAssertEqual(milk.servingGrams, 250)
        XCTAssertEqual(milk.amountText(100), "100 ml")
        let ctx = try context()
        let glass = milk.diaryMeal(amount: 250)
        ctx.insert(glass)
        XCTAssertEqual(glass.kcal, 160)         // 2,5 × 64, 1 ml = 1 g
        XCTAssertTrue(glass.name.contains("250 ml"), glass.name)
    }

    /// Phasen-Pille auf „Heute“: „Aufbau“ nur ohne Schutzfall, sonst neutral „Dein Plan“ (kein Druck-Wort).
    func testPhaseBadgeIsNeutralInProtectionCases() {
        let none = plan(weight: "65", ed: "no")
        let low = plan(weight: "50", ed: "no")
        let ed = plan(weight: "65", ed: "yes")
        let both = plan(weight: "50", ed: "skip")
        XCTAssertEqual(Protection.phaseWording(plan: none), .bulk)
        XCTAssertEqual(Protection.phaseWording(plan: low), .neutral)
        XCTAssertEqual(Protection.phaseWording(plan: ed), .neutral)
        XCTAssertEqual(Protection.phaseWording(plan: both), .neutral)

        let after14Days = Calendar.current.date(byAdding: .day, value: 14, to: ed.startDate) ?? ed.startDate
        // Schutzfall ohne Programmzähler (Gegenlesen Aufgaben-2): nur „Dein Plan“, keine Woche.
        XCTAssertEqual(Protection.phaseLabel(plan: ed, on: after14Days), T("astra2.phase.plan"))
        XCTAssertFalse(T("astra2.phase.plan").contains("3"))
        XCTAssertEqual(Protection.phaseLabel(plan: none, on: none.startDate), T("phase.bulk", 1))
        XCTAssertNotEqual(T("astra2.phase.plan"), T("phase.bulk", 3))
        XCTAssertNil(Protection.phaseLabel(plan: nil, on: .now))
        let before = Calendar.current.date(byAdding: .day, value: -1, to: ed.startDate) ?? ed.startDate
        XCTAssertNil(Protection.phaseLabel(plan: ed, on: before))
    }

    /// „Heute“ im Schutzfall (Prüfung 30.11.): keine Serie und keine Zahlen unter „Oft gegessen“; ohne Schutzfall beides.
    func testTodayHidesStreakAndQuickPickNumbersInProtectionCases() {
        let none = plan(weight: "65", ed: "no")
        XCTAssertTrue(Protection.showsStreak(plan: none))
        XCTAssertTrue(Protection.showsQuickPickNumbers(plan: none))
        XCTAssertTrue(Protection.showsStreak(plan: nil))
        XCTAssertTrue(Protection.showsQuickPickNumbers(plan: nil))
        for p in [plan(weight: "50", ed: "no"), plan(weight: "65", ed: "yes"), plan(weight: "50", ed: "skip")] {
            XCTAssertFalse(Protection.showsStreak(plan: p))
            XCTAssertFalse(Protection.showsQuickPickNumbers(plan: p))
        }
    }
}
