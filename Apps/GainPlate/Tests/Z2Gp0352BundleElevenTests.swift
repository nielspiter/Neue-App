import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0352 (Bündel 11), Punkt 1: eine Auswahl „Profil“ in der Vorschau mit klar benannten Reihenfolgen.
/// Jede Fassung hat genau dieselben Zeilen, nur anders sortiert; „Alle Daten löschen“ steht immer ganz unten.
final class Z2Gp0352ProfileOrderTests: XCTestCase {
    private let all: [NewProfileRows.Row] = NewProfileRows.Row.allCases
    private var expected: Set<NewProfileRows.Row> { Set(all).subtracting([.deleteAll]) }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testEveryVariantHasTheSameRowsOnlyReordered() {
        for variant in Z2PreviewFlags.ProfileVariant.allCases {
            for protection in [false, true] {
                let rows = Z2ProfileFlat.rows(all, cardShown: false, protection: protection, variant: variant)
                XCTAssertEqual(rows.count, expected.count, "\(variant) doppelt oder fehlt")
                XCTAssertEqual(Set(rows), expected, "\(variant)")
                XCTAssertFalse(rows.contains(.deleteAll), "\(variant): Löschen steht abgesetzt ganz unten")
                XCTAssertTrue(rows.contains(.subscription), "\(variant): Abo erreichbar")
                XCTAssertTrue(rows.contains(.legal), "\(variant): Datenschutz und Rechtliches erreichbar")
                if protection { XCTAssertEqual(rows.first, .help, "\(variant): Schutzfall, Hilfe vorn") }
            }
            XCTAssertTrue(Z2ProfileFlat.showsDelete(all))
        }
    }

    func testCardReplacesGoalOnlyWhereItSaysSo() {
        for variant in Z2PreviewFlags.ProfileVariant.allCases {
            let rows = Z2ProfileFlat.rows(all, cardShown: true, protection: false, variant: variant)
            let missing = expected.subtracting(rows)
            XCTAssertTrue(missing.isEmpty || missing == [.goals], "\(variant): höchstens „Ziel“ steckt in der Plan-Karte")
        }
    }

    func testThreeClearlyDifferentOrders() {
        let plan = Z2ProfileFlat.rows(all, cardShown: false, protection: false, variant: .rank1)
        let me = Z2ProfileFlat.rows(all, cardShown: false, protection: false, variant: .me)
        let everyday = Z2ProfileFlat.rows(all, cardShown: false, protection: false, variant: .everyday)
        XCTAssertEqual(plan.first, .goals, "Plan zuerst")
        XCTAssertEqual(Array(me.prefix(2)), [.angaben, .goals], "Ich zuerst: Angaben, dann Plan")
        XCTAssertEqual(Array(everyday.prefix(3)), [.settings, .reminders, .health], "Alltag zuerst")
        XCTAssertEqual(everyday[3], .goals, "danach der Plan")
        XCTAssertNotEqual(plan, me)
        XCTAssertNotEqual(me, everyday)
        XCTAssertEqual(Z2ProfileFlat.planCardIndex(in: me), 1, "Plan-Karte nach den Angaben")
        XCTAssertEqual(Z2ProfileFlat.planCardIndex(in: everyday), 3, "Plan-Karte nach dem Alltag")
        XCTAssertEqual(Z2ProfileFlat.previewTitleKey(variant: .me, before: .angaben, in: me), "gp323.section.about")
        XCTAssertEqual(Z2ProfileFlat.previewTitleKey(variant: .everyday, before: .settings, in: everyday),
                       "gp352.section.everyday")
        XCTAssertNil(Z2ProfileFlat.previewTitleKey(variant: .everyday, before: .reminders, in: everyday))
    }

    func testNamesAreUnderstandableAndOldValuesStillRead() {
        for variant in Z2PreviewFlags.ProfileVariant.allCases {
            let text = T(variant.titleKey)
            XCTAssertNotEqual(text, variant.titleKey)
            XCTAssertFalse(text.lowercased().contains("platz") || text.lowercased().contains("rank"), text)
        }
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("rank2"), .rank1)
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("rank3"), .rank1)
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("rank5"), .rank1)
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("everyday"), .everyday)
        XCTAssertNil(Z2PreviewFlags.ProfileVariant.stored("x"))
    }

    func testFactoryUnchangedAndDeleteRenderedLast() throws {
        let suite = "gp352-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .standard, "ab Werk Bisher")
        XCTAssertFalse(Z2ProfileFlat.isOn(defaults: d))
        let profile = try source("Sources/Views/NewProfileView.swift")
        let loop = try XCTUnwrap(profile.range(of: "ForEach(Array(flatRows.enumerated()), id: \\.element)"))
        let delete = try XCTUnwrap(profile.range(of: "rowCard(.deleteAll)"))
        XCTAssertLessThan(loop.lowerBound, delete.lowerBound, "Löschen nach allen Zeilen")
    }
}

/// GP-0352 (Bündel 11), Punkte 2 bis 9: dieselben gezählten Tage überall, Nährwerte je Tag (nur alte Oberfläche
/// betroffen), Woche davor nach Auswahl, Lage am eigenen Tagesziel, Zuschlag wie „Heute“, Form B/D ohne
/// Nährwert-Farben, kein „0 von 0“, keine doppelten Gerichte.
final class Z2Gp0352CountAndProgressTests: XCTestCase {
    private let cal = Calendar.current
    private var now: Date { cal.date(byAdding: .hour, value: 20, to: cal.startOfDay(for: .now)) ?? .now }
    private var today: Date { cal.startOfDay(for: now) }
    private var year: Int { cal.component(.year, from: .now) }

    private func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today) ?? today }
    private func noon(_ offset: Int) -> Date { cal.date(byAdding: .hour, value: 12, to: day(offset)) ?? day(offset) }
    private func key(_ offset: Int) -> String { DayCompleteness.dayKey(day(offset), calendar: cal) }
    /// Die sieben Tage vor heute (die Woche von Wochenbericht und Wochenrückblick).
    private var lastWeek: [Date] { (1...7).reversed().map { day(-$0) } }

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

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // MARK: 2. Dieselben Tage in Wochenbericht, Wochenrückblick und Fortschritt

    /// Sollbereich an, Ziel 3.200 über dem Bereich (2.630 bis 2.880). Tag -6 Schutztag, Tag -2 mit 3.100 kcal liegt
    /// über dem Bereich, aber unter dem Ziel (neutral, wie die Karte). Gezählt: -5, -4, -3, -1.
    func testRangeWeekCountsTheSameDaysEverywhere() throws {
        let plan = makePlan(target: 3_200)
        let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_630, high: 2_880, raisedByFloor: false)
        let list = meals([-6: 2_700, -5: 2_700, -4: 2_800, -3: 2_625, -2: 3_100, -1: 3_300])
        let excluded: Set<String> = [key(-6)]
        let expected: Double = (2_700 + 2_800 + 2_625 + 3_300) / 4

        let bars = Z2OneCount.bars(for: lastWeek, meals: list, plan: plan, dayTargets: .empty, rangeOn: true, today: now,
                                   calendar: cal)
        let progress = Z2ProgressBoard.ratedWeek(bars, range: range, incomplete: excluded, neutralToday: true, today: now,
                                                 calendar: cal)
        XCTAssertEqual(progress.ratedCount, 4)
        XCTAssertEqual(try XCTUnwrap(progress.average), expected, accuracy: 0.001)
        let shared = try XCTUnwrap(Z2OneCount.counted(bars, mode: .range, range: range, excluded: excluded, isBudget: false,
                                                      neutralToday: true, today: now, calendar: cal))
        XCTAssertEqual(shared.rated, 4)
        XCTAssertEqual(try XCTUnwrap(shared.average), expected, accuracy: 0.001)

        let report = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today,
                                          incompleteDays: excluded, range: range, dayTargets: .empty, rangeOn: true,
                                          shownRounding: true, calendar: cal)
        XCTAssertEqual(report.daysRated, 4, "Wochenbericht")
        XCTAssertEqual(report.averageKcal, expected, accuracy: 0.001, "Wochenbericht ohne den neutralen Tag")
        XCTAssertEqual(report.loggedDays, 5, "Tage mit Einträgen bleiben getrennt")

        let review = WeekReview.content(meals: list, weights: [], plan: plan, state: .normal, mode: .range,
                                        targetRange: range, dayTargets: .empty, protectionDays: excluded, now: now,
                                        calendar: cal)
        XCTAssertEqual(review.countedDays, 4, "Wochenrückblick")
        XCTAssertEqual(review.averageKcal, expected, accuracy: 0.001, "Wochenrückblick")
        XCTAssertTrue(review.showsNumbers)
    }

    /// Sollbereich aus, Ziel 3.000. Tag -6 Schutztag, Tag -4 nur ein Eintrag mit 0 kcal. Gezählt: -5, -3, -2.
    func testTargetWeekCountsTheSameDaysEverywhere() throws {
        let plan = makePlan(target: 3_000)
        let list = meals([-6: 2_900, -5: 2_900, -4: 0, -3: 3_600, -2: 2_000])
        let excluded: Set<String> = [key(-6)]
        let expected: Double = (2_900 + 3_600 + 2_000) / 3

        let bars = Z2OneCount.bars(for: lastWeek, meals: list, plan: plan, dayTargets: .empty, rangeOn: false, today: now,
                                   calendar: cal)
        let progress = Z2ProgressBoard.targetWeek(bars, isBudget: false, incomplete: excluded, neutralToday: true,
                                                  today: now, calendar: cal)
        XCTAssertEqual(progress.ratedCount, 3)
        XCTAssertEqual(try XCTUnwrap(progress.average), expected, accuracy: 0.001)

        let report = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today,
                                          incompleteDays: excluded, zone: true, dayTargets: .empty, rangeOn: false,
                                          shownRounding: true, calendar: cal)
        XCTAssertEqual(report.daysRated, progress.ratedCount)
        XCTAssertEqual(report.averageKcal, expected, accuracy: 0.001)
        let body = WeeklyDigest.body(report, state: .normal)
        let average: String = Z2Balance.energy(report.averageKcal.insightStep(50))
        XCTAssertTrue(body.contains(Z2Units.sentence("gp352.report.average", average, 3)), body)

        let review = WeekReview.content(meals: list, weights: [], plan: plan, state: .normal, mode: .target,
                                        dayTargets: .empty, protectionDays: excluded, now: now, calendar: cal)
        XCTAssertEqual(review.countedDays, progress.ratedCount)
        XCTAssertEqual(review.averageKcal, expected, accuracy: 0.001)
    }

    /// Alte Oberfläche und Stufe 1 (`mode` nil): wie bisher, Schnitt aller eingetragenen Tage.
    func testOldSurfaceUnchanged() {
        let list = meals([-5: 2_000, -4: 0, -3: 4_000])
        let old = WeeklyDigest.summary(meals: list, weights: [], plan: nil, from: day(-7), to: today, calendar: cal)
        XCTAssertNil(old.daysRated)
        XCTAssertEqual(old.averageKcal, 2_000, accuracy: 0.001, "drei Tage mit Einträgen, auch der mit 0 kcal")
        let review = WeekReview.content(meals: list, weights: [], plan: nil, state: .normal, now: now, calendar: cal)
        XCTAssertNil(review.countedDays)
        XCTAssertEqual(review.loggedDays, 3)
    }

    func testNoCountedDayGivesACalmSentence() {
        let s = WeeklyDigest.Summary(loggedDays: 2, averageKcal: 0, hasEstimates: false, daysInTarget: 0,
                                     daysWithTarget: 0, budget: false, trendChangeKg: nil, daysRated: 0,
                                     daysInTargetZone: 0)
        XCTAssertEqual(WeeklyDigest.body(s, state: .normal), T("gp352.report.noneCounted"))
    }

    func testCountWiring() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("mode: Z2OneCount.mode(), targetRange: targetRange, history: Z2RangeHistory.load(),"))
        XCTAssertTrue(try source("Sources/WeeklyDigest.swift").contains("Z2OneCount.counted(bars, mode: countMode"))
        XCTAssertTrue(try source("Sources/WeekReview.swift").contains("gp352.weekReview.counted"))
    }

    // MARK: 3. Nährwerte je Tag: Tagebuch, „Meine Woche“ und Tageskarte gibt es nur in der alten Oberfläche

    func testDiaryWeekAndDayCardAreOldSurfaceOnly() throws {
        XCTAssertFalse(NewSurface.tabs.contains("diary"))
        XCTAssertFalse(NewSurface.stage2Tabs.contains("diary"))
        XCTAssertTrue(NewSurface.legacyTabs.contains("diary"))
        let root = try source("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("} else {\n                        TodayView(onScan:"), "alte Startseite nur ohne neue Oberfläche")
        let oldToday = try source("Sources/Views/TodayView.swift")
        XCTAssertTrue(oldToday.contains("MyWeekView()"))
        XCTAssertTrue(oldToday.contains("TodayDayCard(dayMeals:"))
        for path in ["Sources/Views/NewTodayView.swift", "Sources/Views/NewProgressView.swift",
                     "Sources/Views/Z2MealsTabView.swift", "Sources/Views/NewProfileView.swift"] {
            let text = try source(path)
            XCTAssertFalse(text.contains("MyWeekView(") || text.contains("TodayDayCard(") || text.contains("DiaryView("), path)
        }
        // Auf der neuen Oberfläche zeigt „Heute“ (auch für vergangene Tage) die Nährwerte des Tages (GP-0350c).
        XCTAssertTrue(try source("Sources/Views/NewTodayView.swift")
            .contains("return Z2DayTargets.macros(on: day, book: Z2DayTargets.load(), rangeOn: Z2TargetRange.isOn())"))
    }

    func testDayMacrosRule() {
        let stored = Z2DayTargets.Entry(off: 2_800, on: 2_700, braked: false,
                                        macrosOff: Z2DayTargets.Macros(protein: 150, carbs: 300, fat: 80),
                                        macrosOn: Z2DayTargets.Macros(protein: 140, carbs: 280, fat: 75))
        let book = Z2DayTargets.Book(entries: [key(-2): stored])
        XCTAssertEqual(Z2DayTargets.macros(on: day(-2), book: book, rangeOn: false, today: now, calendar: cal)?.carbs, 300)
        XCTAssertEqual(Z2DayTargets.macros(on: day(-2), book: book, rangeOn: true, today: now, calendar: cal)?.carbs, 280)
        XCTAssertNil(Z2DayTargets.macros(on: today, book: book, rangeOn: false, today: now, calendar: cal), "heute: Plan")
    }

    // MARK: 4. Woche davor folgt der gewählten Woche

    func testWeekBeforeFollowsTheSelectedWeek() {
        let byDay: [Date: Double] = [day(-10): 1_000, day(-16): 3_000, day(-17): 0]
        XCTAssertEqual(Z2ProgressBoard.weekBeforeAverage(byDay: byDay, excluded: [], weeksBack: 0, today: now,
                                                         calendar: cal), 1_000)
        XCTAssertEqual(Z2ProgressBoard.weekBeforeAverage(byDay: byDay, excluded: [], weeksBack: 1, today: now,
                                                         calendar: cal), 3_000, "Woche vor der letzten Woche")
        XCTAssertNil(Z2ProgressBoard.weekBeforeAverage(byDay: byDay, excluded: [key(-16)], weeksBack: 1, today: now,
                                                       calendar: cal), "ohne Schutztage und unvollständige Tage")
        XCTAssertNil(Z2ProgressBoard.weekBeforeAverage(byDay: byDay, excluded: [], weeksBack: 2, today: now, calendar: cal))
    }

    func testBothGoalCardsUseTheSelectedWeek() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("excluded: Z2OneCount.excludedDays(), weeksBack: weeksBack, today: .now,"))
        XCTAssertFalse(progress.contains("(7..<14)"), "keine feste Woche mehr")
        XCTAssertTrue(progress.contains("lastWeek: lastWeekAverage(), range: range))"), "Sollbereich-Karte")
        XCTAssertTrue(progress.contains("lastWeekAverage: lastWeekAverage(),"), "Karte ohne Sollbereich")
    }

    // MARK: 5. Wochenschnitt am Schnitt der eigenen Tagesziele

    func testAverageRatedAgainstTheCountedDaysTargets() throws {
        // Vorige Tage: Ziel 2.000, gegessen je 2.100 (im Tagesziel); seit der Änderung gilt 3.000.
        let days: [Z2ProgressBoard.TargetDay] = [-3, -2].map { (offset: Int) -> Z2ProgressBoard.TargetDay in
            Z2ProgressBoard.TargetDay(date: day(offset), eaten: 2_100, target: 2_000, hasEntries: true,
                                      state: Z2Balance.state(eaten: 2_100, goal: 2_000, isBudget: false))
        }
        let week = Z2ProgressBoard.TargetWeek(days: days)
        XCTAssertEqual(week.inTarget, 2)
        XCTAssertEqual(try XCTUnwrap(week.averageTarget), 2_000, accuracy: 0.001)
        let summary = try XCTUnwrap(Z2TargetProgress.summary(plan: makePlan(target: 3_000), week: week, target: 3_000,
                                                             isBudget: false, lastWeekAverage: nil, protection: false))
        XCTAssertEqual(summary.target, 3_000, "gezeigt wird das heutige Tagesziel")
        XCTAssertEqual(summary.state, .inTarget, "Lage passt zu „2 von 2 im Tagesziel“")
        XCTAssertEqual(summary.inTarget, 2)
        XCTAssertNil(Z2ProgressBoard.TargetWeek(days: []).averageTarget)
    }

    // MARK: 6. Tagesziel wie auf „Heute“

    func testProgressTargetIncludesTheHealthBonusLikeToday() throws {
        XCTAssertTrue(try source("Sources/Views/NewProgressView.swift").contains("+ Z2Activity.goalBonus(day: .now, gate: gate)"))
        XCTAssertTrue(try source("Sources/Views/NewTodayView.swift")
            .contains("extraKcal: Z2Activity.goalBonus(day: day, gate: gate)"))
    }

    // MARK: 7. Bilanz-Formen ohne Nährwert-Farben, wenn die Nährwerte im eigenen Feld stehen

    func testBalanceFormsWithoutMacros() throws {
        let card = try source("Sources/Views/Z2BalanceCard.swift")
        XCTAssertTrue(card.contains("if showsMacros {\n            macroSegmentBar\n        } else {"))
        XCTAssertTrue(card.contains(".frame(minHeight: showsMacros ? pageHeight : compactPageHeight)"))
        XCTAssertTrue(card.contains("var showsMacros: Bool = true"), "ab Werk wie bisher")
    }

    // MARK: 8. Kein „0 von 0“

    func testNoZeroOfZero() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("if rated.ratedCount > 0 {\n            rows.append((T(\"gp300.numbers.daysIn\")"))
        XCTAssertTrue(progress.contains("if goal.rated > 0 {\n            rows.append((T(\"gp351.numbers.daysIn\")"))
        let card = try source("Sources/Views/Z2TargetGoalSummaryCard.swift")
        XCTAssertTrue(card.contains("if let average = summary.average, let state = summary.state {"),
                      "Karte: Zähler nur mit Schnitt, also mit gezähltem Tag")
    }

    // MARK: 9. Kein Gericht doppelt (nur mit Vorschau-Schalter)

    func testTimeOfDayWithoutFittingDishes() {
        let recent: [Meal] = (0..<4).map { (index: Int) -> Meal in
            Meal(date: noon(-index - 1), name: "Essen \(index)", kcal: 500, protein: 20)
        }
        let picked = Z2MealsRecent.timeOfDaySource(recent, lastEaten: [recent[1]], fitting: [recent[0]])
        XCTAssertEqual(picked.map(\.name), ["Essen 2", "Essen 3"])
        XCTAssertEqual(Z2MealsRecent.timeOfDaySource(recent, lastEaten: [], fitting: []).count, 4)
    }

    func testMealsTabFixOnlyBehindTheSwitch() throws {
        let meals = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(meals.contains("if previewRecent, query.trimmingCharacters(in: .whitespaces).isEmpty {\n"
                                     + "            let fitting: [Meal] = room.map"))
        XCTAssertTrue(meals.contains("guard !lastEaten.isEmpty else { return shownRecent }"), "ohne Schalter wie bisher")
    }

    /// GP-0352d (Prüfung Bündel 11): Woche mit Einträgen, aber ohne gezählten Tag: kein „meistens eingetragen“-Satz ohne
    /// Zahlen, und die Gewichtsänderung bleibt sichtbar (sie hängt nicht an gezählten Tagen).
    func testWeekReviewWithoutCountedDays() throws {
        let review = try source("Sources/WeekReview.swift")
        XCTAssertTrue(review.contains("counted == 0 && s.loggedDays > 0 ? T(\"gp352.report.noneCounted\")"))
        XCTAssertTrue(review.contains("if content.showsNumbers || content.countedDays != nil, let change = content.weightChangeKg"))
    }
}
