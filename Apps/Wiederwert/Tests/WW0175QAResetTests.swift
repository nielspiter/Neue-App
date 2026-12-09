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

/// WW-0175: „Teile wählen“ der Häkchen-Tafel startet mit allen Teilen, die noch nicht überall eingestellt sind.
final class WW0175BoardPrepickTests: XCTestCase {
    private func items(_ count: Int) throws -> [ClosetItem] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return (0..<count).map { _ in ClosetItem(analysis: analysis, photo: nil, strategy: .fair) }
    }

    func testVorauswahl() throws {
        let list = try items(3)
        list[2].listedBoersen = [.kleinanzeigen, .vinted]
        let both: [Boerse.ID] = [.kleinanzeigen, .vinted]
        XCTAssertEqual(BoerseBoard.prepicked(list, boersen: both), Set([list[0].id, list[1].id]), "überall eingestellt: nicht vorgewählt")
        XCTAssertEqual(BoerseBoard.prepicked(list, boersen: both + [.ebay]).count, 3, "bei eBay noch offen")
        XCTAssertTrue(BoerseBoard.prepicked(list, boersen: []).isEmpty, "ohne Börsen nichts")
    }
}
