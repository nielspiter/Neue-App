import CoreGraphics
import SwiftUI
import XCTest
@testable import Lichtprobe

/// Neue Gestaltung des Starts (`LookVariant.bold`): der Schalter, die Lage der fünf Stufen und das Ziehen am Griff.
final class LookVariantTests: XCTestCase {
    private func mass(_ gewaehlt: Int, breite: CGFloat = 393, hoehe: CGFloat = 400) -> StufenMass {
        StufenMass(groesse: CGSize(width: breite, height: hoehe), gewaehlt: gewaehlt, anstieg: 14)
    }

    func testNeueGestaltungNurInTestversionen() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("", testBuild: true), .classic, "voreingestellt bleibt Bisher")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
    }

    /// Lückenlos nebeneinander, genau so breit wie der Bildschirm, nach rechts höher und alle auf derselben Grundlinie.
    func testStufenFuellenDieBreite() {
        for breite in [320, 375, 393, 420, 440] as [CGFloat] {
            for gewaehlt in 0..<StufenMass.anzahl {
                let m = mass(gewaehlt, breite: breite)
                let felder: [CGRect] = (0..<StufenMass.anzahl).map { m.feld($0) }
                XCTAssertEqual(felder[0].minX, 0)
                XCTAssertEqual(felder[4].maxX, breite, accuracy: 0.01)
                for i in 1..<felder.count {
                    XCTAssertEqual(felder[i].minX - felder[i - 1].maxX, StufenMass.luecke, accuracy: 0.01)
                    XCTAssertLessThan(felder[i].minY, felder[i - 1].minY)
                    XCTAssertEqual(felder[i].maxY, felder[0].maxY, accuracy: 0.01)
                }
                XCTAssertEqual(felder.map(\.width).max(), felder[gewaehlt].width, "die gewählte ist die breite")
            }
        }
    }

    func testGriffStehtImmerGanzImBild() {
        for gewaehlt in 0..<StufenMass.anzahl {
            let m = mass(gewaehlt, breite: 320, hoehe: 200)
            let x = m.griffMitte.x, y = m.griffMitte.y
            XCTAssertGreaterThanOrEqual(x - StufenMass.griff / 2, 0)
            XCTAssertLessThanOrEqual(x + StufenMass.griff / 2, 320)
            XCTAssertLessThanOrEqual(y + StufenMass.griff / 2, 200)
        }
    }

    func testTippWaehltDieStufeUnterDemFinger() {
        for gewaehlt in 0..<StufenMass.anzahl {
            let m = mass(gewaehlt)
            for i in 0..<StufenMass.anzahl { XCTAssertEqual(m.stufe(bei: m.feld(i).midX), i) }
            XCTAssertEqual(m.stufe(bei: 9999), 4)
        }
    }

    func testZiehenGehtStufeFuerStufeUndNieHinaus() {
        let m = mass(4)
        XCTAssertEqual(m.gezogen(von: 4, weg: 0), 4)
        XCTAssertEqual(m.gezogen(von: 4, weg: -m.schritt), 3)
        XCTAssertEqual(m.gezogen(von: 4, weg: -4 * m.schritt), 0)
        XCTAssertEqual(m.gezogen(von: 4, weg: -2000), 0)
        XCTAssertEqual(m.gezogen(von: 0, weg: 2 * m.schritt), 2)
        XCTAssertEqual(m.gezogen(von: 3, weg: 2000), 4)
    }

    func testGrosseSchriftRollt() {
        XCTAssertFalse(StufenStart.rollt(.large, niedrig: true))
        XCTAssertTrue(StufenStart.rollt(.xLarge, niedrig: true))
        XCTAssertFalse(StufenStart.rollt(.xLarge, niedrig: false))
        XCTAssertTrue(StufenStart.rollt(.accessibility5, niedrig: false))
    }

    /// Was unter den Stufen des Beispiels sofort steht, ist auch das, was die App dort misst.
    func testBeispielSagtWasDieAppMisst() {
        let befunde = BefundRegeln.befunde(aus: Bildwerk.labor.messen(Bildwerk.beispiel(AppRecipe.beispielFoto))).filter { !$0.art.istFarbe }
        let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        let anfang = StufenStart.Stand.anfang
        XCTAssertEqual(BefundText.satz(anfang.fehler), BefundText.satz(befunde.map(\.art)))
        XCTAssertEqual(BefundText.ergebnisSatz(anfang.befunde, korrektur: anfang.korrektur), BefundText.ergebnisSatz(befunde, korrektur: k))
        XCTAssertEqual(anfang.bilder.count, StufenMass.anzahl)
        XCTAssertNotNil(anfang.bilder[0])
        XCTAssertNotNil(anfang.bilder[4])
    }
}
