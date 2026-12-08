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

    func testFehlerseiteWirdAngesagt() throws {
        let root = try source("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("if let notice = failureNotice { Announce.sayAfterTransition(Announce.noticeText(notice)) }"))
    }

    func testBoersenAnsageBeiRueckkehr() throws {
        let view = try source("Sources/Views/BoerseAssistantView.swift")
        XCTAssertTrue(view.contains("if result == .failed { Announce.say(text) } else { pendingOpenSay = text }"))
    }

    func testKeinZurueckwechselnBehauptet() throws {
        XCTAssertFalse(try source("APP.md").contains("In TestFlight lässt sich zurückwechseln"))
    }
}
