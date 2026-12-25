import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0353 (Bündel 12), Punkt 1: „Heute“ in der Vorschau als eine Auswahl Bisher / Platz 1 / Platz 1 mit der
/// Wochenleiste ganz oben. Ab Werk unverändert; beide Stellen zeigen dieselbe Wochenleiste (`calendarRow`).
final class Z2Gp0353WeekOnTopTests: XCTestCase {
    private func suite(stage2: Bool = true) -> UserDefaults {
        let name = "gp353-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(stage2, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testFactoryUnchanged() {
        let d = suite()
        XCTAssertEqual(Z2PreviewFlags.homeVariant(defaults: d), .standard)
        XCTAssertFalse(Z2PreviewFlags.home(defaults: d))
        XCTAssertFalse(Z2PreviewFlags.weekOnTop(defaults: d), "ab Werk direkt unter dem Kopf")
    }

    func testOptionExistsInsideTheHomeChoice() {
        XCTAssertEqual(Z2PreviewFlags.HomeVariant.allCases, [.standard, .rank1, .weekTop])
        XCTAssertEqual(Z2PreviewFlags.homeVariantKey, "gp.preview.homeVariant")
        XCTAssertTrue(AppDataWipe.removes(Z2PreviewFlags.homeVariantKey), "„Alle Daten löschen“ entfernt die Wahl")
        XCTAssertFalse(BackupSettings.includes(Z2PreviewFlags.homeVariantKey), "Vorschau gehört zum Gerät")
        for item in Z2PreviewFlags.HomeVariant.allCases {
            XCTAssertNotEqual(T(item.titleKey), item.titleKey, item.titleKey)
        }
    }

    func testVariantsAndOldSwitch() {
        let d = suite()
        d.set(true, forKey: Z2PreviewFlags.homeKey)
        XCTAssertEqual(Z2PreviewFlags.homeVariant(defaults: d), .rank1, "früherer Schalter zählt als Platz 1")
        XCTAssertTrue(Z2PreviewFlags.home(defaults: d))
        XCTAssertFalse(Z2PreviewFlags.weekOnTop(defaults: d))

        d.set(Z2PreviewFlags.HomeVariant.weekTop.rawValue, forKey: Z2PreviewFlags.homeVariantKey)
        XCTAssertTrue(Z2PreviewFlags.home(defaults: d), "Platz 1 bleibt an")
        XCTAssertTrue(Z2PreviewFlags.weekOnTop(defaults: d))

        d.set(Z2PreviewFlags.HomeVariant.standard.rawValue, forKey: Z2PreviewFlags.homeVariantKey)
        XCTAssertFalse(Z2PreviewFlags.home(defaults: d), "die Auswahl gilt vor dem früheren Schalter")

        let old = suite(stage2: false)
        old.set(Z2PreviewFlags.HomeVariant.weekTop.rawValue, forKey: Z2PreviewFlags.homeVariantKey)
        XCTAssertFalse(Z2PreviewFlags.weekOnTop(defaults: old), "nur neue Oberfläche mit Stufe 2")
    }

    func testBothPositionsRenderTheSameWeekRow() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        let head = try XCTUnwrap(today.range(of: "if Z2TodayHead.isOn() {"))
        let other = try XCTUnwrap(today.range(of: "} else {\n                    headerWithStreak",
                                              range: head.upperBound..<today.endIndex))
        let block = String(today[head.upperBound..<other.lowerBound])
        let row = "calendarRow\n                            .listRowInsets(rowInsets).listRowSeparator(.hidden).listRowBackground(Color.clear)"
        XCTAssertEqual(block.components(separatedBy: row).count - 1, 2, "dieselbe Zeile an beiden Stellen")
        let top = try XCTUnwrap(block.range(of: "if weekOnTop {\n                        " + row))
        let bar = try XCTUnwrap(block.range(of: "topBar\n"))
        let below = try XCTUnwrap(block.range(of: "if !weekOnTop {\n                        " + row))
        let cards = try XCTUnwrap(block.range(of: "if Z2CardBook.isOn() { pendingCards }"))
        XCTAssertLessThan(top.lowerBound, bar.lowerBound, "ganz oben: über der Kopfzeile")
        XCTAssertLessThan(bar.lowerBound, below.lowerBound, "bisher: direkt unter der Kopfzeile")
        XCTAssertLessThan(below.lowerBound, cards.lowerBound)
        // Der aufgeklappte Kalender bleibt an beiden Stellen Teil derselben Zeile.
        let rowView = try XCTUnwrap(today.range(of: "@ViewBuilder private var calendarRow: some View {"))
        XCTAssertTrue(today[rowView.upperBound...].prefix(400).contains("Z2CalendarPanel("))
        XCTAssertTrue(today.contains(
            "private var weekOnTop: Bool { _ = (previewHomeOld, previewHomeVariant); return Z2PreviewFlags.weekOnTop() }"))
        XCTAssertTrue(today.contains("showsCapsule: previewHome)"))
    }

    func testPreviewPageOffersThePicker() throws {
        let page = try source("Sources/Views/Z2PreviewPage.swift")
        XCTAssertTrue(page.contains("Picker(T(\"gp324.home\"), selection: $homeVariant) {"))
        XCTAssertTrue(page.contains("ForEach(Z2PreviewFlags.HomeVariant.allCases, id: \\.rawValue) { item in"))
        XCTAssertFalse(page.contains("Toggle(T(\"gp324.home\")"), "keine zweite Wahl für dasselbe")
    }
}

/// GP-0353 (Bündel 12), Punkt 2: „≈“ im Wochenbericht und Wochenrückblick der neuen Zählung nur, wenn ein GEZÄHLTER Tag
/// Schätzungen enthält. Alte Oberfläche unverändert (alle eingetragenen Tage).
final class Z2Gp0353EstimateMarkTests: XCTestCase {
    private let cal = Calendar.current
    private var now: Date { cal.date(byAdding: .hour, value: 20, to: cal.startOfDay(for: .now)) ?? .now }
    private var today: Date { cal.startOfDay(for: now) }
    private var year: Int { cal.component(.year, from: .now) }

    private func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: today) ?? today }
    private func noon(_ offset: Int) -> Date { cal.date(byAdding: .hour, value: 12, to: day(offset)) ?? day(offset) }
    private func key(_ offset: Int) -> String { DayCompleteness.dayKey(day(offset), calendar: cal) }

    private func makePlan(target: Double) -> GainPlan {
        var plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": String(year - 25), "height": "182",
            "weight": "66", "target": "74", "edHistory": "no"
        ]), now: Date(timeIntervalSince1970: 0), rangeSurplus: false)
        plan.kcalTarget = target
        return plan
    }

    private func sure(_ offset: Int, _ kcal: Double) -> Meal {
        Meal(date: noon(offset), name: "Essen", kcal: kcal, protein: 100)
    }

    private func estimate(_ offset: Int, _ kcal: Double) -> Meal {
        Meal(date: noon(offset), name: "Foto", kcal: kcal, protein: 40, confidence: "medium", origin: .photo,
             kcalLow: kcal * 0.8, kcalHigh: kcal * 1.2, proteinLow: 30, proteinHigh: 50)
    }

    private let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_630, high: 2_880, raisedByFloor: false)

    /// Sollbereich an, Ziel 3.200 über dem Bereich: Tag -2 mit 3.100 kcal ist neutral (nicht gezählt), Tag -6 Schutztag.
    /// Nur dort gibt es Schätzungen: kein „≈“.
    func testRangeEstimateOnlyOnUncountedDays() {
        let plan = makePlan(target: 3_200)
        XCTAssertTrue(estimate(-2, 3_100).isEstimate)
        let list: [Meal] = [estimate(-6, 2_700), sure(-5, 2_700), sure(-4, 2_800), estimate(-2, 3_100), sure(-1, 2_700)]
        let excluded: Set<String> = [key(-6)]
        let report = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today,
                                          incompleteDays: excluded, range: range, dayTargets: .empty, rangeOn: true,
                                          shownRounding: true, calendar: cal)
        XCTAssertEqual(report.daysRated, 3)
        XCTAssertFalse(report.hasEstimates, "Schätzung nur an nicht gezählten Tagen")
        XCTAssertFalse(WeeklyDigest.body(report, state: .normal).contains("≈"))

        let review = WeekReview.content(meals: list, weights: [], plan: plan, state: .normal, mode: .range,
                                        targetRange: range, dayTargets: .empty, protectionDays: excluded, now: now,
                                        calendar: cal)
        XCTAssertEqual(review.countedDays, 3)
        XCTAssertFalse(review.hasEstimates, "Wochenrückblick: dieselbe Regel")
    }

    func testRangeEstimateOnACountedDay() {
        let plan = makePlan(target: 3_200)
        let list: [Meal] = [sure(-5, 2_700), estimate(-4, 2_800), sure(-2, 3_100)]
        let report = WeeklyDigest.summary(meals: list, weights: [], plan: plan, from: day(-7), to: today,
                                          range: range, dayTargets: .empty, rangeOn: true, shownRounding: true,
                                          calendar: cal)
        XCTAssertTrue(report.hasEstimates)
        XCTAssertTrue(WeeklyDigest.body(report, state: .normal).contains("≈"))
        let review = WeekReview.content(meals: list, weights: [], plan: plan, state: .normal, mode: .range,
                                        targetRange: range, dayTargets: .empty, now: now, calendar: cal)
        XCTAssertTrue(review.hasEstimates)
    }

    /// Sollbereich aus: Tag -4 Schätzung mit 0 kcal (nicht gezählt), Tag -6 Schutztag mit Schätzung: kein „≈“;
    /// eine Schätzung an einem gezählten Tag setzt es.
    func testTargetModeFollowsTheCountedDays() {
        let plan = makePlan(target: 3_000)
        let excluded: Set<String> = [key(-6)]
        let without: [Meal] = [estimate(-6, 2_900), sure(-5, 2_900), estimate(-4, 0), sure(-3, 3_100)]
        let report = WeeklyDigest.summary(meals: without, weights: [], plan: plan, from: day(-7), to: today,
                                          incompleteDays: excluded, zone: true, dayTargets: .empty, rangeOn: false,
                                          shownRounding: true, calendar: cal)
        XCTAssertEqual(report.daysRated, 2)
        XCTAssertFalse(report.hasEstimates)
        let review = WeekReview.content(meals: without, weights: [], plan: plan, state: .normal, mode: .target,
                                        dayTargets: .empty, protectionDays: excluded, now: now, calendar: cal)
        XCTAssertFalse(review.hasEstimates)

        let with: [Meal] = without + [estimate(-3, 300)]
        let counted = WeeklyDigest.summary(meals: with, weights: [], plan: plan, from: day(-7), to: today,
                                           incompleteDays: excluded, zone: true, dayTargets: .empty, rangeOn: false,
                                           shownRounding: true, calendar: cal)
        XCTAssertTrue(counted.hasEstimates)
        let reviewWith = WeekReview.content(meals: with, weights: [], plan: plan, state: .normal, mode: .target,
                                            dayTargets: .empty, protectionDays: excluded, now: now, calendar: cal)
        XCTAssertTrue(reviewWith.hasEstimates)
    }

    /// Alte Oberfläche (`mode` nil): wie bisher, jede eingetragene Schätzung setzt das Zeichen.
    func testOldSurfaceUnchanged() {
        let list: [Meal] = [sure(-5, 2_000), estimate(-4, 0)]
        let old = WeeklyDigest.summary(meals: list, weights: [], plan: nil, from: day(-7), to: today, calendar: cal)
        XCTAssertNil(old.daysRated)
        XCTAssertTrue(old.hasEstimates)
    }

    func testSharedRuleLivesInTheCount() throws {
        let bars: [NewProgressSummary.DayBar] = [
            NewProgressSummary.DayBar(date: day(-3), eaten: 2_700, target: 3_000, hasEntries: true, isToday: false,
                                      hasEstimates: true),
            NewProgressSummary.DayBar(date: day(-2), eaten: 0, target: 3_000, hasEntries: true, isToday: false,
                                      hasEstimates: false),
        ]
        let counted = try XCTUnwrap(Z2OneCount.counted(bars, mode: .target, range: nil, isBudget: false,
                                                       neutralToday: false, today: today, calendar: cal))
        XCTAssertTrue(counted.hasEstimates)
        let skipped = try XCTUnwrap(Z2OneCount.counted(bars, mode: .target, range: nil, excluded: [key(-3)],
                                                       isBudget: false, neutralToday: false, today: today, calendar: cal))
        XCTAssertFalse(skipped.hasEstimates, "Schutztag zählt nicht, auch nicht für „≈“")
    }
}
