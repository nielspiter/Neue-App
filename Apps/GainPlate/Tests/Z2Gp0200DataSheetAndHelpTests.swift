import XCTest
@testable import GainPlate

/// GP-0200 (zweite Selbstbewertung Messlatte 8.12.): Datenblatt und Hilfe-Artikel „Abo“ stimmen mit dem Code überein.
final class Z2Gp0200DataSheetAndHelpTests: XCTestCase {
    private var root: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    /// Seit GP-0178/GP-0191 zählt Verbranntes nie zum Tagesziel; das Datenblatt darf nichts anderes behaupten.
    func testDataSheetDoesNotPromiseBurnedOnGoal() throws {
        XCTAssertFalse(Z2Activity.addsToGoal)
        let sheet = try String(contentsOf: root.appendingPathComponent("APP.md"), encoding: .utf8)
        XCTAssertFalse(sheet.contains("wächst das Kalorienziel des Tages um die aktive Energie"))
        XCTAssertTrue(sheet.contains("zählt nie zum Tagesziel"))
    }

    func testSubscriptionArticleUsesStage2Way() {
        XCTAssertTrue(Stage2Wording.switched.contains("help3.subscription.body"))
        let s2 = T("s2.help3.subscription.body")
        XCTAssertFalse(s2.contains("Plan ›"), s2)
        XCTAssertTrue(s2.contains(T("ns.tab.profile")), s2)
        // Alte Oberfläche unverändert.
        XCTAssertEqual(Stage2Wording.key("help3.subscription.body", on: false), "help3.subscription.body")
    }
}
