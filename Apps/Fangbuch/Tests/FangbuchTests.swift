import XCTest
import CoreLocation
import SwiftData
import PhotoCore
@testable import Fangbuch

final class FangbuchTests: XCTestCase {
    /// Diese Tests prüfen das Verhalten ohne Beleg; die ausgelieferten Belege hält `LieferstandTests` fest.
    override func setUp() {
        super.setUp()
        useUnprovenTables()
    }
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func day(_ d: Int, _ m: Int, _ y: Int = 2026) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func demo() throws -> CatchAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCatch", withExtension: "json"))
        return try JSONDecoder().decode(CatchAnalysis.self, from: Data(contentsOf: url))
    }

    private func verdict(_ species: FishSpecies, _ region: FishingRegion, _ date: Date, _ length: LengthInfo) -> Verdict {
        RuleCheck.evaluate(species: species, region: region, date: date, length: length, calendar: calendar).verdict
    }

    /// Reine Rechnung der Tabelle, ohne Blick auf den Beleg: prüft, dass die eingetragenen Werte richtig angewendet werden.
    private func computed(_ species: FishSpecies, _ region: FishingRegion, _ date: Date, _ length: LengthInfo) throws -> Verdict {
        let rule = try XCTUnwrap(RulesTables.table(for: region, now: date)?.rule(for: species))
        return RuleCheck.computed(rule, date: date, length: length, calendar: calendar).verdict
    }

    /// Die Rechnung ergäbe Grün, aber der Eintrag ist nicht am amtlichen Text belegt: Angezeigt wird nie Grün.
    private func assertUnprovenGreen(_ species: FishSpecies, _ region: FishingRegion, _ date: Date, _ length: LengthInfo,
                                     computes: Verdict = .legal, line: UInt = #line) throws {
        XCTAssertEqual(try computed(species, region, date, length), computes, line: line)
        let shown = RuleCheck.evaluate(species: species, region: region, date: date, length: length, calendar: calendar)
        XCTAssertEqual(shown.verdict, .notVerified, line: line)
        XCTAssertTrue(shown.unproven, line: line)
    }

    // MARK: KI-Antwort

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.fishSpecies, .pike)
        XCTAssertTrue(analysis.hasReference)
        XCTAssertEqual(analysis.cleaned.lengthCm, 64)
        if case .estimated(let low, let mid, let high) = analysis.lengthInfo {
            XCTAssertEqual(low, 61); XCTAssertEqual(mid, 64); XCTAssertEqual(high, 67)
        } else {
            XCTFail("Länge mit Bezug erwartet")
        }
    }

    func testCleanedOrdersLengthsAndAlternatives() throws {
        var analysis = try demo()
        analysis.lengthLowCm = 80
        analysis.lengthHighCm = 0
        analysis.weightG = -3
        analysis.features = ["a", "", "b", "c", "d", "e"]
        analysis.alternatives = [
            AlternativeSpecies(speciesID: "pike", name: "Hecht", difference: "gleich"),
            AlternativeSpecies(speciesID: "zander", name: "Zander", difference: "Hundszähne"),
            AlternativeSpecies(speciesID: "perch", name: "Barsch", difference: "Streifen"),
            AlternativeSpecies(speciesID: "asp", name: "Rapfen", difference: "Maul")
        ]
        let cleaned = analysis.cleaned
        XCTAssertEqual(cleaned.lengthLowCm, 64)
        XCTAssertEqual(cleaned.lengthHighCm, 64)
        XCTAssertEqual(cleaned.weightG, 0)
        XCTAssertEqual(cleaned.features, ["a", "b", "c", "d"])
        XCTAssertEqual(cleaned.alternativeSpecies, [.zander, .perch])
    }

    func testNoReferenceMeansNoLength() throws {
        var analysis = try demo()
        analysis.hasReference = false
        if case .unknown = analysis.lengthInfo {} else { XCTFail("ohne Bezug keine Länge") }
        analysis.hasReference = true
        analysis.lengthCm = 0
        XCTAssertFalse(analysis.cleaned.hasReference)
    }

    func testNoFishIsNotUsable() throws {
        var analysis = try demo()
        analysis.isFish = false
        XCTAssertFalse(analysis.isUsable)
        analysis.isFish = true
        analysis.species.commonName = "  "
        XCTAssertFalse(analysis.isUsable)
        analysis.species.speciesID = "shark"
        XCTAssertEqual(analysis.fishSpecies, .other)
    }

    // MARK: Regel-Tabellen

    func testMonthDayAcrossYearEnd() {
        let trout = SeasonRule.range(MonthDay(1, 10), MonthDay(15, 3))
        XCTAssertTrue(trout.contains(MonthDay(1, 1)))
        XCTAssertTrue(trout.contains(MonthDay(15, 3)))
        XCTAssertFalse(trout.contains(MonthDay(16, 3)))
        XCTAssertTrue(trout.contains(MonthDay(1, 10)))
        let pike = SeasonRule.range(MonthDay(15, 2), MonthDay(30, 4))
        XCTAssertFalse(pike.contains(MonthDay(14, 2)))
        XCTAssertTrue(pike.contains(MonthDay(1, 3)))
        XCTAssertTrue(SeasonRule.allYear().contains(MonthDay(5, 8)))
    }

    /// Ausgelieferte Tabelle: Rechnung stimmt, gezeigt wird ohne Beleg nie Grün und nie „messen für Grün“.
    func testBavariaPike() throws {
        try assertUnprovenGreen(.pike, .by, day(15, 11), .measured(64))
        XCTAssertEqual(verdict(.pike, .by, day(1, 3), .measured(64)), .closedSeason)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(42)), .undersized)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(50.5)), .borderline)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .estimated(low: 47, mid: 52, high: 57)), .borderline)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .estimated(low: 40, mid: 45, high: 49)), .undersized)
        // An estimate above the minimum size is never green.
        try assertUnprovenGreen(.pike, .by, day(15, 11), .estimated(low: 60, mid: 64, high: 68), computes: .measure)
        try assertUnprovenGreen(.pike, .by, day(15, 11), .unknown, computes: .measure)
    }

    /// Der Weg zu Grün mit einer eigenen, belegten Test-Tabelle.
    func testProvenRulesReachGreen() {
        useProvenTables()
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(64)), .legal)
        XCTAssertEqual(verdict(.pike, .by, day(1, 3), .measured(64)), .closedSeason)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(42)), .undersized)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(50.5)), .borderline)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .estimated(low: 47, mid: 52, high: 57)), .borderline)
        // An estimate above the minimum size is never green.
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .estimated(low: 60, mid: 64, high: 68)), .measure)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .unknown), .measure)
        XCTAssertEqual(verdict(.brown_trout, .by, day(1, 1), .measured(40)), .closedSeason)
        XCTAssertEqual(verdict(.brown_trout, .by, day(1, 6), .measured(40)), .legal)
        XCTAssertEqual(verdict(.zander, .nw, day(15, 6, 2027), .measured(41)), .legal)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(70)), .legal)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(95)), .oversized)
        // Unbelegter Eintrag in derselben Tabelle: nicht grün.
        XCTAssertEqual(verdict(.perch, .by, day(1, 6), .measured(30)), .notVerified)
        XCTAssertTrue(FishingRegion.by.hasProvenRules)
    }

    func testYearWrapAndProtected() throws {
        XCTAssertEqual(verdict(.brown_trout, .by, day(1, 1), .measured(40)), .closedSeason)
        try assertUnprovenGreen(.brown_trout, .by, day(1, 6), .measured(40))
        XCTAssertEqual(verdict(.sturgeon, .by, day(1, 6), .measured(100)), .protected)
        try assertUnprovenGreen(.perch, .by, day(1, 6), .unknown)
    }

    func testOtherRegionsAreNotVerified() {
        XCTAssertEqual(verdict(.pike, .sh, day(15, 11), .measured(64)), .notVerified)
        XCTAssertEqual(verdict(.pike, .at, day(15, 11), .measured(64)), .notVerified)
        XCTAssertEqual(verdict(.other, .by, day(15, 11), .measured(64)), .notVerified)
        XCTAssertNil(RulesTables.table(for: .other))
        XCTAssertNotNil(RulesTables.table(for: .nw))
    }

    func testExpiredTableGivesNoAnswer() throws {
        let table = try XCTUnwrap(RulesTables.table(for: .by, now: day(1, 6, 2027)))
        XCTAssertEqual(table.reviewBy, "31.12.2027")
        XCTAssertNil(RulesTables.table(for: .by, now: day(1, 1, 2028)))
        XCTAssertNil(RulesTables.table(for: .nw, now: day(1, 1, 2028)))
    }

    func testNorthRhineWestphalia() throws {
        // 2027: Die Fassung gilt erst ab 3.7.2026.
        XCTAssertEqual(verdict(.zander, .nw, day(15, 4, 2027), .measured(60)), .closedSeason)
        try assertUnprovenGreen(.zander, .nw, day(15, 6, 2027), .measured(41))
        XCTAssertEqual(verdict(.burbot, .nw, day(15, 6, 2027), .measured(41)), .protected)
        // Unlisted species are unknown to our table: never green.
        XCTAssertEqual(verdict(.perch, .nw, day(15, 6), .unknown), .notVerified)
        XCTAssertEqual(verdict(.perch, .nw, day(15, 6), .measured(30)), .notVerified)
        // Eel closed season only in the main Rhine: ask to check the water.
        let eel = RuleCheck.evaluate(species: .eel, region: .nw, date: day(15, 10), length: .measured(60), calendar: calendar)
        XCTAssertEqual(eel.verdict, .checkArea)
        XCTAssertEqual(eel.areaNote, "area.nw.rhine")
        try assertUnprovenGreen(.eel, .nw, day(15, 6, 2027), .measured(60))
    }

    func testLowerSaxony() throws {
        XCTAssertEqual(verdict(.pike, .ni, day(1, 2), .measured(60)), .closedSeason)
        try assertUnprovenGreen(.pike, .ni, day(16, 4), .measured(42))
        XCTAssertEqual(verdict(.zander, .ni, day(15, 6), .measured(34)), .undersized)
        XCTAssertEqual(verdict(.asp, .ni, day(15, 6), .measured(60)), .protected)
        // Eel 30 cm: undersized by the general 35 cm, but 28 cm applies in coastal districts.
        XCTAssertEqual(verdict(.eel, .ni, day(15, 6), .measured(30)), .checkArea)
        XCTAssertEqual(verdict(.brown_trout, .ni, day(1, 1), .measured(30)), .closedSeason)
        XCTAssertEqual(verdict(.perch, .ni, day(1, 1), .unknown), .notVerified)
        XCTAssertEqual(FishingRegion.ni.coverage, .unproven)
        XCTAssertFalse(FishingRegion.ni.hasProvenRules)
    }

    func testBadenWuerttemberg() throws {
        XCTAssertEqual(verdict(.pike, .bw, day(1, 3), .measured(60)), .closedSeason)
        // Main: pike closed from 1 February, elsewhere from 15 February.
        XCTAssertEqual(verdict(.pike, .bw, day(5, 2), .measured(60)), .checkArea)
        try assertUnprovenGreen(.pike, .bw, day(1, 7), .measured(60))
        XCTAssertEqual(verdict(.brown_trout, .bw, day(1, 7), .measured(30)), .checkArea)
        try assertUnprovenGreen(.brown_trout, .bw, day(1, 7), .measured(40))
        XCTAssertEqual(verdict(.whitefish, .bw, day(5, 1), .measured(40)), .closedSeason)
        XCTAssertEqual(verdict(.sea_trout, .bw, day(1, 7), .measured(60)), .protected)
    }

    func testHesseHarvestSlot() throws {
        try assertUnprovenGreen(.pike, .he, day(1, 7), .measured(70))
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(95)), .oversized)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(89.5)), .borderline)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(45)), .undersized)
        try assertUnprovenGreen(.zander, .he, day(1, 7), .measured(80))
        XCTAssertEqual(verdict(.burbot, .he, day(1, 7), .measured(40)), .protected)
        XCTAssertTrue(Verdict.oversized.suggestsRelease)
    }

    /// Auch eine geschätzte Länge meldet die Obergrenze des Entnahmefensters (Hecht in Hessen: 50 bis 90 cm).
    func testHesseHarvestSlotForEstimatedLength() {
        useProvenTables()
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .estimated(low: 95, mid: 100, high: 105)), .oversized)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .estimated(low: 84, mid: 88, high: 92)), .borderline)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .estimated(low: 60, mid: 64, high: 68)), .measure)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .estimated(low: 40, mid: 44, high: 48)), .undersized)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .unknown), .measure)
    }

    func testUncertainSpeciesNeverGreen() {
        useProvenTables()
        let low = RuleCheck.evaluate(species: .pike, confidence: "low", alternatives: [], region: .by,
                                     date: day(15, 11), length: .measured(64), calendar: calendar)
        XCTAssertEqual(low.verdict, .confirmSpecies)
        // Chub is free in Bavaria, ide has a closed season in March: until confirmed, the stricter ide rule applies.
        let chub = RuleCheck.evaluate(species: .chub, confidence: "medium", alternatives: [.ide], region: .by,
                                      date: day(15, 3), length: .measured(35), calendar: calendar)
        XCTAssertEqual(chub.verdict, .closedSeason)
        XCTAssertEqual(chub.lookalike, .ide)
        // Confirmed chub: the look-alike no longer counts.
        let chubConfirmed = RuleCheck.evaluate(species: .chub, confidence: "confirmed", alternatives: [.ide], region: .by,
                                               date: day(15, 3), length: .measured(35), calendar: calendar)
        XCTAssertNil(chubConfirmed.lookalike)
        XCTAssertNotEqual(chubConfirmed.verdict, .closedSeason)
        // Even a well visible species needs confirmation before green.
        let high = RuleCheck.evaluate(species: .burbot, confidence: "high", alternatives: [], region: .by,
                                      date: day(15, 3), length: .measured(60), calendar: calendar)
        XCTAssertEqual(high.verdict, .confirmSpecies)
        let confirmed = RuleCheck.evaluate(species: .burbot, confidence: "confirmed", alternatives: [.catfish], region: .by,
                                           date: day(15, 3), length: .measured(60), calendar: calendar)
        XCTAssertEqual(confirmed.verdict, .legal)
        // A red verdict stays red.
        let closed = RuleCheck.evaluate(species: .pike, confidence: "low", alternatives: [], region: .by,
                                        date: day(1, 3), length: .measured(64), calendar: calendar)
        XCTAssertEqual(closed.verdict, .closedSeason)
        XCTAssertTrue(Verdict.closedSeason.suggestsRelease)
        XCTAssertFalse(Verdict.legal.suggestsRelease)
        XCTAssertFalse(Verdict.confirmSpecies.isGreen)
    }

    func testClubRuleStricterWins() {
        useProvenTables()
        var club = ClubRule()
        club.minSizeCm = 60
        // State says legal (min 50), club says 60: undersized by club rule.
        let outcome = RuleCheck.evaluate(species: .pike, region: .by, date: day(15, 11), length: .measured(55),
                                         club: club, calendar: calendar)
        XCTAssertEqual(outcome.verdict, .undersized)
        XCTAssertEqual(outcome.areaNote, "club.applied")
        // A looser club rule never makes the state rule weaker.
        club.minSizeCm = 30
        XCTAssertEqual(RuleCheck.evaluate(species: .pike, region: .by, date: day(15, 11), length: .measured(45),
                                          club: club, calendar: calendar).verdict, .undersized)
        // Club closed season across the year end.
        var season = ClubRule()
        season.fromDay = 1; season.fromMonth = 12; season.toDay = 31; season.toMonth = 1
        XCTAssertEqual(RuleCheck.evaluate(species: .burbot, region: .by, date: day(10, 1), length: .measured(60),
                                          club: season, calendar: calendar).verdict, .closedSeason)
        XCTAssertEqual(RuleCheck.evaluate(species: .burbot, region: .by, date: day(10, 3), length: .measured(60),
                                          club: season, calendar: calendar).verdict, .legal)
        XCTAssertTrue(ClubRule().isEmpty)
    }

    func testUpcomingSeasonEvents() {
        useProvenTables()
        let events = RuleCheck.upcomingSeasonEvents(targets: [.pike], region: .by, after: day(1, 1, 2027), calendar: calendar)
        XCTAssertEqual(events.count, 2)
        XCTAssertTrue(events[0].starts)
        XCTAssertEqual(calendar.component(.month, from: events[0].date), 2)
        XCTAssertEqual(calendar.component(.day, from: events[0].date), 15)
        XCTAssertFalse(events[1].starts)
        XCTAssertEqual(calendar.component(.month, from: events[1].date), 5)
        XCTAssertEqual(calendar.component(.day, from: events[1].date), 1)
        XCTAssertTrue(RuleCheck.upcomingSeasonEvents(targets: [.pike], region: .sh, after: day(1, 1), calendar: calendar).isEmpty)
        XCTAssertTrue(RuleCheck.upcomingSeasonEvents(targets: [.perch], region: .by, after: day(1, 1), calendar: calendar).isEmpty)
    }

    /// Wer am ersten freien Tag vor 8 Uhr die App öffnet, behält die Erinnerung für diesen Morgen.
    func testReopeningReminderSurvivesAnEarlyStart() throws {
        useProvenTables()
        let early = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 5, day: 1, hour: 7)))
        let morning = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 5, day: 1, hour: 8)))
        let before = RuleCheck.upcomingSeasonEvents(targets: [.pike], region: .by, after: early, calendar: calendar).filter { !$0.starts }
        XCTAssertEqual(before.map(\.date), [morning])
        let later = RuleCheck.upcomingSeasonEvents(targets: [.pike], region: .by, after: day(1, 5, 2027), calendar: calendar).filter { !$0.starts }
        XCTAssertFalse(later.contains { $0.date <= day(1, 5, 2027) })
    }

    func testLeapDayIsNotMarchFirst() {
        XCTAssertNotEqual(MonthDay(29, 2).text, MonthDay(1, 3).text)
    }

    // MARK: Profil

    func testProfileContextAndBaitOrder() {
        let answers = OnboardingAnswers(values: ["state": "by", "targets": "pike,zander", "baits": "softbait,wobbler"])
        let profile = AnglerProfile(answers: answers)
        XCTAssertEqual(profile.region, .by)
        XCTAssertEqual(profile.targets, [.pike, .zander])
        XCTAssertEqual(Array(profile.orderedBaits.prefix(2)), [Bait.softbait, Bait.wobbler])
        XCTAssertEqual(profile.orderedBaits.count, Bait.allCases.count)
        let context = profile.context()
        XCTAssertTrue(context["state"]?.contains("Germany") ?? false)
        XCTAssertEqual(context["targets"], "pike, zander")
        XCTAssertNil(context["minSize"])
        var back = OnboardingAnswers()
        profile.apply(to: &back)
        XCTAssertEqual(AnglerProfile(answers: back), profile)
        XCTAssertTrue(FishingRegion.by.hasTable)
        XCTAssertFalse(FishingRegion.sh.hasTable)
    }

    // MARK: Fangbuch

    @MainActor
    func testRecordsBaitsAndExport() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let base = try demo()
        func add(_ species: FishSpecies, _ length: Double, _ bait: Bait, _ water: String, released: Bool, daysAgo: Int = 0) -> Catch {
            let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now)!
            let item = Catch(analysis: base, species: species, name: species.title, region: .by, lengthCm: length,
                             measured: true, bait: bait, water: water, released: released, photo: nil, date: date)
            context.insert(item)
            return item
        }
        let catches = [
            add(.pike, 64, .softbait, "Ammersee", released: true),
            add(.pike, 78, .wobbler, "Ammersee", released: false, daysAgo: 1),
            add(.perch, 31, .softbait, "Isar", released: true, daysAgo: 1),
            add(.perch, 27, .softbait, "isar", released: true, daysAgo: 3)
        ]
        let pike = FishSpecies.pike.title
        let records = CatchInsights.records(catches)
        XCTAssertEqual(records.count, 2)
        XCTAssertEqual(records.first { $0.name == pike }?.longestCm, 78)
        XCTAssertTrue(CatchInsights.isNewRecord(species: pike, lengthCm: 80, among: catches))
        XCTAssertFalse(CatchInsights.isNewRecord(species: pike, lengthCm: 70, among: catches))
        XCTAssertFalse(CatchInsights.isNewRecord(species: FishSpecies.zander.title, lengthCm: 50, among: catches))
        let baits = CatchInsights.baitStats(catches)
        XCTAssertEqual(baits.first?.bait, .softbait)
        XCTAssertEqual(baits.first?.count, 3)
        XCTAssertEqual(CatchInsights.bestBait(for: FishSpecies.perch.title, in: catches), .softbait)
        XCTAssertEqual(CatchInsights.waters(catches).count, 2)
        // Reiter „Gewässer“: gleiche Gruppen wie `waters` (Groß/Klein egal), zuletzt beangeltes zuerst.
        let waterStats = CatchInsights.waterStats(catches)
        XCTAssertEqual(waterStats.map(\.name), ["Ammersee", "Isar"])
        XCTAssertEqual(waterStats.map(\.count), [2, 2])
        XCTAssertEqual(waterStats.map(\.speciesCount), [1, 1])
        XCTAssertEqual(waterStats.last?.bestBait, .softbait)
        // Menü nach Leitbild: alte Kennungen der Bildschirmfotos landen im Bereich „Ich“.
        XCTAssertEqual(ScreenshotSupport.tabID(for: "log"), "me")
        XCTAssertEqual(ScreenshotSupport.tabID(for: "water"), "today")
        XCTAssertEqual(ScreenshotSupport.tabID(for: "bite"), "bite")
        XCTAssertEqual(CatchInsights.fishingDays(catches), 3)
        XCTAssertEqual(CatchInsights.releaseShare(catches), 0.75, accuracy: 0.001)
        let year = Calendar.current.component(.year, from: .now)
        let list = CatchInsights.seasonList(catches.filter { Calendar.current.component(.year, from: $0.date) == year }, year: year)
        XCTAssertTrue(list.contains("Ammersee"))
        XCTAssertEqual(SeasonGoals.goals(catches).first?.done, true)
    }

    /// Fester Testfall Messlatte Nr. 37: ein unbestätigter Fang mit geschätzter Länge erscheint in keiner
    /// Folgeansicht als sicher, und alle Auswertungen zählen dieselbe Grundmenge.
    @MainActor
    func testUncertainCatchNeverLooksSureDownstream() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let base = try demo()
        let sure = Catch(analysis: base, species: .pike, region: .by, lengthCm: 60, measured: true, bait: .softbait,
                         water: "Ammersee", released: true, photo: nil)
        let unsure = Catch(analysis: base, region: .by, lengthCm: 70, measured: false, bait: .softbait,
                           water: "Ammersee", released: false, photo: nil)
        [sure, unsure].forEach { container.mainContext.insert($0) }
        let catches = [sure, unsure]
        XCTAssertFalse(unsure.speciesConfirmed)
        XCTAssertFalse(unsure.countsAsRecord)
        XCTAssertNotEqual(unsure.verdict, .legal)
        // Liste und Teilen: Art markiert, Länge mit "ca."
        XCTAssertEqual(unsure.displaySpecies, T("species.unconfirmed", unsure.speciesName))
        XCTAssertEqual(unsure.displayLength, T("length.approx", CatchInsights.cm(70)))
        XCTAssertTrue(unsure.shareText.contains(T("species.unconfirmed", unsure.speciesName)))
        XCTAssertTrue(unsure.shareText.contains(T("length.approx", CatchInsights.cm(70))))
        // Rekorde: eigene Gruppe ohne Rekordlänge, der geschätzte 70er schlägt den gemessenen 60er nicht
        let records = CatchInsights.records(catches)
        XCTAssertEqual(records.map(\.count).reduce(0, +), catches.count, "gleiche Grundmenge")
        let group = records.first { $0.key == CatchInsights.unconfirmedKey }
        XCTAssertEqual(group?.count, 1)
        XCTAssertEqual(group?.longestCm, 0)
        XCTAssertEqual(group?.longestMeasured, false)
        XCTAssertEqual(group?.estimatedCm, 70, "geschätzt steht als „etwa“ daneben, ohne Rekord")
        XCTAssertEqual(records.first { $0.key == CatchInsights.speciesKey(FishSpecies.pike.title) }?.longestCm, 60)
        XCTAssertTrue(CatchInsights.isNewRecord(species: FishSpecies.pike.title, lengthCm: 65, among: catches))
        XCTAssertEqual(CatchInsights.baitStats(catches).first?.count, 2)
        XCTAssertEqual(CatchInsights.baitStats(catches).first?.averageCm, 60)
        // Jahresliste: unbestätigt als eigene Zeile, geschätzte Länge mit "ca."
        let year = Calendar.current.component(.year, from: .now)
        let list = CatchInsights.seasonList(catches, year: year)
        XCTAssertTrue(list.contains(T("species.unconfirmed.group")))
        XCTAssertTrue(list.contains(T("length.approx", CatchInsights.cm(70))))
    }

    @MainActor
    func testVerdictStoredAndRefreshed() throws {
        useProvenTables()
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let date = day(15, 11)
        let unconfirmed = Catch(analysis: analysis, region: .by, lengthCm: 60, measured: true, bait: .worm, water: "",
                                released: true, photo: nil, date: date)
        XCTAssertEqual(unconfirmed.verdict, .confirmSpecies)
        let item = Catch(analysis: analysis, species: .pike, region: .by, lengthCm: 45, measured: true, bait: .worm, water: "",
                         released: true, photo: nil, date: date)
        container.mainContext.insert(item)
        XCTAssertEqual(item.fishSpecies, .pike)
        XCTAssertEqual(item.minSizeCm, 50)
        XCTAssertEqual(item.verdict, .undersized)
        item.lengthCm = 60
        item.refreshVerdict()
        XCTAssertEqual(item.verdict, .legal)
        item.fishSpecies = .sturgeon
        item.refreshVerdict()
        XCTAssertEqual(item.verdict, .protected)
        XCTAssertEqual(item.species, FishSpecies.sturgeon.title)
    }

    @MainActor
    func testBiteTimes() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let base = try demo()
        let hours = [6, 7, 19, 23]
        let catches = hours.map { hour in
            Catch(analysis: base, species: .pike, region: .by, lengthCm: 60, measured: true, bait: .worm, water: "",
                  released: true, photo: nil, date: calendar.date(from: DateComponents(year: 2026, month: 6, day: 1, hour: hour))!)
        }
        catches.forEach { container.mainContext.insert($0) }
        let times = CatchInsights.biteTimes(catches, calendar: calendar)
        XCTAssertEqual(times.first { $0.part == .morning }?.count, 2)
        XCTAssertEqual(times.first { $0.part == .evening }?.count, 1)
        XCTAssertEqual(times.first { $0.part == .night }?.count, 1)
        XCTAssertEqual(CatchInsights.biteMonths(catches, calendar: calendar)[5], 4)
    }

    func testMoonPhase() {
        // Vollmond 25.01.2024 17:54 UTC, Neumond 11.01.2024 11:57 UTC
        XCTAssertEqual(CatchInsights.MoonPhase.of(Date(timeIntervalSince1970: 1_706_205_240)), .full)
        XCTAssertEqual(CatchInsights.MoonPhase.of(Date(timeIntervalSince1970: 1_704_974_220)), .new)
        XCTAssertEqual(CatchInsights.MoonPhase.of(Date(timeIntervalSince1970: 1_704_974_220 + 7 * 86_400)), .waxing)
        XCTAssertEqual(CatchInsights.MoonPhase.of(Date(timeIntervalSince1970: 1_706_205_240 + 7 * 86_400)), .waning)
    }

    func testWeatherHelpers() {
        XCTAssertEqual(CatchWeather.legalURL.host, "weatherkit.apple.com")
        XCTAssertEqual(CatchWeather.Sky.from(symbolName: "cloud.bolt.rain"), .storm)
        XCTAssertEqual(CatchWeather.Sky.from(symbolName: "cloud.drizzle"), .rain)
        XCTAssertEqual(CatchWeather.Sky.from(symbolName: "sun.max"), .clear)
        XCTAssertEqual(CatchWeather.Sky.from(symbolName: "cloud"), .cloudy)
        XCTAssertEqual(CatchWeather.PressureBand.of(1002), .low)
        XCTAssertEqual(CatchWeather.PressureBand.of(1015), .normal)
        XCTAssertEqual(CatchWeather.PressureBand.of(1030), .high)
        let rounded = CatchWeather.rounded(CLLocationCoordinate2D(latitude: 48.137_154, longitude: 11.576_124))
        XCTAssertEqual(rounded.latitude, 48.14, accuracy: 0.0001)
        XCTAssertEqual(rounded.longitude, 11.58, accuracy: 0.0001)
    }

    @MainActor
    func testWeatherStoredOnCatch() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let item = Catch(analysis: try demo(), species: .pike, region: .by, lengthCm: 60, measured: true, bait: .worm,
                         water: "", released: true, photo: nil)
        container.mainContext.insert(item)
        XCTAssertFalse(item.hasWeather)
        item.apply(.init(temperatureC: 12.34, pressureHPa: 1016.6, sky: .cloudy, trend: .falling),
                   coordinate: CLLocationCoordinate2D(latitude: 48.14, longitude: 11.58))
        XCTAssertTrue(item.hasWeather)
        XCTAssertTrue(item.shareText.contains("60"))
        XCTAssertFalse(item.shareText.contains("48.14"), "Koordinaten werden nie geteilt")
        XCTAssertEqual(item.weatherTempC, 12.3)
        XCTAssertEqual(item.pressureHPa, 1017)
        XCTAssertEqual(item.pressureTrend, .falling)
        XCTAssertEqual(CatchInsights.bitePressure([item]).first { $0.band == .normal }?.count, 1)
    }

    @MainActor
    func testEstimateNeedsConfirmationBeforeCountingAsMeasured() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let estimated = Catch(analysis: try demo(), species: .pike, region: .by, lengthCm: 48, measured: false,
                              bait: .worm, water: "", released: true, photo: nil)
        container.mainContext.insert(estimated)
        // Plus oder Minus ändert eine Schätzung nicht still in einen Messwert.
        XCTAssertFalse(estimated.changeLength(to: 52))
        XCTAssertEqual(estimated.lengthCm, 48)
        XCTAssertFalse(estimated.measured)
        XCTAssertFalse(estimated.countsAsRecord)
        // Erst nach der Bestätigung zählt sie als gemessen.
        estimated.confirmMeasured(52)
        XCTAssertTrue(estimated.measured)
        XCTAssertEqual(estimated.lengthCm, 52)
        XCTAssertTrue(estimated.countsAsRecord)
        // Ein Messwert lässt sich danach ohne Rückfrage ändern.
        XCTAssertTrue(estimated.changeLength(to: 53))
        XCTAssertEqual(estimated.lengthCm, 53)
    }

    func testCalendarShowsAreaSeasonForEel() {
        // Aal in Bayern: Schonzeit 1.10.–31.12. nur in bestimmten Gewässern, also „je nach Gewässer“, nicht „offen“.
        XCTAssertEqual(SeasonCalendarView.status(species: .eel, region: .by, now: day(30, 11), calendar: calendar), .checkArea)
        XCTAssertEqual(SeasonCalendarView.status(species: .pike, region: .by, now: day(1, 3), calendar: calendar), .closedSeason)
        XCTAssertNotEqual(SeasonCalendarView.status(species: .eel, region: .by, now: day(1, 7), calendar: calendar), .checkArea)
    }

    /// Startseite „Heute“ (Entwurf Start-A1): Schonzeit-Hinweis nur aus der geprüften Tabelle.
    func testSeasonTodayHint() {
        let closed = SeasonToday.closed(targets: [.pike, .zander, .brown_trout, .carp], region: .by, now: day(1, 3), calendar: calendar)
        XCTAssertEqual(Set(closed), [.pike, .brown_trout, .zander]) // Bayern: Zander wie Hecht 15.2.–30.4.
        XCTAssertEqual(SeasonToday.closed(targets: [.pike], region: .by, now: day(1, 7), calendar: calendar), [])
        XCTAssertEqual(SeasonToday.closed(targets: [.pike], region: .other, now: day(1, 3), calendar: calendar), [])
        let all = SeasonToday.closed(targets: [], region: .by, now: day(1, 3), calendar: calendar)
        XCTAssertTrue(all.contains(.pike))
        XCTAssertFalse(all.contains(.carp))
        // Aal ist nur in bestimmten Gewässern geschont: nicht als „geschont“ melden.
        XCTAssertFalse(SeasonToday.closed(targets: [.eel], region: .by, now: day(30, 11), calendar: calendar).contains(.eel))
    }

    /// Fangbuch-Suche (Entwurf Fangbuch-A1).
    func testLogSearch() throws {
        let a = Catch(analysis: try demo().cleaned, species: .pike, region: .by, lengthCm: 60, measured: true, bait: .softbait,
                      water: "Ammersee", released: true, photo: nil)
        let b = Catch(analysis: try demo().cleaned, species: .perch, region: .by, lengthCm: 25, measured: true, bait: .spinner,
                      water: "Alte Isar", released: false, photo: nil)
        XCTAssertEqual(CatchInsights.search([a, b], for: "  ").count, 2)
        XCTAssertEqual(CatchInsights.search([a, b], for: "ammer").map(\.water), ["Ammersee"])
        XCTAssertEqual(CatchInsights.search([a, b], for: "ISAR").map(\.water), ["Alte Isar"])
        XCTAssertEqual(CatchInsights.search([a, b], for: FishSpecies.perch.title).map(\.water), ["Alte Isar"])
        XCTAssertTrue(CatchInsights.search([a, b], for: "Zzz").isEmpty)
    }

    func testLengthText() {
        XCTAssertTrue(CatchInsights.cm(64).hasPrefix("64"))
        XCTAssertNil(CatchInsights.weight(0))
        XCTAssertNotNil(CatchInsights.weight(1900))
    }

    // MARK: Grundstil v3 (Chartreuse und Tusche): reine Logik der Markenzeichen

    /// Schonzeit-Band: Lage der Tage und Abschnitte in Monaten, auch über den Jahreswechsel.
    func testSeasonBandSegments() {
        XCTAssertEqual(SeasonBandMath.start(MonthDay(1, 1)), 0, accuracy: 0.0001)
        XCTAssertEqual(SeasonBandMath.end(MonthDay(31, 12)), 12, accuracy: 0.0001)
        XCTAssertEqual(SeasonBandMath.start(MonthDay(15, 2)), 1.5, accuracy: 0.0001)
        XCTAssertEqual(SeasonBandMath.end(MonthDay(30, 4)), 4, accuracy: 0.0001)
        // 29. Februar bleibt im Februar.
        XCTAssertLessThanOrEqual(SeasonBandMath.end(MonthDay(29, 2)), 2.0001)

        let pike = SeasonBandMath.segments([.range(MonthDay(15, 2), MonthDay(30, 4))])
        XCTAssertEqual(pike.count, 1)
        XCTAssertEqual(pike[0].lowerBound, 1.5, accuracy: 0.0001)
        XCTAssertEqual(pike[0].upperBound, 4, accuracy: 0.0001)
        XCTAssertEqual(SeasonBandMath.months(pike), [2, 3, 4])

        // Bachforelle Bayern: 1.10. bis 15.3. = zwei Abschnitte.
        let trout = SeasonBandMath.segments([.range(MonthDay(1, 10), MonthDay(15, 3))])
        XCTAssertEqual(trout.count, 2)
        XCTAssertEqual(trout[0].lowerBound, 0, accuracy: 0.0001)
        XCTAssertEqual(trout[1].lowerBound, 9, accuracy: 0.0001)
        XCTAssertEqual(trout[1].upperBound, 12, accuracy: 0.0001)
        XCTAssertEqual(SeasonBandMath.months(trout), [1, 2, 3, 10, 11, 12])

        // Ganzjährig = ganzes Band; nur für bestimmte Gewässer zählt nur auf Wunsch.
        XCTAssertEqual(SeasonBandMath.segments([.allYear()]), [0...12])
        XCTAssertTrue(SeasonBandMath.segments([.allYear(area: "area.by.erw")]).isEmpty)
        XCTAssertEqual(SeasonBandMath.segments([.allYear(area: "area.by.erw")], includeAreas: true), [0...12])
        XCTAssertTrue(SeasonBandMath.segments([]).isEmpty)

        // Überlappende Abschnitte werden zusammengefasst.
        XCTAssertEqual(SeasonBandMath.merged([3...5, 0...1, 4...6]), [0...1, 3...6])
        XCTAssertEqual(SeasonBandMath.months([0...1, 3...6]), [1, 4, 5, 6])
        XCTAssertEqual(SeasonBandMath.monthInitials.count, 12)
    }

    /// Schonzeit-Tabelle in der Beißzeit: Zielfische zuerst, sonst Arten mit Schonzeit.
    @MainActor
    func testSeasonBandTableSpecies() {
        let table = RulesTables.table(for: .by, now: day(1, 3))
        XCTAssertEqual(SeasonBandTable.species(table: table, targets: [.pike, .other]), [.pike])
        let fallback = SeasonBandTable.species(table: table, targets: [], limit: 3)
        XCTAssertEqual(fallback.count, min(3, table?.rules.values.filter { !$0.seasons.isEmpty }.count ?? 0))
        XCTAssertTrue(SeasonBandTable.species(table: nil, targets: [.pike]).isEmpty)
    }

    /// Strichliste: Bündel zu je fünf, gekappt.
    @MainActor
    func testTallyGroups() {
        XCTAssertEqual(TallyMarks.groups(0), [])
        XCTAssertEqual(TallyMarks.groups(3), [3])
        XCTAssertEqual(TallyMarks.groups(5), [5])
        XCTAssertEqual(TallyMarks.groups(13), [5, 5, 3])
        XCTAssertEqual(TallyMarks.groups(100, maxGroups: 2), [5, 5])
        XCTAssertEqual(TallyMarks.groups(-1), [])
    }

    /// Fangliste: Länge gemessen nur als Zahl, geschätzt mit „≈“, unbekannt „–“; Urteil nur, wenn nicht grün.
    func testCatchTableTexts() {
        XCTAssertEqual(CatchTable.cmText(lengthCm: 0, measured: true), "–")
        XCTAssertEqual(CatchTable.cmText(lengthCm: 64, measured: true), 64.0.whole)
        XCTAssertEqual(CatchTable.cmText(lengthCm: 64, measured: false), "≈\u{00A0}" + 64.0.whole)
        XCTAssertEqual(CatchTable.cmText(lengthCm: 31.4, measured: true), 31.4.oneDecimal, "Gemessenes steht genau da")
        XCTAssertEqual(LengthLabel(.unknown).text, T("length.none"))
        // Ein Urteil steht nur bei Fischen, die nach der Tabelle zurück mussten und trotzdem entnommen wurden.
        XCTAssertNil(CatchTable.note(.legal, released: false))
        XCTAssertNil(CatchTable.note(.notVerified, released: false))
        XCTAssertNil(CatchTable.note(.closedSeason, released: true))
        for verdict in Verdict.allCases where verdict.suggestsRelease {
            XCTAssertEqual(CatchTable.note(verdict, released: false), T("stamp.\(verdict.rawValue)"))
            XCTAssertNotEqual(T("stamp.\(verdict.rawValue)"), "stamp.\(verdict.rawValue)", "Text fehlt")
        }
    }

    /// Beißzeit je Stunde und die zwei besten Zeitfenster, die sich nicht überschneiden (auch über Mitternacht).
    func testBiteWindows() throws {
        var counts = Array(repeating: 0, count: 24)
        counts[19] = 5; counts[20] = 6; counts[21] = 4; counts[5] = 1; counts[6] = 3; counts[7] = 4
        let windows = CatchInsights.bestWindows(counts)
        XCTAssertEqual(windows.map(\.start), [19, 5])
        XCTAssertEqual(windows.map(\.count), [15, 8])
        XCTAssertEqual(windows[0].startLabel, "19")
        XCTAssertEqual(windows[0].endLabel, "22")
        XCTAssertTrue(CatchInsights.bestWindows(Array(repeating: 0, count: 24)).isEmpty)
        XCTAssertTrue(CatchInsights.bestWindows([1, 2, 3]).isEmpty)

        var night = Array(repeating: 0, count: 24)
        night[23] = 2; night[0] = 2; night[1] = 2
        let late = try XCTUnwrap(CatchInsights.bestWindows(night, limit: 1).first)
        XCTAssertEqual(late.start, 23)
        XCTAssertEqual(late.endLabel, "2")
        XCTAssertEqual(late.count, 6)

        let morning = Catch(analysis: try demo().cleaned, region: .by, lengthCm: 40, measured: true, bait: .worm,
                            water: "See", released: true, photo: nil,
                            date: calendar.date(from: DateComponents(year: 2026, month: 5, day: 3, hour: 6, minute: 40))!)
        XCTAssertEqual(CatchInsights.hourCounts([morning], calendar: calendar)[6], 1)
        XCTAssertEqual(CatchInsights.hourCounts([], calendar: calendar).count, 24)
    }

    /// Fangbuch-Seiten: Angeltage neueste zuerst, Monatsüberschrift nur beim ersten Tag eines Monats.
    func testLogPages() throws {
        func make(_ date: Date) throws -> Catch {
            Catch(analysis: try demo().cleaned, region: .by, lengthCm: 40, measured: true, bait: .worm,
                  water: "See", released: true, photo: nil, date: date)
        }
        let items = [try make(day(3, 4, 2027)), try make(day(17, 4, 2027)), try make(day(17, 4, 2027).addingTimeInterval(3600)),
                     try make(day(13, 12))]
        let days = LogPage.days(items, calendar: calendar)
        XCTAssertEqual(days.count, 3)
        XCTAssertEqual(days.map(\.startsMonth), [true, false, true])
        XCTAssertEqual(days[0].items.count, 2)
        XCTAssertGreaterThan(days[0].items[0].date, days[0].items[1].date)
        XCTAssertTrue(LogPage.days([], calendar: calendar).isEmpty)
    }

    /// Gewässer-Zeile: „5 Arten, meist Gummifisch“, ohne besten Köder nur die Arten.
    func testWaterDetail() {
        let with = WaterStat(id: "a", name: "A", count: 3, speciesCount: 2, bestBait: .softbait, lastDate: .now)
        let without = WaterStat(id: "b", name: "B", count: 1, speciesCount: 1, bestBait: nil, lastDate: .now)
        XCTAssertEqual(WaterStat.detail(with), T("waters.row.sub", 2, Bait.softbait.title))
        XCTAssertEqual(WaterStat.detail(without), T("waters.row.species", 1))
    }

    /// Befund 2c: Einzahl/Mehrzahl (`Plural`) und Artnamen in der gewählten Sprache.
    @MainActor
    func testPluralsAndSpeciesLanguage() throws {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        defaults.set("de", forKey: FangLanguage.key)
        XCTAssertEqual(T("records.bait.count", 1), "1 Fang")
        XCTAssertEqual(T("records.bait.count", 3), "3 Fänge")
        XCTAssertEqual(T("me.count.unit", 1), "Fang")
        XCTAssertEqual(T("me.count.unit", 12), "Fänge")
        XCTAssertEqual(T("free.left", 1), "Noch 1 Foto gratis")
        XCTAssertEqual(T("free.left", 2), "Noch 2 Fotos gratis")
        XCTAssertEqual(T("pay.trial", 7), "7 Tage gratis testen")
        defaults.set("fr", forKey: FangLanguage.key)
        XCTAssertEqual(T("free.left", 1), "Encore 1 photo gratuite")
        XCTAssertEqual(T("free.left", 2), "Encore 2 photos gratuites")
        defaults.set("pl", forKey: FangLanguage.key)
        XCTAssertEqual(T("me.count.unit", 1), "połów")
        XCTAssertEqual(T("me.count.unit", 3), "połowy")
        XCTAssertEqual(T("me.count.unit", 5), "połowów")
        defaults.set("en", forKey: FangLanguage.key)
        XCTAssertEqual(T("today.all", 12), "All 12 catches")
        // Gespeicherter deutscher Name, angezeigt in der gewählten Sprache.
        let item = Catch(analysis: try demo(), species: .pike, name: "Hecht", region: .by, lengthCm: 60, measured: true,
                         bait: .worm, water: "", released: true, photo: nil)
        XCTAssertEqual(item.speciesName, FishSpecies.pike.title)
        XCTAssertEqual(item.displaySpecies, FishSpecies.pike.title)
        XCTAssertNotEqual(FishSpecies.pike.title, "Hecht")
    }

    /// Eine `.stringsdict` überstimmt gleichnamige Schlüssel in `.strings` unbemerkt. Keiner darf in beiden stehen, und zu jeder
    /// Einzahl gehören die übrigen Formen mit denselben Platzhaltern.
    func testNoKeyLivesInBothTables() throws {
        for code in FangLanguage.codes {
            let folder = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
            let strings = try XCTUnwrap(NSDictionary(contentsOfFile: folder + "/Localizable.strings") as? [String: String], code)
            let plurals = NSDictionary(contentsOfFile: folder + "/Localizable.stringsdict") ?? [:]
            let both = Set(strings.keys).intersection(plurals.allKeys.compactMap { $0 as? String })
            XCTAssertEqual(both, [], code)
            let single = strings.keys.filter { $0.hasSuffix(".one") && $0 != "cap.hint.one" }.map { String($0.dropLast(4)) }
            XCTAssertGreaterThanOrEqual(single.count, 12, code)
            for key in single {
                let count = strings[key]?.components(separatedBy: "%").count
                XCTAssertNotNil(count, code + " " + key)
                XCTAssertEqual(strings[key + ".one"]?.components(separatedBy: "%").count, count, code + " " + key)
                XCTAssertEqual(strings[key + ".few"]?.components(separatedBy: "%").count, count, code + " " + key)
            }
        }
    }

    func testPluralForms() {
        XCTAssertEqual([1, 2, 5, 12, 22, 25].map { Plural.suffix($0, language: "pl") }, [".one", ".few", "", "", ".few", ""])
        XCTAssertEqual([0, 1, 2].map { Plural.suffix($0, language: "fr") }, [".one", ".one", ""])
        XCTAssertEqual([0, 1, 2].map { Plural.suffix($0, language: "de") }, ["", ".one", ""])
    }

    /// Die Zahl darf an jeder Stelle stehen, und zwei Zahlen in einem Satz beugen sich getrennt.
    func testPluralsInsideSentences() {
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        defaults.set("de", forKey: FangLanguage.key)
        XCTAssertTrue(T("bite.clock.a11y", "5", "8", 1).hasSuffix("1 Fang."))
        let basis = T("bite.basis", 5, T("bite.basis.weather", 1))
        XCTAssertTrue(basis.contains("deinen 5 eigenen Fängen"), basis)
        XCTAssertTrue(basis.contains("1 Fang mit Wetter"), basis)
        XCTAssertEqual(T("export.line", "Hecht", T("export.caught", 2), T("export.kept", 1), "64 cm"),
                       "Hecht: 2 Stück, davon 1 entnommen (64 cm)")
        defaults.set("es", forKey: FangLanguage.key)
        XCTAssertEqual(T("export.line", "Lucio", T("export.caught", 2), T("export.kept", 1), "64 cm"),
                       "Lucio: 2 capturados, 1 conservado (64 cm)")
    }

    /// Tageslinie: 6:00 liegt bei einem Viertel, 18:30 kurz hinter drei Vierteln.
    @MainActor
    func testDayLinePosition() {
        XCTAssertEqual(DayLine.position(calendar.date(from: DateComponents(year: 2026, month: 5, day: 3, hour: 6))!, calendar: calendar), 0.25, accuracy: 0.0001)
        XCTAssertEqual(DayLine.position(calendar.date(from: DateComponents(year: 2026, month: 5, day: 3, hour: 18, minute: 30))!, calendar: calendar), 1110.0 / 1440, accuracy: 0.0001)
    }

    /// Fang-Ergebnis: Nachmessen ist nur bei „knapp“ und „Länge unklar“ der Hauptknopf.
    @MainActor
    func testMeasureIsPrimaryOnlyWhenUnclear() {
        XCTAssertTrue(CatchResultView.asksForMeasure(.measure))
        XCTAssertTrue(CatchResultView.asksForMeasure(.borderline))
        XCTAssertFalse(CatchResultView.asksForMeasure(.legal))
        XCTAssertFalse(CatchResultView.asksForMeasure(.undersized))
    }

    /// Gewässer-Seite: bester Köder je Art erst ab zwei Fängen, Mittelpunkt nur aus Fängen mit Ort.
    func testWaterGuide() throws {
        func make(_ species: FishSpecies, _ bait: Bait, lat: Double? = nil) throws -> Catch {
            let item = Catch(analysis: try demo().cleaned, species: species, region: .by, lengthCm: 30, measured: true, bait: bait,
                             water: "See", released: true, photo: nil)
            item.latitude = lat
            item.longitude = lat.map { $0 + 1 }
            return item
        }
        let items = [try make(.perch, .spinner, lat: 48), try make(.perch, .spinner, lat: 50), try make(.perch, .worm),
                     try make(.pike, .softbait)]
        let baits = WaterGuide.baits(items)
        XCTAssertEqual(baits.count, 1)
        XCTAssertEqual(baits.first?.bait, .spinner)
        XCTAssertEqual(baits.first?.count, 2)
        let center = try XCTUnwrap(WaterGuide.center(items))
        XCTAssertEqual(center.latitude, 49, accuracy: 0.0001)
        XCTAssertEqual(center.longitude, 50, accuracy: 0.0001)
        XCTAssertNil(WaterGuide.center([try make(.pike, .worm)]))
    }
}
