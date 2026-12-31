import UIKit
import XCTest
@testable import SchlafTagebuch

@MainActor
final class VorteileTests: XCTestCase {
    func testOfferAfterSetupComesOnceAndNeverWithPlus() throws {
        let name = "vorteile.tests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        XCTAssertFalse(SetupOffer.take(hasAccess: true, defaults: defaults))
        XCTAssertTrue(SetupOffer.take(hasAccess: false, defaults: defaults))
        XCTAssertFalse(SetupOffer.take(hasAccess: false, defaults: defaults))
        defaults.removePersistentDomain(forName: name)
    }

    func testNightsUntilComparisonCountOnlyRatedNights() {
        func night(_ feeling: Int, _ day: Double) -> NightFacts {
            let bed = Date(timeIntervalSince1970: day * 86_400)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: feeling)
        }
        XCTAssertEqual(SleepMath.nightsUntilComparison([]), 4)
        XCTAssertEqual(SleepMath.nightsUntilComparison([night(3, 1), night(0, 2)]), 3)
        XCTAssertEqual(SleepMath.nightsUntilComparison((1...6).map { night(4, Double($0)) }), 0)
    }

    func testSurePromiseNeedsPermissionAndAScheduledSystemAlarm() {
        let system = Date(timeIntervalSince1970: 1_800_000_060)
        let set = AlarmEngine.Safety(checked: true, system: system)
        XCTAssertEqual(NightHomeView.sure(set, permission: .allowed),
                       T("safety.sure", system.local(date: .omitted, time: .shortened)))
        for permission in [SystemWake.Permission.unsupported, .open, .denied] {
            XCTAssertNil(NightHomeView.sure(set, permission: permission))
        }
        XCTAssertNil(NightHomeView.sure(AlarmEngine.Safety(), permission: .allowed), "Vor der Antwort von iOS nichts versprechen")
        XCTAssertNil(NightHomeView.sure(AlarmEngine.Safety(checked: true), permission: .allowed))
        let notice = AlarmEngine.Safety(checked: true, notification: system)
        XCTAssertNil(NightHomeView.sure(notice, permission: .allowed), "Mitteilungen sind kein sicherer Wecker")
    }

    /// Gestellt ohne jede Erlaubnis: Neben der Warnung steht der Weg dorthin. Vor der Antwort von iOS und mit Sicherung nicht.
    func testSetWithoutBackupOffersTheWayToAllowIt() {
        let when = Date(timeIntervalSince1970: 1_800_000_060)
        XCTAssertTrue(NightHomeView.lacksBackup(AlarmEngine.Safety(checked: true)))
        XCTAssertFalse(NightHomeView.lacksBackup(AlarmEngine.Safety()))
        XCTAssertFalse(NightHomeView.lacksBackup(AlarmEngine.Safety(checked: true, system: when)))
        XCTAssertFalse(NightHomeView.lacksBackup(AlarmEngine.Safety(checked: true, notification: when)))
    }

    /// Die Bitte steht auf dem iPhone in einer Zeile, und keine Uhrzeit steht allein in der letzten.
    func testKeepLineIsShortAndTimesNeverStandAlone() throws {
        let font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        for code in AppSprache.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            func text(_ key: String) -> String { bundle.localizedString(forKey: key, value: nil, table: nil) }
            XCTAssertLessThan((text("night.keep") as NSString).size(withAttributes: [.font: font]).width, 375 - 2 * Metrics.side, code)
            XCTAssertFalse(text("safety.sure").hasSuffix("%@."), code)
        }
        XCTAssertEqual("weckt Sie um 7:01.".keepingEnd, "weckt Sie um\u{00A0}7:01.")
        XCTAssertEqual("Allein".keepingEnd, "Allein")
    }

    // MARK: Geräte mit anderem Kalender

    private func phone(_ identifier: Calendar.Identifier, zone: String = "Europe/Berlin", firstWeekday: Int = 1) throws -> Calendar {
        var calendar = Calendar(identifier: identifier)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        calendar.firstWeekday = firstWeekday
        return calendar
    }

    private static let foreign: [Calendar.Identifier] = [.islamicUmmAlQura, .buddhist, .persian, .japanese]

    private func date(_ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0, _ calendar: Calendar) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute)))
    }

    func testCalendarIsGregorianAndKeepsDevice() throws {
        for identifier in Self.foreign {
            let device = try phone(identifier, zone: "Asia/Riyadh", firstWeekday: 7), own = AppSprache.calendar(device: device)
            XCTAssertEqual(own.identifier, .gregorian)
            XCTAssertEqual(own.timeZone, device.timeZone)
            XCTAssertEqual(own.firstWeekday, 7)
        }
        let berlin = try phone(.gregorian, firstWeekday: 2)
        XCTAssertEqual(AppSprache.calendar(device: berlin), berlin, "Wo der Kalender stimmt, ändert sich nichts")
    }

    /// Der Wecker klingelt in jedem Kalender zum selben Zeitpunkt, auch über Mitternacht, Jahreswechsel und Zeitumstellung.
    func testAlarmTimesAreTheSameInEveryCalendar() throws {
        let berlin = try phone(.gregorian)
        let moments = [try date(12, 17, 22, 30, berlin), try date(12, 31, 23, 50, berlin), try date(12, 17, 0, 10, berlin),
                       try date(3, 28, 23, 0, berlin), try date(10, 24, 23, 0, berlin)]
        for identifier in Self.foreign {
            let device = try phone(identifier)
            for now in moments {
                for (hour, minute) in [(7, 0), (2, 30), (0, 0), (23, 59)] {
                    XCTAssertEqual(AlarmPlan.nextAlarm(hour: hour, minute: minute, after: now, calendar: device),
                                   AlarmPlan.nextAlarm(hour: hour, minute: minute, after: now, calendar: berlin), "\(identifier) \(now) \(hour):\(minute)")
                    XCTAssertEqual(AlarmPlan.lastTime(hour: hour, minute: minute, before: now, calendar: device),
                                   AlarmPlan.lastTime(hour: hour, minute: minute, before: now, calendar: berlin), "\(identifier) \(now) \(hour):\(minute)")
                }
            }
            XCTAssertEqual(SleepMath.clockLabel(minutesOfDay: 420, calendar: device), SleepMath.clockLabel(minutesOfDay: 420, calendar: berlin))
        }
    }

    func testDatesAndMonthsAreGregorian() throws {
        let berlin = try phone(.gregorian), islamic = try phone(.islamicUmmAlQura)
        let day = try date(12, 17, 12, 0, berlin)
        let text = day.local(.dateTime.day().month(.wide).year(), device: islamic)
        XCTAssertTrue(text.contains("17") && text.contains("2026"), text)
        XCTAssertEqual(text, day.local(.dateTime.day().month(.wide).year(), device: berlin))
        XCTAssertEqual(day.local(date: .omitted, time: .shortened, device: islamic), day.local(date: .omitted, time: .shortened, device: berlin))

        // Fünf Nächte im Dezember, eine im November: zwei Monate, auch wenn der islamische Monat mitten im Dezember wechselt.
        let nights = try [(11, 28), (12, 2), (12, 8), (12, 12), (12, 20), (12, 28)].map { month, number -> NightFacts in
            let bed = try date(month, number, 23, 0, berlin)
            return NightFacts(bedtime: bed, wakeTime: bed.addingTimeInterval(8 * 3600), feeling: 4)
        }
        XCTAssertEqual(BedSpan.months(nights, calendar: islamic), BedSpan.months(nights, calendar: berlin))
        XCTAssertEqual(BedSpan.months(nights, calendar: islamic).count, 2)
        XCTAssertEqual(SleepProtocol.rows(nights, calendar: islamic), SleepProtocol.rows(nights, calendar: berlin))
        XCTAssertEqual(TrendView.weekItems(nights, now: day, calendar: islamic).map(\.label),
                       TrendView.weekItems(nights, now: day, calendar: berlin).map(\.label))
    }

    func testTableIsGregorian() throws {
        let berlin = try phone(.gregorian)
        let night = Night(bedtime: try date(12, 17, 23, 0, berlin))
        night.bedZoneID = "Europe/Berlin"
        night.getUp(at: try date(12, 18, 7, 0, berlin), zone: berlin.timeZone)
        XCTAssertTrue(NightTable.csv([night], timeZone: berlin.timeZone).contains("2026-12-17 23:00"))
    }
}
