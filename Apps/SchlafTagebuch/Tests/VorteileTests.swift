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
}
