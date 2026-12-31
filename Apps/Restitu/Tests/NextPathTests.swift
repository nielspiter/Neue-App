import SwiftUI
import XCTest
@testable import Restitu

/// Neue Gestaltung: keine Antwort und abgelehnt. Geprüft wird vor allem, wann sie nicht erscheinen darf.
@MainActor
final class NextPathTests: XCTestCase {
    private func ago(_ days: Int) -> Date { Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now }

    /// Deutscher Flug (FRA → LIS) mit 400 €.
    private func flight(from: String = "FRA", to: String = "LIS", party: String = "Lufthansa", travelled: Int = 45) -> CaseFile {
        let c = CaseFile(kind: .flight, counterparty: party, reference: "LH 1172", createdAt: ago(travelled - 1))
        c.origin = from
        c.destination = to
        c.travel = ago(travelled)
        c.amountLow = 400
        c.amountHigh = 400
        c.reasonKeys = ["why.flight.scope", "why.flight.over3h"]
        return c
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let name = "NextPathTests"
        let suite = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { suite.removePersistentDomain(forName: name) }
        suite.set("bold", forKey: LookVariant.storageKey)
        Prefs.reset(suite)
        XCTAssertNil(suite.persistentDomain(forName: name)?[LookVariant.storageKey])
    }

    // MARK: Keine Antwort

    func testThePathStartsTheDayAfterTheDeadline() {
        let c = flight()
        c.markSent(ago(30))
        XCTAssertNil(OverduePath(c), "letzter Tag")
        c.markSent(ago(31))
        XCTAssertNotNil(OverduePath(c))
        XCTAssertFalse(OverduePath(c)?.headline.contains("**") ?? true)
        XCTAssertTrue(OverduePath(c)?.headline.contains("Lufthansa") ?? false)
    }

    /// Vor Ablauf der zwei Monate steht der Tag da, danach nicht mehr.
    func testConciliationDayIsOnlyNamedWhileItIsAhead() throws {
        let c = flight(travelled: 90)
        c.markSent(ago(33))
        let from = try XCTUnwrap(c.conciliationFrom)
        XCTAssertEqual(OverduePath(c)?.nextText, T("case.step.conciliationFrom", from.longDay))
        c.markSent(ago(75))
        XCTAssertEqual(OverduePath(c)?.nextText, T("case.step.rejected"))
    }

    func testAbroadNeverNamesTheGermanBody() {
        let c = flight(from: "CDG", to: "LIS", party: "Air France")
        XCTAssertFalse(c.isGerman)
        c.markSent(ago(33))
        XCTAssertEqual(OverduePath(c)?.nextText, T("case.step.abroad"))
    }

    func testOtherStatesKeepTheirPage() {
        let draft = flight()
        XCTAssertNil(OverduePath(draft))
        let reminded = flight(travelled: 90)
        reminded.markSent(ago(60))
        reminded.markReminded(ago(20))
        XCTAssertNil(OverduePath(reminded), "nach der Erinnerung")
        let outdated = flight()
        outdated.markSent(ago(33))
        outdated.letterStamp = "alter Stand"
        XCTAssertNil(OverduePath(outdated), "erst ein neuer Brief")
        let nothing = flight()
        nothing.markSent(ago(33))
        nothing.amountLow = 0
        nothing.amountHigh = 0
        XCTAssertNil(OverduePath(nothing), "kein Betrag")
        let late = flight(travelled: 5 * 366)
        late.markSent(ago(33))
        XCTAssertNil(OverduePath(late), "verjährt")
    }

    // MARK: Abgelehnt

    func testRejectedShowsTheRightBody() {
        let german = flight()
        german.markSent(ago(20))
        XCTAssertNil(RejectedPath.link(german), "noch nicht abgelehnt")
        german.markRejected(ago(1))
        XCTAssertEqual(RejectedPath.link(german), .conciliationLink)
        let abroad = flight(from: "CDG", to: "LIS", party: "Air France")
        abroad.markSent(ago(20))
        abroad.markRejected(ago(1))
        XCTAssertEqual(RejectedPath.link(abroad), .conciliationAbroad)
    }

    func testRejectedKeepsTheOldPageWhenThePromiseWouldBeWrong() {
        func rejected(_ travelled: Int = 45) -> CaseFile {
            let c = flight(travelled: travelled)
            c.markSent(ago(20))
            c.markRejected(ago(1))
            return c
        }
        let applied = rejected()
        applied.conciliationAt = ago(1)
        XCTAssertNil(RejectedPath.link(applied), "die Schlichtung lief schon")
        let outdated = rejected()
        outdated.letterStamp = "alter Stand"
        XCTAssertNil(RejectedPath.link(outdated), "erst ein neuer Brief")
        let nothing = rejected()
        nothing.amountLow = 0
        nothing.amountHigh = 0
        XCTAssertNil(RejectedPath.link(nothing), "kein Betrag")
        XCTAssertNil(RejectedPath.link(rejected(5 * 366)), "verjährt")
        let claim = CaseFile(kind: .proceeding, counterparty: "Firma")
        claim.markRegistered(ago(20))
        claim.markRejected(ago(1))
        XCTAssertNil(RejectedPath.link(claim), "Verbandsklage")
    }

    func testTheTipFillsItsFrame() {
        let frame = CGRect(x: 0, y: 0, width: 44, height: 90)
        XCTAssertEqual(RailTip(shaft: 28).path(in: frame).boundingRect, frame)
    }
}
