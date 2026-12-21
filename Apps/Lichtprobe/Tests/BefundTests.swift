import XCTest
@testable import Lichtprobe

final class BefundTests: XCTestCase {
    /// Helligkeiten in linearem Licht (0,18 = mittleres Grau).
    private func m(_ h: Double = 0.18, horizont: Double? = nil, gesicht: Double? = nil, blau: Double = 1, kante: Double? = 0.2) -> Messung {
        Messung(helligkeit: h, horizontGrad: horizont, gesichtHelligkeit: gesicht, blauRot: blau, kantenbreite: kante)
    }

    func testGutesBildHatKeinenBefund() {
        XCTAssertTrue(BefundRegeln.befunde(aus: m()).isEmpty)
    }

    func testSchieferHorizont() {
        let b = BefundRegeln.befunde(aus: m(horizont: 2.43))
        XCTAssertEqual(b.first?.art, .horizont)
        XCTAssertEqual(b.first?.wert ?? 0, 2.4, accuracy: 0.001)
    }

    func testKleineUndGrosseNeigungZaehlenNicht() {
        XCTAssertTrue(BefundRegeln.befunde(aus: m(horizont: 0.5)).isEmpty)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(horizont: 30)).isEmpty, "30° ist Absicht, kein Fehler")
    }

    func testZuDunkelInHalbenStufen() {
        let b = BefundRegeln.befunde(aus: m(0.045)) // zwei Stufen unter dem Ziel
        XCTAssertEqual(b.first?.art, .dunkel)
        XCTAssertEqual(b.first?.wert, 2.0)
    }

    func testGesichtImSchattenNurWennDunklerAlsBild() {
        let b = BefundRegeln.befunde(aus: m(gesicht: 0.03))
        XCTAssertTrue(b.contains { $0.art == .gesichtImSchatten })
        XCTAssertFalse(BefundRegeln.befunde(aus: m(gesicht: 0.08)).contains { $0.art == .gesichtImSchatten }, "dunkle Haut ist kein Fehler")
    }

    func testFarbstich() {
        XCTAssertEqual(BefundRegeln.befunde(aus: m(blau: 1.2)).first?.art, .zuBlau)
        XCTAssertEqual(BefundRegeln.befunde(aus: m(blau: 1.2)).first?.wert, 600)
        XCTAssertEqual(BefundRegeln.befunde(aus: m(blau: 0.8)).first?.art, .zuWarm)
    }

    func testUnscharfIstEhrlichNichtReparierbar() {
        let b = BefundRegeln.befunde(aus: m(kante: 1.4))
        XCTAssertEqual(b.first?.art, .unscharf)
        XCTAssertEqual(b.first?.reparierbar, false)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(kante: nil)).isEmpty, "ohne Kanten kein Urteil")
    }

    func testVorschlagUndProbestreifen() {
        let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: m(0.09, horizont: 2.4, blau: 1.2)))
        XCTAssertEqual(k.drehungGrad, -2.4, accuracy: 0.001)
        XCTAssertEqual(k.belichtung, 1.0)
        XCTAssertEqual(k.waerme, 600)
        let streifen = Korrektur.probestreifen(k, art: .dunkel)
        XCTAssertEqual(streifen.map(\.belichtung), [0, 0.5, 1, 1.5, 2])
        XCTAssertEqual(streifen[2], k, "Mitte = Vorschlag")
    }

    func testAllesRichtenLaesstFarbstich() {
        let befunde = BefundRegeln.befunde(aus: m(0.09, horizont: 2.4, blau: 1.2))
        let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        XCTAssertEqual(k.waerme, 0, "Farbstich nur auf Wunsch")
        XCTAssertEqual(k.belichtung, 1.0)
        XCTAssertTrue(BefundArt.zuBlau.istFarbe)
        XCTAssertFalse(BefundArt.dunkel.istFarbe)
    }

    func testFarbeStehtImmerUnten() {
        let befunde = BefundRegeln.befunde(aus: m(0.09, horizont: 1.0, blau: 1.4, kante: 1.4))
        XCTAssertEqual(befunde.last?.art, .zuBlau)
    }
}
