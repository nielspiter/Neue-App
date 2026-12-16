import XCTest
import PhotoCore
@testable import Fangbuch

/// Faire Obergrenze für KI-Bestimmungen (`FairCap`, vorläufig wie bei Wiederwert).
final class FairCapTests: XCTestCase {
    private var suite = ""

    private func freshQuota() -> AnalysisQuota {
        suite = "faircap-\(UUID().uuidString)"
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return AnalysisQuota(defaults: UserDefaults(suiteName: suite)!, calendar: calendar)
    }

    override func tearDown() {
        if !suite.isEmpty { UserDefaults().removePersistentDomain(forName: suite) }
        super.tearDown()
    }

    private func date(_ text: String) -> Date {
        let formatter = ISO8601DateFormatter()
        return formatter.date(from: text)!
    }

    private func demo() throws -> CatchAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCatch", withExtension: "json"))
        return try JSONDecoder().decode(CatchAnalysis.self, from: Data(contentsOf: url))
    }

    func testValuesAsRecommended() {
        XCTAssertEqual(FairCap.subscriptionDaily, 25)
        XCTAssertEqual(FairCap.subscriptionMonthly, 150)
        XCTAssertEqual(FairCap.trialDaily, 10)
        XCTAssertEqual(FairCap.trialTotal, 30)
        XCTAssertEqual(FairCap.subscriptionHintFrom, 20)
        XCTAssertEqual(FairCap.trialHintFrom, 8)
    }

    func testWithoutSubscriptionTheCoreDecides() {
        // Ohne Abo gelten die 3 Gratis-Fänge des Kerns; die faire Grenze greift nicht.
        let many = AnalysisUsage(today: 99, thisMonth: 999, trialTotal: 99)
        XCTAssertEqual(FairCap.start(hasAccess: false, inTrial: false, usage: many), .allowed)
        XCTAssertFalse(FairCap.showsHint(hasAccess: false, inTrial: false, usage: many))
    }

    func testSubscriptionDailyCap() {
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 24, thisMonth: 24)), .allowed)
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 25, thisMonth: 25)), .dayCapReached)
    }

    func testSubscriptionMonthlyCap() {
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 0, thisMonth: 149)), .allowed)
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 0, thisMonth: 150)), .monthCapReached)
        // Beide erreicht: Der Monat zählt, sonst stimmt „morgen geht es weiter“ nicht.
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 25, thisMonth: 150)), .monthCapReached)
        XCTAssertEqual(FairCap.left(inTrial: false, usage: AnalysisUsage(today: 0, thisMonth: 147)), 3)
    }

    func testTrialCaps() {
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: true, usage: AnalysisUsage(today: 9, thisMonth: 9, trialTotal: 9)), .allowed)
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: true, usage: AnalysisUsage(today: 10, thisMonth: 10, trialTotal: 10)), .dayCapReached)
        XCTAssertEqual(FairCap.start(hasAccess: true, inTrial: true, usage: AnalysisUsage(today: 0, thisMonth: 30, trialTotal: 30)), .trialCapReached)
        XCTAssertEqual(FairCap.left(inTrial: true, usage: AnalysisUsage(today: 2, thisMonth: 28, trialTotal: 28)), 2)
    }

    func testHintOnlyShortlyBeforeTheCap() {
        XCTAssertFalse(FairCap.showsHint(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 19, thisMonth: 19)))
        XCTAssertTrue(FairCap.showsHint(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 20, thisMonth: 20)))
        XCTAssertEqual(FairCap.left(inTrial: false, usage: AnalysisUsage(today: 20, thisMonth: 20)), 5)
        // An der Grenze kein „Heute noch 0“, dann gilt der Satz zur erreichten Grenze.
        XCTAssertFalse(FairCap.showsHint(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 25, thisMonth: 25)))
        XCTAssertFalse(FairCap.showsHint(hasAccess: true, inTrial: true, usage: AnalysisUsage(today: 7, thisMonth: 7, trialTotal: 7)))
        XCTAssertTrue(FairCap.showsHint(hasAccess: true, inTrial: true, usage: AnalysisUsage(today: 8, thisMonth: 8, trialTotal: 8)))
        // Kurz vor der Monatsgrenze auch am Morgen.
        XCTAssertTrue(FairCap.showsHint(hasAccess: true, inTrial: false, usage: AnalysisUsage(today: 0, thisMonth: 146)))
        XCTAssertEqual(FairCap.hintText(left: 5), T("cap.hint", 5))
        XCTAssertEqual(FairCap.hintText(left: 1), T("cap.hint.one"))
    }

    func testFailureAndDemoDoNotCount() throws {
        let quota = freshQuota()
        let now = date("2026-12-03T10:00:00Z")
        let good = try demo()
        XCTAssertTrue(FairCap.noteResult(good, isDemo: false, inTrial: false, quota: quota, now: now))
        XCTAssertEqual(quota.usage(now: now).today, 1)
        // Beispiel-Ergebnis (Auswertung nicht eingerichtet) wird nicht gezählt.
        _ = FairCap.noteResult(good, isDemo: true, inTrial: false, quota: quota, now: now)
        // Kein Fisch auf dem Foto: zählt nicht.
        var noFish = good
        noFish.isFish = false
        XCTAssertFalse(FairCap.noteResult(noFish, isDemo: false, inTrial: false, quota: quota, now: now))
        // Fisch ohne Namen (unbrauchbare Antwort): zählt nicht.
        var nameless = good
        nameless.species.commonName = " "
        XCTAssertFalse(FairCap.noteResult(nameless, isDemo: false, inTrial: false, quota: quota, now: now))
        XCTAssertEqual(quota.usage(now: now), AnalysisUsage(today: 1, thisMonth: 1, trialTotal: 0))
    }

    func testNewDayAndNewMonthStartAtZero() {
        let quota = freshQuota()
        let day1 = date("2026-12-30T10:00:00Z")
        for _ in 0..<3 { quota.record(inTrial: true, now: day1) }
        XCTAssertEqual(quota.usage(now: day1), AnalysisUsage(today: 3, thisMonth: 3, trialTotal: 3))
        // Nächster Tag, gleicher Monat: Tag bei null, Monat läuft weiter.
        let day2 = date("2026-12-31T10:00:00Z")
        XCTAssertEqual(quota.usage(now: day2), AnalysisUsage(today: 0, thisMonth: 3, trialTotal: 3))
        quota.record(inTrial: false, now: day2)
        XCTAssertEqual(quota.usage(now: day2), AnalysisUsage(today: 1, thisMonth: 4, trialTotal: 3))
        // Neuer Monat: Tag und Monat bei null; die Testzeit zählt nie zurück.
        let day3 = date("2027-01-01T10:00:00Z")
        XCTAssertEqual(quota.usage(now: day3), AnalysisUsage(today: 0, thisMonth: 0, trialTotal: 3))
    }

    func testTextsAreHonest() {
        let text = T("cap.reached.day", 25)
        XCTAssertFalse(text.isEmpty)
        XCTAssertNotEqual(text, "cap.reached.day")
        XCTAssertTrue(text.contains("25"))
        let sub = T("paywall.sub", FairCap.subscriptionDaily, FairCap.subscriptionMonthly)
        XCTAssertTrue(sub.contains("25") && sub.contains("150"))
        // Kein „∞“ mehr auf der Bezahlseite; die Zeile zur Fischart nennt die Tagesgrenze.
        let benefits = AppRecipe.paywall.benefits
        XCTAssertFalse(benefits.contains { $0.premiumValue == "∞" })
        XCTAssertEqual(benefits.first?.premiumValue, T("paywall.b.scans.cap", FairCap.subscriptionDaily))
    }
}
