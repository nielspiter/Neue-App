import XCTest
@testable import Wiederwert

/// WW-0166: Lücken der Bewertung 22:24 (Fehlerseite angesagt, Einrichtungs-Zähler je Teil, Börsen-Ansage bei Rückkehr,
/// kein „Zurückwechseln“ in TestFlight).
final class WW0166LueckenTests: XCTestCase {
    private let suiteName = "WW0166LueckenTests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    private func source(_ path: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(path)
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testZaehlerJeTeil() {
        let teil = UUID()
        BoerseSetup.noteHandover(item: teil, defaults: defaults)
        BoerseSetup.noteHandover(item: teil, defaults: defaults)
        XCTAssertEqual(BoerseSetup.handovers(defaults: defaults), 1, "zweimal am selben Teil zählt einmal")
        BoerseSetup.noteHandover(item: UUID(), defaults: defaults)
        XCTAssertTrue(BoerseSetup.needsSetup(surfaceOn: true, defaults: defaults), "beim dritten Teil fragen")
        BoerseSetup.reset(defaults: defaults)
        XCTAssertNil(defaults.string(forKey: BoerseSetup.handedItemsKey))
    }

    // Die Fehler-Ansage prüft seit WW-0170 das Verhalten (`WW0170LueckenTests`, `FailureAnnounce`).

    /// WW-0180: Verhalten statt Quelltext: nur wenn nichts aufging, sofort sagen; sonst bei der Rückkehr.
    func testBoersenAnsageBeiRueckkehr() {
        XCTAssertTrue(BoerseAssistantAnnounce.speaksNow(opening: .failed))
        XCTAssertFalse(BoerseAssistantAnnounce.speaksNow(opening: .app))
        XCTAssertFalse(BoerseAssistantAnnounce.speaksNow(opening: .web))
    }

    func testKeinZurueckwechselnBehauptet() throws {
        XCTAssertFalse(try source("APP.md").contains("In TestFlight lässt sich zurückwechseln"))
    }
}
