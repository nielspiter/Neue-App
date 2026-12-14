import XCTest
import CoreLocation
import SwiftData
import PhotoCore
@testable import Fangbuch

final class FangbuchTests: XCTestCase {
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

    func testBavariaPike() {
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(64)), .legal)
        XCTAssertEqual(verdict(.pike, .by, day(1, 3), .measured(64)), .closedSeason)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(42)), .undersized)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .measured(50.5)), .borderline)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .estimated(low: 47, mid: 52, high: 57)), .borderline)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .estimated(low: 40, mid: 45, high: 49)), .undersized)
        // An estimate above the minimum size is never green.
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .estimated(low: 60, mid: 64, high: 68)), .measure)
        XCTAssertEqual(verdict(.pike, .by, day(15, 11), .unknown), .measure)
    }

    func testYearWrapAndProtected() {
        XCTAssertEqual(verdict(.brown_trout, .by, day(1, 1), .measured(40)), .closedSeason)
        XCTAssertEqual(verdict(.brown_trout, .by, day(1, 6), .measured(40)), .legal)
        XCTAssertEqual(verdict(.sturgeon, .by, day(1, 6), .measured(100)), .protected)
        XCTAssertEqual(verdict(.perch, .by, day(1, 6), .unknown), .legal)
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

    func testNorthRhineWestphalia() {
        XCTAssertEqual(verdict(.zander, .nw, day(15, 4), .measured(60)), .closedSeason)
        XCTAssertEqual(verdict(.zander, .nw, day(15, 6), .measured(41)), .legal)
        XCTAssertEqual(verdict(.burbot, .nw, day(15, 6), .measured(41)), .protected)
        // Unlisted species have no rule in NRW.
        XCTAssertEqual(verdict(.perch, .nw, day(15, 6), .unknown), .legal)
        // Eel closed season only in the main Rhine: ask to check the water.
        let eel = RuleCheck.evaluate(species: .eel, region: .nw, date: day(15, 10), length: .measured(60), calendar: calendar)
        XCTAssertEqual(eel.verdict, .checkArea)
        XCTAssertEqual(eel.areaNote, "area.nw.rhine")
        XCTAssertEqual(verdict(.eel, .nw, day(15, 6), .measured(60)), .legal)
    }

    func testLowerSaxony() {
        XCTAssertEqual(verdict(.pike, .ni, day(1, 2), .measured(60)), .closedSeason)
        XCTAssertEqual(verdict(.pike, .ni, day(16, 4), .measured(42)), .legal)
        XCTAssertEqual(verdict(.zander, .ni, day(15, 6), .measured(34)), .undersized)
        XCTAssertEqual(verdict(.asp, .ni, day(15, 6), .measured(60)), .protected)
        // Eel 30 cm: undersized by the general 35 cm, but 28 cm applies in coastal districts.
        XCTAssertEqual(verdict(.eel, .ni, day(15, 6), .measured(30)), .checkArea)
        XCTAssertEqual(verdict(.brown_trout, .ni, day(1, 1), .measured(30)), .closedSeason)
        XCTAssertEqual(verdict(.perch, .ni, day(1, 1), .unknown), .legal)
        XCTAssertTrue(FishingRegion.ni.isVerified)
    }

    func testBadenWuerttemberg() {
        XCTAssertEqual(verdict(.pike, .bw, day(1, 3), .measured(60)), .closedSeason)
        // Main: pike closed from 1 February, elsewhere from 15 February.
        XCTAssertEqual(verdict(.pike, .bw, day(5, 2), .measured(60)), .checkArea)
        XCTAssertEqual(verdict(.pike, .bw, day(1, 7), .measured(60)), .legal)
        XCTAssertEqual(verdict(.brown_trout, .bw, day(1, 7), .measured(30)), .checkArea)
        XCTAssertEqual(verdict(.brown_trout, .bw, day(1, 7), .measured(40)), .legal)
        XCTAssertEqual(verdict(.whitefish, .bw, day(5, 1), .measured(40)), .closedSeason)
        XCTAssertEqual(verdict(.sea_trout, .bw, day(1, 7), .measured(60)), .protected)
    }

    func testHesseHarvestSlot() {
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(70)), .legal)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(95)), .oversized)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(89.5)), .borderline)
        XCTAssertEqual(verdict(.pike, .he, day(1, 7), .measured(45)), .undersized)
        XCTAssertEqual(verdict(.zander, .he, day(1, 7), .measured(80)), .legal)
        XCTAssertEqual(verdict(.burbot, .he, day(1, 7), .measured(40)), .protected)
        XCTAssertTrue(Verdict.oversized.suggestsRelease)
    }

    func testUncertainSpeciesNeverGreen() {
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
        let high = RuleCheck.evaluate(species: .roach, confidence: "high", alternatives: [], region: .by,
                                      date: day(15, 3), length: .measured(20), calendar: calendar)
        XCTAssertEqual(high.verdict, .confirmSpecies)
        let confirmed = RuleCheck.evaluate(species: .roach, confidence: "confirmed", alternatives: [.rudd], region: .by,
                                           date: day(15, 3), length: .measured(20), calendar: calendar)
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
        XCTAssertEqual(RuleCheck.evaluate(species: .perch, region: .by, date: day(10, 1), length: .measured(25),
                                          club: season, calendar: calendar).verdict, .closedSeason)
        XCTAssertEqual(RuleCheck.evaluate(species: .perch, region: .by, date: day(10, 3), length: .measured(25),
                                          club: season, calendar: calendar).verdict, .legal)
        XCTAssertTrue(ClubRule().isEmpty)
    }

    func testUpcomingSeasonEvents() {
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
        XCTAssertTrue(FishingRegion.by.isVerified)
        XCTAssertFalse(FishingRegion.sh.isVerified)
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
        XCTAssertEqual(unsure.displaySpecies, T("species.unconfirmed", unsure.species))
        XCTAssertEqual(unsure.displayLength, T("length.approx", CatchInsights.cm(70)))
        XCTAssertTrue(unsure.shareText.contains(T("species.unconfirmed", unsure.species)))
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
        XCTAssertEqual(SeasonToday.sentence([]), T("season.today.none"))
        XCTAssertEqual(SeasonToday.sentence([.pike]), T("season.today.one", FishSpecies.pike.title))
    }

    /// „Ich“ (Entwurf Profil-A1): Kopfzeile mit Fängen, Arten und erstem Fang.
    func testMeSummary() throws {
        XCTAssertEqual(ProfileScreen.summary([]), T("me.summary.empty"))
        let first = Catch(analysis: try demo().cleaned, region: .by, lengthCm: 40, measured: true, bait: .worm,
                          water: "See", released: true, photo: nil, date: day(3, 5))
        let second = Catch(analysis: try demo().cleaned, region: .by, lengthCm: 45, measured: true, bait: .worm,
                           water: "See", released: true, photo: nil, date: day(9, 6))
        let text = ProfileScreen.summary([second, first])
        XCTAssertTrue(text.hasPrefix("2"), text)
        XCTAssertTrue(text.contains(day(3, 5).formatted(.dateTime.month(.wide).year())), text)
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

    @MainActor
    func testBoardScale() {
        XCTAssertEqual(MeasureBoard.scaleMax(length: 64, range: 60...68, minSize: 50), 90)
        XCTAssertEqual(MeasureBoard.scaleMax(length: 10, range: nil, minSize: 0), 30)
    }
}
