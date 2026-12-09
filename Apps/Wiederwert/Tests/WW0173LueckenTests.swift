import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0173: Lücken der Bewertung 01:11 als Verhalten (Ein- und Ausgabe).
final class WW0173LueckenTests: XCTestCase {
    private let suiteName = "WW0173LueckenTests"
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
        _ = ReturnSpeech.take()
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        _ = ReturnSpeech.take()
        super.tearDown()
    }

    /// Nr. 1: Teil 1 weitergeben; Teil 2 einmal tippen (zählt, Knopf scrollt nur), Teil 2 noch einmal tippen: keine
    /// Einrichtung. Erst ein drittes, neues Teil fragt.
    func testEinrichtungErstBeimDrittenTeil() {
        let teil1 = UUID(), teil2 = UUID(), teil3 = UUID()
        XCTAssertFalse(BoerseSetup.needsSetup(item: teil1, surfaceOn: true, defaults: defaults))
        BoerseSetup.noteHandover(item: teil1, defaults: defaults)
        XCTAssertFalse(BoerseSetup.needsSetup(item: teil2, surfaceOn: true, defaults: defaults))
        BoerseSetup.noteHandover(item: teil2, defaults: defaults)                   // erster Tipp an Teil 2
        XCTAssertFalse(BoerseSetup.needsSetup(item: teil2, surfaceOn: true, defaults: defaults), "zweiter Tipp an Teil 2")
        XCTAssertFalse(BoerseSetup.needsSetup(item: teil1, surfaceOn: true, defaults: defaults), "Teil 1 aus dem Stapel")
        XCTAssertTrue(BoerseSetup.needsSetup(item: teil3, surfaceOn: true, defaults: defaults), "drittes Teil")
        XCTAssertTrue(BoerseSetup.needsSetup(item: nil, surfaceOn: true, defaults: defaults), "frisches, noch nicht abgelegtes Teil")
        XCTAssertFalse(BoerseSetup.needsSetup(item: teil3, surfaceOn: false, defaults: defaults), "alte Oberfläche")
    }

    /// Nr. 2: Erschien die Karte erst nach der Rückkehr, spricht sie selbst; ist Safari vorn, bleibt die Ansage liegen.
    func testAnsageNichtVerloren() {
        let start = Date(timeIntervalSince1970: 5_000)
        ReturnSpeech.hold("Vinted-App fehlt", now: start)
        XCTAssertNil(ReturnSpeech.speakNow(appActive: false, now: start), "Safari vorn: liegen lassen")
        XCTAssertEqual(ReturnSpeech.speakNow(appActive: true, now: start.addingTimeInterval(2)), "Vinted-App fehlt")
        XCTAssertNil(ReturnSpeech.take(now: start.addingTimeInterval(3)), "nur einmal gesprochen")
    }

    /// Nr. 4: Gesprochen wird, was die Fehlerseite zeigt.
    func testFehlerseiteWieSichtbar() throws {
        let core: (String) -> String = { "<\($0)>" }
        let text = try XCTUnwrap(FailureAnnounce.text(reason: .analysis(.offline), coreText: core))
        XCTAssertEqual(text, Announce.sentences(["<failure.title>", AnalysisError.offline.errorDescription, "<failure.notCounted>"]))
        XCTAssertNil(FailureAnnounce.text(reason: .analysis(.consentMissing), coreText: core))
    }

    /// Nr. 6: Frage- und Ausrufezeichen bleiben.
    func testSatzzeichenBleiben() {
        XCTAssertEqual(Announce.sentences(["Gibt es Mängel?", "Fotografiere sie."]), "Gibt es Mängel? Fotografiere sie.")
        XCTAssertEqual(Announce.sentences(["Fertig!", "Weiter."]), "Fertig! Weiter.")
        XCTAssertEqual(Announce.sentences(["Titel.", "Satz"]), "Titel. Satz")
        XCTAssertEqual(Announce.sentences(["Titel:", "Satz"]), "Titel. Satz")
    }

    func testEbayHinweisNenntBeideKnoepfe() {
        XCTAssertTrue(T("consent.note.ebay").contains(T("price.step.sold")))
        XCTAssertTrue(T("consent.note.ebay").contains(T("result.soldProof")))
    }
}
