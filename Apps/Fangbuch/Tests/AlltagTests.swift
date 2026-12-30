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
}
