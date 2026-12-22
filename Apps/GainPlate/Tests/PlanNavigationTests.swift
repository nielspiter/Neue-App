import XCTest
import PhotoCore
@testable import GainPlate

/// Navigationskarte Fassung 3, Teil F Schritt 1, 2 und 6: Routenvertrag, Einstellungssuche mit Schutz,
/// Wochenplan ohne passendes Gericht, Einzahl im Wochenbudget, Zielweg im Rückblick, „Gilt ab …“.
final class PlanNavigationTests: XCTestCase {
    private func plan(ed: Bool = false, appetite: String = "easy", weight: String = "66") -> GainPlan {
        GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "both", "sex": "male", "birthYear": "1995", "height": "182", "weight": weight, "target": "74",
            "activity": "medium", "trainingDays": "4", "appetite": appetite, "edHistory": ed ? "yes" : "no"
        ]))
    }

    // MARK: Routenvertrag

    func testEveryRouteHasOneEditorAndTexts() {
        let keys = FunctionRoute.all.map(\.key)
        XCTAssertEqual(Set(keys).count, keys.count, "Schlüssel doppelt")
        let ids = FunctionRoute.all.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "Funktionsnummer doppelt")
        for route in FunctionRoute.all {
            XCTAssertFalse(route.title.hasPrefix("plan3.") || route.title.hasPrefix("own4."), "Titel fehlt: \(route.key)")
            XCTAssertFalse(route.keywords.hasPrefix("plan3.") || route.keywords.hasPrefix("own4."),
                           "Suchwörter fehlen: \(route.key)")
            XCTAssertFalse(route.path.isEmpty)
            for link in route.links { XCTAssertFalse(link.title.hasPrefix("plan3."), link.rawValue) }
        }
        for page in SettingsPage.allCases {
            XCTAssertFalse(page.title.hasPrefix("plan3.") || page.title.hasPrefix("own4."), "Seitentitel fehlt: \(page.rawValue)")
            XCTAssertFalse(page.purpose.hasPrefix("plan3.") || page.purpose.hasPrefix("own4."),
                           "Zweck-Zeile fehlt: \(page.rawValue)")
        }
    }

    func testEveryAreaHasRoutesAndAppDataPagesAreUnique() {
        for area in SettingsIndex.Area.allCases {
            XCTAssertFalse(SettingsIndex.routes(in: area).isEmpty, area.rawValue)
            let pages = SettingsIndex.pages(in: area)
            XCTAssertEqual(Set(pages).count, pages.count, area.rawValue)
        }
        XCTAssertEqual(SettingsIndex.pages(in: .connections), [.health, .widgets, .siri],
                       "GP-0370: ohne ausgelieferte Uhr-App keine Uhr-Seite")
        // Jeder Bereich gehört zu genau einem Reiter, und die App-Karte zeigt alle fünf Reiter.
        XCTAssertEqual(SettingsIndex.Tab.allCases.count, 5)
        XCTAssertTrue(SettingsIndex.areas(of: .plan).contains(.goalFine))
        XCTAssertTrue(SettingsIndex.areas(of: .diary).contains(.diaryDisplay))
        XCTAssertTrue(SettingsIndex.Area.connections.path.contains(SettingsIndex.Tab.plan.title))
    }

    // MARK: Suche

    func testSearchFindsSettingsOutsideAppDataToo() {
        XCTAssertTrue(SettingsIndex.search("").isEmpty)
        XCTAssertEqual(SettingsIndex.search("Hand").first?.key, "diaryHand")
        XCTAssertEqual(SettingsIndex.search("diaryHand").count, 0, "Schlüssel sind keine Suchwörter")
        // F9: „Backup“ führt zuerst zum einen Import, „Sicherung erstellen“ bleibt auffindbar.
        XCTAssertEqual(SettingsIndex.search("backup").first?.key, "restore")
        XCTAssertEqual(SettingsIndex.search("backup").first?.editor, .restore)
        XCTAssertTrue(SettingsIndex.search("backup").contains { $0.key == "backupCreate" })
        XCTAssertEqual(SettingsIndex.search("TDEE").map(\.editor).first, .goalFine)
        XCTAssertEqual(SettingsIndex.search("TDEE").first?.anchor, "expenditure")
    }

    func testProtectionHidesRoutesBeforeSearch() {
        let normal = SettingsAudience()
        let protected = SettingsAudience(protection: true)
        XCTAssertTrue(SettingsIndex.search("budget", for: normal).contains { $0.key == "budget" })
        XCTAssertFalse(SettingsIndex.search("budget", for: protected).contains { $0.key == "budget" })
        XCTAssertFalse(SettingsIndex.routes(in: .foodFine, for: protected).contains { $0.key == "ideas" })
        XCTAssertTrue(SettingsIndex.routes(in: .foodFine, for: protected).contains { $0.key == "planPrefs" })
        // Aus dem Plan abgeleitet: Essstörung in der Vorgeschichte = Schutzfall.
        XCTAssertTrue(SettingsAudience.current(plan: plan(ed: true)).protection)
        XCTAssertFalse(SettingsAudience.current(plan: plan()).protection)
        XCTAssertTrue(SettingsAudience.current(plan: plan(appetite: "hard")).littleAppetite)
        // Jede Sichtbarkeit lässt den Normalfall zu.
        for route in FunctionRoute.all { XCTAssertTrue(route.visibility.allows(normal), route.key) }
    }

    // MARK: Kleine Berichtigungen

    func testWeekPlanNamesSlotsWithoutDish() {
        XCTAssertTrue(WeekPlan.missingSlots(appetite: nil, excluding: []).isEmpty)
        let all = Set(FoodExclusion.allCases)
        let missing = WeekPlan.missingSlots(appetite: nil, excluding: all)
        for slot in PlanDish.Slot.allCases {
            XCTAssertEqual(missing.contains(slot), WeekPlan.options(slot: slot, appetite: nil, excluding: all).isEmpty)
        }
        // Seit G-43 (pflanzliche Gerichte ohne Gluten und Nüsse) bleibt selbst bei allen Ausschlüssen jeder Platz belegt.
        XCTAssertTrue(missing.isEmpty)
        // Der Plan lässt genau diese Plätze weg.
        let week = WeekPlan.make(kcalTarget: 2800, appetite: nil, excluding: all)
        for slot in missing {
            XCTAssertFalse(week.days.contains { day in day.dishes.contains { $0.slot == slot } })
        }
    }

    func testSwapsBelongToTheirWeek() {
        XCTAssertEqual(WeekPlan.swaps(from: "2026-49|2-1=bolognese;0-0=pancakes", weekKey: "2026-49"),
                       ["2-1": "bolognese", "0-0": "pancakes"])
        XCTAssertTrue(WeekPlan.swaps(from: "2026-48|2-1=bolognese", weekKey: "2026-49").isEmpty)
        XCTAssertTrue(WeekPlan.swaps(from: "", weekKey: "2026-49").isEmpty)
    }

    func testBudgetLoggedUsesSingular() {
        let one = BudgetText.logged(kcal: "2.100", days: 1)
        let three = BudgetText.logged(kcal: "6.300", days: 3)
        XCTAssertNotEqual(one, three)
        XCTAssertFalse(one.contains("1 Tagen"))
        XCTAssertFalse(one.contains("1 days"))
        XCTAssertTrue(three.contains("3"))
    }

    func testReviewGoalNamesItsStart() throws {
        var p = plan()
        p.startDate = Date(timeIntervalSince1970: 1_790_000_000)
        let earlier = p.startDate.addingTimeInterval(-200 * 86_400)
        // Trend kaum über dem Startgewicht: fast 0 % des Wegs, obwohl der Zeitraum +4,8 kg zeigen kann.
        let line = try XCTUnwrap(ReviewGoal.line(plan: p, trendKg: p.startWeight + 0.1, periodStart: earlier))
        XCTAssertTrue(line.periodStartsEarlier)
        XCTAssertEqual(line.startKg, p.startWeight)
        XCTAssertLessThan(line.progress, 0.05)
        let later = try XCTUnwrap(ReviewGoal.line(plan: p, trendKg: p.startWeight + p.totalGain / 2, periodStart: p.startDate))
        XCTAssertFalse(later.periodStartsEarlier)
        XCTAssertEqual(later.progress, 0.5, accuracy: 0.01)
        XCTAssertFalse(ReviewGoal.text(later, percent: "≈ 50").hasPrefix("plan3."))
    }

    func testGoalEditorSaysWhenItApplies() {
        let now = Date(timeIntervalSince1970: 1_796_000_000)
        let day = now.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated))
        XCTAssertTrue(GoalText.validFrom(restart: false, now: now).contains(day))
        XCTAssertNotEqual(GoalText.validFrom(restart: false, now: now), GoalText.validFrom(restart: true, now: now))
    }
}
