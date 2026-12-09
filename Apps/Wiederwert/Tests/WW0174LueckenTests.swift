import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0174: Lücken der Bewertung 02:15 als Verhalten.
final class WW0174LueckenTests: XCTestCase {
    /// Neuer Fehler 1: Die Ablehnungsseite sagt der Kern an; die App schweigt dort. Die Fehlerseite sagt weiter die App an.
    func testKeineDoppelteAnsage() {
        let core: (String) -> String = { "<\($0)>" }
        XCTAssertNil(FailureAnnounce.text(reason: .rejected(ScanRejection(title: "Kein Teil", tip: "Tipp")), coreText: core))
        XCTAssertNotNil(FailureAnnounce.text(reason: .analysis(.offline), coreText: core))
    }

    /// Nr. 5: Eine Regel für Tafel und Menü-Schwelle.
    func testTafelRegel() {
        XCTAssertTrue(BoerseBoard.isEligible(sold: false, usable: true))
        XCTAssertFalse(BoerseBoard.isEligible(sold: true, usable: true), "verkauft")
        XCTAssertFalse(BoerseBoard.isEligible(sold: false, usable: false), "unbrauchbare Auswertung")
    }

    /// Nr. 5: Der Überblick zählt nur tafelfähige Teile (zwei offene Teile, eines verkauft → 2 von 3).
    @MainActor
    func testUeberblickZaehltTafelfaehige() throws {
        let data = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json").flatMap { try? Data(contentsOf: $0) })
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: data)
        let items = (0..<3).map { _ in ClosetItem(analysis: analysis, photo: nil, strategy: .fair) }
        items[2].stage = .sold
        let digest = StackDerivedCache().refresh(items, showPrice: true)
        XCTAssertEqual(digest.boardEligibleCount, analysis.isUsable ? 2 : 0)
    }

    /// Kleinigkeiten: Satzzeichen hinter Anführungszeichen und Auslassungspunkten bleiben ohne angehängten Punkt.
    func testSatzzeichenMitAnfuehrung() {
        XCTAssertEqual(Announce.sentences(["Tippe auf „Weiter?“", "Dann geht es los."]), "Tippe auf „Weiter?“ Dann geht es los.")
        XCTAssertEqual(Announce.sentences(["Einen Moment…", "Fertig."]), "Einen Moment… Fertig.")
        XCTAssertLessThanOrEqual(ReturnSpeech.maxAge, 5 * 60)
    }
}
