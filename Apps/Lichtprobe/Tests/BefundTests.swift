import XCTest
@testable import Lichtprobe

final class BefundTests: XCTestCase {
    private func m(licht: LichtMass = .ausgewogen, horizont: Double? = nil, gesicht: (hell: Double, umgebung: Double)? = nil,
                   farbe: FarbMass = .neutral, kante: Double? = 0.2) -> Messung {
        Messung(licht: licht, farbe: farbe,
                horizont: horizont.map { Horizont(grad: $0, lage: 0.5, abschnitte: Array(repeating: true, count: 16)) },
                gesicht: gesicht.map { Messung.Gesicht(rahmen: .zero, helligkeit: $0.hell, umgebung: $0.umgebung) }, kantenbreite: kante)
    }

    private let dunkel = LichtMass(lichter: 0.23, median: 0.045, ausgefressen: 0, farbverlust: 0, zeichnung: 0.045)
    private let hell = LichtMass(lichter: 1, median: 0.7, ausgefressen: 0.5, farbverlust: 0.3, zeichnung: 0.5)

    private func farbe(_ v: Double, einig: Double = 1) -> FarbMass { FarbMass(blauRot: v, einig: einig, ausgleich: v, messbar: true) }

    func testGutesBildHatKeinenBefund() {
        XCTAssertTrue(BefundRegeln.befunde(aus: m()).isEmpty)
    }

    func testSchieferHorizont() {
        let b = BefundRegeln.befunde(aus: m(horizont: 2.43))
        XCTAssertEqual(b.first?.art, .horizont)
        XCTAssertEqual(b.first?.wert ?? 0, 2.4, accuracy: 0.001)
    }

    func testKleineUndGrosseNeigungZaehlenNicht() {
        XCTAssertTrue(BefundRegeln.befunde(aus: m(horizont: 0.9)).isEmpty)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(horizont: 13)).isEmpty, "13° sieht nach Absicht aus")
    }

    func testZuDunkelNurSoWeitWieDieLichterReichen() {
        let b = BefundRegeln.befunde(aus: m(licht: dunkel))
        XCTAssertEqual(b.first, Befund(art: .dunkel, wert: 2))
        XCTAssertLessThanOrEqual(0.23 * pow(2, 2.0), 1, "danach läuft nichts aus")
    }

    /// Absichtlich dunkle und helle Motive: Es kommt auf die Lichter an, nicht auf den Durchschnitt.
    func testAbsichtlichDunkelOderHellIstKeinFehler() {
        let nacht = LichtMass(lichter: 0.9, median: 0.01, ausgefressen: 0.002, farbverlust: 0.002, zeichnung: 0.01)
        let papier = LichtMass(lichter: 0.87, median: 0.75, ausgefressen: 0, farbverlust: 0, zeichnung: 0.75)
        let weisserGrund = LichtMass(lichter: 1, median: 0.92, ausgefressen: 0.49, farbverlust: 0.02, zeichnung: 0.33)
        let schwarzerGrund = LichtMass(lichter: 0.25, median: 0, ausgefressen: 0, farbverlust: 0, zeichnung: 0)
        for l in [nacht, papier, weisserGrund, schwarzerGrund] { XCTAssertTrue(BefundRegeln.befunde(aus: m(licht: l)).isEmpty, "\(l)") }
    }

    func testZuHellIstBegrenzt() {
        let b = BefundRegeln.befunde(aus: m(licht: hell)).first
        XCTAssertEqual(b?.art, .hell)
        XCTAssertEqual(b?.wert ?? 0, 2, accuracy: 0.001)
        var extrem = hell
        extrem.zeichnung = 0.94
        XCTAssertEqual(extrem.zuHell, 2, "nie mehr als 2 Stufen dunkler")
    }

    /// Viel reines Weiß: Die App sagt, dass nur noch etwas zu retten ist, statt „abgedunkelt“ zu melden.
    func testAusgebranntWirdGenannt() throws {
        let b = try XCTUnwrap(BefundRegeln.befunde(aus: m(licht: hell)).first)
        XCTAssertTrue(b.ausgebrannt, "20 % reines Weiß")
        XCTAssertEqual(BefundText.erledigt(b), T("fertig.ausgebrannt"))
        XCTAssertEqual(BefundText.grenze(b), T("befund.ausgebrannt"))
        var farbig = hell
        farbig.farbverlust = 0.45
        let nurFarbe = try XCTUnwrap(BefundRegeln.befunde(aus: m(licht: farbig)).first)
        XCTAssertFalse(nurFarbe.ausgebrannt, "5 % reines Weiß")
        XCTAssertNil(BefundText.grenze(nurFarbe))
        XCTAssertNotEqual(BefundText.erledigt(nurFarbe), T("fertig.ausgebrannt"))
    }

    func testSchattenStreifenBleibtBegrenzt() {
        let streifen = Korrektur.probestreifen(Korrektur(schatten: 1.5), art: .gesichtImSchatten)
        XCTAssertEqual(streifen.map(\.schatten), [0.5, 1, 1.5, 2, 2.5])
        XCTAssertEqual(Korrektur(schatten: 2.5).verschoben(.gesichtImSchatten, um: 1).schatten, 2.5)
    }

    /// Jeder Streifen trägt die Einheit seiner Sache.
    func testStreifenHabenEineEinheit() {
        XCTAssertEqual(BefundText.streifen(3), "+½")
        XCTAssertEqual(BefundText.streifen(0, art: .horizont), "−1°")
        XCTAssertEqual(BefundText.streifen(4, art: .zuBlau), "+12\u{00A0}%")
        XCTAssertEqual(BefundText.gewaehlt(3), T("wert.stufe", "+½"))
        XCTAssertEqual(BefundText.gewaehlt(1, art: .horizont), "−½°")
        XCTAssertEqual(BefundText.gewaehlt(2, mitte: "Original"), "Original")
    }

    func testGesichtImSchattenNurBeiGegenlicht() {
        XCTAssertEqual(BefundRegeln.befunde(aus: m(gesicht: (hell: 0.0375, umgebung: 0.4))).first, Befund(art: .gesichtImSchatten, wert: 1.5), "mehr als 1½ Stufen gibt Flecken")
        XCTAssertTrue(BefundRegeln.befunde(aus: m(gesicht: (hell: 0.05, umgebung: 0.08))).isEmpty, "dunkle Haut vor dunklem Grund ist kein Fehler")
        XCTAssertTrue(BefundRegeln.befunde(aus: m(gesicht: (hell: 0.1, umgebung: 0.4))).isEmpty, "dunkle Haut im Hellen ist kein Fehler")
    }

    func testFarbstich() {
        XCTAssertEqual(BefundRegeln.befunde(aus: m(farbe: farbe(1.2))).first?.art, .zuBlau)
        XCTAssertEqual(BefundRegeln.befunde(aus: m(farbe: farbe(0.8))).first?.art, .zuWarm)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(farbe: farbe(1.2, einig: 0.7))).isEmpty, "daneben gibt es neutrales Grau: kein Stich")
    }

    func testUnscharfIstEhrlichNichtReparierbar() {
        let b = BefundRegeln.befunde(aus: m(kante: 1.4))
        XCTAssertEqual(b.first?.art, .unscharf)
        XCTAssertEqual(b.first?.reparierbar, false)
        XCTAssertTrue(BefundRegeln.befunde(aus: m(kante: nil)).isEmpty, "ohne Kanten kein Urteil")
    }

    func testVorschlagUndProbestreifen() {
        let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: m(licht: dunkel, horizont: 2.4, farbe: farbe(1.2))))
        XCTAssertEqual(k.drehungGrad, -2.4, accuracy: 0.001)
        XCTAssertEqual(k.belichtung, 2)
        XCTAssertEqual(k.waerme, 20, accuracy: 0.001)
        let streifen = Korrektur.probestreifen(k, art: .dunkel)
        XCTAssertEqual(streifen.map(\.belichtung), [1, 1.5, 2, 2.5, 3])
        XCTAssertEqual(streifen[2], k, "Mitte = Vorschlag")
    }

    func testAllesRichtenLaesstFarbstich() {
        let befunde = BefundRegeln.befunde(aus: m(licht: dunkel, horizont: 2.4, farbe: farbe(1.2)))
        let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        XCTAssertEqual(k.waerme, 0, "Farbstich nur auf Wunsch")
        XCTAssertEqual(k.belichtung, 2)
        XCTAssertTrue(BefundArt.zuBlau.istFarbe)
        XCTAssertFalse(BefundArt.dunkel.istFarbe)
    }

    func testFarbeStehtImmerUnten() {
        let befunde = BefundRegeln.befunde(aus: m(licht: dunkel, horizont: 1.0, farbe: farbe(1.4), kante: 1.4))
        XCTAssertEqual(befunde.last?.art, .zuBlau)
    }

    /// „Nichts zu richten“ darf nichts loben, was nicht gemessen wurde.
    func testSatzNenntNurGemessenes() {
        let ohne = m(horizont: nil, farbe: FarbMass(blauRot: 1, einig: 0, ausgleich: 1, messbar: false), kante: nil)
        XCTAssertEqual(BefundRegeln.nichtBeurteilt(ohne), [.horizont, .farbe, .schaerfe])
        XCTAssertEqual(BefundRegeln.nichtBeurteilt(m(horizont: 13)), [.horizont], "stark gekippt: kein Urteil, also auch kein Lob")
        XCTAssertEqual(BefundRegeln.nichtBeurteilt(m(horizont: 0.2)), [])
        let satz = BefundText.unauffaellig(ohne)
        XCTAssertTrue(satz.contains(T("befund.keiner.offen", [T("messung.horizont"), T("messung.farbe"), T("messung.schaerfe")].joined(separator: ", "))), satz)
        XCTAssertFalse(BefundText.unauffaellig(m(horizont: 0.2)).contains(T("befund.keiner.offen", "")), satz)
    }
}
