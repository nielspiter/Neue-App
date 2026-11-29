import XCTest
import SwiftData
import PhotoCore
@testable import Laechelcheck

final class LaechelcheckTests: XCTestCase {
    private func demo() throws -> SmileAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        return try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.stage, 6)
        XCTAssertEqual(analysis.stageRange, 5...7)
        XCTAssertEqual(analysis.conditions.comparability, .good)
        XCTAssertEqual(analysis.trustLevel, .medium, "höchstens mittel, bis Testfotos die Licht-Schwankung messen")
    }

    func testScaleOrderMatchesProxy() {
        XCTAssertEqual(ShadeScale.codes.count, 16)
        XCTAssertEqual(ShadeScale.stage(of: "B1"), 1)
        XCTAssertEqual(ShadeScale.stage(of: "c4"), 16)
        XCTAssertEqual(ShadeScale.stage(of: "Unsinn"), 5)
        XCTAssertEqual(ShadeScale.code(of: 0), "B1")
        XCTAssertEqual(ShadeScale.code(of: 99), "C4")
        XCTAssertEqual(ShadeScale.group(of: 1), 1)
        XCTAssertEqual(ShadeScale.group(of: 6), 2)
        XCTAssertEqual(ShadeScale.group(of: 16), 4)
    }

    /// Ohne weißes Blatt nie „recht sicher“; mit Blitz oder halb verdeckten Zähnen immer „unsicher“.
    func testConfidenceIsCapped() throws {
        var noPaper = try demo()
        noPaper.photo.whiteReference = "none"
        XCTAssertEqual(noPaper.trustLevel, .medium)
        XCTAssertEqual(noPaper.conditions.comparability, .fair)

        var flash = try demo()
        flash.photo.lighting = "flash"
        XCTAssertEqual(flash.trustLevel, .low)
        XCTAssertEqual(flash.conditions.comparability, .poor)

        var partial = try demo()
        partial.teethVisible = "partial"
        XCTAssertEqual(partial.trustLevel, .low)
    }

    func testRangeIsAlwaysOrdered() throws {
        var odd = try demo()
        odd.shade.lighterBound = "C4"
        odd.shade.darkerBound = "B1"
        XCTAssertTrue(odd.stageRange.contains(odd.stage))
    }

    /// Veränderung erst oberhalb der üblichen Schwankung melden.
    func testTrendNeedsMoreThanNoise() {
        XCTAssertEqual(ShadeTrend.between(previous: 9, previousQuality: .good, current: 8, currentQuality: .good), .withinNoise(-1))
        XCTAssertEqual(ShadeTrend.between(previous: 9, previousQuality: .good, current: 7, currentQuality: .good), .brighter(2))
        XCTAssertEqual(ShadeTrend.between(previous: 9, previousQuality: .fair, current: 7, currentQuality: .good), .withinNoise(-2))
        XCTAssertEqual(ShadeTrend.between(previous: 6, previousQuality: .fair, current: 9, currentQuality: .fair), .darker(3))
        XCTAssertEqual(ShadeTrend.between(previous: 9, previousQuality: .poor, current: 2, currentQuality: .good), .notComparable)
        XCTAssertEqual(ShadeTrend.between(previous: 7, previousQuality: .good, current: 7, currentQuality: .good), .withinNoise(0))
    }

    func testLightCheckOnPaper() {
        let neutral = Array(repeating: (lum: 0.9, r: 0.9, b: 0.9), count: 100)
        XCTAssertEqual(LightCheck.measure(samples: neutral)?.cast, .neutral)
        let warm = Array(repeating: (lum: 0.85, r: 0.95, b: 0.75), count: 100)
        XCTAssertEqual(LightCheck.measure(samples: warm)?.cast, .warm)
        let cool = Array(repeating: (lum: 0.85, r: 0.75, b: 0.95), count: 100)
        XCTAssertEqual(LightCheck.measure(samples: cool)?.cast, .cool)
        let dark = Array(repeating: (lum: 0.2, r: 0.2, b: 0.2), count: 100)
        XCTAssertNil(LightCheck.measure(samples: dark))
    }

    func testWarmLightDowngradesGoodPhoto() throws {
        let analysis = try demo()
        let warm = LightCheck.Result(warmth: 0.2, cast: .warm)
        XCTAssertEqual(analysis.conditions.adjustedComparability(light: warm), .fair)
        XCTAssertEqual(analysis.conditions.adjustedComparability(light: nil), .good)
    }

    func testStainLoadLevels() {
        XCTAssertEqual(StainLoad.level(points: 0), .low)
        XCTAssertEqual(StainLoad.level(points: 10), .low)
        XCTAssertEqual(StainLoad.level(points: 11), .medium)
        XCTAssertEqual(StainLoad.level(points: 26), .high)
    }

    func testCareTipsPreferDiaryAndDeduplicate() {
        let tips = CareTips.merged(diary: [.coffee], habits: ["coffee", "red_wine"], ai: ["A", "A", "B", "C"])
        XCTAssertEqual(tips.first, StainKind.coffee.tip)
        XCTAssertEqual(tips[1], StainKind.redWine.tip)
        XCTAssertEqual(tips.count, 4)
        XCTAssertEqual(Set(tips).count, tips.count)
    }

    func testDentistDueDate() {
        let last = Date(timeIntervalSince1970: 1_700_000_000)
        let due = DentistPlan.nextDue(lastVisit: last, months: 6)
        let months = Calendar.current.dateComponents([.month], from: last, to: due!).month
        XCTAssertEqual(months, 6)
        XCTAssertNil(DentistPlan.nextDue(lastVisit: nil, months: 6))
    }

    func testColourCastIsNeverComparable() throws {
        var warm = try demo()
        warm.photo.lighting = "too_warm"
        XCTAssertEqual(warm.conditions.comparability, .poor)
        var cool = try demo()
        cool.photo.lighting = "too_cool"
        XCTAssertEqual(cool.conditions.comparability, .poor)
        XCTAssertEqual(ShadeTrend.between(previous: 9, previousQuality: .good, current: 4, currentQuality: .poor), .notComparable)
    }

    /// Messlatte Nr. 37: Ein kaum vergleichbares Foto zählt in keiner Folgeansicht (Vergleich, Bilanz, Export).
    func testPoorPhotoNeverCountsInFollowUpViews() throws {
        let good = try demo()
        var warm = try demo()
        warm.photo.lighting = "too_warm"
        warm.shade.nearest = "B1"
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        let first = SmileCheck(analysis: good, photo: nil, date: start)
        let poor = SmileCheck(analysis: warm, photo: nil, date: start.addingTimeInterval(86_400 * 7))
        context.insert(first)
        context.insert(poor)
        XCTAssertFalse(poor.countsInTrend)
        XCTAssertEqual(TrendSet.comparable([poor, first]).map(\.id), [first.id])
        // Bilanz: nur ein vergleichbares Foto, also keine Aussage statt „viel heller“.
        XCTAssertNil(WhiteningPlan.balance(checks: [first, poor], since: start))
        XCTAssertTrue(HistoryExport.csv([first, poor]).contains(T("export.inTrend.no")))
    }
}
