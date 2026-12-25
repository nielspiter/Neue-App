import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// Kopf von „Heute“ (Woche, Noch offen), Gewohnheiten und „Übersicht anpassen“ (Etappe 1A).
final class TodayDashboardTests: XCTestCase {
    /// Behalten, solange der Test läuft: ohne Behälter verlieren eingefügte Einträge ihre Daten.
    private var container: ModelContainer?

    @MainActor
    private func context() throws -> ModelContext {
        let made = try ModelContainer(for: Meal.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        container = made
        return made.mainContext
    }

    /// Gregorianisch in UTC, damit Wochentage nicht von der Zeitzone des Rechners abhängen.
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    /// Mittwoch, 25.11.2026, 12:00 UTC.
    private let wednesday = Date(timeIntervalSince1970: 1_795_608_000)

    private func plan(ed: String = "no", weight: String = "66") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 27
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "both", "sex": "male", "birthYear": String(year), "height": "182",
            "weight": weight, "target": "74", "edHistory": ed
        ]))
    }

    // MARK: Ziele eines Tages

    func testDayTargetsPutTrainingExtraIntoCarbs() {
        var p = plan()
        p.kcalTarget = 3000
        p.proteinTarget = 120
        p.carbsTarget = 400
        p.fatTarget = 90
        p.trainingWeekdays = [4] // Mittwoch
        p.trainingExtraKcal = 200
        let training = DayTargets.make(plan: p, on: wednesday, calendar: cal)
        XCTAssertEqual(training.kcal, 3200)
        XCTAssertEqual(training.protein, 120)
        XCTAssertEqual(training.carbs, 450, "200 kcal Zuschlag = 50 g Kohlenhydrate")
        XCTAssertEqual(training.fat, 90)
        let rest = DayTargets.make(plan: p, on: wednesday.addingTimeInterval(86_400), calendar: cal)
        XCTAssertEqual(rest.kcal, 3000)
        XCTAssertEqual(rest.carbs, 400)
        // Ohne Plan: Ersatzziele, keine Zeilen für Kohlenhydrate und Fett.
        let none = DayTargets.make(plan: nil, on: wednesday, calendar: cal)
        XCTAssertNil(none.carbs)
        XCTAssertNil(none.fat)
    }

    // MARK: Noch offen, nie unter null

    func testRemainingNeverGoesNegative() {
        XCTAssertEqual(RemainingValue.make(value: 1800, target: 3000), .open(1200))
        XCTAssertEqual(RemainingValue.make(value: 3400, target: 3000), .reached, "Über dem Ziel: keine Minuszahl")
        XCTAssertEqual(RemainingValue.make(value: 3000, target: 3000), .reached)
        // Auf 50 gerundet, ein kleiner Rest wird nie zu 0.
        XCTAssertEqual(RemainingValue.make(value: 1830, target: 3000, step: 50), .open(1150))
        XCTAssertEqual(RemainingValue.make(value: 2990, target: 3000, step: 50), .open(50))
        XCTAssertEqual(RemainingValue.make(value: 119.6, target: 120), .open(1))
        // Schätzung: erreicht erst mit dem unteren Ende; liegt nur das obere Ende drüber, „kann erreicht sein“.
        XCTAssertEqual(RemainingValue.make(value: 2900, target: 3000, low: 2200, high: 3600, step: 100), .likely)
        XCTAssertEqual(RemainingValue.make(value: 3100, target: 3000, low: 2500, high: 3700, step: 100), .likely)
        XCTAssertEqual(RemainingValue.make(value: 3800, target: 3000, low: 3100, high: 4500, step: 100), .reached)
        XCTAssertEqual(RemainingValue.make(value: 1500, target: 3000, low: 1100, high: 1900, step: 100), .open(1500))
    }

    // MARK: Woche als Balken

    @MainActor
    func testWeekBarsFillEmptyAndFutureDays() throws {
        let ctx = try context()
        var p = plan()
        p.kcalTarget = 3000
        p.proteinTarget = 120
        p.carbsTarget = 400
        p.fatTarget = 90
        func on(_ daysFromMonday: Int) -> Date { cal.date(byAdding: .day, value: daysFromMonday - 2, to: wednesday)! }
        let meals = [
            // Montag: halbes Ziel, feste Zahl.
            Meal(date: on(0), name: "Liste", kcal: 1500, protein: 60, carbs: 200, fat: 45, origin: .list),
            // Dienstag: über dem Ziel, Balken bleibt voll (nicht über den Rand).
            Meal(date: on(1), name: "Liste", kcal: 3600, protein: 150, carbs: 500, fat: 100, origin: .list),
            // Mittwoch (heute): Foto-Schätzung.
            Meal(date: on(2), name: "Foto", kcal: 750, protein: 30, carbs: 100, fat: 20, confidence: "medium", origin: .photo,
                 kcalLow: 560, kcalHigh: 940)
        ]
        meals.forEach { ctx.insert($0) }
        let bars = WeekBars.make(meals: meals, plan: p, selected: wednesday, now: wednesday, calendar: cal)
        XCTAssertEqual(bars.days.count, 7)
        XCTAssertEqual(cal.component(.weekday, from: bars.days[0].date), 2, "Erste Spalte ist Montag")
        XCTAssertEqual(cal.component(.weekday, from: bars.days[6].date), 1, "Letzte Spalte ist Sonntag")
        XCTAssertEqual(bars.days[0].fill(.kcal) ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(bars.days[0].fill(.protein) ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(bars.days[0].fill(.carbs) ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(bars.days[0].fill(.fat) ?? -1, 0.5, accuracy: 0.001)
        XCTAssertEqual(bars.days[1].fill(.kcal), 1)
        XCTAssertEqual(bars.days[2].fill(.kcal) ?? -1, 0.25, accuracy: 0.001)
        XCTAssertTrue(bars.days[2].isSelected)
        XCTAssertTrue(bars.days[2].hasEstimates, "Tag mit Schätzung bekommt „≈“")
        XCTAssertFalse(bars.days[0].hasEstimates)
        // Donnerstag bis Sonntag: Zukunft, leer.
        for i in 3..<7 {
            XCTAssertTrue(bars.days[i].isFuture)
            XCTAssertNil(bars.days[i].fill(.kcal))
        }
        // Ein vergangener Tag ohne Eintrag ist leer, nicht „0“.
        let later = WeekBars.make(meals: meals, plan: p, selected: on(4), now: on(4), calendar: cal)
        XCTAssertFalse(later.days[3].isFuture)
        XCTAssertNil(later.days[3].fill(.kcal))
    }

    func testMondayOfWeekIgnoresRegionalFirstWeekday() {
        var sundayFirst = cal
        sundayFirst.firstWeekday = 1
        let sunday = cal.date(byAdding: .day, value: 4, to: wednesday)!
        let monday = WeekBars.monday(of: sunday, calendar: sundayFirst)
        XCTAssertEqual(sundayFirst.component(.weekday, from: monday), 2)
        XCTAssertEqual(sundayFirst.dateComponents([.day], from: monday, to: sundayFirst.startOfDay(for: sunday)).day, 6)
    }

    // MARK: Gewohnheiten

    func testHabitGridCountsDaysNotEntries() {
        let now = wednesday
        func back(_ days: Int, hour: Int = 9) -> Date {
            cal.date(bySettingHour: hour, minute: 0, second: 0, of: cal.date(byAdding: .day, value: -days, to: now)!)!
        }
        // Heute zweimal, Montag einmal, Sonntag davor (letzte Woche), vor 29 und vor 40 Tagen.
        let dates = [back(0, hour: 8), back(0, hour: 19), back(2), back(3), back(29), back(40)]
        let cells = HabitGrid.filled(dates: dates, now: now, calendar: cal)
        XCTAssertEqual(cells.count, 30)
        XCTAssertTrue(cells[29], "Heute ist das letzte Feld")
        XCTAssertTrue(cells[27], "Montag")
        XCTAssertTrue(cells[26], "Sonntag davor")
        XCTAssertTrue(cells[0], "vor 29 Tagen ist das erste Feld")
        XCTAssertEqual(cells.filter { $0 }.count, 4, "zwei Einträge an einem Tag zählen einmal, vor 40 Tagen nicht")
        // Diese Woche: Montag bis heute (Mittwoch) → Montag und heute.
        XCTAssertEqual(HabitGrid.thisWeek(dates: dates, now: now, calendar: cal), 2)
        XCTAssertEqual(HabitGrid.thisWeek(dates: [], now: now, calendar: cal), 0)
    }

    // MARK: Übersicht anpassen (Navigationskarte Fassung 3: zuschaltbare Teile unter dem festen Kern)

    func testLayoutDefaultsFollowTheMap() {
        let standard = TodayLayout.standard
        XCTAssertEqual(standard.entries.map(\.section), [.nextStep, .frequent, .weekPlan, .habits, .balance, .meals])
        // Navigationskarte 4.1 (F-A 3): alle zuschaltbaren Teile ab Werk aus; „Meine Woche“ ohne eigene Bilanz-Seite.
        XCTAssertEqual(standard.shownSections(plan: plan()), [])
        XCTAssertEqual(standard.pages(plan: plan()), [.week])
    }

    func testLayoutEncodesDecodesAndRepairs() {
        var layout = TodayLayout.standard
        layout.setVisible(.weekPlan, true)
        layout.setPage(.balance, shown: false)
        layout.move(fromOffsets: IndexSet(integer: 3), toOffset: 0) // Gewohnheiten nach vorn
        let decoded = TodayLayout.decode(layout.encoded)
        XCTAssertEqual(decoded, layout)
        XCTAssertEqual(decoded.entries.first?.section, .habits)
        XCTAssertTrue(decoded.isVisible(.weekPlan))
        XCTAssertFalse(decoded.isPageShown(.balance))
        XCTAssertEqual(decoded.pages(plan: plan()), [.week])

        // Die letzte Seite von „Meine Woche“ bleibt an.
        var onlyWeek = decoded
        onlyWeek.setPage(.week, shown: false)
        XCTAssertTrue(onlyWeek.isPageShown(.week))
        XCTAssertEqual(onlyWeek.pages(plan: plan()), [.week])

        // Leer oder kaputt: Standard.
        XCTAssertEqual(TodayLayout.decode(""), .standard)
        XCTAssertEqual(TodayLayout.decode("{kaputt"), .standard)
        // Ältere Fassung mit dem früheren Kopf, Doppelten und der Seite „Heute“: übersprungen, ergänzt, bereinigt.
        let old = #"{"entries":[{"section":"header","visible":true},{"section":"frequent","visible":false},{"section":"frequent","visible":true},{"section":"habits","visible":true}],"hiddenPages":["today","week","week"]}"#
        let repaired = TodayLayout.decode(old)
        XCTAssertEqual(repaired.entries.map(\.section), [.frequent, .habits, .nextStep, .weekPlan, .balance, .meals])
        XCTAssertFalse(repaired.isVisible(.frequent))
        XCTAssertTrue(repaired.isVisible(.habits), "eigene Wahl bleibt")
        XCTAssertFalse(repaired.isVisible(.weekPlan), "neu ergänzt mit Werkseinstellung")
        XCTAssertEqual(repaired.hiddenPages, [.week])
    }

    func testLayoutMoveMatchesArrayMove() {
        var layout = TodayLayout.standard
        layout.move(fromOffsets: IndexSet(integer: 0), toOffset: 3)
        XCTAssertEqual(layout.entries.map(\.section), [.frequent, .weekPlan, .nextStep, .habits, .balance, .meals])
        layout.move(fromOffsets: IndexSet([3, 4]), toOffset: 0)
        XCTAssertEqual(layout.entries.map(\.section), [.habits, .balance, .frequent, .weekPlan, .nextStep, .meals])
    }

    func testProtectionBeatsLayout() {
        var layout = TodayLayout.standard
        for section in TodayLayout.Section.allCases { layout.setVisible(section, true) }
        XCTAssertEqual(layout.shownSections(plan: plan()), [.nextStep, .frequent, .weekPlan, .habits, .balance, .meals])
        for p in [plan(weight: "50"), plan(ed: "yes")] {
            // Wochenplan (Essens-Vorschlag) und Bilanz nie im Schutzfall, auch wenn sie an sind.
            XCTAssertEqual(layout.shownSections(plan: p), [.nextStep, .frequent, .habits, .meals])
        }
    }

    // MARK: Schutzfälle

    func testProtectionHidesRemainingBalanceAndWeighHabit() {
        let none = plan()
        let low = plan(weight: "50")
        let ed = plan(ed: "yes")
        let both = plan(ed: "skip", weight: "50")
        XCTAssertTrue(Protection.showsRemainingToggle(plan: none))
        XCTAssertTrue(Protection.showsBalancePage(plan: none))
        XCTAssertTrue(Protection.showsWeighHabit(plan: none))
        // D-32: „Meine Woche“ hat keine eigene Bilanz-Seite mehr (Bilanz nur in Fortschritt › Verbrauch).
        XCTAssertEqual(TodayLayout.standard.pages(plan: none), [.week])
        for p in [low, ed, both] {
            // Nur „gegessen“, keine Restzahl, keine Bilanz gegen das Ziel.
            XCTAssertFalse(Protection.showsRemainingToggle(plan: p))
            XCTAssertFalse(Protection.showsBalancePage(plan: p))
            XCTAssertEqual(TodayLayout.standard.pages(plan: p), [.week])
        }
        // Wiegen als Gewohnheit: nur bei Essstörung nicht.
        XCTAssertTrue(Protection.showsWeighHabit(plan: low))
        XCTAssertFalse(Protection.showsWeighHabit(plan: ed))
        XCTAssertFalse(Protection.showsWeighHabit(plan: both))
    }
}
