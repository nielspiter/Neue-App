import XCTest
import PhotoCore
@testable import Fangbuch

/// Alltag mit der App: Zeitzone, Sprachwechsel, Korrekturen am Fang, sehr große Schrift.
final class AlltagTests: XCTestCase {
    /// Diese Tests prüfen das Verhalten ohne Beleg; die ausgelieferten Belege hält `LieferstandTests` fest.
    override func setUp() {
        super.setUp()
        useUnprovenTables()
    }
    private func day(_ d: Int, _ m: Int, _ y: Int = 2027) -> Date {
        RuleCheck.calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func entry(_ species: FishSpecies, _ length: Double, date: Date) -> Catch {
        ManualEntryView.makeCatch(species: species, region: .by, lengthCm: length, bait: .worm, rig: "", water: "", note: "",
                                  released: true, photo: nil, date: date)
    }

    /// Führt `body` in jeder Sprache der App aus und stellt danach die alte Wahl wieder her.
    private func inEveryLanguage(_ body: (String) throws -> Void) rethrows {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: FangLanguage.key)
        defer {
            defaults.set(before, forKey: FangLanguage.key)
            FangLanguage.syncCore()
        }
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            defaults.set(language, forKey: FangLanguage.key)
            try body(language)
        }
    }

    /// Für Schonzeiten zählt der deutsche Kalendertag, egal in welcher Zeitzone das iPhone gerade ist.
    func testRuleDayIsTheGermanDay() throws {
        XCTAssertEqual(RuleCheck.calendar.timeZone.identifier, "Europe/Berlin")
        let lateUTC = try XCTUnwrap(ISO8601DateFormatter().date(from: "2027-06-30T22:30:00Z"))
        XCTAssertEqual(MonthDay(date: lateUTC), MonthDay(1, 7))
        XCTAssertEqual(SeasonCalendarView.status(species: .pike, region: .by, now: day(1, 3)), .closedSeason)
        XCTAssertTrue(SeasonToday.closed(targets: [.pike], region: .by, now: day(1, 3)).contains(.pike))
        XCTAssertFalse(SeasonToday.closed(targets: [.pike], region: .by, now: day(1, 7)).contains(.pike))
    }

    /// „Äsche“ steht bei A und nicht hinter dem Zander.
    func testSpeciesAreSortedInTheAppLanguage() throws {
        try inEveryLanguage { language in
            let list = FishSpecies.selectable
            XCTAssertEqual(Set(list).count, FishSpecies.allCases.count - 1, language)
            guard language == "de" else { return }
            let grayling = try XCTUnwrap(list.firstIndex(of: .grayling))
            let zander = try XCTUnwrap(list.firstIndex(of: .zander))
            XCTAssertLessThan(grayling, zander)
        }
    }

    /// Bezahlseite und Einstellungen sprechen sofort die gewählte Sprache, nicht erst nach einem Neustart.
    func testCoreFollowsTheChosenLanguage() {
        var close: Set<String> = []
        inEveryLanguage { language in
            FangLanguage.syncCore()
            XCTAssertEqual(CoreText.current("paywall.terms"), T("core.terms"), language)
            XCTAssertEqual(CoreText.current("settings.delete.message"), T("core.delete.message"), language)
            close.insert(CoreText.current("common.close"))
        }
        XCTAssertGreaterThan(close.count, 5, "Kern-Texte ohne eigenen Wortlaut wechseln mit")
    }

    /// Das Beispiel-Ergebnis ist in jeder Sprache vollständig und ohne deutsche Reste.
    func testDemoResultIsTranslated() throws {
        var features: Set<String> = []
        try inEveryLanguage { language in
            let data = try XCTUnwrap(AppRecipe.demoResult())
            let demo = try JSONDecoder().decode(CatchAnalysis.self, from: data)
            XCTAssertTrue(demo.isUsable)
            XCTAssertEqual(demo.fishSpecies, .brown_trout)
            XCTAssertEqual(demo.species.commonName, FishSpecies.brown_trout.title)
            XCTAssertEqual(demo.features.count, 3)
            for text in demo.features + [demo.sizeBasis, demo.handling, demo.tip] {
                XCTAssertFalse(text.isEmpty || text.hasPrefix("demo."), "\(language): \(text)")
            }
            features.insert(demo.features[0])
        }
        XCTAssertEqual(features.count, 8)
    }

    /// Die Rückfragen von iOS zu Kamera und Standort stehen in jeder Sprache da.
    func testSystemQuestionsAreTranslated() throws {
        var questions: Set<String> = []
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["NSCameraUsageDescription", "NSLocationWhenInUseUsageDescription"] {
                let text = bundle.localizedString(forKey: key, value: nil, table: "InfoPlist")
                XCTAssertNotEqual(text, key, language)
                questions.insert(text)
            }
        }
        XCTAssertEqual(questions.count, 16)
    }

    /// „Art stimmt“ gilt auch für eine Art außerhalb der Liste: Der Name bleibt, ein Urteil gibt es nicht.
    func testConfirmingTheSpecies() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCatch", withExtension: "json"))
        var analysis = try JSONDecoder().decode(CatchAnalysis.self, from: Data(contentsOf: url))
        analysis.species.speciesID = "other"
        analysis.species.commonName = "Dorsch"
        let item = Catch(analysis: analysis, region: .by, lengthCm: 60, measured: true, bait: .worm, water: "", released: true,
                         photo: nil, date: day(1, 7))
        XCTAssertFalse(item.speciesConfirmed)
        XCTAssertFalse(item.countsAsRecord)
        item.confirmSpecies()
        XCTAssertTrue(item.speciesConfirmed)
        XCTAssertTrue(item.countsAsRecord)
        XCTAssertEqual(item.displaySpecies, "Dorsch")
        XCTAssertFalse(item.verdict.isGreen)
    }

    /// Falscher Tag oder falsches Bundesland lassen sich berichtigen, das Urteil folgt sofort.
    func testCorrectingDayAndRegion() {
        let item = entry(.pike, 70, date: day(1, 7))
        XCTAssertEqual(item.verdict, .notVerified)
        item.correct(date: day(1, 3))
        XCTAssertEqual(item.date, day(1, 3))
        XCTAssertEqual(item.verdict, .closedSeason)
        XCTAssertGreaterThan(item.minSizeCm, 0)
        item.correct(region: .other)
        XCTAssertEqual(item.region, .other)
        XCTAssertEqual(item.verdict, .notVerified)
        XCTAssertEqual(item.minSizeCm, 0)
    }

    /// Nach Mitternacht gehört der Fang von gestern nicht mehr zu „Heute“.
    func testTodayMovesOnAfterMidnight() {
        let calendar = RuleCheck.calendar
        let item = entry(.perch, 25, date: day(1, 7))
        XCTAssertEqual(CatchInsights.today([item], now: day(1, 7), calendar: calendar).count, 1)
        XCTAssertTrue(CatchInsights.today([item], now: day(2, 7), calendar: calendar).isEmpty)
    }

    /// Große Titel wachsen bei sehr großer Schrift nur begrenzt, kleine etwas mehr, verkleinert wird nie zusätzlich.
    func testLargeTypeIsCapped() {
        XCTAssertEqual(FangStyle.capped(40, 100), 50)
        XCTAssertEqual(FangStyle.capped(20, 100), 32)
        XCTAssertEqual(FangStyle.capped(40, 42), 42)
        XCTAssertEqual(FangStyle.capped(40, 36), 36)
    }

    // MARK: Geräte mit anderem Kalender

    private func islamic() throws -> Calendar {
        var calendar = Calendar(identifier: .islamicUmmAlQura)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
        calendar.firstWeekday = 7
        return calendar
    }

    func testCalendarIsGregorianAndKeepsDevice() throws {
        let device = try islamic(), own = FangLanguage.calendar(device: device)
        XCTAssertEqual(own.identifier, .gregorian)
        XCTAssertEqual(own.timeZone, device.timeZone)
        XCTAssertEqual(own.firstWeekday, 7)
        XCTAssertEqual(FangLanguage.calendar(device: RuleCheck.calendar), RuleCheck.calendar, "Wo der Kalender stimmt, ändert sich nichts")
    }

    /// Alle Tage laufen über `local`: gregorianisch, auch wenn Region oder iPhone islamisch rechnen.
    func testDatesAreGregorianInEveryRegion() throws {
        let device = try islamic()
        for (code, month) in [("de_SA", "Juni"), ("en_SA", "June"), ("fr_SA", "juin"), ("de_SA@calendar=islamic-umalqura", "Juni")] {
            let style = Date.FormatStyle.dateTime.day().month(.wide).year().locale(Locale(identifier: code))
            for calendar in [device, RuleCheck.calendar] {
                let text = day(13, 6, 2026).formatted(style.local(calendar))
                XCTAssertTrue(text.contains("13") && text.contains(month) && text.contains("2026"), "\(code): \(text)")
            }
        }
    }

    /// Erste Abbuchung, Dateiname der Sicherung und Monatsgrenze rechnen gregorianisch.
    func testChargeFileAndMonthCapInIslamicCalendar() throws {
        let device = try islamic(), today = day(13, 6, 2026)
        let plan = FangPlan.samples(AppRecipe.config.subscriptions)[0]
        let charge = plan.chargeText(today: today, calendar: device)
        XCTAssertTrue(charge.contains("20") && charge.contains("2026"), charge)
        XCTAssertEqual(CatchBackup.fileName("Test", now: today, calendar: device), "Finmetra-Test-2026-06-13")
        let suite = "AlltagTests.calendar"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertEqual(AnalysisQuota(defaults: defaults).calendar.identifier, .gregorian)
        let quota = AnalysisQuota(defaults: defaults, calendar: FangLanguage.calendar(device: device))
        // Der islamische Monat wechselt mitten im Juni 2026, der Zähler nicht.
        quota.record(inTrial: false, now: day(2, 6, 2026))
        XCTAssertEqual(quota.usage(now: day(29, 6, 2026)).thisMonth, 1)
        XCTAssertEqual(quota.usage(now: day(2, 7, 2026)).thisMonth, 0)
    }

    // MARK: Beispielfotos

    /// Foto und Text passen immer zusammen: Jedes Fischfoto hat seine Art, seine Länge und seine Striche.
    @MainActor
    func testDemoResultMatchesItsPhoto() throws {
        XCTAssertEqual(Set(DemoPhoto.fishes.map(\.name)), Set(DemoPhoto.ends.keys))
        for fish in DemoPhoto.fishes {
            let data = try XCTUnwrap(AppRecipe.demoResult(photo: fish.name + ".jpg"))
            let demo = try JSONDecoder().decode(CatchAnalysis.self, from: data)
            XCTAssertEqual(demo.fishSpecies, fish.species, fish.name)
            XCTAssertEqual(demo.lengthCm, fish.cm, fish.name)
            XCTAssertEqual(demo.ends, DemoPhoto.ends[fish.name], fish.name)
            XCTAssertEqual(demo.features.isEmpty, fish.species != .brown_trout, fish.name)
            XCTAssertTrue(fish.low < fish.cm && fish.cm < fish.high, fish.name)
        }
        XCTAssertEqual(DemoPhoto.fish("demo-hecht").species, .pike)
        XCTAssertEqual(DemoPhoto.fish("").name, "demo-forelle")
        // Die gestellten Fänge sind so lang wie der Fisch auf ihrem Foto.
        #if DEBUG
        for sample in ScreenshotSupport.samples() where sample.daysBack == 0 || sample.showsFish {
            let name = try XCTUnwrap(ScreenshotSupport.demoName(for: sample.species))
            XCTAssertEqual(sample.cm, DemoPhoto.fish(name).cm, name)
        }
        #endif
    }

    // MARK: Enge Seiten

    /// Flaches Bild der Bezahlseite: Neben jedem Fisch bleibt Platz für Art und Länge, das Lineal endet im Seitenrand.
    func testLyingCardLeavesRoomForWords() {
        for width in [375, 393, 440] as [CGFloat] {
            for figure in FishFigure.allCases {
                for tallest in [64, 96] as [CGFloat] {
                    let layout = LyingCardLayout(width: width, info: ExampleCatch.info, ratio: figure.ratio, tallest: tallest)
                    XCTAssertLessThanOrEqual(layout.fish * figure.ratio, tallest + 0.01, figure.rawValue)
                    XCTAssertGreaterThan(width - FangStyle.gutter - layout.words, 125, figure.rawValue)
                    XCTAssertLessThanOrEqual(FangStyle.gutter + CGFloat(layout.top) * layout.scale, width - FangStyle.gutter + 0.01, figure.rawValue)
                    XCTAssertGreaterThan(layout.top, 38, figure.rawValue)
                }
            }
        }
    }

    /// Kleinstes iPhone: „Ins Fangbuch“ bleibt stehen, auch mit dem leisen zweiten Weg darunter.
    func testCardButtonStaysOnTheSmallestPhone() {
        XCTAssertTrue(PageFit.holds(actions: 60, page: 540, most: 0.25))
        XCTAssertTrue(PageFit.holds(actions: 106, page: 540, most: 0.25))
        XCTAssertFalse(PageFit.holds(actions: 60, page: 280, most: 0.25), "mit Tastatur rollen die Knöpfe mit")
    }
}
