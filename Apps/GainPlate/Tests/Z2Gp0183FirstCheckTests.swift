import XCTest
@testable import GainPlate

/// GP-0183 (GainPlate · Masterplan Nr. 1, E15): Zähler bis zum ersten Wochen-Abgleich. Fester Zeitpunkt, feste Zeitzone.
final class Z2Gp0183FirstCheckTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }
    private let now = Date(timeIntervalSince1970: 1_800_014_400)
    private func ago(_ days: Int) -> Date { cal.date(byAdding: .day, value: -days, to: now)! }

    func testOnlyStage2OfNewSurface() {
        let d = UserDefaults(suiteName: "z2gp0183-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2FirstCheck.isOn(defaults: d))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2FirstCheck.isOn(defaults: d))
    }

    func testMatchesWeeklyCheckSpan() {
        XCTAssertEqual(Z2FirstCheck.totalDays, Int(WeeklyCheck.minSpanDays.rounded(.up)))
    }

    func testCountsDownFromFirstWeighIn() {
        XCTAssertEqual(Z2FirstCheck.state(hasPlan: true, weighIns: [], alreadyHandled: false, numberFree: false, now: now,
                                          calendar: cal), .needsFirstWeighIn)
        XCTAssertEqual(Z2FirstCheck.state(hasPlan: true, weighIns: [ago(0)], alreadyHandled: false, numberFree: false,
                                          now: now, calendar: cal), .daysLeft(Z2FirstCheck.totalDays))
        XCTAssertEqual(Z2FirstCheck.state(hasPlan: true, weighIns: [ago(3), ago(1)], alreadyHandled: false, numberFree: false,
                                          now: now, calendar: cal), .daysLeft(Z2FirstCheck.totalDays - 3))
        XCTAssertNil(Z2FirstCheck.state(hasPlan: true, weighIns: [ago(Z2FirstCheck.totalDays)], alreadyHandled: false,
                                        numberFree: false, now: now, calendar: cal))
    }

    func testHiddenWhenHandledProtectedOrWithoutPlan() {
        XCTAssertNil(Z2FirstCheck.state(hasPlan: false, weighIns: [ago(1)], alreadyHandled: false, numberFree: false, now: now))
        XCTAssertNil(Z2FirstCheck.state(hasPlan: true, weighIns: [ago(1)], alreadyHandled: true, numberFree: false, now: now))
        XCTAssertNil(Z2FirstCheck.state(hasPlan: true, weighIns: [ago(1)], alreadyHandled: false, numberFree: true, now: now))
    }

    func testProgressAndTexts() throws {
        XCTAssertEqual(Z2FirstCheck.progress(.needsFirstWeighIn), 0)
        XCTAssertEqual(Z2FirstCheck.progress(.daysLeft(Z2FirstCheck.totalDays)), 0)
        XCTAssertEqual(Z2FirstCheck.progress(.daysLeft(1)), Double(Z2FirstCheck.totalDays - 1) / Double(Z2FirstCheck.totalDays))
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in Z2FirstCheck.keys {
                XCTAssertNotEqual(table.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
            let days = String(format: table.localizedString(forKey: "gp183.days", value: "", table: nil), 4)
            XCTAssertTrue(days.contains("4"), lang)
        }
    }
}
