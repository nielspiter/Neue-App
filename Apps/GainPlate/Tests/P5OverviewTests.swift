import XCTest
import PhotoCore
@testable import GainPlate

/// Paket P5 „Übersicht und Auswertungen“ (Nr. 25–30): reine Rechnungen ohne Ansicht.
final class P5OverviewTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        c.firstWeekday = 2
        return c
    }

    private func day(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h)) ?? .now
    }

    private func plan(goal: String = "gain", weight: String = "65", target: String = "75") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": weight, "target": target,
            "edHistory": "no"
        ]))
    }

    // MARK: Nr. 29 Export

    func testExportRangeOrdersAndIncludesBothDays() {
        let r = ExportRange.make(day(2026, 11, 10), day(2026, 11, 3), calendar: calendar)
        XCTAssertEqual(r.from, calendar.startOfDay(for: day(2026, 11, 3)))
        XCTAssertEqual(r.dayCount(calendar: calendar), 8)
        XCTAssertTrue(r.contains(day(2026, 11, 10, 23), calendar: calendar))
        XCTAssertFalse(r.contains(day(2026, 11, 11, 0), calendar: calendar))
        XCTAssertFalse(r.contains(day(2026, 11, 2, 23), calendar: calendar))
    }

    func testFullExportHasOneRowPerDayWithDataAndAllParts() {
        var input = FullExportInput()
        input.meals = [Meal(date: day(2026, 11, 3, 8), name: "Skyr", kcal: 300, protein: 30),
                       Meal(date: day(2026, 11, 3, 13), name: "Reis", kcal: 700, protein: 20),
                       Meal(date: day(2026, 11, 1, 13), name: "Vorher", kcal: 999, protein: 1)]
        input.weights = [(date: day(2026, 11, 3, 7), kg: 70.0), (date: day(2026, 11, 5, 7), kg: 70.4)]
        input.bodyFat = [(date: day(2026, 11, 5, 7), percent: 18.5)]
        input.measures = [(date: day(2026, 11, 4, 7), values: [.waist: 82.0])]
        let range = ExportRange.make(day(2026, 11, 2), day(2026, 11, 6), calendar: calendar)
        let rows = FullExport.rows(input, range: range, parts: Set(ExportPart.allCases), now: day(2026, 11, 7), calendar: calendar)
        // Kopf + 3 Tage (3., 4., 5.); der 1. liegt außerhalb.
        XCTAssertEqual(rows.count, 4)
        let header = rows[0]
        XCTAssertTrue(rows.allSatisfy { $0.count == header.count })
        XCTAssertEqual(rows[1][0], "2026-11-03")
        XCTAssertEqual(rows[1][1], "1000")              // feste Zahlen ohne „ca.“
        XCTAssertEqual(rows[1][5], "2")                 // zwei Mahlzeiten
        XCTAssertEqual(rows[1][6], DiaryExport.decimal(70))              // Gewicht
        XCTAssertEqual(rows[2][0], "2026-11-04")
        XCTAssertEqual(rows[2][1], "")                  // kein Essen: leer, nie 0
        XCTAssertEqual(rows[2][7], DiaryExport.decimal(70))              // Trend läuft weiter
        XCTAssertTrue(header.contains { $0.hasSuffix(" %") })   // Körperfett
        XCTAssertTrue(header.contains { $0.hasSuffix(" cm") })  // nur die gemessene Stelle
        XCTAssertEqual(header.filter { $0.hasSuffix(" cm") }.count, 1)
        XCTAssertEqual(rows[3].last(where: { !$0.isEmpty }), DiaryExport.decimal(18.5))
    }

    func testFullExportOnlyChosenParts() {
        var input = FullExportInput()
        input.meals = [Meal(date: day(2026, 11, 3, 8), name: "Skyr", kcal: 300, protein: 30)]
        input.weights = [(date: day(2026, 11, 4, 7), kg: 70.0)]
        let range = ExportRange.make(day(2026, 11, 1), day(2026, 11, 30), calendar: calendar)
        let rows = FullExport.rows(input, range: range, parts: [.weight], now: day(2026, 12, 1), calendar: calendar)
        XCTAssertEqual(rows[0].count, 3)    // Datum, Gewicht, Trend
        XCTAssertEqual(rows.count, 2)       // nur der Wiegetag
    }

    func testFullExportNutrientsShowKnownShareNeverZero() {
        let known = Meal(date: day(2026, 11, 3, 8), name: "Haferflocken", kcal: 150, protein: 5)
        known.micros = ["fiber": 4.0]
        let photo = Meal(date: day(2026, 11, 3, 13), name: "Teller", kcal: 600, protein: 30)
        var input = FullExportInput()
        input.meals = [known, photo]
        let range = ExportRange.make(day(2026, 11, 3), day(2026, 11, 3), calendar: calendar)
        let rows = FullExport.rows(input, range: range, parts: [.nutrients], now: day(2026, 11, 4), calendar: calendar)
        XCTAssertEqual(rows[0].count, 3)    // Datum, Ballaststoffe, „bekannt aus“
        XCTAssertEqual(rows[1][1], DiaryExport.decimal(4))
        XCTAssertEqual(rows[1][2], T("p5.export.basis", 1, 2))
    }

    func testTargetsUseHistoryBeforeLastChange() {
        let p = plan()
        var old = GoalRecord(date: day(2026, 10, 1), kind: .newPlan, plan: p, before: nil)
        old.kcalTarget = 2800
        let latest = GoalRecord(date: day(2026, 11, 10), kind: .kcal, plan: p, before: nil)
        let before = FullExport.targets(on: day(2026, 11, 5), plan: p, records: [latest, old], calendar: calendar)
        XCTAssertEqual(before.kcal, 2800)
        XCTAssertNil(before.protein)
        let after = FullExport.targets(on: day(2026, 11, 12), plan: p, records: [old, latest], calendar: calendar)
        XCTAssertEqual(after.kcal, p.kcalTarget(on: calendar.startOfDay(for: day(2026, 11, 12)), calendar: calendar))
        XCTAssertNotNil(after.protein)
        XCTAssertNil(FullExport.targets(on: day(2026, 11, 5), plan: nil, records: [], calendar: calendar).kcal)
    }

    // MARK: Nr. 25, 26 Kacheln

    func testTileConfigEncodesDecodesAndRepairs() {
        var config = TodayTileConfig.standard
        config.add(TodayTile(.nutrient, nutrientKey: "fiber", mode: .percent))
        config.add(TodayTile(.water))
        config.add(TodayTile(.water))                         // doppelt: nicht noch einmal
        config.setMode(.percent, for: TodayTileKind.protein.rawValue)
        config.move(fromOffsets: IndexSet(integer: 4), toOffset: 0) // Ballaststoffe nach vorn
        config.showAll = true
        let decoded = TodayTileConfig.decode(config.encoded)
        XCTAssertEqual(decoded, config)
        XCTAssertEqual(decoded.tiles.first?.id, "nutrient.fiber")
        XCTAssertEqual(decoded.tiles.count, 6)
        XCTAssertTrue(decoded.showAll)

        // Leer oder kaputt: Standard. Unbekannte Arten, Doppelte und unpassende Anzeigen: bereinigt.
        XCTAssertEqual(TodayTileConfig.decode(""), .standard)
        XCTAssertEqual(TodayTileConfig.decode("{kaputt"), .standard)
        let old = #"{"tiles":[{"kind":"fasting"},{"kind":"weight","mode":"percent"},{"kind":"kcal","mode":"remaining"},{"kind":"kcal"},{"kind":"nutrient"}]}"#
        let repaired = TodayTileConfig.decode(old)
        XCTAssertEqual(repaired.tiles.map(\.id), ["weight", "kcal"])
        XCTAssertEqual(repaired.tiles.first?.mode, .eaten, "Gewicht kennt nur eine Anzeige")
        XCTAssertEqual(repaired.tiles.last?.mode, .remaining)
        XCTAssertFalse(repaired.showAll)
        // Bewusst leer bleibt leer.
        XCTAssertEqual(TodayTileConfig.decode(TodayTileConfig(tiles: []).encoded).tiles, [])
    }

    func testTileRemoveRestoreAndShowAll() {
        var config = TodayTileConfig.standard
        config.add(TodayTile(.water))
        config.add(TodayTile(.insight))
        XCTAssertEqual(config.shown(.normal).count, TodayTileConfig.collapsedCount)
        XCTAssertEqual(config.hiddenCount(.normal), 2)
        config.showAll = true
        XCTAssertEqual(config.shown(.normal).count, 6)
        XCTAssertEqual(config.hiddenCount(.normal), 0)

        let tile = config.tiles[1]
        config.remove(id: tile.id)
        XCTAssertFalse(config.contains(tile))
        config.restore(tile, at: 1)
        XCTAssertEqual(config.tiles[1], tile)
        XCTAssertEqual(config.addable(pinned: ["fiber", "iron"]).map(\.id),
                       ["carbs", "fat", "bodyFat", "nutrient.fiber", "nutrient.iron"])
    }

    func testProtectionHidesBodyTilesAndAllNumbers() {
        var config = TodayTileConfig(tiles: TodayTileKind.allCases.filter { $0 != .nutrient }.map { TodayTile($0) }, showAll: true)
        config.add(TodayTile(.nutrient, nutrientKey: "fiber"))
        let shown = config.shown(.protectionCase).map(\.kind)
        XCTAssertEqual(shown, [.kcal, .protein, .carbs, .fat], "kein Gewicht, Körperfett, Schritte, Wasser, Einblick, Nährstoff")

        var input = TodayTileInput()
        input.totals = Nutrients(kcal: 1200, protein: 60, carbs: 100, fat: 40)
        input.hasEntries = true
        input.hasPlan = true
        input.targets = DayTargets(kcal: 2800, protein: 140, carbs: 300, fat: 90)
        for state in [GateState.protectionCase, GateState.fewNumbersOnly] {
            for mode in TodayTileMode.allCases {
                let c = TodayTileRules.content(TodayTile(.kcal, mode: mode), input: input, state: state)
                XCTAssertEqual(c.value, "", "keine Zahl, kein Rest, kein Prozent")
                XCTAssertNil(c.fill)
                XCTAssertFalse(c.detail.contains(where: \.isNumber))
            }
        }
    }

    func testTileModesEatenRemainingPercent() {
        var input = TodayTileInput()
        input.totals = Nutrients(kcal: 1400, protein: 70, carbs: 150, fat: 50)
        input.kcalLow = 1400
        input.kcalHigh = 1400
        input.hasEntries = true
        input.hasPlan = true
        input.targets = DayTargets(kcal: 2800, protein: 140, carbs: 300, fat: 90)
        let percent = TodayTileRules.content(TodayTile(.kcal, mode: .percent), input: input, state: .normal)
        XCTAssertEqual(percent.value, "50 %")
        XCTAssertEqual(percent.fill ?? 0, 0.5, accuracy: 0.001)
        let open = TodayTileRules.content(TodayTile(.protein, mode: .remaining), input: input, state: .normal)
        XCTAssertEqual(open.value, "70 g")
        XCTAssertEqual(open.detail, T("p5.tile.open"))
        // Über dem Ziel: nie eine Minuszahl.
        input.totals.protein = 160
        let reached = TodayTileRules.content(TodayTile(.protein, mode: .remaining), input: input, state: .normal)
        XCTAssertEqual(reached.value, T("p5.tile.reached"))
        // Ohne Plan: nur gegessen.
        input.hasPlan = false
        let noPlan = TodayTileRules.content(TodayTile(.kcal, mode: .percent), input: input, state: .normal)
        XCTAssertEqual(noPlan.detail, T("p5.tile.eaten"))
        XCTAssertNil(noPlan.fill)
        // Tippen wechselt reihum.
        let modes = TodayTileRules.modes(for: .kcal, hasTarget: true)
        XCTAssertEqual(TodayTileRules.next(after: .percent, in: modes), .eaten)
        XCTAssertEqual(TodayTileRules.modes(for: .weight, hasTarget: true), [.eaten])
    }

    // MARK: Nr. 27 Zielfortschritt je Woche

    func testGoalWeeksOneBarPerWeekWithWeighIn() {
        var p = plan(weight: "65", target: "75")
        let monday = day(2026, 11, 2, 0)
        p.startDate = monday
        let trend: [(date: Date, kg: Double)] = [
            (date: day(2026, 11, 3), kg: 66), (date: day(2026, 11, 6), kg: 67),   // Woche 1: letzte 67 → 20 %
            (date: day(2026, 11, 19), kg: 68)                                       // Woche 3: 30 %, Woche 2 ohne Wiegung
        ]
        let weeks = GoalWeekly.points(plan: p, trend: trend, from: monday, now: day(2026, 11, 25), calendar: calendar)
        XCTAssertEqual(weeks.count, 2, "Woche ohne Wiegung bekommt keinen Balken")
        XCTAssertEqual(weeks[0].weekStart, monday)
        XCTAssertEqual(weeks[0].progress, 0.2, accuracy: 0.001)
        XCTAssertNil(weeks[0].change)
        XCTAssertEqual(weeks[1].progress, 0.3, accuracy: 0.001)
        XCTAssertEqual(weeks[1].change ?? 0, 0.1, accuracy: 0.001)

        // Abnehmen: der Weg nach unten zählt genauso.
        var lose = plan(goal: "lose", weight: "90", target: "80")
        lose.startDate = monday
        let down = GoalWeekly.points(plan: lose, trend: [(date: day(2026, 11, 4), kg: 88)], from: monday,
                                     now: day(2026, 11, 8), calendar: calendar)
        if lose.isLosing {
            XCTAssertEqual(down.first?.progress ?? 0, 0.2, accuracy: 0.001)
        }
        // Halten: kein Weg, kein Diagramm.
        var hold = p
        hold.targetWeight = hold.startWeight
        XCTAssertTrue(GoalWeekly.points(plan: hold, trend: trend, from: monday, now: day(2026, 11, 25), calendar: calendar).isEmpty)
    }

    // MARK: Nr. 28 Verschieben und Zoomen

    func testChartZoomClampsAndPans() {
        let start = day(2026, 1, 1, 0)
        let end = day(2026, 12, 31, 0)
        let all = ChartZoom(start: start, end: end)
        XCTAssertFalse(all.isZoomed)
        XCTAssertTrue(all.canZoom)
        XCTAssertTrue(all.canZoomIn)
        XCTAssertFalse(all.canZoomOut)

        let half = all.zoomed(by: 2)
        XCTAssertEqual(half.visible, all.total / 2, accuracy: 1)
        XCTAssertTrue(half.isZoomed)
        // Nie kleiner als eine Woche, nie größer als alles.
        XCTAssertEqual(all.zoomed(by: 10_000).visible, ChartZoom.minLength, accuracy: 1)
        XCTAssertEqual(half.zoomed(by: 0.01).visible, all.total, accuracy: 1)
        XCTAssertEqual(all.zoomed(by: .nan), all)
        // Verschieben bleibt im Zeitraum.
        XCTAssertEqual(half.clampedLeading(day(2025, 6, 1)), start)
        XCTAssertEqual(half.clampedLeading(end), end.addingTimeInterval(-half.visible))
        XCTAssertEqual(half.newestLeading, end.addingTimeInterval(-half.visible))
        let mid = start.addingTimeInterval(all.total / 2)
        XCTAssertEqual(half.leading(centeredOn: mid).timeIntervalSince(start), all.total / 4, accuracy: 1)

        // Kurzer Zeitraum (10 Tage): kein Zoomen.
        let short = ChartZoom(start: start, end: start.addingTimeInterval(10 * 86_400))
        XCTAssertFalse(short.canZoom)
        XCTAssertFalse(short.canZoomIn)
        // Vertauschte Grenzen werden sortiert.
        XCTAssertEqual(ChartZoom(start: end, end: start).start, start)
    }

    // MARK: Nr. 30 Wochenbericht

    func testWeeklyReportIsOffByDefaultAndNeverInQuietHours() {
        XCTAssertFalse(WeeklyDigest.enabledDefault)
        let defaults = UserDefaults(suiteName: "p5.report.test") ?? .standard
        defaults.removePersistentDomain(forName: "p5.report.test")
        XCTAssertFalse(ProtectionDefaults.bool(WeeklyDigest.enabledKey, default: WeeklyDigest.enabledDefault, defaults: defaults))
        defaults.set(23, forKey: WeeklyDigest.hourKey)
        XCTAssertEqual(WeeklyDigest.hour(defaults), 21)
        defaults.set(3, forKey: WeeklyDigest.hourKey)
        XCTAssertEqual(WeeklyDigest.hour(defaults), 7)
        for hour in 0..<24 {
            XCTAssertEqual(WeeklyDigest.isQuiet(hour: hour), hour >= 22 || hour < 7)
            XCTAssertFalse(WeeklyDigest.isQuiet(hour: WeeklyDigest.clampedHour(hour)))
        }
        defaults.removePersistentDomain(forName: "p5.report.test")
    }

    func testWeeklyReportNextFireRespectsPause() throws {
        let now = day(2026, 11, 25, 10)       // Mittwoch
        let next = try XCTUnwrap(WeeklyDigest.nextFire(now: now, weekday: 2, hour: 9, calendar: calendar))
        XCTAssertEqual(next, day(2026, 11, 30, 9))
        XCTAssertEqual(calendar.component(.hour, from: next), 9)
        // Pause bis Dienstag nach dem Termin: erst die Woche danach.
        let paused = try XCTUnwrap(WeeklyDigest.nextFire(now: now, weekday: 2, hour: 9, pausedUntil: day(2026, 12, 1, 5), calendar: calendar))
        XCTAssertEqual(paused, day(2026, 12, 7, 9))
        // Stunde in der Ruhezeit wird zur nächsten erlaubten.
        let late = try XCTUnwrap(WeeklyDigest.nextFire(now: now, weekday: 2, hour: 23, calendar: calendar))
        XCTAssertEqual(calendar.component(.hour, from: late), 21)
        let range = WeeklyDigest.reportRange(fire: next, calendar: calendar)
        XCTAssertEqual(range.from, day(2026, 11, 23, 0))
        XCTAssertEqual(range.to, day(2026, 11, 30, 0))
    }

    func testWeeklyReportTextNumbersOnlyWhenAllowed() {
        let p = plan()
        let target: Double = p.kcalTarget(on: day(2026, 11, 24, 0), calendar: calendar)
        let meals = [Meal(date: day(2026, 11, 24, 12), name: "A", kcal: target + 100, protein: 100),
                     Meal(date: day(2026, 11, 25, 12), name: "B", kcal: 1000, protein: 50),
                     Meal(date: day(2026, 11, 30, 12), name: "Nächste Woche", kcal: 9999, protein: 1)]
        let weights: [(date: Date, kg: Double)] = [(date: day(2026, 11, 20, 7), kg: 65.0), (date: day(2026, 11, 28, 7), kg: 65.6)]
        let s = WeeklyDigest.summary(meals: meals, weights: weights, plan: p, from: day(2026, 11, 23, 0), to: day(2026, 11, 30, 0),
                                     calendar: calendar)
        XCTAssertEqual(s.loggedDays, 2)
        XCTAssertEqual(s.averageKcal, (target + 1100) / 2, accuracy: 0.1)
        XCTAssertEqual(s.daysWithTarget, 2)
        if !s.budget { XCTAssertEqual(s.daysInTarget, 1) }
        XCTAssertNotNil(s.trendChangeKg)
        XCTAssertGreaterThan(s.trendChangeKg ?? 0, 0)

        let normal = WeeklyDigest.body(s, state: .normal)
        XCTAssertTrue(normal.contains(where: \.isNumber))
        for state in [GateState.protectionCase, GateState.fewNumbersOnly,
                      GateState(protection: true, littleAppetite: true, fewNumbersChosen: true)] {
            let calm = WeeklyDigest.body(s, state: state)
            XCTAssertEqual(calm, T("p5.report.neutral"))
            XCTAssertFalse(calm.contains(where: \.isNumber), "keine Zahl im Schutz und zahlenarm")
        }
        let empty = WeeklyDigest.summary(meals: [], weights: [], plan: p, from: day(2026, 11, 23, 0), to: day(2026, 11, 30, 0),
                                         calendar: calendar)
        XCTAssertEqual(WeeklyDigest.body(empty, state: .normal), T("p5.report.empty"))
    }

    func testNutrientTileSaysUnknownNeverZero() {
        var input = TodayTileInput()
        input.nutrients["fiber"] = NutrientMath.total("fiber", entries: [NutrientEntry(date: .now, name: "Teller", kcal: 600)])
        let c = TodayTileRules.content(TodayTile(.nutrient, nutrientKey: "fiber", mode: .percent), input: input, state: .normal)
        XCTAssertEqual(c.value, "–")
        XCTAssertEqual(c.detail, T("p5.tile.nutrient.unknown"))
    }
}
