import XCTest
@testable import GainPlate

/// DA-Z2-0004: Tests für `Everyday.swift` (Wasser und Schritte): Einstellungen, Regeln je Schutzzustand und das
/// Tageslogbuch in den Randfällen. Eigene `UserDefaults`-Ablage, wird am Ende gelöscht.
final class Z2CoverageEverydayTests: XCTestCase {
    private var suite = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suite = "z2-everyday-\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func day(_ d: Int, hour: Int = 12) throws -> Date {
        try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: d, hour: hour)))
    }

    private func makeLog() -> EverydayLog {
        var log = EverydayLog(defaults: defaults)
        log.calendar = cal
        return log
    }

    // MARK: Einstellungen

    func testSuggestionsLieInsideTheirRanges() {
        XCTAssertTrue(EverydaySettings.waterGoalRange.contains(EverydaySettings.waterGoal))
        XCTAssertTrue(EverydaySettings.stepGoalRange.contains(EverydaySettings.stepGoal))
        XCTAssertTrue(EverydaySettings.glassRange.contains(EverydaySettings.glassMl))
        XCTAssertLessThan(EverydaySettings.maxGlasses, 100)
        XCTAssertGreaterThan(EverydaySettings.maxSteps, EverydaySettings.stepGoalRange.upperBound)
    }

    func testEverythingIsOffByDefault() {
        XCTAssertFalse(EverydaySettings.waterOn)
        XCTAssertFalse(EverydaySettings.waterGoalOn)
        XCTAssertFalse(EverydaySettings.stepGoalOn)
    }

    func testKeysAreUniqueAndUnderGainPrefix() {
        let keys = EverydaySettings.allKeys
        XCTAssertEqual(keys.count, 8)
        XCTAssertEqual(Set(keys).count, keys.count)
        XCTAssertTrue(keys.allSatisfy { $0.hasPrefix("gain.") })
    }

    // MARK: Regeln

    func testGoalsStayHiddenWhenNotChosen() {
        for state in GateState.allCombinations {
            XCTAssertFalse(EverydayRules.showsWaterGoal(stored: false, state))
            XCTAssertFalse(EverydayRules.showsStepGoal(stored: false, state))
        }
    }

    func testGoalVisibilityPerGateState() {
        for state in GateState.allCombinations {
            // Trinkziel: nur ohne Schutzfall, ohne zahlenarm, ohne wenig Appetit.
            XCTAssertEqual(EverydayRules.showsWaterGoal(stored: true, state),
                           !state.protection && !state.fewNumbersChosen && !state.littleAppetite)
            // Schrittziel: nur ohne Schutzfall und ohne zahlenarm; wenig Appetit stört nicht.
            XCTAssertEqual(EverydayRules.showsStepGoal(stored: true, state), !state.protection && !state.fewNumbersChosen)
        }
    }

    func testOfferingGoalsPerGateState() {
        for state in GateState.allCombinations {
            XCTAssertEqual(EverydayRules.mayOfferWaterGoal(state), !state.protection && !state.littleAppetite)
            XCTAssertEqual(EverydayRules.mayOfferStepGoal(state), !state.protection)
        }
    }

    func testProgressIsBetweenZeroAndOne() {
        XCTAssertEqual(EverydayRules.progress(4, goal: 8), 0.5)
        XCTAssertEqual(EverydayRules.progress(8, goal: 8), 1)
        XCTAssertEqual(EverydayRules.progress(20, goal: 8), 1, "nie über voll")
        XCTAssertEqual(EverydayRules.progress(0, goal: 8), 0)
        XCTAssertEqual(EverydayRules.progress(-3, goal: 8), 0)
    }

    func testProgressWithoutGoalIsNil() {
        XCTAssertNil(EverydayRules.progress(5, goal: 0))
        XCTAssertNil(EverydayRules.progress(5, goal: -1))
    }

    func testMillilitersIgnoreNegativeInput() {
        XCTAssertEqual(EverydayRules.milliliters(glasses: 0, glassMl: 250), 0)
        XCTAssertEqual(EverydayRules.milliliters(glasses: -2, glassMl: 250), 0)
        XCTAssertEqual(EverydayRules.milliliters(glasses: 4, glassMl: -250), 0)
        XCTAssertEqual(EverydayRules.milliliters(glasses: 8, glassMl: 200), 1600)
    }

    // MARK: Wasser

    func testGlassesStartAtZeroAndCountUp() throws {
        let log = makeLog()
        XCTAssertEqual(log.glasses(on: try day(3)), 0)
        log.addGlass(on: try day(3))
        log.addGlass(on: try day(3, hour: 22))
        XCTAssertEqual(log.glasses(on: try day(3, hour: 6)), 2, "gleicher Kalendertag, andere Uhrzeit")
        XCTAssertEqual(log.glasses(on: try day(4)), 0)
    }

    func testGlassesAreClampedToTheMaximum() throws {
        let log = makeLog()
        log.setGlasses(1_000, on: try day(3))
        XCTAssertEqual(log.glasses(on: try day(3)), EverydaySettings.maxGlasses)
        log.addGlass(5, on: try day(3))
        XCTAssertEqual(log.glasses(on: try day(3)), EverydaySettings.maxGlasses)
        log.setGlasses(-4, on: try day(3))
        XCTAssertEqual(log.glasses(on: try day(3)), 0)
    }

    func testSettingZeroRemovesTheDayFromStorage() throws {
        let log = makeLog()
        log.setGlasses(3, on: try day(3))
        log.setGlasses(2, on: try day(4))
        log.setGlasses(0, on: try day(3))
        let stored = try XCTUnwrap(defaults.dictionary(forKey: EverydaySettings.waterLogKey))
        XCTAssertEqual(stored.count, 1)
        XCTAssertNil(stored["2026-12-03"])
        XCTAssertNotNil(stored["2026-12-04"])
    }

    func testLogIsStoredUnderDayKeyAndSurvivesANewInstance() throws {
        makeLog().setGlasses(5, on: try day(7))
        let again = makeLog()
        XCTAssertEqual(again.glasses(on: try day(7)), 5)
        let stored = try XCTUnwrap(defaults.dictionary(forKey: EverydaySettings.waterLogKey))
        XCTAssertEqual(stored["2026-12-07"] as? Int, 5)
    }

    func testWaterAndStepsAreSeparateAndOtherStoresStayEmpty() throws {
        let log = makeLog()
        log.setGlasses(4, on: try day(3))
        log.setManualSteps(9_000, on: try day(3))
        XCTAssertEqual(log.glasses(on: try day(3)), 4)
        XCTAssertEqual(log.manualSteps(on: try day(3)), 9_000)
        let other = UserDefaults(suiteName: suite + "-other")!
        defer { other.removePersistentDomain(forName: suite + "-other") }
        var otherLog = EverydayLog(defaults: other)
        otherLog.calendar = cal
        XCTAssertEqual(otherLog.glasses(on: try day(3)), 0)
        XCTAssertEqual(otherLog.manualSteps(on: try day(3)), 0)
    }

    // MARK: Schritte von Hand

    func testManualStepsAreClampedAndZeroRemoves() throws {
        let log = makeLog()
        log.setManualSteps(250_000, on: try day(3))
        XCTAssertEqual(log.manualSteps(on: try day(3)), EverydaySettings.maxSteps)
        log.setManualSteps(-1, on: try day(3))
        XCTAssertEqual(log.manualSteps(on: try day(3)), 0)
        XCTAssertNil(defaults.dictionary(forKey: EverydaySettings.manualStepsKey)?["2026-12-03"])
    }

    func testManualHistoryIsOldestFirstWithZerosForMissingDays() throws {
        let log = makeLog()
        log.setManualSteps(4_000, on: try day(2))
        log.setManualSteps(8_000, on: try day(4))
        let first = try day(2)
        let last = try day(5)
        let history = log.manualHistory(days: 4, now: try day(5, hour: 21))
        XCTAssertEqual(history.count, 4)
        XCTAssertEqual(history.map(\.value), [4_000, 0, 8_000, 0])
        XCTAssertEqual(history.map(\.date), history.map(\.date).sorted())
        XCTAssertTrue(cal.isDate(history[0].date, inSameDayAs: first))
        XCTAssertTrue(cal.isDate(history[3].date, inSameDayAs: last))
    }

    func testManualHistoryWithoutDaysIsEmpty() throws {
        XCTAssertTrue(makeLog().manualHistory(days: 0, now: try day(5)).isEmpty)
        let flat = makeLog().manualHistory(days: 3, now: try day(5))
        XCTAssertEqual(flat.map(\.value), [0, 0, 0], "ohne Eintrag 0, nie erfunden")
    }
}
