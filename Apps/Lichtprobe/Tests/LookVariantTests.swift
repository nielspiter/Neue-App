import CoreGraphics
import SwiftUI
import XCTest
@testable import Lichtprobe

/// Neue Gestaltung des Starts (`LookVariant.bold`): der Schalter, der Vergleich mit dem Beispiel und die Wörter im Befund.
final class LookVariantTests: XCTestCase {
    func testNeueGestaltungNurInTestversionen() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic, "voreingestellt bleibt Bisher")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
    }

    func testGrosseSchriftRollt() {
        XCTAssertFalse(VergleichStart.rollt(.large, niedrig: true))
        XCTAssertTrue(VergleichStart.rollt(.xLarge, niedrig: true))
        XCTAssertFalse(VergleichStart.rollt(.xLarge, niedrig: false))
        XCTAssertTrue(VergleichStart.rollt(.accessibility5, niedrig: false))
    }

    /// Was unter dem Beispiel sofort steht, ist auch das, was die App dort misst.
    func testBeispielSagtWasDieAppMisst() throws {
        let anfang = VergleichStart.Stand.anfang, gemessen = VergleichStart.Stand.gemessen()
        XCTAssertEqual(BefundText.satz(anfang.fehler), BefundText.satz(gemessen.fehler))
        XCTAssertEqual(anfang.ergebnis, gemessen.ergebnis)
        XCTAssertFalse(anfang.eigen, "trägt die Marke „Beispiel“")
        let vorher = try XCTUnwrap(anfang.vorher), nachher = try XCTUnwrap(anfang.nachher)
        XCTAssertTrue(VergleichFoto.gleicheForm(vorher.size, nachher.size), "sonst passen die Hälften nicht aneinander")
        XCTAssertTrue(VergleichFoto.gleicheForm(vorher.size, Bildwerk.beispiel(AppRecipe.beispielFoto).extent.size), "sonst liegt die Horizontlinie falsch")
        let horizont = try XCTUnwrap(gemessen.horizont)
        XCTAssertGreaterThan(abs(horizont.grad), 1.5, "links muss die Linie sichtbar schief sein")
    }

    /// „Schräg richten“ klang wie das Gegenteil von „Gerade drehen“.
    func testPerspektiveHeisstNichtWieGeradeDrehen() {
        for key in ["entzerren.knopf.neu", "entzerren.knopf.kurz"] {
            XCTAssertNotEqual(T(key), key)
            XCTAssertNotEqual(T(key), BefundText.handlung(.horizont))
        }
    }
}
