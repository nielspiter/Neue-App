import XCTest
import SwiftData
import PhotoCore
@testable import Fangbuch

final class FangbuchTests: XCTestCase {
    private func demo() throws -> CatchAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCatch", withExtension: "json"))
        return try JSONDecoder().decode(CatchAnalysis.self, from: Data(contentsOf: url))
    }

    private func rules(min: Double, closed: String = "no", protected: Bool = false) -> CatchRules {
        CatchRules(region: "Bayern", minSizeCm: min, closedSeason: "", closedNow: closed, protected: protected, note: "")
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.species.commonName, "Hecht")
        XCTAssertEqual(analysis.rules.minSizeCm, 50)
        XCTAssertEqual(analysis.cleaned.lengthCm, 64)
    }

    func testCleanedOrdersLengths() throws {
        var analysis = try demo()
        analysis.lengthLowCm = 80
        analysis.lengthHighCm = 0
        analysis.weightG = -3
        analysis.features = ["a", "", "b", "c", "d", "e"]
        let cleaned = analysis.cleaned
        XCTAssertEqual(cleaned.lengthLowCm, 64)
        XCTAssertEqual(cleaned.lengthHighCm, 64)
        XCTAssertEqual(cleaned.weightG, 0)
        XCTAssertEqual(cleaned.features, ["a", "b", "c", "d"])
    }

    func testNoFishIsNotUsable() throws {
        var analysis = try demo()
        analysis.isFish = false
        XCTAssertFalse(analysis.isUsable)
        analysis.isFish = true
        analysis.species.commonName = "  "
        XCTAssertFalse(analysis.isUsable)
    }

    func testVerdicts() {
        XCTAssertEqual(Verdict.evaluate(length: 64, rules: rules(min: 50)), .legal)
        XCTAssertEqual(Verdict.evaluate(length: 42, rules: rules(min: 50)), .undersized)
        XCTAssertEqual(Verdict.evaluate(length: 50.5, rules: rules(min: 50)), .borderline)
        XCTAssertEqual(Verdict.evaluate(length: 52, range: 47...57, rules: rules(min: 50)), .borderline)
        XCTAssertEqual(Verdict.evaluate(length: 46, range: 43...49, rules: rules(min: 50)), .undersized)
        XCTAssertEqual(Verdict.evaluate(length: 64, rules: rules(min: 50, closed: "yes")), .closedSeason)
        XCTAssertEqual(Verdict.evaluate(length: 64, rules: rules(min: 50, protected: true)), .protected)
        XCTAssertEqual(Verdict.evaluate(length: 20, rules: rules(min: 0)), .noRule)
        XCTAssertTrue(Verdict.undersized.suggestsRelease)
        XCTAssertFalse(Verdict.legal.suggestsRelease)
    }

    func testProfileContextAndBaitOrder() {
        let answers = OnboardingAnswers(values: ["state": "by", "water": "lake,river", "method": "predator", "baits": "softbait,wobbler", "level": "beginner"])
        let profile = AnglerProfile(answers: answers)
        XCTAssertEqual(profile.region, .by)
        XCTAssertEqual(Array(profile.orderedBaits.prefix(2)), [Bait.softbait, Bait.wobbler])
        XCTAssertEqual(profile.orderedBaits.count, Bait.allCases.count)
        let date = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 3, day: 5))!
        let context = profile.context(now: date)
        XCTAssertEqual(context["date"], "2026-03-05")
        XCTAssertTrue(context["state"]?.contains("Bayern") ?? false)
        XCTAssertEqual(context["method"], "predator fishing")
        var back = OnboardingAnswers()
        profile.apply(to: &back)
        XCTAssertEqual(AnglerProfile(answers: back), profile)
    }

    @MainActor
    func testRecordsBaitsAndExport() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let base = try demo()
        func add(_ species: String, _ length: Double, _ bait: Bait, _ water: String, released: Bool, daysAgo: Int = 0) -> Catch {
            var analysis = base
            analysis.species.commonName = species
            let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now)!
            let item = Catch(analysis: analysis, lengthCm: length, measured: true, bait: bait, water: water, released: released, photo: nil, date: date)
            context.insert(item)
            return item
        }
        let catches = [
            add("Hecht", 64, .softbait, "Ammersee", released: true),
            add("Hecht", 78, .wobbler, "Ammersee", released: false, daysAgo: 1),
            add("Barsch", 31, .softbait, "Isar", released: true, daysAgo: 1),
            add("barsch", 27, .softbait, "isar", released: true, daysAgo: 3)
        ]
        let records = CatchInsights.records(catches)
        XCTAssertEqual(records.count, 2)
        XCTAssertEqual(records.first { $0.name == "Hecht" }?.longestCm, 78)
        XCTAssertTrue(CatchInsights.isNewRecord(species: "Hecht", lengthCm: 80, among: catches))
        XCTAssertFalse(CatchInsights.isNewRecord(species: "Hecht", lengthCm: 70, among: catches))
        XCTAssertFalse(CatchInsights.isNewRecord(species: "Zander", lengthCm: 50, among: catches))
        let baits = CatchInsights.baitStats(catches)
        XCTAssertEqual(baits.first?.bait, .softbait)
        XCTAssertEqual(baits.first?.count, 3)
        XCTAssertEqual(CatchInsights.bestBait(for: "Barsch", in: catches), .softbait)
        XCTAssertEqual(CatchInsights.waters(catches).count, 2)
        XCTAssertEqual(CatchInsights.fishingDays(catches), 3)
        XCTAssertEqual(CatchInsights.releaseShare(catches), 0.75, accuracy: 0.001)
        let year = Calendar.current.component(.year, from: .now)
        let list = CatchInsights.seasonList(catches.filter { Calendar.current.component(.year, from: $0.date) == year }, year: year)
        XCTAssertTrue(list.contains("Ammersee"))
        XCTAssertTrue(list.contains("Hecht"))
        XCTAssertEqual(SeasonGoals.goals(catches).first?.done, true)
    }

    @MainActor
    func testVerdictStoredAndRefreshed() throws {
        let container = try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let analysis = try demo()
        let item = Catch(analysis: analysis, lengthCm: 45, measured: true, bait: .worm, water: "", released: true, photo: nil)
        container.mainContext.insert(item)
        XCTAssertEqual(item.verdict, .undersized)
        item.lengthCm = 60
        item.refreshVerdict()
        XCTAssertEqual(item.verdict, .legal)
        item.species = "Rotfeder"
        item.refreshVerdict()
        XCTAssertEqual(item.verdict, .noRule)
        XCTAssertEqual(CatchRules.unknown(region: "Bayern").minSizeCm, 0)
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
