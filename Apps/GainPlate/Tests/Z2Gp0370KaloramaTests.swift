import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import GainPlate

/// GP-0370 (22.12.2026): eine gültige Fassung, Teller, Geplantes auf „Heute“, „Oft um diese Zeit“, Kern-Texte in der gewählten
/// Sprache, keine Versprechen über die nicht ausgelieferte Uhr-App. Geprüft wird die Wirkung, nicht nur das Vorhandensein.
@MainActor
final class Z2Gp0370KaloramaTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func fresh(_ name: String) throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "gp370-\(name)-\(UUID().uuidString)"))
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    private func table(_ folder: String, _ language: String) throws -> [String: String] {
        let url: URL = root.appendingPathComponent("\(folder)/\(language).lproj/Localizable.strings")
        let found: [String: String] = try String(contentsOf: url, encoding: .utf8).propertyListFromStringsFileFormat()
        XCTAssertFalse(found.isEmpty, "\(folder) \(language)")
        return found
    }

    // MARK: P1 Eine gültige Fassung

    func testDeliveredAppIgnoresStoredOldChoices() throws {
        let d = try fresh("released")
        d.set(false, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        d.set(Z2Look.deepGreen.rawValue, forKey: Z2Look.key)
        XCTAssertTrue(NewSurface.isReleased(debugBuild: false), "TestFlight und App Store")
        XCTAssertFalse(NewSurface.isReleased(debugBuild: true))
        XCTAssertTrue(NewSurface.isOn(defaults: d, fallback: false, released: true))
        XCTAssertTrue(SurfaceStyle.isStage2(defaults: d, fallback: false, released: true))
        XCTAssertEqual(Z2Look.current(defaults: d, released: true), .chalkCobalt)
        // Entwicklungs-Läufe behalten den Schalter.
        XCTAssertFalse(NewSurface.isOn(defaults: d, fallback: true, released: false))
        XCTAssertEqual(Z2Look.current(defaults: d, released: false), .deepGreen)
    }

    // MARK: P2 Grundlebensmittel

    func testBasicFoodsAreOnAndNamedInAReadableLanguage() {
        XCTAssertTrue(BasicFoods.isEnabled)
        XCTAssertEqual(BasicFoods.tableLanguage(for: "de"), "de")
        for code in ["en", "fr", "es", "it", "pt", "nl", "pl"] { XCTAssertEqual(BasicFoods.tableLanguage(for: code), "en", code) }
    }

    // MARK: Kern-Texte in der gewählten Sprache

    func testCoreTextsFollowTheChosenLanguage() {
        // GP-0372: der Kern wechselt sofort, eigene Wortlaute der App gehen vor.
        defer { CoreLanguage.apply() }
        for code in ["fr", "pl"] {
            CoreLanguage.apply(chosen: code)
            XCTAssertEqual(CoreText.current("paywall.privacy"), CoreLanguage.table(for: code)["paywall.privacy"], code)
            XCTAssertEqual(CoreText.current("paywall.restore"), Recipe.coreTexts["paywall.restore"], code)
        }
        for code in AppLanguage.supported {
            XCTAssertGreaterThan(CoreLanguage.table(for: code).count, 50, "Kern-Texte fehlen: \(code)")
        }
        XCTAssertNotEqual(CoreLanguage.table(for: "fr"), CoreLanguage.table(for: "de"))
        XCTAssertTrue(CoreLanguage.table(for: "xx").isEmpty)
    }

    // MARK: D1/D2 Teller

    private func plate(_ kcal: [Double], goal: Double = 2_000, low: Double? = nil, high: Double? = nil) -> Z2PlateDay? {
        let portions: [Z2PlateDay.Portion] = kcal.enumerated().map { item in
            Z2PlateDay.Portion(id: UUID(), name: "\(item.offset)", kcal: item.element, protein: item.element / 16)
        }
        return Z2PlateDay.make(portions: portions, shownEaten: kcal.reduce(0, +), goal: goal, low: low, high: high)
    }

    func testPlateSegmentsAddUpToTheShownSum() throws {
        let day = try XCTUnwrap(plate([500, 300, 200]))
        XCTAssertEqual(day.segments.count, 3)
        XCTAssertEqual(day.segments.last?.end ?? 0, 0.5, accuracy: 0.0001, "1.000 von 2.000 kcal = halber Teller")
        XCTAssertEqual(day.segments[0].length, 0.25, accuracy: 0.0001)
        // Eiweiß: 4 kcal je Gramm, hier ein Viertel jedes Stücks.
        XCTAssertEqual(day.segments[0].proteinEnd, 0.0625, accuracy: 0.0001)
        XCTAssertNil(plate([500], goal: 0), "ohne Tagesziel kein Teller")
        XCTAssertEqual(try XCTUnwrap(plate([])).segments, [])
    }

    func testPlateNeverOverflowsAndShowsTheRange() throws {
        let over = try XCTUnwrap(plate([1_800, 1_200], low: 1_900, high: 2_100))
        XCTAssertEqual(over.segments.last?.end ?? 0, 1, accuracy: 0.0001)
        XCTAssertEqual(over.bandStart ?? 0, 1_900 / 3_000, accuracy: 0.0001)
        XCTAssertEqual(over.bandEnd ?? 0, 0.7, accuracy: 0.0001)
        XCTAssertNil(try XCTUnwrap(plate([500])).bandStart)
    }

    func testTappingAPieceFindsItsMeal() throws {
        let day = try XCTUnwrap(plate([500, 500]))
        let side = CGFloat(256), ring = CGFloat(30)
        for segment in day.segments {
            let point = Z2PlateDay.position(of: segment.middle, side: side, ringWidth: ring)
            XCTAssertEqual(day.hit(point: point, side: side, ringWidth: ring), segment.id)
        }
        XCTAssertNil(day.hit(point: CGPoint(x: 128, y: 128), side: side, ringWidth: ring), "Mitte öffnet die Tagesübersicht")
        let free = Z2PlateDay.position(of: 0.75, side: side, ringWidth: ring)
        XCTAssertNil(day.hit(point: free, side: side, ringWidth: ring), "freier Rand gehört zu keiner Mahlzeit")
        // GP-0374: die Stücke reichen bis zur Mitte; dort trifft der Finger die Mahlzeit ebenso.
        let radius: CGFloat = side / 2
        let inner = Z2PlateRing.point(turn: day.segments[0].middle, distance: radius * 0.3, middle: radius)
        XCTAssertEqual(day.hit(point: inner, side: side, ringWidth: radius), day.segments[0].id)
    }

    // MARK: P3 Geplantes: planen, auf „Heute“ sehen, bestätigen, nach Neuladen als Eintrag da

    func testPlannedMealBecomesAnEntryAndStaysAfterRestart() throws {
        let folder: URL = FileManager.default.temporaryDirectory.appendingPathComponent("gp370-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url: URL = folder.appendingPathComponent("plan.store")
        let schema = Schema([Meal.self, PlannedMeal.self])
        let today: Date = Calendar.current.startOfDay(for: .now)

        do {
            let first = ModelContext(try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, url: url)]))
            let meal = Meal(date: .now, name: "Lachs", kcal: 640, protein: 38, carbs: 55, fat: 26, confidence: "manual", origin: .own)
            first.insert(PlannedMeal(values: MealValues(meal), date: .now))
            try first.save()
            let items = try first.fetch(FetchDescriptor<PlannedMeal>())
            let open = DiaryPlanning.occurrences(on: today, items: items, mealIDs: [])
            XCTAssertEqual(open.count, 1)
            XCTAssertTrue(Z2PlannedToday.canEat(try XCTUnwrap(open.first).state))
            XCTAssertEqual(try first.fetch(FetchDescriptor<Meal>()).count, 0, "geplant zählt nicht als gegessen")
            XCTAssertNotNil(DiaryPlanning.confirm(try XCTUnwrap(items.first), day: today, in: first))
            try first.save()
        }

        let second = ModelContext(try ModelContainer(for: schema, configurations: [ModelConfiguration(schema: schema, url: url)]))
        let meals = try second.fetch(FetchDescriptor<Meal>())
        XCTAssertEqual(meals.map(\.name), ["Lachs"])
        XCTAssertEqual(meals.first?.kcal ?? 0, 640, accuracy: 0.01)
        let left = DiaryPlanning.occurrences(on: today, items: try second.fetch(FetchDescriptor<PlannedMeal>()),
                                             mealIDs: Set(meals.map(\.id)))
        XCTAssertTrue(left.isEmpty, "erledigt, steht nicht mehr unter Geplant")
    }

    func testPlannedStatesHaveWordsAndOnlyOpenOnesCanBeEaten() {
        XCTAssertTrue(Z2PlannedToday.canEat(.due))
        XCTAssertTrue(Z2PlannedToday.canEat(.missed))
        XCTAssertFalse(Z2PlannedToday.canEat(.upcoming))
        XCTAssertFalse(Z2PlannedToday.canEat(.skipped))
        for state in [PlanItemState.upcoming, .due, .missed, .skipped, .done] {
            let key: String = Z2PlannedToday.stateKey(state)
            XCTAssertNotEqual(T(key), key)
        }
        XCTAssertEqual(Z2MealsTab.planPages, [.weekPlan, .shopping, .fixedMeals])
        for page in Z2MealsTab.planPages {
            XCTAssertNotEqual(T(Z2MealsTab.planTitleKey(page)), Z2MealsTab.planTitleKey(page))
        }
    }

    // MARK: D4 Oft um diese Zeit

    private func at(_ daysAgo: Int, _ hour: Int) -> Date {
        var parts = DateComponents()
        parts.year = 2026; parts.month = 11; parts.day = 20 - daysAgo; parts.hour = hour
        return Calendar.current.date(from: parts) ?? .distantPast
    }

    func testOftenNowPrefersWhatIsUsualAtThisTime() {
        let names = ["Skyr", "Reis", "Skyr", "Nudeln", "Reis", "Reis"]
        let dates = [at(1, 8), at(1, 13), at(2, 8), at(2, 13), at(3, 13), at(4, 13)]
        let noon = Z2OftenNow.pick(names: names, dates: dates, now: at(0, 13))
        XCTAssertTrue(noon.isOften)
        XCTAssertEqual(noon.indices, [1], "Reis mittags dreimal, Nudeln nur einmal; neuester Eintrag zählt")
        let morning = Z2OftenNow.pick(names: names, dates: dates, now: at(0, 8))
        XCTAssertEqual(morning.indices, [0])
        let skipped = Z2OftenNow.pick(names: names, dates: dates, skip: [false, true, false, true, true, true], now: at(0, 13))
        XCTAssertFalse(skipped.isOften, "ohne Gewohnheit: Zuletzt")
        XCTAssertEqual(Z2OftenNow.pick(names: [], dates: []).indices, [], "ohne Einträge nichts erfunden")
    }

    func testMoreWaysOpenThePhotoAndTextTab() {
        XCTAssertEqual(LogTab.initial(for: .estimate), .ai)
    }

    // MARK: P4, P10

    func testWeeklyCheckLineNeverInventsADate() {
        XCTAssertEqual(Z2WeeklyCheckLine.text(settings: WeeklyCheckSettings(), lastHandled: 0), T("gx.check.next.now"))
        let paused = WeeklyCheckSettings(pausedUntil: Date.now.addingTimeInterval(5 * 86_400))
        XCTAssertEqual(Z2WeeklyCheckLine.text(settings: paused, lastHandled: 0), T("gp370.check.paused"))
        let yesterday: Double = Date.now.addingTimeInterval(-86_400).timeIntervalSince1970
        let next: String = Z2WeeklyCheckLine.text(settings: WeeklyCheckSettings(), lastHandled: yesterday)
        XCTAssertNotEqual(next, T("gx.check.next.now"))
        XCTAssertNotEqual(next, T("gx.check.next.today"))
    }

    func testReminderHintOnlyWhenIOSBlocksThem() {
        XCTAssertTrue(Z2NotificationsOff.shows(anyReminderOn: true, authorized: false))
        XCTAssertFalse(Z2NotificationsOff.shows(anyReminderOn: true, authorized: true))
        XCTAssertFalse(Z2NotificationsOff.shows(anyReminderOn: false, authorized: false))
        XCTAssertFalse(Z2NotificationsOff.shows(anyReminderOn: true, authorized: nil), "vor der Antwort nichts behaupten")
    }

    // MARK: P6, P7 Keine Versprechen

    func testNoWatchPromiseWithoutTheWatchApp() throws {
        XCTAssertFalse(WatchDelivery.isIncluded, "Uhr-Ziel ist nicht eingebettet (project.yml)")
        let folder: URL = FileManager.default.temporaryDirectory.appendingPathComponent("gp370-watch-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        XCTAssertFalse(WatchDelivery.isIncluded(in: folder))
        try FileManager.default.createDirectory(at: folder.appendingPathComponent("Watch/Uhr.app"), withIntermediateDirectories: true)
        XCTAssertTrue(WatchDelivery.isIncluded(in: folder))
        XCTAssertFalse(SettingsIndex.search("Watch").contains { $0.editor == .watch })
        for language in AppLanguage.supported {
            let value: String = try XCTUnwrap(try table("Resources", language)["prot4.widget.lock.d"])
            XCTAssertFalse(value.contains("Watch"), language)
        }
    }

    func testNoComingSoonSentences() throws {
        let words: [String: String] = ["de": "noch nicht", "en": " yet", "fr": "pas encore", "es": "aún no", "it": "ancora",
                                       "pt": "ainda", "nl": "nog niet", "pl": "jeszcze"]
        for (language, word) in words {
            let texts = try table("Resources", language)
            for key in ["p9.notice.handLeeway", "p9.program.leeway", "dec5.mode.demo"] {
                let value: String = try XCTUnwrap(texts[key], "\(language) \(key)")
                XCTAssertFalse(value.lowercased().contains(word), "\(language) \(key): \(value)")
            }
        }
    }

    // MARK: Widget in allen Sprachen, Kobalt

    func testWidgetSpeaksEveryLanguageAndIsCobalt() throws {
        let german = try table("Widget", "de")
        for language in AppLanguage.supported {
            let other = try table("Widget", language)
            XCTAssertEqual(Set(other.keys), Set(german.keys), language)
            for (key, value) in other {
                XCTAssertFalse(value.isEmpty, "\(language) \(key)")
                XCTAssertEqual(value.components(separatedBy: "@").count, (german[key] ?? "").components(separatedBy: "@").count,
                               "Platzhalter: \(language) \(key)")
            }
        }
        XCTAssertFalse(try source("Widget/GainPlateWidget.swift").contains("green: 0.353"), "kein Orange der alten Fassung")
    }

    func testNewTextsExistInEveryLanguage() throws {
        let german = try table("Resources", "de").keys.filter { $0.hasPrefix("gp370.") }
        XCTAssertGreaterThan(german.count, 15)
        for language in AppLanguage.supported {
            let texts = try table("Resources", language)
            for key in german { XCTAssertFalse((texts[key] ?? "").isEmpty, "\(language) \(key)") }
        }
    }

    // MARK: Nachbesserung nach den ersten Fotos

    /// Die drei Verweise unten auf der Bezahlseite passen in jeder Sprache in eine Zeile (402 pt breites iPhone, zwei Lücken je 18).
    func testPaywallLinksFitOnOneLine() throws {
        let font: UIFont = .systemFont(ofSize: 12, weight: .medium)
        for language in AppLanguage.supported {
            let own = try table("Resources", language)
            let core = CoreLanguage.table(for: language)
            let titles: [String] = [try XCTUnwrap(own["gp370.pay.restore"]), try XCTUnwrap(own["gp370.pay.terms"]),
                                    try XCTUnwrap(core["paywall.privacy"])]
            let width: CGFloat = titles.reduce(36) { sum, title in
                sum + max(44, (title as NSString).size(withAttributes: [.font: font]).width)
            }
            XCTAssertLessThan(width, 350, "\(language): \(titles)")
        }
    }

    /// Die Karte einer Mahlzeit öffnet die Einzelansicht über einen Knopf; kein Listen-Pfeil macht sie schmaler.
    func testMealCardHasNoListArrow() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        let start = try XCTUnwrap(today.range(of: "private func mealEntry(_ meal: Meal)"))
        let entry = String(today[start.lowerBound...].prefix(600))
        XCTAssertTrue(entry.contains("editMeal = meal"))
        XCTAssertFalse(entry.contains("NavigationLink {"))
    }
}
