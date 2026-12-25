import XCTest
@testable import GainPlate

/// GP-0300 (Rückmeldung Niels 9.12., Teile 2 bis 4): Schalter, Hinweis-Grenzen, Rest des Tages, Monats-Stufen,
/// Mahlzeiten-Verbund und Fortschritt mit Sollbereich. Nur Logik.
final class Z2Gp0300RangeFeedbackTests: XCTestCase {

    private let range = Z2TargetRange.Range(goal: .gain, need: 2_500, low: 2_800, high: 3_300, raisedByFloor: false)
    private let base = Date(timeIntervalSince1970: 1_765_000_000)

    func testSwitchIsOffByDefault() {
        let suite = "gp300-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertFalse(Z2TargetRange.isOn(defaults: d), "erst nach Niels' Bestätigung")
    }

    func testWarningComesFromSuggestions() {
        XCTAssertEqual(Z2TargetRange.warnBelow, -800)
        XCTAssertEqual(Z2TargetRange.warnAbove, 800)
        XCTAssertFalse(Z2TargetRange.needsWarning(.init(lower: -800, upper: 300)))
        XCTAssertTrue(Z2TargetRange.needsWarning(.init(lower: -900, upper: 0)))
        XCTAssertTrue(Z2TargetRange.needsWarning(.init(lower: 300, upper: 950)))
    }

    func testRoomAndFits() {
        XCTAssertEqual(Z2TargetRange.roomLeft(eaten: 3_000, in: range), 300)
        XCTAssertEqual(Z2TargetRange.roomLeft(eaten: 3_500, in: range), 0)
        XCTAssertTrue(Z2TargetRange.fits(kcal: 300, eaten: 3_000, in: range))
        XCTAssertFalse(Z2TargetRange.fits(kcal: 301, eaten: 3_000, in: range))
        XCTAssertFalse(Z2TargetRange.fits(kcal: 0, eaten: 0, in: range))
    }

    func testLevelsGoFromCoreToRed() {
        XCTAssertEqual(Z2TargetRange.level(eaten: 3_050, in: range), .core)
        XCTAssertEqual(Z2TargetRange.level(eaten: 2_850, in: range), .inside)
        XCTAssertEqual(Z2TargetRange.level(eaten: 2_750, in: range), .near)
        XCTAssertEqual(Z2TargetRange.level(eaten: 3_450, in: range), .neutral)
        XCTAssertEqual(Z2TargetRange.level(eaten: 2_500, in: range), .yellow)
        XCTAssertEqual(Z2TargetRange.level(eaten: 3_850, in: range), .orange)
        XCTAssertEqual(Z2TargetRange.level(eaten: 2_050, in: range), .darkOrange)
        XCTAssertEqual(Z2TargetRange.level(eaten: 1_500, in: range), .red)
        XCTAssertEqual(Z2TargetRange.Level.allCases.count, SurfaceStyle.stage2.levelColors.count, "eine Farbe je Stufe")
    }

    func testMealsRoomAndFitting() {
        XCTAssertEqual(Z2MealsTab.dayTop(range: range, planTarget: 2_900), 3_300, "Sollbereich vor Plan-Ziel")
        XCTAssertEqual(Z2MealsTab.dayTop(range: nil, planTarget: 2_900), 2_900)
        XCTAssertNil(Z2MealsTab.dayTop(range: nil, planTarget: nil))
        XCTAssertEqual(Z2MealsTab.room(eatenToday: 2_000, top: 2_900), 900)
        XCTAssertEqual(Z2MealsTab.room(eatenToday: 3_000, top: 2_900), 0)
        let meals = [Meal(date: base, name: "Nudeln", kcal: 700, protein: 25, origin: .own),
                     Meal(date: base.addingTimeInterval(-3_600), name: "Pizza", kcal: 1_100, protein: 40, origin: .own)]
        XCTAssertEqual(Z2MealsTab.fitting(meals, room: 900).map(\.name), ["Nudeln"])
        XCTAssertTrue(Z2MealsTab.fitting(meals, room: 0).isEmpty)
        XCTAssertTrue(Z2MealsTab.fitting(meals, room: nil).isEmpty)
    }

    func testMonthDaysAndWeek() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let first = cal.date(from: DateComponents(year: 2026, month: 12, day: 1))!
        let today = cal.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 12))!
        let entries = [(date: cal.date(byAdding: .hour, value: 9, to: first)!, kcal: 1_500.0),
                       (date: cal.date(byAdding: .hour, value: 19, to: first)!, kcal: 1_500.0)]
        let days = Z2ProgressBoard.monthDays(month: first, eatenByDay: Z2ProgressBoard.eatenByDay(entries, calendar: cal),
                                             range: range, today: today, calendar: cal)
        XCTAssertEqual(days.count, 3, "nur bis heute")
        XCTAssertEqual(days[0].eaten, 3_000)
        XCTAssertEqual(days[0].level, .core)
        XCTAssertNil(days[1].level)
        let week = [NewProgressSummary.DayBar(date: first, eaten: 3_000, target: 2_900, hasEntries: true, isToday: false),
                    NewProgressSummary.DayBar(date: today, eaten: 2_000, target: 2_900, hasEntries: true, isToday: true)]
        XCTAssertEqual(Z2ProgressBoard.daysInRange(week, range: range), 1)
        XCTAssertEqual(Z2ProgressBoard.approaching(thisWeek: 2_700, lastWeek: 2_400, range: range), true)
        XCTAssertEqual(Z2ProgressBoard.approaching(thisWeek: 2_400, lastWeek: 2_700, range: range), false)
        XCTAssertNil(Z2ProgressBoard.approaching(thisWeek: nil, lastWeek: 2_700, range: range))
    }
}
