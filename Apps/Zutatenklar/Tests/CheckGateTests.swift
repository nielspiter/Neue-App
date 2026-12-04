import XCTest
@testable import Zutatenklar

/// Bezahlmodell: keine Gratis-Fotos außerhalb des Tests, faire Tagesgrenze 5, Hinweis ab der 4.
final class CheckGateTests: XCTestCase {
    private func freshDefaults() -> UserDefaults {
        let name = "CheckGateTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    func testNoFreePhotoChecksOutsideTrial() {
        XCTAssertEqual(AppRecipe.freeScans, 0)
        XCTAssertEqual(AppRecipe.trialDays, 7)
    }

    func testDailyCap() {
        XCTAssertEqual(CheckGate.start(usedToday: 0), .allowed)
        XCTAssertEqual(CheckGate.start(usedToday: 4), .allowed)
        XCTAssertEqual(CheckGate.start(usedToday: 5), .dailyCapReached)
        XCTAssertFalse(CheckGate.showsCapHint(usedToday: 3))
        XCTAssertTrue(CheckGate.showsCapHint(usedToday: 4))
        XCTAssertFalse(CheckGate.showsCapHint(usedToday: 5))
    }

    func testQuotaCountsPerDayAndResets() {
        let quota = CheckQuota(defaults: freshDefaults())
        let day1 = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(quota.usedToday(now: day1), 0)
        for _ in 0..<5 { quota.record(now: day1) }
        XCTAssertEqual(quota.usedToday(now: day1), 5)
        let day2 = day1.addingTimeInterval(36 * 3600)
        XCTAssertEqual(quota.usedToday(now: day2), 0)
        quota.record(now: day2)
        XCTAssertEqual(quota.usedToday(now: day2), 1)
    }

    func testPriceTextsNameTrialNotFreeChecks() {
        for key in ["home.free", "plan.price.line", "paywall.sub"] {
            let text = T(key, 7, 5)
            XCTAssertTrue(text.contains("7"), key)
            XCTAssertFalse(text.contains("10"), key)
        }
    }
}
