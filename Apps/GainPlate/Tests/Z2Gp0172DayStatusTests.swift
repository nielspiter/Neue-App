import XCTest
@testable import GainPlate

/// GP-0172: Erfassungsstand vergangener Tage in der neuen Oberfläche (Stufe 2). Zeile nur an vergangenen Tagen, nur
/// Stufe 2 über `SurfaceStyle.isStage2` (D237); die Regeln des Blatts (Schutzfall, Tage mit Einträgen) bleiben.
final class Z2Gp0172DayStatusTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return c
    }
    /// 15.01.2027 12:00 UTC (fester Zeitpunkt).
    private let now = Date(timeIntervalSince1970: 1_800_014_400)

    private func defaults(stage2: Bool, newSurface: Bool = true) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0172-" + UUID().uuidString)!
        d.set(newSurface, forKey: NewSurface.defaultsKey)
        d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey)
        return d
    }

    func testOnlyStage2OfNewSurface() {
        XCTAssertTrue(Z2DayStatusLink.isOn(defaults: defaults(stage2: true)))
        XCTAssertFalse(Z2DayStatusLink.isOn(defaults: defaults(stage2: false)))
        XCTAssertFalse(Z2DayStatusLink.isOn(defaults: defaults(stage2: true, newSurface: false)))
    }

    func testOnlyPastDays() {
        let today = calendar.startOfDay(for: now)
        let yesterdayEvening = today.addingTimeInterval(-3_600)
        let laterToday = today.addingTimeInterval(23 * 3_600)
        let tomorrow = today.addingTimeInterval(86_400 + 3_600)
        XCTAssertTrue(Z2DayStatusLink.shows(day: yesterdayEvening, now: now, on: true, calendar: calendar))
        XCTAssertTrue(Z2DayStatusLink.shows(day: today.addingTimeInterval(-6 * 86_400), now: now, on: true, calendar: calendar))
        XCTAssertFalse(Z2DayStatusLink.shows(day: today, now: now, on: true, calendar: calendar))
        XCTAssertFalse(Z2DayStatusLink.shows(day: laterToday, now: now, on: true, calendar: calendar))
        XCTAssertFalse(Z2DayStatusLink.shows(day: tomorrow, now: now, on: true, calendar: calendar))
        XCTAssertFalse(Z2DayStatusLink.shows(day: yesterdayEvening, now: now, on: false, calendar: calendar), "Stufe 1")
    }

    func testSheetRulesStayTheSame() {
        let past = calendar.startOfDay(for: now).addingTimeInterval(-86_400)
        XCTAssertEqual(DayStatusRules.nothingCheck(day: past, dayMeals: [], protected: true, now: now, calendar: calendar), .protected)
        XCTAssertEqual(DayStatusRules.nothingCheck(day: past, dayMeals: [], protected: false, now: now, calendar: calendar), .allowed)
        let meal = Meal(date: past.addingTimeInterval(12 * 3_600), name: "Brot", kcal: 200, protein: 8, origin: .own)
        XCTAssertEqual(DayStatusRules.nothingCheck(day: past, dayMeals: [meal], protected: false, now: now, calendar: calendar), .hasEntries)
    }

    func testLineNamesTheStatusInBothLanguages() throws {
        for lang in ["de", "en"] {
            let bundle = Bundle(for: PlanStore.self)
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"))
            let table = try XCTUnwrap(Bundle(path: path))
            for key in Z2DayStatusLink.keys {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(key) \(lang)")
            }
            let line = String(format: table.localizedString(forKey: "gp172.line", value: "", table: nil), "X")
            XCTAssertTrue(line.hasSuffix("X"), lang)
        }
        XCTAssertTrue(Z2DayStatusLink.line(.complete).contains(DayStatus.complete.title))
    }
}
