import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0355 Stufe 3 (Video des Inhabers 10.12.2026): Fortschritt H25–H30, Profil I31–I37, Name A1.
final class Z2Gp0355cProgressProfileTests: XCTestCase {
    private func fresh(_ name: String, stage2: Bool = true, newSurface: Bool = true) -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func table(_ lang: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil,
                                                localization: lang))
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private var now: Date { cal.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 18))! }
    private func day(_ offset: Int) -> Date { cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: now))! }

    private func makePlan(start: Date, startKg: Double = 66, targetKg: Double = 74, kcal: Double = 2_900) -> GainPlan {
        var plan = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "gain", "sex": "male", "birthYear": "1995", "height": "182",
            "weight": String(Int(startKg)), "target": String(Int(targetKg)), "edHistory": "no"
        ]), now: start, rangeSurplus: false)
        plan.startDate = start
        plan.startWeight = startKg
        plan.targetWeight = targetKg
        plan.kcalTarget = kcal
        return plan
    }

    // MARK: Schalter

    func testFactoryOnlyInStage2AndArchiveBringsBackOldPages() {
        let d = fresh("gp355c-on")
        XCTAssertTrue(Z2ProgressTen.isOn(defaults: d))
        XCTAssertTrue(Z2ProfileTen.isOn(defaults: d))
        XCTAssertFalse(Z2ProgressTen.isOn(defaults: fresh("gp355c-s1", stage2: false)), "Stufe 1 unverändert")
        XCTAssertFalse(Z2ProfileTen.isOn(defaults: fresh("gp355c-s1b", stage2: false)), "Stufe 1 unverändert")
        XCTAssertFalse(Z2ProgressTen.isOn(defaults: fresh("gp355c-old", stage2: true, newSurface: false))
                       && !NewSurface.released, "alte Oberfläche unverändert")
        d.set(true, forKey: Z2Archive.Item.progressPage.key)
        d.set(true, forKey: Z2Archive.Item.profileOld.key)
        XCTAssertFalse(Z2ProgressTen.isOn(defaults: d), "Archiv: bisherige Fortschritt-Seite")
        XCTAssertFalse(Z2ProfileTen.isOn(defaults: d), "Archiv: bisheriges Profil")
        for item in [Z2Archive.Item.progressPage, .training, .profileOld, .programStyle, .goalHistory, .moreNutrients,
                     .ringsExplained, .wishes, .settingsExtras] {
            XCTAssertFalse(Z2Archive.isOn(item, defaults: fresh("gp355c-\(item.rawValue)")), "ab Werk aus: \(item)")
            XCTAssertTrue(AppDataWipe.removes(item.key), item.key)
        }
    }

    // MARK: H25/H26 Reihenfolge, Zeiträume, Fehler „Jahr“

    func testOrderGoalWeightCalories() throws {
        XCTAssertEqual(Z2ProgressTen.order, [.goal, .weight, .calories])
        let progress = try source("Sources/Views/NewProgressView.swift")
        let start = try XCTUnwrap(progress.range(of: "private func tenContent(_ data: NewProgressSummary) -> some View {"))
        let body = String(progress[start.upperBound...])
        let goal = try XCTUnwrap(body.range(of: "Z2GoalWayCard(")).lowerBound
        let weight = try XCTUnwrap(body.range(of: "Z2WeightTenCard(")).lowerBound
        let kcal = try XCTUnwrap(body.range(of: "Z2CaloriesTenCard(")).lowerBound
        let energy = try XCTUnwrap(body.range(of: "Z2EnergyOverviewCard(")).lowerBound
        XCTAssertLessThan(goal, weight)
        XCTAssertLessThan(weight, kcal)
        XCTAssertLessThan(kcal, energy)
        XCTAssertTrue(progress.contains("if tenOn {\n                        tenContent(data)\n                    } else {"))
        XCTAssertTrue(progress.contains("WeightHeaderCard()"), "Schutzfall: ruhige Karte ohne Zahl")
    }

    func testRangesWeekMonthYearTotal() throws {
        XCTAssertEqual(Z2ProgressTen.Range.allCases, [.week, .month, .year, .total])
        XCTAssertEqual(Z2ProgressTen.Range.allCases.map(\.days), [7, 30, 365, nil])
        let de = try table("de")
        XCTAssertEqual(de["gp355c.range.total"], "Gesamt")
        XCTAssertEqual(de["gp123.range.all"], "Gesamt", "auch auf der bisherigen Seite „Gesamt“ statt „Alles“")
        for key in Z2ProgressTen.keys { XCTAssertNotNil(de[key], key) }
        for (key, value) in de where key.hasPrefix("gp355c.") {
            XCTAssertFalse(value.localizedCaseInsensitiveContains("Sollkurve"), "H26: nicht „Sollkurve“ nennen: \(key)")
        }
    }

    /// H26, Fehler „Jahr tat nichts“: Ohne feste Achse sahen Monat, Jahr und Alles gleich aus, wenn alle Wiegungen im
    /// letzten Monat lagen. Jetzt hat jeder Zeitraum seine eigene Achse.
    func testYearHasItsOwnAxis() throws {
        let first = day(-10)
        let month = Z2ProgressTen.xDomain(.month, firstDate: first, now: now, calendar: cal)
        let year = Z2ProgressTen.xDomain(.year, firstDate: first, now: now, calendar: cal)
        let total = Z2ProgressTen.xDomain(.total, firstDate: first, now: now, calendar: cal)
        XCTAssertEqual(month.lowerBound, day(-30))
        XCTAssertEqual(year.lowerBound, day(-365))
        XCTAssertNotEqual(month, year, "Jahr ändert die Kurve sichtbar")
        XCTAssertEqual(total.lowerBound, day(-10), "Gesamt ab der ersten Wiegung")
        XCTAssertEqual(year.upperBound, day(1))
        XCTAssertEqual(Z2ProgressTen.xDomain(.total, firstDate: day(-2), now: now, calendar: cal).lowerBound, day(-7),
                       "Gesamt mindestens eine Woche breit")
        let history = try source("Sources/Views/Z2WeightHistoryView.swift")
        XCTAssertTrue(history.contains(".chartXScale(domain: Z2ProgressTen.xDomain(Z2ProgressTen.range(range),"),
                      "dieselbe Behebung auf der bisherigen Seite der Stufe 2")
        XCTAssertEqual(Z2WeightHistory.Range.allCases.map(Z2ProgressTen.range), [.week, .month, .year, .total])
        let card = try source("Sources/Views/Z2ProgressTenViews.swift")
        XCTAssertTrue(card.contains(".chartXScale(domain: domain)"))
    }

    func testPlannedPathFollowsThePlanAndNeedsForecast() {
        let plan = makePlan(start: day(-60))
        let domain = Z2ProgressTen.xDomain(.year, firstDate: day(-60), now: now, calendar: cal)
        let line = Z2ProgressTen.planLine(plan: plan, domain: domain, showsForecast: true, calendar: cal)
        XCTAssertEqual(line.first?.date, cal.startOfDay(for: plan.startDate), "beginnt am Planstart, nicht davor")
        XCTAssertEqual(line.last?.date, domain.upperBound)
        for point in line {
            XCTAssertEqual(point.kg, Z2PlanCourse.sollKg(plan: plan, at: point.date, calendar: cal), accuracy: 0.0001)
        }
        XCTAssertEqual(line.first?.kg ?? 0, 66, accuracy: 0.0001)
        XCTAssertTrue(Z2ProgressTen.planLine(plan: plan, domain: domain, showsForecast: false, calendar: cal).isEmpty,
                      "ohne Prognose-Erlaubnis (Schutzfall, zahlenarm) kein Weg")
        XCTAssertTrue(Z2ProgressTen.planLine(plan: nil, domain: domain, showsForecast: true, calendar: cal).isEmpty)
        let y = Z2ProgressTen.yDomain([[Z2ProgressTen.Point(date: day(-1), kg: 70)]], goalKg: 74, unit: .kg)
        XCTAssertTrue(y?.contains(74) ?? false, "Ziel-Linie im Bild")
        XCTAssertTrue(y?.contains(70) ?? false)
    }

    // MARK: H27 Weg zum Ziel

    func testGoalWayShowsWhatIsLeft() {
        let journey = Z2ProgressBoard.journey(startKg: 80, currentKg: 84.4, goalKg: 88, progress: 0.55)
        let goal = Z2ProgressTen.goal(from: journey)
        XCTAssertEqual(goal?.leftKg ?? 0, 3.6, accuracy: 0.0001)
        XCTAssertEqual(goal?.changeKg ?? 0, 4.4, accuracy: 0.0001)
        XCTAssertEqual(goal?.reached, false)
        XCTAssertNil(Z2ProgressTen.goal(from: nil))
        let done = Z2ProgressTen.goal(from: Z2ProgressBoard.journey(startKg: 80, currentKg: 88, goalKg: 88, progress: 1))
        XCTAssertEqual(done?.reached, true)
        // Über das Ziel hinaus: erreicht, kein „Noch 0,6 kg“ (Prüfung Video 10).
        let past = Z2ProgressTen.goal(from: Z2ProgressBoard.journey(startKg: 80, currentKg: 88.6, goalKg: 88, progress: 1))
        XCTAssertEqual(past?.leftKg ?? -1, 0, accuracy: 0.0001)
        XCTAssertEqual(past?.reached, true)
    }

    func testGoalCardKeepsCurrentWeightSmall() throws {
        let card = try source("Sources/Views/Z2ProgressTenViews.swift")
        let start = try XCTUnwrap(card.range(of: "struct Z2GoalWayCard: View {"))
        let end = try XCTUnwrap(card.range(of: "// MARK: - H26 Verlauf Gewicht"))
        let goalCard = String(card[start.upperBound..<end.lowerBound])
        XCTAssertTrue(goalCard.contains("T(\"gp355c.goal.left\""), "groß steht, was noch fehlt")
        XCTAssertTrue(goalCard.contains(".font(.subheadline.weight(.semibold))"), "Jetzt als Haltepunkt")
        XCTAssertFalse(goalCard.contains(".largeTitle"), "kein übergroßes aktuelles Gewicht")
    }

    // MARK: H29 Wiegen mit Rädchen und kg/lb, Foto zur Wiegung

    func testWheelRoundTripInKgAndLb() {
        let parts = Z2ProgressTen.wheelParts(kg: 72.3, .kg)
        XCTAssertEqual(parts.whole, 72)
        XCTAssertEqual(parts.tenth, 3)
        XCTAssertEqual(Z2ProgressTen.kg(whole: 72, tenth: 3, .kg), 72.3, accuracy: 0.0001)
        let lb = Z2ProgressTen.wheelParts(kg: Units.kg(fromDisplay: 160.5, .lb), .lb)
        XCTAssertEqual(lb.whole, 160)
        XCTAssertEqual(lb.tenth, 5)
        XCTAssertEqual(Units.displayMass(Z2ProgressTen.kg(whole: 160, tenth: 5, .lb), .lb), 160.5, accuracy: 0.0001)
        XCTAssertEqual(Z2ProgressTen.kg(whole: 10, tenth: 0, .kg), Z2WeightEntry.kgRange.lowerBound, accuracy: 0.0001,
                       "in den erlaubten Bereich")
        XCTAssertEqual(Z2ProgressTen.wholeRange(.kg), 35...200)
        XCTAssertEqual(Z2ProgressTen.kg(whole: 70, tenth: 12, .kg), 70.9, accuracy: 0.0001, "Zehntel höchstens 9")
    }

    func testWeightSheetUsesWheelAndOptionalPhoto() throws {
        let sheet = try source("Sources/Views/ProgressScreen.swift")
        XCTAssertTrue(sheet.contains("if Z2WeightEntry.isOn() && Z2ProgressTen.isOn() {"))
        XCTAssertTrue(sheet.contains("Z2WeightWheel(kg: $kg)"))
        XCTAssertTrue(sheet.contains("if entry == nil, Z2ProgressTen.isOn(), ProtectionGate.shows(.bodyPhotos, GateState.current(plan: planStore.plan)) {"),
                      "Foto nur bei neuer Wiegung und nie im Schutzfall")
        XCTAssertTrue(sheet.contains("Z2WeightPhoto.attach(jpeg, date: stored, in: context)"), "Datum der Wiegung")
        let wheel = try source("Sources/Views/Z2WeightWheel.swift")
        XCTAssertTrue(wheel.contains("@AppStorage(Units.massKey)"), "kg/lb: dieselbe Wahl wie im Profil")
        XCTAssertTrue(wheel.contains("ProgressPhotoFiles = .standard"), "Foto nur im App-Ordner")
        XCTAssertTrue(wheel.contains("Z2PhotoPrivacy.shows(photoCount: photos.count)"), "Seite vor dem ersten Foto")
        for banned in ["URLSession", "Proxy", "upload("] {
            XCTAssertFalse(wheel.contains(banned), "Foto geht an keinen Server: \(banned)")
        }
        XCTAssertFalse(ProtectionGate.shows(.bodyPhotos, .protectionCase))
    }

    // MARK: H28/H29 Kalorien, Startwert, Energiebilanz

    func testCalorieDaysAndAverage() {
        let byDay: [Date: Double] = [day(0): 900, day(-1): 2_800, day(-2): 2_600, day(-3): 1_000, day(-40): 3_000]
        let excluded: Set<String> = [DayCompleteness.dayKey(day(-3), calendar: cal)]
        let days = Z2ProgressTen.calorieDays(byDay: byDay, excluded: excluded, range: .month, firstDate: day(-40),
                                             now: now, calendar: cal)
        XCTAssertEqual(days.map(\.date), [day(-2), day(-1), day(0)], "ohne unvollständige Tage, nur im Zeitraum")
        XCTAssertEqual(Z2ProgressTen.averageKcal(days, now: now, calendar: cal) ?? 0, 2_700, accuracy: 0.001,
                       "heute zählt nicht mit")
        let all = Z2ProgressTen.calorieDays(byDay: byDay, excluded: excluded, range: .total, firstDate: day(-40),
                                            now: now, calendar: cal)
        XCTAssertEqual(all.first?.date, day(-40))
        XCTAssertNil(Z2ProgressTen.averageKcal([], now: now, calendar: cal))
    }

    func testBaselineComesFromStoredHistoryOnly() {
        let plan = makePlan(start: day(-60), kcal: 3_100)
        var first = plan
        first.kcalTarget = 2_900
        let start = GoalRecord(date: day(-60), kind: .newPlan, plan: first, before: nil)
        let change = GoalRecord(date: day(-20), kind: .kcal, plan: plan, before: first)
        let base = Z2ProgressTen.baseline(records: [change, start], plan: plan)
        XCTAssertEqual(base?.kcal, 2_900, "Tagesziel zum Start, nicht das heutige")
        XCTAssertEqual(base?.source, .planStart)
        XCTAssertEqual(base?.date, day(-60))
        var restarted = plan
        restarted.kcalTarget = 3_000
        let restart = GoalRecord(date: day(-10), kind: .restart, plan: restarted, before: plan)
        XCTAssertEqual(Z2ProgressTen.baseline(records: [start, change, restart], plan: plan)?.kcal, 3_000,
                       "Start des laufenden Plans")
        let early = Z2ProgressTen.baseline(records: [change], plan: plan)
        XCTAssertEqual(early?.kcal, 2_900, "ohne Start: Wert vor der frühesten Änderung")
        XCTAssertEqual(early?.source, .earliestKnown)
        let none = Z2ProgressTen.baseline(records: [], plan: plan)
        XCTAssertEqual(none?.kcal, 3_100)
        XCTAssertEqual(none?.source, .currentOnly, "ehrlich beschriftet")
        XCTAssertNil(Z2ProgressTen.baseline(records: [], plan: nil))
    }

    func testWeekBalanceAndEnergyInOneCard() throws {
        var byDay: [Date: Double] = [:]
        for offset in 1...7 { byDay[day(-offset)] = 3_000 }
        byDay[day(0)] = 500
        let weeks = Z2ProgressTen.weekBalances(byDay: byDay, excluded: [], mid: { _ in 2_700 }, now: now, calendar: cal)
        XCTAssertEqual(weeks.map(\.weeksBack), [0], "nur Wochen mit Einträgen und Verbrauch")
        XCTAssertEqual(weeks.first?.intake ?? 0, 3_000, accuracy: 0.001, "heute zählt nicht")
        XCTAssertEqual(weeks.first?.delta ?? 0, 300, accuracy: 0.001)
        XCTAssertTrue(Z2ProgressTen.weekBalances(byDay: byDay, excluded: [], mid: { _ in nil }, now: now, calendar: cal).isEmpty,
                      "ohne gerechneten Verbrauch keine Zahl")
        XCTAssertTrue(Z2ProgressTen.signedEnergy(-120, unit: .kcal).hasPrefix("\u{2212}"))
        XCTAssertTrue(Z2ProgressTen.signedEnergy(250, unit: .kcal).hasPrefix("+"))
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("Z2EnergyOverviewCard(weeks: Z2ProgressTen.weekBalances(byDay: byDay, excluded: excluded, mid: expenditureMid()),\n                                 changes: energyChanges())"),
                      "Bilanz je Woche und Änderungen im Verbrauch in einer Karte")
    }

    func testCaloriesOnlyWithNumbers() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        let start = try XCTUnwrap(progress.range(of: "private func tenContent(_ data: NewProgressSummary) -> some View {"))
        let body = String(progress[start.upperBound...])
        XCTAssertTrue(body.contains("if data.showsWeekNumbers {\n            let byDay"))
        XCTAssertTrue(body.contains("if data.showsWeightNumbers {\n            // 1) Ziel"))
        XCTAssertFalse(ProtectionGate.showsNumbers(.foodHistory, .protectionCase))
        XCTAssertFalse(ProtectionGate.showsNumbers(.progressTrend, .protectionCase))
    }

    // MARK: H30 Training im Archiv

    func testTrainingOnlyWithArchiveSwitch() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertEqual(progress.components(separatedBy: "if archiveTraining, Z2TrainingEntry.shows(on: Z2TrainingEntry.isOn(), gate: gate) {").count - 1, 2,
                       "neue und bisherige Seite")
        XCTAssertTrue(progress.contains("@AppStorage(Z2Archive.Item.training.key) private var archiveTraining = false"))
    }

    // MARK: I31 Profil nach Themen

    func testProfileSectionsByTopic() {
        let context = Z2ProfileTen.Context(unitsCard: true, language: true, settingsExtras: false, rings: false,
                                           mailRows: false)
        let sections = Z2ProfileTen.sections(gate: .normal, context: context)
        XCTAssertEqual(sections.map(\.section), [.personal, .settings, .goals, .other])
        let all: [Z2ProfileTen.Entry] = sections.flatMap(\.entries)
        XCTAssertEqual(sections.first?.entries, [.angaben])
        for entry in [Z2ProfileTen.Entry.units, .language, .fewNumbers, .moreSettings, .health, .reminders, .weightHistory,
                      .sources, .help, .legal, .subscription, .data] {
            XCTAssertTrue(all.contains(entry), "\(entry)")
        }
        XCTAssertEqual(sections.last?.entries.last, .deleteAll, "Alle Daten löschen zuletzt")
        XCTAssertEqual(sections.last?.entries.first, .sources, "G24: Quellen unter Sonstiges")
        XCTAssertFalse(all.contains(.rings), "I35: Ringfarben im Archiv")
        XCTAssertFalse(all.contains(.settingsExtras), "I37: Darstellung und Widgets im Archiv")
        let withArchive = Z2ProfileTen.sections(gate: .normal, context: Z2ProfileTen.Context(settingsExtras: true, rings: true))
            .flatMap(\.entries)
        XCTAssertTrue(withArchive.contains(.rings))
        XCTAssertTrue(withArchive.contains(.settingsExtras))
    }

    func testProtectionKeepsHelpFirstAndProtectionRowsReachable() {
        for gate in [GateState.protectionCase, .fewNumbersOnly] {
            let sections = Z2ProfileTen.sections(gate: gate, context: Z2ProfileTen.Context())
            let all = sections.flatMap(\.entries)
            XCTAssertTrue(all.contains(.help), "Hilfe mit Essstörungs-Hilfe: \(gate.refreshKey)")
            XCTAssertTrue(all.contains(.fewNumbers), "Zahlenarme Ansicht bleibt erreichbar")
            XCTAssertFalse(all.contains(.weightHistory), "kein Gewichtsverlauf ohne Gewichtszahlen")
            XCTAssertTrue(all.contains(.deleteAll))
        }
        let protection = Z2ProfileTen.sections(gate: .protectionCase, context: Z2ProfileTen.Context())
        XCTAssertEqual(protection.first?.section, .other)
        XCTAssertEqual(protection.first?.entries.first, .help, "im Schutzfall die Hilfe zuerst")
    }

    func testProfileViewUsesTheNewStructure() throws {
        let profile = try source("Sources/Views/NewProfileView.swift")
        XCTAssertTrue(profile.contains("if tenOn {\n            tenContent\n        } else {"))
        XCTAssertTrue(profile.contains("ForEach(Z2ProfileTen.sections(gate: gate, context: tenContext), id: \\.section.id)"))
        XCTAssertTrue(profile.contains("if !Z2ProfileTen.isOn() {\n                    NavigationLink {\n                        SettingsDestination(page: .sources, anchor: nil)"),
                      "Quellen nicht doppelt unter Rechtliches")
        XCTAssertTrue(profile.contains("case .sources: SettingsDestination(page: .sources, anchor: nil)"))
        XCTAssertTrue(profile.contains("if Z2TargetRange.isOn(), !gate.numberFree {\n                Z2GoalRangeView()"),
                      "Sollbereich-Seite nie im Schutzfall")
        // I37: leiser Hinweis, nur Test-Fassungen, kein Fenster.
        XCTAssertTrue(profile.contains("if stage2, Z2ProfileTen.showsArchiveHint(previewShown: Z2Preview.isShown) {"))
        XCTAssertFalse(Z2ProfileTen.showsArchiveHint(previewShown: false, defaults: fresh("gp355c-hint")))
        XCTAssertTrue(Z2ProfileTen.showsArchiveHint(previewShown: true, defaults: fresh("gp355c-hint2")))
        XCTAssertEqual(profile.components(separatedBy: "Z2PreviewPage()").count - 1, 1, "ein Archiv-Bereich")
    }

    // MARK: I32, I33, I36, I37 Unterseiten

    func testSubpagesSimplifiedWithArchiveSwitches() throws {
        let d = fresh("gp355c-sub")
        let plan = makePlan(start: day(-30))
        XCTAssertFalse(Z2ProfileTen.showsProgramStyle(plan: plan, defaults: d))
        XCTAssertFalse(Z2ProfileTen.showsGoalHistory(defaults: d))
        XCTAssertFalse(Z2ProfileTen.showsMoreNutrients(focus: nil, defaults: d))
        XCTAssertTrue(Z2ProfileTen.showsMoreNutrients(focus: "more", defaults: d), "Direktweg aus der Suche bleibt")
        XCTAssertFalse(Z2ProfileTen.showsWishes(defaults: d))
        XCTAssertEqual(Z2ProfileTen.hiddenMorePages(plan: plan, defaults: d),
                       Set<SettingsPage>([.program, .goalHistory]).union(Z2ProfileTen.noEffectPages))
        var manual = plan
        manual.style = .manual
        XCTAssertTrue(Z2ProfileTen.showsProgramStyle(plan: manual, defaults: d), "anderer Stil: Weg zurück bleibt")
        for item in [Z2Archive.Item.programStyle, .goalHistory, .moreNutrients, .wishes, .settingsNoEffect] {
            d.set(true, forKey: item.key)
        }
        XCTAssertTrue(Z2ProfileTen.showsProgramStyle(plan: plan, defaults: d))
        XCTAssertTrue(Z2ProfileTen.showsGoalHistory(defaults: d))
        XCTAssertTrue(Z2ProfileTen.showsMoreNutrients(focus: nil, defaults: d))
        XCTAssertTrue(Z2ProfileTen.showsWishes(defaults: d))
        XCTAssertTrue(Z2ProfileTen.hiddenMorePages(plan: plan, defaults: d).isEmpty)
        // Stufe 1 und alte Oberfläche unverändert.
        let s1 = fresh("gp355c-sub1", stage2: false)
        XCTAssertTrue(Z2ProfileTen.showsProgramStyle(plan: plan, defaults: s1))
        XCTAssertTrue(Z2ProfileTen.showsGoalHistory(defaults: s1))
        XCTAssertTrue(Z2ProfileTen.showsWishes(defaults: s1))
        let targets = try source("Sources/Views/GoalFineTuneView.swift")
        XCTAssertTrue(targets.contains("if Z2ProfileTen.showsProgramStyle(plan: plan) {"))
        XCTAssertTrue(targets.contains("if !Z2ProfileTen.showsMoreNutrients(focus: focus) {"))
        XCTAssertTrue(targets.contains("if Z2ProfileTen.showsGoalHistory() {"))
        XCTAssertTrue(try source("Sources/Views/NewPersonalDataView.swift").contains("if Z2ProfileTen.showsWishes() {"))
        XCTAssertTrue(try source("Sources/Views/Z2MoreSettingsView.swift")
            .contains("let hidden: Set<SettingsPage> = Z2ProfileTen.hiddenMorePages(plan: planStore.plan)"))
    }

    /// I36: „Was möchtest du noch erreichen?“ hat heute keine Folge: Die Antwort lesen nur der Fragebogen (in Stufe 2
    /// ausgeblendet), `Z2StartTrim` und „Meine Angaben“ (Anzeige). Kein Plan, kein Vorschlag, kein Proxy.
    func testWishesHaveNoEffect() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
        var readers: Set<String> = []
        for case let url as URL in files where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            if text.contains("wishesID") || text.contains("wishRaws") { readers.insert(url.lastPathComponent) }
        }
        XCTAssertEqual(readers, ["NewQuestionnaire.swift", "Z2StartTrim.swift", "NewPersonalDataView.swift"])
    }

    func testSettingsExtrasStayWhileActive() {
        let d = fresh("gp355c-extras")
        XCTAssertFalse(Z2ProfileTen.showsSettingsExtras(defaults: d))
        d.set(true, forKey: Z2LiveActivity.defaultsKey)
        XCTAssertTrue(Z2ProfileTen.showsSettingsExtras(defaults: d), "Live-Aktivität an: Weg zum Ausschalten bleibt")
        let e = fresh("gp355c-extras2")
        e.set(true, forKey: RolloverSettings.enabledKey)
        XCTAssertTrue(Z2ProfileTen.settingsExtrasActive(defaults: e))
        let f = fresh("gp355c-extras3")
        Z2Appearance.save(.dark, defaults: f)
        XCTAssertTrue(Z2ProfileTen.settingsExtrasActive(defaults: f))
        XCTAssertFalse(Z2ProfileTen.settingsExtrasActive(defaults: f, countsAppearance: false),
                       "GP-0379: das Erscheinungsbild steht schon unter „Darstellung und Einheiten“")
        let g = fresh("gp355c-extras4")
        g.set(true, forKey: Z2Archive.Item.settingsExtras.key)
        XCTAssertTrue(Z2ProfileTen.showsSettingsExtras(defaults: g))
    }

    func testProfileTextsExist() throws {
        let de = try table("de")
        let en = try table("en")
        for key in Z2ProfileTen.keys + Z2Archive.keys {
            XCTAssertNotNil(de[key], key)
            XCTAssertNotNil(en[key], key)
        }
        XCTAssertEqual(de["gp355c.profile.section.personal"], "Persönliche Angaben")
        XCTAssertEqual(de["gp355c.profile.section.goals"], "Ziele und Tracking")
        XCTAssertEqual(de["gp355c.profile.section.other"], "Sonstiges")
    }

    // MARK: A1 Name

    func testDisplayNameKalorama() throws {
        let project = try source("project.yml")
        XCTAssertEqual(project.components(separatedBy: "CFBundleDisplayName: Kalorama").count - 1, 4,
                       "App, Widget, Uhr, Komplikationen")
        XCTAssertFalse(project.contains("CFBundleDisplayName: GainPlate"))
        XCTAssertTrue(project.contains("com.nielspiter.gainplate"), "Kennungen unverändert")
        XCTAssertTrue(project.contains("group.com.nielspiter.gainplate"), "App-Gruppe unverändert")
        XCTAssertTrue(project.contains("  GainPlate:"), "Zielname unverändert")
        XCTAssertTrue(try source("Sources/L10n.swift").contains("?? \"Kalorama\""))
        for lang in ["de", "en"] {
            for (key, value) in try table(lang) {
                XCTAssertFalse(value.contains("GainPlate"), "\(lang) \(key): sichtbarer Text mit altem Namen")
            }
        }
    }
}
