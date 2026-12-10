import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0349: ein Begriff und eine Zählung je Schalterstellung in der neuen Oberfläche (Stufe 2). Dieselben Tage laufen
/// durch ALLE Zählstellen (Wochenkarte, Kopf-Karte/Tabelle, Monat, Ringe, Wochenbericht, Abzeichen, Tagesblatt) und
/// ergeben überall dieselbe Zahl und denselben Begriff. Vorher: Wochenkarte „2 von 3 im Tagesziel“, Mitteilung „Ziel
/// erreicht an 1 von 3 Tagen“; Monat zählte einen Brems-Tag als „über“, die Karte zeigte ihn neutral.
final class Z2Gp0349OneCountTests: XCTestCase {
    private let cal = Calendar.current
    private var now: Date { cal.date(byAdding: .hour, value: 20, to: cal.startOfDay(for: .now)) ?? .now }
    private var today: Date { cal.startOfDay(for: now) }
    private var year: Int { cal.component(.year, from: .now) }

    private func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today) ?? today }
    private func noon(_ offset: Int) -> Date { cal.date(byAdding: .hour, value: 12, to: day(offset)) ?? day(offset) }
    private func key(_ offset: Int) -> String { DayCompleteness.dayKey(day(offset), calendar: cal) }

    private func suite(rangeOn: Bool) -> UserDefaults {
        let name = "gp349-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        d.set(rangeOn, forKey: Z2TargetRange.switchKey)
        return d
    }

    private func makePlan(target: Double) -> GainPlan {
        var plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
        plan.kcalTarget = target
        return plan
    }

    private func meals(_ eaten: [Int: Double]) -> [Meal] {
        eaten.map { Meal(date: noon($0.key), name: "Essen", kcal: $0.value, protein: 100) }
    }

    /// Die sieben Tage bis heute aus den Einträgen, wie „Heute“, Abzeichen und Fortschritt sie lesen.
    private func week(_ meals: [Meal], plan: GainPlan) -> [NewProgressSummary.DayBar] {
        Z2OneCount.bars(for: Z2OneCount.lastSevenDays(today: now, calendar: cal), meals: meals, plan: plan, today: now,
                        calendar: cal)
    }

    private func table(_ lang: String) throws -> [String: String] {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let file = try XCTUnwrap(Bundle(path: path)?.path(forResource: "Localizable", ofType: "strings"), lang)
        return try XCTUnwrap(NSDictionary(contentsOfFile: file) as? [String: String], lang)
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // MARK: Schalter

    func testModeOnlyInNewSurfaceStage2() {
        XCTAssertEqual(Z2OneCount.mode(defaults: suite(rangeOn: true)), .range)
        XCTAssertEqual(Z2OneCount.mode(defaults: suite(rangeOn: false)), .target)
        let stage1 = suite(rangeOn: true)
        stage1.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertNil(Z2OneCount.mode(defaults: stage1), "Stufe 1 rechnet unverändert")
        let old = suite(rangeOn: false)
        old.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertNil(Z2OneCount.mode(defaults: old), "alte Oberfläche rechnet unverändert")
    }

    // MARK: Schalter aus: nur „im Tagesziel“ (Z2Balance.state)

    /// Ziel 3.000; 2.900, 2.950, 3.500 kcal: überall „2 von 3 im Tagesziel“ (vorher Mitteilung „1 von 3 erreicht“).
    /// Ein Schutztag (2.950) und der laufende Tag zählen nirgends.
    @MainActor
    func testTargetModeSameCountEverywhere() throws {
        let defaults = suite(rangeOn: false)
        let plan = makePlan(target: 3_000)
        for offset in -6...0 { XCTAssertEqual(plan.kcalTarget(on: day(offset), calendar: cal), 3_000, "Ziel Tag \(offset)") }
        let list = meals([-3: 2_900, -2: 2_950, -1: 3_500, -4: 2_950, 0: 600])
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-4), defaults: defaults, calendar: cal)
        let excluded: Set<String> = Z2OneCount.excludedDays(defaults: defaults)
        XCTAssertEqual(excluded, [key(-4)], "Schutztag gemerkt")
        let bars = week(list, plan: plan)

        // Wochenkarte „Fortschritt“ (Z2KcalWeekCard mit `targetWeek`).
        let counted = Z2ProgressBoard.targetWeek(bars, isBudget: false, incomplete: excluded, neutralToday: true, today: now,
                                                 calendar: cal)
        XCTAssertEqual(counted.inTarget, 2)
        XCTAssertEqual(counted.ratedCount, 3, "ohne Schutztag und ohne laufenden Tag")
        XCTAssertEqual(try XCTUnwrap(counted.average), (2_900 + 2_950 + 3_500) / 3, accuracy: 0.01)
        XCTAssertNil(counted.days.last?.state, "laufender Tag zählt erst, wenn er vorbei ist")

        // Abzeichen und gemeinsamer Zähler.
        let count = try XCTUnwrap(Z2OneCount.count(bars, mode: .target, range: nil, excluded: excluded, isBudget: false,
                                                   neutralToday: true, today: now, calendar: cal))
        XCTAssertEqual(count.inside, 2)
        XCTAssertEqual(count.rated, 3)
        XCTAssertTrue(Achievements.kcalGoalMet(plan: plan, meals: list, weights: [], todayKcal: 600, defaults: defaults, now: now))

        // Ringe der Wochenleiste: voll in Akzentfarbe genau an den Tagen, die zählen.
        let rings = Z2OneCount.ringMarks(bars, mode: .target, range: nil, excluded: excluded, isBudget: false, today: now,
                                         calendar: cal)
        XCTAssertEqual(rings.dropLast().filter(\.countedIn).count, 2)
        for (index, bar) in bars.enumerated() where !bar.isToday {
            XCTAssertEqual(rings[index].countedIn, counted.days[index].state == .inTarget, "\(bar.date)")
        }
        XCTAssertFalse(rings[bars.firstIndex { cal.isDate($0.date, inSameDayAs: day(-4)) } ?? 0].countedIn, "Schutztag")
        let overRing = rings[bars.firstIndex { cal.isDate($0.date, inSameDayAs: day(-1)) } ?? 0]
        XCTAssertTrue(overRing.neutral, "über dem Tagesziel: grau, nie Warnfarbe, nicht gezählt")

        // Wochenbericht: derselbe Zähler und derselbe Begriff.
        let digest = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today,
                                          incompleteDays: excluded, zone: true, calendar: cal)
        XCTAssertEqual(digest.daysInTargetZone, 2)
        XCTAssertEqual(digest.daysRated, 3)
        let body = WeeklyDigest.body(digest, state: .normal)
        XCTAssertTrue(body.contains(T("gp349.report.inTarget", 2, 3)), body)
        XCTAssertFalse(body.contains(T("p5.report.reached", 1, 3)), body)
        // Stufe 1 (ohne `zone`) bleibt bei der alten Regel: nur 3.500 gilt als „erreicht“.
        let stage1 = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today, calendar: cal)
        XCTAssertNil(stage1.daysInTargetZone)
        XCTAssertEqual(stage1.daysInTarget, 1)

        // Tagesblatt und Bilanz-Karte „Heute“ (Tagesanzeige): dieselbe Lage je Tag, derselbe Begriff.
        for (index, bar) in bars.enumerated() where bar.hasEntries && !bar.isToday && !excluded.contains(DayCompleteness.dayKey(bar.date, calendar: cal)) {
            let state = Z2Balance.state(eaten: bar.eaten, goal: bar.target, isBudget: false)
            XCTAssertEqual(state, counted.days[index].state, "\(bar.date)")
            let values = Z2Balance.Values(goal: bar.target, eaten: bar.eaten, protein: 0, carbs: 0, fat: 0, proteinGoal: nil,
                                          carbsGoal: nil, fatGoal: nil, burned: nil, steps: nil, activities: [],
                                          isBudget: false, hasEstimates: false)
            XCTAssertEqual(values.state, state)
            XCTAssertEqual(Z2DayZone.wordKey(state), state == .inTarget ? "gp349.day.inTarget"
                           : (state == .over ? "gp349.day.over" : "ns.day.open"))
        }
        // Nur 3.500 allein: kein Abzeichen mehr nach „ab 100 %“, weil der Tag über dem Tagesziel liegt.
        XCTAssertFalse(Achievements.kcalGoalMet(plan: plan, meals: meals([-1: 3_500]), weights: [], todayKcal: 0,
                                                defaults: defaults, now: now))
    }

    // MARK: Schalter an: nur „Sollbereich“ (ratedWeek)

    /// Bereich 2.630–2.880, Tagesziel zum Schutz angehoben auf 3.200: 2.700 und 2.800 im Bereich, 2.625 darunter,
    /// 3.100 neutral (Ziel darüber, wie die Karte), 3.300 darüber; Schutztag (2.700) und laufender Tag zählen nicht.
    /// Überall „2 von 4 im Sollbereich“.
    func testRangeModeSameCountEverywhere() throws {
        let defaults = suite(rangeOn: true)
        let plan = makePlan(target: 3_200)
        for offset in -7...0 { XCTAssertEqual(plan.kcalTarget(on: day(offset), calendar: cal), 3_200, "Ziel Tag \(offset)") }
        let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_630, high: 2_880, raisedByFloor: false)
        let list = meals([-6: 2_700, -5: 2_700, -4: 2_800, -3: 2_625, -2: 3_100, -1: 3_300, 0: 1_200])
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-6), defaults: defaults, calendar: cal)
        let excluded: Set<String> = Z2OneCount.excludedDays(defaults: defaults)
        let bars = week(list, plan: plan)

        // Fortschritt: Kopf-Karte, Wochen-Leisten, Tabelle (alle `ratedWeek`).
        let rated = Z2ProgressBoard.ratedWeek(bars, range: range, incomplete: excluded, neutralToday: true, today: now,
                                              calendar: cal)
        XCTAssertEqual(rated.inside, 2)
        XCTAssertEqual(rated.ratedCount, 4)
        let brake = try XCTUnwrap(rated.days.first { cal.isDate($0.date, inSameDayAs: day(-2)) })
        XCTAssertNil(brake.position, "Ziel über dem Bereich: neutral wie die Karte, nicht „über“")
        XCTAssertEqual(rated.days.first { cal.isDate($0.date, inSameDayAs: day(-1)) }?.position, .above)
        XCTAssertNil(rated.days.first { cal.isDate($0.date, inSameDayAs: day(-6)) }?.position, "Schutztag")
        XCTAssertNil(rated.days.last?.position, "laufender Tag")

        // Gemeinsamer Zähler (Abzeichen).
        let count = try XCTUnwrap(Z2OneCount.count(bars, mode: .range, range: range, excluded: excluded, isBudget: false,
                                                   neutralToday: true, today: now, calendar: cal))
        XCTAssertEqual(count.inside, 2)
        XCTAssertEqual(count.rated, 4)
        XCTAssertNil(Z2OneCount.count(bars, mode: .range, range: nil, isBudget: false, neutralToday: true), "ohne Bereich nichts")

        // Monat: dieselbe Wertung je Tag (Tage im selben Monat).
        let byDay = Z2ProgressBoard.eatenByDay(list.map { (date: $0.date, kcal: $0.kcal) }, calendar: cal)
        let month = Z2ProgressBoard.monthDays(month: today, eatenByDay: byDay, range: range, today: now, neutralToday: true,
                                              targetOn: { plan.kcalTarget(on: $0, calendar: self.cal) },
                                              protectionDays: Z2OneCount.protectionDays(defaults: defaults),
                                              calendar: cal)
        for ratedDay in rated.days where cal.isDate(ratedDay.date, equalTo: today, toGranularity: .month) {
            let cell = try XCTUnwrap(month.first { cal.isDate($0.date, inSameDayAs: ratedDay.date) })
            XCTAssertEqual(cell.position, ratedDay.position, "\(ratedDay.date)")
        }

        // Ringe: voll in Akzentfarbe genau an den Tagen im Bereich.
        let rings = Z2OneCount.ringMarks(bars, mode: .range, range: range, excluded: excluded, isBudget: false, today: now,
                                         calendar: cal)
        XCTAssertEqual(rings.dropLast().filter(\.countedIn).count, 2)
        for (index, bar) in bars.enumerated() where !bar.isToday {
            XCTAssertEqual(rings[index].countedIn, rated.days[index].position == .inside, "\(bar.date)")
        }
        let brakeIndex = try XCTUnwrap(bars.firstIndex { cal.isDate($0.date, inSameDayAs: day(-2)) })
        XCTAssertTrue(rings[brakeIndex].neutral)
        XCTAssertFalse(rings.last?.countedIn ?? true, "laufender Tag unter dem Bereich: nicht voll")

        // Wochenbericht.
        let digest = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today,
                                          incompleteDays: excluded, range: range, calendar: cal)
        XCTAssertEqual(digest.daysInRange, 2)
        XCTAssertEqual(digest.daysRated, 4)
        let body = WeeklyDigest.body(digest, state: .normal)
        XCTAssertTrue(body.contains(T("gp309.report.inRange", 2, 4)), body)

        // Tagesblatt und Karte „Heute“: dieselbe Lage (Ziel darüber neutral, laufender Tag unterwegs).
        XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: 3_100, range: range, target: 3_200, braked: true, isRunningDay: false),
                       .raisedForSafety)
        XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: 3_100, range: range, target: 3_200, braked: false, isRunningDay: false),
                       .targetAbove)
        XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: 3_300, range: range, target: 3_200, braked: true, isRunningDay: false),
                       .above)
        XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: 2_700, range: range, target: 3_200, braked: true, isRunningDay: false),
                       .inside)
        XCTAssertEqual(Z2OneCount.rangeVerdict(eaten: 1_200, range: range, target: 3_200, braked: true, isRunningDay: true),
                       .onTheWay)
        for (index, bar) in bars.enumerated() where !bar.isToday && rated.days[index].position != nil {
            let verdict = Z2OneCount.rangeVerdict(eaten: bar.eaten, range: range, target: bar.target, braked: true,
                                                  isRunningDay: false)
            XCTAssertEqual(verdict == .inside, rated.days[index].position == .inside, "\(bar.date)")
        }
    }

    /// Abzeichen mit Sollbereich: nur ein gewerteter Tag im Bereich, nie ein Schutztag.
    @MainActor
    func testBadgeFollowsRangeCount() throws {
        let defaults = suite(rangeOn: true)
        let plan = makePlan(target: 2_800)
        let range = try XCTUnwrap(Z2TargetRange.current(plan: plan, latest: nil, protection: false, defaults: defaults))
        let middle: Double = ((range.low + range.high) / 2).rounded()
        XCTAssertTrue(Achievements.kcalGoalMet(plan: plan, meals: meals([-1: middle]), weights: [], todayKcal: 0,
                                               defaults: defaults, now: now))
        XCTAssertFalse(Achievements.kcalGoalMet(plan: plan, meals: meals([-1: range.low - 300]), weights: [], todayKcal: 0,
                                                defaults: defaults, now: now))
        XCTAssertFalse(Achievements.kcalGoalMet(plan: plan, meals: meals([0: middle]), weights: [], todayKcal: middle,
                                                defaults: defaults, now: now), "laufender Tag zählt erst, wenn er vorbei ist")
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-1), defaults: defaults, calendar: cal)
        XCTAssertFalse(Achievements.kcalGoalMet(plan: plan, meals: meals([-1: middle]), weights: [], todayKcal: 0,
                                                defaults: defaults, now: now), "Schutztag")
    }

    // MARK: Schutztage

    func testProtectionDaysOnlyNotedInNewSurface() {
        let defaults = suite(rangeOn: false)
        Z2OneCount.noteProtectionDay(protection: false, now: noon(-1), defaults: defaults, calendar: cal)
        XCTAssertTrue(Z2OneCount.protectionDays(defaults: defaults).isEmpty)
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-1), defaults: defaults, calendar: cal)
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-1), defaults: defaults, calendar: cal)
        XCTAssertEqual(Z2OneCount.protectionDays(defaults: defaults), [key(-1)])
        let stage1 = suite(rangeOn: false)
        stage1.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        Z2OneCount.noteProtectionDay(protection: true, now: noon(-1), defaults: stage1, calendar: cal)
        XCTAssertTrue(Z2OneCount.protectionDays(defaults: stage1).isEmpty, "Stufe 1 schreibt nichts Neues")
        XCTAssertTrue(AppDataWipe.removes(Z2OneCount.protectionDaysKey), "„Alle Daten löschen“ erfasst den Schlüssel")
    }

    // MARK: Begriffe

    /// Schalter aus: überall „Tagesziel“, nie „Sollbereich“ oder „erreicht“; Schalter an: überall „Sollbereich“.
    func testOneTermPerSwitchPosition() throws {
        let de = try table("de")
        let en = try table("en")
        for key in ["gp291.delta.in", "gp330.zone.in", "gp295.kcal.average", "gp349.day.inTarget", "gp349.day.over",
                    "gp349.report.inTarget"] {
            let value = try XCTUnwrap(de[key], key)
            XCTAssertTrue(value.contains("Tagesziel"), key)
            XCTAssertFalse(value.contains("Sollbereich") || value.lowercased().contains("erreicht"), key)
            let english = try XCTUnwrap(en[key], key).lowercased()
            XCTAssertTrue(english.contains("target"), key)
            XCTAssertFalse(english.contains("target range") || english.contains("reached"), key)
        }
        for key in ["gp300.range.inside", "gp300.word.inside", "gp300.progress.daysIn", "gp300.numbers.daysIn",
                    "gp309.report.inRange"] {
            let value = try XCTUnwrap(de[key], key)
            XCTAssertTrue(value.contains("Sollbereich"), key)
            XCTAssertFalse(value.contains("Tagesziel") || value.lowercased().contains("erreicht"), key)
            XCTAssertTrue(try XCTUnwrap(en[key], key).lowercased().contains("target range"), key)
        }
        for lang in ["de", "en"] {
            let value = try XCTUnwrap(try table(lang)["gp349.report.inTarget"], lang)
            XCTAssertTrue(value.contains("%1$d") && value.contains("%2$d"), lang)
        }
    }

    // MARK: Verdrahtung

    func testWiring() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("Z2OneCount.ringMarks("), "Ringe nach der gültigen Zählung")
        XCTAssertTrue(today.contains("isRunningDay: isToday && Z2TargetRange.neutralToday(),\n                            range: targetRange)"))
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("counted: targetWeek(data)"), "Wochenkarte nach `targetWeek`")
        XCTAssertTrue(progress.contains("protectionDays: Z2OneCount.protectionDays()"), "Monat ohne Schutztage")
        XCTAssertTrue(progress.contains("incomplete: Z2OneCount.excludedDays(),"), "Woche ohne Schutztage")
        let sheet = try source("Sources/Views/NewDaySheet.swift")
        XCTAssertTrue(sheet.contains("Z2OneCount.mode() == .target"))
        XCTAssertTrue(sheet.contains("Z2OneCount.rangeVerdict("))
        XCTAssertTrue(try source("Sources/WeeklyDigest.swift").contains("zone: mode == .target"))
        XCTAssertTrue(try source("Sources/Achievements.swift").contains("kcalGoalMet(plan: plan"))
    }
}
