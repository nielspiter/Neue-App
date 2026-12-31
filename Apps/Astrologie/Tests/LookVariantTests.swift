import XCTest
import SwiftData
import PhotoCore
@testable import Aspekta

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, das leere Tagebuch und „Kein Zusammenhang“.
@MainActor
final class LookVariantTests: XCTestCase {
    override func setUp() async throws { UserDefaults.standard.set("de", forKey: AspektaLanguage.key) }

    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: AspektaLanguage.key)
        UserDefaults.standard.removeObject(forKey: "shotNow")
    }

    private func report(_ moods: [Double]) -> PatternReport {
        PatternReport(days: moods.map { PatternReport.Day(mood: $0, keys: []) })
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testStepsSayWhatIsMissingAndWhatCosts() {
        let free = DiaryStart.steps(hasBirth: true, hasAccess: false)
        XCTAssertEqual(free.count, 3)
        XCTAssertTrue(free[1].contains("14"))
        XCTAssertTrue(free[2].contains("Aspekta Plus"))
        XCTAssertFalse(DiaryStart.steps(hasBirth: true, hasAccess: true)[2].contains("Plus"))
        XCTAssertTrue(DiaryStart.steps(hasBirth: false, hasAccess: true)[1].contains("Geburtsdaten"))
        XCTAssertFalse(free[1].contains("Geburtsdaten"))
    }

    func testSpreadCountsEveryDayOnce() {
        let spread = MoodSpread(moods: [1, 2, 2.4, 3.6, 4, 5, 5])
        XCTAssertEqual(spread.counts, [1, 2, 0, 2, 2])
        XCTAssertNil(spread.only)
        XCTAssertEqual(MoodSpread(moods: [4, 4, 4]).only, 4)
        XCTAssertEqual(MoodSpread(moods: []).counts, [0, 0, 0, 0, 0])
        XCTAssertNil(MoodSpread(moods: []).only)
        XCTAssertEqual(MoodSpread(moods: []).perRow, 1)
    }

    /// Auch nach einem Jahr stehen höchstens sieben Punkte übereinander.
    func testManyDaysStillFit() {
        for count in [1, 7, 8, 56, 112, 448] {
            let spread = MoodSpread(moods: [Double](repeating: 4, count: count))
            let rows = (count + spread.perRow - 1) / spread.perRow
            XCTAssertLessThanOrEqual(rows, MoodSpread.tallest, "\(count)")
        }
    }

    func testResultNamesTheSameMoodEveryDay() {
        let same = report([Double](repeating: 4, count: 14))
        XCTAssertTrue(same.findings.isEmpty)
        XCTAssertTrue(PatternNone.result(same, spread: MoodSpread(moods: same.checked.map(\.mood))).contains("„gut“"))
        let mixed = report((0..<14).map { Double($0 % 3 + 2) })
        XCTAssertEqual(PatternNone.result(mixed, spread: MoodSpread(moods: mixed.checked.map(\.mood))), T("pattern.none", 14))
    }

    func testWorthAndProgress() {
        XCTAssertEqual(PatternNone.worthKey(checkedDays: 14), "none.worth.early")
        XCTAssertEqual(PatternNone.worthKey(checkedDays: 28), "none.worth.late")
        XCTAssertEqual(PatternNone.worthKey(checkedDays: 112), "none.worth.late")
        XCTAssertEqual(PatternNone.part(days: 14, of: 28), 0.5, accuracy: 0.0001)
        XCTAssertEqual(PatternNone.part(days: 40, of: 28), 1)
    }

    /// Das Beispiel der Bildschirmfotos zeigt wirklich „Kein Zusammenhang“, und heute fehlt noch.
    func testQuietDemoHasNoFinding() throws {
        UserDefaults.standard.set(1_797_963_240.0, forKey: "shotNow")
        let container = try ModelContainer(for: DiaryEntry.self, Companion.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        DemoDiary.seedQuiet(context: container.mainContext)
        let entries = try container.mainContext.fetch(FetchDescriptor<DiaryEntry>())
        XCTAssertEqual(entries.count, 14)
        XCTAssertFalse(entries.contains { Calendar.current.isDate($0.day, inSameDayAs: SkyClock.now) })
        let records = entries.map { PatternReport.Record(date: $0.createdAt, zone: $0.zone, mood: $0.mood) }
        let report = PatternReport.make(records: records, natal: NatalChart(birth: .demo).reliable)
        XCTAssertEqual(report.checkedDays, 14)
        XCTAssertTrue(report.findings.isEmpty)
    }

    /// Die Zahl im Text zu 14 und 28 Tagen gilt nur, solange dies die Prüftage sind.
    func testTextMatchesTheCheckDays() {
        XCTAssertEqual(PatternReport.minimumDays, 14)
        XCTAssertEqual(report([Double](repeating: 3, count: 14)).nextCheck, 28)
    }
}
