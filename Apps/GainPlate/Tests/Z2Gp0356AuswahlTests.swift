import XCTest
import SwiftUI
import UIKit
@testable import GainPlate

/// GP-0356: Auswahl des Inhabers vom 13.12.2026 (docs/auftraege/gainplate-auswahl-2026-12-13.md auf cznay1), Punkte 2, 4,
/// 5, 6 und 8. Punkte 1, 3 und 7 waren schon so gebaut.
final class Z2Gp0356AuswahlTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func table(_ lang: String) throws -> [String: String] {
        let text = try source("Resources/\(lang).lproj/Localizable.strings")
        var out: [String: String] = [:]
        let pattern = try NSRegularExpression(pattern: #"^"([^"]+)"\s*=\s*"((?:[^"\\]|\\.)*)";"#, options: .anchorsMatchLines)
        for match in pattern.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            guard let k = Range(match.range(at: 1), in: text), let v = Range(match.range(at: 2), in: text) else { continue }
            out[String(text[k])] = String(text[v])
        }
        return out
    }

    private func fresh(_ name: String) -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    // MARK: Punkt 2 Kalender

    func testCalendarSymbolCyclesWeekMonthYear() {
        XCTAssertEqual(Z2TodayCalendar.cycle, [.week, .month, .year])
        XCTAssertEqual(Z2TodayCalendar.nextZoom(.week), .month)
        XCTAssertEqual(Z2TodayCalendar.nextZoom(.month), .year)
        XCTAssertEqual(Z2TodayCalendar.nextZoom(.year), .week)
        var zoom: Z2CalendarZoom.Zoom = .week
        for _ in 0..<3 { zoom = Z2TodayCalendar.nextZoom(zoom) }
        XCTAssertEqual(zoom, .week, "drei Tipps führen zurück zur Woche")
        XCTAssertEqual(Set(Z2CalendarZoom.Zoom.allCases.map(Z2TodayCalendar.symbol)).count, 3)
        XCTAssertEqual(Set(Z2CalendarZoom.Zoom.allCases.map(Z2TodayCalendar.symbolLabelKey)).count, 3)
    }

    func testCalendarToggleUsesCycleInView() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("switch Z2TodayCalendar.nextZoom(calendarZoom) {"))
        XCTAssertTrue(today.contains("Z2RoundIcon(symbol: Z2TodayCalendar.symbol(calendarZoom)"))
    }

    // MARK: Punkt 4 Mahlzeiten

    func testMealsTabsOrderAllRecentSaved() {
        XCTAssertEqual(Z2MealsTab.listTabs, [.all, .recent, .saved])
        XCTAssertEqual(Z2MealsTab.overviewTitleKey(.snack), "gp356.meals.group.other")
        XCTAssertEqual(Z2MealsTab.overviewTitleKey(.breakfast), TodayTimeGroups.Kind.breakfast.titleKey)
    }

    func testMealsTabEntriesWithoutDuplicates() {
        let recent = ["Linsensalat", "linsensalat", "Brot", " "]
        let saved = ["Brot", "Joghurt"]
        let all = Z2MealsTab.entries(for: .all, recent: recent, saved: saved)
        XCTAssertEqual(all.map(\.id), [Z2MealsTab.key("Linsensalat"), Z2MealsTab.key("Brot"), Z2MealsTab.key("Joghurt")])
        XCTAssertEqual(all.map(\.source), [.recent, .recent, .saved], "Gemerktes nur, wenn noch nicht unter den früheren")
        XCTAssertEqual(Z2MealsTab.entries(for: .recent, recent: recent, saved: saved).count, 2)
        XCTAssertEqual(Z2MealsTab.entries(for: .saved, recent: recent, saved: saved).count, 2)
        XCTAssertTrue(Z2MealsTab.entries(for: .all, recent: [], saved: []).isEmpty)
    }

    func testMealsFactoryWithoutFitsBlock() throws {
        let meals = try source("Sources/Views/Z2MealsTabView.swift")
        XCTAssertTrue(meals.contains("private var usesListTabs: Bool { !mealsRank2 && !mealsRank3 && !previewRecent }"))
        XCTAssertTrue(meals.contains("if usesListTabs {\n                    listTabsBlock"))
        XCTAssertTrue(meals.contains("prompt: Text(T(usesListTabs ? \"gp356.meals.search\""), "Suchfeld immer sichtbar (GP-0374: auf der Seite selbst)")
        XCTAssertTrue(meals.contains("@AppStorage(Z2Archive.Item.mealsFits.key) private var archiveFits = false"),
                      "„Passt noch in deinen Tag“ nur über das Archiv")
    }

    // MARK: Punkt 5 Fortschritt

    func testGoalDeviationInsteadOfShare() {
        let below = Z2ProgressBoard.Journey(startKg: 78.3, currentKg: 79.3, goalKg: 83.3, progress: 0.2)
        XCTAssertEqual(Z2MeasureStrips.goalDeviation(below), -4.0, accuracy: 0.0001)
        // GP-0374: der Streifen läuft vom Start zum Ziel, beide Enden sind beschriftet.
        XCTAssertEqual(Z2MeasureStrips.weight(below).point, 0.2, accuracy: 0.0001)
        XCTAssertFalse(Z2MeasureStrips.goalReached(below))
        let at = Z2ProgressBoard.Journey(startKg: 78.3, currentKg: 83.3, goalKg: 83.3, progress: 1)
        XCTAssertTrue(Z2MeasureStrips.atGoal(Z2MeasureStrips.goalDeviation(at)))
        XCTAssertEqual(Z2MeasureStrips.weight(at).point, 1, accuracy: 0.0001)
        let over = Z2ProgressBoard.Journey(startKg: 78.3, currentKg: 84.3, goalKg: 83.3, progress: 1)
        XCTAssertTrue(Z2MeasureStrips.goalReached(over), "erreicht: kein „noch“ mehr")
        XCTAssertEqual(Z2MeasureStrips.weight(over).point, 1, accuracy: 0.0001)
        XCTAssertGreaterThan(Z2MeasureStrips.kcalTop(average: 2_800, high: 3_000, target: nil), 3_000)
    }

    func testCaloriesAgainstRangeNotNeed() {
        XCTAssertEqual(Z2MeasureStrips.rangeDeviation(average: 2430, low: 2840, high: 3340), -410)
        XCTAssertEqual(Z2MeasureStrips.rangeDeviation(average: 3000, low: 2840, high: 3340), 0)
        XCTAssertEqual(Z2MeasureStrips.rangeDeviation(average: 3500, low: 2840, high: 3340), 160)
    }

    func testProgressFactoryOrder() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        let start = try XCTUnwrap(progress.range(of: "private func auswahlContent(_ data: NewProgressSummary) -> some View {"))
        let end = try XCTUnwrap(progress.range(of: "/// Gerechneter Verbrauch (Mitte der Spanne)", range: start.upperBound..<progress.endIndex))
        let body = String(progress[start.upperBound..<end.lowerBound])
        // GP-0376: Woche, Gewicht, Tage im Zielbereich, Durchschnitt, alle Zahlen; die Karten davor zeigten dasselbe mehrmals.
        let places = try ["if !isBold { weekPlates(data) }", "Z2WeightHeadline(", "Z2DaysInBand(", "Z2WeekAverageRows(", "Z2AllNumbersCard("].map {
            try XCTUnwrap(body.range(of: $0), $0).lowerBound
        }
        XCTAssertEqual(places, places.sorted())
        XCTAssertTrue(body.contains("Z2WeekPlates("))
        // Neue Gestaltung: das Gewicht führt, die Woche folgt direkt darunter.
        let boldWeek = try XCTUnwrap(body.range(of: "if isBold { weekPlates(data) }")).lowerBound
        XCTAssertTrue(places[1] < boldWeek && boldWeek < places[2])
        for old in ["Z2EarlierWeeks(", "Z2GoalRangeSummaryCard(", "Z2KcalBandWeekCard(", "Z2MonthLevelsCard(", "Z2MeasureStripsCard("] {
            XCTAssertFalse(body.contains(old), old)
        }
        XCTAssertFalse(body.contains("Z2EnergyBalanceCard("), "Energiebilanz diese Woche entfällt")
        XCTAssertFalse(body.contains("Z2EnergyOverviewCard("))
        XCTAssertFalse(body.contains("Z2WeightJourneyCard("), "Weg zum Zielgewicht entfällt")
        XCTAssertFalse(body.contains("Z2GoalWayCard("))
        XCTAssertTrue(body.contains("WeightHeaderCard()"), "Schutzfall: ruhige Karte ohne Zahl")
    }

    // MARK: Punkt 6 Profil

    func testProfileGroupsCoverEveryEntryOnce() {
        let all: [Z2ProfileTen.Entry] = Z2ProfileTen.frequentOrder + Z2ProfileTen.rareOrder + Z2ProfileTen.legalOrder
        XCTAssertEqual(all.count, Z2ProfileTen.Entry.allCases.count)
        XCTAssertEqual(Set(all), Set(Z2ProfileTen.Entry.allCases))
        XCTAssertEqual(Z2ProfileTen.frequentOrder, [.nutritionGoals, .goalWeight, .reminders, .units])
        XCTAssertEqual(Array(Z2ProfileTen.rareOrder.prefix(3)), [.angaben, .data, .help])
        XCTAssertEqual(Z2ProfileTen.legalOrder, [.privacy, .legal, .deleteAll])
    }

    func testProfileFrequentFirstAndHelpFirstInProtection() {
        let normal = Z2ProfileTen.frequentSections(gate: .normal, context: Z2ProfileTen.Context())
        XCTAssertEqual(normal.map(\.group), [.frequent, .rare, .legal])
        XCTAssertEqual(normal.last?.entries.last, .deleteAll)
        let frequent = normal.first?.entries ?? []
        XCTAssertTrue(frequent.contains(.reminders))
        XCTAssertTrue(frequent.contains(.units))
        for gate in [GateState.protectionCase, .fewNumbersOnly] {
            let all = Z2ProfileTen.frequentSections(gate: gate, context: Z2ProfileTen.Context()).flatMap(\.entries)
            XCTAssertTrue(all.contains(.help))
            XCTAssertTrue(all.contains(.fewNumbers), "Zahlenarme Ansicht bleibt erreichbar")
            XCTAssertFalse(all.contains(.weightHistory))
            XCTAssertTrue(all.contains(.deleteAll))
        }
        let protection = Z2ProfileTen.frequentSections(gate: .protectionCase, context: Z2ProfileTen.Context())
        XCTAssertEqual(protection.first?.group, .rare)
        XCTAssertEqual(protection.first?.entries.first, .help, "im Schutzfall die Hilfe zuerst")
    }

    func testProfileWithoutPlanCardAndRecalcReachable() throws {
        let profile = try source("Sources/Views/NewProfileView.swift")
        let start = try XCTUnwrap(profile.range(of: "private var frequentContent: some View {"))
        let end = try XCTUnwrap(profile.range(of: "private var topicContent: some View {"))
        let body = String(profile[start.upperBound..<end.lowerBound])
        XCTAssertFalse(body.contains("Z2ProfilePlanCardView("))
        XCTAssertTrue(body.contains("Z2RecalculateView()"))
        XCTAssertTrue(body.contains("if !Z2TargetRange.isOn(), !gate.numberFree {"))
        XCTAssertTrue(try source("Sources/Views/Z2GoalRangeView.swift").contains("Z2RecalculateView()"))
    }

    // MARK: Archiv

    func testNewArchiveItemsOffByDefault() {
        let d = fresh("gp356-archive")
        XCTAssertFalse(Z2Archive.isOn(.progressTen, defaults: d))
        XCTAssertFalse(Z2Archive.isOn(.profileTen, defaults: d))
        XCTAssertTrue(Z2ProfileTen.usesFrequentGroups(defaults: d))
        d.set(true, forKey: Z2Archive.Item.profileTen.key)
        XCTAssertFalse(Z2ProfileTen.usesFrequentGroups(defaults: d))
    }

    // MARK: Punkt 8 Gesamtbild und Name

    private func linear(_ value: CGFloat) -> Double {
        let v = Double(value)
        return v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
    }

    private func ratio(_ first: SurfaceColor, _ second: SurfaceColor, dark: Bool) -> Double {
        func lum(_ c: SurfaceColor) -> Double {
            let resolved = UIColor(c.color).resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
            return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
        }
        let x = lum(first), y = lum(second)
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }

    func testChalkAndCobaltIsFactoryLook() {
        XCTAssertEqual(Z2Look.factory, .chalkCobalt)
        let d = fresh("gp356-look")
        XCTAssertEqual(Z2Look.current(defaults: d), .chalkCobalt)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage2Chalk)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertEqual(SurfaceStyle.current(defaults: d), SurfaceStyle.stage1, "Stufe 1 bleibt Stufe 1")
        let s = SurfaceStyle.stage2Chalk
        XCTAssertEqual(s.background.light, 0xF5F7FA, "kühles Weiß")
        XCTAssertEqual(s.primaryButtonFill.light, 0x2447D6, "kräftiges Blau")
        XCTAssertEqual(s.cardStyle, CardStyle(shadow: false, border: false), "weiße Fläche auf kühlem Grund, ohne Linie")
        XCTAssertEqual(s.accentTint, SurfaceColor(light: 0x2447D6, dark: 0x8AA2FF))
        XCTAssertEqual(SurfaceStyle.stage2.accentTint, SurfaceStyle.stage2.primaryText, "bisheriges Aussehen unverändert")
    }

    func testChalkContrast() {
        let s = SurfaceStyle.stage2Chalk
        let fills: [SurfaceColor] = [s.card, s.background, s.cardBorder]
        for dark in [false, true] {
            for text in [s.primaryText, s.secondaryText, s.secondaryTextOnTint, s.kcalAccent] {
                for fill in fills { XCTAssertGreaterThanOrEqual(ratio(text, fill, dark: dark), 4.5) }
            }
            XCTAssertGreaterThanOrEqual(ratio(s.primaryButtonText, s.primaryButtonFill, dark: dark), 4.5)
            XCTAssertGreaterThanOrEqual(ratio(s.secondaryButtonText, s.secondaryButtonFill, dark: dark), 4.5)
            XCTAssertGreaterThanOrEqual(ratio(s.balanceGood, s.card, dark: dark), 4.5)
            XCTAssertGreaterThanOrEqual(ratio(s.destructiveText, s.card, dark: dark), 4.5)
            for macro in SurfaceMacro.allCases {
                for fill in [s.card, s.background] { XCTAssertGreaterThanOrEqual(ratio(s.accent(for: macro), fill, dark: dark), 3.0) }
            }
            for level in s.levelColors { XCTAssertGreaterThanOrEqual(ratio(s.primaryText, level, dark: dark), 4.5) }
            XCTAssertGreaterThanOrEqual(ratio(s.cardBorder, s.card, dark: dark), 1.2, "Linie sichtbar")
        }
    }

    func testNoGainPlateInVisibleTexts() throws {
        for lang in ["de", "en"] {
            for (key, value) in try table(lang) {
                XCTAssertFalse(value.contains("GainPlate"), "\(lang): \(key)")
            }
        }
        XCTAssertEqual(AppName.display.isEmpty, false)
        XCTAssertTrue(try source("Sources/Views/Z2HeaderMark.swift").contains("Text(AppName.display)"))
    }

    // MARK: Texte und Wegwerfzeile

    func testTextsInBothLanguages() throws {
        let de = try table("de"), en = try table("en")
        let keys: [String] = Z2TodayCalendar.cycleKeys + Z2MealsTab.keys + Z2MeasureStrips.auswahlKeys
            + Z2ProfileTen.groupKeys + ["gp356.look.chalk"]
            + [Z2Archive.Item.progressTen, .profileTen].flatMap { [$0.titleKey, $0.noteKey] }
        for key in keys {
            XCTAssertNotNil(de[key], "de: \(key)")
            XCTAssertNotNil(en[key], "en: \(key)")
        }
        XCTAssertEqual(de["gp356.meals.tab.all"], "Alle")
        XCTAssertEqual(de["gp356.meals.tab.recent"], "Zuletzt")
        XCTAssertEqual(de["gp356.meals.tab.saved"], "Gemerkt")
        XCTAssertEqual(de["gp356.meals.search"], "Mahlzeit suchen")
    }

    func testThrowawayLineRemoved() throws {
        XCTAssertFalse(try source("project.yml").contains("Reparaturlauf"))
    }
}
