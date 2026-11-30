import XCTest
import PhotoCore
@testable import GainPlate

/// Navigationskarte Fassung 3, F3 und F4 mit dem Urteil zur Karte: ein situativer Schritt auf „Heute“, Wiegetag,
/// letzte Mahlzeiten, Trend je Woche, „Grundlage ansehen“ im Abgleich, freiwillige Anzeigen ab Werk aus.
final class TodayStructureTests: XCTestCase {
    /// Gregorianisch in UTC, damit Wochentage nicht von der Zeitzone des Rechners abhängen.
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    /// Montag, 23.11.2026, 12:00 UTC.
    private let monday = Date(timeIntervalSince1970: 1_795_435_200)

    private func plan(ed: String = "no", weight: String = "66") -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 27
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "both", "sex": "male", "birthYear": String(year), "height": "182",
            "weight": weight, "target": "74", "edHistory": ed
        ]))
    }

    private func day(_ offset: Int, from base: Date) -> Date {
        cal.date(byAdding: .day, value: offset, to: base) ?? base
    }

    // MARK: Heute wiegen

    func testWeighDayDefaultsToMondayAndFollowsCheckWeekday() {
        XCTAssertEqual(cal.component(.weekday, from: monday), 2, "Testdatum ist ein Montag")
        let none = WeeklyCheckSettings()
        XCTAssertTrue(WeighDay.isDue(now: monday, weighIns: [], settings: none, plan: plan(), calendar: cal))
        XCTAssertFalse(WeighDay.isDue(now: day(1, from: monday), weighIns: [], settings: none, plan: plan(), calendar: cal))
        // Heute schon gewogen: keine Zeile mehr.
        XCTAssertFalse(WeighDay.isDue(now: monday, weighIns: [monday], settings: none, plan: plan(), calendar: cal))
        // Fester Abgleich-Tag Mittwoch (4).
        let wednesday = WeeklyCheckSettings(weekday: 4)
        XCTAssertFalse(WeighDay.isDue(now: monday, weighIns: [], settings: wednesday, plan: plan(), calendar: cal))
        XCTAssertTrue(WeighDay.isDue(now: day(2, from: monday), weighIns: [], settings: wednesday, plan: plan(), calendar: cal))
        // Baustein „Waage“ aus: keine Zeile.
        let noScale = WeeklyCheckSettings(showsScale: false)
        XCTAssertFalse(WeighDay.isDue(now: monday, weighIns: [], settings: noScale, plan: plan(), calendar: cal))
    }

    func testWeighDayNeverWithEatingDisorderHistory() {
        XCTAssertFalse(WeighDay.isDue(now: monday, weighIns: [], settings: WeeklyCheckSettings(), plan: plan(ed: "yes"), calendar: cal))
        // Niedriger BMI allein: sachliche Wiegung bleibt möglich.
        XCTAssertTrue(WeighDay.isDue(now: monday, weighIns: [], settings: WeeklyCheckSettings(), plan: plan(weight: "50"), calendar: cal))
    }

    // MARK: Ein situativer Schritt

    func testOnlyOneSituationInFixedOrder() {
        XCTAssertEqual(TodaySituation.pick(checkReady: true, weighDue: true, askYesterday: true), .weeklyCheck)
        XCTAssertEqual(TodaySituation.pick(checkReady: false, weighDue: true, askYesterday: true), .weighIn)
        XCTAssertEqual(TodaySituation.pick(checkReady: false, weighDue: false, askYesterday: true), .yesterday)
        XCTAssertNil(TodaySituation.pick(checkReady: false, weighDue: false, askYesterday: false))
    }

    func testCheckReadyOnlyWithDecisionAndNeverProtected() {
        XCTAssertTrue(TodaySituation.checkReady(kind: .raise, isDue: true, plan: plan()))
        XCTAssertTrue(TodaySituation.checkReady(kind: .keep, isDue: true, plan: plan()))
        XCTAssertFalse(TodaySituation.checkReady(kind: .raise, isDue: false, plan: plan()))
        XCTAssertFalse(TodaySituation.checkReady(kind: .tooFewLoggedDays, isDue: true, plan: plan()))
        XCTAssertFalse(TodaySituation.checkReady(kind: nil, isDue: true, plan: plan()))
        XCTAssertFalse(TodaySituation.checkReady(kind: .raise, isDue: true, plan: plan(ed: "yes")))
        XCTAssertFalse(TodaySituation.checkReady(kind: .raise, isDue: true, plan: plan(weight: "50")))
    }

    // MARK: Letzte Mahlzeiten

    func testMealsPreviewShowsLatestThree() {
        let dates = (0..<5).map { cal.date(byAdding: .hour, value: $0, to: monday) ?? monday }
        let shown = TodayMealsPreview.latest(dates, date: { $0 })
        XCTAssertEqual(shown, [dates[4], dates[3], dates[2]])
        XCTAssertEqual(TodayMealsPreview.hiddenCount(total: 5), 2)
        XCTAssertEqual(TodayMealsPreview.hiddenCount(total: 2), 0)
        XCTAssertEqual(TodayMealsPreview.latest([Date](), date: { $0 }), [])
    }

    // MARK: Trend je Woche

    func testWeeklyChangeNeedsSevenDays() {
        let short: [(date: Date, kg: Double)] = [(monday, 70), (day(3, from: monday), 70.3)]
        XCTAssertNil(ProgressHeadline.weeklyChange(trend: short, calendar: cal))
        let twoWeeks: [(date: Date, kg: Double)] = [(monday, 70), (day(7, from: monday), 70.2), (day(14, from: monday), 70.6)]
        let change = ProgressHeadline.weeklyChange(trend: twoWeeks, calendar: cal)
        XCTAssertEqual(change ?? 0, 0.3, accuracy: 0.0001)
        XCTAssertNil(ProgressHeadline.weeklyChange(trend: [], calendar: cal))
    }

    // MARK: Grundlage des Abgleichs

    func testWeighInBasisNamesEveryReason() {
        let weights: [(date: Date, kg: Double)] = [
            (day(-20, from: monday), 69.0),
            (day(-10, from: monday), 69.5),
            (day(-3, from: monday), 70.0),
            (monday, 70.2)
        ]
        let rows = WeighInBasis.rows(weights: weights, basisSince: day(-15, from: monday),
                                     period: (start: day(-7, from: monday), end: monday), calendar: cal)
        XCTAssertEqual(rows.map(\.status), [.counted, .counted, .outsidePeriod, .beforeBasis], "neueste zuerst")
        XCTAssertEqual(rows.first?.kg, 70.2)
        // Ohne Abgleich und ohne Basis zählt jede Wiegung für den Trend.
        let plain = WeighInBasis.rows(weights: weights, basisSince: nil, period: nil, calendar: cal)
        XCTAssertTrue(plain.allSatisfy { $0.status == .counted })
    }

    // MARK: Freiwillige Anzeigen ab Werk aus

    func testStreaksAndBodyPhotosOffByDefault() {
        XCTAssertFalse(ProgressDefaults.showsStreak(enabled: false, plan: plan()))
        XCTAssertTrue(ProgressDefaults.showsStreak(enabled: true, plan: plan()))
        XCTAssertFalse(ProgressDefaults.showsStreak(enabled: true, plan: plan(ed: "yes")), "Schutz geht vor")
        XCTAssertFalse(ProgressDefaults.showsBodyPhotos(enabled: false, photoCount: 0))
        XCTAssertTrue(ProgressDefaults.showsBodyPhotos(enabled: false, photoCount: 2), "vorhandene Fotos bleiben sichtbar")
        XCTAssertTrue(ProgressDefaults.showsBodyPhotos(enabled: true, photoCount: 0))
    }

    func testProgressGroupsHavePurposeAndContents() {
        XCTAssertEqual(ProgressArea.groups, [.body, .energy, .everyday, .review, .journey])
        for area in ProgressArea.allCases {
            XCTAssertFalse(area.purpose.isEmpty)
            XCTAssertFalse(area.contents.isEmpty)
            XCTAssertNotEqual(area.purpose, area.title)
        }
    }
}
