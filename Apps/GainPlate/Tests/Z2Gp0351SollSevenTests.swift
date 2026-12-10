import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0351 (Bündel 10, Soll-Abgleich Video 7): Lücken aus dem Abgleich, alles nur hinter Vorschau-Schaltern (ab Werk aus).
/// 1. Feld 2 „Nährwerte“ nur zur Orientierung, ohne Wertung; mit Schalter auch ohne Sollbereich.
/// 2. Mahlzeiten-Verbund: „Zuletzt gegessen“ zwischen „Passt noch in deinen Tag“ und den Tageszeiten.
/// 3. Fortschritt: Ziel und „Alle Zahlen“ auch ohne Sollbereich, mit dem Tagesziel und der einen Zählung (`targetWeek`).
final class Z2Gp0351SollSevenTests: XCTestCase {
    private let cal = Calendar.current
    private var year: Int { cal.component(.year, from: .now) }

    private func suite(stage2: Bool = true, rangeOn: Bool = false) -> UserDefaults {
        let name = "gp351-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(stage2, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        d.set(rangeOn, forKey: Z2TargetRange.switchKey)
        return d
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    /// Text zwischen `start` und dem nächsten `end` (für Prüfungen an genau einem Baustein).
    private func block(_ text: String, from start: String, to end: String) throws -> String {
        let begin = try XCTUnwrap(text.range(of: start), start)
        let rest = text[begin.upperBound...]
        let stop = rest.range(of: end)?.lowerBound ?? rest.endIndex
        return String(rest[..<stop])
    }

    private func makePlan() -> GainPlan {
        GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
    }

    private func week(_ days: [(eaten: Double, state: Z2Balance.State?)], target: Double) -> Z2ProgressBoard.TargetWeek {
        let today = cal.startOfDay(for: .now)
        return Z2ProgressBoard.TargetWeek(days: days.enumerated().map { index, day in
            Z2ProgressBoard.TargetDay(date: cal.date(byAdding: .day, value: index - days.count, to: today) ?? today,
                                      eaten: day.eaten, target: target, hasEntries: day.eaten > 0, state: day.state)
        })
    }

    // MARK: Schalter

    func testSwitchKeysAndDefaults() {
        XCTAssertEqual(Z2PreviewFlags.macroFieldKey, "gp.preview.macroField")
        XCTAssertEqual(Z2PreviewFlags.mealsRecentKey, "gp.preview.mealsRecent")
        XCTAssertEqual(Z2PreviewFlags.progressGoalKey, "gp.preview.progressGoal")
        let d = suite()
        XCTAssertFalse(Z2PreviewFlags.macroField(defaults: d), "ab Werk aus")
        XCTAssertFalse(Z2PreviewFlags.mealsRecent(defaults: d), "ab Werk aus")
        XCTAssertFalse(Z2PreviewFlags.progressGoal(defaults: d), "ab Werk aus")
        for key in [Z2PreviewFlags.macroFieldKey, Z2PreviewFlags.mealsRecentKey, Z2PreviewFlags.progressGoalKey] {
            XCTAssertTrue(AppDataWipe.removes(key), "„Alle Daten löschen“ nimmt auch diesen Schalter mit: \(key)")
        }
    }

    func testSwitchesOnlyInStage2() {
        let d = suite()
        d.set(true, forKey: Z2PreviewFlags.macroFieldKey)
        d.set(true, forKey: Z2PreviewFlags.mealsRecentKey)
        d.set(true, forKey: Z2PreviewFlags.progressGoalKey)
        XCTAssertTrue(Z2PreviewFlags.macroField(defaults: d))
        XCTAssertTrue(Z2PreviewFlags.mealsRecent(defaults: d))
        XCTAssertTrue(Z2PreviewFlags.progressGoal(defaults: d))

        let old = suite(stage2: false)
        old.set(true, forKey: Z2PreviewFlags.macroFieldKey)
        old.set(true, forKey: Z2PreviewFlags.mealsRecentKey)
        old.set(true, forKey: Z2PreviewFlags.progressGoalKey)
        XCTAssertFalse(Z2PreviewFlags.macroField(defaults: old), "alte Oberfläche bleibt unverändert")
        XCTAssertFalse(Z2PreviewFlags.mealsRecent(defaults: old))
        XCTAssertFalse(Z2PreviewFlags.progressGoal(defaults: old))
    }

    func testRangeOnKeepsTheExistingCards() {
        let d = suite(rangeOn: true)
        d.set(true, forKey: Z2PreviewFlags.macroFieldKey)
        d.set(true, forKey: Z2PreviewFlags.mealsRecentKey)
        d.set(true, forKey: Z2PreviewFlags.progressGoalKey)
        XCTAssertFalse(Z2PreviewFlags.macroField(defaults: d), "mit Sollbereich steht Feld 2 schon da")
        XCTAssertFalse(Z2PreviewFlags.progressGoal(defaults: d), "mit Sollbereich gelten die Sollbereich-Karten")
        XCTAssertTrue(Z2PreviewFlags.mealsRecent(defaults: d), "Mahlzeiten-Verbund mit und ohne Sollbereich")
    }

    func testPreviewPageHasTheThreeRows() throws {
        let page = try source("Sources/Views/Z2PreviewPage.swift")
        XCTAssertTrue(page.contains("@AppStorage(Z2PreviewFlags.macroFieldKey) private var macroField = false"))
        XCTAssertTrue(page.contains("@AppStorage(Z2PreviewFlags.mealsRecentKey) private var mealsRecent = false"))
        XCTAssertTrue(page.contains("@AppStorage(Z2PreviewFlags.progressGoalKey) private var progressGoal = false"))
        XCTAssertTrue(page.contains("Toggle(T(\"gp351.macroField\"), isOn: $macroField)"))
        XCTAssertTrue(page.contains("Toggle(T(\"gp351.mealsRecent\"), isOn: $mealsRecent)"))
        XCTAssertTrue(page.contains("Toggle(T(\"gp351.progressGoal\"), isOn: $progressGoal)"))
        XCTAssertTrue(page.contains("Text(T(\"gp351.footer\"))"))
    }

    // MARK: 1. Feld 2 „Nur zur Orientierung“

    func testMacroCardIsGuidanceOnly() throws {
        let card = try block(try source("Sources/Views/Z2RangeViews.swift"),
                             from: "struct Z2MacroInfoCard: View {", to: "enum Z2RangeIntro")
        XCTAssertTrue(card.contains("Text(T(\"gp300.macros.note\"))"), "kleines Etikett „Nur zur Orientierung“")
        XCTAssertTrue(card.contains(".font(.caption)"))
        for rating in ["balanceGood", "destructiveText", "kcalAccent", "Z2Balance.state", "Z2TargetRange.position",
                       "gp291.delta", "gp300.word", "gp349.day", "checkmark", "xmark"] {
            XCTAssertFalse(card.contains(rating), "keine Wertung im Nährwerte-Feld: \(rating)")
        }
        XCTAssertTrue(card.contains("style.accent(for: macro)"), "Balken in der Farbe des Nährwerts, nicht nach Lage")
        XCTAssertEqual(T("gp300.macros.note").isEmpty, false)
    }

    func testMacroFieldWiringOnToday() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("@AppStorage(Z2PreviewFlags.macroFieldKey) private var previewMacroField = false"))
        let only = try block(today, from: "private var balanceOnlyCard: some View {", to: "private var mealUndoRow")
        XCTAssertTrue(only.contains("showsMacros: !separate)"))
        XCTAssertTrue(only.contains("if separate {\n                Z2MacroInfoCard(summary: summary)"))
        let card = try source("Sources/Views/Z2BalanceCard.swift")
        XCTAssertTrue(card.contains("var showsMacros: Bool = true"), "ab Werk mit Nährwerten wie bisher")
        XCTAssertTrue(card.contains("accessibilityText(values, includesMacros: showsMacros)"))
    }

    func testAccessibilityTextWithoutMacros() {
        let values = Z2Balance.Values(goal: 2_500, eaten: 1_200, protein: 80, carbs: 150, fat: 40,
                                      proteinGoal: 140, carbsGoal: 300, fatGoal: 80, burned: nil, steps: nil,
                                      activities: [], isBudget: false, hasEstimates: false)
        let protein: String = T("gp291.macro.protein")
        XCTAssertTrue(Z2Balance.accessibilityText(values).contains(protein), "ab Werk mit Nährwerten")
        XCTAssertFalse(Z2Balance.accessibilityText(values, includesMacros: false).contains(protein),
                       "mit eigenem Feld 2 nicht zweimal vorgelesen")
        XCTAssertEqual(Z2Balance.accessibilityText(values), Z2Balance.accessibilityText(values, includesMacros: true))
    }

    // MARK: 2. Mahlzeiten im Verbund

    func testLastEatenSkipsFittingAndKeepsOrder() {
        let base = Date(timeIntervalSince1970: 1_000_000)
        let meals: [Meal] = (0..<8).map { Meal(date: base.addingTimeInterval(Double(-$0) * 3_600), name: "Essen \($0)",
                                                kcal: 300 + Double($0) * 100, protein: 10) }
        let recent = Z2MealsTab.recent(meals)
        let fitting = Array(recent.prefix(2))
        let last = Z2MealsRecent.lastEaten(recent, excluding: fitting)
        XCTAssertEqual(last.map(\.name), ["Essen 2", "Essen 3", "Essen 4", "Essen 5", "Essen 6"])
        XCTAssertEqual(last.count, Z2MealsRecent.shownLimit)
        XCTAssertEqual(Z2MealsRecent.lastEaten(recent, excluding: []).first?.name, "Essen 0", "jüngstes zuerst")
        XCTAssertTrue(Z2MealsRecent.lastEaten([], excluding: fitting).isEmpty)
        XCTAssertTrue(Z2MealsRecent.lastEaten(recent, excluding: [], limit: 0).isEmpty)
    }

    func testMealsTabCombinesAllThreeParts() throws {
        let meals = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(meals.contains("sectionTitle(T(\"gp300.meals.fits\"))"), "Passt noch in deinen Tag")
        XCTAssertTrue(meals.contains("sectionTitle(T(\"gp294.recent\"))"), "Zuletzt gegessen")
        XCTAssertTrue(meals.contains("ForEach(Z2MealsTab.byTimeOfDay(byTimeSource(lastEaten))) { group in"), "nach Tageszeit")
        XCTAssertTrue(meals.contains("guard previewRecent, query.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }"),
                      "ohne Schalter und beim Suchen wie bisher")
        XCTAssertTrue(meals.contains("guard !lastEaten.isEmpty else { return shownRecent }"), "ohne Abschnitt alle Tageszeiten")
        // Reihenfolge im Verbund: Passt noch, Zuletzt gegessen, Gemerkt, Tageszeiten.
        let fits = try XCTUnwrap(meals.range(of: "sectionTitle(T(\"gp300.meals.fits\"))")).lowerBound
        let recent = try XCTUnwrap(meals.range(of: "sectionTitle(T(\"gp294.recent\"))")).lowerBound
        let byTime = try XCTUnwrap(meals.range(of: "Z2MealsTab.byTimeOfDay(byTimeSource")).lowerBound
        XCTAssertLessThan(fits, recent)
        XCTAssertLessThan(recent, byTime)
    }

    // MARK: 3. Ziel und Zahlen ohne Sollbereich

    func testZoneUsesTheDailyTargetRule() throws {
        let gain = try XCTUnwrap(Z2TargetProgress.zone(target: 3_000, isBudget: false))
        XCTAssertEqual(gain.low, 3_000 * NewDayStatus.reachedShare, accuracy: 0.001)
        XCTAssertEqual(gain.high, 3_000 * NewDayScore.gainFullUntil, accuracy: 0.001)
        let budget = try XCTUnwrap(Z2TargetProgress.zone(target: 2_000, isBudget: true))
        XCTAssertEqual(budget.high, 2_000 * NewDayScore.budgetFullUntil, accuracy: 0.001)
        XCTAssertNil(Z2TargetProgress.zone(target: 0, isBudget: false))
    }

    func testApproachingOnlyWhenCloser() {
        XCTAssertEqual(Z2TargetProgress.approaching(thisWeek: 2_700, lastWeek: 2_400, target: 3_000, isBudget: false), true)
        XCTAssertEqual(Z2TargetProgress.approaching(thisWeek: 2_400, lastWeek: 2_700, target: 3_000, isBudget: false), false)
        XCTAssertEqual(Z2TargetProgress.approaching(thisWeek: 3_000, lastWeek: 3_100, target: 3_000, isBudget: false), false,
                       "beide im Tagesziel: keine Annäherung gemeldet")
        XCTAssertNil(Z2TargetProgress.approaching(thisWeek: 2_700, lastWeek: nil, target: 3_000, isBudget: false))
        XCTAssertNil(Z2TargetProgress.approaching(thisWeek: 2_700, lastWeek: 2_400, target: 0, isBudget: false))
    }

    func testSummaryUsesTheOneCount() throws {
        let plan = makePlan()
        let counted = week([(2_900, .inTarget), (2_000, .under), (0, nil), (3_600, .over), (3_100, .inTarget)],
                           target: 3_000)
        let summary = try XCTUnwrap(Z2TargetProgress.summary(plan: plan, week: counted, target: 3_000, isBudget: false,
                                                             lastWeekAverage: 2_000, protection: false))
        XCTAssertEqual(summary.goal, .gain)
        XCTAssertEqual(summary.target, 3_000)
        XCTAssertEqual(summary.inTarget, counted.inTarget)
        XCTAssertEqual(summary.rated, counted.ratedCount)
        XCTAssertEqual(summary.rated, 4)
        XCTAssertEqual(try XCTUnwrap(summary.average), try XCTUnwrap(counted.average), accuracy: 0.001)
        XCTAssertEqual(summary.state, Z2Balance.state(eaten: try XCTUnwrap(counted.average), goal: 3_000, isBudget: false))
        XCTAssertEqual(summary.approaching, true)
    }

    func testSummaryWithoutPlanTargetOrDays() {
        let counted = week([(2_900, .inTarget)], target: 3_000)
        XCTAssertNil(Z2TargetProgress.summary(plan: nil, week: counted, target: 3_000, isBudget: false,
                                              lastWeekAverage: nil, protection: false))
        XCTAssertNil(Z2TargetProgress.summary(plan: makePlan(), week: counted, target: 0, isBudget: false,
                                              lastWeekAverage: nil, protection: false))
        let empty = Z2TargetProgress.summary(plan: makePlan(), week: week([(0, nil)], target: 3_000), target: 3_000,
                                             isBudget: false, lastWeekAverage: nil, protection: false)
        XCTAssertNil(empty?.average, "ohne gewertete Tage kein Schnitt und keine Lage")
        XCTAssertNil(empty?.state)
    }

    func testStatusKeysAndTexts() {
        XCTAssertEqual(Z2TargetProgress.statusKey(.under), "gp351.goal.under")
        XCTAssertEqual(Z2TargetProgress.statusKey(.inTarget), "gp351.goal.inside")
        XCTAssertEqual(Z2TargetProgress.statusKey(.over), "gp351.goal.over")
        for key in ["gp351.goal.title", "gp351.goal.target", "gp351.goal.under", "gp351.goal.inside", "gp351.goal.over",
                    "gp351.goal.daysIn", "gp351.goal.closer", "gp351.numbers.target", "gp351.numbers.daysIn",
                    "gp351.section", "gp351.footer", "gp351.macroField", "gp351.mealsRecent", "gp351.progressGoal"] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    func testProgressWiring() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("@AppStorage(Z2PreviewFlags.progressGoalKey) private var previewProgressGoal = false"))
        XCTAssertTrue(progress.contains("} else if data.showsWeekNumbers, let goal = targetGoal(data) {\n"
                                        + "                        // GP-0351"))
        XCTAssertTrue(progress.contains("Z2TargetGoalSummaryCard(summary: goal)"))
        XCTAssertTrue(progress.contains("} else if data.showsWeekNumbers, data.showsWeightNumbers, let goal = targetGoal(data) {"))
        XCTAssertTrue(progress.contains("Z2AllNumbersCard(rows: targetNumbers(data, goal: goal))"))
        let helper = try block(progress, from: "private func targetGoal(", to: "/// „Alle Zahlen“ ohne Sollbereich")
        XCTAssertTrue(helper.contains("guard Z2PreviewFlags.progressGoal(), let plan = planStore.plan else { return nil }"))
        XCTAssertTrue(helper.contains("week: targetWeek(data)"), "dieselbe Woche wie die Wochenkarte")
        XCTAssertTrue(helper.contains("rangeOn: false"))
        XCTAssertTrue(helper.contains("protection: gate.protection"))
        let card = try source("Sources/Views/Z2TargetGoalSummaryCard.swift")
        XCTAssertTrue(card.contains("Z2Units.sentence(\"gp351.goal.target\", Z2Balance.energy(summary.target))"))
        XCTAssertTrue(card.contains("Z2Units.sentence(Z2TargetProgress.statusKey(state), Z2Balance.energy(average))"))
        XCTAssertTrue(card.contains("systemImage: state.symbol"), "Lage immer auch als Zeichen, nicht nur als Wort")
    }

    /// GP-0348: umgerechnete Zahlen nie durch `T()` (gilt auch für die neue Karte und die neuen Zeilen).
    func testNoConvertedNumberThroughT() throws {
        for path in ["Sources/Views/Z2TargetGoalSummaryCard.swift", "Sources/Views/NewProgressView.swift",
                     "Sources/Views/Z2MealsTabView.swift"] {
            let text = try source(path)
            XCTAssertNil(text.range(of: #"T\("gp351[^)]*(energy|energyNumber)\("#, options: .regularExpression), path)
        }
    }
}
