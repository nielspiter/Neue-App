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

    /// Wer die App nicht öffnet, wird auch an den nächsten Abenden erinnert, über den Jahreswechsel und zur selben Uhrzeit.
    func testMealReminderGoesOnWithoutOpeningTheApp() {
        let plans = MealReminder.plans(dates: [], now: date(2026, 12, 29, 7), calendar: calendar)
        XCTAssertEqual(plans.count, 7)
        XCTAssertEqual(MealReminder.ids.count, plans.count)
        XCTAssertEqual(Set(MealReminder.ids).count, plans.count)
        XCTAssertEqual(plans.first, MealReminder.Plan(date: date(2026, 12, 29, 20, 30), missing: .breakfast))
        XCTAssertEqual(plans.last, MealReminder.Plan(date: date(2027, 1, 4, 20, 30), missing: nil))
    }

    /// Eine Mahlzeit am Montag um 0:00 Uhr zählt nur in der neuen Woche.
    func testMidnightMealCountsInOneWeekOnly() throws {
        let week = try XCTUnwrap(calendar.dateInterval(of: .weekOfYear, for: date(2026, 11, 25)))
        let entries = [WeekStatus.Entry(date: week.end, amounts: NutrientAmounts(protein: 20))]
        let now = date(2026, 12, 6)
        XCTAssertEqual(WeekStatus.compute(entries: entries, supplements: [], targets: .fallback, weekOf: week.start, calendar: calendar, now: now).plateCount, 0)
        XCTAssertEqual(WeekStatus.compute(entries: entries, supplements: [], targets: .fallback, weekOf: week.end, calendar: calendar, now: now).plateCount, 1)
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

    // MARK: N1: „unklar“ und „gut“ stehen nie zugleich da

    /// Jeder Nährstoff, viele Mengen, mit und ohne Algen, Haken und übrige Mahlzeiten: Feld, Satz darunter, Plus, Überschrift,
    /// Export, Hinweis und Woche sagen dasselbe.
    func testFieldNoteAndWeekNeverContradictEachOther() throws {
        let noon = date(2026, 11, 24)
        let targets = NutrientTargets.fallback
        let good = T("light.green")
        var unclearCount = 0
        for nutrient in Nutrient.allCases {
            let limit = nutrient == .iodine ? SafetyLimit.iodine : targets.daily[nutrient] * 2
            for share in [0, 0.03, 0.15, 0.29, 0.72, 0.99, 1, 4] {
                for ownSeaweed in [false, true] {
                    for ticked in [[], [Supplement.b12], [.iodine], [.algae], Supplement.allCases] {
                        for other in [nil, meal(date(2026, 11, 24, 8), NutrientAmounts(iodine: 200)), meal(date(2026, 11, 24, 8), seaweed: true)] {
                            var amounts = NutrientAmounts.zero
                            amounts[nutrient] = limit * share
                            let taken = ticked.map { WeekStatus.SupplementTaken(date: noon, supplement: $0, weekly: false) }
                            let others = [other].compactMap { $0 }
                            let day = DayCover.on(noon, entries: others, supplements: taken, targets: targets, calendar: calendar)
                            let insights = day.applied(to: NutrientInsight.make(total: amounts, items: [], portion: 1, extras: [], confidence: "high",
                                                                                targets: targets, seaweed: ownSeaweed))
                            let fields = PlateFill.plate(UUID(), insights: insights, covered: day.covered)
                            let week = WeekStatus.compute(entries: others + [meal(noon, amounts, seaweed: ownSeaweed)], supplements: taken, targets: targets,
                                                          weekOf: noon, calendar: calendar, now: date(2026, 11, 26))
                            let shown = PlateFill.week(week, meals: [], covered: day.covered, calendar: calendar)
                            let note = PlateStory.tickNote(insights, covered: day.covered)
                            let care = CareNotes.meal(amounts, seaweed: ownSeaweed, targets: targets, day: day)
                            let row = HistoryExport.Row(date: noon, name: "", source: "table", amounts: amounts, confidence: "high", veganStatus: "own",
                                                        plants: [], seaweed: ownSeaweed, day: day)
                            for checked in Nutrient.allCases {
                                let state = "\(nutrient) \(share) Algen \(ownSeaweed) Haken \(ticked) davor \(others.count), \(checked)"
                                let field = try XCTUnwrap(fields[checked], state)
                                let insight = try XCTUnwrap(insights.first { $0.nutrient == checked }, state)
                                let isNamed = PlateFill.onlyByTick(insights, covered: day.covered).contains(checked)
                                XCTAssertEqual(note?.contains(checked.title) ?? false, isNamed, state)
                                XCTAssertEqual(field.isUnclear, insight.level == .unclear, state)
                                XCTAssertEqual(HistoryExport.level(checked, row, targets: targets), insight.levelLabel, state)
                                if isNamed { XCTAssertEqual(field.word, good, state) }
                                if field.isUnclear {
                                    unclearCount += 1
                                    XCTAssertEqual(checked, .iodine, state)
                                    XCTAssertFalse(isNamed, state)
                                    XCTAssertNotEqual(PlateStory.gap(insights, covered: day.covered), checked, state)
                                    XCTAssertEqual(shown[checked]?.isUnclear, true, "Woche: " + state)
                                    XCTAssertTrue(care.contains(T("care.seaweed")) || care.contains(T("care.iodine")), state)
                                }
                                if shown[checked]?.isUnclear == true {
                                    XCTAssertNotEqual(field.word, good, "Woche unklar, Teller gut: " + state)
                                    XCTAssertNotEqual(insight.level, .much, state)
                                }
                            }
                        }
                    }
                }
            }
        }
        XCTAssertGreaterThan(unclearCount, 100, "Der Test sieht den Fall auch wirklich")
    }

    /// Morgens die Tablette, mittags Sushi: kein Satz „gut durch deine Ergänzung“ zu Jod, zu B12 schon.
    func testSeaweedAndIodineTabletGiveNoGoodNote() {
        let noon = date(2026, 11, 24)
        let taken = [Supplement.iodine, .b12].map { WeekStatus.SupplementTaken(date: date(2026, 11, 24, 8), supplement: $0) }
        let day = DayCover.on(noon, entries: [], supplements: taken, targets: .fallback, calendar: calendar)
        XCTAssertEqual(day.covered, [.iodine, .b12])
        let sushi = NutrientInsight.make(total: .zero, items: [], portion: 1, extras: [], confidence: "high", targets: .fallback, seaweed: true)
        XCTAssertEqual(PlateFill.onlyByTick(sushi, covered: day.covered), [.b12])
        XCTAssertEqual(PlateStory.tickNote(sushi, covered: day.covered), T("result.covered", Nutrient.b12.title))
        XCTAssertNil(PlateStory.tickNote(sushi, covered: [.iodine]))
        // 360 µg auf dem Teller und die Tablette: am Tag zu viel, also auch am Teller unklar.
        let rich = NutrientAmounts(iodine: 360)
        let insights = day.applied(to: NutrientInsight.make(total: rich, items: [], portion: 1, extras: [], confidence: "high", targets: .fallback))
        XCTAssertEqual(PlateFill.plate(UUID(), insights: insights, covered: day.covered)[.iodine]?.isUnclear, true)
        XCTAssertEqual(CareNotes.meal(rich, seaweed: false, targets: .fallback, day: day), [T("care.iodine")])
    }

    // MARK: N4, N5, N6: Der Haken trägt seine Dosis

    private var daily: NutrientTargets {
        var targets = weekly
        targets.b12Weekly = false
        return targets
    }

    /// Umschalten ändert nichts an früheren Haken, in keine Richtung.
    func testSwitchingTheDoseChangesNothingBackwards() {
        let monday = date(2026, 11, 23, 8)
        let tablet = SupplementLog(date: monday, supplement: .b12, targets: daily)
        let dose = SupplementLog(date: monday, supplement: .b12, targets: weekly)
        let entries = [23, 24, 25].map { meal(date(2026, 11, $0)) }
        func b12(_ log: SupplementLog, _ targets: NutrientTargets) -> Double? {
            WeekStatus.compute(entries: entries, supplements: [log].taken, targets: targets, weekOf: date(2026, 11, 25), calendar: calendar,
                               now: date(2026, 11, 26)).coverage(for: .b12)?.ratio
        }
        XCTAssertEqual(b12(tablet, daily) ?? 0, 1.0 / 3, accuracy: 0.001)
        XCTAssertEqual(b12(tablet, weekly), b12(tablet, daily), "Tages-Tablette bleibt eine Tages-Tablette")
        XCTAssertEqual(b12(dose, weekly) ?? 0, 1, accuracy: 0.001)
        XCTAssertEqual(b12(dose, daily), b12(dose, weekly), "Wochendosis bleibt eine Wochendosis")
        for targets in [daily, weekly] {
            XCTAssertEqual(DayCover.on(date(2026, 11, 28), entries: [], supplements: [tablet].taken, targets: targets, calendar: calendar).covered, [])
            XCTAssertEqual(DayCover.on(date(2026, 11, 28), entries: [], supplements: [dose].taken, targets: targets, calendar: calendar).covered, [.b12])
        }
        XCTAssertFalse(SupplementLog(date: monday, supplement: .iodine, targets: weekly).weekly ?? true)
    }

    /// P1: Haken aus früheren Fassungen kennen ihre Dosis nicht. Sie decken nur ihren Tag, auch wenn jetzt die Wochendosis eingestellt ist.
    func testOldTicksCoverOnlyTheirDay() {
        let old = SupplementLog(date: date(2026, 11, 23), supplement: .b12, targets: weekly)
        old.weekly = nil
        for targets in [daily, weekly] {
            func covered(_ day: Int) -> Set<Nutrient> {
                DayCover.on(date(2026, 11, day), entries: [], supplements: [old].taken, targets: targets, calendar: calendar).covered
            }
            XCTAssertEqual(covered(23), [.b12])
            for day in 24...29 { XCTAssertEqual(covered(day), [], "Tag \(day)") }
            // Eine Tages-Tablette, sieben Tage gegessen: ein Siebtel, nicht „gut“.
            let entries = (23...29).map { meal(date(2026, 11, $0)) }
            let week = WeekStatus.compute(entries: entries, supplements: [old].taken, targets: targets, weekOf: date(2026, 11, 25),
                                          calendar: calendar, now: date(2026, 11, 30))
            XCTAssertEqual(week.coverage(for: .b12)?.ratio ?? 1, 1.0 / 7, accuracy: 0.001)
            XCTAssertEqual(week.coverage(for: .b12)?.light, .red)
        }
    }

    /// Beim Nachtragen sagt die Überschrift, welche B12-Dosis eingetragen wird.
    func testCatchUpNamesTheDose() throws {
        XCTAssertEqual(CatchUp.titleKey(.b12, targets: weekly), "detail.catchUp.weekly")
        XCTAssertEqual(CatchUp.titleKey(.b12, targets: daily), "detail.catchUp.daily")
        XCTAssertEqual(CatchUp.titleKey(.iodine, targets: weekly), "detail.catchUp")
        for language in LanguageTests.all {
            XCTAssertNotEqual(try LanguageTests.text("detail.catchUp.weekly", language), try LanguageTests.text("detail.catchUp.daily", language))
        }
    }

    /// Sonntag genommen gilt sieben Kalendertage bis Samstag, und genau diesen Tag schreibt die App, in jeder Zeitzone.
    func testWeeklyDoseEndsAndReadsOnTheSameDayEverywhere() throws {
        for name in ["Europe/Berlin", "America/Los_Angeles", "UTC", "Asia/Tokyo", "Pacific/Auckland", "Pacific/Honolulu"] {
            var local = calendar
            local.timeZone = try XCTUnwrap(TimeZone(identifier: name))
            for hour in [0, 9, 23] {
                let sunday = try XCTUnwrap(local.date(from: DateComponents(year: 2026, month: 11, day: 22, hour: hour, minute: 30)))
                let dose = WeekStatus.SupplementTaken(date: sunday, supplement: .b12, weekly: true)
                let lasting = (0..<10).filter {
                    SupplementCover.covers(dose, day: local.date(byAdding: .day, value: $0, to: sunday)!, targets: daily, calendar: local)
                }
                XCTAssertEqual(lasting, Array(0..<7), name)
                let until = SupplementCover.lastDay(of: sunday, calendar: local)
                XCTAssertEqual(local.dateComponents([.month, .day, .weekday], from: until), DateComponents(month: 11, day: 28, weekday: 7), name)
                let text = try XCTUnwrap(DoseStory.of([dose], targets: daily, calendar: local)).text(calendar: local)
                XCTAssertTrue(text.contains("22") && text.contains("28"), "\(name): \(text)")
            }
        }
    }

    /// P2: Am Tag mit Algen nennt die Zeile eines anderen Tellers Jod nicht als stärksten Nährstoff.
    func testPlateRowFollowsTheDay() {
        let salty = NutrientAmounts(protein: 2, iodine: 60)
        XCTAssertEqual(PlateStory.strongest(salty, targets: .fallback), T("row.much", Nutrient.iodine.inSentence))
        let day = DayCover.on(date(2026, 11, 24), entries: [meal(date(2026, 11, 24, 13), seaweed: true)], supplements: [], targets: .fallback,
                              calendar: calendar)
        XCTAssertNil(PlateStory.strongest(salty, day: day, targets: .fallback))
        XCTAssertEqual(PlateStory.strongest(NutrientAmounts(protein: 40, iodine: 60), day: day, targets: .fallback),
                       T("row.much", Nutrient.protein.inSentence))
    }

    /// Sonntag genommen, Mittwoch darauf angesehen: Das Blatt nennt Tag und Ende statt „1-mal diese Woche“.
    func testWeeklyDoseFromLastWeekNamesItsDay() throws {
        let sunday = date(2026, 11, 22, 9)
        let dose = WeekStatus.SupplementTaken(date: sunday, supplement: .b12, weekly: true)
        let story = try XCTUnwrap(DoseStory.of([dose], targets: daily, calendar: calendar))
        XCTAssertEqual(story, .weekly(taken: sunday, until: date(2026, 11, 28, 0)))
        let text = story.text(calendar: calendar)
        XCTAssertNotEqual(text, T("field.ticked.once", 1))
        XCTAssertTrue(text.contains("22"), text)
        XCTAssertTrue(text.contains("28"), text)
        let tablets = [23, 24].map { WeekStatus.SupplementTaken(date: date(2026, 11, $0), supplement: .b12, weekly: false) }
        XCTAssertEqual(DoseStory.of(tablets, targets: weekly, calendar: calendar), .ticked(times: 2))
        XCTAssertEqual(DoseStory.of([dose] + tablets, targets: weekly, calendar: calendar), .ticked(times: 2))
        XCTAssertNil(DoseStory.of([], targets: weekly, calendar: calendar))
        for language in LanguageTests.all {
            XCTAssertEqual(try LanguageTests.text("field.ticked.weekly", language).components(separatedBy: "%@").count, 3, language)
        }
    }

    /// Montag genommen, am nächsten Sonntag wieder: Die neue Dosis kommt dazu, die alte bleibt.
    func testNextWeeklyDoseIsAddedNotDeleted() {
        let monday = WeekStatus.SupplementTaken(date: date(2026, 11, 23, 8), supplement: .b12, weekly: true)
        let sunday = date(2026, 11, 29, 9)
        func state(_ taken: [WeekStatus.SupplementTaken], _ targets: NutrientTargets, _ now: Date) -> SupplementRowState {
            SupplementRowState.of(.b12, taken: taken, targets: targets, now: now, calendar: calendar)
        }
        XCTAssertEqual(state([monday], weekly, sunday), SupplementRowState(isOn: true, weeklyDose: monday.date, offersNew: true, tap: .add))
        let again = WeekStatus.SupplementTaken(date: sunday, supplement: .b12, weekly: true)
        // Versehentlich getippt: Zurückgenommen wird nur die von heute.
        XCTAssertEqual(state([monday, again], weekly, sunday), SupplementRowState(isOn: true, weeklyDose: sunday, offersNew: false, tap: .remove([1])))
        // Nach der neuen Dosis gilt B12 weiter bis Samstag.
        XCTAssertEqual(DayCover.on(date(2026, 12, 5), entries: [], supplements: [monday, again], targets: weekly, calendar: calendar).covered, [.b12])
        XCTAssertEqual(state([monday], weekly, date(2026, 11, 23, 20)).tap, .remove([0]))
        XCTAssertEqual(state([monday], weekly, date(2026, 11, 30, 8)), SupplementRowState(isOn: false, weeklyDose: nil, offersNew: false, tap: .add))
        // Tages-Tabletten: gestern zählt nicht für heute, heute lässt sich zurücknehmen.
        let tablet = WeekStatus.SupplementTaken(date: date(2026, 11, 24, 8), supplement: .b12, weekly: false)
        XCTAssertEqual(state([tablet], daily, date(2026, 11, 25)).tap, .add)
        XCTAssertEqual(state([tablet], daily, date(2026, 11, 24, 20)), SupplementRowState(isOn: true, weeklyDose: nil, offersNew: false, tap: .remove([0])))
        // Nach dem Umschalten hakt die Tablette von heute nicht die Wochendosis ab; die laufende Wochendosis nicht die Tablette.
        XCTAssertFalse(state([tablet], weekly, date(2026, 11, 24, 20)).isOn)
        XCTAssertEqual(state([monday], daily, date(2026, 11, 25)), SupplementRowState(isOn: false, weeklyDose: monday.date, offersNew: false, tap: .add))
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
