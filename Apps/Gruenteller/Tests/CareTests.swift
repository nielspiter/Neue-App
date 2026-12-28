import XCTest
import PhotoCore
@testable import Gruenteller

/// Gesundheitliche Vorsicht: B12-Wochendosis, Ziele je Lebensphase, Algen, B12 aus Fotos.
final class CareTests: XCTestCase {
    private var calendar: Calendar { Self.berlin }

    private static var berlin: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int = 12, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    private var weekly: NutrientTargets {
        var targets = NutrientTargets.fallback
        targets.supplements = [.b12]
        targets.b12Weekly = true
        return targets
    }

    private func meal(_ date: Date, _ amounts: NutrientAmounts = NutrientAmounts(protein: 20), seaweed: Bool = false) -> WeekStatus.Entry {
        WeekStatus.Entry(date: date, amounts: amounts, seaweed: seaweed)
    }

    private func dose(_ date: Date) -> WeekStatus.SupplementTaken { WeekStatus.SupplementTaken(date: date, supplement: .b12) }

    // MARK: G1, G2: Wochendosis und Tage nur mit Haken

    /// Sonntag, 22.11.2026 genommen: gilt bis Samstag, nicht nur bis zum Ende der Kalenderwoche.
    func testWeeklyDoseRollsOverTheEndOfTheWeek() {
        let sunday = date(2026, 11, 22, 20)
        for offset in 0..<7 {
            let day = calendar.date(byAdding: .day, value: offset, to: sunday)!
            XCTAssertTrue(SupplementCover.covers(dose: sunday, supplement: .b12, day: day, targets: weekly, calendar: calendar), "Tag \(offset)")
        }
        let next = date(2026, 11, 29, 0, 5)
        XCTAssertFalse(SupplementCover.covers(dose: sunday, supplement: .b12, day: next, targets: weekly, calendar: calendar))
        XCTAssertFalse(SupplementCover.covers(dose: sunday, supplement: .b12, day: date(2026, 11, 21), targets: weekly, calendar: calendar))
        XCTAssertEqual(SupplementCover.lastDay(of: sunday, calendar: calendar), date(2026, 11, 28, 0))

        // Die Woche danach: Montag bis Mittwoch gegessen, das B12-Feld ist voll.
        let entries = [23, 24, 25].map { meal(date(2026, 11, $0)) }
        let week = WeekStatus.compute(entries: entries, supplements: [dose(sunday)], targets: weekly, weekOf: date(2026, 11, 25),
                                      calendar: calendar, now: date(2026, 11, 26))
        XCTAssertEqual(week.coverage(for: .b12)?.light, .green)
        // Eine Dosis von acht Tagen davor zählt nicht mehr.
        let old = WeekStatus.compute(entries: entries, supplements: [dose(date(2026, 11, 15))], targets: weekly, weekOf: date(2026, 11, 25),
                                     calendar: calendar, now: date(2026, 11, 26))
        XCTAssertEqual(old.coverage(for: .b12)?.light, .red)
    }

    /// Zählt Kalendertage, nicht Stunden: Eine Umstellung der Uhr verschiebt nichts.
    func testWeeklyDoseSurvivesTheClockChange() {
        for start in [date(2026, 10, 24, 23, 30), date(2027, 3, 27, 23, 30)] {
            let sixth = calendar.date(byAdding: .day, value: 6, to: start)!
            let seventh = calendar.date(bySettingHour: 0, minute: 10, second: 0, of: calendar.date(byAdding: .day, value: 7, to: start)!)!
            XCTAssertTrue(SupplementCover.covers(dose: start, supplement: .b12, day: sixth, targets: weekly, calendar: calendar))
            XCTAssertFalse(SupplementCover.covers(dose: start, supplement: .b12, day: seventh, targets: weekly, calendar: calendar))
        }
    }

    /// Auf Reisen gilt der Kalender am Ort: Mittags eingetragen bleibt der Tag in Berlin wie in New York derselbe.
    func testCatchUpKeepsItsDayInAnotherTimeZone() {
        var newYork = calendar
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        let noon = CatchUp.noon(of: date(2026, 11, 24, 0), calendar: calendar)
        XCTAssertEqual(calendar.component(.day, from: noon), 24)
        XCTAssertEqual(newYork.component(.day, from: noon), 24)
        let days = CatchUp.days(before: date(2026, 11, 25), calendar: calendar)
        XCTAssertEqual(days.map { calendar.component(.day, from: $0) }, [24, 23, 22, 21, 20, 19])
    }

    /// Eine tägliche Tablette gilt weiter nur an ihrem Tag.
    func testDailyTabletCoversOnlyItsDay() {
        var daily = weekly
        daily.b12Weekly = false
        XCTAssertTrue(SupplementCover.covers(dose: date(2026, 11, 24, 8), supplement: .b12, day: date(2026, 11, 24, 23), targets: daily, calendar: calendar))
        XCTAssertFalse(SupplementCover.covers(dose: date(2026, 11, 24, 23), supplement: .b12, day: date(2026, 11, 25, 1), targets: daily, calendar: calendar))
    }

    /// Montag nur der Haken, Dienstag ein guter Tag: Protein wird nicht durch zwei geteilt.
    func testDayWithOnlyATickIsNotAnEatingDay() {
        var targets = NutrientTargets.fallback
        targets.daily.protein = 60
        let week = WeekStatus.compute(entries: [meal(date(2026, 11, 24), NutrientAmounts(protein: 60))],
                                      supplements: [dose(date(2026, 11, 23)), dose(date(2026, 11, 24))], targets: targets,
                                      weekOf: date(2026, 11, 25), calendar: calendar, now: date(2026, 11, 25))
        XCTAssertEqual(week.loggedDays, 1)
        XCTAssertEqual(week.coverage(for: .protein)?.ratio ?? 0, 1, accuracy: 0.001)
        XCTAssertEqual(week.coverage(for: .b12)?.ratio ?? 0, 1, accuracy: 0.001)
        // Nur Haken, noch nichts gegessen: Das B12-Feld zeigt es, die anderen bleiben leer.
        let ticks = WeekStatus.compute(entries: [], supplements: [dose(date(2026, 11, 23))], targets: targets,
                                       weekOf: date(2026, 11, 25), calendar: calendar, now: date(2026, 11, 25))
        XCTAssertEqual(ticks.loggedDays, 0)
        XCTAssertEqual(ticks.coverage(for: .protein)?.light, .empty)
        XCTAssertEqual(ticks.coverage(for: .b12)?.light, .green)
    }

    // MARK: G11: Tageswechsel

    @MainActor
    func testClockMovesOverMidnight() {
        var time = date(2026, 11, 24, 23, 50)
        let clock = DayClock(source: { time })
        let supper = date(2026, 11, 24, 19)
        XCTAssertTrue(calendar.isDate(supper, inSameDayAs: clock.now))
        time = date(2026, 11, 25, 7)
        clock.refresh()
        XCTAssertFalse(calendar.isDate(supper, inSameDayAs: clock.now), "Die Mahlzeit von gestern steht nicht mehr unter Heute")
        var daily = weekly
        daily.b12Weekly = false
        XCTAssertFalse(SupplementCover.covers(dose: supper, supplement: .b12, day: clock.now, targets: daily, calendar: calendar), "Haken leer")
        time = date(2026, 11, 26, 7)
        NotificationCenter.default.post(name: .NSCalendarDayChanged, object: nil)
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
        XCTAssertEqual(clock.now, time, "Das Signal des iPhones genügt")
    }

    func testReminderBelongsToTheNewDay() {
        let yesterday = [date(2026, 11, 24, 8), date(2026, 11, 24, 13), date(2026, 11, 24, 19)]
        XCTAssertEqual(MealReminder.plan(dates: yesterday, now: date(2026, 11, 25, 7), calendar: calendar),
                       MealReminder.Plan(date: date(2026, 11, 25, 20, 30), missing: .breakfast))
        XCTAssertEqual(MealReminder.plan(dates: yesterday, now: date(2026, 11, 24, 20), calendar: calendar),
                       MealReminder.Plan(date: date(2026, 11, 25, 20, 30), missing: nil))
    }

    // MARK: G3, G4: Ziele

    private func daily(_ values: [String: String]) -> NutrientTargets {
        NutrientTargets.make(from: OnboardingAnswers(values: values), now: date(2026, 12, 28))
    }

    func testPregnancyAndBreastfeedingHaveTheirOwnTargets() {
        let base = ["sex": "female", "birthYear": "1996", "weight": "60"]
        let none = daily(base.merging(["pregnant": "no"]) { $1 })
        XCTAssertEqual([none.daily.iron, none.daily.iodine, none.daily.b12, none.daily.omega3, none.daily.protein], [16, 150, 4, 1.1, 60])
        XCTAssertNil(none.stage)
        let pregnant = daily(base.merging(["pregnant": "pregnant"]) { $1 })
        XCTAssertEqual([pregnant.daily.iron, pregnant.daily.iodine, pregnant.daily.b12, pregnant.daily.omega3], [27, 220, 4.5, 1.4])
        XCTAssertGreaterThanOrEqual(pregnant.daily.protein, 60)
        let nursing = daily(base.merging(["pregnant": "breastfeeding"]) { $1 })
        XCTAssertEqual([nursing.daily.iron, nursing.daily.iodine, nursing.daily.b12, nursing.daily.omega3, nursing.daily.protein], [16, 230, 5.5, 1.3, 72])
        // Antwort aus der alten Frage: jeweils der höhere Wert.
        let old = daily(base.merging(["pregnant": "yes"]) { $1 })
        XCTAssertEqual([old.daily.iron, old.daily.iodine, old.daily.b12, old.daily.omega3, old.daily.protein], [27, 230, 5.5, 1.4, 72])
        for targets in [pregnant, nursing, old] { XCTAssertTrue(targets.pregnancyCaution) }
    }

    /// Bei Schwangerschaft und Stillzeit steht der Rat zum Gespräch mit Ärztin oder Hebamme immer dabei.
    func testAdviceStandsWithTheTargets() {
        var targets = NutrientTargets.fallback
        let week = WeekStatus.compute(entries: [], supplements: [], targets: targets)
        XCTAssertTrue(CareNotes.week(week, targets: targets).isEmpty)
        targets.stage = .breastfeeding
        XCTAssertEqual(CareNotes.week(week, targets: targets), [T("care.pregnant")])
        XCTAssertTrue(CareNotes.meal(.zero, seaweed: false, targets: targets).contains(T("care.pregnant")))
        XCTAssertTrue(AppRecipe.questions.contains { $0.id == "pregnant" })
    }

    func testIronFollowsAgeAndSex() {
        XCTAssertEqual(daily(["sex": "female", "birthYear": "1966"]).daily.iron, 14)
        XCTAssertEqual(daily(["sex": "female", "birthYear": "1996"]).daily.iron, 16)
        XCTAssertEqual(daily(["sex": "male", "birthYear": "1996"]).daily.iron, 11)
    }

    /// Wer die App schon nutzt, bekommt die neuen Werte; selbst eingestellte Zahlen bleiben stehen.
    func testSavedTargetsAreRaisedOnce() {
        let answers = OnboardingAnswers(values: ["sex": "female", "birthYear": "1996", "weight": "60", "pregnant": "yes"])
        var old = NutrientTargets.fallback
        old.daily = NutrientAmounts(protein: 60, iron: 15, calcium: 1000, iodine: 150, b12: 4, omega3: 1.1)
        old.revision = nil
        let raised = old.upgraded(answers: answers, now: date(2026, 12, 28))
        XCTAssertEqual(raised.daily.iron, 27)
        XCTAssertEqual(raised.daily.iodine, 230)
        XCTAssertEqual(raised.stage, .either)
        old.daily.iron = 20
        XCTAssertEqual(old.upgraded(answers: answers, now: date(2026, 12, 28)).daily.iron, 20)
        var own = raised
        own.daily.iron = 18
        XCTAssertEqual(own.upgraded(answers: answers, now: date(2026, 12, 28)).daily.iron, 18)
    }

    // MARK: G5: B12 aus einem Foto

    private func analysis(_ items: [PlateItem], name: String = "Müsli") -> PlateAnalysis {
        PlateAnalysis(isFood: true, mealName: name, veganStatus: "vegan", veganFlags: [], items: items,
                      total: items.reduce(.zero) { $0 + $1.amounts }, confidence: "high", swaps: [], absorptionTip: "", note: "")
    }

    func testB12FromAPhotoNeedsConfirmation() throws {
        let plate = analysis([PlateItem(name: "Pflanzendrink", grams: 900, amounts: NutrientAmounts(protein: 20, b12: 3.6))])
        XCTAssertTrue(PlateMath.asksForB12(analysis: plate, removing: []))
        let guess = PlateMath.counted(analysis: plate, removing: [], portion: 1, extras: [], b12Confirmed: false)
        XCTAssertEqual(guess.b12, 0)
        let insights = NutrientInsight.make(total: guess, items: plate.items, portion: 1, extras: [], confidence: "high", targets: .fallback)
        XCTAssertEqual(insights.first { $0.nutrient == .b12 }?.level, .little)
        let confirmed = PlateMath.counted(analysis: plate, removing: [], portion: 1, extras: [], b12Confirmed: true)
        XCTAssertEqual(confirmed.b12, 3.6, accuracy: 0.001)
        // Dasselbe Glas im Foto und als Angabe zählt einmal.
        let both = PlateMath.counted(analysis: plate, removing: [], portion: 1, extras: [.fortifiedDrink], b12Confirmed: true)
        XCTAssertEqual(both.b12, 3.6, accuracy: 0.001)

        // Auch ein gespeicherter Teller zählt ohne Bestätigung nicht, etwa einer aus einer früheren Fassung.
        let amounts = NutrientAmounts(protein: 20, b12: 3.6)
        XCTAssertEqual(Plate(name: "Alt", amounts: amounts).amounts.b12, 0)
        XCTAssertEqual(Plate(name: "Bestätigt", amounts: amounts, b12Confirmed: true).amounts.b12, 3.6)
        XCTAssertEqual(Plate(name: "Tabelle", amounts: amounts, source: "table").amounts.b12, 3.6)
        let week = WeekStatus.compute(entries: [Plate(date: date(2026, 11, 24), name: "Alt", amounts: amounts)].entries, supplements: [],
                                      targets: .fallback, weekOf: date(2026, 11, 25), calendar: calendar, now: date(2026, 11, 26))
        XCTAssertEqual(week.coverage(for: .b12)?.light, .red)
    }

    // MARK: G6: Jod und Eisen

    func testTooMuchIodineIsNeverGood() {
        for amounts in [NutrientAmounts(iodine: 2000), NutrientAmounts(iodine: 500)] {
            let insight = NutrientInsight.make(total: amounts, items: [], portion: 1, extras: [], confidence: "high", targets: .fallback)
                .first { $0.nutrient == .iodine }
            XCTAssertEqual(insight?.level, .unclear)
            XCTAssertEqual(CareNotes.meal(amounts, seaweed: false, targets: .fallback), [T("care.iodine")])
            let week = WeekStatus.compute(entries: [meal(date(2026, 11, 24), amounts)], supplements: [], targets: .fallback,
                                          weekOf: date(2026, 11, 25), calendar: calendar, now: date(2026, 11, 26))
            XCTAssertEqual(week.coverage(for: .iodine)?.light, .unclear)
            XCTAssertTrue(CareNotes.week(week, targets: .fallback).contains(T("care.iodine")))
        }
    }

    func testSeaweedWarnsAndCountsNoIodine() {
        let sushi = analysis([PlateItem(name: "Nori", grams: 5, amounts: NutrientAmounts(iodine: 150), seaweed: true)], name: "Sushi")
        XCTAssertTrue(PlateMath.hasSeaweed(sushi))
        XCTAssertEqual(PlateMath.counted(analysis: sushi, removing: [], portion: 1, extras: [], b12Confirmed: false).iodine, 0)
        XCTAssertFalse(PlateMath.hasSeaweed(sushi, removing: [sushi.items[0].id]), "Zutat abgewählt")
        XCTAssertEqual(CareNotes.meal(.zero, seaweed: true, targets: .fallback), [T("care.seaweed")])
        // Ältere Antworten ohne eigenes Feld: Der Name entscheidet.
        XCTAssertTrue(PlateMath.hasSeaweed(analysis([PlateItem(name: "Wakame-Salat", grams: 50, amounts: .zero)]), language: "de"))
        // Die Tablette hebt die Unklarheit nicht auf.
        var targets = NutrientTargets.fallback
        targets.supplements = [.iodine]
        let week = WeekStatus.compute(entries: [meal(date(2026, 11, 24), seaweed: true)],
                                      supplements: [WeekStatus.SupplementTaken(date: date(2026, 11, 24), supplement: .iodine)], targets: targets,
                                      weekOf: date(2026, 11, 25), calendar: calendar, now: date(2026, 11, 26))
        XCTAssertEqual(week.coverage(for: .iodine)?.light, .unclear)
        XCTAssertEqual(CareNotes.week(week, targets: targets), [T("care.seaweed")])
        XCTAssertEqual(QuickFoods.match("Sushi mit Nori", language: "de").map(\.id), ["seaweed"])
    }

    func testVeryHighIronWarns() {
        XCTAssertTrue(CareNotes.meal(NutrientAmounts(iron: 41), seaweed: false, targets: .fallback).contains(T("care.iron")))
        XCTAssertFalse(CareNotes.meal(NutrientAmounts(iron: 40), seaweed: false, targets: .fallback).contains(T("care.iron")))
    }

    /// Ideen ordnet das iPhone: zuerst für leere Plätze, nichts zu Gedecktem, nie Algen.
    func testIdeasAreSortedOnTheDevice() {
        let swaps = [Swap(from: "", to: "Tahin", nutrient: "calcium", gain: ""), Swap(from: "", to: "Hefeflocken", nutrient: "b12", gain: ""),
                     Swap(from: "", to: "Nori-Blätter", nutrient: "iodine", gain: ""), Swap(from: "Salz", to: "Jodsalz", nutrient: "iodine", gain: "")]
        let sorted = PlateIdeas.sorted(swaps, gaps: [.iodine, .calcium], supplements: [.b12], language: "de")
        XCTAssertEqual(sorted.map(\.to), ["Jodsalz", "Tahin"])
    }

    // MARK: Kleine Punkte

    /// K2: Ohne Foto hat niemand geprüft, ob es vegan war; auch der Export sagt das nicht.
    func testTableEntriesAreNotCalledVegan() {
        XCTAssertEqual(VeganStatus.label("own", source: "table"), T("vegan.own"))
        XCTAssertEqual(VeganStatus.label("vegan", source: "table"), T("vegan.own"))
        XCTAssertEqual(VeganStatus.label("vegan", source: "photo"), T("vegan.ok"))
        XCTAssertTrue(VeganStatus.needsCheck("unsure"))
        XCTAssertFalse(VeganStatus.needsCheck("own"))
        let row = HistoryExport.Row(date: date(2026, 11, 25), name: "Brot", source: "table", amounts: .zero, confidence: "medium",
                                    veganStatus: "own", plants: [])
        XCTAssertFalse(HistoryExport.textLine(row).contains(T("vegan.ok")))
    }

    /// K6: Menge nachträglich ändern.
    func testPortionCanBeCorrectedLater() {
        let plate = Plate(name: "Curry", amounts: NutrientAmounts(protein: 20, iron: 6), source: "table")
        plate.portionFactor = 0.5
        XCTAssertEqual(plate.amounts.protein, 10)
        let copy = plate.copy(date: date(2026, 11, 25))
        XCTAssertEqual(copy.amounts.protein, 10, "Die Kopie übernimmt die berichtigte Menge genau einmal")
    }

    /// K5, K8: Einkauf und Tabelle nennen für dasselbe Lebensmittel dieselbe Größenordnung (Toleranz 20 %).
    func testShoppingAndTableAgree() throws {
        XCTAssertEqual(QuickFoods.food("soyyogurt")?.amounts.b12, 0)
        // Lebensmittel, Nährstoff, Portion der Tabelle in g, Menge im Einkauf je g laut Text.
        let rows: [(String, String, Nutrient, Double, Double, Double)] = [
            ("tofu", "tofu", .protein, 150, 12, 100), ("lentils", "lentils", .protein, 200, 9, 100), ("tempeh", "tempeh", .protein, 100, 19, 100),
            ("peanuts", "peanuts", .protein, 30, 7, 30), ("oats", "oats", .iron, 50, 2, 50), ("millet", "millet", .iron, 60, 1.5, 50),
            ("chickpeas", "chickpeas", .iron, 200, 4, 150), ("lentils", "lentils_iron", .iron, 200, 3, 100), ("kale", "kale", .calcium, 100, 150, 100),
            ("walnuts", "walnuts", .omega3, 30, 2.7, 30), ("linseeds", "linseeds", .omega3, 15, 2.5, 15), ("chia", "chia", .omega3, 15, 2.6, 15),
            ("linseedoil", "linseedoil", .omega3, 10, 5, 10), ("pumpkinseeds", "pumpkinseeds", .iron, 30, 2, 25)
        ]
        for (food, shop, nutrient, portion, amount, per) in rows {
            let table = try XCTUnwrap(QuickFoods.food(food), food).amounts[nutrient] / portion
            XCTAssertEqual(table / (amount / per), 1, accuracy: 0.2, food)
            let text = try LanguageTests.text("food.\(shop).d", "en")
            XCTAssertTrue(text.contains(amount.formatted(.number.locale(Locale(identifier: "en_US")))), text)
        }
    }
}
