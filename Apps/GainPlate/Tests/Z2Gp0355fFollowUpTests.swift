import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0355f (Nachträge der Koordination zu Video 10.12.): 10) „Weitere Einstellungen“ nur mit Seiten, die wirken;
/// 11) Training und Apple-Health-Karten („Schritte“, „Verbrannt“) aus der Werks-Ansicht von „Heute“ ins Archiv.
final class Z2Gp0355fFollowUpTests: XCTestCase {
    private func fresh(_ name: String, stage2: Bool = true, newSurface: Bool = true) -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    private var root: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    /// Dateinamen unter `Sources`, deren Text `needle` enthält.
    private func readers(of needle: String) throws -> Set<String> {
        let files = try XCTUnwrap(FileManager.default.enumerator(at: root.appendingPathComponent("Sources"),
                                                                 includingPropertiesForKeys: nil))
        var out: Set<String> = []
        for case let url as URL in files where url.pathExtension == "swift" {
            if try String(contentsOf: url, encoding: .utf8).contains(needle) { out.insert(url.lastPathComponent) }
        }
        return out
    }

    private let kept: [SettingsPage] = [.training, .goalMode, .goalFine, .weekPlan, .recipes, .shopping, .exclusions,
                                        .myFoods, .logSettings]

    // MARK: 10 „Weitere Einstellungen“

    func testNoEffectPagesAreArchivedInFactoryOnly() {
        XCTAssertEqual(Z2ProfileTen.noEffectPages, [.watch, .siri, .foodFine])
        let d = fresh("gp355f-more")
        let hidden = Z2ProfileTen.hiddenMorePages(plan: nil, defaults: d)
        XCTAssertTrue(Z2ProfileTen.noEffectPages.isSubset(of: hidden))
        for page in kept { XCTAssertFalse(hidden.contains(page), "wirkt, bleibt: \(page)") }
        XCTAssertFalse(Z2Archive.isOn(.settingsNoEffect, defaults: d), "ab Werk aus")
        XCTAssertTrue(AppDataWipe.removes(Z2Archive.Item.settingsNoEffect.key))
        // Archiv-Schalter holt alle zurück.
        d.set(true, forKey: Z2Archive.Item.settingsNoEffect.key)
        XCTAssertTrue(Z2ProfileTen.hiddenMorePages(plan: nil, defaults: d).isDisjoint(with: Z2ProfileTen.noEffectPages))
        // Ideen-Karte zurückgeholt: der Schalter „Ideen auf Heute“ wirkt wieder, die Seite steht da.
        let ideas = fresh("gp355f-ideas")
        ideas.set(true, forKey: Z2Archive.Item.todayIdeas.key)
        let withIdeas = Z2ProfileTen.hiddenMorePages(plan: nil, defaults: ideas)
        XCTAssertFalse(withIdeas.contains(.foodFine))
        XCTAssertTrue(withIdeas.contains(.siri))
        // GP-0370: „Heute“ zeigt Geplantes, die Seiten wirken also und stehen da.
        XCTAssertFalse(hidden.contains(.fixedMeals))
        XCTAssertFalse(hidden.contains(.planMeal))
        // Stufe 1 und alte Oberfläche unverändert.
        XCTAssertTrue(Z2ProfileTen.hiddenMorePages(plan: nil, defaults: fresh("gp355f-s1", stage2: false))
            .isDisjoint(with: Z2ProfileTen.noEffectPages))
        XCTAssertTrue(Z2ProfileTen.hiddenMorePages(plan: nil, defaults: fresh("gp355f-old", newSurface: false))
            .isDisjoint(with: Z2ProfileTen.noEffectPages))
    }

    /// Schutz-Seiten bleiben erreichbar: Ziel und Phase (mit Sperre und Weg zurück), Untergrenze (Feineinstellungen zum Ziel).
    func testProtectionPagesStayReachable() {
        let d = fresh("gp355f-prot")
        let hidden = Z2ProfileTen.hiddenMorePages(plan: nil, defaults: d)
        for audience in [SettingsAudience(), SettingsAudience(protection: true), SettingsAudience(fewNumbers: true)] {
            let shown = Set(Z2MoreSettings.groups(for: audience).flatMap(\.pages)).subtracting(hidden)
            XCTAssertTrue(shown.contains(.goalMode), "Ziel und Phase: \(audience)")
            XCTAssertTrue(shown.contains(.goalFine), "Untergrenze: \(audience)")
        }
        XCTAssertFalse(Z2ProfileTen.noEffectPages.contains(.edHelp))
        XCTAssertFalse(Z2ProfileTen.noEffectPages.contains(.fewNumbers))
    }

    /// Belege: geplante Mahlzeiten zeigt seit GP-0370 auch „Heute“ (`NewTodayView`); „Ideen auf Heute“ liest nur die Ideen-Karte (Archiv) und
    /// die alte Oberfläche; Watch und Siri haben keine Einstellung.
    func testNoEffectEvidence() throws {
        XCTAssertEqual(try readers(of: "@Query(sort: \\PlannedMeal.date)"),
                       ["DiaryView.swift", "TodayView.swift", "BookingViews.swift", "NewTodayView.swift"])
        let booking = try source("Sources/Views/BookingViews.swift")
        XCTAssertTrue(booking.contains("struct DiaryCalendarSheet: View {"))
        XCTAssertEqual(try readers(of: "DiaryCalendarSheet("), ["DiaryView.swift"])
        XCTAssertEqual(try readers(of: "@AppStorage(TodayIdeas.pausedKey)"),
                       ["AppDataScreen.swift", "NewTodayIdeasCard.swift", "TodayView.swift", "PlanFoodViews.swift",
                        "TodayNextStepCard.swift"])
        XCTAssertEqual(try readers(of: "TodayNextStepCard("), ["TodayView.swift"])
        XCTAssertTrue(try source("Sources/Views/WeekPlanView.swift").contains("PlanSetupSheet()"),
                      "Plan-Vorlieben auch im Wochenplan")
        let appData = try source("Sources/Views/AppDataScreen.swift")
        let watchStart = try XCTUnwrap(appData.range(of: "struct WatchInfoView: View {"))
        let watch = String(appData[watchStart.lowerBound...].prefix(400))
        XCTAssertFalse(watch.contains("@AppStorage"))
        XCTAssertFalse(watch.contains("Toggle"))
    }

    func testNoEffectTextsExist() {
        for key in [Z2Archive.Item.settingsNoEffect.titleKey, Z2Archive.Item.settingsNoEffect.noteKey,
                    Z2Archive.Item.healthBurned.titleKey, Z2Archive.Item.healthBurned.noteKey] {
            XCTAssertNotEqual(T(key), key, key)
        }
    }

    // MARK: 11 Training und Apple Health auf „Heute“

    func testTodayTrainingRowsOnlyWithArchiveSwitchInStage2() throws {
        XCTAssertTrue(Z2Archive.showsTodayTraining(stage2: false, switchOn: false), "Stufe 1 unverändert")
        XCTAssertFalse(Z2Archive.showsTodayTraining(stage2: true, switchOn: false), "ab Werk im Archiv")
        XCTAssertTrue(Z2Archive.showsTodayTraining(stage2: true, switchOn: true))
        let today = try source("Sources/Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("if ExerciseRules.showsSection(gate), Z2Archive.showsTodayTraining(stage2: isStage2, switchOn: archiveTraining) {"),
                      "Schutzregel bleibt davor")
        XCTAssertTrue(today.contains("@AppStorage(Z2Archive.Item.training.key) private var archiveTraining = false"))
    }

    func testHealthCardsArchivedDisplayOnly() throws {
        let d = fresh("gp355f-health")
        XCTAssertFalse(Z2Archive.isOn(.healthBurned, defaults: d), "ab Werk aus")
        XCTAssertTrue(AppDataWipe.removes(Z2Archive.Item.healthBurned.key))
        // Regeln unverändert: Karten-Regel, Schutzfall, kein Zuschlag aufs Tagesziel.
        XCTAssertTrue(Z2Activity.showsCards(active: true, healthAvailable: true, gate: GateState()))
        XCTAssertFalse(Z2Activity.showsCards(active: true, healthAvailable: true, gate: GateState(protection: true)))
        XCTAssertFalse(Z2Activity.addsToGoal)
        let pages = try source("Sources/Views/NewTodayPages.swift")
        XCTAssertTrue(pages.contains("@AppStorage(Z2Archive.Item.healthBurned.key) private var archiveHealthBurned = false"))
        XCTAssertTrue(pages.contains("private var showsActivityCards: Bool { showsActivity && archiveHealthBurned }"))
        XCTAssertTrue(pages.contains("private var showsThird: Bool { showsWater || showsActivityCards }"))
        XCTAssertTrue(pages.contains("if showsActivityCards {\n                Z2ActivityCards("))
        XCTAssertTrue(pages.contains("guard showsActivity, scenePhase == .active else { return }"),
                      "Lesen aus Apple Health unverändert")
    }

    /// Frage 13: Kopieren in der neuen Oberfläche nur auf heute und frühere Tage (nichts Unsichtbares anlegen).
    func testCopyOffersNoFutureDays() throws {
        let cal = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 15)))
        let end = Z2EntryCopy.endOfToday(now: now, calendar: cal)
        XCTAssertEqual(end, cal.date(from: DateComponents(year: 2026, month: 12, day: 11)))
        XCTAssertFalse(DiaryPlanning.isFutureDay(end.addingTimeInterval(-1), now: now, calendar: cal))
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let view = try String(contentsOf: root.appendingPathComponent("Sources/Views/Z2EntryCopyViews.swift"), encoding: .utf8)
        XCTAssertTrue(view.contains("in: Date.distantPast..<Z2EntryCopy.endOfToday())"))
        XCTAssertFalse(view.contains("..<DiaryPlanning.lastMoment()"))
    }
}
