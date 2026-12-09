import XCTest
@testable import Wiederwert

/// WW-0175: `-qaReset YES` löscht gespeicherte Einstellungen, aber nur auf Anfrage (und nur in Debug-Bauten).
final class WW0175QAResetTests: XCTestCase {
    func testNurAufAnfrage() throws {
        let name = "WW0175QAResetTests"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defaults.removePersistentDomain(forName: name)
        defaults.set(true, forKey: "core.aiConsent.service")
        QAReset.runIfRequested(defaults: defaults, bundleID: name)
        XCTAssertTrue(defaults.bool(forKey: "core.aiConsent.service"), "ohne Startargument bleibt alles")
        defaults.removePersistentDomain(forName: name)
    }

    func testDebugBauKennt() {
        #if DEBUG
        XCTAssertFalse(QAReset.isRequested(defaults: UserDefaults(suiteName: "WW0175QAResetLeer")!))
        #endif
    }
}
