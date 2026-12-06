import XCTest
import PhotoCore
@testable import GainPlate

/// Programm (Etappe 1C): Programmstil, Ziele je Wochentag, Wochen-Abgleich je Stil und Schutzfälle.
final class ProgramTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    /// Montag, 30.11.2026, mittags.
    private func monday() throws -> Date {
        try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 12)))
    }

    private func day(_ offset: Int) throws -> Date {
        try XCTUnwrap(cal.date(byAdding: .day, value: offset, to: try monday()))
    }

    private func plan(weight: String = "66", ed: String = "no") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year), "height": "182",
            "weight": weight, "target": "74", "edHistory": ed
        ]))
    }

    private var longAgo: Date { Date(timeIntervalSince1970: 0) }

    // MARK: Alte Pläne

    /// Ein Plan, wie ihn ältere Fassungen gespeichert haben (ohne Programm-Felder), lässt sich lesen und bleibt geführt.
    func testOldPlanJSONWithoutProgramFieldsDecodes() throws {
        let json = """
        {"goal":"both","sex":"male","age":27,"heightCm":182,"startWeight":66,"targetWeight":74,
         "activityFactor":1.55,"kcalTarget":2900,"proteinTarget":119,"carbsTarget":380,"fatTarget":90,
         "weeklyGainKg":0.3,"startDate":786000000,"lowBMI":false,"edCaution":false,"appetite":"hard",
         "trainingWeekdays":[2,4,6],"trainingExtraKcal":250}
        """
        let plan = try JSONDecoder().decode(GainPlan.self, from: Data(json.utf8))
        XCTAssertEqual(plan.style, .guided)
        XCTAssertNil(plan.dayTargets)
        XCTAssertTrue(plan.usesSameTargetsEveryDay)
        let monday = try monday()
        let tuesday = try day(1)
        XCTAssertEqual(plan.kcalTarget(on: monday, calendar: cal), 3150)
        XCTAssertEqual(plan.kcalTarget(on: tuesday, calendar: cal), 2900)
        XCTAssertEqual(plan.proteinTarget(on: monday, calendar: cal), 119)
        XCTAssertEqual(plan.fatTarget(on: monday, calendar: cal), 90)
        // Zusätzliche kcal an Trainingstagen gehen in die Kohlenhydrate (250 / 4 ≈ 63 g).
        XCTAssertEqual(plan.carbsTarget(on: monday, calendar: cal), 443)
        XCTAssertEqual(plan.carbsTarget(on: tuesday, calendar: cal), 380)

        // Ein unbekannter Stil aus einer späteren Fassung macht den Plan nicht unlesbar.
        let future = json.replacingOccurrences(of: "\"appetite\":\"hard\"", with: "\"appetite\":\"hard\",\"programStyle\":\"later\"")
        let decoded = try JSONDecoder().decode(GainPlan.self, from: Data(future.utf8))
        XCTAssertEqual(decoded.style, .guided)
    }

    func testProgramSurvivesSaving() throws {
        var p = plan()
        p.setStyle(.manual, now: longAgo)
        p.setSameTargetsEveryDay(false, from: 2)
        p.updateDay(weekday: 2) { $0.kcal = 3300 }
        let back = try JSONDecoder().decode(GainPlan.self, from: JSONEncoder().encode(p))
        XCTAssertEqual(back.dayTargets, p.dayTargets)
        XCTAssertEqual(back.sameTargetsEveryDay, false)
        XCTAssertEqual(back.style, .manual)
        XCTAssertEqual(back.kcalTarget(on: try monday(), calendar: cal), 3300)
    }

    // MARK: Rechnung

    func testMacrosFromProteinPerKgAndCarbShareKeepFatFloor() {
        let m = ProgramRules.macros(kcal: 3000, proteinPerKg: 2.0, carbShare: 0.6, weightKg: 66)
        XCTAssertEqual(m.protein, 132)
        XCTAssertEqual(m.fat, 110)
        XCTAssertEqual(m.carbs, 371)
        // Alles in Kohlenhydrate verlangt: Fett bleibt bei 0,6 g je kg (66 × 0,6 ≈ 40 g).
        let allCarbs = ProgramRules.macros(kcal: 3000, proteinPerKg: 2.0, carbShare: 1.0, weightKg: 66)
        XCTAssertEqual(allCarbs.fat, 40)
        XCTAssertEqual(allCarbs.carbs, 529)
        XCTAssertLessThan(ProgramRules.maxCarbShare(kcal: 3000, proteinPerKg: 2.0, weightKg: 66), 1)
        // Eiweiß bleibt im erlaubten Bereich 1,2 bis 2,5 g je kg.
        XCTAssertEqual(ProgramRules.macros(kcal: 3000, proteinPerKg: 4, carbShare: 0.5, weightKg: 60).protein, 150)
        XCTAssertEqual(ProgramRules.macros(kcal: 3000, proteinPerKg: 0.5, carbShare: 0.5, weightKg: 60).protein, 72)
    }

    // MARK: Ziele je Wochentag

    func testManualProgramHasOwnTargetsPerWeekday() throws {
        var p = plan()
        p.setStyle(.manual, now: longAgo)
        p.setSameTargetsEveryDay(false, from: 2)
        p.updateDay(weekday: 2) { target in
            target.kcal = 3400
            target.proteinPerKg = 2.0
            target.carbShare = 0.6
        }
        let monday = try monday()
        let tuesday = try day(1)
        XCTAssertEqual(p.kcalTarget(on: monday, calendar: cal), 3400)
        XCTAssertEqual(p.proteinTarget(on: monday, calendar: cal), 132)
        let m = p.targets(on: monday, calendar: cal)
        XCTAssertEqual(m, ProgramRules.macros(kcal: 3400, proteinPerKg: 2.0, carbShare: 0.6, weightKg: 66))
        XCTAssertEqual(p.carbsTarget(on: monday, calendar: cal), m.carbs)
        XCTAssertEqual(p.fatTarget(on: monday, calendar: cal), m.fat)
        // Dienstag bleibt beim Startwert aus dem Plan.
        XCTAssertEqual(p.kcalTarget(on: tuesday, calendar: cal), p.kcalTarget)
        // Manuell gibt es keinen Trainingstag-Zuschlag.
        p.trainingWeekdays = [2]
        p.trainingExtraKcal = 300
        XCTAssertFalse(p.isTrainingDay(monday, calendar: cal))
        XCTAssertEqual(p.kcalTarget(on: monday, calendar: cal), 3400)
    }

    func testSameTargetsEveryDayChangesAllDaysButNotLockedOnes() throws {
        var p = plan()
        p.setStyle(.manual, now: longAgo)
        XCTAssertTrue(p.usesSameTargetsEveryDay)
        p.updateDay(weekday: 2) { $0.kcal = 3100 }
        for offset in 0..<7 {
            XCTAssertEqual(p.kcalTarget(on: try day(offset), calendar: cal), 3100)
        }
        // Je Wochentag: Montag sperren, dann lässt „Alle Tage zurücksetzen“ ihn in Ruhe.
        p.setSameTargetsEveryDay(false, from: 2)
        p.updateDay(weekday: 3) { $0.kcal = 3500 }
        p.setLocked(true, weekday: 2)
        p.updateDay(weekday: 2) { $0.kcal = 2000 }
        XCTAssertEqual(p.kcalTarget(on: try monday(), calendar: cal), 3100, "gesperrter Tag bleibt")
        p.resetAllDays()
        XCTAssertEqual(p.kcalTarget(on: try monday(), calendar: cal), 3100, "gesperrter Tag bleibt beim Zurücksetzen")
        XCTAssertEqual(p.kcalTarget(on: try day(1), calendar: cal), p.kcalTarget, "Dienstag zurück auf den Plan")
        // Zurück auf gleiche Ziele: alle Tage wie der gewählte Tag, keine Sperre mehr.
        p.setSameTargetsEveryDay(true, from: 2)
        XCTAssertFalse(p.dayTarget(weekday: 2).locked)
        XCTAssertEqual(p.kcalTarget(on: try day(3), calendar: cal), 3100)
    }

    func testCooperativeKeepsAppCaloriesWithTrainingExtraAndUserMacros() throws {
        var p = plan()
        p.trainingWeekdays = [2]
        p.trainingExtraKcal = 200
        p.setStyle(.cooperative, now: longAgo)
        // Mit Trainingstagen sind die Tage verschieden: gleich „je Wochentag“.
        XCTAssertFalse(p.usesSameTargetsEveryDay)
        p.updateDay(weekday: 2) { $0.proteinPerKg = 2.2 }
        let monday = try monday()
        XCTAssertEqual(p.kcalTarget(on: monday, calendar: cal), p.kcalTarget + 200)
        XCTAssertEqual(p.kcalTarget(on: try day(1), calendar: cal), p.kcalTarget)
        XCTAssertEqual(p.proteinTarget(on: monday, calendar: cal), (2.2 * 66).rounded())
        // Die kcal eines Tages setzt im kooperativen Programm GainPlate, nicht der Tag.
        p.updateDay(weekday: 2) { $0.kcal = 5000 }
        XCTAssertEqual(p.kcalTarget(on: monday, calendar: cal), p.kcalTarget + 200)
    }

    func testDaysBeforeTheSwitchKeepTheGuidedTargets() throws {
        var p = plan()
        p.setStyle(.manual, now: try day(1))
        p.updateDay(weekday: 2) { $0.kcal = 4000 }
        XCTAssertEqual(p.kcalTarget(on: try monday(), calendar: cal), p.kcalTarget, "Verlauf nicht umschreiben")
        XCTAssertEqual(p.kcalTarget(on: try day(7), calendar: cal), 4000)
    }

    // MARK: Wochen-Abgleich je Stil

    /// Kein Zuwachs über 3 Wochen, jeden Tag etwas eingetragen.
    private func check(_ plan: GainPlan, perWeek: Double = 0) -> WeeklyCheck? {
        let now = Date()
        let start = plan.startWeight
        let entries = stride(from: 21, through: 0, by: -7).map { d -> (date: Date, kg: Double) in
            (date: now.addingTimeInterval(Double(-d) * 86_400), kg: start + perWeek * Double(21 - d) / 7)
        }
        let mealDates = (0..<22).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: now) }
        return WeeklyCheck.evaluate(plan: plan, weights: entries, mealDates: mealDates, now: now)
    }

    func testGuidedStillSuggests() {
        XCTAssertEqual(check(plan())?.kind, .raise)
    }

    func testManualNeverSuggestsAndShowsFactsOnly() throws {
        var p = plan()
        p.setStyle(.manual, now: longAgo)
        for perWeek in [0.0, 1.0] {
            let c = try XCTUnwrap(check(p, perWeek: perWeek))
            XCTAssertEqual(c.kind, .manualProgram)
            XCTAssertFalse(c.suggestsChange)
            XCTAssertEqual(c.deltaKcal, 0)
            XCTAssertEqual(c.applied(to: p), p)
        }
    }

    func testCooperativeOnlyChangesCalories() throws {
        var p = plan()
        p.setStyle(.cooperative, now: longAgo)
        p.updateDay(weekday: 2) { $0.proteinPerKg = 2.0 }
        let c = try XCTUnwrap(check(p))
        XCTAssertEqual(c.kind, .raise)
        let applied = c.applied(to: p)
        XCTAssertEqual(applied.kcalTarget, p.kcalTarget + c.deltaKcal)
        XCTAssertEqual(applied.dayTargets, p.dayTargets, "Eiweiß je kg und Verhältnis bleiben beim Nutzer")
        XCTAssertEqual(applied.style, .cooperative)
        let monday = try monday()
        XCTAssertEqual(applied.kcalTarget(on: monday, calendar: cal), p.kcalTarget(on: monday, calendar: cal) + c.deltaKcal)
        XCTAssertEqual(applied.proteinTarget(on: monday, calendar: cal), p.proteinTarget(on: monday, calendar: cal))
    }

    /// Schutz geht vor, in jedem Stil: nie ein automatischer Vorschlag, und „Übernehmen“ ändert nichts.
    func testProtectionBlocksIncreasesInEveryStyle() throws {
        for (weight, ed) in [("50", "no"), ("66", "yes"), ("50", "skip")] {
            for style in ProgramStyle.allCases {
                var p = plan(weight: weight, ed: ed)
                XCTAssertTrue(Protection(plan: p).isActive)
                p.setStyle(style, now: longAgo)
                let c = try XCTUnwrap(check(p))
                XCTAssertEqual(c.kind, .protected, "\(style)")
                XCTAssertEqual(c.deltaKcal, 0)
                XCTAssertEqual(c.applied(to: p), p)
            }
        }
    }

    /// Im Schutzfall darf der Nutzer seine Ziele selbst ändern (mit Hinweis); der Plan übernimmt die Änderung.
    func testUserMayChangeTargetsInProtectionCase() throws {
        var p = plan(weight: "66", ed: "yes")
        p.setStyle(.manual, now: longAgo)
        p.updateDay(weekday: 2) { $0.kcal = 2600 }
        XCTAssertEqual(p.kcalTarget(on: try monday(), calendar: cal), 2600)
        XCTAssertTrue(Protection.showsSafetyNote(plan: p))
    }
}
