import XCTest
@testable import GainPlate

/// GP-0118: Tageswertung 1 bis 10 (Regel `NewDayScore`). Nur vorhandene Werte, bei zu wenig Daten keine Zahl,
/// beim Zunehmen ist ein Plus über dem Ziel kein Abzug, nie im Schutzfall.
final class Z2Gp0118DayScoreTests: XCTestCase {
    private func input(kcal: Double = 2000, protein: Double = 120, carbs: Double = 250, fat: Double = 70,
                       kcalTarget: Double? = 2000, proteinTarget: Double? = 120,
                       carbsTarget: Double? = 250, fatTarget: Double? = 70,
                       meals: Int = 3, budget: Bool = false, plan: Bool = true) -> NewDayScore.Input {
        NewDayScore.Input(eaten: Nutrients(kcal: kcal, protein: protein, carbs: carbs, fat: fat),
                          kcalTarget: kcalTarget, proteinTarget: proteinTarget,
                          carbsTarget: carbsTarget, fatTarget: fatTarget,
                          mealCount: meals, isBudget: budget, hasPlan: plan)
    }

    func testAllOnTargetIsTen() {
        XCTAssertEqual(NewDayScore.score(input()), 10)
    }

    func testTooLittleDataHasNoNumber() {
        XCTAssertNil(NewDayScore.score(input(plan: false)), "ohne Plan nur Ersatz-Ziele: keine Zahl")
        XCTAssertNil(NewDayScore.score(input(meals: 0)), "keine Einträge")
        XCTAssertNil(NewDayScore.score(input(kcal: 0, protein: 0, carbs: 0, fat: 0)), "Einträge ohne Kalorien")
        XCTAssertNil(NewDayScore.score(input(kcalTarget: nil)), "kein Kalorienziel")
        XCTAssertNil(NewDayScore.score(input(kcalTarget: 0)), "Kalorienziel 0")
        XCTAssertNil(NewDayScore.score(input(proteinTarget: 0)), "kein Eiweißziel")
    }

    func testMissingMacroTargetsAreLeftOutNotZero() {
        // 75 % Kalorien, 50 % Eiweiß; ohne Ziele für Kohlenhydrate/Fett: (0,3 + 0,15) / 0,7 → 6,79 → 7.
        XCTAssertEqual(NewDayScore.score(input(kcal: 1500, protein: 60, carbs: 0, fat: 0,
                                               carbsTarget: nil, fatTarget: nil)), 7)
        // Mit Zielen und nichts davon gegessen zählen sie als 0: 0,45 → 5,05 → 5.
        XCTAssertEqual(NewDayScore.score(input(kcal: 1500, protein: 60, carbs: 0, fat: 0)), 5)
    }

    func testUnderTargetRisesWithTheDay() {
        let morning = NewDayScore.score(input(kcal: 500, protein: 30, carbs: 60, fat: 15))
        let evening = NewDayScore.score(input(kcal: 1800, protein: 110, carbs: 230, fat: 65))
        XCTAssertNotNil(morning)
        XCTAssertNotNil(evening)
        XCTAssertLessThan(morning ?? 0, evening ?? 0)
        XCTAssertEqual(NewDayScore.score(input(kcal: 100, protein: 0, carbs: 0, fat: 0)), 1, "nie unter 1")
    }

    func testOverTargetWhenGainingIsNoPenaltyUpTo115() {
        XCTAssertEqual(NewDayScore.share(eaten: 2300, target: 2000, isBudget: false), 1, "115 % beim Zunehmen voll")
        XCTAssertEqual(NewDayScore.score(input(kcal: 2200, protein: 132, carbs: 275, fat: 77)), 10, "110 %")
    }

    func testOverTargetBudgetDropsEarlierThanGain() {
        // 130 % aller Werte: Zunehmen 0,85 → 9; Budget 0,75 → 8.
        let over = input(kcal: 2600, protein: 156, carbs: 325, fat: 91)
        XCTAssertEqual(NewDayScore.score(over), 9)
        var budget = over
        budget.isBudget = true
        XCTAssertEqual(NewDayScore.score(budget), 8)
    }

    func testFarOverNeverBelowHalf() {
        XCTAssertEqual(NewDayScore.share(eaten: 6000, target: 2000, isBudget: false), 0.5)
        XCTAssertEqual(NewDayScore.share(eaten: 6000, target: 2000, isBudget: true), 0.5)
        XCTAssertEqual(NewDayScore.score(input(kcal: 6000, protein: 360, carbs: 750, fat: 210)), 6)
    }

    func testShareRejectsInvalidValues() {
        XCTAssertNil(NewDayScore.share(eaten: 100, target: nil, isBudget: false))
        XCTAssertNil(NewDayScore.share(eaten: 100, target: -5, isBudget: false))
        XCTAssertNil(NewDayScore.share(eaten: .nan, target: 100, isBudget: false))
        XCTAssertEqual(NewDayScore.share(eaten: -50, target: 100, isBudget: false), 0)
    }

    func testAlwaysWithinOneToTen() {
        for kcal in stride(from: 50.0, through: 8000, by: 350) {
            for budget in [false, true] {
                let value = NewDayScore.score(input(kcal: kcal, protein: kcal / 20, carbs: kcal / 8, fat: kcal / 30,
                                                    budget: budget))
                XCTAssertNotNil(value)
                XCTAssertTrue((1...10).contains(value ?? 0), "\(kcal)")
            }
        }
    }

    func testFromSummary() {
        let summary = NewTodaySummary(eaten: Nutrients(kcal: 2000, protein: 120, carbs: 250, fat: 70),
                                      targets: DayTargets(kcal: 2000, protein: 120, carbs: 250, fat: 70),
                                      left: .reached, hasEstimates: false, mealCount: 2, isBudget: false)
        XCTAssertEqual(NewDayScore.score(summary: summary, hasPlan: true), 10)
        XCTAssertNil(NewDayScore.score(summary: summary, hasPlan: false))
    }

    func testOnlyStage2AndNeverInProtection() {
        // GP-0177 (Masterplan Nr. 1, E10): ab Werk aus; die Regel selbst wird mit `enabled: true` geprüft.
        XCTAssertFalse(NewDayScore.enabled)
        XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: .normal))
        XCTAssertTrue(NewDayScore.isShown(stage2: true, gate: .normal, enabled: true))
        XCTAssertFalse(NewDayScore.isShown(stage2: false, gate: .normal), "Stufe 1 unverändert")
        XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: .protectionCase), "Schutzfall: erreicht/noch offen")
        XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: .fewNumbersOnly))
        XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: .littleAppetiteOnly), "sanfte Ansicht ohne Wertung")
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(NewDayScore.isShown(stage2: true, gate: state))
        }
    }

    func testStage2OnlyViaCommonQueries() throws {
        let d = try XCTUnwrap(UserDefaults(suiteName: "test.gp0118.\(UUID().uuidString)"))
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(NewDayScore.isStage2(defaults: d))
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(NewDayScore.isStage2(defaults: d))
    }

    func testTextsCalmAndComplete() {
        let keys = NewDayScoreExplainedView.lineKeys + [
            "ns.day.score.title", "ns.day.score.none", "ns.day.score.how", "ns.day.score.ex.title",
            "ns.day.score.ex.note", "ns.day.score.note"
        ]
        for key in keys {
            let text = T(key)
            XCTAssertNotEqual(text, key, "fehlt: \(key)")
            let lower = text.lowercased()
            for word in ["schlecht", "bad", "zu viel", "too much", "versagt", "failed", "garantiert"] {
                XCTAssertFalse(lower.contains(word), "\(key): \(word)")
            }
        }
        XCTAssertTrue(NewDayScore.spoken(7).contains("7"))
    }
}
