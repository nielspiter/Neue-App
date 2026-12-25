import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0350c (Bündel 9 Nachtrag):
/// R3: eine Rundung auch im Schnitt von Wochenbericht (neue Zählung) und Wochenrückblick, wie auf „Fortschritt“.
/// R4: Nährwert-Ziele je Tag im Verlauf (`Z2DayTargets.Entry.macrosOff`/`macrosOn`); vergangene Tage zeigen ihre.
/// Rest: „gezählte Tage“ statt „Tage mit Einträgen“ in `gp295.kcal.average` und `gp300.progress.daysIn`.
final class Z2Gp0350cDayMacrosTests: XCTestCase {
    private let cal = Calendar.current
    private var now: Date { cal.date(byAdding: .hour, value: 20, to: cal.startOfDay(for: .now)) ?? .now }
    private var today: Date { cal.startOfDay(for: now) }
    private var year: Int { cal.component(.year, from: .now) }

    private func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today) ?? today }
    private func noon(_ offset: Int) -> Date { cal.date(byAdding: .hour, value: 12, to: day(offset)) ?? day(offset) }
    private func key(_ offset: Int) -> String { DayCompleteness.dayKey(day(offset), calendar: cal) }

    private func suite() -> UserDefaults {
        let name = "gp350c-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        d.set(false, forKey: Z2TargetRange.switchKey)
        return d
    }

    private func makePlan(target: Double, protein: Double, carbs: Double, fat: Double) -> GainPlan {
        var plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
        plan.kcalTarget = target
        plan.proteinTarget = protein
        plan.carbsTarget = carbs
        plan.fatTarget = fat
        return plan
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // MARK: R3: eine Rundung im Wochenschnitt

    /// Drei Tage: 2.626 kcal geschätzt (gezeigt „ca. 2.650“), 2.878 kcal geschätzt („ca. 2.900“), 3.000 kcal eingetragen.
    /// Wochenrückblick, Wochenbericht der neuen Zählung, Wochenkarte (`averageEaten`) und der Schnitt der Woche davor
    /// (`shownByDay`) geben für dieselben Tage dieselbe Zahl: (2.650 + 2.900 + 3.000) / 3.
    func testWeekAverageUsesTheShownNumbers() throws {
        let list: [Meal] = [
            Meal(date: noon(-3), name: "Foto", kcal: 2_626, protein: 100, origin: .photo),
            Meal(date: noon(-2), name: "Foto", kcal: 2_878, protein: 100, origin: .photo),
            Meal(date: noon(-1), name: "Essen", kcal: 3_000, protein: 100),
        ]
        let expected: Double = (2_650 + 2_900 + 3_000) / 3
        let plan = makePlan(target: 3_000, protein: 150, carbs: 400, fat: 80)

        let review = WeekReview.content(meals: list, weights: [], plan: nil, state: .normal, now: now, calendar: cal)
        XCTAssertEqual(review.averageKcal, expected, accuracy: 0.001, "Wochenrückblick")
        let report = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today, zone: true,
                                          dayTargets: .empty, rangeOn: false, shownRounding: true, calendar: cal)
        XCTAssertEqual(report.averageKcal, expected, accuracy: 0.001, "Wochenbericht (neue Zählung)")

        let bars = Z2OneCount.bars(for: Z2OneCount.lastSevenDays(today: now, calendar: cal), meals: list, plan: plan,
                                   dayTargets: .empty, rangeOn: false, today: now, calendar: cal)
        XCTAssertEqual(try XCTUnwrap(Z2ProgressBoard.averageEaten(bars)), expected, accuracy: 0.001, "Wochenkarte")
        let counted = Z2ProgressBoard.targetWeek(bars, isBudget: false, neutralToday: true, today: now, calendar: cal)
        XCTAssertEqual(try XCTUnwrap(counted.average), expected, accuracy: 0.001, "Zähler der Wochenkarte")
        let byDay: [Double] = Array(Z2ProgressBoard.shownByDay(list, calendar: cal).values)
        XCTAssertEqual(byDay.reduce(0, +) / Double(byDay.count), expected, accuracy: 0.001, "Woche davor")

        // Alte Oberfläche und Stufe 1 rechnen wie bisher mit den eingetragenen Zahlen.
        let old = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today, calendar: cal)
        XCTAssertEqual(old.averageKcal, (2_626 + 2_878 + 3_000) / 3, accuracy: 0.001)
    }

    func testWeekAverageWiring() throws {
        XCTAssertTrue(try source("Sources/WeeklyDigest.swift").contains("shownRounding: mode != nil"))
        XCTAssertTrue(try source("Sources/WeekReview.swift").contains("shownRounding: true"))
    }

    // MARK: R4: Nährwert-Ziele je Tag

    /// Eiweiß, Kohlenhydrate und Fett steigen; vergangene Tage behalten die Nährwerte ihres Tages (Tagesanzeige und
    /// Tagesblatt lesen `NewTodaySummary.targets`), heute gilt der neue Plan.
    func testPastDaysKeepTheirNutrients() throws {
        let defaults = suite()
        let old = makePlan(target: 3_000, protein: 150, carbs: 400, fat: 80)
        var new = old
        new.kcalTarget = 3_400
        new.proteinTarget = 180
        new.carbsTarget = 470
        new.fatTarget = 100
        Z2DayTargets.noteChange(old: old, new: new, now: now, defaults: defaults, calendar: cal)
        let book = Z2DayTargets.load(defaults: defaults)

        let entry = try XCTUnwrap(book.entries[key(-1)])
        XCTAssertEqual(entry.macrosOff, Z2DayTargets.Macros(old.targets(on: day(-1), calendar: cal, rangeOn: false)))
        XCTAssertEqual(entry.macrosOn, Z2DayTargets.Macros(old.targets(on: day(-1), calendar: cal, rangeOn: true)))

        let past = try XCTUnwrap(Z2DayTargets.macros(on: day(-1), book: book, rangeOn: false, today: now, calendar: cal))
        XCTAssertEqual(past.protein, 150)
        XCTAssertEqual(past.fat, 80)
        let shown = NewTodaySummary.make(plan: new, meals: [], day: day(-1), calendar: cal,
                                         kcalTarget: Z2DayTargets.target(on: day(-1), plan: new, book: book,
                                                                         rangeOn: false, today: now, calendar: cal),
                                         dayMacros: past)
        XCTAssertEqual(shown.targets.kcal, 3_000)
        XCTAssertEqual(shown.targetAmount(.protein), 150)
        XCTAssertEqual(shown.targetAmount(.carbs), past.carbs)
        XCTAssertEqual(shown.targetAmount(.fat), 80)

        // Heute: der Plan.
        XCTAssertNil(Z2DayTargets.macros(on: now, book: book, rangeOn: false, today: now, calendar: cal))
        let todayShown = NewTodaySummary.make(plan: new, meals: [], day: today, calendar: cal)
        XCTAssertEqual(todayShown.targetAmount(.protein), 180)
        XCTAssertEqual(todayShown.targetAmount(.fat), 100)

        // Ohne Plan keine Ziele für Kohlenhydrate und Fett, auch nicht aus dem Verlauf.
        let noPlan = NewTodaySummary.make(plan: nil, meals: [], day: day(-1), calendar: cal, dayMacros: past)
        XCTAssertNil(noPlan.targetAmount(.carbs))
        XCTAssertNil(noPlan.targetAmount(.fat))
    }

    /// Tage vor dem ersten festgehaltenen Tag: dieselbe Regel wie fürs Tagesziel (frühester Eintrag); ohne Eintrag und
    /// heute: nil (heutiger Plan).
    func testDaysBeforeTheRecordsAndUnknownDays() throws {
        let defaults = suite()
        let empty = Z2DayTargets.load(defaults: defaults)
        XCTAssertNil(Z2DayTargets.macros(on: day(-3), book: empty, rangeOn: false, today: now, calendar: cal),
                     "nichts festgehalten: heutiger Plan")
        let old = makePlan(target: 3_000, protein: 150, carbs: 400, fat: 80)
        var new = old
        new.proteinTarget = 180
        Z2DayTargets.noteChange(old: old, new: new, now: now, defaults: defaults, calendar: cal)
        let book = Z2DayTargets.load(defaults: defaults)
        guard case .beforeRecords = book.lookup(day(-100), today: now, calendar: cal) else {
            return XCTFail("vor dem ersten Tag")
        }
        let before = try XCTUnwrap(Z2DayTargets.macros(on: day(-100), book: book, rangeOn: false, today: now, calendar: cal))
        XCTAssertEqual(before.protein, 150)
        XCTAssertEqual(before.fat, 80)
    }

    /// Einträge von vor GP-0350c (nur kcal und Bremse) werden weiter gelesen; ihre Nährwerte fallen auf den Plan zurück.
    func testOldEntriesWithoutNutrientsStillDecode() throws {
        let defaults = suite()
        let json = "{\"\(key(-1))\":{\"off\":2900,\"on\":2950,\"braked\":true}}"
        defaults.set(Data(json.utf8), forKey: Z2DayTargets.storageKey)
        let book = Z2DayTargets.load(defaults: defaults)
        let entry = try XCTUnwrap(book.entries[key(-1)])
        XCTAssertEqual(entry.off, 2_900)
        XCTAssertEqual(entry.on, 2_950)
        XCTAssertTrue(entry.braked)
        XCTAssertNil(entry.macrosOff)
        XCTAssertNil(entry.macrosOn)
        XCTAssertNil(Z2DayTargets.macros(on: day(-1), book: book, rangeOn: false, today: now, calendar: cal))
        let plan = makePlan(target: 3_000, protein: 150, carbs: 400, fat: 80)
        let shown = NewTodaySummary.make(plan: plan, meals: [], day: day(-1), calendar: cal, dayMacros: nil)
        XCTAssertEqual(shown.targetAmount(.protein), plan.targets(on: day(-1), calendar: cal).protein)

        // Neue Einträge mit Nährwerten bleiben über Kodieren und Dekodieren gleich.
        let full = Z2DayTargets.Entry(off: 3_000, on: 3_000, braked: false,
                                      macrosOff: Z2DayTargets.Macros(protein: 150, carbs: 400, fat: 80), macrosOn: nil)
        let data = try JSONEncoder().encode(full)
        XCTAssertEqual(try JSONDecoder().decode(Z2DayTargets.Entry.self, from: data), full)
    }

    func testDayMacrosWiring() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("kcalTarget: pastDayTarget, dayMacros: pastDayMacros"))
        XCTAssertTrue(today.contains("Z2DayTargets.macros(on: day, book: Z2DayTargets.load(), rangeOn: Z2TargetRange.isOn())"))
    }

    // MARK: Rest: gezählte Tage

    private func table(_ lang: String) throws -> [String: String] {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let file = try XCTUnwrap(Bundle(path: path)?.path(forResource: "Localizable", ofType: "strings"), lang)
        return try XCTUnwrap(NSDictionary(contentsOfFile: file) as? [String: String], lang)
    }

    /// Beide Zähler zählen gewertete Tage (ohne Schutztage, unvollständige Tage, laufenden Tag): der Text sagt
    /// „gezählte Tage“ wie der Wochenbericht, nicht „Tage mit Einträgen“.
    func testCountersSayCountedDays() throws {
        for lang in ["de", "en"] {
            let t = try table(lang)
            for key in ["gp295.kcal.average", "gp300.progress.daysIn"] {
                let value = try XCTUnwrap(t[key], "\(key) \(lang)")
                XCTAssertTrue(value.contains(lang == "de" ? "gezählten Tagen" : "counted days"), "\(key) \(lang)")
                XCTAssertFalse(value.contains("Einträgen") || value.lowercased().contains("entries"), "\(key) \(lang)")
            }
        }
    }
}
